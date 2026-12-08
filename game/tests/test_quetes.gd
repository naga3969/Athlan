# version 0.1.0
extends TestCase
## Quêtes (M3-6) : lecture des fichiers et erreurs, début, étapes, fin, faits posés ; suivre et
## masquer (Q26) ; repères précis, zone et PNJ (Q27) ; `[si lieu …]` et `~ quete` dans les
## dialogues ; sauvegarde ; la quête de démonstration jouée en jeu.

const SAMPLE := """
titre : Le chat perdu
genre : secondaire
lieu : Crest-Ogel
resume : La lavandière cherche son chat.
debut : [si chat_disparu]
debut : [si a 2 truite]
reussite : Le chat dort au soleil.

== chercher
texte : J'ai promis de chercher le chat.
repere : zone auberge 125,39 4
fin : [si chat_trouve] -> ramener

== ramener
texte : Je tiens le chat. Il griffe.
repere : auberge 125,39
fin : [si chat_rendu] -> reussie
fin : [si non chat_trouve] -> chercher
fin : [si chat_noye] -> ratee
"""

const OTHER := """
titre : Une lettre
genre : grande
lieu : Crest-Ogel
== porter
texte : J'ai une lettre à porter.
repere : pnj jardinier
fin : [si lettre_portee] -> reussie
"""

const ABERU := """
titre : Un pain
lieu : L'Aberu
== manger
texte : J'ai faim.
~ retiens a_faim
~ donne pain_seigle
fin : [si non a_faim] -> reussie
"""


func _q(text: String, id: String) -> Quest:
	var q := Quest.parse(text)
	q.id = id
	return q


func _fresh(list: Array[Quest]) -> void:
	Facts.clear()
	Waypoint.clear()
	Quests.use(list)
	Inventory.set_hero(Inventory.new())
	Quests.here_map = ""
	Quests.here_cell = Vector2i(-1, -1)


func _done() -> void:
	Facts.clear()
	Quests.reset_defs()
	Waypoint.clear()
	Inventory.set_hero(null)


func test_lecture_et_erreurs() -> void:
	var q := Quest.parse(SAMPLE)
	check(q.errors.is_empty(), "exemple valide (%s)" % ", ".join(q.errors))
	check_eq(q.title, "Le chat perdu", "titre")
	check_eq(q.place, "Crest-Ogel", "lieu")
	check_eq(q.starts.size(), 2, "deux façons de commencer")
	check_eq(q.first_stage, "chercher", "on commence à la première étape")
	check_eq(q.stages["chercher"]["marker"], {"kind": "zone", "map": "auberge", "cell": Vector2i(125, 39), "r": 4}, "repère en zone")
	check_eq(q.stages["ramener"]["ends"].size(), 3, "trois issues")
	var bad := Quest.parse("""genre : moyenne
texte : hors étape
== a
repere : nulle_part 1,2
fin : [si x] -> b
fin : -> a
== a
""")
	var all := "\n".join(bad.errors)
	for want in ["titre", "ligne 1 : genre « moyenne »", "ligne 2 : « texte » hors d'une étape",
			"ligne 4 : repère : carte « nulle_part »", "ligne 5 : étape « b » inconnue",
			"ligne 6 : « fin : [si …] -> etape »", "ligne 7 : étape « a » déjà définie", "sans « texte"]:
		check(all.contains(want), "erreur signalée : %s (%s)" % [want, all])
	# Les fichiers du jeu sont tous valides, et la démonstration existe.
	var n := 0
	for f in DirAccess.get_files_at("res://quetes"):
		if f.ends_with(".txt"):
			var qf := Quest.load_file("res://quetes/" + f)
			check(qf.errors.is_empty(), "%s : %s" % [f, ", ".join(qf.errors)])
			n += 1
	check(n >= 1 and FileAccess.file_exists("res://quetes/pommes.txt"), "au moins une quête (pommes.txt)")


