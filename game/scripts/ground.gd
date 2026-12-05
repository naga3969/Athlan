# version 0.4.0
class_name Ground
extends ColorRect
## Rectangle couvrant la carte, dessiné par shaders/ground.gdshader.

const SHADER := preload("res://shaders/ground.gdshader")


func setup(map: MapData) -> void:
	name = "Ground"
	position = Vector2.ZERO
	size = map.size_px()
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	z_index = -10
	var img := Image.create(map.width, map.height, false, Image.FORMAT_R8)
	for y in map.height:
		for x in map.width:
			img.set_pixel(x, y, Color(map.terrain_at(Vector2i(x, y)) * 64 / 255.0, 0, 0))
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	mat.set_shader_parameter("splat", ImageTexture.create_from_image(img))
	# Courant : rg = sens (0,5 = immobile), b = eau courante, a = eau. Lu en filtrage linéaire
	# pour que le courant tourne en douceur dans les coudes du ruisseau.
	var fimg := Image.create(map.width, map.height, false, Image.FORMAT_RGBA8)
	for y in map.height:
		for x in map.width:
			var c := Vector2i(x, y)
			var f := map.flow_at(c)
			fimg.set_pixel(x, y, Color(f.x * 0.5 + 0.5, f.y * 0.5 + 0.5, 1.0 if f != Vector2.ZERO else 0.0, 1.0 if map.is_water(c) else 0.0))
	mat.set_shader_parameter("flow_map", ImageTexture.create_from_image(fimg))
	var wc: Dictionary = AssetsDB.manifest().get("water", {})
	for key: String in wc:
		mat.set_shader_parameter(key, Color(wc[key]))
	var water_id := -1
	for t: Dictionary in AssetsDB.terrains():
		if t["name"] == MapData.WATER:
			water_id = t["id"]
	mat.set_shader_parameter("water_id", water_id)
	# Terre battue (ornières) et herbe (calque de fleurs)
	for t: Dictionary in AssetsDB.terrains():
		if t["name"] == "grass":
			mat.set_shader_parameter("grass_id", t["id"])
		elif t["name"] == "dirt":
			mat.set_shader_parameter("dirt_id", t["id"])
	var gd: Dictionary = AssetsDB.manifest().get("ground", {})
	if not gd.is_empty():
		mat.set_shader_parameter("detail", load(gd["albedo"]))
		mat.set_shader_parameter("detail_n", load(gd["normal"]))
		mat.set_shader_parameter("detail_size", float(gd["size"]))
		var gc: Dictionary = gd.get("colors", {})
		for key: String in gc:
			mat.set_shader_parameter(key, Color(gc[key]))
	_setup_cliffs(map, mat)
	mat.set_shader_parameter("map_cells", Vector2(map.width, map.height))
	mat.set_shader_parameter("cell", float(map.cell))
	mat.set_shader_parameter("tex_size", float(AssetsDB.manifest().get("terrain_texture", 128)))
	for t: Dictionary in AssetsDB.terrains():
		var i: int = t["id"]
		mat.set_shader_parameter("t%d" % i, load(t["albedo"]))
		mat.set_shader_parameter("n%d" % i, load(t["normal"]))
	material = mat


## Falaises : carte des cases `%` (1 pixel = 1 case) et textures de face et de dessus.
func _setup_cliffs(map: MapData, mat: ShaderMaterial) -> void:
	var cd: Dictionary = AssetsDB.manifest().get("cliff", {})
	var any := false
	var img := Image.create(map.width, map.height, false, Image.FORMAT_R8)
	for y in map.height:
		for x in map.width:
			var c := map.is_cliff(Vector2i(x, y))
			any = any or c
			img.set_pixel(x, y, Color(1.0 if c else 0.0, 0, 0))
	mat.set_shader_parameter("has_cliff", any and not cd.is_empty())
	if cd.is_empty():
		return
	mat.set_shader_parameter("cliff_map", ImageTexture.create_from_image(img))
	mat.set_shader_parameter("cliff_face", load(cd["face"]))
	mat.set_shader_parameter("cliff_face_n", load(cd["face_normal"]))
	mat.set_shader_parameter("cliff_top", load(cd["top"]))
	mat.set_shader_parameter("cliff_top_n", load(cd["top_normal"]))
	mat.set_shader_parameter("face_size", Vector2(cd["face_size"][0], cd["face_size"][1]))
	mat.set_shader_parameter("face_height", float(cd["face_height"]))
	var cc: Dictionary = cd.get("colors", {})
	for key: String in cc:
		mat.set_shader_parameter(key, Color(cc[key]))
