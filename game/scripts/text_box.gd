# version 0.1.0
class_name TextBox
extends Control
## Boîte de texte simple (M2-2) : planche de bois en bas de l'écran, nom éventuel en couleur
## d'accent, texte clair coupé en lignes, touche « E » en bas à droite pour refermer.
## Elle servira de base à la boîte de dialogue (M2-3 : texte qui s'écrit, choix de réponses).

const WIDTH := 400
const MARGIN_BOTTOM := 12
const PAD_X := 9
const PAD_Y := 6

var speaker := ""
var lines: PackedStringArray = []


func _ready() -> void:
	name = "TextBox"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_text(p_speaker: String, text: String) -> void:
	speaker = p_speaker
	lines = UiStyle.wrap(text, WIDTH - PAD_X * 2)
	var n := lines.size() + (1 if not speaker.is_empty() else 0)
	var h := PAD_Y * 2 + n * UiStyle.line_height() + 4
	size = Vector2(WIDTH, h)
	var screen := get_viewport().get_visible_rect().size
	position = Vector2(roundf((screen.x - WIDTH) * 0.5), screen.y - h - MARGIN_BOTTOM)
	visible = true
	queue_redraw()


func _draw() -> void:
	draw_style_box(UiStyle.panel(), Rect2(Vector2.ZERO, size))
	var lh := UiStyle.line_height()
	var y := PAD_Y + UiStyle.ascent()
	if not speaker.is_empty():
		UiStyle.draw_text(self, Vector2(PAD_X, y), speaker, UiStyle.color("accent"))
		y += lh
	for l in lines:
		UiStyle.draw_text(self, Vector2(PAD_X, y), l, UiStyle.color("text"))
		y += lh
	var key := UiStyle.key_texture()
	UiStyle.draw_key(self, size - Vector2(key.get_width() + 5, key.get_height() + 4), "E")
