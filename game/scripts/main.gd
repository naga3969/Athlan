# version 0.34.0
extends Node2D
## Scène principale : construit le monde à partir d'une carte texte.
##
## Mode capture (utilisé par la CI et par Claude pour « voir » le jeu) :
##   godot --path game --rendering-driver opengl3 -- --capture=out.png [--phase=2] [--at=x,y] [--frames=20]
##     [--map=res://maps/bac_a_sable.txt] [--overview] [--hour=18.5] [--debug] [--collisions] [--no-ambience]
##     [--face=up] [--interact] [--talk=e,1]
## --map charge une autre carte que la carte par défaut ; --overview photographie la carte
## entière à l'échelle 1 (plusieurs vues assemblées, héros masqué) au lieu d'un seul écran.
## Le temps est arrêté en mode capture (heure fixe). --phase : 0 jour, 1 crépuscule, 2 nuit, 3 aube.
## --face tourne le héros (up, down, left, right) ; --interact ouvre la boîte de la cible (E).
## --talk enchaîne ensuite des gestes dans la conversation : « e » = E (continuer), un chiffre
## = choisir cette réponse (1 = la première) ; le texte est montré entièrement écrit.
## --door=x,y franchit la porte de cette case (M2-5) avant la capture : on photographie l'arrivée.
## --paths dessine le chemin des PNJ (M2-7, comme le menu de débogage).
## --inventory ouvre l'écran d'inventaire (M3-2) ; --inventory=nourriture choisit l'onglet,
## --row=3 la ligne (1 = la première) ; --inventory=equipe montre l'équipement.
## --purse="1 ob 3 deniers" remplit la bourse (M3-3b) ; --purse-hover y pose la souris (noms des pièces).
## --drop=pomme,pain_seigle jette ces objets aux pieds du héros, puis --step=x,y le déplace de x,y px
## (M3-3 : photographier un objet au sol) ; avec --interact, un coffre ouvre sa fenêtre.
## --pause ouvre le menu Échap (M3-5) ; --pause-row=2 y choisit la ligne (1 = la première) et
## --pause-do la choisit (E) ; --save sauvegarde la partie avant (emplacement du joueur).
## --waypoint=auberge:93,29 pose un repère (M3-7), auberge:131,40:5 une zone ; --bigmap ouvre la grande carte (M).
## --fact=a;b retient ces faits (séparés par « ; » : un fait peut contenir une virgule) ; --quest=pommes commence cette quête (M3-6) ; --hide-quest=x la
## masque ; --journal ouvre le journal (J), --journal=masquees choisit l'onglet ; --notice laisse
## les notifications des quêtes à l'écran (sinon elles sont effacées avant la capture).
## --permit=auberge:75,30:fer_a_cheval:1 : le propriétaire de ce coffre permet d'y prendre cet objet (M3-10) ;
## --chest-row=2 choisit la ligne du coffre (1 = la première) dans la fenêtre ouverte par --interact.
## --give=fer_a_cheval,pomme met ces objets dans le sac (M3-8). Faits, quêtes et objets sont posés avant
## --interact : un dialogue capturé peut en dépendre.
## --know=muguet,belladone : le héros reconnaît ces plantes (M4-2) ; --journal-row=2 choisit la ligne du carnet (1 = la première).
## --books=belladone ouvre les grands livres (M4-11a, L) à cette page, dans le livre qui l'a (sans valeur : la première) ;
## --learn="flore/belladone/racine;flore/belladone/racine/varbulle:1" y sait ces lignes (« :1 » : à peu près).
## --know-comp=varbulle,meloune : le héros connaît ces composants (M4-5a). Une préparation se donne
## par sa clé (« --give=pate#saindoux:varbulle=9+phillipenne=2 », `Alchemy.make_prep`).
## --kit ouvre la fenêtre de la trousse d'alchimiste (M4-5b) ; --kit-row=2 y choisit la ligne (1 = la
## première), --kit-gesture=macerer le geste, --kit-pin=3 pose l'extrait de cette ligne pour
## Mélanger, ou pour le mettre en base (--kit-gesture=lier, --kit-doses=2) ; --kit-do fait le geste (E) avant la capture. --kit-table ouvre la même fenêtre à la table
## d'alchimiste (M4-5d), avec les gestes de l'atelier.
## --use=pate#varbulle=12 boit ou applique ces préparations (M4-5c), après --give, avant la capture :
## la nuit de la Varbulle, l'état du corps sous la mini-carte ; avec --notice, l'annonce de ce qu'on ressent.
## --brew=macerer*2,concentrer,lier=eau_de_vie:airelle_baie@95:f0 (M4-5e) : fait ces gestes à la suite (à la table ; « *2 » :
## sur deux doses ; « =eau » : dans cette base) sur cet objet du sac, puis use la préparation obtenue : sa recette s'écrit au grimoire si on sent un effet.
## Plusieurs recettes se séparent par « ; ». --journal=grimoire ouvre le grimoire.
## --fish=charge|wait|tremble|bite|strike|haul (M4-6a) : canne en main, le geste est figé à ce moment, devant le
## héros (--at, --face) ; --fish=land : la prise est faite ; --fish=ready : seulement l'invite. --fish-power=0.5 : force du
## lancer ; --fish-species=perche : le poisson. --fish=fight (M4-6b) : le combat ; --fish-side=-1|1 : le côté du
## poisson, --fish-lean=-1|0|1 : la canne, --fish-tension=0.6, --fish-dist=60 : longueur de ligne ; --fish=broken : ligne cassée.
## --spot : les plantes rares de la carte sont repérées (M4-4) ; sans lui, en capture, aucune ne l'est
## (pas de tirage au hasard : la capture montre la plante cachée, sans invite).
## --hour règle une heure précise (0 à 24) au lieu d'un moment ; --no-ambience coupe les effets d'ambiance ; --debug ouvre le menu de débogage (B) ; --collisions affiche les formes de collision.

