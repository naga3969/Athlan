# version 0.1.1
extends TestCase
## Les grands livres (M4-11a, docs/mecaniques/grands-livres.md, D-082) : une ligne s'apprend une fois
## et se sauvegarde ; une ancienne sauvegarde garde ce que l'herbier et le grimoire montraient ;
## toute ligne comptée peut s'apprendre ; la concentration, à peu près puis exacte ; l'écran (L).

const MAIN := preload("res://scenes/main.tscn")
const MINI := """
[terrain]
::::::::::::
::::::::::::
::::::::::::
::::::::::::
[objets]
............
............
...@........
............
[plantes]
3,1 : muguet
9,1 : belladone
[reperes]
La mare : 1,1
Le bois : 11,1
"""
const ROOT := "flore/belladone/racine"


func _reset() -> void:
	Facts.clear()
	WorldItems.clear()
	Plants.clear()
	Botany.reset()
	Alchemy.reset()
	Body.reset()
	Botany.forced_roll = 100
	Inventory.reset_hero()


func _monde() -> Node2D:
	var m := MapData.parse(MINI)
	m.id = "test_livres"
	var main: Node2D = MAIN.instantiate()
	main.map_override = m
	add_child(main)
	return main


func _root() -> String:
	return ItemState.make("belladone_racine", 50, ItemState.FRESH)


func _body(sp: String) -> String:
	return "\n".join(FloraBook.new().content(sp)["body"].map(func(l: Array) -> String: return str(l[1])))


func test_une_ligne_s_apprend_une_fois() -> void:
	_reset()
	check_eq(Books.state_of(ROOT), 0, "au départ, rien de la belladone")
	check_eq(Books.state_of("flore/arnica/fleur"), Books.EXACT, "l'arnica du paquetage a été cueillie en route")
	check(Books.learn("x/y", Books.ABOUT, "geste"), "à peu près")
	check(not Books.learn("x/y", Books.ABOUT, "geste"), "une seule fois")
	check(Books.learn("x/y", Books.EXACT, "analyse"), "puis exactement")
	check(not Books.learn("x/y", Books.ABOUT, "geste"), "une ligne ne redescend pas")
	check_eq(Books.how("x/y"), "analyse", "comment on l'a apprise")
	var d = JSON.parse_string(JSON.stringify(Books.to_dict()))
	Books.reset()
	check_eq(Books.state_of("x/y"), 0, "tout oublié")
	Books.from_dict(d)
	check_eq(Books.state_of("x/y"), Books.EXACT, "relu")
	check_eq(Books.how("x/y"), "analyse", "relu, avec la façon")
	_reset()


func test_les_trois_etats_d_une_page() -> void:
	_reset()
	var book := FloraBook.new()
	check_eq(book.pages().map(func(p): return p["id"]), ["arnica", "millepertuis"], "les plantes du paquetage")
	check_eq(book.count_text(), "2 pages ouvertes sur %d" % PlantDB.ids().size(), "le compte")
	var main := _monde()
	main.hero.sprite.direction = "up"
	await frames(3)
	check(book.pages().any(func(p): return p["id"] == "muguet" and p["state"] == Book.SEEN), "le muguet devant moi : page aperçue")
	check(not book.pages().any(func(p): return p["id"] == "belladone"), "la belladone, plus loin : page ignorée")
	check_eq(FloraBook.page_title("muguet"), "Clochettes blanches ?", "titre provisoire")
	check(not _body("muguet").contains("Sous les sapins"), "pas de notes tant qu'on ne l'a pas reconnue")
	for n in main.world.get_children():
		if n is Plant and n.species_id == "muguet":
			check_eq(n.harvest("fleur"), "", "je cueille ses fleurs")
	check(_body("muguet").contains("Fleurs : ? · ?"), "la partie prise s'écrit, ses composants non")
	check(not _body("muguet").contains("Feuilles"), "une partie jamais prise ne se montre pas encore")
	check(FloraBook.new().content("muguet")["facts"].has("Cueillie près de : La mare"), "le lieu : le repère le plus proche")
	Botany.learn("muguet")
	check_eq(FloraBook.page_title("muguet"), "Muguet", "reconnu : page ouverte")
	check(_body("muguet").contains("Feuilles : ?") and _body("muguet").contains("Sous les sapins"), "ses autres parties et les notes")
	main.queue_free()
	await frames(2)
	_reset()


