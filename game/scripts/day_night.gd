# version 0.1.0
class_name DayNight
extends CanvasModulate
## Moments de la journée : teinte ambiante + soleil directionnel + lampes.
## Le soleil vient du haut-gauche (comme l'éclairage peint dans les assets),
## ce qui fait ressortir les normal maps même en plein jour.

signal phase_changed(index: int, label: String)

const PHASES := [
	{"label": "jour", "ambient": Color(0.86, 0.85, 0.82), "sun": Color(1.0, 0.94, 0.8), "sun_energy": 0.32, "lamps": false, "lantern": false},
	{"label": "crépuscule", "ambient": Color(0.62, 0.5, 0.6), "sun": Color(1.0, 0.6, 0.4), "sun_energy": 0.22, "lamps": true, "lantern": false},
	{"label": "nuit", "ambient": Color(0.17, 0.2, 0.36), "sun": Color(0.5, 0.6, 0.9), "sun_energy": 0.06, "lamps": true, "lantern": true},
]

var phase := 0
var sun: DirectionalLight2D


func _ready() -> void:
	name = "DayNight"
	sun = DirectionalLight2D.new()
	sun.name = "Sun"
	sun.height = 0.55
	sun.rotation_degrees = 45.0
	sun.blend_mode = Light2D.BLEND_MODE_ADD
	add_sibling.call_deferred(sun)
	set_phase(phase)


func set_phase(i: int) -> void:
	phase = posmod(i, PHASES.size())
	var p: Dictionary = PHASES[phase]
	color = p["ambient"]
	if sun:
		sun.color = p["sun"]
		sun.energy = p["sun_energy"]
	for l in get_tree().get_nodes_in_group("lamps"):
		(l as Light2D).enabled = p["lamps"]
	for l in get_tree().get_nodes_in_group("hero_light"):
		(l as Light2D).enabled = p["lantern"]
	phase_changed.emit(phase, p["label"])


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_time"):
		set_phase(phase + 1)