const DEFAULT_MAP := "res://maps/auberge.txt"
const MAP_DIR := "res://maps/"
## Durée du fondu au noir, dans chaque sens, quand on franchit une porte (s).
const FADE_TIME := 0.25

## Carte imposée avant l'entrée dans l'arbre (tests). Sinon DEFAULT_MAP.
var map_override: MapData
var map: MapData
var ground: Ground
var water: WaterBody
var cliffs: CliffBody
var world: Node2D
var hero: Hero
var day_night: DayNight
var clock: ClockHud
var ambience: Ambience
var camera: Camera2D
var debug_menu: DebugMenu
var interaction: Interaction
## Écran d'inventaire (M3-2, Tab ou I).
var inventory_screen: InventoryScreen
## Fenêtre du coffre (M3-3).
var container_screen: ContainerScreen
## Fenêtre de la trousse d'alchimiste (M4-5b), ouverte depuis le sac.
var alchemy_screen: AlchemyScreen
## PNJ qui suivent leur emploi du temps sur cette carte (M2-7).
var town: TownLife
## Intérieur (M2-5) : dessin du plancher et des murs, à la place du sol, de l'eau et des falaises.
var interior: Interior
var doors: Array[Door] = []
## Menu Échap (M3-5) : reprendre, sauvegarder, charger, quitter.
var pause_menu: PauseMenu
## Mini-carte et grande carte (M3-7).
var mini_map: MiniMap
## Journal des quêtes (M3-6, J) ; il fait aussi avancer les quêtes en jeu.
var journal: QuestJournal
## Les grands livres (M4-11a, L).
var books_screen: BooksScreen
## Sauvegarde automatique au passage des portes (M3-5) ; coupée pendant une capture.
var autosave := true
## Fondu au noir des passages de porte : calque au-dessus de tout, gardé d'une carte à l'autre.
var fader: ColorRect
## La pêche au flotteur (M4-6a, Espace).
var fishing_rod: FishingRod
## Vrai pendant un passage de porte (fondu, chargement) : une seconde porte est ignorée.
var travelling := false


func _ready() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Fade"
	layer.layer = 20
	fader = ColorRect.new()
	fader.color = Color(0, 0, 0, 0)
	fader.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fader.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(fader)
	add_child(layer)
	var args := _user_args()
	var path: String = args.get("map", DEFAULT_MAP)
	load_map(map_override if map_override else MapData.load_file(path))
	_handle_capture_args(args)


func _user_args() -> Dictionary:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.trim_prefix("--").split("=", true, 1)
		args[kv[0]] = kv[1] if kv.size() > 1 else ""
	return args


