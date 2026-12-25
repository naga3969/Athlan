# version 0.7.0
class_name DayNight
extends CanvasModulate
## Heure du jour : teinte ambiante + soleil directionnel + lampes.
## Le soleil vient du haut-gauche (comme l'éclairage peint dans les assets),
## ce qui fait ressortir les normal maps même en plein jour.
##
## L'heure est continue (0 à 24 h) : entre deux repères de KEYS, couleurs et énergie
## du soleil sont interpolées. Les trois moments historiques (jour, crépuscule, nuit)
## sont des heures précises qui redonnent exactement les réglages d'origine.
## Le temps passe tout seul (M2-1) : 1 minute réelle = 1 heure de jeu (NORMAL_SPEED), le jour
## change à minuit (day, semaine de 7 jours numérotés en attendant Q13). Le menu de débogage
## l'arrête ou l'accélère ; `paused` le suspend (dialogues, M2-3) ; les captures l'arrêtent.

signal phase_changed(index: int, label: String)
signal hour_changed(hour: float)
signal day_changed(day: int)

const PHASES := [
	{"label": "jour", "hour": 12.0, "ambient": Color(0.86, 0.85, 0.82), "sun": Color(1.0, 0.94, 0.8), "sun_energy": 0.32},
	{"label": "crépuscule", "hour": 19.5, "ambient": Color(0.62, 0.5, 0.6), "sun": Color(1.0, 0.6, 0.4), "sun_energy": 0.22},
	{"label": "nuit", "hour": 0.0, "ambient": Color(0.17, 0.2, 0.36), "sun": Color(0.5, 0.6, 0.9), "sun_energy": 0.06},
	# Aube (M2-1) : plus froide et plus pâle que le crépuscule (lilas bleuté, soleil pêche).
	# Ajoutée en dernier pour garder les indices 0 à 2 des captures et de --phase.
	{"label": "aube", "hour": 6.5, "ambient": Color(0.58, 0.54, 0.67), "sun": Color(1.0, 0.78, 0.7), "sun_energy": 0.17},
]
## Repères de la journée : [heure, indice dans PHASES].
const KEYS := [[0.0, 2], [5.0, 2], [6.5, 3], [8.0, 0], [17.5, 0], [19.5, 1], [21.5, 2], [24.0, 2]]
## Vitesse normale du temps : 1 heure de jeu par minute réelle (en heures de jeu par seconde).
const NORMAL_SPEED := 1.0 / 60.0
const DAYS_PER_WEEK := 7
## Lampes (lampadaires, fenêtres) allumées de LAMPS_ON à LAMPS_OFF ; lanterne du héros de LANTERN_ON à LANTERN_OFF.
const LAMPS_ON := 18.5
const LAMPS_OFF := 7.0
const LANTERN_ON := 20.5
const LANTERN_OFF := 6.0
## Ambiance d'un intérieur en plein jour et en pleine nuit (M2-6).
const INDOOR_DAY := Color(0.6, 0.56, 0.52)
const INDOOR_NIGHT := Color(0.08, 0.08, 0.13)
## Varbulle (M4-5c, `Body`) : la nuit tire vers cette teinte, d'autant plus qu'il fait noir, sans
## jamais redevenir le jour (un gris bleuté, les yeux « voient dans le noir ») *(proposé)*.
const NIGHT_SIGHT := Color(0.6, 0.66, 0.74)
const NIGHT_SIGHT_MIX := 0.75

var phase := 0
var hour := 12.0
## Jour de la partie, à partir de 1 (le jour de la semaine s'en déduit).
var day := 1
## Lumière du jour, de 0 (nuit) à 1 (plein jour) : énergie du soleil ramenée entre celles
## de la nuit et du jour. Sert aux effets d'ambiance (ombres de nuages, lucioles).
var daylight := 1.0
## Vitesse du temps en heures de jeu par seconde réelle (0 = temps arrêté).
var time_speed := NORMAL_SPEED
## Temps suspendu (dialogue) sans toucher à la vitesse réglée.
var paused := false
## Vrai dans une carte d'intérieur (M2-6) : ni soleil ni ciel, le jour entre par les fenêtres.
var indoor := false
var sun: DirectionalLight2D
var _lamps_on := false
var _lantern_on := false
var _lights_applied := false


