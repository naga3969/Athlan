# version 0.2.0
extends TestCase
## La table d'alchimiste de l'Aberu (M4-5d, refaite en M4-12c : alchimie-trois-phases.md § 1 et § 2,
## D-074, D-085) : macérer, distiller en deux, calciner, concentrer, analyser ; la table dans la cuisine, qui ouvre sa fenêtre.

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


func _extract() -> String:
	return Alchemy.make_prep("extrait", {"varbulle": 8, "phillipenne": 2})


func test_gestes_de_la_table() -> void:
	check_eq(AlchemyKit.gestures(false), AlchemyKit.GESTURES, "avec la trousse : le minimum, quatre gestes")
	check_eq(AlchemyKit.gestures(true).size(), 9, "à la table : cinq de plus")
	for g in AlchemyKit.TABLE_GESTURES:
		check(AlchemyKit.NAMES.has(g) and AlchemyKit.HOURS.has(g), "%s a un nom et une durée" % g)
	check_eq(AlchemyKit.reduce_loss_pct(), 10, "concentrer : 10 % de perte à 30")
	check_eq(AlchemyKit.distill_pct(), 60, "distiller : ×0,6 à 30")
	check_eq(AlchemyKit.analyze_chance("meloune"), 60, "analyser la Meloune (difficulté 0) : 60 %")
	check_eq(AlchemyKit.analyze_chance("varbulle"), 30, "la Varbulle (difficulté 3) : 30 %")


func test_concentrer() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.add(_extract(), 5)
	var res := AlchemyKit.perform(inv, AlchemyKit.REDUCE, _extract())
	check(not res["ok"], "sans table, on ne concentre pas")
	check_eq(inv.count(_extract()), 5, "rien n'a bougé")
	var h0 := Plants.now()
	res = AlchemyKit.perform(inv, AlchemyKit.REDUCE, _extract(), "", 1, true)
	check(res["ok"], "à la table, on concentre : %s" % res["why"])
	# Varbulle 0,8 × 2 × 0,9 = 1,44 → 1,4 ; Phillipenne 0,2 × 1,8 = 0,36 → 0,4
	var red := Alchemy.make_prep("extrait", {"varbulle": 14, "phillipenne": 4})
	check_eq(inv.count(red), 1, "deux doses en donnent une, ×2 moins 10 %")
	check_eq(inv.count(_extract()), 3, "deux doses prises")
	check(absf(Plants.now() - h0 - 1.0) < 0.01, "une heure passe")
	res = AlchemyKit.perform(inv, AlchemyKit.REDUCE, _extract(), "", 2, true)
	check(not res["ok"], "toute la pile, c'est quatre doses : il en reste trois")
	res = AlchemyKit.perform(inv, AlchemyKit.REDUCE, _extract(), "", 1, true)
	check(res["ok"] and inv.count(red) == 2 and inv.count(_extract()) == 1, "encore une")
	var pate := Alchemy.make_prep("pate", {"varbulle": 15})
	inv.add(pate, 2)
	check(not AlchemyKit.perform(inv, AlchemyKit.REDUCE, pate, "", 1, true)["ok"], "une pâte finie ne se concentre pas")
	_reset()


func test_distiller() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.remove("trousse", 1)  # la table a ses propres instruments
	inv.add(_extract(), 3)
	var h0 := Plants.now()
	var res := AlchemyKit.perform(inv, AlchemyKit.DISTILL, _extract(), "", 2, true)
	check(res["ok"], "on distille sans la trousse, à la table : %s" % res["why"])
	var ext := Alchemy.make_prep("extrait", {"varbulle": 5})
	var rest := Alchemy.make_prep("extrait", {"phillipenne": 1})
	check_eq(res["out"], [{"key": ext, "n": 2}, {"key": rest, "n": 2}], "deux extraits : le plus fort seul, ×0,6 ; le reste, ×0,7")
	check_eq([inv.count(ext), inv.count(rest)], [2, 2], "les quatre au sac")
	check_eq(inv.count(_extract()), 1, "deux extraits pris")
	check(absf(Plants.now() - h0 - 4.0) < 0.01, "deux heures par dose")
	var tie := Alchemy.make_prep("extrait", {"varbulle": 8, "phillipenne": 8})
	inv.add(tie, 1)
	res = AlchemyKit.perform(inv, AlchemyKit.DISTILL, tie, "", 1, true)
	check(not res["ok"] and inv.count(tie) == 1, "à égalité, rien ne se sépare")
	check(not AlchemyKit.preview(AlchemyKit.DISTILL, ext)["ok"], "un extrait pur : rien à séparer")
	check(not AlchemyKit.perform(inv, AlchemyKit.POUND, _root(), "", 1, false)["ok"], "sans trousse ni table, on ne pile pas")
	_reset()


