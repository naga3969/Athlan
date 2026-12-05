# version 0.1.0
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
	mat.set_shader_parameter("map_cells", Vector2(map.width, map.height))
	mat.set_shader_parameter("cell", float(map.cell))
	mat.set_shader_parameter("tex_size", float(AssetsDB.manifest().get("terrain_texture", 128)))
	for t: Dictionary in AssetsDB.terrains():
		var i: int = t["id"]
		mat.set_shader_parameter("t%d" % i, load(t["albedo"]))
		mat.set_shader_parameter("n%d" % i, load(t["normal"]))
	material = mat
