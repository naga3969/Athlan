# version 0.2.0
extends TestCase
## Lecture des cartes texte.

const MINI := """
# carte de test
[terrain]
..::
.##.
[objets]
@..B
..N.
"""


func test_lecture_mini_carte() -> void:
	var m := MapData.parse(MINI)
	check(m.errors.is_empty(), "erreurs : %s" % ", ".join(m.errors))
	check_eq(Vector2i(m.width, m.height), Vector2i(4, 2), "dimensions")
	check_eq(m.spawn, Vector2i(0, 0), "départ du héros")
	check_eq(m.objects.size(), 2, "nombre d'objets")
	check_eq(m.terrain_at(Vector2i(2, 0)), 1, "terre battue = id 1")
	check_eq(m.terrain_at(Vector2i(1, 1)), 2, "pavés = id 2")


func test_ligne_trop_courte_signalee() -> void:
	var m := MapData.parse("[terrain]\n....\n..\n")
	check(not m.errors.is_empty(), "une ligne trop courte doit être signalée")


func test_carte_bac_a_sable_valide() -> void:
	var m := MapData.load_file("res://maps/bac_a_sable.txt")
	check(m.errors.is_empty(), "erreurs : %s" % ", ".join(m.errors))
	check(m.width > 0 and m.height > 0, "carte vide")
	var known := {}
	for o in m.objects:
		known[o["name"]] = true
		if o["kind"] == "prop":
			check(not AssetsDB.prop(o["name"]).is_empty(), "objet sans asset : " + o["name"])
	check(known.has("innkeeper"), "l'aubergiste doit être présent")


func test_eau_et_courant() -> void:
	var m := MapData.parse("[terrain]\n.~>v\n..^<\n[objets]\n@...\n....\n")
	check(m.errors.is_empty(), "erreurs : %s" % ", ".join(m.errors))
	check(not m.is_water(Vector2i(0, 0)), "l'herbe n'est pas de l'eau")
	check(m.is_water(Vector2i(1, 0)), "~ = eau")
	check_eq(m.flow_at(Vector2i(1, 0)), Vector2.ZERO, "~ = eau dormante")
	check_eq(m.flow_at(Vector2i(2, 0)), Vector2.RIGHT, "> = courant vers l'est")
	check_eq(m.flow_at(Vector2i(3, 0)), Vector2.DOWN, "v = courant vers le sud")
	check_eq(m.flow_at(Vector2i(2, 1)), Vector2.UP, "^ = courant vers le nord")
	check_eq(m.flow_at(Vector2i(3, 1)), Vector2.LEFT, "< = courant vers l'ouest")
	check_eq(m.terrain_at(Vector2i(2, 0)), m.terrain_at(Vector2i(1, 0)), "un seul terrain eau")


func test_depart_dans_l_eau_signale() -> void:
	var m := MapData.parse("[terrain]\n.~\n[objets]\n.@\n")
	check(not m.errors.is_empty(), "un départ dans l'eau doit être signalé")


func test_bac_a_sable_a_de_l_eau() -> void:
	var m := MapData.load_file("res://maps/bac_a_sable.txt")
	var still := 0
	var running := 0
	for y in m.height:
		for x in m.width:
			if m.is_water(Vector2i(x, y)):
				if m.flow_at(Vector2i(x, y)) == Vector2.ZERO:
					still += 1
				else:
					running += 1
	check(still > 0, "la carte de test doit avoir une mare")
	check(running > 0, "la carte de test doit avoir un ruisseau")
