# version 0.2.0
class_name AssetsDB
extends RefCounted
## Accès au manifeste produit par tools/assetgen (game/assets/manifest.json).
## Le jeu ne connaît aucun asset en dur : tout passe par ici.

const MANIFEST_PATH := "res://assets/manifest.json"

static var _manifest: Dictionary = {}
static var _light_texture: GradientTexture2D


static func manifest() -> Dictionary:
	if _manifest.is_empty():
		var f := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
		if f == null:
			push_error("Manifeste introuvable : %s (lancer tools/assetgen/build.py)" % MANIFEST_PATH)
			return {}
		_manifest = JSON.parse_string(f.get_as_text())
	return _manifest


static func prop(prop_name: String) -> Dictionary:
	return manifest().get("props", {}).get(prop_name, {})


static func building(building_name: String) -> Dictionary:
	return manifest().get("buildings", {}).get(building_name, {})


static func character(char_name: String) -> Dictionary:
	return manifest().get("characters", {}).get(char_name, {})


## Terrains triés par identifiant (l'identifiant sert d'index dans le shader du sol).
static func terrains() -> Array:
	var list: Array = []
	for t_name: String in manifest().get("terrains", {}):
		var d: Dictionary = manifest()["terrains"][t_name].duplicate()
		d["name"] = t_name
		list.append(d)
	list.sort_custom(func(a, b): return a["id"] < b["id"])
	return list


## Texture couleur + normal map réunies : c'est ce qui permet aux lumières 2D de révéler le relief.
static func canvas_texture(albedo: String, normal: String) -> CanvasTexture:
	var ct := CanvasTexture.new()
	ct.diffuse_texture = load(albedo)
	ct.normal_texture = load(normal)
	ct.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return ct


## Halo radial partagé par toutes les lumières ponctuelles (128 px de rayon de base).
static func light_texture() -> GradientTexture2D:
	if _light_texture == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.45, Color(1, 1, 1, 0.55))
		_light_texture = GradientTexture2D.new()
		_light_texture.gradient = g
		_light_texture.fill = GradientTexture2D.FILL_RADIAL
		_light_texture.fill_from = Vector2(0.5, 0.5)
		_light_texture.fill_to = Vector2(1.0, 0.5)
		_light_texture.width = 256
		_light_texture.height = 256
	return _light_texture
