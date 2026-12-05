# version 0.12.1
extends Node2D
## Scène principale : construit le monde à partir d'une carte texte.
##
## Mode capture (utilisé par la CI et par Claude pour « voir » le jeu) :
##   godot --path game --rendering-driver opengl3 -- --capture=out.png [--phase=2] [--at=x,y] [--frames=20]
##     [--map=res://maps/bac_a_sable.txt] [--overview] [--hour=18.5] [--debug] [--collisions] [--no-ambience]
##     [--face=up] [--interact] [--talk=e,1]
## --map charge une autre carte que la carte par défaut ; --overview photographie la carte
## entière à l'échelle 1 (plusieurs vues assemblées, héros masqué) au lieu d'un seul écran.
## Le temps est arrêté en mode capture (heure fixe). --phase : 0 jour, 1 crépuscule, 2 nuit, 3 aube.
## --face tourne le héros (up, down, left, right) ; --interact ouvre la boîte de la cible (E).
## --talk enchaîne ensuite des gestes dans la conversation : « e » = E (continuer), un chiffre
## = choisir cette réponse (1 = la première) ; le texte est montré entièrement écrit.
## --hour règle une heure précise (0 à 24) au lieu d'un moment ; --no-ambience coupe les effets d'ambiance ; --debug ouvre le menu de débogage (B) ; --collisions affiche les formes de collision.

const DEFAULT_MAP := "res://maps/auberge.txt"

## Carte imposée avant l'entrée dans l'arbre (tests). Sinon DEFAULT_MAP.
var map_override: MapData
var map: MapData
var ground: Ground
var water: WaterBody
var cliffs: CliffBody
var world: Node2D
var hero: Hero
var day_night: DayNight
var clock: ClockHud
var ambience: Ambience
var camera: Camera2D
var debug_menu: DebugMenu
var interaction: Interaction


func _ready() -> void:
	var args := _user_args()
	var path: String = args.get("map", DEFAULT_MAP)
	load_map(map_override if map_override else MapData.load_file(path))
	_handle_capture_args(args)


func _user_args() -> Dictionary:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	return args


func load_map(m: MapData) -> void:
	for e in m.errors:
		push_error("Carte : " + e)
	for c in get_children():
		c.queue_free()
	map = m
	ground = Ground.new()
	add_child(ground)
	ground.setup(m)
	water = WaterBody.new()
	add_child(water)
	water.setup(m)
	cliffs = CliffBody.new()
	add_child(cliffs)
	cliffs.setup(m)
	world = Node2D.new()
	world.name = "World"
	world.y_sort_enabled = true
	add_child(world)
	hero = Hero.new()
	world.add_child(hero)
	hero.position = m.cell_to_feet(m.spawn)
	for o: Dictionary in m.objects:
		var node: Node2D
		if o["kind"] == "prop":
			var p := Prop.new()
			p.setup(o["name"])
			p.place(m.id, o["cell"], str(m.contents.get(o["cell"], "")))
			node = p
		elif o["kind"] == "building":
			var b := Building.new()
			b.setup(o["name"])
			b.watched = hero
			node = b
		else:
			var n := Npc.new()
			n.setup(o["name"])
			n.target = hero
			node = n
		node.position = m.cell_to_feet(o["cell"])
		world.add_child(node)
	# Ponton (M2-3b) : une planche à plat par case `=` du terrain.
	for t: Dictionary in m.pier_tiles():
		var jp := Prop.new()
		jp.setup(t["name"])
		jp.position = m.cell_to_feet(t["cell"])
		world.add_child(jp)
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(m.size_px().x)
	camera.limit_bottom = int(m.size_px().y)
	hero.add_child(camera)
	day_night = DayNight.new()
	add_child(day_night)
	clock = ClockHud.new()
	clock.setup(day_night)
	add_child(clock)
	# Ambiance (M1-9) : ombres de nuages et lucioles, dessinées par-dessus le monde.
	ambience = Ambience.new()
	add_child(ambience)
	ambience.setup(m, ground, day_night)
	interaction = Interaction.new()
	interaction.setup(hero, day_night)
	add_child(interaction)
	debug_menu = DebugMenu.new()
	debug_menu.setup(self)
	add_child(debug_menu)


func _handle_capture_args(args: Dictionary) -> void:
	if not args.has("capture"):
		return
	debug_menu.set_time_speed(0.0)  # heure fixe pendant une capture
	if args.has("phase"):
		day_night.set_phase(int(args["phase"]))
	if args.has("hour"):
		day_night.set_hour(float(args["hour"]))
	if args.has("no-ambience"):
		ambience.set_enabled(false)
	if args.has("debug"):
		debug_menu.toggle()
	if args.has("collisions"):
		debug_menu.set_show_collisions(true)
	if args.has("at"):
		var xy: PackedStringArray = args["at"].split(",")
		hero.position = Vector2(float(xy[0]), float(xy[1]))
	if args.has("face"):
		hero.sprite.direction = args["face"]
	if args.has("interact"):
		for i in 3:
			await get_tree().physics_frame
		interaction.activate()
		for t in str(args.get("talk", "")).split(",", false):
			interaction.box.reveal()
			if t == "e":
				interaction.advance()
			else:
				interaction.choose(int(t) - 1)
		interaction.box.reveal()
	var frames := int(args.get("frames", "20"))
	var img: Image
	if args.has("overview"):
		img = await _overview(frames)
	else:
		camera.reset_smoothing()
		for i in frames:
			await get_tree().process_frame
		img = get_viewport().get_texture().get_image()
	var err := img.save_png(args["capture"])
	print("capture %s -> %s" % [args["capture"], error_string(err)])
	get_tree().quit(0 if err == OK else 1)


## Photographie la carte entière : la caméra parcourt la carte vue par vue, chaque vue est
## recopiée à sa place dans une grande image. Le héros est masqué (sa caméra reste active).
func _overview(frames: int) -> Image:
	for c in hero.get_children():
		if c is CanvasItem:
			c.visible = false
	hero.set_physics_process(false)
	clock.visible = false
	interaction.visible = false
	var view := get_viewport().get_visible_rect().size
	var full := Vector2i(map.size_px())
	var out: Image = null
	var y := 0.0
	while true:
		var x := 0.0
		while true:
			var tl := Vector2(minf(x, full.x - view.x), minf(y, full.y - view.y)).max(Vector2.ZERO)
			hero.position = tl + view * 0.5
			camera.reset_smoothing()
			for i in frames:
				await get_tree().process_frame
			var shot := get_viewport().get_texture().get_image()
			if out == null:
				out = Image.create(full.x, full.y, false, shot.get_format())
			# La texture du viewport peut être agrandie (fenêtre 2×) : on la ramène à l'échelle 1.
			if shot.get_size() != Vector2i(view):
				shot.resize(int(view.x), int(view.y), Image.INTERPOLATE_NEAREST)
			out.blit_rect(shot, Rect2i(Vector2i.ZERO, Vector2i(view)), Vector2i(tl))
			if x + view.x >= full.x:
				break
			x += view.x
		if y + view.y >= full.y:
			break
		y += view.y
	return out
