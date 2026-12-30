# version 0.3.0
extends TestCase
## Le grimoire (M4-5e, docs/mecaniques/alchimiste.md § 4, D-077) : les gestes notent la recette de
## ce qu'ils donnent ; une préparation qui fait son effet s'écrit au grimoire ; la table la refait ;
## l'onglet Grimoire du carnet ; la sauvegarde.


func _reset() -> void:
	Facts.clear()
	Plants.clear()
	Plants.manual_now = 0.0
	Botany.reset()
	Alchemy.reset()
	Body.reset()
	Botany.forced_roll = 100  # aucune leçon en travaillant : le test ne dépend pas du hasard
	Inventory.reset_hero()


func _root(q := 95) -> String:
	return ItemState.make("belladone_racine", q, ItemState.FRESH)


func _berries(q := 95) -> String:
	return ItemState.make("airelle_baie", q, ItemState.FRESH)


## Pile une racine de belladone, la lie au saindoux et applique la pâte : rend la clé de la pâte.
func _paste_tried(inv: Inventory) -> String:
	inv.add(_root(), 1)
	var r := AlchemyKit.perform(inv, AlchemyKit.POUND, _root())
	r = AlchemyKit.perform(inv, AlchemyKit.BIND, str(r["out"][0]["key"]), "saindoux")
	var paste := str(r["out"][0]["key"])
	Body.use(inv, paste)
	return paste


## Fait macérer deux poignées d'airelles, concentre l'extrait, le met dans l'eau et boit la potion :
## rend la clé de la potion.
func _virelle_tried(inv: Inventory) -> String:
	inv.add(_berries(), 2)
	var r := AlchemyKit.perform(inv, AlchemyKit.MACERATE, _berries(), "", 2, true)
	r = AlchemyKit.perform(inv, AlchemyKit.REDUCE, str(r["out"][0]["key"]), "", 1, true)
	r = AlchemyKit.perform(inv, AlchemyKit.BIND, str(r["out"][0]["key"]), "eau")
	var t := str(r["out"][0]["key"])
	Body.use(inv, t)
	return t


func test_les_gestes_notent_leur_recette() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.add(_root(), 1)
	var r := AlchemyKit.perform(inv, AlchemyKit.POUND, _root())
	var t := str(r["out"][0]["key"])
	check_eq(Alchemy.origin(t), {"g": "piler", "a": {"i": "belladone_racine"}}, "l'extrait sait d'où il vient")
	r = AlchemyKit.perform(inv, AlchemyKit.DISTILL, t, "", 1, true)
	var rest := {"g": "distiller", "a": {"g": "piler", "a": {"i": "belladone_racine"}}, "o": 1}
	check_eq(Alchemy.origin(str(r["out"][1]["key"])), rest, "distiller : le reste est la seconde sortie")
	r = AlchemyKit.perform(inv, AlchemyKit.BIND, str(r["out"][1]["key"]), "eau", 1, false, 2)
	var node := Alchemy.origin(str(r["out"][0]["key"]))
	check_eq(node, {"g": "lier", "a": rest, "b": {"i": "eau"}, "d": 2}, "la recette finit par sa base, et ses doses")
	check_eq(Alchemy.node_type(node), "potion", "dans l'eau : une potion")
	check_eq(Alchemy.recipe_steps(node)[1], "Je distille l'extrait (j'en garde le reste).", "ce qu'on en garde")
	check_eq(Alchemy.recipe_steps(node)[2], "Je mets l'extrait en base : eau (2 doses).", "et la base")
	var bought := Alchemy.make_prep("extrait", {"varbulle": 10})
	check(Alchemy.origin(bought).is_empty(), "une préparation venue d'ailleurs n'a pas de recette")
	inv.add(bought, 1)
	r = AlchemyKit.perform(inv, AlchemyKit.BIND, bought, "eau")
	check(Alchemy.origin(str(r["out"][0]["key"])).is_empty(), "ni ce qu'on en tire")
	_reset()


