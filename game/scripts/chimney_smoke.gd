# version 0.1.0
class_name ChimneySmoke
extends Node2D
## Fumée de cheminée (M1-9) : des bouffées qui montent, ralentissent, dérivent vers l'est
## (le vent) et grossissent en se défaisant (planche fx/smoke.png jouée au fil de leur vie),
## puis s'effacent par une trame (shaders/smoke.gdshader).
## Mouvement calculé à partir du temps seul (pas de simulation) : aucun préchauffage, et la
## fumée est déjà en place sur la première image. Positions arrondies au pixel.

const SHADER := preload("res://shaders/smoke.gdshader")
## Durée de vie d'une bouffée (s) et nombre de bouffées en l'air.
const LIFETIME := 7.0
const AMOUNT := 16
## Hauteur atteinte en fin de vie (px) et dérive vers l'est (px).
const RISE := 54.0
const DRIFT := 30.0

var frames := 4
var frame_size := 12
var _texture: Texture2D
var _t := 0.0
var _seed := 0.0


func setup(seed_value: float) -> void:
	name = "Smoke"
	_seed = seed_value
	var d: Dictionary = AssetsDB.manifest().get("ambient", {}).get("smoke", {})
	if d.is_empty():
		return
	_texture = load(d["texture"])
	frames = int(d["frames"])
	frame_size = int(d["frame"])
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	material = mat
	add_to_group("ambient_smoke")


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


## Position (relative à la bouche), image de la planche et opacité de la bouffée i.
func puff(i: int) -> Dictionary:
	var age := fposmod(_t + _seed + float(i) * LIFETIME / AMOUNT, LIFETIME) / LIFETIME
	var wob := sin(_t * 0.9 + float(i) * 2.1 + _seed) * 2.0 * age
	var p := Vector2(DRIFT * pow(age, 1.6) + wob, -RISE * (1.0 - pow(1.0 - age, 1.8)))
	var a := 1.0
	if age < 0.06:
		a = age / 0.06
	elif age > 0.5:
		a = 1.0 - (age - 0.5) / 0.5
	return {"pos": p.round(), "frame": mini(int(age * frames), frames - 1), "alpha": a * 0.9}


func _draw() -> void:
	if _texture == null:
		return
	var s := float(frame_size)
	for i in AMOUNT:
		var p := puff(i)
		var src := Rect2(p["frame"] * s, 0, s, s)
		draw_texture_rect_region(_texture, Rect2(p["pos"] - Vector2(s * 0.5, s * 0.5), Vector2(s, s)), src,
			Color(1, 1, 1, p["alpha"]))