func load_map(m: MapData) -> void:
	for e in m.errors:
		push_error("Carte : " + e)
	if town != null and is_instance_valid(town):
		town.save_states()  # M2-7 : où en sont les PNJ de la carte qu'on quitte
	town = null
	for c in get_children():
		if fader == null or c != fader.get_parent():
			c.queue_free()
	map = m
	WorldItems.seed(m)  # M3-3 : contenus des coffres et objets au sol, à la première visite
	ground = null
	water = null
	cliffs = null
	interior = null
	if m.interior:
		interior = Interior.new()
		add_child(interior)
		interior.setup(m)
	else:
		ground = Ground.new()
		add_child(ground)
		ground.setup(m)
		water = WaterBody.new()
		add_child(water)
		water.setup(m)
		cliffs = CliffBody.new()
		add_child(cliffs)
		cliffs.setup(m)
	world = Node2D.new()
	world.name = "World"
	world.y_sort_enabled = true
	add_child(world)
	hero = Hero.new()
	world.add_child(hero)
	hero.position = m.cell_to_feet(m.spawn)
	for o: Dictionary in m.objects:
		var node: Node2D
		if o["kind"] == "prop" and o["name"] == "herb_rack":
			var hr := HerbRack.new()  # M4-3 : séchoir à herbes
			hr.setup_rack(m.id, o["cell"])
			node = hr
		elif o["kind"] == "prop":
			var p := Prop.new()
			p.setup(o["name"])
			p.place(m.id, o["cell"])
			node = p
		elif o["kind"] == "building":
			var b := Building.new()
			b.setup(o["name"])
			b.watched = hero
			node = b
		elif Townsfolk.manages(o["name"], m.id):
			continue  # M2-7 : c'est son emploi du temps qui le place (TownLife)
		else:
			var n := Npc.new()
			n.setup(o["name"])
			n.target = hero
			node = n
		node.position = m.cell_to_feet(o["cell"])
		world.add_child(node)
	# Ponton (M2-3b) : une planche à plat par case `=` du terrain.
	for t: Dictionary in m.pier_tiles():
		var jp := Prop.new()
		jp.setup(t["name"])
		jp.position = m.cell_to_feet(t["cell"])
		world.add_child(jp)
	# Plantes à cueillir (M4-1), section [plantes] : sur pied ou cueillies selon la partie.
	for c: Vector2i in m.plants:
		var pl := Plant.new()
		pl.setup_plant(m.plants[c], m.id, c)
		pl.grows_at = m.place_name(c)
		pl.position = m.cell_to_feet(c)
		world.add_child(pl)
	for c in m.hoppers:  # M4-6b : un appât qui saute
		var gh := Grasshopper.new()
		gh.setup(m.id, c)
		gh.position = m.cell_to_feet(c)
		world.add_child(gh)
	# Objets au sol (M3-3) : ceux de la carte et ceux qu'on a jetés, tels que la partie les a laissés.
	var per_cell := {}
	for pile: Dictionary in WorldItems.ground(m.id):
		var k: int = per_cell.get(pile["cell"], 0)
		per_cell[pile["cell"]] = k + 1
		_spawn_ground_item(pile, k)
	doors.clear()
	for c: Vector2i in m.doors:
		var door := Door.new()
		door.setup(m, c, m.doors[c], hero)
		door.used.connect(go_through)
		world.add_child(door)
		doors.append(door)
	camera = Camera2D.new()
	_set_camera_limits(m)
	hero.add_child(camera)
	camera.make_current()
	day_night = DayNight.new()
	day_night.indoor = m.interior  # M2-6 : ni soleil ni ciel sous un toit, le jour entre par les fenêtres
	add_child(day_night)
	Plants.clock = day_night  # M4-1 : la repousse se compte en heures de jeu
	Plants.hero = hero  # M4-4 : les plantes rares regardent si le héros passe
	clock = ClockHud.new()
	clock.setup(day_night)
	add_child(clock)
	# Ambiance (M1-9) : ombres de nuages et lucioles, dessinées par-dessus le monde.
	ambience = Ambience.new()
	add_child(ambience)
	ambience.setup(m, ground, day_night)
	if m.interior:
		ambience.indoor = true  # ni ombres de nuages ni lucioles sous un toit
	town = TownLife.new()
	add_child(town)
	town.setup(m, world, hero, day_night, doors)
	interaction = Interaction.new()
	interaction.setup(hero, day_night)
	add_child(interaction)
	inventory_screen = InventoryScreen.new()
	inventory_screen.setup(hero, day_night)
	add_child(inventory_screen)
	inventory_screen.dropped.connect(drop_at_hero)
	container_screen = ContainerScreen.new()
	container_screen.setup(hero, day_night)
	add_child(container_screen)
	interaction.container_requested.connect(container_screen.open_for)
	alchemy_screen = AlchemyScreen.new()
	alchemy_screen.setup(hero, day_night)
	add_child(alchemy_screen)
	inventory_screen.kit_requested.connect(alchemy_screen.open)
	interaction.alchemy_requested.connect(func(_t: Node2D) -> void: alchemy_screen.open_table())  # M4-5d
	debug_menu = DebugMenu.new()
	debug_menu.setup(self)
	add_child(debug_menu)
	pause_menu = PauseMenu.new()
	pause_menu.setup(self)
	add_child(pause_menu)
	journal = QuestJournal.new()
	journal.setup(hero, day_night, m)
	add_child(journal)
	books_screen = BooksScreen.new()
	books_screen.setup(hero, day_night)
	add_child(books_screen)
	# Il lit les touches avant les autres écrans, et vérifie lui-même qu'aucun
	# n'est ouvert avant d'ouvrir la grande carte.
	mini_map = MiniMap.new()
	mini_map.setup(m, hero, day_night)
	add_child(mini_map)
	# Dernier enfant : la ligne à l'eau, il garde toutes les touches pour lui.
	fishing_rod = FishingRod.new()
	fishing_rod.setup(self)
	add_child(fishing_rod)


