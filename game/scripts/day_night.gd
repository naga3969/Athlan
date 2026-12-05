# version 0.3.0
class_name DayNight
extends CanvasModulate
## Heure du jour : teinte ambiante + soleil directionnel + lampes.
## Le soleil vient du haut-gauche (comme l'éclairage peint dans les assets),
## ce qui fait ressortir les normal maps même en plein jour.
##
## L'heure est continue (0 à 24 h) : entre deux repères de KEYS, couleurs et énergie
## du soleil sont interpolées. Les trois moments historiques (jour, crépuscule, nuit)
## sont des heures précises qui redonnent exactement les réglages d'origine.
## Le temps est arrêté par défaut (time_speed = 0) ; le menu de débogage le fait avancer.

signal phase_changed(index: int, label: String)
signal hour_changed(hour: float)

const PHASES := [
	{"label": "jour", "hour": 12.0, "ambient": Color(0.86, 0.85, 0.82), "sun": Color(1.0, 0.94, 0.8), "sun_energy": 0.32},
	{"label": "crépuscule", "hour": 19.5, "ambient": Color(0.62, 0.5, 0.6), "sun": Color(1.0, 0.6, 0.4), "sun_energy": 0.22},
	{"label": "nuit", "hour": 0.0, "ambient": Color(0.17, 0.2, 0.36), "sun": Color(0.5, 0.6, 0.9), "sun_energy": 0.06},
]
## Repères de la journée : [heure, indice dans PHASES]. L'aube reprend les teintes du crépuscule.
const KEYS := [[0.0, 2], [5.0, 2], [6.5, 1], [8.0, 0], [17.5, 0], [19.5, 1], [21.5, 2], [24.0, 2]]
## Lampes (lampadaires, fenêtres) allumées de LAMPS_ON à LAMPS_OFF ; lanterne du héros de LANTERN_ON à LANTERN_OFF.
const LAMPS_ON := 18.5
const LAMPS_OFF := 7.0
const LANTERN_ON := 20.5
const LANTERN_OFF := 6.0

var phase := 0
var hour := 12.0
## Lumière du jour, de 0 (nuit) à 1 (plein jour) : énergie du soleil ramenée entre celles
## de la nuit et du jour. Sert aux effets d'ambiance (ombres de nuages, lucioles).
var daylight := 1.0
## Vitesse du temps en heures de jeu par seconde réelle (0 = temps arrêté).
var time_speed := 0.0
var sun: DirectionalLight2D
var _lamps_on := false
var _lantern_on := false


func _ready() -> void:
	name = "DayNight"
	sun = DirectionalLight2D.new()
	sun.name = "Sun"
	sun.height = 0.55
	sun.rotation_degrees = 45.0
	sun.blend_mode = Light2D.BLEND_MODE_ADD
	add_sibling.call_deferred(sun)
	set_phase(phase)


func _process(delta: float) -> void:
	if time_speed != 0.0:
		set_hour(hour + time_speed * delta)


func set_phase(i: int) -> void:
	set_hour(PHASES[posmod(i, PHASES.size())]["hour"])


## Règle l'heure (ramenée entre 0 et 24) et applique lumière, lampes et lanterne.
func set_hour(h: float) -> void:
	hour = fposmod(h, 24.0)
	var a: Array = KEYS[0]
	var b: Array = KEYS[1]
	for k in range(1, KEYS.size()):
		if hour <= KEYS[k][0]:
			a = KEYS[k - 1]
			b = KEYS[k]
			break
	var t: float = 0.0 if b[0] == a[0] else (hour - a[0]) / (b[0] - a[0])
	var pa: Dictionary = PHASES[a[1]]
	var pb: Dictionary = PHASES[b[1]]
	color = pa["ambient"].lerp(pb["ambient"], t)
	var energy := lerpf(pa["sun_energy"], pb["sun_energy"], t)
	var e_night: float = PHASES[2]["sun_energy"]
	var e_day: float = PHASES[0]["sun_energy"]
	daylight = clampf((energy - e_night) / (e_day - e_night), 0.0, 1.0)
	if sun:
		sun.color = pa["sun"].lerp(pb["sun"], t)
		sun.energy = energy
	_lamps_on = hour >= LAMPS_ON or hour < LAMPS_OFF
	_lantern_on = hour >= LANTERN_ON or hour < LANTERN_OFF
	apply_lights()
	var new_phase := nearest_phase(hour)
	var changed := new_phase != phase
	phase = new_phase
	hour_changed.emit(hour)
	if changed:
		phase_changed.emit(phase, PHASES[phase]["label"])


## Rallume ou éteint lampes et lanterne selon l'heure (aussi pour les nœuds ajoutés après).
func apply_lights() -> void:
	if not is_inside_tree():
		return
	for l in get_tree().get_nodes_in_group("lamps"):
		(l as Light2D).enabled = _lamps_on
	for l in get_tree().get_nodes_in_group("hero_light"):
		(l as Light2D).enabled = _lantern_on


## Moment de la journée le plus proche d'une heure (pour la touche T et l'affichage).
static func nearest_phase(h: float) -> int:
	if h >= 7.0 and h < 18.5:
		return 0
	if (h >= 18.5 and h < 21.0) or (h >= 5.5 and h < 7.0):
		return 1
	return 2


## Heure au format « 07:30 ».
static func format_hour(h: float) -> String:
	var m := int(round(fposmod(h, 24.0) * 60.0)) % (24 * 60)
	return "%02d:%02d" % [m / 60, m % 60]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_time"):
		set_phase(phase + 1)
