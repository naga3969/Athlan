# version 0.1.0
extends TestCase
## Qualité et fraîcheur (M4-3, docs/mecaniques/botanique.md § 4 et § 5, D-062) : objets à état
## dans l'inventaire (clés de pile), palier selon l'outil, flétrir au bout du temps (plus lentement
## dans le sac à herbes), sécher au séchoir à herbes, sauvegarde.

const MAIN := preload("res://scenes/main.tscn")
# Muguet en (3,1), séchoir à herbes en (7,2) ; héros en (3,2).
const MINI := """
[terrain]
::::::::::::
::::::::::::
::::::::::::
::::::::::::
[objets]
............
............
...@...y....
............
[plantes]
3,1 : muguet
"""


func _reset() -> void:
	Facts.clear()
	WorldItems.clear()
	Plants.clear()
	HerbRack.clear()
	Botany.reset()
	PlantDB.forced_roll = 0
	Inventory.reset_hero()


func _monde() -> Node2D:
	var m := MapData.parse(MINI)
	m.id = "test_qualite"
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	return main


func test_cles_de_pile_et_paliers() -> void:
	var k := ItemState.make("muguet_fleur", 55, ItemState.FRESH, 3)
	check_eq(k, "muguet_fleur@55:f3", "clé de pile lisible")
	check_eq(ItemState.base(k), "muguet_fleur", "l'objet sous la clé")
	check_eq(ItemState.parse(k), {"id": "muguet_fleur", "quality": 55, "fresh": "f", "age": 3}, "relue")
	check_eq(ItemDB.name_of(k), ItemDB.name_of("muguet_fleur"), "une clé se nomme comme l'objet")
	check(ItemDB.has(k) and ItemDB.icon(k) == ItemDB.icon("muguet_fleur"), "et a sa fiche et son icône")
	var names := []
	for q in [1, 20, 21, 55, 61, 100]:
		names.append(ItemState.tier_name(q))
	check_eq(names, ["médiocre", "médiocre", "ordinaire", "bonne", "belle", "parfaite"], "cinq paliers")
	check_eq([ItemState.snap(3), ItemState.snap(50), ItemState.snap(99)], [15, 55, 95], "arrondi au palier")
	check_eq(ItemState.wilted(k), "muguet_fleur@27:w", "flétrie : qualité de moitié")
	check_eq(ItemState.dried(k), "muguet_fleur@45:s", "sèche : qualité −10, même palier")
	check_eq(ItemState.normalize("pain_seigle"), "pain_seigle", "un pain n'a pas d'état")
	check_eq(ItemState.normalize("muguet_fleur"), "muguet_fleur@35:f0", "une plante sans état : ordinaire, fraîche")
	check_eq(ItemState.short_label("muguet_fleur@75:s"), "belle, sèche", "mot court de la liste")


func test_piles_distinctes_dans_le_sac() -> void:
	Plants.clear()
	var inv := Inventory.new()
	inv.add(ItemState.make("muguet_fleur", 55, ItemState.FRESH), 2)
	inv.add(ItemState.make("muguet_fleur", 15, ItemState.FRESH), 1)
	inv.add(ItemState.make("muguet_fleur", 55, ItemState.FRESH), 1)
	check_eq(inv.entries().size(), 2, "deux paliers, deux lignes")
	check_eq(inv.entries()[0]["id"], "muguet_fleur@55:f0", "la meilleure d'abord")
	check_eq(inv.count("muguet_fleur"), 4, "compter par l'objet : toutes les piles")
	check_eq(inv.count("muguet_fleur@55:f0"), 3, "compter une pile")
	check_eq(inv.remove("muguet_fleur", 1), 1, "retirer par l'objet")
	check_eq(inv.count("muguet_fleur@15:f0"), 0, "la moins bonne part d'abord")
	check(inv.has("muguet_fleur", 3), "has() compte toutes les piles")


func test_palier_selon_l_outil() -> void:
	_reset()
	var inv := Inventory.hero()
	PlantDB.forced_roll = 20
	check(inv.has("couteau"), "le couteau du départ")
	check_eq(PlantDB.harvest_quality("fleur", inv), 55, "au couteau : 30 + 20 → bonne")
	check_eq(PlantDB.harvest_quality("fruit", inv), 55, "un fruit, à la main sans perte")
	inv.unequip("main")
	inv.remove("couteau", 9)
	check_eq(PlantDB.harvest_quality("fleur", inv), 35, "à la main : −20 → ordinaire")
	inv.add("faucille")
	check_eq(PlantDB.harvest_quality("feuille", inv), 55, "la faucille vaut le couteau")
	PlantDB.forced_roll = 40
	check_eq(ItemState.tier_name(PlantDB.harvest_quality("fleur", inv)), "belle", "meilleur jet : belle")
	# En jeu : la cueillette met une pile fraîche, du palier dit, dans le sac.
	var main := _monde()
	await frames(3)
	var muguet: Plant = null
	for n in main.world.get_children():
		if n is Plant:
			muguet = n
	PlantDB.forced_roll = 20
	inv = Inventory.hero()
	inv.unequip("main")
	inv.remove("couteau", 9)
	inv.remove("faucille", 9)
	check_eq(muguet.harvest("fleur"), "", "cueillie à la main")
	check_eq(inv.count("muguet_fleur@35:f0"), 1, "fleurs ordinaires et fraîches dans le sac")
	check(ExchangeNotice.label({"gain": true, "id": "muguet_fleur@35:f0", "n": 1}).ends_with("(ordinaire)"),
		"l'annonce dit le palier")
	main.queue_free()
	await frames(2)
	_reset()


