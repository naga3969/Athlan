# version 0.1.0
extends TestCase
## Passe de DA de M2 (M2-9) : écarts corrigés à leur source (`DA.md` § Passe de DA de M2).

const MAIN := preload("res://scenes/main.tscn")


## Le cartouche de touche sortait tout blanc : sa texture, chargée dans `_draw` sans référence
## durable, était libérée avant le rendu. Elle est désormais gardée (même objet d'un appel à l'autre).
func test_le_cartouche_de_touche_est_garde() -> void:
	var a := UiStyle.key_texture()
	check(a != null, "texture du cartouche chargée")
	check(a == UiStyle.key_texture(), "le cartouche est gardé d'un dessin à l'autre")
	var img := a.get_image()
	var c := img.get_pixel(img.get_width() / 2, img.get_height() / 2)
	check(c.r < 0.95 and c.b < 0.95, "le cœur du cartouche est d'enduit, pas blanc pur")


## Le vide autour d'un intérieur ne prend pas la lumière (pas de halo lisse hors des murs) ;
## les fenêtres du mur de devant éclairent moins fort que celles du mur du fond.
func test_le_vide_reste_sombre_et_le_chaperon_ne_brule_pas() -> void:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.load_file("res://maps/auberge_salle.txt")
	add_child(main)
	await frames(3)
	var it: Interior = main.interior
	check(it != null and it.void_fill != null, "l'intérieur a son fond de vide")
	if it and it.void_fill:
		check_eq(it.void_fill.light_mask, 0, "le vide n'est touché par aucune lumière")
		check(it.void_fill.show_behind_parent, "le vide passe sous la pièce")
	var fond := 0
	var devant := 0
	for l in it.window_lights:
		var e := float(l.get_meta("base_energy"))
		if is_equal_approx(e, Interior.WINDOW_ENERGY):
			fond += 1
		elif e < Interior.WINDOW_ENERGY:
			devant += 1
	check(fond > 0, "des fenêtres au mur du fond, à pleine force")
	check(devant > 0, "des fenêtres au mur de devant, plus douces")
	main.queue_free()
