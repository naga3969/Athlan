# version 0.1.0
class_name FishingRod
extends Node2D
## Le geste de la pêche au flotteur (M4-6a, docs/mecaniques/peche.md § 3). Canne en main, au bord de
## l'eau et tourné vers elle, l'invite dit « Espace Lancer » :
##
## - **CHARGE** : Espace maintenu, la jauge monte en 1,2 s puis redescend ; relâcher lance, de 2 à 8 cases ;
## - **FLY** : le flotteur vole ; tombé à terre, on le ramène sans rien perdre ;
## - **WAIT** : il flotte (au torrent, il descend le courant). Il **frémit** parfois : ferrer là fait
##   fuir le poisson et coûte l'appât ;
## - **BITE** : il **s'enfonce** 0,8 s ; le premier Espace ouvre le ferrage ;
## - **STRIKE** : trois appuis en tout, le dernier au plus une seconde après le premier ;
## - **HAUL** : le poisson vient à la main (le combat viendra en M4-6b).
##
## Le héros ne marche pas pendant ce temps, mais l'heure tourne. E ou Échap ramène la ligne. Dernier
## enfant de la scène principale : il lit les touches avant les écrans, et les garde pour lui tant
## qu'on pêche.

enum State { IDLE, CHARGE, FLY, WAIT, BITE, STRIKE, HAUL }

const CHARGE_TIME := 1.2
const CAST_MIN := 2.0
const CAST_MAX := 8.0
## Ligne dehors, au plus, en cases : au-delà le courant a tout emporté, il faut relancer.
const LINE_MAX := 10.0
const FLY_TIME := 0.4
const BITE_WINDOW := 0.8
const STRIKE_TIME := 1.0
const STRIKE_PRESSES := 3
const TREMBLE_TIME := 0.5
const HAUL_TIME := 0.7
const RING_TIME := 0.9
## Dérive au torrent, en pixels par seconde.
const DRIFT := 5.0

var main: Node
var state := State.IDLE
## Secondes passées dans l'état en cours.
var t := 0.0
var presses := 0
## Flotteur : d'où il part, où il tombe, où il est (pixels du monde).
var from := Vector2.ZERO
var goal := Vector2.ZERO
var bob := Vector2.ZERO
## Touche à venir : dans combien de secondes (INF : jamais), quelle espèce.
var bite_at := INF
var fish := ""
## Débuts des frémissements, en secondes d'attente.
var trembles: Array[float] = []
## Geste figé (captures) : le temps n'y passe plus.
var held := false
var rng := RandomNumberGenerator.new()
var prompt: InteractPrompt
var dig_prompt: InteractPrompt
var gauge: Control
var _ring_t := INF
var _ring_at := Vector2.ZERO
var _tex: Dictionary = {}


func setup(p_main: Node) -> void:
	main = p_main


func _ready() -> void:
	name = "FishingRod"
	z_index = 1  # la ligne passe au-dessus du ponton et des roseaux
	rng.randomize()
	var layer := CanvasLayer.new()
	layer.layer = 6
	add_child(layer)
	prompt = InteractPrompt.new()
	layer.add_child(prompt)
	dig_prompt = InteractPrompt.new()
	layer.add_child(dig_prompt)
	gauge = Control.new()
	gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge.draw.connect(_draw_gauge)
	layer.add_child(gauge)
	for k: String in ["float", "rings"]:
		_tex[k] = load(_data()[k]["texture"])
	for k: String in _data()["rods"]:
		_tex[k] = load(_data()["rods"][k]["texture"])


static func _data() -> Dictionary:
	return AssetsDB.manifest()["fishing"]


func is_fishing() -> bool:
	return state != State.IDLE


# --- Où l'on est -----------------------------------------------------------------------------

## Case d'eau devant le héros, à une case et demie au plus ; (-1, -1) s'il n'y en a pas.
func water_ahead() -> Vector2i:
	var hero: Hero = main.hero
	var map: MapData = main.map
	for d in [10.0, 18.0, 24.0]:
		var c := _cell(hero.reach_center() + hero.facing() * d)
		if not Fishing.water_kind(map, c).is_empty():
			return c
	return Vector2i(-1, -1)


