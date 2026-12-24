# version 0.2.0
extends TestCase
## La trousse d'alchimiste (M4-5b, docs/mecaniques/alchimiste.md § 2, D-072) : piler, macérer,
## décanter, mélanger, diluer ; le temps qui passe ; la fenêtre ouverte depuis le sac.

const MAIN := preload("res://scenes/main.tscn")
const MINI := """
[terrain]
::::::::
::::::::
::::::::
[objets]
........
...@....
........
"""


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


func test_la_trousse_au_depart() -> void:
	_reset()
	check(ItemDB.has("trousse"), "la trousse a sa fiche")
	check(ItemDB.icon("trousse") != null, "et son icône")
	var inv := Inventory.hero()
	check_eq(inv.count("trousse"), 1, "le héros part avec sa trousse (proposé)")
	check(AlchemyKit.has_kit(inv), "il l'a")
	check(AlchemyKit.is_raw(_root()) and not AlchemyKit.is_raw("pain_seigle"), "une racine se travaille, un pain non")
	check(not AlchemyKit.is_raw(Alchemy.make_prep("pate", {"varbulle": 9})), "une pâte n'est pas une plante")
	inv.remove("trousse", 1)
	inv.add(_root(), 1)
	var res := AlchemyKit.perform(inv, AlchemyKit.POUND, _root())
	check(not res["ok"], "sans trousse, rien")
	check_eq(inv.count(_root()), 1, "la racine reste")
	_reset()


func test_piler() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.add(_root(), 2)
	var res := AlchemyKit.perform(inv, AlchemyKit.POUND, _root())
	check(res["ok"], "on pile : %s" % res["why"])
	var pate := Alchemy.make_prep("pate", {"varbulle": 15, "phillipenne": 4})
	check_eq(res["out"], [{"key": pate, "n": 1}], "une pâte, tous les composants sans perte")
	check_eq(inv.count(pate), 1, "au sac")
	check_eq(inv.count(_root()), 1, "une racine usée")
	check(absf(Plants.now() - 1.0 / 6.0) < 0.001, "dix minutes ont passé")
	check(not AlchemyKit.preview(AlchemyKit.POUND, pate)["ok"], "on ne pile pas une pâte")
	check(not AlchemyKit.preview(AlchemyKit.POUND, "pain_seigle")["ok"], "ni un pain")
	_reset()


func test_macerer_toute_la_pile() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.add(_root(), 3)
	var res := AlchemyKit.perform(inv, AlchemyKit.MACERATE, _root(), "", 3)
	var t := Alchemy.make_prep("teinture", {"varbulle": 12, "phillipenne": 3})
	check(res["ok"], "on macère")
	check_eq(inv.count(t), 3, "trois teintures, ×0,8 (Ȼ 1,5 → 1,2 ; Ȼ 0,4 → 0,3)")
	check_eq(inv.count("belladone_racine"), 0, "les trois racines usées")
	check(absf(Plants.now() - 8.0) < 0.001, "une seule nuit pour les trois fioles")
	var p := AlchemyKit.preview(AlchemyKit.POUND, _root(), "", 3)
	check(absf(float(p["hours"]) - 0.5) < 0.001, "piler trois racines : trois fois dix minutes")
	check(not AlchemyKit.perform(inv, AlchemyKit.MACERATE, _root())["ok"], "plus de racine : rien")
	_reset()