## Pose une pile au sol (nœud GroundItem) ; `index` = rang de la pile sur sa case.
func _spawn_ground_item(pile: Dictionary, index := 0) -> GroundItem:
	var gi := GroundItem.new()
	gi.position = map.cell_to_feet(pile["cell"]) - Vector2(0, 4)
	gi.setup(map.id, pile, index)
	world.add_child(gi)
	return gi


## Case où se tient le héros.
func hero_cell() -> Vector2i:
	return Vector2i(floori(hero.position.x / map.cell), floori(hero.position.y / map.cell))


## Jeter (M3-3) : un exemplaire de `id` est posé aux pieds du héros. Il grossit la pile du même
## objet déjà jetée là, sinon une nouvelle pile apparaît.
func drop_at_hero(id: String) -> void:
	var c := hero_cell()
	var pile := WorldItems.drop(map.id, c, id, 1)
	for n in world.get_children():
		if n is GroundItem and is_same(n.pile, pile):
			n._refresh(ItemDB.item(id))
			return
	var k := 0
	for p: Dictionary in WorldItems.ground(map.id):
		if p["cell"] == c and not is_same(p, pile):
			k += 1
	_spawn_ground_item(pile, k)


## Limites de la caméra : les bords de la carte ; une carte plus petite que l'écran (une pièce)
## est centrée, entourée du vide dessiné par Interior.
func _set_camera_limits(m: MapData) -> void:
	var view := get_viewport().get_visible_rect().size
	var size := m.size_px()
	var pad := ((view - size) * 0.5).max(Vector2.ZERO)
	camera.limit_left = int(-pad.x)
	camera.limit_top = int(-pad.y)
	camera.limit_right = int(size.x + pad.x)
	camera.limit_bottom = int(size.y + pad.y)


## Porte de la carte courante dont la case est `c` (null s'il n'y en a pas).
func door_at(c: Vector2i) -> Door:
	for d in doors:
		if is_instance_valid(d) and d.cell == c:
			return d
	return null


## Franchit une porte (M2-5) : fondu au noir, chargement de la carte de destination, héros posé
## sur le seuil de la porte d'arrivée, tourné à l'opposé de celle-ci, puis retour de l'image.
## L'heure, le jour, la vitesse du temps et les réglages du menu de débogage sont gardés.
func go_through(door: Door) -> void:
	if travelling:
		return
	travelling = true
	hero.frozen = true
	await _fade_to(1.0)
	var link := door.link
	var m := MapData.load_file(MAP_DIR + str(link["map"]) + ".txt")
	if not m.errors.is_empty() or not m.doors.has(link["door"]):
		push_error("Porte %s : destination invalide (%s %s) %s" % [door.cell, link["map"], link["door"], ", ".join(m.errors)])
		hero.frozen = false
		await _fade_to(0.0)
		travelling = false
		return
	var keep := _keep_settings()
	load_map(m)
	_restore_settings(keep, keep["day"], keep["hour"])
	var to: Vector2i = link["door"]
	var sill := m.threshold(to)
	hero.position = m.cell_to_feet(sill)
	hero.sprite.direction = CharacterSprite.direction_from(Vector2(sill - to))
	camera.reset_smoothing()
	if autosave:
		var err := save_game(SaveGame.auto_path)  # M3-5 : à chaque porte franchie
		if not err.is_empty():
			push_warning(err)
	await get_tree().process_frame
	await _fade_to(0.0)
	travelling = false


