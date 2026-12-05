# version 0.1.0
extends TestCase
## Dialogues (M2-3) : lecteur du format (D-031, D-034), faits retenus, conditions,
## fichiers du jeu valides, conversation en jeu (texte qui s'écrit, réponses au clavier et à la souris).

const MAIN := preload("res://scenes/main.tscn")
const MINI := """
[terrain]
::::::::::::
::::::::::::
::::::::::::
::::::::::::
::::::::::::
::::::::::::
[objets]
............
............
..N@........
............
............
............
"""

const SAMPLE := """
# commentaire
== debut
[si deja_vu] -> retour
~ retiens deja_vu
Aubergiste : Bienvenue !
(Il essuie un verre.)
-> menu

== retour
Aubergiste : Te revoilà.
-> menu

== menu
* Une soupe. [si non soupe] -> soupe
* Encore ! [si soupe] -> fin
* Rien. -> fin

== soupe
~ retiens soupe
Aubergiste : Voilà : chaude.
-> menu
"""


func _key(code: int) -> InputEventKey:
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = true
	return ev


func _action(a: String) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = a
	ev.pressed = true
	return ev


func test_lecture_du_format() -> void:
	Facts.clear()
	var d := Dialogue.parse(SAMPLE)
	check(d.errors.is_empty(), "le fichier d'exemple est valide (%s)" % ", ".join(d.errors))
	check_eq(d.entry_node(), "debut", "on commence à « debut »")
	d.start()
	var st := d.step()
	check_eq(st.get("kind"), "line", "une réplique d'abord")
	check_eq(st.get("speaker"), "Aubergiste", "le nom est lu avant « : »")
	check_eq(st.get("text"), "Bienvenue !", "espace insécable mise avant « ! »")
	st = d.step()
	check_eq(st.get("speaker"), "", "une ligne entre parenthèses est une description")
	check_eq(st.get("text"), "Il essuie un verre.", "sans ses parenthèses")
	st = d.step()
	check_eq(st.get("kind"), "choices", "puis une question")
	check_eq(st.get("options"), ["Une soupe.", "Rien."], "la réponse soumise à « [si soupe] » est cachée")
	st = d.choose(0)
	check_eq(st.get("text"), "Voilà : chaude.", "le choix mène au passage « soupe »")
	check(Facts.has("soupe"), "« ~ retiens » retient le fait")
	st = d.step()
	check_eq(st.get("options"), ["Encore !", "Rien."], "après la soupe, la question change")
	st = d.choose(1)
	check_eq(st.get("kind"), "end", "« -> fin » termine")
	check(not d.is_running(), "la conversation est finie")


func test_embranchement_et_faits() -> void:
	Facts.clear()
	var d := Dialogue.parse(SAMPLE)
	d.start()
	d.step()
	check(Facts.has("deja_vu"), "le premier passage retient « deja_vu »")
	d.start()
	check_eq(d.step().get("text"), "Te revoilà.", "la deuxième fois, la condition mène à « retour »")
	Facts.forget("deja_vu")
	var d2 := Dialogue.parse("== a\n~ oublie x\n[si x] A : oui\n[si non x] A : non\n")
	Facts.remember("x")
	d2.start()
	check_eq(d2.step().get("text"), "non", "« ~ oublie » efface le fait, « [si non …] » le voit")
	check_eq(d2.step().get("kind"), "end", "un passage qui s'achève termine la conversation")
	Facts.remember("b")
	Facts.remember("a")
	check_eq(Facts.all(), PackedStringArray(["a", "b"]), "Facts.all() rend les faits retenus, triés")


func test_erreurs_signalees() -> void:
	var d := Dialogue.parse("A : avant tout nœud\n== a\n* sans cible\n* Oui -> nulle_part\n~ retiens\n")
	var all := "\n".join(d.errors)
	check(all.contains("ligne 1"), "texte avant le premier nœud signalé (%s)" % all)
	check(all.contains("ligne 3"), "choix sans « -> » signalé")
	check(all.contains("nulle_part"), "nœud inconnu signalé")
	check(all.contains("ligne 5"), "« ~ retiens » sans fait signalé")
	var trop := Dialogue.parse("== a\n* 1 -> fin\n* 2 -> fin\n* 3 -> fin\n* 4 [si x] -> fin\n* 5 [si non x] -> fin\n* 6 [si y] -> fin\n")
	check(" ".join(trop.errors).contains("plus de 4"), "plus de 4 réponses visibles ensemble : signalé")
	var ok := Dialogue.parse("== a\n* 1 -> fin\n* 2 -> fin\n* 3 -> fin\n* 4 [si x] -> fin\n* 5 [si non x] -> fin\n")
	check(ok.errors.is_empty(), "deux réponses qui s'excluent comptent pour une")
	var boucle := Dialogue.parse("== a\n-> a\n")
	boucle.start()
	check_eq(boucle.step().get("kind"), "end", "une boucle sans réplique ne bloque pas le jeu")


