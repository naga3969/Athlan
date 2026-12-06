# version 0.4.0
class_name DebugMenu
extends CanvasLayer
## Menu de débogage (M1-4b) : B (provisoire) l'ouvre et le ferme,
## en jeu comme dans la version web. Il sert à tester ce qui est en place :
## heure du jour et vitesse du temps, passe-muraille, vitesse du héros,
## téléportation aux points d'intérêt de la carte, affichage des collisions,
## effets d'ambiance (M1-9 : nuages, lucioles, herbe, fumée) pour mesurer leur coût,
## chemin des PNJ (M2-7 : trait jaune jusqu'à leur destination).
## Les commandes ne prennent pas le focus clavier : les flèches et ZQSD restent au héros.
## Chaque réglage est aussi une méthode publique (utilisée par les tests).

const FONT_SIZE := 8
const HOUR_STEP := 0.25

var main: Node2D
var panel: PanelContainer
var info: Label
var hour_slider: HSlider
var hour_label: Label
var speed_slider: HSlider
var speed_label: Label
var time_slider: HSlider
var time_label: Label
var ghost_box: Button
var collisions_box: Button
var ambience_box: Button
var paths_box: Button
var _syncing := false


func setup(m: Node2D) -> void:
	main = m


func _ready() -> void:
	name = "DebugMenu"
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	panel.visible = false
	main.day_night.hour_changed.connect(_on_hour_changed)
	main.day_night.day_changed.connect(func(_d: int) -> void: _on_hour_changed(main.day_night.hour))
	_on_hour_changed(main.day_night.hour)


func is_open() -> bool:
	return panel.visible


func toggle() -> void:
	panel.visible = not panel.visible


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_menu"):
		toggle()
		get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if not panel.visible or main.hero == null:
		return
	var p: Vector2 = main.hero.position
	var c := Vector2i(int(p.x) / main.map.cell, int(p.y) / main.map.cell)
	info.text = "Position %d, %d — case %d, %d\n%d images/s" % [p.x, p.y, c.x, c.y, Engine.get_frames_per_second()]
	info.text += npc_report()


## Où en est chaque PNJ qui a un emploi du temps (M2-7) : une ligne par PNJ.
func npc_report() -> String:
	var out := ""
	for n: String in Townsfolk.states:
		var st: Dictionary = Townsfolk.states[n]
		var s := Townsfolk.schedule(n)
		if s == null or st["slot"] < 0:
			continue
		var e: Dictionary = s.entries[st["slot"]]
		var where := "arrivé" if st["arrived"] else "en route"
		out += "\n%s : %s (%s, %s %d,%d)" % [AssetsDB.character(n).get("interact", {}).get("name", n), e["action"], where, st["map"], st["cell"].x, st["cell"].y]
	return out


# --- Réglages -----------------------------------------------------------------

func set_hour(h: float) -> void:
	main.day_night.set_hour(h)


## Vitesse du temps en minutes de jeu par seconde réelle (0 = arrêté).
func set_time_speed(minutes_per_second: float) -> void:
	main.day_night.time_speed = minutes_per_second / 60.0
	_syncing = true
	time_slider.value = minutes_per_second
	_syncing = false
	if minutes_per_second == 0.0:
		time_label.text = "Temps : arrêté"
	else:
		var normal := is_equal_approx(minutes_per_second, DayNight.NORMAL_SPEED * 60.0)
		time_label.text = "Temps : %d min/s%s" % [minutes_per_second, " (normal)" if normal else ""]


func set_hero_speed(factor: float) -> void:
	main.hero.speed_factor = factor
	_syncing = true
	speed_slider.value = factor
	_syncing = false
	speed_label.text = "Vitesse du héros : ×%s" % String.num(factor, 1)


func set_ghost(on: bool) -> void:
	main.hero.ghost = on
	ghost_box.set_pressed_no_signal(on)


func set_show_collisions(on: bool) -> void:
	get_tree().debug_collisions_hint = on
	collisions_box.set_pressed_no_signal(on)
	# Les formes ne se redessinent pas d'elles-mêmes quand l'option change.
	for n in get_tree().root.find_children("*", "CollisionShape2D", true, false):
		(n as CanvasItem).queue_redraw()


func set_ambience(on: bool) -> void:
	main.ambience.set_enabled(on)
	ambience_box.set_pressed_no_signal(on)


func set_show_paths(on: bool) -> void:
	Townsfolk.show_paths = on
	paths_box.set_pressed_no_signal(on)
	if main.town:
		main.town.queue_redraw()


func teleport(cell: Vector2i) -> void:
	main.hero.position = main.map.cell_to_feet(cell)
	main.camera.reset_smoothing()


# --- Construction du panneau ----------------------------------------------------

