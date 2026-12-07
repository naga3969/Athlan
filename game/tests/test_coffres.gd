# version 0.2.0
extends TestCase
## Coffres (M2-4) : fermé, ouvert, reste ouvert ; contenu par la carte ; erreurs de carte.
## M3-3 : le contenu est une liste d'objets et E ouvre la fenêtre du coffre (test_prendre_poser.gd).

const MAIN := preload("res://scenes/main.tscn")
# Coffre en (3,1), héros juste au sud ; un second coffre en (8,1) sans ligne de contenu.
const MINI := """
[terrain]
::::::::::::
::::::::::::
::::::::::::
::::::::::::
[objets]
............
...x....x...
...@........
............
[contenus]
3,1 : corde, chandelle 2
"""


func _action(a: String) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = a
	e.pressed = true
	return e


func _monde(id := "test_coffres") -> Node2D:
	var m := MapData.parse(MINI)
	m.id = id
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	return main


func _coffre(main: Node2D, cell: Vector2i) -> Prop:
	for n in main.world.get_children():
		if n is Prop and n.prop_name == "chest" and n.position == main.map.cell_to_feet(cell):
			return n
	return null


func test_coffre_au_manifeste() -> void:
	var d := AssetsDB.prop("chest")
	check(d.has("open_texture") and ResourceLoader.exists(d["open_texture"]), "le coffre a une image ouverte")
	check(ResourceLoader.exists(d["open_normal"]), "et sa normal map")
	var it: Dictionary = d.get("interact", {})
	check_eq(it.get("verb", ""), "Ouvrir", "fermé, on l'ouvre")
	check(str(it.get("open_verb", "")) != "", "ouvert, il a un autre verbe")
	check(str(it.get("text", "")).length() > 10, "un texte pour le coffre vide")
	check_eq(MapData.OBJECT_CHARS.get("x", ""), "chest", "lettre x dans les cartes")


func test_ferme_ouvert_reste_ouvert() -> void:
	Facts.clear()
	WorldItems.clear()
	var main := _monde()
	await frames(3)
	var hero: Hero = main.hero
	var it: Interaction = main.interaction
	var chest := _coffre(main, Vector2i(3, 1))
	var other := _coffre(main, Vector2i(8, 1))
	check(chest != null and other != null, "les deux coffres sont posés")
	check(not chest.is_open, "au départ, le coffre est fermé")
	var closed_tex: Texture2D = chest._sprite.texture
	hero.sprite.direction = "up"
	await frames(2)
	check_eq(it.target, chest, "face au coffre, il est la cible")
	check_eq(it.prompt.verb, "Ouvrir", "invite « Ouvrir »")
	it._unhandled_input(_action("interact"))
	check(chest.is_open, "E ouvre le coffre")
	check(chest._sprite.texture != closed_tex, "l'image passe à « ouvert »")
	var cs: ContainerScreen = main.container_screen
	check(cs.is_open, "E ouvre la fenêtre du coffre (M3-3)")
	check(not it.box.visible, "pas de boîte de texte")
	check_eq(cs.title, "Coffre", "la fenêtre porte le nom")
	check_eq(WorldItems.container(chest.container_key), {"corde": 1, "chandelle": 2}, "le contenu vient de la section [contenus] de la carte")
	check(Facts.has("ouvert:test_coffres:3,1"), "l'ouverture est retenue comme un fait")
	cs.close()
	await frames(2)
	check(chest.is_open, "le coffre reste ouvert après la fermeture de la fenêtre")
	check_eq(it.prompt.verb, chest.interact["open_verb"], "l'invite change de verbe")
	it._unhandled_input(_action("interact"))
	check(cs.is_open and chest.is_open, "on peut fouiller de nouveau")
	cs.close()
	check(not other.is_open, "l'autre coffre est resté fermé")
	check(WorldItems.container(other.container_key).is_empty(), "sans ligne, le coffre est vide")
	main.queue_free()
	await frames(2)
	# La carte est rechargée (entrée dans un intérieur et retour, M2-5) : le coffre revient ouvert.
	var again := _monde()
	await frames(3)
	check(_coffre(again, Vector2i(3, 1)).is_open, "carte rechargée : le coffre est toujours ouvert")
	check(not _coffre(again, Vector2i(8, 1)).is_open, "et l'autre toujours fermé")
	again.queue_free()
	await frames(2)
	var elsewhere := _monde("autre_carte")
	await frames(3)
	check(not _coffre(elsewhere, Vector2i(3, 1)).is_open, "même case sur une autre carte : un autre coffre")
	elsewhere.queue_free()
	Facts.clear()
	WorldItems.clear()


func test_erreurs_de_contenu() -> void:
	var m := MapData.parse(MINI + "5,5 : pomme\n3,1 sans deux-points\n8,1 : etrille, pomme deux\n")
	check_eq(m.errors.size(), 4, "quatre erreurs signalées : %s" % [m.errors])
	var all := " ".join(m.errors)
	check(all.contains("pas de coffre"), "un contenu sans coffre est refusé")
	check(all.contains("mal écrit"), "une ligne mal écrite est refusée")
	check(all.contains("objet inconnu « etrille »"), "un objet qui n'existe pas est refusé")
	check(all.contains("pomme deux"), "un nombre mal écrit est refusé")
	var m2 := MapData.parse(MINI + "[au_sol]\n0,0 : pomme\n[proprietaires]\n3,1 : palefrenier\n5,3 : personne\n")
	check_eq(m2.errors.size(), 1, "un propriétaire sans coffre ni objet au sol est refusé : %s" % [m2.errors])
	check_eq(m2.owners.get(Vector2i(3, 1), ""), "palefrenier", "le propriétaire du coffre est lu")
	check_eq(MapData.load_file("res://maps/auberge.txt").id, "auberge", "le nom de la carte vient du fichier")


func test_cartes_du_jeu() -> void:
	var m := MapData.load_file("res://maps/auberge.txt")
	check(m.errors.is_empty(), "la carte de l'auberge se charge sans erreur")
	var n := 0
	for o in m.objects:
		if o["name"] == "chest":
			n += 1
	check(n >= 2, "au moins deux coffres sur la carte (écurie, cabane du pêcheur)")
	check(m.contents.size() >= 2, "avec leur contenu propre")
	check(m.owners.size() >= 2, "et des propriétaires")
	check(not m.ground_items.is_empty(), "des objets posés au sol")
	var b := MapData.load_file("res://maps/bac_a_sable.txt")
	check(b.errors.is_empty(), "le bac à sable se charge sans erreur : %s" % [b.errors])
