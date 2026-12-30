# version 0.3.1
class_name ClockHud
extends CanvasLayer
## Horloge affichée en jeu (M2-1) : « Jour 3 — 14 h », petite, en haut à droite (DA § Interface).
## Calque à part : la nuit ne l'assombrit pas. Le texte ne change qu'une fois par heure de jeu.
## Police pixel générée par assetgen (M2-2), avec un pixel d'ombre dessous (UiStyle).
## M4-5c : sous la mini-carte, l'état du corps (`Body.status_lines` : yeux de nuit, pas léger,
## chance, charge toxique), une ligne par effet, rien quand rien n'agit. M4-5f : avec le temps
## restant, à la minute de jeu (une par seconde réelle).

const MARGIN := 6
## Haut de l'état du corps : sous la mini-carte (MiniMap.FRAME_TOP + FRAME_SIZE.y).
const BODY_TOP := 88

var day_night: DayNight
var label: Label
var body_label: Label


func setup(dn: DayNight) -> void:
	day_night = dn


func _ready() -> void:
	name = "ClockHud"
	layer = 5
	label = Label.new()
	UiStyle.apply_to_label(label, UiStyle.color("text"))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	label.offset_left = -120 - MARGIN
	label.offset_right = -MARGIN
	label.offset_top = MARGIN - 2
	add_child(label)
	body_label = Label.new()
	UiStyle.apply_to_label(body_label, UiStyle.color("accent"))
	body_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	body_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body_label.add_theme_stylebox_override("normal", UiStyle.panel())  # lisible sur la roche claire
	body_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	body_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN  # la planche s'élargit vers la gauche
	body_label.offset_left = -MARGIN
	body_label.offset_right = -MARGIN
	body_label.offset_top = BODY_TOP
	body_label.visible = false
	add_child(body_label)
	day_night.hour_changed.connect(func(_h: float) -> void: refresh())
	day_night.day_changed.connect(func(_d: int) -> void: refresh())
	refresh()


func refresh() -> void:
	var t := day_night.clock_text()
	if label.text != t:
		label.text = t
	var b := "\n".join(Body.status_lines())
	if body_label.text != b:
		body_label.text = b
		body_label.visible = not b.is_empty()
		body_label.reset_size()
