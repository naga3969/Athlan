# version 0.2.0
extends TestCase
## L'auberge en complexe et l'échelle des bâtiments (M2-4b, DA § Échelle des bâtiments).

## Règle d'échelle : une case dehors = une case dedans. Plus petite pièce meublable : 4 × 3 cases ;
## salle commune (comptoir, cheminée, quatre tables) : 7 × 6, plus la cuisine (4 × 6) à côté.
const MIN_ROOM := Vector2i(4, 3)
const COMMON_ROOM := Vector2i(7, 6)
const KITCHEN := Vector2i(4, 6)


func _cells(b_name: String) -> Vector2i:
	var c: Array = AssetsDB.building(b_name)["cells"]
	return Vector2i(int(c[0]), int(c[1]))


func test_l_auberge_tient_sa_salle_commune() -> void:
	var inn := _cells("inn")
	check(inn.x >= COMMON_ROOM.x + KITCHEN.x, "assez large pour la salle commune et la cuisine (%s)" % inn)
	check(inn.y >= COMMON_ROOM.y, "assez profonde pour quatre tables et le comptoir (%s)" % inn)
	check_eq(int(AssetsDB.building("inn")["storeys"]), 2, "un étage pour les chambres")
	var door := str(AssetsDB.building("inn")["ground"]).find("d")
	check(absi(door - inn.x / 2) <= 1, "la porte est au milieu de la façade")


func test_chaque_maison_tient_une_piece() -> void:
	for b_name: String in AssetsDB.manifest().get("buildings", {}).keys():
		var c := _cells(b_name)
		check(c.x >= MIN_ROOM.x - 1 and c.y >= MIN_ROOM.y, "%s : au moins une pièce meublable (%s)" % [b_name, c])
	check(_cells("inn").x * _cells("inn").y > 2 * _cells("house").x * _cells("house").y,
		"l'auberge fait plus du double de la maison de notable")


func test_l_aile_ferme_la_cour() -> void:
	var d := AssetsDB.building("inn_annex")
	check(not d.is_empty(), "l'aile (dortoir et remise) est au manifeste")
	check(str(d["ground"]).contains("CC"), "la remise a une porte charretière")
	check_eq(MapData.BUILDING_CHARS.get("D", ""), "inn_annex", "lettre D dans les cartes")
	var m := MapData.load_file("res://maps/auberge.txt")
	check(m.errors.is_empty(), "carte de l'auberge valide : %s" % ", ".join(m.errors))
	var at := {}
	for o in m.objects:
		if o["kind"] == "building":
			at[o["name"]] = o["cell"]
	check(at.has("inn") and at.has("inn_annex"), "l'auberge et son aile sont sur la carte")
	if not (at.has("inn") and at.has("inn_annex")):
		return
	var inn: Vector2i = at["inn"]
	var annex: Vector2i = at["inn_annex"]
	# M2-4c : la façade de l'aile recule d'une case (ressaut), les façades ne font plus une ligne.
	check_eq(annex.y, inn.y - 1, "l'aile est en retrait d'une case sur la façade de l'auberge")
	var gap := MapData.building_rect("inn", inn).position.x - MapData.building_rect("inn_annex", annex).end.x
	check(gap >= 1 and gap <= 3, "l'aile est voisine de l'auberge (écart de %d cases)" % gap)
	# La cour pavée court devant les deux bâtiments.
	var cobble := 0
	for t: Dictionary in AssetsDB.terrains():
		if t["name"] == "cobble":
			cobble = t["id"]
	for x in range(MapData.building_rect("inn_annex", annex).position.x, MapData.building_rect("inn", inn).end.x):
		check_eq(m.terrain_at(Vector2i(x, inn.y + 1)), cobble, "pavés devant le complexe (colonne %d)" % x)
		check_eq(m.terrain_at(Vector2i(x, annex.y + 1)) == cobble or m.is_occupied(Vector2i(x, annex.y + 1)), true,
			"pavés devant l'aile en retrait (colonne %d)" % x)