## Heure, jour et réglages du menu de débogage, à garder quand la carte est rechargée.
func _keep_settings() -> Dictionary:
	return {"hour": day_night.hour, "day": day_night.day, "speed": day_night.time_speed,
		"hero_speed": hero.speed_factor, "ghost": hero.ghost, "ambience": ambience.enabled}


func _restore_settings(keep: Dictionary, day: int, hour: float) -> void:
	day_night.day = day
	day_night.set_hour(hour)
	debug_menu.set_time_speed(keep["speed"] * 60.0)
	debug_menu.set_hero_speed(keep["hero_speed"])
	debug_menu.set_ghost(keep["ghost"])
	ambience.set_enabled(keep["ambience"])


## Sauvegarde la partie (M3-5) dans `path` (par défaut l'emplacement du joueur). Rend "" si tout
## va bien, sinon le message d'erreur.
func save_game(path := SaveGame.slot_path) -> String:
	return SaveGame.write(path, SaveGame.capture(self))


## Charge une sauvegarde (M3-5) : la partie en cours est remplacée par celle du fichier (faits,
## PNJ, inventaire, coffres, objets au sol, carte, case et regard du héros, jour et heure). Les
## réglages du menu de débogage restent ceux du moment. Rend "" si tout va bien, sinon le message
## d'erreur : la partie en cours n'a alors pas changé.
func load_game(path := SaveGame.slot_path) -> String:
	var r := SaveGame.read(path, map_override)
	if r.has("error"):
		return r["error"]
	var d: Dictionary = r["data"]
	var keep := _keep_settings()
	# Les PNJ de la carte qu'on quitte ne doivent pas réécrire leur état par-dessus la sauvegarde.
	if town != null and is_instance_valid(town):
		town.set_process(false)
	town = null
	var dropped := SaveGame.restore_state(d)
	for id in dropped:
		push_warning("Sauvegarde : l'objet « %s » n'existe plus, laissé de côté." % id)
	var m: MapData = r["map"]
	load_map(m)
	_restore_settings(keep, maxi(int(d["day"]), 1), float(d["hour"]))
	var h: Dictionary = d["hero"]
	hero.position = Vector2(float(h.get("x", 0.0)), float(h.get("y", 0.0)))
	var facing := str(h.get("facing", "down"))
	hero.sprite.direction = facing if facing in ["up", "down", "left", "right"] else "down"
	camera.reset_smoothing()
	return ""


## Replace les PNJ d'après l'heure courante, comme au début d'une partie (captures).
func reset_town() -> void:
	Townsfolk.clear()
	for n in town.npcs.values():
		if is_instance_valid(n):
			n.queue_free()
	town.queue_free()
	town = TownLife.new()
	add_child(town)
	town.setup(map, world, hero, day_night, doors)


func _fade_to(alpha: float) -> void:
	var tw := create_tween()
	tw.tween_property(fader, "color:a", alpha, FADE_TIME)
	await tw.finished


