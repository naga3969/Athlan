# version 0.2.0
extends TestCase
## Composants et préparations (M4-5a, docs/mecaniques/alchimiste.md § 1 et § 4, D-066) : fiches
## des composants, composants des parties cueillies selon la qualité, préparations à état qui
## s'empilent, composants inconnus masqués, savoir sauvegardé.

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
	HerbRack.clear()
	Botany.reset()
	Alchemy.reset()
	Inventory.reset_hero()


func test_fiches_des_composants() -> void:
	check_eq(AlchemyDB.errors(), PackedStringArray(), "composants.txt se lit sans erreur")
	check_eq(AlchemyDB.ids().size(), 46, "43 composants du tableau et 3 proposés")
	var b := AlchemyDB.component("belara")
	check_eq(b["name"], "Belara", "nom")
	check_eq(b["element"], "air", "élément")
	check_eq(b["thresholds"]["potion"].map(func(t): return t["at"]), [17, 23, 24], "seuils en dixièmes, du plus bas au plus haut")
	check_eq(AlchemyDB.component("meloune")["difficulty"], 0, "la Meloune s'analyse sans peine")
	check_eq(AlchemyDB.component("lumel")["difficulty"], 5, "le Lumel, très difficilement")
	check_eq(ItemDB.errors(), PackedStringArray(), "les fiches d'objets citent des composants connus")
	var bad := AlchemyDB.parse("== x\nnom : X\nélément : bois\npotion : 2 : a\npotion : 1 : b\npâte : 0,25 : c\nhuile : rien\nTexte.")
	check_eq(bad["errors"].size(), 3, "élément inconnu, seuils dans le désordre, seuil au centième : %s" % [bad["errors"]])
	bad = AlchemyDB.parse("== x\nnom : X\nélément : feu\npotion : rien\npotion : 1 : b\npâte : rien\nTexte.")
	check_eq(bad["errors"].size(), 2, "« rien » puis un seuil ; une base oubliée : %s" % [bad["errors"]])


func test_concentration_selon_la_qualite() -> void:
	_reset()
	check_eq(ItemDB.item("belladone_racine")["components"], {"varbulle": 100, "phillipenne": 25}, "le grand livre, en centièmes")
	check_eq(Alchemy.quality_factor_pct(0), 50, "qualité 0 : ×0,5")
	check_eq(Alchemy.quality_factor_pct(100), 150, "qualité 100 : ×1,5")
	var parfaite := ItemState.make("belladone_racine", 95, ItemState.FRESH)
	check_eq(Alchemy.components_of(parfaite), {"varbulle": 15, "phillipenne": 4}, "parfaite : ×1,45, au dixième")
	var mediocre := ItemState.make("belladone_racine", 15, ItemState.FRESH)
	check_eq(Alchemy.components_of(mediocre), {"varbulle": 7, "phillipenne": 2}, "médiocre : ×0,65")
	check_eq(Alchemy.components_of("belladone_racine"), {"varbulle": 9, "phillipenne": 2}, "sans état : ordinaire (35), ×0,85")
	var fleur := ItemState.make("aubepine_fleur", 15, ItemState.FRESH)
	check_eq(Alchemy.components_of(fleur)["lumel"], 2, "Lumel Ȼ 0,25 × 0,65 : Ȼ 0,2")
	var fletrie := ItemState.wilted(ItemState.make("muguet_fleur", 15, ItemState.FRESH))
	check_eq(Alchemy.components_of(fletrie), {"maillilis": 3, "alcyne": 1}, "flétrie (qualité 7) : ×0,57")
	check_eq(Alchemy.components_of("pain_seigle"), {}, "un pain n'a pas de composant")


