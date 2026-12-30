# version 0.1.0
extends TestCase
## Les bases et l'effet selon la base (M4-12a, M4-12b, docs/mecaniques/alchimie-trois-phases.md § 3
## et § 4, D-084, D-085) : durée et force, doses, les trois colonnes de chaque composant, enduire un
## objet, l'eau du puits, la conversion d'une ancienne sauvegarde.

const BASES := {"saindoux": ["pate", 100, 100], "graisse_mouton": ["pate", 200, 80], "beurre_coco": ["pate", 50, 130],
	"eau": ["potion", 100, 100], "vin": ["potion", 200, 80], "eau_de_vie": ["potion", 50, 130],
	"huile_lin": ["huile", 100, 100], "huile_poix": ["huile", 200, 80], "huile_noix": ["huile", 50, 130]}


func _reset() -> void:
	Facts.clear()
	Plants.clear()
	Plants.manual_now = 0.0
	Botany.reset()
	Alchemy.reset()
	Body.reset()
	Botany.forced_roll = 100
	Inventory.reset_hero()


func test_duree_et_force_de_chaque_base() -> void:
	_reset()
	var inv := Inventory.hero()
	check_eq([inv.count("saindoux"), inv.count("eau")], [3, 3], "au départ, de quoi lier trois pâtes et trois potions")
	var ext := Alchemy.make_prep("extrait", {"virelle": 10})
	for id: String in BASES:
		var want: Array = BASES[id]
		check(ItemDB.has(id) and ItemDB.icon(id) != null, "%s : une fiche et une icône" % id)
		check_eq(Alchemy.base_info(id), {"type": want[0], "duration_pct": want[1], "force_pct": want[2]}, id)
		var p := AlchemyKit.preview(AlchemyKit.BIND, ext, id)
		var key := str(p["out"][0]["key"])
		check_eq(ItemState.base(key), want[0], "%s donne : %s" % [id, want[0]])
		check_eq(Alchemy.components_of(key), {"virelle": int(want[2]) / 10}, "%s : la force multiplie la concentration" % id)
		check(absf(Body.dose_hours(key) - int(want[1]) / 100.0) < 0.001, "%s : la durée" % id)
		check_eq(Alchemy.base_of(key), id, "la clé porte sa base")
	check_eq(AlchemyKit.preview(AlchemyKit.BIND, ext, "pain_seigle")["ok"], false, "un pain n'est pas une base")
	check(not AlchemyKit.preview(AlchemyKit.BIND, "belladone_racine", "eau")["ok"], "une plante doit d'abord être réduite")
	var pate := Alchemy.make_prep("pate", {"virelle": 10})
	check(not AlchemyKit.preview(AlchemyKit.BIND, pate, "eau")["ok"], "une pâte est finie : elle ne change plus de base")
	_reset()


## Les exemples de la fiche.
func test_doses_et_exemples() -> void:
	_reset()
	var inv := Inventory.hero()
	var ext := Alchemy.make_prep("extrait", {"varbulle": 30, "phillipenne": 4})
	inv.add(ext, 1)
	var h0 := Plants.now()
	var res := AlchemyKit.perform(inv, AlchemyKit.BIND, ext, "saindoux", 1, false, 3)
	check(res["ok"], "trois doses d'un extrait fort, sur soi : %s" % res["why"])
	check_eq(inv.count(Alchemy.make_prep("pate", {"varbulle": 10, "phillipenne": 1}, "saindoux")), 3, "la concentration divisée d'autant")
	check_eq([inv.count(ext), inv.count("saindoux")], [0, 2], "une dose d'extrait et une de base")
	check(absf(Plants.now() - h0 - 1.0 / 12.0) < 0.001, "cinq minutes")
	check_eq(AlchemyKit.based({"virelle": 8}, 130, 1), {"virelle": 10}, "très belles airelles dans l'eau-de-vie : Ȼ 1, le seuil")
	check_eq(AlchemyKit.based({"alcyne": 18}, 130, 1), {"alcyne": 23}, "muguet concentré dans l'eau-de-vie : Ȼ 2,3, le seuil juste")
	check_eq(AlchemyKit.based({"varbulle": 10}, 80, 1), {"varbulle": 8}, "à la graisse de mouton : sous le seuil")
	var strong := Alchemy.make_prep("pate", {"varbulle": 12}, "graisse_mouton")
	inv.add(strong, 1)
	Body.use(inv, strong)
	check_eq(Array(Body.status_lines()), ["Yeux de nuit — 2 h"], "et une plus belle racine fait voir deux heures")
	_reset()


