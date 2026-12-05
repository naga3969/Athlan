# version 0.1.1
extends TestCase
## Grange à fenil (M1-5c) : madriers, porte charretière sur deux travées, étage à claire-voie,
## posée près de l'écurie sur la carte de l'auberge.

const MAIN := preload("res://scenes/main.tscn")

## Grange ancrée en (3, 5) : colonnes 1 à 6, lignes 2 à 5.
const COUR := """
[terrain]
.........
.........
.........
.........
.........
.........
.........
.........
[objets]
.........
.........
.........
.........
.........
...F.....
.........
......@..
"""


func test_grange_au_manifeste() -> void:
	var d := AssetsDB.building("barn")
	check(not d.is_empty(), "grange absente du manifeste")
	if d.is_empty():
		return
	check_eq(d.get("construction"), "log", "grange tout en madriers (Q11)")
	check_eq(d.get("roof_kind"), "gable", "bâtiment modeste, pignon sur la rue (Q11)")
	check_eq(Vector2i(d["cells"][0], d["cells"][1]), Vector2i(6, 4), "emprise de 6 × 4 cases")
	var ground := String(d["ground"])
	check(ground.contains("CC"), "porte charretière sur deux travées au moins : %s" % ground)
	check(String(d["upper"]).contains("s"), "étage de fenil à claire-voie")
	check(String(d["upper"]).contains("h"), "porte de fenil à l'étage")
	check(Array(d["lights"]).is_empty(), "pas de fenêtre éclairée la nuit dans une grange")
	for key in ["texture", "normal", "roof", "roof_normal"]:
		var tex: Texture2D = load(d[key])
		check(tex != null, "image manquante (%s)" % key)


func test_la_porte_charretiere_laisse_passer_une_charrette() -> void:
	# La porte doit être plus large qu'une case et plus haute qu'un personnage (32 px) :
	# on mesure la pénombre du vantail entrouvert et les vantaux sur l'image des murs.
	var d := AssetsDB.building("barn")
	var img: Image = (load(d["texture"]) as Texture2D).get_image()
	var pivot := Vector2i(d["pivot"][0], d["pivot"][1])
	# milieu de la porte : entre les travées 2 et 3, soit 3 cases à droite du bord gauche
	var left := pivot.x - (int(d["anchor"][0]) * 16 + 8)
	var mid_x := left + 3 * 16
	var opaque := 0
	for y in range(pivot.y - 34, pivot.y - 2):
		if img.get_pixel(mid_x - 8, y).a > 0.99:
			opaque += 1
	check(opaque >= 30, "vantail plein sur toute la hauteur (%d px)" % opaque)


func test_la_grange_se_pose_sur_une_carte() -> void:
	var m := MapData.parse(COUR)
	check(m.errors.is_empty(), "carte valide refusée : %s" % ", ".join(m.errors))
	check_eq(MapData.building_rect("barn", Vector2i(3, 5)), Rect2i(1, 2, 6, 4), "emprise de la grange")
	var names: Array = m.points_of_interest().map(func(p: Dictionary) -> String: return p["name"])
	check("Grange" in names, "la grange est dans « Aller à » : %s" % [names])
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	await frames(2)
	var n := 0
	for c in main.world.get_children():
		if c is Building:
			n += 1
			# on bute contre la grange : la case de la porte est occupée
			check(m.is_occupied(Vector2i(3, 5)), "la façade de la grange est infranchissable")
	check_eq(n, 1, "une grange posée dans le monde")
	main.queue_free()


func test_la_grange_est_pres_de_l_ecurie() -> void:
	var m := MapData.load_file("res://maps/auberge.txt")
	check(m.errors.is_empty(), "carte de l'auberge valide : %s" % ", ".join(m.errors))
	var barn := Vector2i(-1, -1)
	var stable := Vector2i(-1, -1)
	for o in m.objects:
		if o["kind"] == "building" and o["name"] == "barn":
			barn = o["cell"]
		elif o["kind"] == "building" and o["name"] == "stable":
			stable = o["cell"]
	check(barn.x >= 0, "la grange est posée sur la carte de l'auberge")
	# M2-4c : l'écurie est tournée et avancée, les façades ne s'alignent plus (retour d'Antoine).
	check(stable.x >= 0 and absi(barn.x - stable.x) <= 10 and absi(barn.y - stable.y) <= 3,
		"la grange est voisine de l'écurie, à moins de 10 cases (%s / %s)" % [barn, stable])
	# devant la porte charretière, un chemin de terre battue (id 1 ; case juste sous l'ancrage, à droite : milieu de la porte)
	check_eq(m.terrain_at(barn + Vector2i(1, 1)), 1, "chemin de terre devant la porte charretière")
