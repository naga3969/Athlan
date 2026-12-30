# version 0.10.0
class_name Interaction
extends CanvasLayer
## Interagir (M2-2, MECANIQUES § Interagir) : choisit la cible du héros, affiche l'invite
## « E Verbe » au-dessus d'elle et, sur E ou clic gauche, montre son texte dans une boîte.
##
## Cible = l'objet ou le PNJ interactif (groupe « interactable ») dont l'emprise au sol est la
## plus proche du héros, devant lui, à moins d'une case et demie (REACH). Un nœud interactif
## expose : `interact` (Dictionary : verb, text, name facultatif), `reach_rect()` (emprise au
## sol, coordonnées du monde), `prompt_anchor()` (haut de l'objet) et `sprite_rect()` (image,
## pour le clic). Calque à part : la nuit n'assombrit pas l'interface (DA § Interface).
## Pendant que la boîte est ouverte, le héros ne bouge plus et le temps est suspendu.
##
## Dialogues (M2-3) : si l'entrée `interact` porte `dialogue` (nom d'un fichier de
## `res://dialogues/`), E ouvre une conversation (Dialogue) au lieu d'un simple texte.
## E, Entrée ou clic : écrire tout le texte, puis continuer ou valider la réponse retenue ;
## haut / bas (ou ZQSD), chiffres 1 à 4 ou souris pour choisir ; Échap pour couper court.
##
## Une cible qui a `on_activate()` (coffre, M2-4) est prévenue avant l'affichage : elle peut
## changer d'état (s'ouvrir) et de verbe. Une cible dont l'entrée `interact` porte `silent`
## (porte, M2-5) n'ouvre pas de boîte : l'activation suffit. Une cible qui disparaît en étant
## activée (objet au sol ramassé, M3-3) n'ouvre rien non plus.
##
## Contenants (M3-3) : une cible dont l'entrée `interact` porte `container` (coffre) n'ouvre pas
## de boîte mais émet `container_requested` : la scène principale ouvre la fenêtre du coffre.
## `danger` (ce qui appartient à quelqu'un) met le verbe de l'invite en rouge. Tant que le héros
## est figé (inventaire, coffre), l'invite est cachée.
##
## Choix sans dialogue (M4-1, cueillir une plante) : une entrée `interact` qui porte `choices`
## (liste de libellés) les montre sous son texte ; la réponse retenue est passée à la cible
## (`on_choose(i)`), qui rend le texte à montrer ensuite, ou "" pour fermer la boîte.
##
## Table d'alchimiste (M4-5d) : une entrée `interact` qui porte `alchemy` n'ouvre pas de boîte mais
## émet `alchemy_requested` : la scène principale ouvre la fenêtre de la table.

signal opened(target: Node2D)
signal closed
## Une cible contenant (coffre) a été activée (M3-3).
signal container_requested(target: Node2D)
## Une table d'alchimiste a été activée (M4-5d).
signal alchemy_requested(target: Node2D)

const DIALOGUE_DIR := "res://dialogues/"

## Portée : une case et demie (16 px la case).
const REACH := 24.0
## En deçà, la cible est « au contact » et compte même si elle n'est pas devant.
const TOUCH := 3.0
## Cosinus de l'angle maximal entre le regard du héros et la cible (≈ 60°).
const FRONT_DOT := 0.5

var hero: Hero
var day_night: DayNight
var target: Node2D
## Cible dont le texte est affiché (null = boîte fermée).
var showing: Node2D
var prompt: InteractPrompt
var box: TextBox
## « + Pain de seigle » quand un dialogue donne ou prend (M3-4).
var notice: ExchangeNotice
## Conversation en cours (null = simple texte d'examen).
var dialogue: Dialogue
## Étape déjà lue mais pas encore montrée (la réplique suivante, après celle à l'écran).
var _pending: Dictionary = {}


func setup(p_hero: Hero, dn: DayNight) -> void:
	hero = p_hero
	day_night = dn