func test_fletrir_au_bout_du_temps() -> void:
	Plants.clear()
	var inv := Inventory.new()
	inv.add(ItemState.make("muguet_fleur", 55, ItemState.FRESH), 2)  # à 0 h ; une fleur tient 2 jours
	inv.age_to(36.0)
	check_eq(inv.count("muguet_fleur@55:f6"), 2, "36 h : encore fraîches (âge 6 quarts de jour)")
	var wilted := inv.age_to(48.0)
	check_eq(inv.count("muguet_fleur@27:w"), 2, "2 jours : flétries, qualité de moitié")
	check_eq(Array(wilted), ["muguet_fleur@27:w"], "age_to dit ce qui vient de flétrir")
	inv.age_to(24.0 * 30)
	check_eq(inv.count("muguet_fleur@27:w"), 2, "flétries, elles ne bougent plus")
	# Le sac à herbes double le temps.
	Plants.clear()
	var inv2 := Inventory.new()
	inv2.add("sac_herbes")
	inv2.equip("sac_herbes")
	inv2.add(ItemState.make("muguet_fleur", 55, ItemState.FRESH), 1)
	check(inv2.is_herb_bag("ceinture"), "le sac à herbes est à la ceinture")
	check_eq(inv2.count_in("ceinture", "muguet_fleur"), 1, "les fleurs y sont rangées")
	inv2.age_to(48.0)
	check_eq(inv2.count("muguet_fleur@55:f4"), 1, "2 jours dans le sac à herbes : encore fraîches")
	check(ItemState.detail_lines("muguet_fleur@55:f4", true)[1].contains("dans 2 jours"), "le détail dit quand elles flétriront")
	inv2.age_to(96.0)
	check_eq(inv2.count("muguet_fleur@27:w"), 1, "4 jours : flétries")
	# Les racines tiennent dix jours.
	check_eq(ItemState.wilt_age("belladone_racine"), 40, "racine : 10 jours")


func test_secher() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.add(ItemState.make("muguet_fleur", 55, ItemState.FRESH), 3)
	inv.add(ItemState.make("muguet_feuille", 35, ItemState.WILTED), 1)
	var dry_arnica := inv.count("arnica")
	check(dry_arnica > 0, "l'arnica du départ est déjà sèche")
	var k := "test:7,2"
	check_eq(HerbRack.hang(k, inv), 4, "fraîches et flétries vont au séchoir")
	check_eq(inv.count("muguet_fleur"), 0, "elles ont quitté le sac")
	check_eq(inv.count("arnica"), dry_arnica, "pas les herbes déjà sèches")
	check_eq(HerbRack.hang(k, inv), 0, "un séchoir chargé n'en prend pas d'autres")
	Plants.manual_now = 6.0
	check(HerbRack.take_down(k, inv).is_empty(), "6 h plus tard, pas encore sèches")
	check_eq(HerbRack.hours_left(k), 6.0, "encore 6 h")
	Plants.manual_now = 12.0
	var got := HerbRack.take_down(k, inv)
	check_eq(got, {"muguet_fleur@45:s": 3, "muguet_feuille@25:s": 1}, "une nuit : sèches, qualité −10")
	check_eq(inv.count("muguet_fleur@45:s"), 3, "de retour dans le sac")
	check(HerbRack.contents(k).is_empty(), "le séchoir est vide")
	inv.age_to(24.0 * 60)
	check_eq(inv.count("muguet_fleur@45:s"), 3, "sèches, elles se gardent")
	_reset()


func test_le_sechoir_en_jeu_et_la_sauvegarde() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	var rack: HerbRack = null
	for n in main.world.get_children():
		if n is HerbRack:
			rack = n
	check(rack != null, "la lettre y pose un séchoir à herbes")
	check(not AssetsDB.prop("herb_rack").is_empty() and AssetsDB.prop("herb_rack").has("open_texture"),
		"son dessin, vide et chargé, est au manifeste")
	check_eq(rack.interact.get("verb"), "Suspendre mes herbes", "invite du séchoir vide")
	rack.on_activate()
	check(str(rack.interact.get("text")).contains("rien à faire sécher"), "sans herbes fraîches, rien")
	Inventory.hero().add(ItemState.make("muguet_fleur", 75, ItemState.FRESH), 2)
	rack.on_activate()
	check(rack.is_open, "chargé : il montre ses bouquets")
	check(str(rack.interact.get("text")).contains("2 bouquets"), "il le dit : « %s »" % rack.interact.get("text"))
	check_eq(rack.interact.get("verb"), "Regarder les herbes", "pendant qu'elles sèchent")
	# La sauvegarde garde ce qui sèche.
	var saved: Dictionary = JSON.parse_string(JSON.stringify(HerbRack.to_dict()))
	HerbRack.clear()
	HerbRack.from_dict(saved)
	check_eq(HerbRack.contents(rack.rack_key), {"muguet_fleur@75:f0": 2}, "relu de la sauvegarde")
	var inv_saved: Dictionary = JSON.parse_string(JSON.stringify(Inventory.hero().to_dict()))
	var inv2 := Inventory.from_dict(inv_saved)
	check_eq(inv2.to_dict()["main"], Inventory.hero().to_dict()["main"], "les piles à état reviennent telles quelles")
	main.day_night.advance(12.5)
	rack.refresh()
	check_eq(rack.interact.get("verb"), "Décrocher les herbes sèches", "une nuit plus tard")
	rack.on_activate()
	check_eq(Inventory.hero().count("muguet_fleur@65:s"), 2, "décrochées, sèches, encore belles")
	check(not rack.is_open, "le séchoir est vide")
	main.queue_free()
	await frames(2)
	_reset()
