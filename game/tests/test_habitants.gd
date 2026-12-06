# version 0.1.0
extends TestCase
## Habitants de l'Aberu et de Crest-Ogel (M2-8) : planches au manifeste, dialogues, emplois du
## temps valides et praticables, et tous ensemble dans le village.

const MAIN := preload("res://scenes/main.tscn")
## Nom au manifeste → fichier d'emploi du temps et de dialogue.
const HABITANTS := {
	"maid": "servante", "stableboy": "palefrenier", "washerwoman": "lavandiere",
	"gardener": "jardinier", "elder": "doyen", "smith": "forgeron",
}


func _opaque_rect(img: Image, region: Rect2i) -> Rect2i:
	var r := Rect2i()
	var found := false
	for y in range(region.position.y, region.end.y):
		for x in range(region.position.x, region.end.x):
			if img.get_pixel(x, y).a > 0.99:
				var p := Rect2i(x, y, 1, 1)
				r = p if not found else r.merge(p)
				found = true
	return r


func test_planches_au_manifeste() -> void:
	var seen := {}
	for n: String in HABITANTS:
		var d := AssetsDB.character(n)
		check(not d.is_empty(), "%s au manifeste" % n)
		if d.is_empty():
			continue
		var img: Image = (load(d["texture"]) as Texture2D).get_image()
		var fw := int(d["frame"][0])
		var fh := int(d["frame"][1])
		check_eq(Vector2i(img.get_size()), Vector2i(fw * int(d["frames"]), fh * d["directions"].size()), "%s : taille de planche" % n)
		var r := _opaque_rect(img, Rect2i(0, 0, fw, fh))
		check(r.size.y >= 29 and r.size.y <= 33, "%s : hauteur %d px, attendu environ 32" % [n, r.size.y])
		check(r.size.x >= 11 and r.size.x <= 19, "%s : largeur %d px (chapeau, bâton compris)" % [n, r.size.x])
		check_eq(r.end.y, int(d["pivot"][1]), "%s : les pieds touchent le pivot" % n)
		# Chaque habitant a sa propre silhouette : sa vignette de face diffère de toutes les autres.
		var key := img.get_region(Rect2i(0, 0, fw, fh)).get_data()
		check(not seen.has(key), "%s : silhouette distincte" % n)
		seen[key] = true
		var it: Dictionary = d.get("interact", {})
		check_eq(it.get("verb", ""), "Parler", "%s : on peut lui parler" % n)
		check_eq(it.get("dialogue", ""), HABITANTS[n], "%s : son dialogue" % n)


func test_dialogues_valides() -> void:
	for n: String in HABITANTS:
		var dl := Dialogue.load_file("res://dialogues/%s.txt" % HABITANTS[n])
		check(dl.errors.is_empty(), "%s.txt : %s" % [HABITANTS[n], ", ".join(dl.errors)])


func test_emplois_du_temps_praticables() -> void:
	var maps := {}
	for n: String in HABITANTS:
		var s := Schedule.load_file("res://pnj/%s.txt" % HABITANTS[n])
		check(s.errors.is_empty(), "%s.txt : %s" % [HABITANTS[n], ", ".join(s.errors)])
		check_eq(s.character, n, "%s.txt : personnage" % HABITANTS[n])
		check(s.entries.size() >= 4, "%s : au moins quatre tranches" % n)
		var hides := 0
		for e in s.entries:
			hides += 1 if e["hide"] else 0
		check_eq(hides, 1, "%s : il rentre dormir une fois par jour" % n)
		# Chaque trajet d'une tranche à la suivante existe, porte comprise quand on change de carte.
		for i in s.entries.size():
			var a: Dictionary = s.entries[i]
			var b: Dictionary = s.entries[(i + 1) % s.entries.size()]
			for id: String in [a["map"], b["map"]]:
				if not maps.has(id):
					var m := MapData.load_file("res://maps/%s.txt" % id)
					maps[id] = {"map": m, "grid": WalkGrid.new(m)}
			var ga: WalkGrid = maps[a["map"]]["grid"]
			check(ga.is_walkable(a["cell"]), "%s ligne %d : case %s libre" % [n, a["line"], a["cell"]])
			if a["map"] == b["map"]:
				check(not ga.find(a["cell"], b["cell"]).is_empty(), "%s : chemin de la ligne %d à la ligne %d" % [n, a["line"], b["line"]])
				continue
			var ma: MapData = maps[a["map"]]["map"]
			var mb: MapData = maps[b["map"]]["map"]
			var gb: WalkGrid = maps[b["map"]]["grid"]
			var ok := false
			for c: Vector2i in ma.doors:
				if ma.doors[c]["map"] != b["map"]:
					continue
				if not ga.find(a["cell"], ma.threshold(c)).is_empty() \
						and not gb.find(mb.threshold(ma.doors[c]["door"]), b["cell"]).is_empty():
					ok = true
			check(ok, "%s : de la ligne %d à la ligne %d, par une porte" % [n, a["line"], b["line"]])


func test_le_village_habite() -> void:
	Townsfolk.reset_schedules()
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.load_file("res://maps/auberge.txt")
	add_child(main)
	main.debug_menu.set_time_speed(0.0)
	main.debug_menu.set_hour(10.5)
	main.reset_town()
	await frames(3)
	var here := {}
	for c in main.world.get_children():
		if c is Npc and not c.is_queued_for_deletion() and not c.asleep:
			here[c.npc_name] = c
	# À 10 h 30 : la servante est dans la salle, tous les autres dehors.
	for n in ["stableboy", "washerwoman", "gardener", "elder", "smith"]:
		check(here.has(n), "à 10 h 30, %s est dehors" % n)
	check(not here.has("maid"), "à 10 h 30, la servante est dans l'auberge")
	main.debug_menu.set_hour(23.0)
	main.reset_town()
	await frames(3)
	var awake := 0
	for c in main.world.get_children():
		if c is Npc and not c.is_queued_for_deletion() and not c.asleep:
			awake += 1
	check_eq(awake, 0, "à 23 h, tout le monde dort")
	main.queue_free()
	Townsfolk.reset_schedules()
