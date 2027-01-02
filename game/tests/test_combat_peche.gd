# version 0.1.0
extends TestCase
## Ramener un poisson (M4-6b, docs/mecaniques/peche.md § 3.5) : tension et casse, fatigue selon le côté,
## canne et touches, ligne à renouer, truite et lotte à leur heure, mie, sauterelle et vif.

const MAIN := preload("res://scenes/main.tscn")
const ROWS := 15
const DT := 1.0 / 60.0


## Un lac à l'ouest, un torrent à l'est ; `mouth` : il s'y jette. Une sauterelle sur la rive.
func _map(mouth := false) -> MapData:
	var text := "[terrain]\n"
	for y in ROWS:
		text += ("~~~~~~~~~~~~<<<<<<<v...." if mouth and y == 7 else "~~~~~~~~~~~~......vv....") + "\n"
	text += "[objets]\n"
	for y in ROWS:
		text += ("............@..........." if y == 9 else "........................") + "\n"
	var m := MapData.parse(text + "[sauterelles]\n14,9\n")
	m.id = "test_combat"
	return m


func _reset() -> void:
	Facts.clear()
	WorldItems.clear()
	Plants.clear()
	Books.reset()
	Fishing.reset()
	Inventory.reset_hero()


func _monde() -> Node2D:
	_reset()
	var main: Node2D = MAIN.instantiate()
	main.map_override = _map()
	add_child(main)
	main.hero.sprite.direction = "left"
	main.day_night.set_hour(12.0)
	main.day_night.time_speed = 0.0
	main.fishing_rod.set_process(false)
	main.fishing_rod.rng.seed = 7
	Inventory.hero().equip(Fishing.ROD)
	return main


func _fin(main: Node2D) -> void:
	main.queue_free()
	await frames(2)
	_reset()


func _rng(s := 1) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = s
	return r


func _combat(sp: String, grams: int, s := 1) -> FishFight:
	return FishFight.new(sp, grams, 90.0, _rng(s))


## Joue un combat : un appui toutes les `every` secondes, si la tension est sous `max_tension` ; canne à
## l'opposé (`side` −1), droite (0) ou du même côté (1). Rend {result, time}.
func _jouer(f: FishFight, every: float, max_tension: float, side: int) -> Dictionary:
	var t := 0.0
	var wait := 0.0
	while t < 120.0:
		f.lean = f.side * side
		wait -= DT
		if wait <= 0.0 and f.tension < max_tension:
			f.pull()
			wait = every
		t += DT
		var r := f.step(DT)
		if r != FishFight.Result.GOING:
			return {"result": r, "time": t}
	return {"result": FishFight.Result.GOING, "time": t}


## Ferre un poisson et laisse la canne au combat.
func _ferrer(rod: FishingRod, sp: String) -> void:
	rod.cast(0.5)
	rod.step(FishingRod.FLY_TIME)
	rod.trembles.clear()
	rod.fish = sp
	rod.bite_at = 1.0
	rod.step(1.0)
	rod.press()
	while rod.state == FishingRod.State.STRIKE:
		rod.press()


func test_fatigue_selon_le_cote() -> void:
	var left: Array = []
	for side in [-1, 0, 1]:
		var f := _combat("lotte", 1000)
		f.turn_in = 99.0
		f.lean = f.side * side
		for i in 120:
			f.step(DT)
		left.append([f.freshness(), f.tension])
	check(left[0][0] < left[1][0] and left[1][0] < left[2][0], "à l'opposé, il se fatigue le plus vite : %s" % [left])
	check(left[0][1] < left[1][1] and left[1][1] < left[2][1], "et la ligne souffre le moins")
	var tired := _combat("lotte", 1000)
	tired.stamina = 0.0
	check(tired.vigor() < tired.strength * 0.2, "épuisé, il ne tire presque plus")
	check(_combat("truite", 1500).strength > _combat("truite", 200).strength, "un gros tire plus fort qu'un petit")


func test_tension_et_casse() -> void:
	var f := _combat("truite", 800)
	f.turn_in = 99.0
	var t0 := f.tension
	f.pull()
	check(f.tension > t0 and f.dist < 90.0, "un appui ramène et tend")
	f.tension = 0.7
	f.lean = -f.side
	f.step(0.5)
	check(f.tension < 0.7, "sans appui, elle retombe")
	var d := f.dist
	f.step(0.5)
	check(f.dist > d and f.dist <= f.dist_max, "et le poisson reprend du fil")
	f.tension = 0.5
	f.turn_in = 0.0
	var side := f.side
	f.step(DT)
	check(f.side == -side and f.tension > 0.6, "il change de côté : une ruade")
	f.tension = 1.0
	check_eq(f.step(0.1), FishFight.Result.GOING, "un instant au rouge se rattrape")
	for i in 5:
		f.tension = 1.0
		f.step(0.1)
	check_eq(f.step(0.0), FishFight.Result.BROKEN, "plus d'une demi-seconde : elle casse")
	# au bord, pas encore fatigué
	f = _combat("truite", 800)
	f.turn_in = 99.0
	f.dist = FishFight.LAND
	check_eq(f.step(DT), FishFight.Result.GOING, "frais, il ne se laisse pas sortir de l'eau")
	f.stamina = f.endurance * 0.2
	check_eq(f.step(DT), FishFight.Result.CAUGHT, "fatigué, il est pris")


