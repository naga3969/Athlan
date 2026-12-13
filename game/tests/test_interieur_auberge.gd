# version 0.1.1
extends TestCase
## Intérieur de l'auberge (M2-6) : mobilier, cuisine de l'aile en L, lumière des fenêtres et du feu.

const MAIN := preload("res://scenes/main.tscn")
const MOBILIER := ["hearth", "kitchen_hearth", "counter", "table", "kitchen_table", "inn_bench", "dresser", "stairs"]


func _salle() -> MapData:
	return MapData.load_file("res://maps/auberge_salle.txt")


func _monde(m: MapData) -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	return main


## Cases que le mobilier solide occupe (son emprise touche la case, rognée de 2 px de chaque côté).
func _cases_meublees(m: MapData) -> Dictionary:
	var out := {}
	for o in m.objects:
		if o["kind"] != "prop" or not AssetsDB.prop(o["name"]).get("solid", true):
			continue
		var fp: Array = AssetsDB.prop(o["name"])["footprint"]
		var r := Rect2(m.cell_to_feet(o["cell"]) + Vector2(fp[0], fp[1]), Vector2(fp[2], fp[3]))
		for y in m.height:
			for x in m.width:
				if r.intersects(Rect2(x * m.cell + 2, y * m.cell + 2, m.cell - 4, m.cell - 4)):
					out[Vector2i(x, y)] = true
	return out


## Parcours en largeur sur le plancher libre, depuis `from`.
func _atteignables(m: MapData, from: Vector2i) -> Dictionary:
	var busy := _cases_meublees(m)
	var seen := {from: true}
	var todo: Array[Vector2i] = [from]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_front()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n: Vector2i = c + d
			if seen.has(n) or not Rect2i(0, 0, m.width, m.height).has_point(n):
				continue
			if not m.is_floor(n) or busy.has(n):
				continue
			seen[n] = true
			todo.append(n)
	return seen


func test_mobilier_au_manifeste() -> void:
	for n in MOBILIER:
		var d := AssetsDB.prop(n)
		check(not d.is_empty() and ResourceLoader.exists(d.get("texture", "")), "meuble %s au manifeste" % n)
	for n in ["hearth", "kitchen_hearth"]:
		var ld: Dictionary = AssetsDB.prop(n).get("light", {})
		check(ld.get("always", false), "%s : le feu brûle jour et nuit" % n)
		check(float(ld.get("flicker", 0.0)) > 0.0, "%s : le feu vacille" % n)
	for n in ["hearth", "kitchen_hearth", "counter", "stairs", "dresser"]:
		check_eq(AssetsDB.prop(n).get("interact", {}).get("verb", ""), "Examiner", "on peut examiner %s" % n)
	var d: Dictionary = AssetsDB.manifest().get("interior", {})
	check(d.has("wall_window") and ResourceLoader.exists(d["wall_window"]["texture"]), "mur du fond percé d'une fenêtre")
	check_eq(MapData.OBJECT_CHARS.get("w", ""), "kitchen_hearth", "lettre w : grande cheminée")
	check_eq(MapData.TERRAIN_CHARS.get("F", ""), "dirt", "lettre F : fenêtre (terrain sans effet)")


func test_salle_et_cuisine() -> void:
	var m := _salle()
	check(m.errors.is_empty(), "salle valide : %s" % ", ".join(m.errors))
	var names := {}
	for o in m.objects:
		names[o["name"]] = true
	for n in MOBILIER:
		check(names.has(n), "%s posé dans l'auberge" % n)
	# la cuisine fait 4 × 4 cases, comme son aile dehors (inn_kitchen)
	var kitchen := 0
	for y in range(10, 14):
		for x in range(1, 5):
			kitchen += 1 if m.is_floor(Vector2i(x, y)) else 0
	check_eq(kitchen, 16, "cuisine de 4 × 4 cases")
	var windows := 0
	for y in m.height:
		for x in m.width:
			windows += 1 if m.is_window(Vector2i(x, y)) else 0
	check(windows >= 4, "des fenêtres au fond et sur la cour (%d)" % windows)
	check(m.is_blocked(Vector2i(5, 1)), "une fenêtre reste un mur")
	check_eq(m.doors.get(Vector2i(3, 14), {}).get("door", Vector2i.ZERO), Vector2i(88, 28), "la cuisine a sa porte sur la cour")


