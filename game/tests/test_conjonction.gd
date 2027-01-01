# version 0.1.0
extends TestCase
## La conjonction (M4-12d, docs/mecaniques/alchimie-trois-phases.md § 5, D-086) : deux composants en
## donnent un troisième ; ce qui reste ; rien quand ce n'est pas prévu ; ce qu'on en sait avant et
## après ; le grimoire, Refaire, la fenêtre, la sauvegarde ; la Belara contre la charge toxique.


func _reset() -> void:
	Facts.clear()
	Plants.clear()
	Plants.manual_now = 0.0
	Botany.reset()
	Books.reset()
	Alchemy.reset()
	Body.reset()
	Botany.forced_roll = 100
	Inventory.reset_hero()


func _ext(comps: Dictionary) -> String:
	return Alchemy.make_prep("extrait", comps)


func _conjoin(inv: Inventory, key: String, n := 1) -> Dictionary:
	return AlchemyKit.perform(inv, AlchemyKit.CONJOIN, key, "", n, true)


func test_le_fichier() -> void:
	check_eq(AlchemyDB.errors(), PackedStringArray(), "les fiches se lisent")
	check_eq(AlchemyDB.conjunctions().size(), 6, "les six conjonctions de la fiche")
	for cj: Dictionary in AlchemyDB.conjunctions():
		check(cj["gives"] != "lumel", "le Lumel n'en vient jamais (Q32)")
	var ids := ["a", "b", "c"]
	for bad in ["a + b", "a + b = c", "a + b = z : non", "a + a = c : non", "a + b = a : non", "a + b = c : oui\nb + a = c : encore"]:
		check_eq(AlchemyDB.parse_conjunctions(bad, ids)["errors"].size(), 1, "faute vue : %s" % bad)


func test_chaque_conjonction_prevue() -> void:
	for cj: Dictionary in AlchemyDB.conjunctions():
		_reset()
		var inv := Inventory.hero()
		var key := _ext({cj["a"]: 10, cj["b"]: 6})
		inv.add(key, 1)
		var res := _conjoin(inv, key)
		check(res["ok"], "%s : %s" % [cj["gives"], res["why"]])
		check_eq(inv.count(_ext({cj["gives"]: 6, cj["a"]: 4})), 1, "Ȼ 1 et Ȼ 0,6 donnent Ȼ 0,6 de %s, il reste Ȼ 0,4" % cj["gives"])
		check_eq(inv.count(key), 0, "l'extrait est pris")
		check(absf(Plants.now() - 2.0) < 0.01, "deux heures")
		check(Alchemy.is_known(cj["a"]) and Alchemy.is_known(cj["b"]) and Alchemy.is_known(cj["gives"]), "les trois sont connus")
	_reset()


func test_le_reste_ne_bouge_pas() -> void:
	_reset()
	var got := AlchemyKit.conjoined({"meloune": 8, "alcyne": 8, "varbulle": 3, "belara": 2}, AlchemyKit.best_conjunction({"meloune": 8, "alcyne": 8}))
	check_eq(Alchemy.make_prep("extrait", got), _ext({"belara": 10, "varbulle": 3}), "à parts égales, les deux partent ; la Belara déjà là s'ajoute ; le reste ne bouge pas")
	var two := {"meloune": 6, "alcyne": 6, "caldrine": 9, "live": 7}
	check_eq(AlchemyKit.best_conjunction(two)["gives"], "valherbe", "deux unions possibles : celle qui donne le plus")
	_reset()


func test_rien_de_prevu() -> void:
	_reset()
	var inv := Inventory.hero()
	var key := _ext({"varbulle": 10, "phillipenne": 8})
	inv.add(key, 2)
	var res := _conjoin(inv, key)
	check(res["ok"] and res["conjunction"].is_empty(), "on essaie, rien ne se passe")
	check_eq(inv.count(key), 2, "l'extrait reste tel quel")
	check(absf(Plants.now() - 2.0) < 0.01, "seul le temps est perdu")
	check(Alchemy.known().is_empty(), "on n'apprend aucun composant")
	res = _conjoin(inv, key)
	check(not res["ok"] and absf(Plants.now() - 2.0) < 0.01, "déjà essayé : on ne reperd pas deux heures")
	var weak := _ext({"meloune": 10, "alcyne": 4})
	inv.add(weak, 1)
	check(not _conjoin(inv, weak)["ok"], "sous Ȼ 0,5, ça ne se tente pas")
	check(not AlchemyKit.preview(AlchemyKit.CONJOIN, Alchemy.make_prep("potion", {"meloune": 10, "alcyne": 10}))["ok"], "une potion ne se conjoint pas")
	var good := _ext({"meloune": 10, "alcyne": 10})
	inv.add(good, 1)
	check(not AlchemyKit.perform(inv, AlchemyKit.CONJOIN, good)["ok"], "il faut la table")
	_reset()