func _ready() -> void:
	name = "DayNight"
	sun = DirectionalLight2D.new()
	sun.name = "Sun"
	sun.height = 0.55
	sun.rotation_degrees = 45.0
	sun.blend_mode = Light2D.BLEND_MODE_ADD
	sun.range_item_cull_mask = 1 | 2  # calque 2 : abris (auvents, M2-4c), que les lampes n'éclairent pas
	add_sibling.call_deferred(sun)
	set_phase(phase)


func _process(delta: float) -> void:
	if time_speed != 0.0 and not paused:
		advance(time_speed * delta)


## Fait avancer le temps de dh heures ; passe au jour suivant à chaque minuit franchi.
## (set_hour, lui, règle l'heure sans changer de jour : menu de débogage, captures.)
func advance(dh: float) -> void:
	var total := hour + dh
	var days := int(floor(total / 24.0))
	set_hour(total)
	if days != 0:
		day = maxi(1, day + days)
		day_changed.emit(day)


## Jour de la semaine, de 1 à DAYS_PER_WEEK.
func weekday() -> int:
	return posmod(day - 1, DAYS_PER_WEEK) + 1


## Texte de l'horloge affichée en jeu : « Jour 3 — 14 h » (Q13 : pas encore de noms de jours).
func clock_text() -> String:
	return "Jour %d — %d h" % [weekday(), int(floor(hour))]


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
	var sun_color: Color = pa["sun"].lerp(pb["sun"], t)
	if sun:
		sun.color = sun_color
		sun.energy = energy
		sun.enabled = not indoor
	if indoor:
		color = INDOOR_NIGHT.lerp(INDOOR_DAY, daylight)
		_apply_windows(sun_color)
	if Body.sees_in_dark():
		color = color.lerp(NIGHT_SIGHT, (1.0 - daylight) * NIGHT_SIGHT_MIX)
	var lamps := hour >= LAMPS_ON or hour < LAMPS_OFF
	var lantern := hour >= LANTERN_ON or hour < LANTERN_OFF
	# Le temps tourne à chaque image : on ne reparcourt les lampes que si elles changent.
	if lamps != _lamps_on or lantern != _lantern_on or not _lights_applied:
		_lamps_on = lamps
		_lantern_on = lantern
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
	_lights_applied = true
	for l in get_tree().get_nodes_in_group("lamps"):
		(l as Light2D).enabled = _lamps_on
	# M3-2 : la lanterne ne s'allume que si le héros la tient (autre main).
	var held := hero_holds_light()
	for l in get_tree().get_nodes_in_group("hero_light"):
		(l as Light2D).enabled = _lantern_on and held


## Le héros tient-il une lumière (un objet de type `lumiere` dans l'autre main) ?
static func hero_holds_light() -> bool:
	var id: String = Inventory.hero().equipped.get("autre_main", "")
	return not id.is_empty() and Array(ItemDB.item(id).get("tags", [])).has("lumiere")


## Lumière du jour qui entre par les fenêtres d'un intérieur (M2-6) : énergie de base × daylight.
func _apply_windows(sun_color: Color) -> void:
	if not is_inside_tree():
		return
	for l in get_tree().get_nodes_in_group("windows"):
		var w := l as Light2D
		w.color = sun_color
		w.energy = float(w.get_meta("base_energy", 1.0)) * daylight
		w.enabled = daylight > 0.02


## Moment de la journée le plus proche d'une heure (pour la touche T et l'affichage).
static func nearest_phase(h: float) -> int:
	if h >= 7.0 and h < 18.5:
		return 0
	if h >= 18.5 and h < 21.0:
		return 1
	if h >= 5.5 and h < 7.0:
		return 3
	return 2


## Heure au format « 07:30 ».
static func format_hour(h: float) -> String:
	var m := int(round(fposmod(h, 24.0) * 60.0)) % (24 * 60)
	return "%02d:%02d" % [m / 60, m % 60]


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cycle_time"):
		# PHASES est dans l'ordre de la journée : jour, crépuscule, nuit, aube.
		set_phase(phase + 1)
