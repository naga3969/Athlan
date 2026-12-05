# version 0.1.0
class_name ClockHud
extends CanvasLayer
## Horloge affichée en jeu (M2-1) : « Jour 3 — 14 h », petite, en haut à droite (DA § Interface).
## Calque à part : la nuit ne l'assombrit pas. Le texte ne change qu'une fois par heure de jeu.
## Police : celle du moteur en attendant la police pixel générée (M2-2, D-032).

const FONT_SIZE := 8
## Couleurs de la palette (`palette.json`) : enduit clair sur ombre de bois sombre.
const TEXT_COLOR := Color("#b8a888")  # plaster_a
const SHADOW_COLOR := Color("#3e2c1e")  # wood_dark
const MARGIN := 6

var day_night: DayNight
var label: Label


func setup(dn: DayNight) -> void:
	day_night = dn


func _ready() -> void:
	name = "ClockHud"
	layer = 5
	label = Label.new()
	label.add_theme_font_size_override("font_size", FONT_SIZE)
	label.add_theme_color_override("font_color", TEXT_COLOR)
	label.add_theme_color_override("font_shadow_color", SHADOW_COLOR)
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 1)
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
