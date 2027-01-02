# version 0.2.0
extends TestCase
## La pêche au flotteur (M4-6a, docs/mecaniques/peche.md) et le grand livre de la faune aquatique
## (M4-11e) : fiches, eau et fond, ce qui mord, lancer, touche et ferrage, appât, vers, sauvegarde.

const MAIN := preload("res://scenes/main.tscn")
# Un lac à l'ouest (colonnes 0 à 11), une rive, un torrent qui descend (colonnes 18 et 19).
const ROWS := 15


func _map() -> MapData:
	var text := "[terrain]\n"
	for y in ROWS:
		text += "~~~~~~~~~~~~......vv....\n"
	text += "[objets]\n"
	for y in ROWS:
		text += ("............@..........." if y == 7 else "........................") + "\n"
	var m := MapData.parse(text)
	m.id = "test_peche"
	return m


func _reset() -> void:
	Facts.clear()
	WorldItems.clear()
	Plants.clear()
	Books.reset()
	Fishing.reset()
	Inventory.reset_hero()


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = _map()
	add_child(main)
	main.hero.sprite.direction = "left"
	main.day_night.set_hour(12.0)
	main.day_night.time_speed = 0.0
	main.fishing_rod.set_process(false)  # le test fait passer le temps lui-même
	return main


func _fin(main: Node2D) -> void:
	main.queue_free()
	await frames(2)
	_reset()


func _touche(action: String, on := true) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = on
	return e


## Lance à mi-force et pose une touche à `at` secondes.
func _lancer(rod: FishingRod, at := 5.0, sp := "perche") -> void:
	rod.cast(0.5)
	rod.step(FishingRod.FLY_TIME)
	rod.trembles.clear()
	rod.bite_at = at
	rod.fish = sp


func test_fiches_de_poissons() -> void:
	check(FishDB.errors().is_empty(), "les fiches se lisent : %s" % "; ".join(FishDB.errors()))
	check_eq(FishDB.ids(), ["vairon", "perche", "gardon", "truite", "lotte"], "cinq espèces")
	for id: String in FishDB.ids():
		check(Array(ItemDB.item(FishDB.species(id)["item"])["tags"]).has("poisson"), "%s donne un poisson" % id)
	check_eq(FishDB.species("perche")["grams"], Vector2i(100, 600), "poids en grammes")
	var bad := FishDB.parse("""
eau : lac
== brochet
objet : baleine
eau : mer
fond : 0-9
quand : midi
rarete : introuvable
poids : lourd
couleur : vert
coin : peut-être
force : fort
change : vite
== Mauvais
== perche
objet : perche
""", "essai.txt")
	var errs := "\n".join(bad["errors"])
	check(bad["species"].is_empty(), "aucune fiche fautive n'est gardée")
	for part in ["ligne 2 : ligne illisible", "ligne 4 : objet inconnu « baleine »", "eau inconnue « mer »", "fond illisible",
			"moment inconnu « midi »", "rareté inconnue", "poids illisible", "champ inconnu « couleur »", "coin inconnu", "force illisible", "changement de côté illisible", "sans appats, endurance",
			"identifiant invalide « Mauvais »", "« perche » sans eau"]:
		check(errs.contains(part), "signalé : %s (%s)" % [part, errs])


func test_l_eau_et_le_fond() -> void:
	var m := _map()
	check_eq(Fishing.water_kind(m, Vector2i(3, 5)), "lac", "l'eau qui dort")
	check_eq(Fishing.water_kind(m, Vector2i(18, 5)), "torrent", "l'eau qui court")
	check_eq(Fishing.water_kind(m, Vector2i(14, 5)), "", "l'herbe")
	check_eq(Fishing.water_kind(m, Vector2i(-1, 5)), "", "hors de la carte")
	check_eq(Fishing.depth(m, Vector2i(11, 7)), 1, "le bord")
	check_eq(Fishing.depth(m, Vector2i(9, 7)), 3, "trois cases plus loin")
	check_eq(Fishing.depth(m, Vector2i(2, 0)), 5, "le large, même au bord de la carte")
	check_eq(Fishing.depth(m, Vector2i(18, 7)), 1, "le torrent n'est jamais profond")
	var real := MapData.load_file("res://maps/auberge.txt")
	check(Fishing.near_corner(real, Vector2i(28, 18)), "le ponton de l'Aberu est un coin à perches")
	check(not Fishing.near_corner(real, Vector2i(15, 15)), "pas le large")


