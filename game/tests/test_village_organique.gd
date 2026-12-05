# version 0.1.0
extends TestCase
## Village plus organique (M1-8b, retour d'Antoine) : maisons de plain-pied et à étage, appentis
## accolés, pentes de toit variées, et Crest-Ogel posé en ordre lâche (retraits différents).

const NEW_BUILDINGS := ["cottage", "tall_house", "shed_house", "longhouse"]
const HOUSES := ["house", "log_house", "cottage", "tall_house", "shed_house", "longhouse"]
const WALKABLE_PROPS := ["reeds", "pebbles", "vegetable_patch"]


func test_silhouettes_au_manifeste() -> void:
	for b_name in NEW_BUILDINGS:
		var d := AssetsDB.building(b_name)
		check(not d.is_empty(), "bâtiment absent du manifeste : " + b_name)
		if d.is_empty():
			continue
		var body: int = d["body_cells"]
		var lean: int = 0 if d.get("lean_to") == null else int(d["lean_to"]["cells"])
		check_eq(int(d["cells"][0]), body + lean, "%s : largeur = corps de logis + appentis" % b_name)
		check_eq(String(d["ground"]).length(), body, "%s : travées du rez-de-chaussée" % b_name)
		var up := String(d["upper"]).length()
		check(up == 0 or up == body, "%s : étage absent ou complet" % b_name)
		check_eq(int(d["storeys"]), 1 if up == 0 else 2, "%s : nombre de niveaux" % b_name)
		check(String(d["ground"]).contains("d"), "%s : il faut une porte" % b_name)
		for key in ["texture", "normal", "roof", "roof_normal"]:
			check(load(d[key]) != null, "%s : image manquante (%s)" % [b_name, key])
		if lean > 0:
			# le toit de l'appentis fait partie de l'image du toit : il s'efface avec lui
			check(float(d["roof_rect"][2]) >= float(d["cells"][0]) * 16.0, "%s : toit de l'appentis compris" % b_name)
	for ch in ["Q", "K", "V", "U"]:
		check(MapData.BUILDING_CHARS.has(ch), "lettre %s dans la légende des bâtiments" % ch)


func test_hauteurs_variees() -> void:
	# hauteur totale (faîtage au-dessus du sol) de chaque modèle de maison
	var heights := []
	var single := 0
	var lean := 0
	for b_name in HOUSES:
		var d := AssetsDB.building(b_name)
		var h := -int(d["roof_rect"][1])
		var distinct := true
		for o in heights:
			distinct = distinct and absi(int(o) - h) >= 8
		if distinct:
			heights.append(h)
		single += int(int(d["storeys"]) == 1)
		lean += int(d.get("lean_to") != null)
	check(heights.size() >= 4, "au moins 4 hauteurs de maison bien distinctes (%s)" % [heights])
	check(single >= 2, "des maisons de plain-pied (%d)" % single)
	check(lean >= 2, "des maisons à appentis (%d)" % lean)


## Cases atteignables à pied depuis le départ (4 voisins).
func _atteignables(m: MapData) -> Dictionary:
	var blocked := {}
	for o in m.objects:
		if o["kind"] == "prop" and not (o["name"] in WALKABLE_PROPS):
			blocked[o["cell"]] = true
	var seen := {m.spawn: true}
	var todo: Array[Vector2i] = [m.spawn]
	while not todo.is_empty():
		var c: Vector2i = todo.pop_back()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if n.x < 0 or n.y < 0 or n.x >= m.width or n.y >= m.height or seen.has(n):
				continue
			if m.is_blocked(n) or m.is_occupied(n) or blocked.has(n):
				continue
			seen[n] = true
			todo.append(n)
	return seen


## Case devant la vraie porte d'un bâtiment (pas forcément sa case d'ancrage).
func _devant_la_porte(b_name: String, anchor: Vector2i) -> Vector2i:
	var d := AssetsDB.building(b_name)
	var r := MapData.building_rect(b_name, anchor)
	var left := 0
	if d.get("lean_to") != null and d["lean_to"]["side"] == "l":
		left = int(d["lean_to"]["cells"])
	return Vector2i(r.position.x + left + String(d["ground"]).find("d"), anchor.y + 1)


func test_crest_ogel_en_ordre_lache() -> void:
	var m := MapData.load_file("res://maps/auberge.txt")
	check(m.errors.is_empty(), "carte de l'auberge valide : %s" % ", ".join(m.errors))
	var inn := Vector2i(-1, -1)
	for o in m.objects:
		if o["kind"] == "building" and o["name"] == "inn":
			inn = o["cell"]
	var seen := _atteignables(m)
	var rows := {}
	var models := {}
	var count := 0
	for o in m.objects:
		var cell: Vector2i = o["cell"]
		if o["kind"] != "building" or cell.x <= inn.x + 20 or not (o["name"] in HOUSES):
			continue
		count += 1
		rows[cell.y] = true
		models[o["name"]] = true
		var door := _devant_la_porte(o["name"], cell)
		check(seen.has(door), "porte de %s (%s) inatteignable depuis l'auberge" % [o["name"], door])
	check(count >= 5, "au moins 5 maisons à Crest-Ogel (%d)" % count)
	check(rows.size() >= 3, "maisons en retrait les unes des autres : %d alignements" % rows.size())
	check(models.size() >= 5, "au moins 5 modèles de maison différents (%d)" % models.size())