func _handle_capture_args(args: Dictionary) -> void:
	if not args.has("capture"):
		return
	debug_menu.set_time_speed(0.0)  # heure fixe pendant une capture
	autosave = false
	if args.has("phase"):
		day_night.set_phase(int(args["phase"]))
	if args.has("hour"):
		day_night.set_hour(float(args["hour"]))
	# M2-7 : les PNJ sont replacés pour l'heure de la capture (sinon ils partiraient de midi).
	reset_town()
	if args.has("no-ambience"):
		ambience.set_enabled(false)
	if args.has("debug"):
		debug_menu.toggle()
	if args.has("paths"):
		debug_menu.set_show_paths(true)
	if args.has("collisions"):
		debug_menu.set_show_collisions(true)
	if args.has("at"):
		var xy: PackedStringArray = args["at"].split(",")
		hero.position = Vector2(float(xy[0]), float(xy[1]))
	if args.has("door"):
		var dxy: PackedStringArray = args["door"].split(",")
		var d := door_at(Vector2i(int(dxy[0]), int(dxy[1])))
		if d == null:
			push_error("--door : pas de porte en " + args["door"])
		else:
			await go_through(d)
	if args.has("drop"):
		for id in str(args["drop"]).split(",", false):
			if Inventory.hero().drop(id):
				drop_at_hero(id)
			else:
				push_error("--drop : pas de « %s » à jeter" % id)
	if args.has("step"):
		var sxy: PackedStringArray = args["step"].split(",")
		hero.position += Vector2(float(sxy[0]), float(sxy[1]))
	if args.has("face"):
		hero.sprite.direction = args["face"]
	# Faits et quêtes d'abord (M3-8) : un dialogue capturé (--interact) peut en dépendre.
	if interaction.notice != null:
		interaction.notice.lines.clear()  # annonces d'avant la mise en place de la capture
	if args.has("quest"):
		Quests.clear()  # la quête a pu commencer d'elle-même à l'apparition du héros : on la rejoue
	if args.has("know"):  # M4-2 : plantes déjà reconnues
		for sp in str(args["know"]).split(",", false):
			if not PlantDB.has(sp):
				push_error("--know : plante « %s » inconnue" % sp)
			Botany.learn(sp, "maitre")
	if args.has("know-comp"):  # M4-5a : composants déjà connus
		for c in str(args["know-comp"]).split(",", false):
			if not Alchemy.learn(c, "maitre") and not Alchemy.is_known(c):
				push_error("--know-comp : composant « %s » inconnu" % c)
	if args.has("learn"):  # M4-11a : lignes des grands livres déjà sues
		for l in str(args["learn"]).split(";", false):
			var about := l.ends_with(":1")
			Books.learn(l.trim_suffix(":1"), Books.ABOUT if about else Books.EXACT, "maitre")
	if args.has("give"):  # M3-8 : objets mis dans le sac avant la capture (« fer_a_cheval,pomme »)
		for id in str(args["give"]).split(",", false):
			if Inventory.hero().add(id, 1) != 1:
				push_error("--give : « %s » refusé" % id)
	if args.has("use"):  # M4-5c : user d'une préparation (après --give)
		for id in str(args["use"]).split(",", false):
			var used := Body.use(Inventory.hero(), id)
			if not used["ok"]:
				push_error("--use : « %s » : %s" % [id, used["text"]])
			Body.announce(used)
		day_night.set_hour(day_night.hour)
	if args.has("brew"):  # M4-5e : une recette faite et essayée (après --give)
		Botany.forced_roll = 100  # pas de leçon au hasard pendant la mise en place
		for brew in str(args["brew"]).split(";", false):
			var bw := brew.split(":", true, 1)
			var cur := bw[1] if bw.size() > 1 else ""
			for gn in bw[0].split(",", false):
				var g := gn.get_slice("*", 0).get_slice("=", 0)
				var into := gn.get_slice("*", 0).get_slice("=", 1) if gn.contains("=") else ""
				var r := AlchemyKit.perform(Inventory.hero(), g, cur, into, maxi(1, int(gn.get_slice("*", 1))) if gn.contains("*") else 1, true)
				if not r["ok"]:
					push_error("--brew : %s sur « %s » : %s" % [g, cur, r["why"]])
					break
				cur = str(r["out"][0]["key"])
			var used := Body.use(Inventory.hero(), cur)
			if not used["ok"]:
				push_error("--brew : « %s » : %s" % [cur, used["text"]])
		day_night.set_hour(day_night.hour)
	if args.has("spot"):  # M4-4 : plantes rares déjà repérées (après --give : les gants comptent)
		for n in get_tree().get_nodes_in_group("plants"):
			Plants.spot(n.plant_key)
			n.refresh()
	else:
		Botany.forced_roll = 100  # en capture, pas de trouvaille au hasard
	if args.has("fact"):
		for f in str(args["fact"]).split(";", false):
			Facts.remember(f)
	if args.has("quest"):
		for q in str(args["quest"]).split(",", false):
			if Quests.def(q) == null:
				push_error("--quest : quête « %s » inconnue" % q)
			Quests.start(q)
	if args.has("permit"):
		var pw := str(args["permit"]).split(":")
		if pw.size() < 3 or not ItemDB.has(pw[2]):
			push_error("--permit : écrire carte:x,y:objet[:nombre] (%s)" % args["permit"])
		else:
			var pxy := pw[1].split(",")
			WorldItems.permit(WorldItems.key(pw[0], Vector2i(int(pxy[0]), int(pxy[1]))), pw[2],
				int(pw[3]) if pw.size() > 3 else 1)
	if args.has("fact") or args.has("quest"):
		journal.tend()
	if args.has("hide-quest"):
		Quests.set_hidden(args["hide-quest"], true)
		journal.tend()
	if args.has("fish"):
		_capture_fishing(args)
	if args.has("interact"):
		for i in 3:
			await get_tree().physics_frame
		interaction.activate()
		for t in str(args.get("talk", "")).split(",", false):
			interaction.box.reveal()
			if t == "e":
				interaction.advance()
			else:
				interaction.choose(int(t) - 1)
		interaction.box.reveal()
		if container_screen.is_open and args.has("chest-row"):
			container_screen.move_selection(int(args["chest-row"]) - 1)
	if args.has("inventory"):
		await get_tree().process_frame
		inventory_screen.open()
		var want: String = args["inventory"]
		if not want.is_empty():
			var ti := inventory_screen.tabs.find(want)
			if ti < 0:
				push_error("--inventory : onglet inconnu « %s » (%s)" % [want, ", ".join(inventory_screen.tabs)])
			else:
				inventory_screen.set_tab(ti)
		if args.has("row"):
			inventory_screen.move_selection(int(args["row"]) - 1)
		if args.has("purse"):
			inventory_screen.inventory.purse = maxi(Money.parse(args["purse"]), 0)
		inventory_screen.purse_hover = args.has("purse-hover")
		inventory_screen.canvas.queue_redraw()
	if args.has("kit") or args.has("kit-table"):  # M4-5b : la fenêtre de la trousse ; M4-5d : la table
		await get_tree().process_frame
		if args.has("kit-table"):
			alchemy_screen.open_table()
		else:
			alchemy_screen.open()
		if args.has("kit-pin"):
			alchemy_screen.choose_gesture(str(args.get("kit-gesture", AlchemyKit.MIX)))
			alchemy_screen.move_selection(int(args["kit-pin"]) - 1)
			alchemy_screen.do_gesture()
			alchemy_screen.selected = 0
		if args.has("kit-gesture") and not alchemy_screen.choose_gesture(str(args["kit-gesture"])):
			push_error("--kit-gesture : geste inconnu « %s » (%s)" % [args["kit-gesture"], ", ".join(alchemy_screen.gesture_list())])
		if args.has("kit-row"):
			alchemy_screen.selected = 0
			alchemy_screen.move_selection(int(args["kit-row"]) - 1)
		alchemy_screen.set_doses(int(args.get("kit-doses", 1)))
		if args.has("kit-do"):
			alchemy_screen.do_gesture()
		alchemy_screen.canvas.queue_redraw()
	if not args.has("notice") and interaction.notice != null:
		interaction.notice.lines.clear()
		interaction.notice.canvas.queue_redraw()  # déjà dessinées si des images ont passé (--interact)
	if args.has("waypoint") and not Waypoint.parse_arg(args["waypoint"]):
		push_error("--waypoint : écrire carte:x,y ou carte:x,y:r (%s)" % args["waypoint"])
	if args.has("journal"):
		await get_tree().process_frame
		journal.open()
		var jt := QuestJournal.TABS.find(str(args["journal"]))
		if jt >= 0:
			journal.set_tab(jt)
		if args.has("journal-row"):
			journal.move_selection(int(args["journal-row"]) - 1)
	if args.has("books"):
		await get_tree().process_frame
		books_screen.open()
		var found := str(args["books"]).is_empty()
		for i in books_screen.books.size():
			if not found:
				books_screen.set_tab(i)
				found = books_screen.select_page(str(args["books"]))
		if not found:
			push_error("--books : pas de page « %s »" % args["books"])
	if args.has("bigmap"):
		await get_tree().process_frame
		mini_map.open()
	if args.has("save"):
		var err := save_game()
		if not err.is_empty():
			push_error("--save : " + err)
	if args.has("pause"):
		await get_tree().process_frame
		pause_menu.open()
		if args.has("pause-row"):
			pause_menu.select(int(args["pause-row"]) - 1)
		if args.has("pause-do"):
			pause_menu.activate()
	var frames := int(args.get("frames", "20"))
	var img: Image
	if args.has("overview"):
		img = await _overview(frames)
	else:
		camera.reset_smoothing()
		for i in frames:
			await get_tree().process_frame
		img = get_viewport().get_texture().get_image()
	var err := img.save_png(args["capture"])
	print("capture %s -> %s" % [args["capture"], error_string(err)])
	get_tree().quit(0 if err == OK else 1)


