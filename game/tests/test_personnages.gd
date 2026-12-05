# version 0.1.0
extends TestCase
## Personnages en 16 × 32 (réponse d'Antoine à Q3) et marche en plusieurs temps.

const NAMES := ["hero", "innkeeper"]


func _opaque_rect(img: Image, region: Rect2i) -> Rect2i:
	## Rectangle des pixels opaques (l'ombre portée, semi-transparente, est ignorée).
	var r := Rect2i()
	var found := false
	for y in range(region.position.y, region.end.y):
		for x in range(region.position.x, region.end.x):
			if img.get_pixel(x, y).a > 0.99:
				var p := Rect2i(x, y, 1, 1)
				r = p if not found else r.merge(p)
				found = true
	return r


func test_planche_coherente() -> void:
	for n: String in NAMES:
		var d := AssetsDB.character(n)
		var tex: Texture2D = load(d["texture"])
		var expected := Vector2i(int(d["frame"][0]) * int(d["frames"]), int(d["frame"][1]) * d["directions"].size())
		check_eq(Vector2i(tex.get_size()), expected, "%s : taille de planche" % n)
		check(int(d["frames"]) >= 5, "%s : il faut le repos et au moins 4 temps de marche" % n)


func test_taille_16_sur_32() -> void:
	for n: String in NAMES:
		var d := AssetsDB.character(n)
		var img: Image = (load(d["texture"]) as Texture2D).get_image()
		var fw := int(d["frame"][0])
		var fh := int(d["frame"][1])
		var r := _opaque_rect(img, Rect2i(0, 0, fw, fh))  # repos, face
		check(r.size.y >= 30 and r.size.y <= 33, "%s : hauteur %d px, attendu environ 32" % [n, r.size.y])
		check(r.size.x >= 12 and r.size.x <= 17, "%s : largeur %d px, attendu environ 16" % [n, r.size.x])
		check_eq(r.end.y, int(d["pivot"][1]), "%s : les pieds doivent toucher le pivot" % n)


func test_la_marche_parcourt_tous_les_temps() -> void:
	var s := CharacterSprite.new()
	s.setup("hero")
	s.direction = "left"
	s.walking = true
	var seen := {}
	for i in 12:
		s._process(1.0 / CharacterSprite.STEP_RATE)
		seen[s.frame] = true
	check_eq(seen.size(), s.hframes - 1, "nombre de temps de marche joués")
	check(not seen.has(s.hframes), "l'image de repos ne doit pas apparaître pendant la marche")
	s.walking = false
	s._process(0.1)
	check_eq(s.frame, s.hframes, "au repos : première colonne de la ligne « gauche »")
	s.free()