func test_decanter() -> void:
	_reset()
	var inv := Inventory.hero()
	var t := Alchemy.make_prep("teinture", {"varbulle": 12, "phillipenne": 3})
	inv.add(t, 1)
	var res := AlchemyKit.perform(inv, AlchemyKit.DECANT, t)
	check(res["ok"], "on décante")
	var ext := Alchemy.make_prep("extrait", {"varbulle": 7, "phillipenne": 1})
	var rest := Alchemy.make_prep("teinture", {"phillipenne": 3})
	check_eq(inv.count(ext), 1, "un extrait : la Varbulle ×0,6, un quart de la Phillipenne")
	check_eq(inv.count(rest), 1, "et le reste : la Phillipenne seule")
	check_eq(inv.count(t), 0, "la teinture est usée")
	check(absf(Plants.now() - 8.0) < 0.001, "une nuit")
	var tie := Alchemy.make_prep("teinture", {"varbulle": 8, "phillipenne": 8})
	inv.add(tie, 1)
	var r2 := AlchemyKit.perform(inv, AlchemyKit.DECANT, tie)
	check(not r2["ok"], "à égalité, rien ne se sépare")
	check_eq(inv.count(tie), 1, "la teinture reste entière")
	check(absf(Plants.now() - 8.0) < 0.001, "et le temps ne passe pas")
	check(not AlchemyKit.preview(AlchemyKit.DECANT, rest)["ok"], "un seul composant : rien à séparer")
	check(not AlchemyKit.preview(AlchemyKit.DECANT, ext)["ok"], "on ne décante qu'une teinture")
	_reset()


func test_melanger() -> void:
	_reset()
	var inv := Inventory.hero()
	var a := Alchemy.make_prep("pate", {"varbulle": 10})
	var b := Alchemy.make_prep("pate", {"varbulle": 4, "meloune": 2})
	inv.add(a, 1)
	inv.add(b, 1)
	var res := AlchemyKit.perform(inv, AlchemyKit.MIX, a, b)
	check(res["ok"], "on mélange")
	var m := Alchemy.make_prep("pate", {"varbulle": 7, "meloune": 1})
	check_eq(inv.count(m), 2, "deux doses, à la moyenne")
	check_eq(inv.count(a) + inv.count(b), 0, "une dose de chaque, usée")
	check(absf(Plants.now() - 1.0 / 12.0) < 0.001, "cinq minutes")
	check_eq(AlchemyKit.mix_type("pate", "teinture"), "pate", "pâte et teinture : une pâte")
	check_eq(AlchemyKit.mix_type("extrait", "extrait"), "extrait", "deux extraits : un extrait")
	check_eq(AlchemyKit.mix_type("teinture", "extrait"), "teinture", "teinture et extrait : une teinture")
	check(not AlchemyKit.preview(AlchemyKit.MIX, m, m)["ok"], "pas avec elle-même")
	check(not AlchemyKit.preview(AlchemyKit.MIX, m)["ok"], "il en faut une seconde")
	check(not AlchemyKit.preview(AlchemyKit.MIX, _root(), m)["ok"], "une plante ne se mélange pas")
	_reset()


func test_diluer() -> void:
	_reset()
	var inv := Inventory.hero()
	var t := Alchemy.make_prep("teinture", {"varbulle": 5, "phillipenne": 1})
	inv.add(t, 1)
	check(AlchemyKit.perform(inv, AlchemyKit.DILUTE, t)["ok"], "on dilue")
	var d := Alchemy.make_prep("teinture", {"varbulle": 2})
	check_eq(inv.count(d), 2, "deux doses à la moitié ; Ȼ 0,05 disparaît")
	check(not AlchemyKit.preview(AlchemyKit.DILUTE, Alchemy.make_prep("pate", {"varbulle": 5}))["ok"], "on ne dilue pas une pâte")
	var e := Alchemy.make_prep("extrait", {"varbulle": 1})
	inv.add(e, 1)
	check(AlchemyKit.perform(inv, AlchemyKit.DILUTE, e)["ok"], "un extrait trop faible se dilue")
	check_eq(inv.count("extrait"), 0, "il n'en reste rien : la fiole est vidée")
	check_eq(AlchemyKit.format_hours(1.0 / 6.0), "10 min", "dix minutes")
	check_eq(AlchemyKit.format_hours(8.0), "8 h", "huit heures")
	_reset()