func _cell(p: Vector2) -> Vector2i:
	return Vector2i((p / main.map.cell).floor())


## Libre de commencer un geste au bord de l'eau ?
func _free() -> bool:
	if main == null or main.hero == null or main.hero.frozen or main.travelling or main.debug_menu.is_open():
		return false
	return water_ahead().x >= 0


func can_cast() -> bool:
	return state == State.IDLE and Fishing.has_rod(Inventory.hero()) and _free()


## On cherche des vers là où l'on pêche, sur la terre (pas sur un ponton), si rien d'autre ne répond à E.
func can_dig() -> bool:
	return state == State.IDLE and main.interaction.target == null and Fishing.can_dig(Inventory.hero()) and _free() \
		and not main.map.is_pier(_cell(main.hero.reach_center()))


# --- Le geste --------------------------------------------------------------------------------

func _set_state(s: State) -> void:
	state = s
	t = 0.0
	queue_redraw()


## Espace enfoncé. Rend vrai si la touche a servi.
func press() -> bool:
	match state:
		State.IDLE:
			if not can_cast():
				return false
			main.hero.frozen = true
			_set_state(State.CHARGE)
		State.WAIT:
			if is_trembling():
				Fishing.lose_bait(Inventory.hero())
				stop("Trop tôt", "Il n'avait fait que goûter.")
			else:
				stop()
		State.BITE:
			presses = 1
			_set_state(State.STRIKE)
		State.STRIKE:
			presses += 1
			if presses >= STRIKE_PRESSES:
				_ring()
				_set_state(State.HAUL)
			queue_redraw()
	return true


func release() -> void:
	if state == State.CHARGE:
		cast(power())


## Jauge du lancer, de 0 à 1 : elle monte, puis redescend si l'on tient trop.
func power() -> float:
	return pingpong(t / CHARGE_TIME, 1.0)


func cast(p: float) -> void:
	var hero: Hero = main.hero
	hero.frozen = true
	from = hero.global_position + tip()
	goal = hero.reach_center() + hero.facing() * lerpf(CAST_MIN, CAST_MAX, p) * main.map.cell
	bob = from
	_set_state(State.FLY)


## Le flotteur touche l'eau ou la terre.
func _splash() -> void:
	bob = goal
	var c := _cell(bob)
	var kind := Fishing.water_kind(main.map, c)
	if kind.is_empty():
		stop("À terre", "Le flotteur n'est pas tombé dans l'eau.")
		return
	_ring()
	var with := Fishing.current_bait(Inventory.hero())
	var w := Fishing.candidates(main.map, c, main.day_night.hour, with)
	fish = Fishing.pick(w, rng.randf())
	bite_at = Fishing.bite_delay(w, kind, with, rng.randf())
	trembles.clear()
	if bite_at < INF:
		var at := 2.0 + rng.randf() * 4.0  # le bruit du lancer les éloigne deux secondes
		while at < bite_at - 1.5 and trembles.size() < 3:
			trembles.append(at)
			at += 3.0 + rng.randf() * 10.0
	_set_state(State.WAIT)
	if Fishing.catches.is_empty():
		_say("Pêche", "J'attends une touche", "Espace quand le flotteur s'enfonce, pas quand il frémit : trois appuis rapides. E pour ramener la ligne.")


func is_trembling() -> bool:
	if state != State.WAIT:
		return false
	for at in trembles:
		if t >= at and t < at + TREMBLE_TIME:
			return true
	return false


## Fin du geste : la ligne est ramenée, le héros rendu au joueur ; avec une annonce s'il y a lieu.
func stop(title := "", body := "") -> void:
	_set_state(State.IDLE)
	_ring_t = INF
	main.hero.frozen = false
	if not title.is_empty():
		_say("Pêche", title, body)


func _say(head: String, title: String, body: String) -> void:
	var notice: ExchangeNotice = main.interaction.notice
	if notice != null:
		notice.push_quest(head, title, body)


