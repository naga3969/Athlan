# version 0.1.0
class_name InteractPrompt
extends Control
## Invite d'interaction (DA § Interface) : petit cartouche de bois au-dessus de la cible,
## avec la touche et le verbe (« E Examiner »). Placé au pixel près, gardé dans l'écran.

const KEY_LETTER := "E"
const HEIGHT := 17
const PAD := 3
const GAP := 3
## Écart entre le haut de la cible et le bas du cartouche.
const LIFT := 2

var verb := ""


func _ready() -> void:
	name = "InteractPrompt"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


func show_for(p_verb: String, anchor_screen: Vector2, screen: Vector2) -> void:
	if verb != p_verb:
		verb = p_verb
		queue_redraw()
	var key_w := float(UiStyle.key_texture().get_width())
	var w := PAD + key_w + GAP + UiStyle.text_width(verb) - 1.0 + PAD + 1.0
	size = Vector2(w, HEIGHT)
	var p := Vector2(roundf(anchor_screen.x - w * 0.5), roundf(anchor_screen.y - HEIGHT - LIFT))
	p.x = clampf(p.x, 2.0, screen.x - w - 2.0)
	p.y = clampf(p.y, 2.0, screen.y - HEIGHT - 2.0)
	position = p
	visible = true


func _draw() -> void:
	draw_style_box(UiStyle.panel(), Rect2(Vector2.ZERO, size))
	var key_pos := Vector2(PAD, 3)
	UiStyle.draw_key(self, key_pos, KEY_LETTER)
	var x := PAD + UiStyle.key_texture().get_width() + GAP
	UiStyle.draw_text(self, Vector2(x, 12), verb, UiStyle.color("text"))
