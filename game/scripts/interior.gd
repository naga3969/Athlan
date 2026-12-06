# version 0.1.0
class_name Interior
extends Node2D
## Dessin d'une carte d'intérieur (M2-5), à la place du shader du sol : plancher (`_`), mur du
## fond vu de face (les deux cases de `X` juste au-dessus du plancher), seuil de pierre aux portes
## percées dans le mur de devant, et le vide sombre partout ailleurs (au-delà des murs et autour
## de la carte, pour qu'une petite pièce soit cernée de noir quand la caméra la centre).
## Les murs sont rendus infranchissables par un StaticBody2D (mêmes rectangles que l'eau).
## Textures et couleurs : section « interior » du manifeste (tools/assetgen/interior.py).

## Marge de vide dessinée autour de la carte (px).
const MARGIN := 2048.0
## Hauteur du mur du fond, en cases.
const WALL_CELLS := 2

var map: MapData
var body: StaticBody2D
var _floor: CanvasTexture
var _wall: CanvasTexture
var _sill: CanvasTexture
var _floor_size := 64
var _void := Color("#120e0d")
var _rim := Color("#5a3f2c")


func setup(m: MapData) -> void:
	name = "Interior"
	map = m
	z_index = -10
	var d: Dictionary = AssetsDB.manifest().get("interior", {})
	if not d.is_empty():
		_floor = AssetsDB.canvas_texture(d["floor"]["texture"], d["floor"]["normal"])
		_floor_size = int(d["floor"]["size"][0])
		_floor.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		_wall = AssetsDB.canvas_texture(d["wall"]["texture"], d["wall"]["normal"])
		_sill = AssetsDB.canvas_texture(d["sill"]["texture"], d["sill"]["normal"])
		_void = Color(d["colors"]["void"])
		_rim = Color(d["colors"]["rim"])
	body = StaticBody2D.new()
	body.name = "Walls"
	add_child(body)
	WaterBody.add_rows(body, m, m.is_wall)
	queue_redraw()


## Rôle d'une case de mur pour le dessin : « face » (mur du fond, `row` = 0 en haut, 1 en bas),
## « sill » (porte du mur de devant), sinon « void ».
func wall_part(c: Vector2i) -> Dictionary:
	for k in range(1, WALL_CELLS + 1):
		var below := c + Vector2i(0, k)
		if below.y >= map.height or not map.is_wall(c + Vector2i(0, k - 1)):
			break
		if map.is_floor(below):
			return {"kind": "face", "row": WALL_CELLS - k}
	if map.doors.has(c) and c.y > 0 and map.is_floor(c + Vector2i.UP):
		return {"kind": "sill"}
	return {"kind": "void"}


func _draw() -> void:
	if map == null:
		return
	var cs := float(map.cell)
	var size := map.size_px()
	draw_rect(Rect2(-Vector2.ONE * MARGIN, size + Vector2.ONE * MARGIN * 2.0), _void)
	for y in map.height:
		for x in map.width:
			var c := Vector2i(x, y)
			var r := Rect2(x * cs, y * cs, cs, cs)
			if map.is_floor(c):
				if _floor:
					var src := Rect2(fposmod(r.position.x, _floor_size), fposmod(r.position.y, _floor_size), cs, cs)
					draw_texture_rect_region(_floor, r, src)
				continue
			if not map.is_wall(c):
				continue
			var part := wall_part(c)
			if part["kind"] == "face" and _wall:
				draw_texture_rect_region(_wall, r, Rect2(0, int(part["row"]) * cs, cs, cs))
			elif part["kind"] == "sill" and _sill:
				draw_texture_rect(_sill, r, false)
			else:
				_draw_rims(c, r)


## Arête claire d'un mur vu d'en haut, du côté où il touche le plancher (murs de côté, mur de devant).
func _draw_rims(c: Vector2i, r: Rect2) -> void:
	if _touches_floor(c + Vector2i.RIGHT):
		draw_rect(Rect2(r.end.x - 2, r.position.y, 2, r.size.y), _rim)
	if _touches_floor(c + Vector2i.LEFT):
		draw_rect(Rect2(r.position.x, r.position.y, 2, r.size.y), _rim.darkened(0.35))
	if _touches_floor(c + Vector2i.UP):
		draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 2), _rim.lightened(0.1))


func _touches_floor(c: Vector2i) -> bool:
	return Rect2i(0, 0, map.width, map.height).has_point(c) and map.is_floor(c)
