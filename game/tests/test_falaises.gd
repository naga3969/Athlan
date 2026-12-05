# version 0.1.0
extends TestCase
## Relief de montagne (M1-3) : falaises (`%`) et gros rochers (`G`).

const MAIN := preload("res://scenes/main.tscn")

## Plateau sur les 4 premières lignes ; le héros démarre dessous.
const PIED := """
[terrain]
%%%%%%%%%%
%%%%%%%%%%
%%%%%%%%%%
%%%%%%%%%%
..........
..........
[objets]
..........
..........
..........
..........
..........
....@.....
"""


func _monde(txt: String) -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(txt)
	add_child(main)
	return main


func test_lecture_des_falaises() -> void:
	var m := MapData.parse(PIED)
	check(m.errors.is_empty(), "carte valide refusée : %s" % ", ".join(m.errors))
	check(m.is_cliff(Vector2i(3, 0)), "la case (3, 0) devrait être une falaise")
	check(m.is_cliff(Vector2i(3, 3)), "la case (3, 3) devrait être une falaise")
	check(not m.is_cliff(Vector2i(3, 4)), "la case (3, 4) ne devrait pas être une falaise")
	check(m.is_blocked(Vector2i(0, 0)), "une falaise bloque le passage")
	var grass := -1
	for t: Dictionary in AssetsDB.terrains():
		if t["name"] == "grass":
			grass = t["id"]
	check_eq(m.terrain_at(Vector2i(0, 0)), grass, "sous la falaise, le terrain vaut de l'herbe")


func test_falaise_trop_basse_signalee() -> void:
	## Au milieu de la carte, 2 cases de haut ne suffisent pas pour montrer la face.
	var m := MapData.parse("[terrain]\n....\n%%..\n%%..\n....\n[objets]\n....\n....\n....\n...@\n")
	check(m.errors.size() == 2, "deux colonnes trop basses attendues (erreurs : %s)" % ", ".join(m.errors))
	## Touchant le haut de la carte, elle continue au-delà : pas d'erreur.
	var top := MapData.parse("[terrain]\n%%..\n%%..\n....\n[objets]\n....\n....\n...@\n")
	check(top.errors.is_empty(), "falaise au bord haut refusée : %s" % ", ".join(top.errors))


func test_depart_dans_une_falaise_refuse() -> void:
	var m := MapData.parse("[terrain]\n%%%%\n%%%%\n%%%%\n%%%%\n[objets]\n.@..\n....\n....\n....\n")
	check(not m.errors.is_empty(), "un départ dans une falaise doit être signalé")


func test_le_heros_bute_au_pied_de_la_falaise() -> void:
	var main := _monde(PIED)
	await frames(2)
	check_eq(main.cliffs.shape_count(), 4, "une ligne de falaise = une seule forme")
	main.hero.input_override = Vector2.UP
	await frames(120)
	var foot := 4 * 16
	check(main.hero.position.y >= foot, "le héros est monté dans la falaise (y=%.1f, pied=%d)" % [main.hero.position.y, foot])
	check(main.hero.position.y < foot + 12, "le héros n'a pas atteint le pied (y=%.1f)" % main.hero.position.y)
	main.queue_free()


func test_le_shader_recoit_les_falaises() -> void:
	var main := _monde(PIED)
	await frames(1)
	var mat := main.ground.material as ShaderMaterial
	check(mat.get_shader_parameter("has_cliff") == true, "le sol devrait savoir qu'il y a des falaises")
	var face: Texture2D = mat.get_shader_parameter("cliff_face")
	var cd: Dictionary = AssetsDB.manifest().get("cliff", {})
	check(face != null, "texture de face non passée au shader")
	if face and not cd.is_empty():
		check_eq(face.get_size(), Vector2(cd["face_size"][0], cd["face_size"][1]), "taille de la face différente du manifeste")
		check(float(cd["face_height"]) < float(cd["face_size"][1]) - 8.0, "la face doit tenir dans sa texture, bruit compris")
		check(float(cd["face_height"]) + 8.0 < MapData.CLIFF_MIN_CELLS * 16.0, "une falaise minimale doit laisser voir son dessus")
	main.queue_free()
	## Sans falaise, le shader ne fait pas le travail pour rien.
	var plain := _monde("[terrain]\n....\n....\n[objets]\n....\n.@..\n")
	await frames(1)
	check((plain.ground.material as ShaderMaterial).get_shader_parameter("has_cliff") == false, "pas de falaise sur la carte")
	plain.queue_free()


func test_la_face_se_raccorde_de_gauche_a_droite() -> void:
	## Écart entre la dernière et la première colonne comparable à l'écart entre deux colonnes voisines.
	var img: Image = (load(AssetsDB.manifest()["cliff"]["face"]) as Texture2D).get_image()
	var w := img.get_width()
	var seam := 0.0
	var inner := 0.0
	for y in img.get_height():
		seam += _diff(img.get_pixel(w - 1, y), img.get_pixel(0, y))
		inner += _diff(img.get_pixel(w / 2 - 1, y), img.get_pixel(w / 2, y))
	check(seam < inner * 2.0 + 1.0, "couture visible entre les bords de la face (%.1f contre %.1f)" % [seam, inner])


func _diff(a: Color, b: Color) -> float:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)


func test_on_bute_sur_un_gros_rocher() -> void:
	var d := AssetsDB.prop("boulder")
	check(not d.is_empty(), "gros rocher absent du manifeste")
	if d.is_empty():
		return
	check(d["solid"], "le gros rocher doit bloquer")
	check(d["footprint"][2] >= 24, "un gros rocher fait au moins 1,5 case de large")
	var main := _monde("[terrain]\n..........\n[objets]\n.@.....G..\n")
	await frames(2)
	var boulder: Node2D = main.world.get_node("Boulder")
	main.hero.input_override = Vector2.RIGHT
	await frames(90)
	check(main.hero.position.x < boulder.position.x - 16, "le héros a traversé le gros rocher (x=%.1f, rocher=%.1f)" % [main.hero.position.x, boulder.position.x])
	main.queue_free()