func test_preparations_arrondies_et_empilees() -> void:
	_reset()
	var a := Alchemy.make_prep("pate", {"phillipenne": 2, "varbulle": 9})
	var b := Alchemy.make_prep("pate", {"varbulle": 9, "phillipenne": 2, "meloune": 0})
	check_eq(a, "pate#saindoux:varbulle=9+phillipenne=2", "clé : la base, puis du plus concentré au moins concentré")
	check_eq(a, b, "deux pâtes égales ont la même clé")
	check(Alchemy.is_prep(a) and not Alchemy.is_prep("belladone_racine"), "une pâte est une préparation")
	check_eq(ItemState.base(a), "pate", "la fiche sous la clé")
	check_eq(ItemDB.name_of(a), "Pâte", "son nom")
	check_eq(Alchemy.components_of(a), {"varbulle": 9, "phillipenne": 2}, "relue")
	check_eq(Alchemy.format_tenths(10), "1", "Ȼ 1")
	check_eq(Alchemy.format_tenths(12), "1,2", "Ȼ 1,2")
	check_eq(Alchemy.format_tenths(3), "0,3", "Ȼ 0,3")
	var inv := Inventory.hero()
	check_eq(inv.add(a, 1) + inv.add(b, 1), 2, "deux pâtes au sac")
	check_eq(inv.count(a), 2, "elles s'empilent : deux doses")
	var t := Alchemy.make_prep("potion", {"varbulle": 8, "phillipenne": 2})
	inv.add(t, 1)
	check_eq(inv.count("pate"), 2, "une potion n'est pas une pâte")
	check(inv.categories().has("preparations"), "un onglet Préparations")
	check_eq(inv.remove(a, 1), 1, "on retire une dose")
	check_eq(inv.count(a), 1, "il en reste une")
	check_eq(Alchemy.make_prep("extrait", {}), "extrait", "une fiole sans composant")
	_reset()


func test_composants_inconnus_masques() -> void:
	_reset()
	var a := Alchemy.make_prep("pate", {"varbulle": 9, "phillipenne": 2})
	check_eq(Alchemy.short_label(a), "? · ?", "rien de connu au départ")
	check(Alchemy.learn("varbulle"), "on apprend la Varbulle")
	check(not Alchemy.learn("varbulle"), "une seule fois")
	check(Facts.has("composant:varbulle"), "le fait est retenu")
	check_eq(Alchemy.short_label(a), "Varbulle, beaucoup · ?", "connue à peu près (on ne sait pas d'où vient cette pâte), l'autre en « ? »")
	check_eq(Alchemy.detail_lines(a), PackedStringArray(["Composants : Varbulle, beaucoup · ?", "Base : saindoux", "Agit : 1 h"]), "le détail du sac")
	check_eq(Alchemy.short_label("belladone_racine"), "", "une racine n'a pas de mot court de préparation")
	check_eq(Alchemy.detail_lines("belladone_racine"), PackedStringArray(), "plante inconnue : ses composants non plus")
	Botany.learn("belladone")
	check_eq(Alchemy.detail_lines("belladone_racine"), PackedStringArray(["Composants : ? · ?"]), "plante reconnue : encore faut-il avoir travaillé sa racine (M4-11a)")
	check_eq(Alchemy.detail_lines("pain_seigle"), PackedStringArray(), "rien pour un pain")
	check(not Alchemy.learn("plomb"), "un composant qui n'existe pas")
	_reset()


func test_le_savoir_se_sauvegarde() -> void:
	_reset()
	var m := MapData.parse(MINI)
	m.id = "test_preparations"
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	await frames(3)
	var a := Alchemy.make_prep("potion", {"varbulle": 8, "phillipenne": 2})
	Inventory.hero().add(a, 2)
	Alchemy.learn("phillipenne")
	var text := JSON.stringify(SaveGame.capture(main))
	Alchemy.reset()
	Inventory.reset_hero()
	var back: Dictionary = JSON.parse_string(text)
	SaveGame.restore_state(back)
	check(Alchemy.is_known("phillipenne"), "relu : la Phillipenne est connue")
	check(not Alchemy.is_known("varbulle"), "la Varbulle ne l'est pas")
	check_eq(Inventory.hero().count(a), 2, "les deux doses de potion, avec leurs composants")
	back.erase("alchemy")
	SaveGame.restore_state(back)
	check(Alchemy.known().is_empty(), "sauvegarde plus ancienne : aucun composant connu")
	main.queue_free()
	await frames(2)
	_reset()