func test_ce_qui_mord() -> void:
	var m := _map()
	var edge := Vector2i(11, 7)
	var deep := Vector2i(4, 7)
	check_eq(Fishing.candidates(m, edge, 12.0, "ver"), {"vairon": 40.0, "perche": 5.0, "gardon": 25.0}, "au ver, au bord, sans ponton")
	check(not Fishing.candidates(m, deep, 12.0, "ver").has("vairon"), "pas de vairon au large")
	check_eq(Fishing.candidates(m, Vector2i(18, 7), 12.0, "ver").keys(), ["vairon"], "au torrent, le vairon")
	check_eq(Fishing.candidates(m, edge, 0.0, "ver"), {}, "la nuit, aucun des trois")
	var bare := Fishing.candidates(m, edge, 12.0, "")
	check(bare["vairon"] == 40.0 and is_equal_approx(bare["gardon"], 2.5), "hameçon nu : surtout du petit poisson")
	check_eq(Fishing.pick({"a": 1.0, "b": 3.0}, 0.2), "a", "tirage, le premier quart")
	check_eq(Fishing.pick({"a": 1.0, "b": 3.0}, 1.0), "b", "tirage, le reste")
	check_eq(Fishing.pick({}, 0.5), "", "rien à tirer")
	check_eq(Fishing.bite_delay({}, "lac", "ver", 0.0), INF, "rien ne mordra")
	check_eq(Fishing.bite_delay(bare, "lac", "ver", 0.0), 10.0, "dix secondes au plus tôt")
	check_eq(Fishing.bite_delay(bare, "lac", "", 0.0), 30.0, "trois fois plus à l'hameçon nu")
	check_eq(Fishing.bite_delay(bare, "lac", "", 1.0), INF, "parfois rien avant une minute et demie")
	check_eq([Fishing.roll_grams("perche", 0.0), Fishing.roll_grams("perche", 1.0)], [100, 600], "les bornes du poids")


func test_ou_et_comment_on_lance() -> void:
	_reset()
	var main := _monde()
	var rod: FishingRod = main.fishing_rod
	check(not rod.can_cast(), "la canne est dans le sac, pas en main")
	check(not rod.press(), "Espace ne fait rien")
	check(Inventory.hero().equip(Fishing.ROD), "la canne se tient en main")
	check(rod.can_cast(), "au bord, tourné vers le lac")
	main.hero.sprite.direction = "right"
	check(not rod.can_cast(), "le dos au lac, non")
	main.hero.sprite.direction = "left"
	main.hero.frozen = true
	check(not rod.can_cast(), "pas pendant un dialogue ou un écran")
	main.hero.frozen = false
	rod._input(_touche("fish"))
	check(rod.state == FishingRod.State.CHARGE and main.hero.frozen, "Espace enfoncé : la jauge, le héros ne marche plus")
	rod.step(0.6)
	check(is_equal_approx(rod.power(), 0.5), "à mi-course")
	rod.step(0.9)
	check(is_equal_approx(rod.power(), 0.75), "trop tenu : elle redescend")
	rod._input(_touche("fish", false))
	check_eq(rod.state, FishingRod.State.FLY, "relâché : le flotteur part")
	check(absf(rod.goal.distance_to(main.hero.reach_center()) - 6.5 * 16) < 0.1, "de 2 à 8 cases selon la jauge")
	rod.step(FishingRod.FLY_TIME)
	check_eq(rod.state, FishingRod.State.WAIT, "il est à l'eau")
	rod._input(_touche("ui_cancel"))
	check(rod.state == FishingRod.State.IDLE and not main.hero.frozen, "Échap ramène la ligne")
	# par-dessus le torrent : de l'autre côté, c'est de l'herbe
	main.hero.position = main.map.cell_to_feet(Vector2i(17, 7))
	main.hero.sprite.direction = "right"
	check(rod.can_cast(), "au bord du torrent")
	rod.cast(1.0)
	rod.step(FishingRod.FLY_TIME)
	check(rod.state == FishingRod.State.IDLE and not main.hero.frozen, "tombé à terre : ramené")
	rod.cast(0.0)
	rod.step(FishingRod.FLY_TIME)
	rod.trembles.clear()
	rod.bite_at = INF
	var y0 := rod.bob.y
	rod.step(2.0)
	check(rod.bob.y > y0 + 5.0, "le courant emporte le flotteur")
	for i in 60:
		rod.step(1.0)
	check_eq(rod.state, FishingRod.State.IDLE, "au bout de la ligne, il faut relancer")
	await _fin(main)