func test_ce_qu_on_en_sait() -> void:
	_reset()
	var inv := Inventory.hero()
	var key := _ext({"meloune": 10, "alcyne": 10})
	inv.add(key, 3)
	check(AlchemyKit.preview(AlchemyKit.CONJOIN, key)["unsure"], "avant : on ne sait pas")
	check(Alchemy.found_conjunctions("belara").is_empty(), "rien au grimoire")
	_conjoin(inv, key)
	check(not AlchemyKit.preview(AlchemyKit.CONJOIN, key)["unsure"], "après : on sait")
	var j := QuestJournal.new()
	for c in ["meloune", "alcyne", "belara"]:
		var text := "\n".join(j.grimoire_lines({"comp": c}).map(func(l: Array) -> String: return str(l[1])))
		check(text.contains("Union : Meloune + Alcyne = Belara."), "écrite sur la page de : %s" % c)
	j.free()
	var d = JSON.parse_string(JSON.stringify(Alchemy.to_dict()))
	Alchemy.reset()
	check(not Alchemy.pair_tried("alcyne", "meloune"), "oublié")
	Alchemy.from_dict(d)
	check(Alchemy.pair_united("alcyne", "meloune"), "relu d'une sauvegarde")
	_reset()


## Des plantes de Geberg jusqu'à l'antidote : la recette se note, se précise et se refait.
func test_de_la_plante_a_la_recette() -> void:
	_reset()
	var inv := Inventory.hero()
	var heather := ItemState.make("bruyere", 95, ItemState.FRESH)
	var leaf := ItemState.make("muguet_feuille", 95, ItemState.FRESH)
	inv.add(heather, 2)
	inv.add(leaf, 1)
	var a := str(AlchemyKit.perform(inv, AlchemyKit.POUND, heather, "", 2)["out"][0]["key"])
	a = str(AlchemyKit.perform(inv, AlchemyKit.REDUCE, a, "", 1, true)["out"][0]["key"])
	var b := str(AlchemyKit.perform(inv, AlchemyKit.POUND, leaf)["out"][0]["key"])
	var mix := str(AlchemyKit.perform(inv, AlchemyKit.MIX, a, b)["out"][0]["key"])
	var res := _conjoin(inv, mix)
	check(res["ok"] and not res["conjunction"].is_empty(), "bruyère et muguet s'unissent : %s" % res["why"])
	var out := str(res["out"][0]["key"])
	check(Alchemy.components_of(out).has("belara"), "de la Belara, sans miel rouge")
	var node := Alchemy.origin(out)
	check_eq(node.get("g", ""), "conjoindre", "la recette le retient")
	check_eq(Alchemy.recipe_steps(node)[-1], "Je conjoins les composants de l'extrait.", "et le dit")
	check_eq(Alchemy.precision(out, "belara"), Books.ABOUT, "à peu près, tant que les plantes ne sont pas mesurées")
	Books.learn(FloraBook.component_line("bruyere", "meloune"), Books.EXACT, "analyse")
	check_eq(Alchemy.precision(out, "belara"), Books.ABOUT, "une des deux ne suffit pas")
	Books.learn(FloraBook.component_line("muguet_feuille", "alcyne"), Books.EXACT, "analyse")
	check_eq(Alchemy.precision(out, "belara"), Books.EXACT, "les deux mesurées : la Belara se calcule")
	inv.add(heather, 2)
	inv.add(leaf, 1)
	var again := AlchemyKit.redo(inv, node)
	check(again["ok"] and again["key"] == out, "la table la refait : %s" % again["why"])
	_reset()


func test_la_belara_purge() -> void:
	_reset()
	var inv := Inventory.hero()
	var poison := Alchemy.make_prep("potion", {"phillipenne": 20})
	inv.add(poison, 2)
	Body.use(inv, poison)
	var weak := Alchemy.make_prep("potion", {"belara": 17})
	inv.add(weak, 1)
	Body.use(inv, weak)
	check_eq(Body.toxic(), 10, "Ȼ 1,7 : la moitié de la charge")
	var skin := Alchemy.make_prep("pate", {"belara": 23})
	inv.add(skin, 1)
	Body.use(inv, skin)
	check_eq(Body.toxic(), 10, "sur la peau, elle ne purge pas ce qu'on a bu")
	var strong := Alchemy.make_prep("potion", {"belara": 23})
	inv.add(strong, 1)
	Body.use(inv, strong)
	check_eq(Body.toxic(), 0, "Ȼ 2,3 : toute la charge")
	_reset()


func test_la_fenetre() -> void:
	_reset()
	var inv := Inventory.hero()
	var key := _ext({"meloune": 10, "alcyne": 10})
	var none := _ext({"varbulle": 10, "phillipenne": 8})
	inv.add(key, 3)
	inv.add(none, 1)
	var screen := AlchemyScreen.new()
	add_child(screen)
	screen.open()
	check(not screen.choose_gesture(AlchemyKit.CONJOIN), "pas avec la seule trousse")
	screen.close()
	screen.open_table()
	check(screen.choose_gesture(AlchemyKit.CONJOIN) and screen.select_key(key), "à la table")
	check_eq(screen.pile_count(), 1, "un essai à la fois")
	screen.do_gesture(true)
	check_eq(inv.count(_ext({"belara": 10})), 1, "une seule dose essayée")
	check(screen.message.contains("Meloune + Alcyne = Belara"), "l'union se dit : %s" % screen.message)
	screen.select_key(key)
	check_eq(screen.pile_count(), 2, "l'union connue, toute la pile")
	screen.select_key(none)
	screen.do_gesture()
	check(screen.message.begins_with("Rien ne se passe"), "rien de prévu : %s" % screen.message)
	check_eq(inv.count(none), 1, "l'extrait est toujours là")
	await frames(2)
	screen.close()
	screen.queue_free()
	_reset()
