# version 0.2.0
class_name ClockHud
extends CanvasLayer
## Horloge affichée en jeu (M2-1) : « Jour 3 — 14 h », petite, en haut à droite (DA § Interface).
## Calque à part : la nuit ne l'assombrit pas. Le texte ne change qu'une fois par heure de jeu.
## Police pixel générée par assetgen (M2-2), avec un pixel d'ombre dessous (UiStyle).

const MARGIN := 6

var day_night: DayNight
var label: Label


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
	day_night.hour_changed.connect(func(_h: float) -> void: refresh())
	day_night.day_changed.connect(func(_d: int) -> void: refresh())
	refresh()


func refresh() -> void:
	var t := day_night.clock_text()
	if label.text != t:
		label.text = t