func test_touche_et_ferrage() -> void:
	_reset()
	var main := _monde()
	var rod: FishingRod = main.fishing_rod
	var inv := Inventory.hero()
	inv.equip(Fishing.ROD)
	inv.add("ver", 5)
	check_eq(Fishing.current_bait(inv), "", "rien de monté : hameçon nu")
	Fishing.toggle_bait("ver", inv)
	check_eq(Fishing.current_bait(inv), "ver", "un ver à l'hameçon")
	# ramener sans touche garde l'appât
	_lancer(rod)
	rod.step(2.0)
	rod.press()
	check(rod.state == FishingRod.State.IDLE and inv.count("ver") == 5, "ramené sans touche : l'appât reste")
	# ferrer sur un frémissement
	_lancer(rod)
	rod.trembles.assign([1.0])
	rod.step(1.1)
	check(rod.is_trembling(), "il frémit")
	rod.press()
	check(rod.state == FishingRod.State.IDLE and inv.count("ver") == 4, "trop tôt : le poisson fuit avec l'appât")
	# laisser passer la touche
	_lancer(rod)
	rod.step(5.0)
	check_eq(rod.state, FishingRod.State.BITE, "il s'enfonce")
	rod.step(0.79)
	check_eq(rod.state, FishingRod.State.BITE, "huit dixièmes pour réagir")
	rod.step(0.02)
	check(rod.state == FishingRod.State.IDLE and inv.count("ver") == 3, "trop tard")
	# ferrer trop mollement
	_lancer(rod)
	rod.step(5.0)
	rod.press()
	rod.press()
	rod.step(1.01)
	check(rod.state == FishingRod.State.IDLE and inv.count("ver") == 2 and inv.count("perche") == 0, "deux appuis : décroché")
	# ferrer pour de bon
	_lancer(rod)
	rod.step(5.0)
	for i in 3:
		rod.press()
	check_eq(rod.state, FishingRod.State.FIGHT, "trois appuis : ferré, il se défend")
	rod._input(_touche("ui_cancel"))
	check_eq(rod.state, FishingRod.State.FIGHT, "on ne lâche pas un poisson ferré")
	rod.fight.stamina = 0.0
	rod.fight.dist = FishFight.LAND
	rod.step(0.01)
	check_eq(rod.state, FishingRod.State.HAUL, "épuisé, au bord : il sort de l'eau")
	rod.step(FishingRod.HAUL_TIME)
	check(inv.count("perche") == 1 and inv.count("ver") == 1, "une perche, un ver de moins")
	check(not main.hero.frozen and Facts.has("peche:perche"), "le héros est libre, le fait retenu")
	check(Fishing.caught("perche") == 1 and Fishing.best("perche") >= 100, "la prise est notée avec son poids")
	# le dernier ver parti, l'hameçon est nu
	Fishing.lose_bait(inv)
	check_eq(Fishing.current_bait(inv), "", "plus de ver")
	# une heure où rien ne mord
	main.day_night.set_hour(0.0)
	rod.cast(0.0)
	rod.step(FishingRod.FLY_TIME)
	check(rod.bite_at == INF and rod.trembles.is_empty(), "la nuit, près du bord, rien ne vient goûter")
	rod.step(Fishing.GIVE_UP)
	check_eq(rod.state, FishingRod.State.IDLE, "une minute et demie, on ramène")
	await _fin(main)


func test_la_ligne_a_l_eau_garde_les_touches() -> void:
	_reset()
	var main := _monde()
	Inventory.hero().equip(Fishing.ROD)
	check_eq(main.get_child(main.get_child_count() - 1), main.fishing_rod, "dernier enfant : premier à lire les touches")
	_lancer(main.fishing_rod)
	for a in ["inventory", "ui_cancel"]:
		get_viewport().push_input(_touche(a))
		check(not main.inventory_screen.is_open and not main.pause_menu.is_open, "%s n'ouvre rien" % a)
	check(not main.fishing_rod.is_fishing(), "Échap a seulement ramené la ligne")
	get_viewport().push_input(_touche("inventory"))
	check(main.inventory_screen.is_open, "la ligne ramenée, le sac s'ouvre de nouveau")
	get_viewport().push_input(_touche("fish"))
	check(not main.fishing_rod.is_fishing(), "et l'on ne lance pas depuis le sac")
	await _fin(main)


func test_les_vers() -> void:
	_reset()
	var main := _monde()
	var rod: FishingRod = main.fishing_rod
	var inv := Inventory.hero()
	inv.equip(Fishing.ROD)
	await frames(2)
	check(not rod.can_dig(), "sans houlette, pas de vers")
	inv.add("houlette")
	check(rod.can_dig(), "avec elle, au bord de l'eau")
	var h: float = main.day_night.hour
	rod._input(_touche("interact"))
	check(inv.count("ver") >= 1 and inv.count("ver") <= 3, "un à trois vers")
	check(is_equal_approx(main.day_night.hour, h + 0.25), "un quart d'heure")
	check_eq(Fishing.current_bait(inv), "ver", "les premiers vont à l'hameçon")
	for i in 6:
		Fishing.dig(inv, 0.99)
	check_eq(inv.count("ver"), 6, "six au plus")
	check(not rod.can_dig(), "ça suffit")
	main.hero.sprite.direction = "right"
	inv.remove("ver", 6)
	check(not rod.can_dig(), "pas loin de l'eau")
	main.hero.sprite.direction = "left"
	check(rod.can_dig(), "de nouveau tourné vers l'eau")
	main.map.pier[7 * main.map.width + 12] = 1
	check(not rod.can_dig() and rod.can_cast(), "sur un ponton, on pêche mais il n'y a pas de terre à retourner")
	await _fin(main)