func _ready() -> void:
	name = "Interaction"
	layer = 6
	prompt = InteractPrompt.new()
	add_child(prompt)
	box = TextBox.new()
	add_child(box)
	box.visible = false
	notice = ExchangeNotice.new()
	add_child(notice)


## Choix de la cible parmi des candidats : `from` = centre de l'emprise du héros, `facing` = son
## regard (vecteur unitaire). Renvoie null si rien n'est à portée devant lui.
static func pick(from: Vector2, facing: Vector2, candidates: Array) -> Node2D:
	var best: Node2D = null
	var best_d := INF
	for c: Node2D in candidates:
		var d := reach_distance(from, c.reach_rect())
		if d > REACH or d >= best_d:
			continue
		if d > TOUCH:
			var p := closest_point(c.reach_rect(), from)
			if (p - from).normalized().dot(facing) < FRONT_DOT:
				continue
		best = c
		best_d = d
	return best


static func closest_point(r: Rect2, p: Vector2) -> Vector2:
	return Vector2(clampf(p.x, r.position.x, r.end.x), clampf(p.y, r.position.y, r.end.y))


static func reach_distance(from: Vector2, r: Rect2) -> float:
	return from.distance_to(closest_point(r, from))


func candidates() -> Array:
	var out: Array = []
	for n in get_tree().get_nodes_in_group("interactable"):
		if n is Node2D and n.is_inside_tree() and not n.interact.is_empty():
			out.append(n)
	return out


func _physics_process(_delta: float) -> void:
	if hero == null:
		return
	target = null if showing else pick(hero.reach_center(), hero.facing(), candidates())
	if target != null and target.has_method("refresh_owner"):
		target.refresh_owner()  # M3-8 : une permission a pu tomber depuis
	if target != null and target.has_method("note_seen"):
		target.note_seen()  # M4-11a : la plante a sa page au grand livre
	_refresh_prompt()


func _process(_delta: float) -> void:
	_refresh_prompt()


func _refresh_prompt() -> void:
	if target != null and (not is_instance_valid(target) or target.is_queued_for_deletion()):
		target = null
	if target == null or showing != null or hero.frozen:
		prompt.visible = false
		return
	var screen: Vector2 = get_viewport().get_canvas_transform() * target.prompt_anchor()
	prompt.show_for(str(target.interact.get("verb", "")), screen, get_viewport().get_visible_rect().size,
		target.interact.get("danger", false))


## Ouvre la boîte de la cible (ou d'un nœud donné) ; si elle est déjà ouverte, fait avancer.
func activate(node: Node2D = null) -> void:
	if showing != null:
		advance()
		return
	var t := node if node != null else target
	if t == null:
		return
	var d: Dictionary = t.interact
	if t.has_method("on_activate"):
		t.on_activate()
	if t.is_queued_for_deletion():
		target = null
		return
	if d.get("container", false):
		container_requested.emit(t)
		return
	if d.get("alchemy", false):
		alchemy_requested.emit(t)
		return
	if d.get("silent", false):
		return
	dialogue = null
	if d.has("dialogue"):
		dialogue = Dialogue.load_file(DIALOGUE_DIR + str(d["dialogue"]) + ".txt")
		for e in dialogue.errors:
			push_error("Dialogue %s : %s" % [dialogue.path, e])
		dialogue.exchanged.connect(notice.push)
		dialogue.start()
	showing = t
	hero.frozen = true
	hero.face_towards(closest_point(t.reach_rect(), hero.reach_center()))
	if t.has_method("face_towards"):
		t.face_towards(hero.global_position)
	if day_night:
		day_night.paused = true
	prompt.visible = false
	if dialogue != null:
		_pending = {}
		_show(dialogue.step())
	else:
		box.show_text(str(d.get("name", "")), str(d.get("text", "")), d.get("choices", []))
	if showing != null:
		opened.emit(t)