func test_apprendre_en_travaillant() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.add(_root(), 4)
	check_eq(AlchemyKit.lesson_component(_root()), "", "plante inconnue : rien à apprendre")
	Botany.learn("belladone")
	check_eq(AlchemyKit.lesson_component(_root()), "varbulle", "reconnue : le plus concentré qu'on ignore")
	check_eq(AlchemyKit.lesson_chance("meloune"), 10, "Meloune (difficulté 0) : 30 − 20")
	check_eq(AlchemyKit.lesson_chance("varbulle"), 5, "Varbulle (difficulté 3) : le plancher de 5 %")
	Botany.forced_roll = 100
	var res := AlchemyKit.perform(inv, AlchemyKit.POUND, _root())
	check(res["ok"] and res["learnt"] == "", "jet raté : on pile sans rien apprendre")
	check(not Alchemy.is_known("varbulle"), "la Varbulle reste inconnue")
	Botany.forced_roll = 1
	res = AlchemyKit.perform(inv, AlchemyKit.POUND, _root())
	check_eq(res["learnt"], "varbulle", "jet réussi : la Varbulle est apprise")
	check(Alchemy.is_known("varbulle"), "et connue partout")
	res = AlchemyKit.perform(inv, AlchemyKit.MACERATE, _root(), "", 2)
	check_eq(res["learnt"], "phillipenne", "un seul jet pour la pile : le suivant, la Phillipenne")
	check_eq(AlchemyKit.lesson_component(_root()), "", "tout est connu")
	var t := Alchemy.make_prep("teinture", {"meloune": 5})
	inv.add(t, 1)
	check_eq(AlchemyKit.perform(inv, AlchemyKit.DILUTE, t)["learnt"], "", "une préparation n'apprend rien")
	check(not Alchemy.is_known("meloune"), "la Meloune reste à apprendre")
	_reset()


func test_la_fenetre() -> void:
	_reset()
	var m := MapData.parse(MINI)
	m.id = "test_trousse"
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	await frames(3)
	var inv := Inventory.hero()
	inv.add(_root(), 2)
	inv.add(Alchemy.make_prep("pate", {"meloune": 4}), 1)
	var screen: InventoryScreen = main.inventory_screen
	screen.open()
	screen.set_tab(screen.tabs.find("outils"))
	for i in screen.rows.size():
		if str(screen.rows[i]["id"]) == "trousse":
			screen.selected = i
	check_eq(screen.primary_verb(), "Ouvrir", "E Ouvrir sur la trousse")
	screen.do_primary()
	var kit: AlchemyScreen = main.alchemy_screen
	check(not screen.is_open and kit.is_open, "le sac se ferme, la fenêtre de la trousse s'ouvre")
	check(main.hero.frozen, "le héros ne bouge plus")
	var keys := kit.rows.map(func(r): return r["key"])
	check(keys.has(_root()), "la racine est dans la liste")
	check(not keys.has("pain_seigle") and not keys.has("trousse"), "ni le pain ni la trousse")
	var h0: float = main.day_night.hour
	check(kit.select_key(_root()) and kit.choose_gesture(AlchemyKit.POUND), "racine et Piler choisis")
	kit.do_gesture()
	var pate := Alchemy.make_prep("pate", {"varbulle": 15, "phillipenne": 4})
	check_eq(inv.count(pate), 1, "la pâte est au sac")
	check(absf(fposmod(main.day_night.hour - h0, 24.0) - 1.0 / 6.0) < 0.01, "dix minutes passent à l'horloge")
	check_eq(kit.selected_key(), pate, "la fenêtre suit la pâte")
	# Mélanger : poser la première, choisir la seconde
	kit.choose_gesture(AlchemyKit.MIX)
	kit.do_gesture()
	check_eq(kit.pinned, pate, "la pâte est posée")
	kit.select_key(Alchemy.make_prep("pate", {"meloune": 4}))
	kit.do_gesture()
	check_eq(inv.count(Alchemy.make_prep("pate", {"varbulle": 7, "meloune": 2, "phillipenne": 2})), 2, "deux doses mêlées")
	check_eq(kit.pinned, "", "plus rien de posé")
	kit.close()
	check(not main.hero.frozen, "fermée, le héros repart")
	main.queue_free()
	await frames(2)
	_reset()