func test_commence_avance_termine() -> void:
	_fresh([_q(SAMPLE, "chat")])
	Quests.update()
	check(not Quests.states.has("chat"), "rien ne la commence encore")
	Facts.remember("chat_disparu")
	Quests.update()
	check(Quests.running("chat"), "un fait la commence")
	check_eq(Quests.state("chat")["stage"], "chercher", "première étape")
	check(Facts.has("quete:chat") and Facts.has("quete:chat:chercher"), "faits de la quête posés")
	check_eq(Quests.tracked, "chat", "suivie d'office (aucune autre)")
	check_eq(Quests.pending.size(), 1, "une annonce : nouvelle quête")
	Quests.pending.clear()
	Facts.remember("chat_trouve")
	Quests.update()
	check_eq(Quests.state("chat")["stage"], "ramener", "étape suivante")
	check_eq(Quests.pending[0]["kind"], "stage", "annonce de l'étape")
	Facts.forget("chat_trouve")
	Quests.update()
	check_eq(Quests.state("chat")["stage"], "chercher", "le chat s'est échappé : retour en arrière")
	Facts.remember("chat_trouve")
	Facts.remember("chat_rendu")
	Quests.update()
	check_eq(Quests.state("chat")["status"], "reussie", "deux étapes d'un coup : réussie")
	check(Facts.has("quete:chat:reussie") and Facts.has("quete:chat:ramener"), "faits de fin et des étapes gardés")
	check_eq(Quests.tracked, "", "plus rien à suivre")
	check_eq(Quests.state("chat")["history"], ["chercher", "ramener", "chercher", "ramener"], "le carnet garde chaque page")
	# Une étape déjà vraie est sautée dès le début ; un sac qui contient l'objet commence aussi.
	_fresh([_q(SAMPLE, "chat")])
	Facts.remember("chat_trouve")
	Inventory.hero().add("pain_seigle", 1)
	check(not Quests.states.has("chat"), "le pain ne commence rien")
	Quests.start("chat")
	check_eq(Quests.state("chat")["stage"], "ramener", "chat déjà trouvé : l'étape « chercher » est sautée")
	check(not Quests.start("chat"), "déjà commencée : rien")
	# Actions d'entrée dans une étape.
	_fresh([_q(ABERU, "pain")])
	Quests.start("pain")
	check(Facts.has("a_faim") and Inventory.hero().has("pain_seigle"), "en entrant : un fait, un objet")
	Facts.forget("a_faim")
	Quests.update()
	check_eq(Quests.state("pain")["status"], "reussie", "réussie")
	_done()


func test_suivre_masquer_et_reperes() -> void:
	_fresh([_q(SAMPLE, "chat"), _q(OTHER, "lettre"), _q(ABERU, "pain")])
	Quests.start("chat")
	Quests.start("lettre")
	Quests.start("pain")
	check_eq(Quests.tracked, "chat", "la première commencée reste suivie")
	# Q26 : rangées par lieu, puis par importance.
	check_eq(Quests.listed("en_cours"), ["lettre", "chat", "pain"] as Array[String], "Crest-Ogel (grande, secondaire), puis L'Aberu")
	Quests.sync_waypoint()
	check_eq([Waypoint.map_id, Waypoint.cell, Waypoint.radius], ["auberge", Vector2i(125, 39), 4], "Q27 : repère en zone")
	check_eq(Waypoint.label, "Le chat perdu", "le titre sous la grande carte")
	Quests.set_hidden("chat", true)
	check_eq(Quests.listed("masquees"), ["chat"] as Array[String], "masquée")
	check(not Quests.listed("en_cours").has("chat"), "plus dans « En cours »")
	check_eq(Quests.tracked, "pain", "la dernière commencée est suivie à sa place")
	Quests.sync_waypoint()
	check(not Waypoint.active(), "pas de repère pour cette quête-là")
	Quests.track("lettre")
	Townsfolk.place("gardener", "auberge", Vector2i(131, 41))
	Quests.sync_waypoint()
	check_eq([Waypoint.map_id, Waypoint.cell, Waypoint.radius], ["auberge", Vector2i(131, 41), 0], "repère sur le PNJ")
	Townsfolk.place("gardener", "auberge", Vector2i(138, 27))
	Quests.sync_waypoint()
	check_eq(Waypoint.cell, Vector2i(138, 27), "le repère suit le PNJ")
	Quests.track("chat")
	check(not Quests.state("chat")["hidden"], "suivre une quête masquée la remontre")
	# Un repère qui ne vient pas d'une quête n'est pas effacé.
	Quests.clear()
	Waypoint.set_target("auberge", Vector2i(1, 1))
	Quests.sync_waypoint()
	check(Waypoint.active(), "repère des captures gardé")
	Townsfolk.clear()
	_done()