func test_une_preparation_reussie_s_ecrit() -> void:
	_reset()
	var inv := Inventory.hero()
	check(Alchemy.recipes().is_empty(), "au départ, aucune recette")
	var paste := _paste_tried(inv)
	var recs := Alchemy.recipes()
	check_eq(recs.size(), 1, "la pâte de belladone a fait voir la nuit : elle s'écrit")
	check_eq(recs[0]["key"], paste, "avec la dernière pâte faite")
	check_eq(Alchemy.recipe_steps(recs[0]["node"]), PackedStringArray(["Je pile : racine inconnue (clochettes pourpres).", "Je mets l'extrait en base : saindoux."]),
		"deux gestes ; la plante pas encore reconnue garde son nom d'inconnue")
	Botany.learn("belladone", "maitre")
	Botany.learn("airelle", "maitre")
	check_eq(Alchemy.recipe_name(recs[0]["node"]), "Pâte · racine de belladone, saindoux", "son nom")
	_paste_tried(inv)
	check_eq(Alchemy.recipes().size(), 1, "la même recette ne s'écrit pas deux fois")
	inv.add(_root(5), 1)
	var r := AlchemyKit.perform(inv, AlchemyKit.POUND, _root(5))
	r = AlchemyKit.perform(inv, AlchemyKit.BIND, str(r["out"][0]["key"]), "saindoux")
	var res := Body.use(inv, str(r["out"][0]["key"]))
	check(res["felt"].is_empty(), "une pâte trop faible ne fait rien")
	check_eq(Alchemy.recipes().size(), 1, "elle n'est pas réussie")
	_virelle_tried(inv)
	recs = Alchemy.recipes()
	check_eq(recs.size(), 2, "la Virelle concentrée allège le pas : deuxième recette")
	check_eq(Alchemy.recipe_steps(recs[1]["node"]), PackedStringArray([
		"Je fais macérer : baies d'airelle.", "Je concentre l'extrait.", "Je mets l'extrait en base : eau."]), "trois gestes, dans l'ordre")
	check_eq(Alchemy.felt_levels("varbulle", "pate"), [0], "le seuil ressenti de la Varbulle")
	_reset()


func test_refaire_a_la_table() -> void:
	_reset()
	var inv := Inventory.hero()
	var t := _virelle_tried(inv)
	var node: Dictionary = Alchemy.recipes()[0]["node"]
	inv.add(_berries(), 1)
	var plan := AlchemyKit.redo_plan(inv, node)
	check(not plan["ok"] and str(plan["why"]).begins_with("Il me manque"), "concentrer demande deux extraits, donc deux poignées")
	check_eq(plan["need"], {"airelle_baie": 2, "eau": 1}, "ce qu'il faut")
	check(absf(float(plan["hours"]) - 9.0 - 1.0 / 12.0) < 0.01, "macérer (une nuit pour les deux), concentrer, mettre en base : 9 h 05")
	var res := AlchemyKit.redo(inv, node)
	check(not res["ok"] and inv.count(_berries()) == 1, "rien n'est pris quand il manque une plante")
	inv.add(_berries(), 1)
	var h0 := Plants.now()
	res = AlchemyKit.redo(inv, node)
	check(res["ok"], "refait : %s" % res["why"])
	check_eq(res["key"], t, "la même potion")
	check_eq(int(res["n"]), 1, "une dose")
	check_eq(inv.count(_berries()), 0, "les deux poignées sont prises")
	check_eq(inv.count(t), 1, "la dose est dans le sac")
	check(absf(Plants.now() - h0 - 9.0 - 1.0 / 12.0) < 0.01, "le temps des gestes a passé")
	inv.remove("eau", 9)
	inv.add(ItemState.make("airelle_baie", 95, ItemState.FRESH), 2)
	check(str(AlchemyKit.redo_plan(inv, node)["why"]).contains("eau"), "la base manque aussi, et ça se dit")
	inv.remove(ItemState.make("airelle_baie", 95, ItemState.FRESH), 2)
	inv.add("eau", 1)
	inv.add(ItemState.make("airelle_baie", 40, ItemState.FRESH), 2)
	inv.add(ItemState.make("airelle_baie", 90, ItemState.FRESH), 1)
	plan = AlchemyKit.redo_plan(inv, node)
	check_eq(plan["pick"], {"airelle_baie": ItemState.make("airelle_baie", 40, ItemState.FRESH), "eau": "eau"}, "la pile qui en a assez")
	_reset()