## Les réglages tiennent leurs promesses : l'adresse paie, marteler Espace casse.
func test_l_adresse_paie() -> void:
	var times := {}
	for sp: String in ["perche", "truite", "lotte"]:
		var g: Vector2i = FishDB.species(sp)["grams"]
		var total := 0.0
		for s in 20:
			var r := _jouer(_combat(sp, (g.x + g.y) / 2, s), 0.25, 0.5, -1)
			check_eq(r["result"], FishFight.Result.CAUGHT, "%s n° %d : bien mené, il est pris" % [sp, s])
			total += r["time"]
		times[sp] = total / 20.0
		var straight := _jouer(_combat(sp, (g.x + g.y) / 2, 3), 0.25, 0.5, 0)
		check(straight["time"] > times[sp], "%s : canne droite, c'est plus long" % sp)
		if sp != "perche":
			for s in 20:
				check_eq(_jouer(_combat(sp, g.y, s), 0.15, 1.0, 0)["result"], FishFight.Result.BROKEN, "%s n° %d : marteler casse" % [sp, s])
	check(times["perche"] < 6.0 and times["perche"] < times["truite"] and times["truite"] < times["lotte"] and times["lotte"] < 20.0,
		"de quelques secondes à vingt : %s" % times)


func test_le_geste() -> void:
	var main := _monde()
	var rod: FishingRod = main.fishing_rod
	var inv := Inventory.hero()
	_ferrer(rod, "vairon")
	check_eq(rod.state, FishingRod.State.HAUL, "un vairon vient à la main")
	rod.step(FishingRod.HAUL_TIME)
	check_eq(inv.count("vairon"), 1, "pris")
	_ferrer(rod, "truite")
	check_eq(rod.state, FishingRod.State.FIGHT, "une truite se défend")
	check(main.hero.frozen, "le héros ne marche pas")
	var d := rod.fight.dist
	rod.press()
	check(rod.fight.dist < d, "Espace ramène")
	# les touches penchent la canne comme on la voit
	for c in [["left", "move_up", -1], ["left", "move_down", 1], ["left", "move_left", 1], ["left", "move_right", -1],
			["right", "move_left", -1], ["right", "move_right", 1], ["down", "move_left", -1], ["up", "move_right", 1], ["up", "move_up", 0]]:
		main.hero.sprite.direction = c[0]
		Input.action_press(c[1])
		check_eq(rod.read_lean(), c[2], "tourné %s, %s" % [c[0], c[1]])
		Input.action_release(c[1])
	main.hero.sprite.direction = "left"
	# mener le combat par le vrai geste ; le poisson reste dans l'eau
	var dry := 0
	for i in 60 * 60:
		if rod.state != FishingRod.State.FIGHT:
			break
		rod.fight.lean = -rod.fight.side
		if i % 15 == 0 and rod.fight.tension < 0.5:
			rod.press()
		rod.step(DT)
		if Fishing.water_kind(main.map, rod._cell(rod.bob)).is_empty():
			dry += 1
	check_eq(dry, 0, "le poisson ne sort pas de l'eau")
	check_eq(rod.state, FishingRod.State.HAUL, "ramenée au bord")
	rod.step(FishingRod.HAUL_TIME)
	check(inv.count("truite") == 1 and not main.hero.frozen, "une truite dans le sac")
	check_eq(Books.state_of("aquatique/truite/combat"), Books.EXACT, "le livre dit comment elle se défend")
	check_eq([Fishing.strike_presses(600), Fishing.strike_presses(900), Fishing.strike_presses(2000)], [3, 4, 5], "un gros demande plus d'appuis")
	await _fin(main)