## --fish : met la pêche dans l'état demandé et l'y arrête (M4-6a).
func _capture_fishing(args: Dictionary) -> void:
	var inv := Inventory.hero()
	if not Fishing.has_rod(inv):
		inv.equip(Fishing.ROD)
	var rod := fishing_rod
	var want := str(args["fish"])
	if want == "broken":
		Fishing.broken = true
	if want in ["ready", "broken"]:
		return
	rod.held = true
	rod.press()
	if want == "charge":
		rod.step(FishingRod.CHARGE_TIME * 0.7)
	else:
		rod.cast(float(args.get("fish-power", "0.3")))
		rod.step(FishingRod.FLY_TIME)
		if not rod.is_fishing():
			push_error("--fish : le flotteur est tombé à terre")
			return
		rod.fish = str(args.get("fish-species", "perche"))
		rod.trembles.assign([1.0])
		rod.bite_at = 3.0
		rod.step(0.35)
		if want == "tremble":
			rod.step(0.7)
		elif want != "wait":
			rod.step(3.0)
			rod.step(0.3)
			if want != "bite":
				rod.press()
				rod.press()
			if want == "fight":
				_capture_fight(rod, args)
			if want in ["haul", "land"]:
				rod.press()
				if rod.state == FishingRod.State.FIGHT:
					rod.fight.stamina = 0.0
					rod.fight.dist = FishFight.LAND
					rod.step(0.01)
				rod.step(FishingRod.HAUL_TIME * (1.0 if want == "land" else 0.5))