func test_l_effet_depend_de_la_base() -> void:
	_reset()
	for c in AlchemyDB.ids():
		var th: Dictionary = AlchemyDB.component(c)["thresholds"]
		check(th.has_all(ItemDB.BASE_TYPES), "%s : trois colonnes" % c)
		var some := ItemDB.BASE_TYPES.any(func(t: String) -> bool: return not AlchemyDB.thresholds(c, t).is_empty())
		check(some != bool(AlchemyDB.component(c)["waiting"]), "%s : un effet quelque part, ou en attente" % c)
	check_eq(AlchemyDB.ids().filter(func(c: String) -> bool: return AlchemyDB.component(c)["waiting"]), ["lumini", "obscuranti"], "seuls les catalyseurs attendent (Q38)")
	check(Body.effect_text("malerne", "pate", 0).contains("protège"), "la correction d'Antoine : la Malerne en pâte protège de la magie")
	check(not Body.is_poison("albina"), "l'Albina détecte les poisons, elle n'en est pas un")
	var inv := Inventory.hero()
	var drink := Alchemy.make_prep("potion", {"varbulle": 20})
	var paste := Alchemy.make_prep("pate", {"varbulle": 20})
	inv.add(drink, 1)
	inv.add(paste, 1)
	var res := Body.use(inv, drink)
	check(res["ok"] and not Body.sees_in_dark() and res["felt"].is_empty(), "bue, la Varbulle ne fait rien")
	Body.use(inv, paste)
	check(Body.sees_in_dark(), "sur les yeux, elle fait voir la nuit")
	var ext := Alchemy.make_prep("extrait", {"varbulle": 20})
	inv.add(ext, 1)
	check(Body.verb(ext).is_empty() and not Body.use(inv, ext)["ok"], "un extrait ne sert pas tel quel")
	check_eq(inv.count(ext), 1, "et ne se perd pas")
	_reset()


func test_enduire_un_objet() -> void:
	_reset()
	var inv := Inventory.hero()
	var oil := Alchemy.make_prep("huile", {"cladone": 10, "phillipenne": 5}, "huile_poix")
	inv.add(oil, 2)
	check_eq(Body.verb(oil), "Enduire", "une huile s'enduit")
	inv.unequip("main")
	check(not Body.use(inv, oil)["ok"] and inv.count(oil) == 2, "les mains vides : rien à enduire, rien de perdu")
	inv.equip("couteau")
	var res := Body.use(inv, oil)
	check(res["ok"] and res["title"] == ItemDB.name_of("couteau"), "le couteau en main")
	check(res["text"].contains("stérilise"), "l'effet sur l'objet : %s" % res["text"])
	check(not res["text"].contains("poison"), "le poison ne se voit pas")
	check_eq(Body.toxic(), 0, "et n'entre pas dans le corps")
	check(Body.active().is_empty(), "rien n'agit sur le héros")
	Plants.manual_now = 1.5
	check_eq(Body.coat_of("couteau")["key"], oil, "la poix tient encore")
	check(Body.coat_lines("couteau")[0].contains("30 min"), "le temps qui reste, dans le détail du sac")
	check(Array(Body.status_lines()).any(func(l: String) -> bool: return l.contains("huile — 30 min")), "et sous la mini-carte")
	var d = JSON.parse_string(JSON.stringify(Body.to_dict()))
	Body.reset()
	check(Body.coat_of("couteau").is_empty(), "tout oublié")
	Body.from_dict(d)
	check(not Body.coat_of("couteau").is_empty(), "relu : le couteau est encore enduit")
	Plants.manual_now = 2.0
	check(Body.coat_of("couteau").is_empty() and Body.status_lines().is_empty(), "deux heures : plus rien")
	_reset()


func test_l_eau_du_puits() -> void:
	_reset()
	var inv := Inventory.hero()
	for name in ["well", "trough"]:
		inv.remove("eau", 99)
		var p := Prop.new()
		p.setup(name)
		add_child(p)
		check_eq(p.fill(), 6, "%s : on repart avec six fioles d'eau" % name)
		check_eq(p.fill(), 0, "sans plus")
		check_eq(inv.count("eau"), 6, "au sac")
		p.queue_free()
	await frames(1)
	_reset()


