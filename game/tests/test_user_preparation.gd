# version 0.3.0
extends TestCase
## User d'une préparation (M4-5c, docs/mecaniques/alchimiste.md § 3 et § 5, D-073) : boire,
## appliquer, seuils, durée, Varbulle, Soladune, fatigue, Maillilis, charge toxique, sauvegarde.


func _reset() -> void:
	Facts.clear()
	Plants.clear()
	Plants.manual_now = 0.0
	Botany.reset()
	Alchemy.reset()
	Body.reset()
	Botany.forced_roll = -1
	Inventory.reset_hero()


func test_boire_ou_appliquer() -> void:
	_reset()
	var pate := Alchemy.make_prep("pate", {"varbulle": 15, "phillipenne": 4})
	var potion := Alchemy.make_prep("potion", {"varbulle": 12, "phillipenne": 3})
	check_eq(Body.verb(pate), "Appliquer", "une pâte s'applique")
	check_eq(Body.verb(potion), "Boire", "une potion se boit")
	check_eq(Body.verb("pain_seigle"), "", "un pain n'est pas une préparation")
	var inv := Inventory.hero()
	inv.add(pate, 1)
	var res := Body.use(inv, pate)
	check(res["ok"], "on applique la pâte")
	check_eq(inv.count(pate), 0, "une dose de moins")
	check(Body.sees_in_dark(), "la Varbulle fait voir dans le noir")
	check_eq(Body.toxic(), 0, "par la peau, la Phillipenne n'entre pas (canon de la belladone)")
	check(res["text"].contains("voir dans le noir"), "on le sent : %s" % res["text"])
	check(not Body.use(inv, pate)["ok"], "plus de pâte, rien")
	inv.add(potion, 1)
	Body.use(inv, potion)
	check_eq(Body.toxic(), 3, "bue, la Phillipenne s'ajoute à la charge (Ȼ 0,3 × 1 dose)")
	_reset()


func test_seuils() -> void:
	_reset()
	check_eq(Body.level_of("ignias", "potion", 13), -1, "sous Ȼ 1,4, l'Ignias ne fait rien")
	check_eq(Body.level_of("ignias", "potion", 14), 0, "à Ȼ 1,4, premier seuil")
	check_eq(Body.level_of("belara", "potion", 23), 1, "le plus haut seuil atteint remplace (Q38)")
	var inv := Inventory.hero()
	var faible := Alchemy.make_prep("pate", {"varbulle": 8})
	inv.add(faible, 1)
	var res := Body.use(inv, faible)
	check(res["ok"] and not Body.sees_in_dark(), "Varbulle Ȼ 0,8 : sous le seuil, rien")
	check(res["text"].contains("rien"), "et on ne sent rien")
	_reset()


func test_une_heure_par_dose() -> void:
	_reset()
	var inv := Inventory.hero()
	var p := Alchemy.make_prep("pate", {"varbulle": 10})
	inv.add(p, 2)
	Body.use(inv, p)
	Plants.manual_now = 0.9
	check(Body.sees_in_dark(), "encore au bout de 54 minutes")
	Body.use(inv, p)
	Plants.manual_now = 1.5
	check(Body.sees_in_dark(), "une seconde dose repart pour une heure")
	Plants.manual_now = 2.0
	check(not Body.sees_in_dark(), "puis les yeux redeviennent ordinaires")
	check_eq(Array(Body.status_lines()), [], "et plus rien ne s'affiche")
	_reset()


func test_soladune_fait_dormir() -> void:
	_reset()
	var inv := Inventory.hero()
	var t := Alchemy.make_prep("potion", {"soladune": 10})
	inv.add(t, 1)
	var res := Body.use(inv, t)
	check(res["slept"], "on s'endort")
	check_eq(Plants.now(), Body.SLEEP_HOURS, "et le temps a passé")
	_reset()


func test_fatigue_et_marche() -> void:
	_reset()
	var inv := Inventory.hero()
	check_eq(Body.speed_factor(), 1.0, "sans rien, la marche ordinaire")
	var t := Alchemy.make_prep("potion", {"virelle": 10})
	inv.add(t, 1)
	Body.use(inv, t)
	check(Body.speed_factor() > 1.0, "la Virelle lève la fatigue : le pas est plus léger")
	check(Array(Body.status_lines()).has("Pas léger — 1 h"), "et ça se voit sous la mini-carte")
	Plants.manual_now = 1.0
	check_eq(Body.speed_factor(), 1.0, "une heure après, fini")
	_reset()


