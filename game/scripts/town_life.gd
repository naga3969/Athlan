# version 0.1.0
class_name TownLife
extends Node2D
## Vie des PNJ de la carte courante (M2-7) : chaque PNJ suit son emploi du temps (Townsfolk).
## À chaque nouvelle tranche :
## - le PNJ est sur cette carte et va ailleurs sur la carte : il y marche ; s'il est hors de vue et
##   sa destination aussi, il y saute directement ;
## - il va sur une autre carte : il marche jusqu'au seuil de la porte qui y mène et la franchit
##   (il quitte la carte) ; hors de vue, ou sans porte directe, il saute ;
## - il n'est pas sur cette carte et vient ici : il entre par la porte qui mène à la carte d'où il
##   vient, puis marche ; sans porte directe, il apparaît à destination ;
## - il n'est ni ici ni en route vers ici : seul son état change (Townsfolk.states).
## Un PNJ qui franchit une porte arrive sur le seuil de la porte d'en face et finit son trajet
## quand le héros charge cette carte. Les portes à plusieurs étapes (carte → carte → carte) ne
## sont pas suivies : le PNJ saute.
## Dessine aussi, sur demande du menu de débogage, le chemin des PNJ (Townsfolk.show_paths).

## Marge autour de l'écran pour décider qu'un lieu est « hors de vue » (px).
const VIEW_MARGIN := 24.0
const PATH_COLOR := Color("#f0c070")
const MAP_DIR := "res://maps/"

var map: MapData
var grid: WalkGrid
var world: Node2D
var hero: Node2D
var day_night: DayNight
var doors: Array[Door] = []
## PNJ présents sur la carte, par nom au manifeste.
var npcs: Dictionary = {}


func setup(m: MapData, p_world: Node2D, p_hero: Node2D, dn: DayNight, p_doors: Array[Door]) -> void:
	name = "TownLife"
	map = m
	world = p_world
	hero = p_hero
	day_night = dn
	doors = p_doors
	z_index = 50
	grid = WalkGrid.new(m)
	for npc_name: String in Townsfolk.schedules():
		if not Townsfolk.manages(npc_name, m.id):
			continue
		var st := Townsfolk.state(npc_name, dn.hour)
		if st["map"] == m.id:
			var n := _spawn(npc_name, st["cell"])
			if st["hidden"]:
				n.set_hidden(true)
			elif not st["arrived"]:
				_route(n)
			else:
				_settle(n)
		elif not st["arrived"]:
			# En route ailleurs vers cette carte (il était sur une carte qu'on a quittée) : il arrive.
			var e: Dictionary = Townsfolk.schedule(npc_name).entries[st["slot"]]
			if e["map"] == m.id:
				_arrive_from(npc_name, st["map"], e)


func _process(_delta: float) -> void:
	if Townsfolk.show_paths:
		queue_redraw()
	if Townsfolk.hold or map == null:
		return
	var h := day_night.hour
	for npc_name: String in Townsfolk.schedules():
		if not Townsfolk.manages(npc_name, map.id):
			continue
		var s := Townsfolk.schedule(npc_name)
		var st := Townsfolk.state(npc_name, h)
		var i := s.index_at(h)
		if st["slot"] != i:
			start_slot(npc_name, i)


## Le PNJ commence la tranche `i` de son emploi du temps.
func start_slot(npc_name: String, i: int) -> void:
	var s := Townsfolk.schedule(npc_name)
	var st := Townsfolk.state(npc_name, day_night.hour)
	var e: Dictionary = s.entries[i]
	var from_map: String = st["map"]
	st["slot"] = i
	st["arrived"] = false
	var n: Npc = npcs.get(npc_name)
	if n != null:
		if n.asleep:
			n.set_hidden(false)
			st["hidden"] = false
		if not in_view(n.position) and (e["map"] != map.id or not in_view(map.cell_to_feet(e["cell"]))):
			_jump(n, e)
		else:
			_route(n)
		return
	if e["map"] != map.id:
		_jump_away(npc_name, e)
		return
	_arrive_from(npc_name, from_map, e)


## Il vient d'une autre carte : il entre par la porte qui en vient, sinon il apparaît sur place.
func _arrive_from(npc_name: String, from_map: String, e: Dictionary) -> void:
	var st := Townsfolk.state(npc_name, day_night.hour)
	st["map"] = map.id
	st["hidden"] = false
	var door := _door_to(from_map)
	if door != null:
		st["cell"] = door.sill
		var n := _spawn(npc_name, door.sill)
		n.sprite.direction = CharacterSprite.direction_from(Vector2(door.sill - door.cell))
		_route(n)
	else:
		st["cell"] = e["cell"]
		_settle(_spawn(npc_name, e["cell"]))