## Les bases en vente : la servante (cuisine) et le forgeron, prix payés, objets reçus.
func test_bases_en_vente() -> void:
	_reset()
	for path in ["servante", "forgeron"]:
		check_eq(Dialogue.load_file("res://dialogues/%s.txt" % path).errors.size(), 0, "%s.txt se lit" % path)
	var text := FileAccess.get_file_as_string("res://dialogues/servante.txt") + FileAccess.get_file_as_string("res://dialogues/forgeron.txt")
	for id in ["saindoux", "vin", "eau_de_vie", "huile_lin"]:
		check(text.contains("~ donne 2 " + id), "%s se trouve autour de l'Aberu" % id)
	_reset()


## Une sauvegarde d'avant les trois phases (format 1) : rien ne se perd.
func test_ancienne_sauvegarde() -> void:
	_reset()
	var old := {"format": 1, "facts": ["teinture_bue"],
		"inventory": {"main": {"pate#varbulle=9+phillipenne=2": 2, "teinture#virelle=10": 1, "extrait#meloune=5": 1, "pomme": 3}},
		"world": {"containers": {"auberge:1,1": {"teinture#alcyne=8": 1}}},
		"alchemy": {"known": {"varbulle": "geste"}, "seen": {"varbulle": 0}, "felt": {"varbulle": [0], "virelle": [0], "arnide": [0, 1]},
			"origins": {"pate#varbulle=9+phillipenne=2": {"g": "piler", "a": {"i": "belladone_racine"}}},
			"recipes": [
				{"key": "pate#varbulle=9+phillipenne=2", "node": {"g": "piler", "a": {"i": "belladone_racine"}}, "felt": ["voir"]},
				{"key": "teinture#virelle=10", "node": {"g": "reduire", "a": {"g": "macerer", "a": {"i": "airelle_baie"}}}, "felt": ["pas"]},
				{"key": "extrait#virelle=10", "node": {"g": "diluer", "a": {"g": "decanter", "a": {"g": "macerer", "a": {"i": "airelle_baie"}}, "o": 1.0}}, "felt": ["pas"]}]}}
	var d := SaveGame.upgrade(JSON.parse_string(JSON.stringify(old)))
	check_eq(int(d["format"]), SaveGame.FORMAT, "au format d'aujourd'hui")
	check_eq(d["inventory"]["main"].keys(), ["extrait#meloune=5", "pate#saindoux:varbulle=9+phillipenne=2", "pomme", "potion#eau:virelle=10"],
		"une pâte au saindoux, une potion à l'eau, un extrait inchangé")
	check(d["world"]["containers"]["auberge:1,1"].has("potion#eau:alcyne=8"), "dans les coffres aussi")
	check_eq(d["facts"], ["teinture_bue"], "le reste ne bouge pas")
	Alchemy.from_dict(d["alchemy"])
	check_eq(Alchemy.felt_levels("varbulle", "pate"), [0], "la Varbulle : sentie en pâte")
	check_eq(Alchemy.felt_levels("virelle", "potion"), [0], "la Virelle : en potion")
	check_eq([Alchemy.felt_levels("arnide", "pate"), Alchemy.felt_levels("arnide", "potion")], [[0], [0]], "l'Arnide : les deux")
	var recs := Alchemy.recipes()
	check_eq(recs.size(), 3, "les trois recettes")
	check_eq(recs[0]["node"], {"g": "lier", "a": {"g": "piler", "a": {"i": "belladone_racine"}}, "b": {"i": "saindoux"}}, "avec leur base")
	check_eq(Array(Alchemy.recipe_steps(recs[1]["node"])).size(), 3, "macérer, concentrer, mettre en base")
	check_eq(recs[2]["node"]["a"], {"g": "distiller", "a": {"g": "macerer", "a": {"i": "airelle_baie"}}, "o": 1}, "décanter devient distiller, diluer disparaît")
	check_eq(Alchemy.node_type(recs[2]["node"]), "potion", "un extrait bu devient une potion à l'eau")
	check(not Alchemy.origin("pate#saindoux:varbulle=9+phillipenne=2").is_empty(), "la pâte du sac sait d'où elle vient")
	_reset()