func test_le_temps_qui_reste() -> void:
	_reset()
	var inv := Inventory.hero()
	check_eq(Body.format_left(1.0), "1 h", "une heure pile")
	check_eq(Body.format_left(0.8), "48 min", "moins d'une heure")
	check_eq(Body.format_left(0.001), "1 min", "la dernière minute, entamée")
	check_eq(Body.format_left(1.0 + 5.0 / 60.0), "1 h 05", "plus d'une heure (préparations qui durent, plus tard)")
	check_eq(Body.remaining("varbulle"), 0.0, "rien n'agit")
	var p := Alchemy.make_prep("pate", {"varbulle": 10})
	inv.add(p, 2)
	Body.use(inv, p)
	Plants.manual_now = 0.2
	check_eq(Array(Body.status_lines()), ["Yeux de nuit — 48 min"], "l'effet et le temps qui lui reste (Q47)")
	Body.use(inv, p)
	check_eq(Array(Body.status_lines()), ["Yeux de nuit — 1 h"], "une nouvelle dose repart pour une heure")
	# Deux remèdes à la fatigue : ils ne s'ajoutent pas, le plus long compte.
	var v := Alchemy.make_prep("potion", {"virelle": 10})
	var i := Alchemy.make_prep("potion", {"ignias": 14})
	inv.add(v, 1)
	inv.add(i, 1)
	Body.use(inv, v)
	Plants.manual_now = 0.7
	Body.use(inv, i)
	check(Array(Body.status_lines()).has("Pas léger — 1 h"), "le plus long des deux")
	var maill := Alchemy.make_prep("potion", {"maillilis": 10})
	inv.add(maill, 1)
	Body.use(inv, maill)
	check(Array(Body.status_lines()).has("Chance"), "la chance n'a pas d'heure : elle attend de servir")
	_reset()


func test_l_affichage_suit_l_horloge() -> void:
	_reset()
	var dn := DayNight.new()
	var hud := ClockHud.new()
	hud.setup(dn)
	add_child(dn)
	add_child(hud)
	Plants.clock = dn
	dn.time_speed = 0.0
	dn.set_hour(22.0)
	hud.refresh()
	check(not hud.body_label.visible, "rien n'agit : pas de planche")
	var inv := Inventory.hero()
	var p := Alchemy.make_prep("pate", {"varbulle": 10})
	inv.add(p, 1)
	Body.use(inv, p)
	dn.advance(0.25)
	check_eq(hud.body_label.text, "Yeux de nuit — 45 min", "un quart d'heure plus tard, la planche a suivi")
	dn.advance(0.75)
	check(not hud.body_label.visible, "l'heure passée, la planche disparaît")
	Plants.clock = null  # l'horloge d'un test précédent est déjà libérée : on n'en remet pas
	hud.free()
	if is_instance_valid(dn.sun) and not dn.sun.is_inside_tree():
		dn.sun.free()
	dn.free()
	_reset()


func test_maillilis_relance_un_jet() -> void:
	_reset()
	var inv := Inventory.hero()
	var t := Alchemy.make_prep("potion", {"maillilis": 10})
	inv.add(t, 1)
	Body.use(inv, t)
	check(Body.has_luck(), "la Maillilis donne de la chance")
	Botany.forced_roll = 100
	check(not Botany.check(30), "un jet raté, relancé, encore raté")
	check(not Body.has_luck(), "la chance a servi")
	Botany.forced_roll = 20
	check(Botany.check(30), "un jet réussi ne la demande pas")
	_reset()


func test_charge_toxique() -> void:
	_reset()
	var inv := Inventory.hero()
	var t := Alchemy.make_prep("potion", {"phillipenne": 25})
	inv.add(t, 1)
	var res := Body.use(inv, t)
	check(not res["text"].contains("apoplexie"), "le poison ne se sent pas (Q33 c)")
	check_eq(Body.toxic(), 25, "charge Ȼ 2,5")
	check(Array(Body.status_lines()).has("Charge toxique Ȼ 2,5"), "affichée")
	Plants.manual_now = 1.0
	check_eq(Body.toxic(), 15, "Ȼ 1 de moins par heure")
	Plants.manual_now = 5.0
	check_eq(Body.toxic(), 0, "puis plus rien")
	_reset()


func test_sauvegarde() -> void:
	_reset()
	var inv := Inventory.hero()
	var p := Alchemy.make_prep("pate", {"varbulle": 10})
	var q := Alchemy.make_prep("potion", {"phillipenne": 20})
	inv.add(p, 1)
	inv.add(q, 1)
	Body.use(inv, p)
	Body.use(inv, q)
	check_eq(Alchemy.felt_levels("varbulle", "pate"), [0], "l'effet ressenti est noté (grimoire, M4-5e)")
	var d := Body.to_dict()
	var a := Alchemy.to_dict()
	Body.reset()
	Alchemy.reset()
	check(not Body.sees_in_dark(), "tout oublié")
	Body.from_dict(d)
	Alchemy.from_dict(a)
	check(Body.sees_in_dark(), "relu : la Varbulle agit encore")
	check_eq(Body.toxic(), 20, "relu : la charge")
	check_eq(Alchemy.felt_levels("varbulle", "pate"), [0], "relu : l'effet ressenti")
	Body.from_dict({})
	check(not Body.sees_in_dark() and Body.toxic() == 0, "une sauvegarde plus ancienne : rien n'agit")
	_reset()
