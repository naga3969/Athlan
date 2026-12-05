# version 0.4.0
class_name Prop
extends StaticBody2D
## Décor construit à partir de son entrée dans le manifeste :
## sprite (couleur + normal map), collision à l'emprise au sol, lumière éventuelle.
## L'origine du nœud = les pieds de l'objet, ce qui règle le tri en profondeur.
## Un décor non « solid » (roseaux, galets) n'a pas de collision ; un décor avec « sway »
## se balance au vent (shaders/sway.gdshader). Un décor avec « interact » au manifeste
## (verbe, texte) rejoint le groupe « interactable » (M2-2, voir Interaction). Un décor « flat »
## (planches du ponton, M2-3b) est posé à plat : dessiné sous les personnages, quel que soit le tri.

const SWAY_SHADER := preload("res://shaders/sway.gdshader")

var prop_name := ""
var light: PointLight2D
## Interaction déclarée au manifeste (verb, text, name) ; vide = décor inerte.
var interact: Dictionary = {}
var _data: Dictionary = {}


func setup(p_name: String) -> void:
	prop_name = p_name
	name = p_name.capitalize().replace(" ", "")
	var d := AssetsDB.prop(p_name)
	if d.is_empty():
		push_error("Prop inconnu dans le manifeste : " + p_name)
		return
	_data = d
	if d.get("flat", false):
		z_index = -5
	if d.get("interact") is Dictionary:
		interact = d["interact"]
		add_to_group("interactable")
	var spr := Sprite2D.new()
	spr.centered = false
	spr.texture = AssetsDB.canvas_texture(d["texture"], d["normal"])
	spr.offset = -Vector2(d["pivot"][0], d["pivot"][1])
	add_child(spr)
	var sway := float(d.get("sway", 0.0))
	if sway > 0.0:
		var mat := ShaderMaterial.new()
		mat.shader = SWAY_SHADER
		mat.set_shader_parameter("amplitude", sway)
		mat.set_shader_parameter("height", float(d["pivot"][1]))
		spr.material = mat
	if d.get("solid", true):
		var fp: Array = d["footprint"]
		var shape := RectangleShape2D.new()
		shape.size = Vector2(fp[2], fp[3])
		var cs := CollisionShape2D.new()
		cs.shape = shape
		cs.position = Vector2(fp[0] + fp[2] * 0.5, fp[1] + fp[3] * 0.5)
		add_child(cs)
	else:
		collision_layer = 0
	_add_lights(d)


func _add_lights(d: Dictionary) -> void:
	if d.get("light") is Dictionary:
		var ld: Dictionary = d["light"]
		light = PointLight2D.new()
		light.texture = AssetsDB.light_texture()
		light.position = Vector2(ld["offset"][0], ld["offset"][1])
		light.color = Color(ld["color"])
		light.energy = ld["energy"]
		light.texture_scale = float(ld["range"]) / 128.0
		light.height = 24.0
		light.enabled = false
		light.add_to_group("lamps")
		add_child(light)
		if ld.has("glow_offset"):
			# Petit halo sur la vitre elle-même, pour qu'elle brille malgré la nuit.
			var glow := PointLight2D.new()
			glow.texture = AssetsDB.light_texture()
			glow.position = Vector2(ld["glow_offset"][0], ld["glow_offset"][1])
			glow.color = Color(ld["color"])
			glow.energy = 1.4
			glow.texture_scale = float(ld["glow_range"]) / 128.0
			glow.height = 4.0
			glow.enabled = false
			glow.add_to_group("lamps")
			add_child(glow)


## Emprise au sol en coordonnées du monde (sert à la portée d'interaction).
func reach_rect() -> Rect2:
	var fp: Array = _data.get("footprint", [-4, -4, 8, 4])
	return Rect2(global_position + Vector2(fp[0], fp[1]), Vector2(fp[2], fp[3]))


## Rectangle de l'image en coordonnées du monde (clic de souris).
func sprite_rect() -> Rect2:
	var pv: Array = _data.get("pivot", [0, 0])
	var sz: Array = _data.get("size", [0, 0])
	return Rect2(global_position - Vector2(pv[0], pv[1]), Vector2(sz[0], sz[1]))


## Point au-dessus duquel se place l'invite : le haut de l'image, au milieu de l'emprise.
func prompt_anchor() -> Vector2:
	var r := sprite_rect()
	return Vector2(reach_rect().get_center().x, r.position.y + _top_margin())


## Rangs vides en haut de l'image (l'invite se pose sur l'objet, pas sur sa toile).
func _top_margin() -> float:
	return float(_data.get("top", 0))
