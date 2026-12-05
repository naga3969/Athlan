# version 0.2.0
extends TestCase
## Sols plus réalistes (M1-2b) : calque de fleurs sur l'herbe, ornières sur la terre battue.

const MAIN := preload("res://scenes/main.tscn")
const MINI := """
[terrain]
..........
::::::::::
::::::::::
..........
[objets]
..........
..........
..........
.@........
"""


func test_calque_de_fleurs_au_manifeste() -> void:
	var gd: Dictionary = AssetsDB.manifest().get("ground", {})
	check(not gd.is_empty(), "entrée « ground » absente du manifeste")
	if gd.is_empty():
		return
	var tex: Texture2D = load(gd["albedo"])
	var nrm: Texture2D = load(gd["normal"])
	check(tex != null, "calque de fleurs sans texture")
	check(nrm != null, "calque de fleurs sans normal map")
	if tex and nrm:
		check_eq(tex.get_size(), Vector2(gd["size"], gd["size"]), "taille du calque différente du manifeste")
		check_eq(nrm.get_size(), tex.get_size(), "normal map du calque de taille différente")
	for key in ["dirt_rut", "dirt_ridge"]:
		check(gd.get("colors", {}).has(key), "couleur d'ornière absente du manifeste : " + key)


func test_le_motif_des_fleurs_ne_se_cale_pas_sur_l_herbe() -> void:
	## Si la taille du calque divisait celle de l'herbe, les deux motifs se répéteraient ensemble.
	var size := int(AssetsDB.manifest()["ground"]["size"])
	var tex := int(AssetsDB.manifest()["terrain_texture"])
	check(tex % size != 0 and size % tex != 0, "calque (%d) et herbe (%d) se répètent au même pas" % [size, tex])


func test_fleurs_clairsemees() -> void:
	## Des fleurs, mais pas un tapis : entre 1 % et 15 % de pixels opaques.
	var img: Image = (load(AssetsDB.manifest()["ground"]["albedo"]) as Texture2D).get_image()
	var opaque := 0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.99:
				opaque += 1
	var ratio := float(opaque) / float(img.get_width() * img.get_height())
	check(ratio > 0.01 and ratio < 0.15, "proportion de fleurs inattendue : %.3f" % ratio)


func test_le_sol_recoit_fleurs_et_ornieres() -> void:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(MINI)
	add_child(main)
	await frames(1)
	var mat := main.ground.material as ShaderMaterial
	check(mat != null, "le sol n'a pas de matériau à shader")
	if mat:
		check(mat.get_shader_parameter("detail") is Texture2D, "le calque de fleurs n'est pas passé au shader")
		var ids := {}
		for t: Dictionary in AssetsDB.terrains():
			ids[t["name"]] = t["id"]
		check_eq(mat.get_shader_parameter("dirt_id"), ids["dirt"], "identifiant de la terre battue")
		check_eq(mat.get_shader_parameter("grass_id"), ids["grass"], "identifiant de l'herbe")
	main.queue_free()


func test_les_fleurs_blanches_ne_font_pas_de_traits() -> void:
	## Passe de DA (M1-10) : des étoiles blanches collées faisaient des traits clairs de 6 à 10 px,
	## lus comme des brindilles ou des os. Une étoile fait 3 px de large : jamais plus de 3 pixels
	## clairs à la suite sur une ligne (motif raccordable : on fait le tour).
	var img: Image = (load(AssetsDB.manifest()["ground"]["albedo"]) as Texture2D).get_image()
	var w := img.get_width()
	var longest := 0
	for y in img.get_height():
		var run := 0
		for x in w * 2:
			var c := img.get_pixel(x % w, y)
			if c.a > 0.99 and c.get_luminance() > 0.6:
				run += 1
				longest = maxi(longest, mini(run, w))
			else:
				run = 0
	check(longest <= 3, "trait clair de %d px dans le calque de fleurs" % longest)
