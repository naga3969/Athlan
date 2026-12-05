# version 0.1.0
extends TestCase
## Arbres à l'échelle des personnages de 16 × 32 (M1-2) : feuillu, épicéa, mélèze.

const TREES := ["oak", "pine", "larch"]


func _opaque_height(img: Image) -> int:
	## Hauteur des pixels opaques (l'ombre portée, semi-transparente, est ignorée).
	var top := -1
	var bottom := -1
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.99:
				if top < 0:
					top = y
				bottom = y
				break
	return bottom - top + 1 if top >= 0 else 0


func test_arbres_a_l_echelle_des_personnages() -> void:
	var hero := AssetsDB.character("hero")
	var hero_h := 32
	check(not hero.is_empty(), "héros absent du manifeste")
	for n: String in TREES:
		var d := AssetsDB.prop(n)
		check(not d.is_empty(), "%s absent du manifeste" % n)
		if d.is_empty():
			continue
		var img: Image = (load(d["texture"]) as Texture2D).get_image()
		var h := _opaque_height(img)
		check(h >= hero_h * 3 and h <= hero_h * 4.5,
			"%s : %d px de haut, attendu entre 3 et 4,5 personnages (%d à %d px)" % [n, h, hero_h * 3, int(hero_h * 4.5)])


func test_on_ne_bute_que_sur_le_tronc() -> void:
	for n: String in TREES:
		var d := AssetsDB.prop(n)
		var fp: Array = d["footprint"]
		check(d["solid"], "%s doit bloquer le passage" % n)
		check(fp[2] <= 12 and fp[3] <= 6, "%s : emprise %s trop large pour un tronc" % [n, str(fp)])


func test_le_meleze_se_pose_sur_la_carte() -> void:
	var m := MapData.parse("[terrain]\n...\n[objets]\n.M@\n")
	check(m.errors.is_empty(), "erreurs : %s" % str(m.errors))
	var names := m.objects.map(func(o: Dictionary) -> String: return o["name"])
	check("larch" in names, "le caractère M doit poser un mélèze (objets : %s)" % str(names))