func _land() -> void:
	var inv := Inventory.hero()
	var with := Fishing.current_bait(inv)
	Fishing.lose_bait(inv)
	var item: String = FishDB.species(fish)["item"]
	if not inv.can_pick_up():
		stop("Relâché", "Je porte déjà bien trop lourd pour m'encombrer de ça.")
		return
	var grams := Fishing.roll_grams(fish, rng.randf())
	var first := Fishing.caught(fish) == 0
	inv.add(item, 1)
	var best := Fishing.note_catch(fish, grams)
	AquaBook.note_catch(fish, with)
	Facts.remember("peche:" + fish)  # les dialogues et les quêtes peuvent le lire
	stop()
	ExchangeNotice.announce({"gain": true, "id": item, "n": 1, "piastres": 0})
	if best:
		_say("Première prise" if first else "Ma plus belle", ItemDB.name_of(item), ItemDB.format_weight(grams))


func dig() -> void:
	var n := Fishing.dig(Inventory.hero(), rng.randf())
	if n > 0:
		main.day_night.advance(Fishing.DIG_HOURS)
		ExchangeNotice.announce({"gain": true, "id": Fishing.WORM, "n": n, "piastres": 0})


# --- Le temps --------------------------------------------------------------------------------

func _process(delta: float) -> void:
	if not held:
		step(delta)
	_refresh_ui()


func step(delta: float) -> void:
	_ring_t += delta
	if state == State.IDLE:
		return
	t += delta
	queue_redraw()
	match state:
		State.FLY:
			bob = from.lerp(goal, minf(t / FLY_TIME, 1.0)) - Vector2(0, sin(minf(t / FLY_TIME, 1.0) * PI) * 18.0)
			if t >= FLY_TIME:
				_splash()
		State.WAIT:
			bob += main.map.flow_at(_cell(bob)) * DRIFT * delta
			if Fishing.water_kind(main.map, _cell(bob)).is_empty() or bob.distance_to(main.hero.global_position) > LINE_MAX * main.map.cell:
				stop("Au bout de la ligne", "Le courant a emporté le flotteur : à relancer.")
			elif t >= bite_at:
				_ring()
				_set_state(State.BITE)
			elif t >= Fishing.GIVE_UP:
				stop("Rien ne mord", "Une autre eau, une autre heure, ou un appât ?")
		State.BITE:
			if t >= BITE_WINDOW:
				_miss("Il est parti")
		State.STRIKE:
			if t >= STRIKE_TIME:
				_miss("Décroché")
		State.HAUL:
			if t >= HAUL_TIME:
				_land()


func _miss(title: String) -> void:
	var with := Fishing.current_bait(Inventory.hero())
	Fishing.lose_bait(Inventory.hero())
	stop(title, "Je n'ai pas ferré à temps." if with.is_empty() else "L'appât est perdu : il fallait ferrer plus vite.")


func _ring() -> void:
	_ring_t = 0.0
	_ring_at = bob