func test_fichiers_du_jeu_valides() -> void:
	var files := DirAccess.get_files_at("res://dialogues")
	var n := 0
	var font := UiStyle.font()
	for f in files:
		if not f.ends_with(".txt"):
			continue
		n += 1
		var d := Dialogue.load_file("res://dialogues/" + f)
		check(d.errors.is_empty(), "%s est valide (%s)" % [f, ", ".join(d.errors)])
		for node: String in d.nodes:
			for e: Dictionary in d.nodes[node]:
				for ch in str(e.get("text", "")) + str(e.get("speaker", "")):
					check(font.has_char(ch.unicode_at(0)),
						"%s, ligne %d : la police a le caractère « %s »" % [f, e["line"], ch])
	check(n >= 1, "au moins un dialogue dans game/dialogues/")
	var inn: Dictionary = AssetsDB.character("innkeeper").get("interact", {})
	check_eq(inn.get("dialogue"), "aubergiste", "l'aubergiste joue son dialogue")
	check(FileAccess.file_exists("res://dialogues/aubergiste.txt"), "le fichier existe")


func test_conversation_en_jeu() -> void:
	Facts.clear()
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(MINI)
	add_child(main)
	await frames(3)
	var hero: Hero = main.hero
	var it: Interaction = main.interaction
	hero.sprite.direction = "left"
	await frames(2)
	var npc: Npc = it.target as Npc
	check(npc != null, "l'aubergiste est la cible")
	var e := _action("interact")
	it._unhandled_input(e)
	check(it.dialogue != null, "E ouvre une conversation")
	check_eq(it.box.speaker, "Aubergiste", "nom en tête")
	check(it.box.lines[0].begins_with("Bienvenue"), "première réplique")
	check(it.box.typing and int(it.box.shown) < 10, "le texte s'écrit")
	check(main.day_night.paused, "le temps s'arrête")
	check_eq(npc.sprite.direction, "right", "l'aubergiste regarde le héros")
	await frames(10)
	check(it.box.shown > 0.0, "les lettres apparaissent peu à peu")
	it._unhandled_input(e)
	check(not it.box.typing, "E écrit tout le texte d'un coup")
	check_eq(it.box.choices.size(), 4, "quatre réponses sous la réplique")
	check(Facts.has("a_parle_aubergiste"), "le fait « a parlé à l'aubergiste » est retenu")
	# Bas puis E : deuxième réponse (« Que veut dire Aberu ? »).
	it._unhandled_input(_action("move_down"))
	check_eq(it.box.selected, 1, "bas descend d'une réponse")
	it._unhandled_input(_action("move_up"))
	it._unhandled_input(_action("move_up"))
	check_eq(it.box.selected, 3, "haut depuis la première revient à la dernière")
	it._unhandled_input(_action("move_down"))
	it._unhandled_input(_action("move_down"))
	it._unhandled_input(e)
	check(it.box.lines[0].begins_with("C'est l'abreuvoir"), "la réponse mène à son passage")
	check(Facts.has("sait_nom_aberu"), "le fait est retenu")
	it._unhandled_input(e)
	it._unhandled_input(e)
	check(it.box.lines[0].begins_with("Les muletiers"), "E passe à la réplique suivante")
	it._unhandled_input(e)
	check_eq(it.box.choices.size(), 3, "la question revient, sans la réponse déjà donnée")
	# Survol puis clic sur la dernière réponse (« Rien, merci »).
	var r: Rect2 = it.box._choice_rects[2]
	var at := it.box.position + r.get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = at
	it._unhandled_input(motion)
	check_eq(it.box.selected, 2, "le survol de la souris retient la réponse")
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = at
	it._unhandled_input(click)
	check(it.box.lines[0].begins_with("Que la route"), "le clic choisit la réponse")
	it._unhandled_input(e)
	it._unhandled_input(e)
	check(it.showing == null and not it.box.visible, "la conversation se termine")
	check(not main.day_night.paused and not hero.frozen, "le temps et le héros repartent")
	# Deuxième fois : l'aubergiste se souvient.
	await frames(2)
	it._unhandled_input(e)
	check(it.box.lines[0].begins_with("Te revoilà"), "la deuxième fois, il se souvient du héros")
	it._unhandled_input(e)
	check_eq(it.box.choices.size(), 3, "soupe, nouvelles, au revoir")
	it._unhandled_input(_key(KEY_2))
	check(it.box.lines[0].begins_with("Les muletiers qui"), "le chiffre 2 choisit la deuxième réponse")
	it._unhandled_input(_action("ui_cancel"))
	check(it.showing == null, "Échap coupe court")
	main.queue_free()