func test_macerer() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.add(_root(), 3)
	var res := AlchemyKit.perform(inv, AlchemyKit.MACERATE, _root(), "", 3, true)
	check(res["ok"], "on macère : %s" % res["why"])
	check_eq(inv.count(Alchemy.make_prep("extrait", {"varbulle": 12})), 3, "×0,8, et la Phillipenne (Ȼ 0,25 au grand livre) reste dans la racine")
	check(absf(Plants.now() - 8.0) < 0.001, "une seule nuit pour les trois fioles")
	check(not AlchemyKit.perform(inv, AlchemyKit.MACERATE, _root(), "", 1, true)["ok"], "plus de racine : rien")
	_reset()


func test_calciner() -> void:
	_reset()
	var inv := Inventory.hero()
	var three := Alchemy.make_prep("extrait", {"varbulle": 8, "meloune": 5, "phillipenne": 2})
	inv.add(three, 1)
	var res := AlchemyKit.perform(inv, AlchemyKit.CALCINE, three, "", 1, true)
	check(res["ok"], "on calcine : %s" % res["why"])
	var two := Alchemy.make_prep("extrait", {"meloune": 5, "phillipenne": 2})
	check_eq(res["out"], [{"key": two, "n": 1}], "le plus fort détruit, les autres intacts")
	check(absf(Plants.now() - 0.5) < 0.01, "une demi-heure")
	res = AlchemyKit.perform(inv, AlchemyKit.CALCINE, two, "", 1, true)
	var one := Alchemy.make_prep("extrait", {"phillipenne": 2})
	check_eq(inv.count(one), 1, "et ça se répète")
	check(not AlchemyKit.perform(inv, AlchemyKit.CALCINE, one, "", 1, true)["ok"], "un seul composant : il ne resterait rien")
	check_eq(inv.count(one), 1, "l'extrait n'est pas perdu")
	var tie := Alchemy.make_prep("extrait", {"varbulle": 8, "phillipenne": 8, "meloune": 3})
	check_eq(AlchemyKit.preview(AlchemyKit.CALCINE, tie)["out"][0]["key"], Alchemy.make_prep("extrait", {"meloune": 3}), "à égalité, les deux plus forts partent")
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
	check(not AlchemyKit.preview(AlchemyKit.ANALYZE, _extract())["ok"], "on n'analyse pas une préparation")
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
		inv.add(_extract(), 2)
		main.interaction.activate(table)
		var screen: AlchemyScreen = main.alchemy_screen
		check(screen.is_open and screen.at_table, "la fenêtre s'ouvre, à la table")
		check(main.interaction.showing == null, "sans boîte de texte")
		check(screen.choose_gesture(AlchemyKit.REDUCE), "Concentrer est proposé")
		check(screen.select_key(_extract()), "l'extrait est dans la liste")
		check_eq(screen.pile_count(), 1, "deux doses : une seule fois")
		screen.do_gesture()
		check_eq(inv.count(Alchemy.make_prep("extrait", {"varbulle": 14, "phillipenne": 4})), 1, "concentré")
		screen.close()
		screen.open()
		check(not screen.at_table and not screen.choose_gesture(AlchemyKit.REDUCE), "la trousse seule : pas de Concentrer")
		screen.close()
	main.queue_free()
	await frames(2)
	_reset()