# --- Entrées ---------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if event.is_action_released("fish"):
		release()
	if state == State.IDLE:
		if event.is_echo() or not event.is_pressed():
			return
		if event.is_action_pressed("fish") and press():
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("interact") and can_dig():
			dig()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion:
		return
	get_viewport().set_input_as_handled()  # ni sac, ni carte, ni pause la ligne à l'eau
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed("fish"):
		press()
	elif (event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel")) and state in [State.CHARGE, State.WAIT]:
		stop()


# --- Dessin ----------------------------------------------------------------------------------

func _pose() -> String:
	var d: String = main.hero.sprite.direction
	return "side" if d in ["left", "right"] else d


func _bent() -> bool:
	return state in [State.STRIKE, State.HAUL]


## Pointe de la canne, depuis les pieds du héros.
func tip() -> Vector2:
	var p: Array = _data()["rods"][_pose()]["tips"][1 if _bent() else 0]
	return Vector2(-p[0] if main.hero.sprite.direction == "right" else p[0], p[1])


func _draw() -> void:
	if state == State.IDLE:
		return
	var feet: Vector2 = main.hero.global_position.round()
	var r: Dictionary = _data()["rods"][_pose()]
	var sz := Vector2(r["size"][0], r["size"][1])
	var flip: float = -1.0 if main.hero.sprite.direction == "right" else 1.0
	# retournée autour du héros : le pixel x va en −x (d'où le décalage d'un pixel)
	draw_set_transform(feet + Vector2(1 if flip < 0 else 0, 0), 0.0, Vector2(flip, 1))
	draw_texture_rect_region(_tex[_pose()], Rect2(Vector2(r["offset"][0], r["offset"][1]), sz),
		Rect2(Vector2(sz.x if _bent() else 0.0, 0), sz))
	draw_set_transform(Vector2.ZERO)
	var tip_at := feet + tip()
	if state == State.CHARGE:
		_line(tip_at, tip_at + Vector2(0, 9), 0.0)
		_float(tip_at + Vector2(0, 12), 0)
		return
	if _ring_t < RING_TIME:
		var rg: Dictionary = _data()["rings"]
		var rs := Vector2(rg["frame"][0], rg["frame"][1])
		var f := int(_ring_t / RING_TIME * int(rg["frames"]))
		draw_texture_rect_region(_tex["rings"], Rect2(_ring_at.round() - (rs * 0.5).floor(), rs), Rect2(Vector2(f * rs.x, 0), rs))
	var at := bob.round()
	match state:
		State.FLY:
			_line(tip_at, at, 0.0)
			_float(at, 0)
		State.WAIT:
			var shake := is_trembling()
			at.y += 1.0 if (int(t * 12.0) % 2 == 0 if shake else sin(t * 2.2) > 0.6) else 0.0
			_line(tip_at, at - Vector2(0, 4), 10.0)
			_float(at, 1 if shake else 0)
		State.HAUL:
			var k := clampf(t / HAUL_TIME, 0.0, 1.0)
			var p := at.lerp(feet - Vector2(0, 14), k) - Vector2(0, sin(k * PI) * 14.0)
			_line(tip_at, p, 0.0)
			draw_texture(ItemDB.icon(FishDB.species(fish)["item"]), p.round() - Vector2(8, 4))
		_:
			_line(tip_at, at, 0.0)
			_float(at, 2)


func _float(at: Vector2, frame: int) -> void:
	var d: Dictionary = _data()["float"]
	var n := float(d["frame"])
	draw_texture_rect_region(_tex["float"], Rect2(at - Vector2(d["pivot"][0], d["pivot"][1]), Vector2(n, n)), Rect2(frame * n, 0, n, n))


## La ligne, pixel par pixel ; `sag` : de combien elle pend au milieu.
func _line(a: Vector2, b: Vector2, sag: float) -> void:
	var col := Color(Color(_data()["line"]), 0.8)
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y) + sag * 2.0)) + 1
	var last := Vector2.INF
	for i in n + 1:
		var k := float(i) / n
		var p := (a.lerp(b, k) + Vector2(0, sin(k * PI) * sag)).round()
		if p != last:
			draw_rect(Rect2(p, Vector2.ONE), col)
			last = p


func _refresh_ui() -> void:
	var cast_ok := can_cast()
	var dig_ok := can_dig()
	var screen := get_viewport().get_visible_rect().size
	var head: Vector2 = get_viewport().get_canvas_transform() * (main.hero.global_position - Vector2(0, 34))
	prompt.visible = false
	dig_prompt.visible = false
	if cast_ok:
		prompt.show_for("Lancer", head, screen, false, "Espace")
	elif state == State.STRIKE:
		prompt.show_for("Ferrer %d / %d" % [presses, STRIKE_PRESSES], head, screen, false, "Espace")
	if dig_ok:
		dig_prompt.show_for("Chercher des vers", head - Vector2(0, 19 if cast_ok else 0), screen)
	gauge.visible = state == State.CHARGE
	if gauge.visible:
		gauge.size = Vector2(58, 11)
		gauge.position = (head - Vector2(29, 14)).round()
		gauge.queue_redraw()


func _draw_gauge() -> void:
	gauge.draw_style_box(UiStyle.panel(), Rect2(Vector2.ZERO, gauge.size))
	gauge.draw_rect(Rect2(4, 4, 50, 3), UiStyle.color("shadow"))
	gauge.draw_rect(Rect2(4, 4, roundf(50.0 * power()), 3), UiStyle.color("accent"))
	gauge.draw_rect(Rect2(53, 3, 1, 5), UiStyle.color("text"))  # le sommet : huit cases