## Depuis la porte de la salle, on atteint la cheminée, l'escalier, le comptoir (côté aubergiste),
## la cuisine et sa porte : le mobilier ne bouche aucun passage.
func test_on_circule() -> void:
	var m := _salle()
	var ok := _atteignables(m, m.threshold(Vector2i(6, 8)))
	check(ok.has(Vector2i(8, 3)), "devant la cheminée de la salle")
	check(ok.has(Vector2i(1, 3)), "au pied de l'escalier")
	check(ok.has(Vector2i(3, 3)), "derrière le comptoir")
	check(ok.has(Vector2i(2, 11)), "devant la grande cheminée de la cuisine")
	check(ok.has(m.threshold(Vector2i(3, 14))), "jusqu'à la porte de la cuisine")


func test_lumiere_des_fenetres_et_du_feu() -> void:
	var main := _monde(_salle())
	await frames(3)
	main.debug_menu.set_time_speed(0.0)
	var dn: DayNight = main.day_night
	check(dn.indoor, "la salle est un intérieur pour la lumière")
	check(not dn.sun.enabled, "pas de soleil sous un toit")
	check(main.interior.window_lights.size() >= 4, "une lumière par fenêtre (%d)" % main.interior.window_lights.size())
	dn.set_hour(12.0)
	var day_ambient := dn.color.get_luminance()
	var w: PointLight2D = main.interior.window_lights[0]
	var day_window := w.energy if w.enabled else 0.0
	dn.set_hour(0.0)
	var night_ambient := dn.color.get_luminance()
	check(day_ambient > night_ambient * 3.0, "la salle est sombre la nuit (%.2f / %.2f)" % [day_ambient, night_ambient])
	check(day_window > 1.0, "le jour entre par la fenêtre à midi (%.2f)" % day_window)
	check(not w.enabled, "rien n'entre la nuit")
	dn.set_hour(19.5)
	check(w.enabled and w.energy < day_window, "moins de jour au crépuscule (%.2f)" % w.energy)
	var hearth: Prop = null
	for p in main.world.get_children():
		if p is Prop and p.prop_name == "hearth":
			hearth = p
	check(hearth != null and hearth.light != null, "la cheminée a sa lumière")
	if hearth and hearth.light:
		dn.set_hour(12.0)
		check(hearth.light.enabled, "le feu brûle à midi")
		dn.set_hour(0.0)
		check(hearth.light.enabled, "et à minuit")
		var e0 := hearth.light.energy
		# Des images, pas des pas de physique : le feu vacille dans `_process` (O-2).
		await idle_frames(6)
		check(not is_equal_approx(e0, hearth.light.energy), "le feu vacille")
	main.queue_free()


## Dehors, la porte de la cuisine mène à la cuisine ; dedans, la salle et la cuisine sont une
## même carte (le passage percé dans le mur).
func test_porte_de_la_cuisine() -> void:
	var main := _monde(MapData.load_file("res://maps/auberge.txt"))
	await frames(3)
	main.debug_menu.set_time_speed(0.0)
	var door: Door = main.door_at(Vector2i(88, 28))
	check(door != null, "la porte de la cuisine est posée dehors")
	if door:
		await main.go_through(door)
		check_eq(main.map.id, "auberge_salle", "on entre dans l'auberge")
		check_eq(Vector2i((main.hero.position / float(main.map.cell)).floor()), Vector2i(3, 13), "dans la cuisine, devant la porte")
		check(main.day_night.indoor, "lumière d'intérieur")
	main.queue_free()
