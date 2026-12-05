# version 0.4.0
extends Node2D
## Scène principale : construit le monde à partir d'une carte texte.
##
## Mode capture (utilisé par la CI et par Claude pour « voir » le jeu) :
##   godot --path game --rendering-driver opengl3 -- --capture=out.png [--phase=2] [--at=x,y] [--frames=20]

const DEFAULT_MAP := "res://maps/bac_a_sable.txt"

## Carte imposée avant l'entrée dans l'arbre (tests). Sinon DEFAULT_MAP.
var map_override: MapData
var map: MapData
var ground: Ground
var water: WaterBody
var cliffs: CliffBody
var world: Node2D
var hero: Hero
var day_night: DayNight
var camera: Camera2D


func _ready() -> void:
	load_map(map_override if map_override else MapData.load_file(DEFAULT_MAP))
	_handle_capture_args()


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
			node = p
		elif o["kind"] == "building":
			var b := Building.new()
			b.setup(o["name"])
			node = b
		else:
			var n := Npc.new()
			n.setup(o["name"])
			n.target = hero
			node = n
		node.position = m.cell_to_feet(o["cell"])
		world.add_child(node)
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(m.size_px().x)
	camera.limit_bottom = int(m.size_px().y)
	hero.add_child(camera)
	day_night = DayNight.new()
	add_child(day_night)


func _handle_capture_args() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	if not args.has("capture"):
		return
	if args.has("phase"):
		day_night.set_phase(int(args["phase"]))
	if args.has("at"):
		var xy: PackedStringArray = args["at"].split(",")
		hero.position = Vector2(float(xy[0]), float(xy[1]))
	camera.reset_smoothing()
	for i in int(args.get("frames", "20")):
		await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	var err := img.save_png(args["capture"])
	print("capture %s -> %s" % [args["capture"], error_string(err)])
	get_tree().quit(0 if err == OK else 1)
