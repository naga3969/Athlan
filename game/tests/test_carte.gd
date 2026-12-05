# version 0.1.0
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
