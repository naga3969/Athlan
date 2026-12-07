# version 0.1.0
extends TestCase
## Le sac et l'écran d'inventaire (M3-2) : ajouter, empiler, retirer, poids et surcharge, sac
## spécialisé qui allège son type et refuse les autres, équiper et ôter, écran qui arrête le temps.

const MAIN := preload("res://scenes/main.tscn")
const MINI := """
[terrain]
::::::::::
::::::::::
::::::::::
::::::::::
[objets]
..........
....@.....
..........
..........
"""


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(MINI)
	add_child(main)
	return main


func test_ajouter_empiler_retirer() -> void:
	var inv := Inventory.new()
	check_eq(inv.add("pain_seigle", 2), 2, "deux pains ajoutés")
	inv.add("pain_seigle")
	check_eq(inv.count("pain_seigle"), 3, "les pains s'empilent")
	check_eq(inv.entries().size(), 1, "une seule ligne pour la pile")
	check_eq(inv.add("objet_qui_n_existe_pas"), 0, "un objet inconnu n'entre pas")
	check_eq(inv.remove("pain_seigle", 5), 3, "on ne retire que ce qu'on a")
	check_eq(inv.count("pain_seigle"), 0, "plus de pain")
	check(inv.entries().is_empty(), "le sac est vide")


func test_poids_et_surcharge() -> void:
	var inv := Inventory.new()
	inv.add("hache", 2)          # 3,6 kg
	inv.add("pain_seigle", 3)    # 1,5 kg
	check_eq(inv.carried_g(), 5100, "poids porté = somme des piles")
	check(not inv.overloaded(), "5 kg : pas trop chargé")
	check_eq(inv.speed_factor(), 1.0, "vitesse normale")
	inv.add("minerai_fer", 10)  # 30 kg de plus : 35,1 kg
	check(inv.carried_g() > inv.capacity_g, "plus de 30 kg")
	check(inv.overloaded(), "trop chargé")
	check(inv.speed_factor() < 1.0, "il marche plus lentement")
	check(inv.can_pick_up(), "on ramasse encore sous 45 kg (%d g)" % inv.carried_g())
	inv.add("minerai_fer", 4)   # 47,1 kg
	check(not inv.can_pick_up(), "au-delà d'une fois et demie : plus rien (%d g)" % inv.carried_g())
	check_eq(inv.speed_factor(), Inventory.SLOW_END, "vitesse au plus bas")


func test_sac_specialise() -> void:
	var inv := Inventory.new()
	inv.add("sac_herbes")
	check(inv.equip("sac_herbes"), "le sac à herbes s'équipe")
	check_eq(inv.bags["ceinture"]["id"], "sac_herbes", "il va à la ceinture")
	var sac_g := int(ItemDB.item("sac_herbes")["weight_g"])
	var arnica_g := int(ItemDB.item("arnica")["weight_g"])
	inv.add("arnica", 4)
	check_eq(int(inv.bags["ceinture"]["items"].get("arnica", 0)), 4, "les plantes vont dans le sac à herbes")
	check_eq(inv.carried_g(), sac_g + int(ceil(arnica_g * 4 / 2.0)), "elles comptent pour moitié")
	inv.add("pain_seigle")
	check_eq(int(inv.main.get("pain_seigle", 0)), 1, "le pain n'y entre pas : sac principal")
	check(not inv.bags["ceinture"]["items"].has("pain_seigle"), "rien d'autre que des plantes dans le sac")
	# Contenance : 3 kg ; ce qui déborde va au sac principal.
	var cap := int(ItemDB.item("sac_herbes")["bag"]["capacity_g"])
	var room := (cap - inv.bag_load_g("ceinture")) / arnica_g
	inv.add("arnica", room + 2)
	check(inv.bag_load_g("ceinture") <= cap, "le sac ne dépasse pas sa contenance")
	check_eq(int(inv.main.get("arnica", 0)), 2, "le trop-plein va dans le sac principal")
	check_eq(inv.count("arnica"), 4 + room + 2, "rien de perdu")
	# Ôter le sac : son contenu revient au sac principal.
	check(inv.unequip("ceinture"), "le sac s'ôte")
	check_eq(int(inv.main.get("arnica", 0)), 4 + room + 2, "les plantes sont dans le sac principal")
	check_eq(int(inv.main.get("sac_herbes", 0)), 1, "le sac aussi")
	# Le remettre : les plantes y retournent.
	inv.equip("sac_herbes")
	check(int(inv.bags["ceinture"]["items"].get("arnica", 0)) > 0, "en le remettant, les plantes y retournent")


func test_equiper_et_oter() -> void:
	var inv := Inventory.new()
	inv.add("couteau")
	inv.add("hache")
	inv.add("pain_seigle")
	check(not inv.equip("pain_seigle"), "le pain ne s'équipe pas")
	check(inv.equip("couteau"), "le couteau s'équipe")
	check_eq(inv.equipped["main"], "couteau", "en main")
	check_eq(inv.count("couteau"), 0, "il a quitté le sac")
	check(inv.has("couteau"), "mais le héros l'a toujours")
	var before := inv.carried_g()
	check(inv.equip("hache"), "la hache prend la main")
	check_eq(inv.equipped["main"], "hache", "hache en main")
	check_eq(inv.count("couteau"), 1, "le couteau retourne au sac")
	check_eq(inv.carried_g(), before, "le poids ne change pas en équipant")
	check(inv.unequip("main"), "on ôte la hache")
	check_eq(inv.equipped["main"], "", "main libre")
	check_eq(inv.count("hache"), 1, "la hache est au sac")
	check(not inv.unequip("main"), "rien à ôter")