func test_a_peu_pres_puis_exact() -> void:
	_reset()
	var inv := Inventory.hero()
	inv.add(_root(), 6)
	Alchemy.learn("varbulle", "maitre")
	AlchemyKit.perform(inv, AlchemyKit.POUND, _root())
	check_eq(Books.state_of(ROOT + "/varbulle"), 0, "plante pas reconnue : rien ne s'écrit")
	Botany.learn("belladone")
	Books.learn(ROOT)
	check_eq(Alchemy.describe(_root()), "? · ?", "la Varbulle connue ailleurs ne se devine pas ici")
	check_eq(Alchemy.describe("extrait#varbulle=10+phillipenne=3", AlchemyKit.out_node(AlchemyKit.POUND, _root())), "? · ?",
		"et l'aperçu du geste n'en dit pas plus")
	var res := AlchemyKit.perform(inv, AlchemyKit.POUND, _root())
	check_eq(res["noted"], ["varbulle"], "en la pilant, je l'y retrouve")
	var paste := str(res["out"][0]["key"])
	check_eq(Alchemy.describe(_root()), "Varbulle, beaucoup · ?", "à peu près")
	check_eq(Alchemy.describe(paste), "Varbulle, beaucoup · ?", "dans l'extrait aussi")
	check(_body("belladone").contains("Racine (houlette) : Varbulle, beaucoup · ?"), "au livre : %s" % _body("belladone"))
	Botany.forced_roll = 1
	res = AlchemyKit.perform(inv, AlchemyKit.ANALYZE, _root(), "", 1, true)
	check_eq(res["learnt"], "varbulle", "l'analyse mesure le plus concentré, même connu")
	check_eq(Alchemy.describe(_root()), "Varbulle Ȼ 1 · ?", "exactement")
	check_eq(Alchemy.describe(paste), "Varbulle Ȼ 1 · ?", "et l'extrait qui en vient")
	res = AlchemyKit.perform(inv, AlchemyKit.ANALYZE, _root(), "", 1, true)
	check_eq(res["learnt"], "phillipenne", "puis la Phillipenne")
	check(_body("belladone").contains("Varbulle Ȼ 1 · Phillipenne Ȼ 0,25"), "au livre, la concentration du grand livre")
	check(not AlchemyKit.preview(AlchemyKit.ANALYZE, _root())["ok"], "tout est mesuré")
	check_eq(Alchemy.describe(Alchemy.make_prep("potion", {"varbulle": 25})), "Varbulle, énormément", "venue d'ailleurs : à peu près")
	check_eq([1, 3, 7, 9, 19, 20].map(Alchemy.about), ["une trace", "un peu", "pas mal", "beaucoup", "beaucoup", "énormément"], "les mots")
	_reset()


## Sinon la barre (M4-11c) mentirait : on apprend tout par les seuls gestes du jeu.
func test_toute_ligne_comptee_peut_s_apprendre() -> void:
	_reset()
	var book := FloraBook.new()
	var inv := Inventory.hero()
	for page: Dictionary in book.all_pages():
		var sp: String = page["id"]
		check(not FloraBook.places_of(sp).is_empty(), "%s pousse quelque part de nommé" % sp)
		Botany.learn(sp)
		for p: Dictionary in PlantDB.species(sp)["parts"]:
			for place: String in FloraBook.places_of(sp):
				FloraBook.note_harvest(sp, p["part"], place)
			var key := ItemState.make(p["item"], 50, ItemState.FRESH)
			Botany.forced_roll = 1
			for k in FloraBook.raw_components(p["item"]).size():
				inv.add(key, 1)
				AlchemyKit.perform(inv, AlchemyKit.ANALYZE, key, "", 1, true)
		var lines := book.lines(sp)
		check(lines.size() >= 5, "%s : %d lignes" % [sp, lines.size()])
		for l: Dictionary in lines:
			check_eq(l["state"], Books.EXACT, "%s s'apprend" % l["id"])
	_reset()


func test_une_sauvegarde_d_avant_les_livres() -> void:
	_reset()
	var main := _monde()
	await frames(3)
	Botany.learn("belladone")
	Botany.note_harvest("bruyere")
	Alchemy.learn("varbulle", "geste")
	Books.learn(ROOT + "/varbulle", Books.EXACT, "analyse")
	var back: Dictionary = JSON.parse_string(JSON.stringify(SaveGame.capture(main)))
	SaveGame.restore_state(back)
	check_eq(Books.state_of(ROOT + "/varbulle"), Books.EXACT, "les lignes se sauvegardent avec la partie")
	back.erase("books")
	SaveGame.restore_state(back)
	check_eq(Books.state_of(ROOT), Books.EXACT, "l'herbier montrait ses parties : elles restent")
	check_eq(Books.state_of(ROOT + "/varbulle"), Books.ABOUT, "le grimoire montrait la source : elle revient à peu près")
	check_eq(Books.state_of(ROOT + "/phillipenne"), 0, "la Phillipenne, inconnue, ne s'invente pas")
	check_eq(Books.state_of("flore/bruyere/vue"), Books.EXACT, "la bruyère cueillie sans être reconnue : aperçue")
	main.queue_free()
	await frames(2)
	_reset()


func test_l_ecran() -> void:
	_reset()
	var main := _monde()
	main.hero.sprite.direction = "up"
	await frames(3)
	var s: BooksScreen = main.books_screen
	var ev := InputEventAction.new()
	ev.action = "books"
	ev.pressed = true
	main.journal.open()
	s._input(ev)
	check(not s.is_open, "pas par-dessus le carnet")
	main.journal.close()
	s._input(ev)
	check(s.is_open and main.hero.frozen and main.day_night.paused, "L ouvre les livres, le temps s'arrête")
	check(not main.journal._may_open() and not main.mini_map._may_open(), "ni carnet ni carte par-dessus")
	check_eq(s.rows[0], {"head": "Flore"}, "un titre de chapitre d'abord")
	check_eq(s.selected_page(), "arnica", "rangées par nom : l'arnica")
	s.move_selection(1)
	check_eq(s.selected_page(), "muguet", "le muguet aperçu (clochettes blanches)")
	s.move_selection(-1)
	s.move_selection(-1)
	check_eq(s.selected_page(), "arnica", "on ne s'arrête pas sur le titre")
	Botany.learn("forelle")
	s._fill_rows()
	check(s.select_page("forelle"), "la forelle a sa page")
	check(s.rows.has({"head": "Champignons"}), "sous les champignons")
	await idle_frames(2)
	s._input(ev)
	check(not s.is_open and not main.hero.frozen, "L les ferme")
	check(not QuestJournal.TABS.has("herbier"), "l'herbier a quitté le carnet")
	main.queue_free()
	await frames(2)
	_reset()