func _capture_fight(rod: FishingRod, args: Dictionary) -> void:
	while rod.state == FishingRod.State.STRIKE:
		rod.press()
	var f := rod.fight
	if f == null:
		push_error("--fish=fight : ce poisson ne se défend pas")
		return
	f.side = int(args.get("fish-side", "1"))
	f.turn_in = 99.0
	f.lean = int(args.get("fish-lean", str(-f.side)))
	f.dist = float(args.get("fish-dist", str(f.dist)))
	for i in 30:  # il gagne son côté
		rod.step(0.02)
		f.tension = float(args.get("fish-tension", "0.4"))
		f.red_t = 0.0


## Photographie la carte entière : la caméra parcourt la carte vue par vue, chaque vue est
## recopiée à sa place dans une grande image. Le héros est masqué (sa caméra reste active).
func _overview(frames: int) -> Image:
	for c in hero.get_children():
		if c is CanvasItem:
			c.visible = false
	hero.set_physics_process(false)
	clock.visible = false
	interaction.visible = false
	mini_map.visible = false
	var view := get_viewport().get_visible_rect().size
	var full := Vector2i(map.size_px())
	var out: Image = null
	var y := 0.0
	while true:
		var x := 0.0
		while true:
			var tl := Vector2(minf(x, full.x - view.x), minf(y, full.y - view.y)).max(Vector2.ZERO)
			hero.position = tl + view * 0.5
			camera.reset_smoothing()
			for i in frames:
				await get_tree().process_frame
			var shot := get_viewport().get_texture().get_image()
			if out == null:
				out = Image.create(full.x, full.y, false, shot.get_format())
			# La texture du viewport peut être agrandie (fenêtre 2×) : on la ramène à l'échelle 1.
			if shot.get_size() != Vector2i(view):
				shot.resize(int(view.x), int(view.y), Image.INTERPOLATE_NEAREST)
			out.blit_rect(shot, Rect2i(Vector2i.ZERO, Vector2i(view)), Vector2i(tl))
			if x + view.x >= full.x:
				break
			x += view.x
		if y + view.y >= full.y:
			break
		y += view.y
	return out