func _build() -> void:
	panel = PanelContainer.new()
	panel.position = Vector2(4, 4)
	panel.theme = _theme()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Débogage (B pour fermer)"
	title.add_theme_color_override("font_color", Color("#f0c070"))
	box.add_child(title)
	info = Label.new()
	box.add_child(info)

	hour_label = Label.new()
	box.add_child(hour_label)
	hour_slider = _slider(0.0, 24.0, HOUR_STEP, func(v: float) -> void: set_hour(v))
	box.add_child(hour_slider)
	var phases := HBoxContainer.new()
	box.add_child(phases)
	for i in [3, 0, 1, 2]:  # dans l'ordre de la journée : aube, jour, crépuscule, nuit
		var label: String = DayNight.PHASES[i]["label"]
		phases.add_child(_button(label.capitalize(), main.day_night.set_phase.bind(i)))

	time_label = Label.new()
	box.add_child(time_label)
	time_slider = _slider(0.0, 120.0, 1.0, func(v: float) -> void: set_time_speed(v))
	box.add_child(time_slider)
	var speeds := HBoxContainer.new()
	box.add_child(speeds)
	speeds.add_child(_button("Arrêt", set_time_speed.bind(0.0)))
	speeds.add_child(_button("Normal", set_time_speed.bind(DayNight.NORMAL_SPEED * 60.0)))
	speeds.add_child(_button("×30", set_time_speed.bind(30.0)))

	speed_label = Label.new()
	box.add_child(speed_label)
	speed_slider = _slider(0.5, 4.0, 0.5, func(v: float) -> void: set_hero_speed(v))
	box.add_child(speed_slider)

	var toggles := HBoxContainer.new()
	box.add_child(toggles)
	ghost_box = _check("Passe-muraille", set_ghost)
	toggles.add_child(ghost_box)
	collisions_box = _check("Collisions", set_show_collisions)
	toggles.add_child(collisions_box)
	ambience_box = _check("Ambiance", set_ambience)
	toggles.add_child(ambience_box)
	var toggles2 := HBoxContainer.new()
	box.add_child(toggles2)
	paths_box = _check("Chemins des PNJ", set_show_paths)
	toggles2.add_child(paths_box)

	var go := Label.new()
	go.text = "Aller à :"
	box.add_child(go)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)
	box.add_child(grid)
	for poi: Dictionary in main.map.points_of_interest():
		grid.add_child(_button(poi["name"], teleport.bind(poi["cell"])))

	set_time_speed(main.day_night.time_speed * 60.0)
	set_hero_speed(main.hero.speed_factor)
	set_ghost(main.hero.ghost)
	collisions_box.set_pressed_no_signal(get_tree().debug_collisions_hint)
	ambience_box.set_pressed_no_signal(main.ambience.enabled)
	paths_box.set_pressed_no_signal(Townsfolk.show_paths)


func _on_hour_changed(h: float) -> void:
	var dn: DayNight = main.day_night
	hour_label.text = "Jour %d (n° %d) — %s (%s)" % [dn.weekday(), dn.day, DayNight.format_hour(h), DayNight.PHASES[dn.phase]["label"]]
	_syncing = true
	hour_slider.value = h
	_syncing = false


func _theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = FONT_SIZE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.07, 0.06, 0.85)
	bg.border_color = Color("#6b5a44")
	bg.set_border_width_all(1)
	bg.set_content_margin_all(4)
	t.set_stylebox("panel", "PanelContainer", bg)
	var btn := StyleBoxFlat.new()
	btn.bg_color = Color(0.25, 0.21, 0.17)
	btn.set_content_margin_all(2)
	btn.content_margin_left = 4
	btn.content_margin_right = 4
	var hover := btn.duplicate()
	hover.bg_color = Color(0.38, 0.31, 0.22)
	t.set_stylebox("normal", "Button", btn)
	t.set_stylebox("hover", "Button", hover)
	var on := btn.duplicate()
	on.bg_color = Color(0.62, 0.45, 0.18)
	t.set_stylebox("pressed", "Button", on)
	t.set_stylebox("hover_pressed", "Button", on)
	return t


func _slider(lo: float, hi: float, step: float, on_change: Callable) -> HSlider:
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.custom_minimum_size = Vector2(140, 8)
	s.focus_mode = Control.FOCUS_NONE
	s.value_changed.connect(func(v: float) -> void:
		if not _syncing:
			on_change.call(v))
	return s


func _button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(on_press)
	return b


## Bouton à bascule (plus compact qu'une case à cocher à cette taille d'écran) : allumé = doré.
func _check(text: String, on_toggle: Callable) -> Button:
	var c := Button.new()
	c.toggle_mode = true
	c.text = text
	c.focus_mode = Control.FOCUS_NONE
	c.toggled.connect(on_toggle)
	return c