func test_onglet_grimoire() -> void:
	_reset()
	var inv := Inventory.hero()
	var j := QuestJournal.new()
	check(QuestJournal.TABS.has("grimoire"), "un onglet Grimoire dans le carnet")
	Alchemy.learn("varbulle", "analyse")
	var lines := j.grimoire_lines({"comp": "varbulle"})
	var text := "\n".join(lines.map(func(l: Array) -> String: return str(l[1])))
	check(text.contains("Je l'ai appris en l'analysant à la table."), "comment je l'ai appris")
	check(text.contains("Pâte : ?") and text.contains("Potion : ?"), "les effets pas encore sentis : « ? », même là où il ne fait rien")
	check(text.contains("je ne sais pas encore quoi"), "la belladone n'est pas reconnue : je ne sais pas où le trouver")
	Botany.learn("belladone", "maitre")
	_paste_tried(inv)
	text = "\n".join(j.grimoire_lines({"comp": "varbulle"}).map(func(l: Array) -> String: return str(l[1])))
	check(text.contains("Pâte, Ȼ 1 : permet aux yeux de voir dans le noir"), "senti : l'effet en clair")
	check(text.contains("racine de belladone (beaucoup)"), "où je le trouve, à peu près : je l'ai pilée")
	check(j.component_sources("phillipenne").is_empty(), "la Phillipenne, que je ne connais pas, je ne l'y ai pas trouvée")
	Books.learn("flore/belladone/racine/phillipenne", Books.EXACT, "analyse")
	check(Array(j.component_sources("phillipenne")).has("racine de belladone Ȼ 0,25"), "aux centièmes quand il le faut")
	text = "\n".join(j.grimoire_lines({"recipe": 0}).map(func(l: Array) -> String: return str(l[1])))
	check(text.contains("1. Je pile : racine de belladone."), "la page de la recette")
	check(text.contains("refaire"), "qu'on refait à la table")
	j.free()
	_reset()


func test_fenetre_de_la_table() -> void:
	_reset()
	var inv := Inventory.hero()
	_virelle_tried(inv)
	inv.add(_berries(), 2)
	var screen := AlchemyScreen.new()
	add_child(screen)
	screen.open()
	check(not screen.gesture_list().has(AlchemyKit.REDO), "avec la trousse : pas de Refaire")
	screen.close()
	screen.open_table()
	check(screen.choose_gesture(AlchemyKit.REDO), "à la table : Refaire")
	check_eq(screen.rows.size(), 1, "la liste montre les recettes du grimoire")
	check(screen.current_preview()["ok"], "on peut la refaire")
	screen.do_gesture()
	check_eq(inv.count(_berries()), 0, "E l'a refaite")
	check(screen.choose_gesture(AlchemyKit.POUND), "retour aux gestes")
	check(screen.rows.all(func(r: Dictionary) -> bool: return not r.has("recipe")), "la liste redevient celle du sac")
	screen.close()
	screen.queue_free()
	_reset()


func test_sauvegarde() -> void:
	_reset()
	var inv := Inventory.hero()
	var paste := _paste_tried(inv)
	# Une sauvegarde passe par JSON : les entiers en reviennent flottants.
	var d = JSON.parse_string(JSON.stringify(Alchemy.to_dict()))
	Alchemy.reset()
	check(Alchemy.recipes().is_empty(), "tout oublié")
	Alchemy.from_dict(d)
	check_eq(Alchemy.recipes().size(), 1, "relu : la recette")
	check_eq(Alchemy.felt_levels("varbulle", "pate"), [0], "relu : le seuil senti")
	check_eq(Alchemy.origin(paste), {"g": "lier", "a": {"g": "piler", "a": {"i": "belladone_racine"}}, "b": {"i": "saindoux"}}, "relu : d'où vient la pâte")
	_paste_tried(inv)
	check_eq(Alchemy.recipes().size(), 1, "relue, la recette se reconnaît encore")
	_reset()