## Vrai si un point du monde est à l'écran (autour du héros, que la caméra suit), à la marge près.
func in_view(p: Vector2) -> bool:
	if hero == null:
		return false
	var half := get_viewport_rect().size * 0.5 + Vector2.ONE * VIEW_MARGIN
	return Rect2(hero.position - half, half * 2.0).has_point(p)


## Garde l'état des PNJ présents (avant de quitter la carte).
func save_states() -> void:
	if map == null:
		return
	for npc_name: String in npcs:
		var n: Npc = npcs[npc_name]
		if not is_instance_valid(n):
			continue
		var st: Dictionary = Townsfolk.states.get(npc_name, {})
		if st.is_empty() or st["map"] != map.id:
			continue
		st["cell"] = n.cell()
		st["hidden"] = n.asleep


func _spawn(npc_name: String, c: Vector2i) -> Npc:
	var n := Npc.new()
	n.setup(npc_name)
	n.target = hero
	n.grid = grid
	n.day_night = day_night
	n.position = map.cell_to_feet(c)
	n.arrived.connect(_on_arrived)
	world.add_child(n)
	npcs[npc_name] = n
	return n


## Met le PNJ en route vers le lieu de sa tranche (ou vers la porte qui y mène).
func _route(n: Npc) -> void:
	var st := Townsfolk.state(n.npc_name, day_night.hour)
	var e: Dictionary = Townsfolk.schedule(n.npc_name).entries[st["slot"]]
	n.rest_direction = e["facing"]
	n.exit_door = null
	if e["map"] == map.id:
		if not n.go(e["cell"]):
			push_warning("PNJ %s : pas de chemin vers %s" % [n.npc_name, e["cell"]])
			_jump(n, e)
		return
	var door := _door_to(e["map"], n)
	if door == null:
		_jump(n, e)
		return
	n.exit_door = door
	if not n.go(door.sill):
		_jump(n, e)


## Arrivé sur le lieu de la tranche, ou sur le seuil d'une porte à franchir.
func _on_arrived(n: Npc) -> void:
	var st := Townsfolk.state(n.npc_name, day_night.hour)
	if n.exit_door != null:
		var link := n.exit_door.link
		n.exit_door = null
		st["map"] = link["map"]
		# Seuil de la porte d'arrivée : il finira son trajet si le héros le rejoint.
		var other := MapData.load_file(MAP_DIR + str(link["map"]) + ".txt")
		st["cell"] = other.threshold(link["door"]) if other.errors.is_empty() else link["door"]
		_remove(n)
		return
	_settle(n)


## Le PNJ est arrivé : regard de la tranche, caché s'il le faut.
func _settle(n: Npc) -> void:
	var st := Townsfolk.state(n.npc_name, day_night.hour)
	var e: Dictionary = Townsfolk.schedule(n.npc_name).entries[st["slot"]]
	st["cell"] = n.cell()
	st["arrived"] = true
	n.rest_direction = e["facing"]
	n.sprite.direction = e["facing"]
	if e["hide"]:
		n.set_hidden(true)
		st["hidden"] = true


## Saut direct (hors de vue) : sur cette carte, le PNJ est posé à destination ; ailleurs, il la quitte.
func _jump(n: Npc, e: Dictionary) -> void:
	n.walk_path.clear()
	n.exit_door = null
	if e["map"] == map.id:
		n.position = map.cell_to_feet(e["cell"])
		_settle(n)
	else:
		_remove(n)
		_jump_away(n.npc_name, e)


func _jump_away(npc_name: String, e: Dictionary) -> void:
	var st := Townsfolk.state(npc_name, day_night.hour)
	st["map"] = e["map"]
	st["cell"] = e["cell"]
	st["arrived"] = true
	st["hidden"] = e["hide"]


func _remove(n: Npc) -> void:
	npcs.erase(n.npc_name)
	n.queue_free()


## Porte de cette carte qui mène à `map_id` ; s'il y en a plusieurs, la plus proche du PNJ `n`.
func _door_to(map_id: String, n: Npc = null) -> Door:
	var best: Door = null
	var best_len := INF
	for d in doors:
		if not is_instance_valid(d) or d.link.get("map", "") != map_id:
			continue
		var length := 0.0
		if n != null:
			var p := grid.find(n.cell(), d.sill)
			if p.is_empty() and n.cell() != d.sill:
				continue
			length = p.size()
		if length < best_len:
			best = d
			best_len = length
	return best


func _draw() -> void:
	if not Townsfolk.show_paths:
		return
	for npc_name: String in npcs:
		var n: Npc = npcs[npc_name]
		if not is_instance_valid(n) or n.asleep:
			continue
		var pts := PackedVector2Array([n.position])
		pts.append_array(PackedVector2Array(n.walk_path))
		if pts.size() > 1:
			draw_polyline(pts, PATH_COLOR, 1.0)
			draw_rect(Rect2(pts[pts.size() - 1] - Vector2(2, 2), Vector2(4, 4)), PATH_COLOR)
		draw_circle(n.position, 1.5, PATH_COLOR)