func test_lieu_et_dialogues() -> void:
	_fresh([_q(SAMPLE, "chat")])
	var pc := Dialogue.parse_conds("[si lieu auberge 93,29 3] [si non lieu auberge 10,10] [si quete:chat:ramener] reste")
	check(pc["errors"].is_empty(), "conditions lues")
	check_eq(str(pc["rest"]), "reste", "le texte sans les conditions")
	check_eq(pc["conds"].size(), 3, "trois conditions")
	var lieu := [pc["conds"][0]]
	Quests.here_map = "auberge"
	Quests.here_cell = Vector2i(95, 31)
	check(Dialogue.holds(lieu, Inventory.hero()), "à moins de 3 cases")
	Quests.here_cell = Vector2i(96, 31)
	check(not Dialogue.holds(lieu, Inventory.hero()), "trop loin")
	Quests.here_map = "auberge_salle"
	Quests.here_cell = Vector2i(93, 29)
	check(not Dialogue.holds(lieu, Inventory.hero()), "autre carte")
	check(not Dialogue.parse_conds("[si lieu auberge 93 29]")["errors"].is_empty(), "condition mal écrite signalée")
	# Un dialogue commence une quête et lit ses faits.
	Quests.use([_q(SAMPLE, "chat")])
	var d := Dialogue.parse("""== debut
[si quete:chat:chercher] Lavandière : Alors, mon chat ?
~ quete chat
Lavandière : Merci de le chercher.
""")
	check(d.errors.is_empty(), "dialogue valide (%s)" % ", ".join(d.errors))
	d.start()
	check_eq(d.step()["text"], "Merci de le chercher.", "pas encore commencée")
	check(Quests.running("chat"), "« ~ quete » l'a commencée")
	d.start()
	check_eq(d.step()["text"], Dialogue.typo("Alors, mon chat ?"), "le dialogue lit l'étape")
	check(not Dialogue.parse("== a\n~ quete inconnue\n").errors.is_empty(), "quête inconnue signalée")
	_done()


func test_sauvegarde_des_quetes() -> void:
	_fresh([_q(SAMPLE, "chat"), _q(OTHER, "lettre")])
	Quests.start("chat")
	Quests.start("lettre")
	Facts.remember("chat_trouve")
	Quests.update()
	Quests.set_hidden("lettre", true)
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Quests.to_dict()))
	Quests.clear()
	check(Quests.states.is_empty(), "oublié")
	Quests.from_dict(saved)
	check_eq(Quests.state("chat")["stage"], "ramener", "étape relue")
	check_eq(Quests.state("chat")["history"], ["chercher", "ramener"], "carnet relu")
	check(Quests.state("lettre")["hidden"], "masquée relue")
	check_eq(Quests.tracked, "chat", "quête suivie relue")
	# Une quête disparue est oubliée ; une étape disparue ramène au début.
	saved["states"]["fantome"] = {"stage": "x", "status": "en_cours"}
	saved["states"]["chat"]["stage"] = "disparue"
	Quests.from_dict(saved)
	check(not Quests.states.has("fantome"), "quête disparue oubliée")
	check_eq(Quests.state("chat")["stage"], "chercher", "étape disparue : la première")
	# Une sauvegarde d'avant les quêtes se charge sans quête.
	Quests.from_dict({})
	check(Quests.states.is_empty(), "sans « quests » : aucune quête")
	_done()