func test_manger_et_jeter() -> void:
	var inv := Inventory.new()
	inv.add("pomme", 2)
	inv.add("lettre_cachetee")
	check(inv.can_use("pomme"), "une pomme se mange")
	check(not inv.use("pomme").is_empty(), "un message dit qu'on mange")
	check_eq(inv.count("pomme"), 1, "une pomme de moins")
	check(not inv.can_use("lettre_cachetee"), "une lettre ne se mange pas")
	check(not inv.drop("lettre_cachetee"), "un objet de quête ne se jette pas")
	check(inv.drop("pomme"), "la pomme se jette")
	check_eq(inv.count("pomme"), 0, "plus de pomme")


func test_paquetage_de_depart() -> void:
	Inventory.reset_hero()
	var inv := Inventory.hero()
	check_eq(inv.equipped["autre_main"], "lanterne", "la lanterne en main au départ")
	check_eq(inv.bags["ceinture"]["id"], "sac_herbes", "le sac à herbes à la ceinture")
	check(int(inv.bags["ceinture"]["items"].get("arnica", 0)) > 0, "les plantes de départ sont dans le sac à herbes")
	check(inv.purse > 0, "quelques pièces dans la bourse")
	check(not inv.overloaded(), "pas trop chargé au départ")
	for e: Dictionary in inv.entries():
		check(ItemDB.has(e["id"]), "objet de départ connu : %s" % e["id"])


func test_fiche_de_sac_lue() -> void:
	var ok := """
== besace
nom : Besace
poids : 0,3
valeur : 2 deniers
emplacement : sac
accepte : plante
contenance : 2,5
compte : 1/3
Une besace.
"""
	var res := ItemDB.parse(ok, "objets")
	check(res["errors"].is_empty(), "fiche de sac valide (%s)" % ", ".join(res["errors"]))
	var b: Dictionary = res["items"][0]["bag"]
	check_eq(b.get("capacity_g", 0), 2500, "contenance 2,5 kg")
	check_eq([b.get("num", 0), b.get("den", 0)], [1, 3], "compte pour un tiers")
	var bad := """
== sac_trou
nom : Sac troué
poids : 0,3
valeur : 2 deniers
emplacement : sac
accepte : plante
Il manque des champs.
== chapeau
nom : Chapeau
poids : 0,2
valeur : 2 deniers
emplacement : chapeau
Mauvais emplacement.
"""
	var res2 := ItemDB.parse(bad, "objets")
	check_eq(res2["items"].size(), 0, "aucune des deux fiches fautives n'est gardée")
	check(" ".join(res2["errors"]).contains("ligne 2"), "le sac incomplet est signalé à sa ligne")
	check(" ".join(res2["errors"]).contains("emplacement inconnu"), "l'emplacement inconnu est signalé")


func test_ecran_arrete_le_temps() -> void:
	Inventory.reset_hero()
	var main := _monde()
	await frames(3)
	var scr: InventoryScreen = main.inventory_screen
	var h0: float = main.day_night.hour
	main.day_night.time_speed = 1.0
	scr.open()
	check(scr.is_open and scr.visible, "l'écran s'ouvre")
	check(main.hero.frozen, "le héros ne bouge plus")
	check(main.day_night.paused, "le temps s'arrête")
	check(scr.tabs.has("nourriture") and scr.tabs.has("equipe"), "onglets : catégories non vides et Équipé")
	check(not scr.tabs.has("armes"), "pas d'onglet vide")
	await frames(5)
	check_eq(main.day_night.hour, h0, "l'heure n'a pas bougé")
	# Manger une pomme depuis l'écran.
	scr.set_tab(scr.tabs.find("nourriture"))
	var i := -1
	for k in scr.rows.size():
		if scr.rows[k]["id"] == "pomme":
			i = k
	scr.selected = i
	check_eq(scr.primary_verb(), "Manger", "action principale : Manger")
	var n := Inventory.hero().count("pomme")
	scr.do_primary()
	check_eq(Inventory.hero().count("pomme"), n - 1, "une pomme mangée")
	check(not scr.message.is_empty(), "le message s'affiche")
	scr.close()
	check(not scr.visible and not main.hero.frozen and not main.day_night.paused, "fermé : tout repart")
	main.queue_free()
	Inventory.reset_hero()


func test_lanterne_suit_l_equipement() -> void:
	Inventory.reset_hero()
	var main := _monde()
	await frames(3)
	main.day_night.set_hour(23.0)
	check(main.hero.lantern.enabled, "lanterne allumée la nuit, quand on la tient")
	Inventory.hero().unequip("autre_main")
	main.day_night.apply_lights()
	check(not main.hero.lantern.enabled, "lanterne rangée au sac : plus de lumière")
	Inventory.hero().equip("lanterne")
	main.day_night.apply_lights()
	check(main.hero.lantern.enabled, "reprise en main : elle se rallume")
	main.queue_free()
	Inventory.reset_hero()


func test_trop_charge_marche_lentement() -> void:
	Inventory.reset_hero()
	var main := _monde()
	await frames(3)
	var hero: Hero = main.hero
	hero.input_override = Vector2.RIGHT
	var x0 := hero.position.x
	await frames(10)
	var normal := hero.position.x - x0
	Inventory.hero().add("minerai_fer", 20)
	hero.position.x = x0
	await frames(10)
	var slow := hero.position.x - x0
	check(normal > 0.0, "le héros avance")
	check(slow < normal * 0.9, "chargé, il avance moins vite (%.1f contre %.1f)" % [slow, normal])
	main.queue_free()
	Inventory.reset_hero()
