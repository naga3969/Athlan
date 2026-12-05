# version 0.2.0
extends TestCase
## Le manifeste est cohérent et chaque asset a sa normal map.


func test_manifeste_charge() -> void:
	var m := AssetsDB.manifest()
	check(not m.is_empty(), "manifeste vide ou illisible")
	check(m.has("version"), "manifeste sans version")


func test_textures_et_normal_maps() -> void:
	var m := AssetsDB.manifest()
	for t: Dictionary in AssetsDB.terrains():
		check(load(t["albedo"]) is Texture2D, "terrain sans texture : " + t["name"])
		check(load(t["normal"]) is Texture2D, "terrain sans normal map : " + t["name"])
	for section in ["props", "characters"]:
		for key: String in m[section]:
			var d: Dictionary = m[section][key]
			var tex: Texture2D = load(d["texture"])
			var nrm: Texture2D = load(d["normal"])
			check(tex != null, "%s sans texture" % key)
			check(nrm != null, "%s sans normal map" % key)
			if tex and nrm:
				check_eq(nrm.get_size(), tex.get_size(), "%s : normal map de taille différente" % key)


func test_pivots_dans_le_sprite() -> void:
	var props: Dictionary = AssetsDB.manifest()["props"]
	for key: String in props:
		var d: Dictionary = props[key]
		var p := Vector2(d["pivot"][0], d["pivot"][1])
		check(Rect2(Vector2.ZERO, Vector2(d["size"][0], d["size"][1])).has_point(p), "%s : pivot hors du sprite" % key)
		if d.get("solid", true):
			check(d["footprint"][2] > 0 and d["footprint"][3] > 0, "%s : emprise vide" % key)


func test_terrains_identifiants_uniques() -> void:
	var seen := {}
	for t: Dictionary in AssetsDB.terrains():
		check(not seen.has(t["id"]), "identifiant de terrain en double : %d" % t["id"])
		seen[t["id"]] = true


func test_couleurs_de_l_eau() -> void:
	var w: Dictionary = AssetsDB.manifest().get("water", {})
	for key in ["water_deep", "water_shallow", "water_glint", "bank_wet"]:
		check(w.has(key), "couleur d'eau absente du manifeste : " + key)