func test_la_quete_des_pommes_en_jeu() -> void:
	Facts.clear()
	Quests.reset_defs()
	Waypoint.clear()
	Inventory.set_hero(null)
	var main: Node2D = preload("res://scenes/main.tscn").instantiate()
	main.map_override = MapData.load_file("res://maps/auberge.txt")
	add_child(main)
	await frames(2)
	var j: QuestJournal = main.journal
	Quests.clear()  # le héros apparaît peut-être près de la cour : on repart de zéro
	Facts.clear()
	main.hero.position = main.map.cell_to_feet(Vector2i(80, 30))
	j.tend()
	check(not Quests.states.has("pommes"), "loin de la cour : rien")
	main.hero.position = main.map.cell_to_feet(Vector2i(92, 30))
	j.tend()
	check(Quests.running("pommes"), "près des pommes : la quête commence")
	check_eq(Quests.tracked, "pommes", "suivie")
	var notice: ExchangeNotice = main.interaction.notice
	check(notice.lines.any(func(l: Dictionary) -> bool: return l["change"].get("head", "") == "Nouvelle quête"), "notification « Nouvelle quête »")
	check(not Waypoint.active(), "première étape : pas de repère, les pommes sont sous les yeux (Q27)")
	# Ramasser les pommes.
	var apples: GroundItem = null
	for n in main.world.get_children():
		if n is GroundItem and n.pile["id"] == "pomme":
			apples = n
	check(apples != null, "les pommes sont au sol")
	if apples:
		apples.on_activate()
	j.tend()
	check_eq(Quests.state("pommes")["stage"], "rapporter", "pommes ramassées : étape suivante")
	check_eq([Waypoint.map_id, Waypoint.cell, Waypoint.radius], ["auberge", Vector2i(132, 40), 5], "zone du potager")
	# Le journal.
	j.open()
	check(j.is_open and main.hero.frozen and main.day_night.paused, "journal : héros figé, temps arrêté")
	check_eq(j.selected_id(), "pommes", "ouvert sur la quête suivie")
	check_eq(j.rows[0], {"head": "L'Aberu"}, "rangé par lieu")
	check(not j.can_track() and j.hide_verb() == "Masquer", "déjà suivie ; on peut la masquer")
	j.do_hide()
	check(Quests.state("pommes")["hidden"] and Quests.tracked.is_empty(), "masquée : plus suivie")
	j.set_tab(1)
	check_eq(j.selected_id(), "pommes", "onglet « Masquées »")
	j.do_track()
	check(Quests.tracked == "pommes" and not Quests.state("pommes")["hidden"], "Suivre la remontre")
	j.close()
	check(not main.hero.frozen and not main.day_night.paused, "refermé : tout repart")
	# Le jardinier reprend ses pommes.
	var d := Dialogue.load_file("res://dialogues/jardinier.txt")
	check(d.errors.is_empty(), "dialogue du jardinier valide (%s)" % ", ".join(d.errors))
	Facts.remember("a_parle_jardinier")
	d.start()
	var st := d.step()
	while st["kind"] == "line":
		st = d.step()
	check(st["kind"] == "choices" and str(st["options"][0]).begins_with("J'ai trouvé deux pommes"), "le jardinier propose de rendre les pommes")
	var purse: int = Inventory.hero().purse
	d.choose(0)
	while d.step()["kind"] == "line":
		pass
	check(Facts.has("pommes_rendues") and Inventory.hero().purse > purse, "pommes rendues, un denier reçu")
	j.tend()
	check_eq(Quests.state("pommes")["status"], "reussie", "quête réussie")
	check(not Waypoint.active(), "plus de repère")
	main.queue_free()
	await frames(1)
	_done()
