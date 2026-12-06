# version 0.2.0
class_name Ambience
extends Node2D
## Ambiance vivante (M1-9) : chef d'orchestre des effets qui suivent l'heure du jour.
## - ombres de nuages (shaders/cloud_shadows.gdshader) : le jour seulement ;
## - lucioles (Fireflies) : la nuit seulement, au bord de l'eau ;
## - herbe qui ondule : paramètre wind_strength du shader du sol ;
## - fumée des cheminées : émetteurs posés par Building (groupe « ambient_smoke »).
## `set_enabled(false)` coupe tout (menu de débogage, pour mesurer le coût dans la version web).

const CLOUD_SHADER := preload("res://shaders/cloud_shadows.gdshader")
## Opacité des ombres de nuages en plein jour.
const CLOUD_STRENGTH := 0.26
## Force des rafales dans l'herbe (0 = herbe immobile).
const WIND_STRENGTH := 1.0

var enabled := true
## Sous un toit (carte d'intérieur, M2-5) : ni ombres de nuages ni lucioles.
var indoor := false:
	set(v):
		indoor = v
		refresh_light()
var clouds: ColorRect
var fireflies: Fireflies
var _ground: Ground
var _day_night: DayNight


func setup(map: MapData, ground: Ground, day_night: DayNight) -> void:
	name = "Ambience"
	_ground = ground
	_day_night = day_night
	clouds = ColorRect.new()
	clouds.name = "CloudShadows"
	clouds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clouds.size = map.size_px()
	var d: Dictionary = AssetsDB.manifest().get("ambient", {})
	var mat := ShaderMaterial.new()
	mat.shader = CLOUD_SHADER
	if d.has("clouds"):
		mat.set_shader_parameter("clouds", load(d["clouds"]["texture"]))
		mat.set_shader_parameter("tex_size", float(d["clouds"]["size"]))
	if d.get("colors", {}).has("shadow_tint"):
		mat.set_shader_parameter("tint", Color(d["colors"]["shadow_tint"]))
	mat.set_shader_parameter("size_px", map.size_px())
	clouds.material = mat
	add_child(clouds)
	# les lucioles après les nuages : dessinées par-dessus
	fireflies = Fireflies.new()
	add_child(fireflies)
	fireflies.setup(map)
	day_night.hour_changed.connect(func(_h: float) -> void: refresh_light())
	refresh()


## Lumière du jour (0 la nuit, 1 en plein jour), lue sur DayNight.
func daylight() -> float:
	return _day_night.daylight if _day_night else 1.0


func cloud_strength() -> float:
	if not enabled or indoor:
		return 0.0
	var k := clampf((daylight() - 0.35) / 0.65, 0.0, 1.0)
	return CLOUD_STRENGTH * k


func firefly_strength() -> float:
	if not enabled or indoor:
		return 0.0
	return clampf((0.3 - daylight()) / 0.2, 0.0, 1.0)


func set_enabled(on: bool) -> void:
	enabled = on
	refresh()


## Applique l'heure courante à tous les effets.
func refresh() -> void:
	refresh_light()
	if _ground and _ground.material:
		(_ground.material as ShaderMaterial).set_shader_parameter("wind_strength", WIND_STRENGTH if enabled else 0.0)
	if is_inside_tree():
		for n in get_tree().get_nodes_in_group("ambient_smoke"):
			(n as CanvasItem).visible = enabled
			n.set_process(enabled)


## Ce qui dépend de la lumière du jour (appelé à chaque changement d'heure, donc à chaque
## image depuis que le temps passe tout seul : rien de coûteux ici).
func refresh_light() -> void:
	if clouds:
		(clouds.material as ShaderMaterial).set_shader_parameter("strength", cloud_strength())
		clouds.visible = cloud_strength() > 0.0
	if fireflies:
		fireflies.set_strength(firefly_strength())
		if _day_night:
			fireflies.ambient = _day_night.color