func test_la_ligne_casse_et_se_renoue() -> void:
	var main := _monde()
	var rod: FishingRod = main.fishing_rod
	var inv := Inventory.hero()
	inv.add("ver", 2)
	Fishing.bait = "ver"
	check_eq(inv.count(Fishing.HAIR), 1, "une mèche de crin au départ")
	_ferrer(rod, "lotte")
	for i in 120:
		if rod.state == FishingRod.State.FIGHT:
			rod.fight.tension = 1.0
			rod.step(DT)
	check(rod.state == FishingRod.State.IDLE and Fishing.broken and not main.hero.frozen, "cassée")
	check(inv.count("ver") == 1 and inv.count("lotte") == 0, "l'appât est parti avec elle")
	check(Fishing.detail_lines(Fishing.ROD, inv)[0].contains("cassée"), "le sac le dit")
	var h: float = main.day_night.hour
	rod.press()
	check(not Fishing.broken and rod.state == FishingRod.State.IDLE, "Espace la renoue")
	check(is_equal_approx(main.day_night.hour, h + 1.0 / 60.0), "en une minute")
	check(inv.count(Fishing.HAIR) == 0 and Fishing.knots == 4, "une mèche fait cinq nœuds")
	Fishing.knots = 0
	Fishing.broken = true
	rod.press()
	check(Fishing.broken and not rod.is_fishing(), "sans crin, la canne ne lance plus")
	var d: Dictionary = JSON.parse_string(JSON.stringify(Fishing.to_dict()))
	Fishing.reset()
	Fishing.from_dict(d)
	check(Fishing.broken, "la sauvegarde s'en souvient")
	Fishing.from_dict({"bait": "ver", "catches": {}})
	check(not Fishing.broken and Fishing.knots == 0, "une ancienne sauvegarde a une ligne entière")
	await _fin(main)


func test_truite_et_lotte_a_leur_heure() -> void:
	_reset()
	var m := _map()
	var torrent := Vector2i(18, 7)
	var deep := Vector2i(5, 7)
	check(Fishing.candidates(m, torrent, 6.0, "ver").has("truite"), "la truite à l'aube")
	check(Fishing.candidates(m, torrent, 19.5, "ver").has("truite"), "et au crépuscule")
	check(not Fishing.candidates(m, torrent, 12.0, "ver").has("truite"), "pas en plein jour")
	check(not Fishing.candidates(m, deep, 19.5, "ver").has("truite"), "pas dans le lac, loin du torrent")
	check(Fishing.candidates(_map(true), Vector2i(10, 7), 19.5, "ver").has("truite"), "sauf là où il se jette")
	check_eq(Fishing.candidates(m, deep, 0.0, "vairon").keys(), ["lotte"], "la lotte la nuit, au vif")
	check(not Fishing.candidates(m, Vector2i(11, 7), 0.0, "vairon").has("lotte"), "pas au bord")
	check(not Fishing.candidates(m, deep, 12.0, "vairon").has("lotte"), "pas le jour")
	check(Fishing.candidates(m, torrent, 6.0, "sauterelle")["truite"] > Fishing.candidates(m, torrent, 6.0, "mie")["truite"], "une sauterelle plutôt que de la mie")


func test_les_appats() -> void:
	var main := _monde()
	var inv := Inventory.hero()
	for id in ["mie", "sauterelle", "vairon"]:
		check_eq(Fishing.verb(id), "Monter", "%s se monte à l'hameçon" % id)
	# R Émietter dans le sac
	var s: InventoryScreen = main.inventory_screen
	s.open()
	var n := inv.count("pain_seigle")
	for i in s.rows.size():
		s.selected = i
		if s.selected_id() == "pain_seigle":
			break
	check_eq(s.second_verb(), "Émietter", "un pain s'émiette")
	check_eq(s.primary_verb(), "Manger", "et se mange toujours")
	s.do_second()
	check(inv.count("pain_seigle") == n - 1 and inv.count("mie") == 6, "six boulettes de mie")
	s.close()
	# la sauterelle du pré
	var gh: Grasshopper = main.world.get_node("Sauterelle_14_9")
	gh.refresh()
	check(gh.visible and not gh.interact.is_empty(), "elle est là le jour")
	gh.on_activate()
	gh.refresh()
	check(inv.count("sauterelle") == 1 and not gh.visible and gh.interact.is_empty(), "attrapée")
	var d: Dictionary = JSON.parse_string(JSON.stringify(Fishing.to_dict()))
	Fishing.from_dict(d)
	check(not Fishing.hopper_out(gh.key, 12.0), "la sauvegarde s'en souvient")
	main.day_night.advance(24.0)
	gh.refresh()
	check(gh.visible, "une autre le lendemain")
	main.day_night.set_hour(23.0)
	gh.refresh()
	check(not gh.visible, "aucune la nuit")
	check(not MapData.parse("[terrain]\n~.\n[objets]\n.@\n[sauterelles]\n0,0\n").errors.is_empty(), "pas dans l'eau")
	await _fin(main)
