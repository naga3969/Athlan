# version 0.1.0
extends TestCase
## La table d'alchimiste de l'Aberu (M4-5d, docs/mecaniques/alchimiste.md § 2 et § 4, D-074) :
## réduire, distiller, analyser ; la table dans la cuisine, qui ouvre sa fenêtre.

const MAIN := preload("res://scenes/main.tscn")


func _reset() -> void:
	Facts.clear()
	WorldItems.clear()
	Plants.clear()
	Plants.manual_now = 0.0
	HerbRack.clear()
	Botany.reset()
	Alchemy.reset()
	Botany.forced_roll = -1
	Inventory.reset_hero()


func _root(q := 95) -> String:
	return ItemState.make("belladone_racine", q, ItemState.FRESH)


func _tincture() -> String:
	return Alchemy.make_prep("teinture", {"varbulle": 8, "phillipenne": 2})


func test_gestes_de_la_table() -> void:
	check_eq(AlchemyKit.gestures(false), AlchemyKit.GESTURES, "avec la trousse : ses cinq gestes")
	check_eq(AlchemyKit.gestures(true).size(), 8, "à la table : trois de plus")
	for g in AlchemyKit.TABLE_GESTURES:
		check(AlchemyKit.NAMES.has(g) and AlchemyKit.HOURS.has(g), "%s a un nom et une durée" % g)
	check_eq(AlchemyKit.reduce_loss_pct(), 10, "réduire : 10 % de perte à 30")
	check_eq(AlchemyKit.distill_pct(), 60, "distiller : ×0,6 à 30")
	check_eq(AlchemyKit.analyze_chance("meloune"), 60, "analyser la Meloune (difficulté 0) : 60 %")
	check_eq(AlchemyKit.analyze_chance("varbulle"), 30, "la Varbulle (difficulté 3) : 30 %")


func test_reduire() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.add(_tincture(), 5)
	var res := AlchemyKit.perform(inv, AlchemyKit.REDUCE, _tincture())
	check(not res["ok"], "sans table, on ne réduit pas")
	check_eq(inv.count(_tincture()), 5, "rien n'a bougé")
	var h0 := Plants.now()
	res = AlchemyKit.perform(inv, AlchemyKit.REDUCE, _tincture(), "", 1, true)
	check(res["ok"], "à la table, on réduit : %s" % res["why"])
	# Varbulle 0,8 × 2 × 0,9 = 1,44 → 1,4 ; Phillipenne 0,2 × 1,8 = 0,36 → 0,4
	var red := Alchemy.make_prep("teinture", {"varbulle": 14, "phillipenne": 4})
	check_eq(inv.count(red), 1, "deux doses en donnent une, ×2 moins 10 %")
	check_eq(inv.count(_tincture()), 3, "deux doses prises")
	check(absf(Plants.now() - h0 - 1.0) < 0.01, "une heure passe")
	res = AlchemyKit.perform(inv, AlchemyKit.REDUCE, _tincture(), "", 2, true)
	check(not res["ok"], "toute la pile, c'est quatre doses : il en reste trois")
	res = AlchemyKit.perform(inv, AlchemyKit.REDUCE, _tincture(), "", 1, true)
	check(res["ok"] and inv.count(red) == 2 and inv.count(_tincture()) == 1, "encore une")
	var pate := Alchemy.make_prep("pate", {"varbulle": 15})
	inv.add(pate, 2)
	check(not AlchemyKit.perform(inv, AlchemyKit.REDUCE, pate, "", 1, true)["ok"], "une pâte ne se réduit pas")
	_reset()


func test_distiller() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.remove("trousse", 1)  # la table a ses propres instruments
	inv.add(_tincture(), 3)
	var h0 := Plants.now()
	var res := AlchemyKit.perform(inv, AlchemyKit.DISTILL, _tincture(), "", 2, true)
	check(res["ok"], "on distille sans la trousse, à la table : %s" % res["why"])
	var ext := Alchemy.make_prep("extrait", {"varbulle": 5})
	check_eq(res["out"], [{"key": ext, "n": 2}], "le plus concentré seul, ×0,6 ; la Phillipenne part au résidu")
	check_eq(inv.count(ext), 2, "deux extraits au sac")
	check_eq(inv.count(_tincture()), 1, "deux teintures prises")
	check(absf(Plants.now() - h0 - 4.0) < 0.01, "deux heures par dose")
	var tie := Alchemy.make_prep("teinture", {"varbulle": 8, "phillipenne": 8})
	inv.add(tie, 1)
	res = AlchemyKit.perform(inv, AlchemyKit.DISTILL, tie, "", 1, true)
	check(not res["ok"] and inv.count(tie) == 1, "à égalité, rien ne se sépare")
	check(not AlchemyKit.preview(AlchemyKit.DISTILL, ext)["ok"], "un extrait pur : rien à séparer")
	check(not AlchemyKit.perform(inv, AlchemyKit.POUND, _root(), "", 1, false)["ok"], "sans trousse ni table, on ne pile pas")
	_reset()


