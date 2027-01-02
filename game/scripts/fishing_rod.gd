# version 0.2.0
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
## - **STRIKE** : trois appuis en tout (plus pour un gros), le dernier au plus une seconde après le premier ;
## - **FIGHT** (M4-6b) : on ramène par appuis, la canne à l'opposé du poisson (`FishFight`) ; la ligne peut
##   casser, et se renoue d'un Espace si l'on a du crin ;
## - **HAUL** : le poisson vient à la main.
##
## La canne penche en travers de la ligne : face au lac à gauche ou à droite de l'écran, haut et bas la
## penchent comme on le voit ; gauche et droite marchent aussi, comptées depuis le héros.
##
## Le héros ne marche pas pendant ce temps, mais l'heure tourne. E ou Échap ramène la ligne. Dernier
## enfant de la scène principale : il lit les touches avant les écrans, et les garde pour lui tant
## qu'on pêche.

enum State { IDLE, CHARGE, FLY, WAIT, BITE, STRIKE, FIGHT, HAUL }

const CHARGE_TIME := 1.2
const CAST_MIN := 2.0
const CAST_MAX := 8.0
## Ligne dehors, au plus, en cases : au-delà le courant a tout emporté, il faut relancer.
const LINE_MAX := 10.0
const FLY_TIME := 0.4
const BITE_WINDOW := 0.8
const STRIKE_TIME := 1.0
## Chaque appui au-delà de trois donne un quart de seconde de plus.
const STRIKE_MORE := 0.25
const TREMBLE_TIME := 0.5
const HAUL_TIME := 0.7
const RING_TIME := 0.9
## Dérive au torrent, en pixels par seconde.
const DRIFT := 5.0
## Écart du poisson de chaque côté de la ligne, et vitesse à laquelle il y va (pixels, pixels par seconde).
const SWAY := 18.0
const SWAY_SPEED := 45.0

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
## Poids du poisson qui a mordu, en grammes ; appuis qu'il faut pour le ferrer.
var grams := 0
var needed := 3
var fight: FishFight
## Écart du poisson, et où il était au ferrage : loin devant, et de travers (le courant).
var sway := 0.0
var _ahead := 0.0
var _across := 0.0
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
	for k: String in ["float", "rings", "shadow"]:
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
			if Fishing.broken:
				_mend()
				return true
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
			grams = Fishing.roll_grams(fish, rng.randf())
			needed = Fishing.strike_presses(grams)
			_set_state(State.STRIKE)
		State.STRIKE:
			presses += 1
			if presses >= needed:
				_ring()
				if FishFight.needed(fish):
					_start_fight()
				else:
					_set_state(State.HAUL)
			queue_redraw()
		State.FIGHT:
			fight.pull()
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


func _mend() -> void:
	if Fishing.mend(Inventory.hero()):
		main.day_night.advance(Fishing.KNOT_HOURS)
		_say("Pêche", "Ligne renouée", "Encore %d nœuds dans la mèche." % Fishing.knots if Fishing.knots > 1 else "La mèche de crin est presque finie.")
	else:
		_say("Pêche", "La ligne est cassée", "Il me faudrait une mèche de crin. Le palefrenier de l'auberge en a sûrement.")


# --- Le combat (M4-6b) -------------------------------------------------------------------------

## Travers de la ligne, à l'écran : vers le bas si l'on regarde de côté, vers la droite sinon.
func across() -> Vector2:
	return Vector2.DOWN if main.hero.facing().x != 0.0 else Vector2.RIGHT


func _start_fight() -> void:
	var d: Vector2 = bob - main.hero.reach_center()
	_ahead = d.dot(main.hero.facing())
	_across = d.dot(across())
	sway = 0.0
	fight = FishFight.new(fish, grams, d.length(), rng)
	_set_state(State.FIGHT)
	if Books.state_of(AquaBook.line(fish, "combat")) == 0:
		_say("Pêche", "Il se défend", "Espace ramène et tend la ligne : au rouge, elle casse. La canne à l'opposé du poisson le fatigue (flèches).")


## Canne penchée d'après les touches : −1, 0 ou 1 le long de `across()`.
func read_lean() -> int:
	var lr := Input.get_axis("move_left", "move_right")
	var f: Vector2 = main.hero.facing()
	if f.x == 0.0:
		return signi(roundi(lr))
	var ud := Input.get_axis("move_up", "move_down")
	return signi(roundi(ud if ud != 0.0 else lr * f.x))  # la gauche du héros : en bas s'il regarde à gauche


## Où est le poisson : la ligne raccourcit vers le héros, l'écart du courant se résorbe avec elle.
func _move_fish(delta: float) -> void:
	sway = move_toward(sway, fight.side * SWAY * (0.3 + 0.7 * fight.freshness()), SWAY_SPEED * (0.4 + 0.6 * fight.freshness()) * delta)
	var k := fight.dist / maxf(fight.dist_max - FishFight.RUN_MAX, 1.0)
	var f: Vector2 = main.hero.facing()
	var base: Vector2 = main.hero.reach_center() + across() * _across * k
	var tight := clampf(k * 1.5, 0.2, 1.0)  # près du bord, il a moins de place
	for a: float in [_ahead * k, 24.0]:
		for s: float in [sway * tight, 0.0]:
			var p: Vector2 = base + f * a + across() * s
			if not Fishing.water_kind(main.map, _cell(p)).is_empty():
				bob = p
				return


