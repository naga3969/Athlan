# version 0.2.1
extends TestCase
## Interagir (M2-2) : choix de la cible, invite, boîte de texte, police pixel.

const MAIN := preload("res://scenes/main.tscn")
# Puits en (3,1), héros juste au sud, aubergiste à sa gauche, abreuvoir loin à l'est.
const MINI := """
[terrain]
::::::::::::
::::::::::::
::::::::::::
::::::::::::
::::::::::::
::::::::::::
[objets]
............
...p........
..N@....a...
............
............
............
"""


class FakeTarget extends Node2D:
	var rect: Rect2
	var interact := {"verb": "Examiner", "text": "?"}

	func _init(r: Rect2) -> void:
		rect = r

	func reach_rect() -> Rect2:
		return rect


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(MINI)
	add_child(main)
	return main


func test_choix_de_la_cible() -> void:
	var from := Vector2(100, 100)
	var devant := FakeTarget.new(Rect2(96, 80, 8, 10))       # 10 px au nord
	var loin_devant := FakeTarget.new(Rect2(96, 60, 8, 10))  # 30 px au nord
	var derriere := FakeTarget.new(Rect2(96, 106, 8, 4))     # 6 px au sud
	var trop_loin := FakeTarget.new(Rect2(96, 70, 8, 5))     # 25 px : au-delà d'une case et demie
	var contact := FakeTarget.new(Rect2(101, 99, 6, 4))      # touche le héros, sur le côté
	check_eq(Interaction.pick(from, Vector2.UP, [loin_devant, devant, derriere]), devant,
		"la cible est la plus proche devant le héros")
	check_eq(Interaction.pick(from, Vector2.UP, [derriere]), null, "rien derrière le héros")
	check_eq(Interaction.pick(from, Vector2.DOWN, [derriere, devant]), derriere, "il se retourne : la cible change")
	check_eq(Interaction.pick(from, Vector2.UP, [trop_loin, loin_devant]), null,
		"rien au-delà d'une case et demie (24 px)")
	check_eq(Interaction.pick(from, Vector2.LEFT, [contact]), contact, "au contact, la cible compte même de côté")
	var en_biais := FakeTarget.new(Rect2(110, 60, 8, 8))
	check_eq(Interaction.pick(from, Vector2.RIGHT, [en_biais]), null,
		"trop en biais (plus de 60°) : pas de cible")
	for t in [devant, loin_devant, derriere, trop_loin, contact, en_biais]:
		t.free()


func test_interactions_au_manifeste() -> void:
	for p_name in ["well", "trough", "inn_sign", "wash_house"]:
		var d: Dictionary = AssetsDB.prop(p_name).get("interact", {})
		check(not str(d.get("verb", "")).is_empty(), "%s a un verbe" % p_name)
		check(str(d.get("text", "")).length() > 20, "%s a un texte d'examen" % p_name)
	check_eq(AssetsDB.prop("inn_sign")["interact"]["verb"], "Lire", "l'enseigne se lit")
	check_eq(AssetsDB.character("innkeeper")["interact"]["verb"], "Parler", "on parle à l'aubergiste")
	check(not AssetsDB.prop("barrel").has("interact"), "un tonneau n'est pas interactif")


func test_police_pixel() -> void:
	var f := UiStyle.font()
	check(f is FontFile, "la police pixel générée est chargée")
	check_eq(UiStyle.font_size(), 11, "11 px de haut (majuscule de 7 px)")
	for ch in "éèêàçœ«»ÉÀÇ’—":
		check(f.has_char(ch.unicode_at(0)), "la police a le caractère %s" % ch)
	var lines := UiStyle.wrap("Un puits profond, à la margelle polie par les seaux.", 80.0)
	check(lines.size() >= 2, "un texte long est coupé en lignes")
	for l in lines:
		check(UiStyle.text_width(l) <= 80.0, "aucune ligne ne dépasse la largeur (%s)" % l)
	check_eq(UiStyle.wrap("Dessous\u00a0:\u00a0«\u00a0Aberu\u00a0».", 10.0).size(), 1,
		"pas de coupure aux espaces insécables")


func test_invite_et_boite() -> void:
	var main := _monde()
	await frames(3)
	var hero: Hero = main.hero
	var it: Interaction = main.interaction
	hero.sprite.direction = "up"
	await frames(2)
	check(it.target is Prop and it.target.prop_name == "well", "face au puits, le puits est la cible")
	check(it.prompt.visible, "l'invite est affichée")
	check_eq(it.prompt.verb, "Examiner", "avec le verbe du manifeste")
	var anchor: Vector2 = main.get_viewport().get_canvas_transform() * it.target.prompt_anchor()
	check(it.prompt.position.y + it.prompt.size.y <= anchor.y, "l'invite est au-dessus de la cible")
	hero.sprite.direction = "down"
	await frames(2)
	check(it.target == null and not it.prompt.visible, "dos au puits : plus d'invite")
	hero.sprite.direction = "up"
	await frames(2)
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	it._unhandled_input(ev)
	check(it.box.visible, "E ouvre la boîte de texte")
	check(it.box.lines.size() >= 1 and it.box.lines[0].begins_with("Un puits"), "elle montre le texte du puits")
	check(not it.prompt.visible, "l'invite disparaît pendant la lecture")
	check(main.day_night.paused, "le temps est suspendu")
	hero.input_override = Vector2.RIGHT
	var p := hero.position
	await frames(5)
	check_eq(hero.position, p, "le héros ne bouge pas pendant la lecture")
	check(it.box.typing, "le texte s'écrit (M2-3)")
	it._unhandled_input(ev)
	check(it.box.visible and not it.box.typing, "un premier E écrit tout le texte")
	it._unhandled_input(ev)
	check(not it.box.visible, "E referme la boîte")
	check(not main.day_night.paused, "le temps reprend")
	await frames(5)
	check(hero.position.x > p.x, "le héros repart")
	main.queue_free()


func test_clic_et_aubergiste() -> void:
	Facts.clear()
	var main := _monde()
	await frames(3)
	var hero: Hero = main.hero
	var it: Interaction = main.interaction
	var npc: Npc = null
	for n in main.world.get_children():
		if n is Npc:
			npc = n
	check(npc != null and npc.is_in_group("interactable"), "l'aubergiste est interactif")
	# Clic sur l'aubergiste (à portée, à gauche du héros qui regarde à droite).
	hero.sprite.direction = "right"
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = main.get_viewport().get_canvas_transform() * (npc.global_position + Vector2(0, -16))
	it._unhandled_input(click)
	check(it.showing == npc, "le clic gauche sur l'aubergiste lui parle")
	check_eq(it.box.speaker, "Aubergiste", "son nom en tête de la boîte")
	check_eq(hero.sprite.direction, "left", "le héros se tourne vers lui")
	it._unhandled_input(click)
	check(it.showing == npc and not it.box.typing, "un second clic écrit tout le texte (M2-3)")
	var esc := InputEventAction.new()
	esc.action = "ui_cancel"
	esc.pressed = true
	it._unhandled_input(esc)
	check(it.showing == null, "Échap referme la conversation")
	# Clic sur l'abreuvoir, hors de portée : rien.
	var trough: Prop = null
	for n in main.world.get_children():
		if n is Prop and n.prop_name == "trough":
			trough = n
	click.position = main.get_viewport().get_canvas_transform() * trough.sprite_rect().get_center()
	it._unhandled_input(click)
	check(it.showing == null, "un objet hors de portée ne répond pas au clic")
	main.queue_free()