func test_analyser() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.add(_root(), 3)
	var res := AlchemyKit.perform(inv, AlchemyKit.ANALYZE, _root(), "", 1, true)
	check(not res["ok"] and inv.count(_root()) == 3, "plante pas encore reconnue : on ne gâche rien")
	Botany.learn("belladone")
	check(not AlchemyKit.perform(inv, AlchemyKit.ANALYZE, _root())["ok"], "il faut la table")
	Botany.forced_roll = 100
	var h0 := Plants.now()
	res = AlchemyKit.perform(inv, AlchemyKit.ANALYZE, _root(), "", 3, true)
	check(res["ok"], "on analyse : %s" % res["why"])
	check_eq(res["chance"], 30, "chance pour la Varbulle : 30 %")
	check_eq(res["learnt"], "", "jet raté : rien appris")
	check_eq(inv.count(_root()), 2, "mais l'exemplaire est usé, et un seul même sur toute la pile")
	check(absf(Plants.now() - h0 - 1.0) < 0.01, "une heure passe")
	Botany.forced_roll = 1
	res = AlchemyKit.perform(inv, AlchemyKit.ANALYZE, _root(), "", 1, true)
	check_eq(res["learnt"], "varbulle", "jet réussi : le plus concentré qu'on ignore")
	check(Alchemy.is_known("varbulle"), "connue partout")
	check_eq(inv.count(_root()), 1, "l'exemplaire est usé")
	res = AlchemyKit.perform(inv, AlchemyKit.ANALYZE, _root(), "", 1, true)
	check_eq(res["learnt"], "phillipenne", "puis la Phillipenne")
	inv.add(_root(), 1)
	res = AlchemyKit.perform(inv, AlchemyKit.ANALYZE, _root(), "", 1, true)
	check(not res["ok"] and inv.count(_root()) == 1, "tout est connu : on ne gâche rien")
	check(not AlchemyKit.preview(AlchemyKit.ANALYZE, _tincture())["ok"], "on n'analyse pas une préparation")
	_reset()


func test_la_table_dans_la_cuisine() -> void:
	_reset()
	var m := MapData.load_file("res://maps/auberge_salle.txt")
	var found := Vector2i(-1, -1)
	for o in m.objects:
		if o["name"] == "alchemy_table":
			found = o["cell"]
	check(found.x >= 1 and found.x <= 4 and found.y >= 10 and found.y <= 13, "la table est dans la cuisine (%s)" % found)
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	await frames(3)
	var table: Node2D = null
	for n in get_tree().get_nodes_in_group("interactable"):
		if n is Prop and (n as Prop).prop_name == "alchemy_table":
			table = n
	check(table != null, "elle est interactive")
	if table != null:
		check_eq(table.interact.get("verb", ""), "Travailler", "E Travailler")
		var inv := Inventory.hero()
		inv.add(_tincture(), 2)
		main.interaction.activate(table)
		var screen: AlchemyScreen = main.alchemy_screen
		check(screen.is_open and screen.at_table, "la fenêtre s'ouvre, à la table")
		check(main.interaction.showing == null, "sans boîte de texte")
		check(screen.choose_gesture(AlchemyKit.REDUCE), "Réduire est proposé")
		check(screen.select_key(_tincture()), "la teinture est dans la liste")
		check_eq(screen.pile_count(), 1, "deux doses : une réduction")
		screen.do_gesture()
		check_eq(inv.count(Alchemy.make_prep("teinture", {"varbulle": 14, "phillipenne": 4})), 1, "réduite")
		screen.close()
		screen.open()
		check(not screen.at_table and not screen.choose_gesture(AlchemyKit.REDUCE), "la trousse seule : pas de Réduire")
		screen.close()
	main.queue_free()
	await frames(2)
	_reset()