func _break() -> void:
	var inv := Inventory.hero()
	Fishing.break_line(inv)
	stop("La ligne a cassé", "Elle était trop tendue." if Fishing.can_mend(inv) else "Il me faudra du crin pour la renouer.")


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
	fight = null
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
		if state == State.FIGHT:
			fight.lean = read_lean()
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
			if t >= STRIKE_TIME + STRIKE_MORE * (needed - 3):
				_miss("Décroché")
		State.FIGHT:
			var side := fight.side
			match fight.step(delta):
				FishFight.Result.BROKEN:
					_break()
				FishFight.Result.CAUGHT:
					_ring()
					_set_state(State.HAUL)
				_:
					_move_fish(delta)
					if fight.side != side:
						_ring()  # une ruade fait des ronds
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


## Image de la canne : 0 tenue, 1 pliée, 2 et 3 penchée (haut ou gauche, bas ou droite).
func _rod_frame() -> int:
	if state == State.FIGHT:
		return [2, 1, 3][fight.lean + 1]
	return 1 if state in [State.STRIKE, State.HAUL] else 0


## Pointe de la canne, depuis les pieds du héros.
func tip() -> Vector2:
	var p: Array = _data()["rods"][_pose()]["tips"][_rod_frame()]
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
		Rect2(Vector2(sz.x * _rod_frame(), 0), sz))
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
		State.FIGHT:
			_shadow(at)
			_line(tip_at, at, 6.0 * (1.0 - minf(fight.tension / FishFight.YELLOW, 1.0)))
		State.HAUL:
			var k := clampf(t / HAUL_TIME, 0.0, 1.0)
			var p := at.lerp(feet - Vector2(0, 14), k) - Vector2(0, sin(k * PI) * 14.0)
			_line(tip_at, p, 0.0)
			draw_texture(ItemDB.icon(FishDB.species(fish)["item"]), p.round() - Vector2(8, 4))
		_:
			_line(tip_at, at, 0.0)
			_float(at, 2)


## L'ombre du poisson : elle bat plus lentement quand il fatigue.
func _shadow(at: Vector2) -> void:
	var d: Dictionary = _data()["shadow"]
	var n := float(d["frame"])
	var beat := int(t * lerpf(2.0, 9.0, fight.freshness())) % 2
	var big := 2 if grams >= Fishing.MORE_PRESSES[0] else 0
	var row := 0 if across() == Vector2.RIGHT else 1
	# il nage vers son côté : la tête devant, retournée au besoin
	draw_set_transform(at, 0.0, Vector2(fight.side if row == 0 else 1, fight.side if row == 1 else 1))
	draw_texture_rect_region(_tex["shadow"], Rect2(Vector2(-n, -n) * 0.5, Vector2(n, n)), Rect2((big + beat) * n, row * n, n, n), Color(1, 1, 1, 0.85))
	draw_set_transform(Vector2.ZERO)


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
	if cast_ok and Fishing.broken:
		prompt.show_for("Renouer la ligne", head, screen, not Fishing.can_mend(Inventory.hero()), "Espace")
	elif cast_ok:
		prompt.show_for("Lancer", head, screen, false, "Espace")
	elif state == State.STRIKE:
		prompt.show_for("Ferrer %d / %d" % [presses, needed], head, screen, false, "Espace")
	if dig_ok:
		dig_prompt.show_for("Chercher des vers", head - Vector2(0, 19 if cast_ok else 0), screen)
	gauge.visible = state in [State.CHARGE, State.FIGHT]
	if gauge.visible:
		gauge.size = Vector2(58, 11)
		# sous les pieds quand il regarde vers le haut : la ligne et le poisson sont au-dessus de lui
		gauge.position = (head + (Vector2(-29, 40) if main.hero.sprite.direction == "up" else Vector2(-29, -14))).round()
		gauge.queue_redraw()


func _draw_gauge() -> void:
	gauge.draw_style_box(UiStyle.panel(), Rect2(Vector2.ZERO, gauge.size))
	gauge.draw_rect(Rect2(4, 4, 50, 3), UiStyle.color("shadow"))
	if state == State.FIGHT:
		var col := "danger" if fight.is_red() else "accent" if fight.tension >= FishFight.YELLOW else "good"
		gauge.draw_rect(Rect2(4, 4, roundf(50.0 * fight.tension), 3), UiStyle.color(col))
		gauge.draw_rect(Rect2(4 + 50 * FishFight.RED, 3, 1, 5), UiStyle.color("danger"))  # au-delà, elle casse
		return
	gauge.draw_rect(Rect2(4, 4, roundf(50.0 * power()), 3), UiStyle.color("accent"))
	gauge.draw_rect(Rect2(53, 3, 1, 5), UiStyle.color("text"))  # le sommet : huit cases