## E, Entrée ou clic : finit d'écrire le texte, sinon passe à la suite (ou valide la réponse).
func advance() -> void:
	if showing == null:
		return
	if box.typing:
		box.reveal()
	elif dialogue == null:
		if box.has_choices():
			choose(box.selected)
		else:
			close()
	elif box.has_choices():
		choose(box.selected)
	elif not _pending.is_empty():
		var p := _pending
		_pending = {}
		_show(p)
	else:
		_show(dialogue.step())


## Valide la réponse `i` (0 = la première affichée).
func choose(i: int) -> void:
	if not box.has_choices() or box.typing:
		return
	if dialogue == null:
		var after := ""
		if showing != null and showing.has_method("on_choose"):
			after = showing.on_choose(i)
		if after.is_empty():
			close()
		else:
			box.show_text(str(showing.interact.get("name", "")), after)
		return
	_show(dialogue.choose(i))


## Montre une étape du dialogue. Après une réplique, on lit l'étape suivante : si c'est une
## question, ses réponses s'affichent sous la réplique ; sinon elle attend le prochain E.
func _show(st: Dictionary) -> void:
	match st.get("kind", "end"):
		"line":
			var who: String = st["speaker"]
			box.show_text(who, st["text"])
			var nxt := dialogue.step()
			if nxt["kind"] == "choices":
				box.set_choices(nxt["options"])
			elif nxt["kind"] == "line":
				_pending = nxt
		"choices":
			if box.visible and not box.lines.is_empty():
				box.set_choices(st["options"])
			else:
				box.show_text(str(showing.interact.get("name", "")), "", st["options"])
		_:
			close()


func close() -> void:
	if showing == null:
		return
	if showing.has_method("end_interaction"):
		showing.end_interaction()
	showing = null
	dialogue = null
	_pending = {}
	box.visible = false
	hero.frozen = false
	if day_night:
		day_night.paused = false
	closed.emit()


## Cible désignée par un clic : un objet interactif sous la souris, à portée (sans condition de
## regard : le héros se tourne vers lui). `world_pos` en coordonnées du monde.
func node_at(world_pos: Vector2) -> Node2D:
	var best: Node2D = null
	var best_d := INF
	var from := hero.reach_center()
	for c: Node2D in candidates():
		if not c.sprite_rect().has_point(world_pos):
			continue
		var d := reach_distance(from, c.reach_rect())
		if d <= REACH and d < best_d:
			best = c
			best_d = d
	return best


func _unhandled_input(event: InputEvent) -> void:
	if hero == null:
		return
	if showing != null and _dialogue_input(event):
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact"):
		activate()
		get_viewport().set_input_as_handled()
	elif showing != null and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if showing != null:
			var i := box.choice_at(event.position)
			if i >= 0:
				choose(i)
			elif not box.has_choices() or box.typing:
				advance()
		else:
			var world_pos: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * event.position
			var n := node_at(world_pos)
			if n == null:
				return
			activate(n)
		get_viewport().set_input_as_handled()


## Touches propres à la boîte ouverte : choix des réponses, Entrée, survol de la souris.
## Renvoie vrai si l'évènement est consommé.
func _dialogue_input(event: InputEvent) -> bool:
	if event is InputEventMouseMotion:
		var i := box.choice_at(event.position)
		if i >= 0 and i != box.selected:
			box.selected = i
			box.queue_redraw()
		return false
	if not event.is_pressed() or event.is_echo():
		return false
	if box.has_choices() and not box.typing:
		if event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
			box.move_selection(-1)
			return true
		if event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
			box.move_selection(1)
			return true
		if event is InputEventKey:
			var k: int = event.physical_keycode
			for n in box.choices.size():
				if k == KEY_1 + n or k == KEY_KP_1 + n:
					choose(n)
					return true
	if event.is_action_pressed("ui_accept") and not event.is_action_pressed("interact"):
		advance()
		return true
	return false
