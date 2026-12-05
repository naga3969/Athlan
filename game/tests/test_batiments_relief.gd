# version 0.1.0
extends TestCase
## Des bâtiments qui cassent la ligne (M2-4c, retour d'Antoine) : aile de la cuisine en L,
## écurie vue par son pignon, auvents devant les façades, ressauts du complexe de l'Aberu.


func _placed(m: MapData) -> Dictionary:
	var at := {}
	for o in m.objects:
		if o["kind"] == "building":
			at[o["name"]] = o["cell"]
		elif o["kind"] == "prop" and o["name"] == "awning":
			var l: Array = at.get("awning", [])
			l.append(o["cell"])
			at["awning"] = l
	return at


func test_la_cuisine_au_manifeste() -> void:
	var k := AssetsDB.building("inn_kitchen")
	check(not k.is_empty(), "l'aile de la cuisine est au manifeste")
	if k.is_empty():
		return
	check_eq(k["roof_kind"], "gable", "vue par son pignon")
	check_eq(k["construction"], "stone", "pierre et colombages, comme le corps de l'auberge")
	check(str(k["ground"]).contains("d"), "une porte sur la cour")
	check(k.has("chimney"), "une cheminée (la grande cheminée de la cuisine, Q17)")
	check_eq(MapData.BUILDING_CHARS.get("J", ""), "inn_kitchen", "lettre J dans les cartes")


func test_l_ecurie_est_tournee() -> void:
	var s := AssetsDB.building("stable")
	check(int(s["cells"][1]) > int(s["cells"][0]), "plus profonde que large : on la voit par son pignon (%s)" % [s["cells"]])
	check_eq(s["roof_kind"], "gable", "pignon sur la cour")
	check(str(s["ground"]).contains("D"), "la porte d'écurie est dans le pignon")


func test_l_auvent_se_traverse() -> void:
	var a := AssetsDB.prop("awning")
	check(not a.is_empty(), "l'auvent est au manifeste")
	check_eq(a.get("solid"), false, "on passe sous l'auvent")
	check_eq(MapData.OBJECT_CHARS.get("u", ""), "awning", "lettre u dans les cartes")


func test_le_complexe_n_est_plus_une_ligne() -> void:
	var m := MapData.load_file("res://maps/auberge.txt")
	check(m.errors.is_empty(), "carte de l'auberge valide : %s" % ", ".join(m.errors))
	var at := _placed(m)
	for n in ["inn", "inn_kitchen", "inn_annex", "stable", "awning"]:
		check(at.has(n), "%s posé sur la carte de l'auberge" % n)
	if not (at.has("inn") and at.has("inn_kitchen") and at.has("stable") and at.has("awning")):
		return
	var inn := MapData.building_rect("inn", at["inn"])
	var kitchen := MapData.building_rect("inn_kitchen", at["inn_kitchen"])
	# L : la cuisine touche la façade de l'auberge et avance vers la route, sous ses travées.
	check_eq(kitchen.position.y, inn.end.y, "le fond de la cuisine touche la façade de l'auberge")
	check(kitchen.position.x >= inn.position.x and kitchen.end.x <= inn.end.x, "la cuisine est sous la façade : un L")
	# Les façades (rang du bas) ne sont pas toutes sur la même ligne.
	var rows := {}
	for n in ["inn", "inn_kitchen", "inn_annex", "stable", "barn"]:
		rows[MapData.building_rect(n, at[n]).end.y] = true
	check(rows.size() >= 3, "au moins trois lignes de façade différentes (%s)" % [rows.keys()])
	# L'auvent est juste devant une porte de l'auberge ou de son aile.
	var doors: Array[Vector2i] = []
	for n in ["inn", "inn_annex"]:
		var r := MapData.building_rect(n, at[n])
		var g := str(AssetsDB.building(n)["ground"])
		for i in g.length():
			if g[i] == "d":
				doors.append(Vector2i(r.position.x + i, r.end.y))
	var covered := 0
	for c: Vector2i in at["awning"]:
		for d in doors:
			if absi(c.x - d.x) <= 1 and c.y == d.y:
				covered += 1
	check(covered >= 1, "un auvent abrite une porte (auvents %s, portes %s)" % [at["awning"], doors])