func test_le_sac() -> void:
	_reset()
	var inv := Inventory.hero()
	check(inv.has(Fishing.ROD), "la canne de noisetier est au départ")
	check_eq(Fishing.detail_lines(Fishing.ROD, inv)[0], "Au bout : flotteur, hameçon nu", "le détail de la canne")
	inv.add("ver")
	check_eq(Fishing.verb("ver"), "Monter", "E Monter")
	Fishing.toggle_bait("ver", inv)
	check_eq(Fishing.verb("ver"), "Décrocher", "puis E Décrocher")
	check_eq(Fishing.detail_lines(Fishing.ROD, inv)[0], "Au bout : flotteur, ver de terre", "et la canne le dit")
	Fishing.toggle_bait("ver", inv)
	check_eq(Fishing.current_bait(inv), "", "décroché")
	check_eq(Fishing.verb("pomme"), "", "une pomme n'est pas un appât")
	_reset()


func test_sauvegarde() -> void:
	_reset()
	var main := _monde()
	Fishing.bait = "ver"
	Fishing.note_catch("perche", 420)
	AquaBook.note_catch("perche", "ver")
	var d: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(main)))
	_reset()
	SaveGame.restore_state(d)
	check(Fishing.bait == "ver" and Fishing.best("perche") == 420 and Fishing.caught("perche") == 1, "appât et prises relus")
	check_eq(Books.state_of("aquatique/perche/nom"), Books.EXACT, "la page aussi")
	d.erase("fishing")
	SaveGame.restore_state(d)
	check(Fishing.bait.is_empty() and Fishing.catches.is_empty(), "une ancienne sauvegarde : rien de pris")
	await _fin(main)


func test_le_livre_des_poissons() -> void:
	_reset()
	var book := AquaBook.new()
	check(book.pages().is_empty(), "aucun poisson encore")
	check_eq(book.count_text(), "0 page ouverte sur 5", "cinq à trouver")
	Fishing.note_catch("gardon", 200)
	AquaBook.note_catch("gardon", "ver")
	check_eq(book.pages().map(func(p): return p["id"]), ["gardon"], "la première prise ouvre la page")
	var body := "\n".join(book.content("gardon")["body"].map(func(l: Array) -> String: return str(l[1])))
	check(body.contains("Au flotteur : ver de terre.") and body.contains("Heure : ?"), "l'appât, pas encore l'heure : %s" % body)
	check(not Fishing.note_catch("gardon", 150), "plus petit : pas une plus belle prise")
	AquaBook.note_catch("gardon", "ver")
	check(Fishing.note_catch("gardon", 300), "la plus belle")
	AquaBook.note_catch("gardon", "ver")
	body = "\n".join(book.content("gardon")["body"].map(func(l: Array) -> String: return str(l[1])))
	check(body.contains("Heure : le jour.") and body.contains("de 0,1 à 0,4 kg"), "trois prises : l'heure et la taille : %s" % body)
	# toute ligne comptée peut s'apprendre
	for sp: String in FishDB.ids():
		for b in FishDB.species(sp)["baits"]:
			if b == Fishing.BARE or Fishing.is_bait(b):
				for i in 3:
					Fishing.note_catch(sp, 100)
					AquaBook.note_catch(sp, "" if b == Fishing.BARE else b)
		for l: Dictionary in book.lines(sp):
			check_eq(l["state"], Books.EXACT, "%s s'apprend" % l["id"])
	_reset()


## Un dessin chargé sans être gardé s'affichait en blanc (poissons, plantes absentes de la carte).
func test_les_dessins_des_livres_sont_gardes() -> void:
	_reset()
	var main := _monde()
	Fishing.note_catch("perche", 200)
	AquaBook.note_catch("perche", "ver")
	var s: BooksScreen = main.books_screen
	s.open()
	s.set_tab(1)
	check(s.select_page("perche"), "la perche a sa page dans le second livre")
	await idle_frames(3)
	var path := str(AquaBook.new().content("perche")["texture"])
	check(s._pictures.get(path) is Texture2D, "le dessin dessiné reste en mémoire")
	s.close()
	await _fin(main)
