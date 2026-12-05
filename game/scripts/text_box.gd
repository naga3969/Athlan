# version 0.2.0
class_name TextBox
extends Control
## Boîte de texte et de dialogue (M2-2, M2-3 ; DA § Interface) : planche de bois en bas de
## l'écran, nom éventuel en couleur d'accent, texte clair qui s'écrit vite, puis, s'il y en a,
## 2 à 4 réponses au choix (la réponse retenue en clair avec une marque, les autres en sourdine).
## Touche « E » en bas à droite. La boîte ne lit pas les touches : Interaction les lui transmet.

const WIDTH := 400
const MARGIN_BOTTOM := 12
const PAD_X := 9
const PAD_Y := 6
## Retrait des réponses (place de la marque).
const CHOICE_INDENT := 10
## Écart entre le texte et les réponses.
const CHOICE_GAP := 4
## Vitesse d'écriture du texte, en caractères par seconde.
const CHARS_PER_SECOND := 55.0

var speaker := ""
var lines: PackedStringArray = []
## Réponses proposées (vide = simple réplique) ; chaque réponse coupée en lignes.
var choices: Array[PackedStringArray] = []
var selected := 0
## Nombre de caractères déjà écrits (le texte s'écrit tant que `typing`).
var shown := 0.0
var typing := false
var _total := 0
## Rectangles des réponses (coordonnées de la boîte), pour la souris.
var _choice_rects: Array[Rect2] = []


func _ready() -> void:
	name = "TextBox"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Une réplique (ou un texte d'examen) : le texte commence à s'écrire, les réponses s'effacent.
func show_text(p_speaker: String, text: String, p_choices: Array = []) -> void:
	speaker = p_speaker
	lines = UiStyle.wrap(text, WIDTH - PAD_X * 2)
	_total = 0
	for l in lines:
		_total += l.length()
	shown = 0.0
	typing = _total > 0
	set_choices(p_choices)


## Affiche des réponses sous le texte en cours (la première est retenue).
func set_choices(options: Array) -> void:
	choices.clear()
	for o in options:
		choices.append(UiStyle.wrap(str(o), WIDTH - PAD_X * 2 - CHOICE_INDENT))
	selected = 0
	_layout()
	visible = true
	queue_redraw()


func has_choices() -> bool:
	return not choices.is_empty()


## Écrit tout le texte d'un coup (E ou clic pendant l'écriture).
func reveal() -> void:
	shown = _total
	typing = false
	queue_redraw()


func move_selection(delta: int) -> void:
	if choices.is_empty():
		return
	selected = posmod(selected + delta, choices.size())
	queue_redraw()


## Réponse sous un point de l'écran (coordonnées du calque), ou -1.
func choice_at(screen_pos: Vector2) -> int:
	if not visible or typing:
		return -1
	var local := screen_pos - position
	for i in _choice_rects.size():
		if _choice_rects[i].has_point(local):
			return i
	return -1


func _process(delta: float) -> void:
	if not typing:
		return
	shown += CHARS_PER_SECOND * delta
	if shown >= _total:
		reveal()
	queue_redraw()


func _layout() -> void:
	var lh := UiStyle.line_height()
	var y := PAD_Y + (lh if not speaker.is_empty() else 0) + lines.size() * lh
	_choice_rects.clear()
	if not choices.is_empty():
		y += CHOICE_GAP
		for c in choices:
			_choice_rects.append(Rect2(PAD_X - 2, y - 1, WIDTH - PAD_X * 2 + 4, c.size() * lh + 1))
			y += c.size() * lh
	var h := y + PAD_Y + 4
	size = Vector2(WIDTH, h)
	var screen := get_viewport().get_visible_rect().size
	position = Vector2(roundf((screen.x - WIDTH) * 0.5), screen.y - h - MARGIN_BOTTOM)


func _draw() -> void:
	draw_style_box(UiStyle.panel(), Rect2(Vector2.ZERO, size))
	var lh := UiStyle.line_height()
	var asc := UiStyle.ascent()
	var y := PAD_Y + asc
	if not speaker.is_empty():
		UiStyle.draw_text(self, Vector2(PAD_X, y), speaker, UiStyle.color("accent"))
		y += lh
	var left := int(shown)
	for l in lines:
		if left > 0:
			UiStyle.draw_text(self, Vector2(PAD_X, y), l.substr(0, left), UiStyle.color("text"))
		left -= l.length()
		y += lh
	if not typing:
		for i in choices.size():
			var r := _choice_rects[i]
			var on := i == selected
			var cy := r.position.y + 1 + asc
			if on:
				_draw_marker(Vector2(PAD_X, cy - 6))
			for l in choices[i]:
				UiStyle.draw_text(self, Vector2(PAD_X + CHOICE_INDENT, cy), l,
					UiStyle.color("text" if on else "dim"))
				cy += lh
	var key := UiStyle.key_texture()
	UiStyle.draw_key(self, size - Vector2(key.get_width() + 5, key.get_height() + 4), "E")


## Marque de la réponse retenue : petit triangle de 3 × 5 px en couleur d'accent, avec ombre.
func _draw_marker(p: Vector2) -> void:
	for pass_i in 2:
		var col := UiStyle.color("shadow") if pass_i == 0 else UiStyle.color("accent")
		var o := p + (Vector2(0, 1) if pass_i == 0 else Vector2.ZERO)
		draw_rect(Rect2(o, Vector2(1, 5)), col)
		draw_rect(Rect2(o + Vector2(1, 1), Vector2(1, 3)), col)
		draw_rect(Rect2(o + Vector2(2, 2), Vector2(1, 1)), col)
