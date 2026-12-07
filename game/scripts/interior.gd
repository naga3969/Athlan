# version 0.2.1
class_name Interior
extends Node2D
## Dessin d'une carte d'intérieur (M2-5), à la place du shader du sol : plancher (`_`), mur du
## fond vu de face (les deux cases de `X` juste au-dessus du plancher), seuil de pierre aux portes
## percées dans le mur de devant, et le vide sombre partout ailleurs (au-delà des murs et autour
## de la carte, pour qu'une petite pièce soit cernée de noir quand la caméra la centre).
## Les murs sont rendus infranchissables par un StaticBody2D (mêmes rectangles que l'eau).
##
## M2-6 : les murs de côté et de devant ont un chaperon d'enduit (le dessus du mur, vu d'en haut,
## sur WALL_CAP px) ; un passage percé dans un mur du fond a ses jambages de bois. Les fenêtres
## (`F`) du mur du fond montrent leurs carreaux ; celles du mur de devant, vues d'en haut, un
## liseré de verre. Chaque fenêtre pose une lumière du groupe « windows » tournée vers la pièce :
## DayNight règle son énergie selon l'heure (le jour entre, la nuit rien).
## Textures et couleurs : section « interior » du manifeste (tools/assetgen/interior.py).
##
## M2-9 : le vide autour de la pièce est un enfant à part, insensible aux lumières (`light_mask`
## à 0) : sinon le feu et les fenêtres y peignaient un halo lisse, hors des murs (DA § À éviter).

## Marge de vide dessinée autour de la carte (px).
const MARGIN := 2048.0
## Hauteur du mur du fond, en cases.
const WALL_CELLS := 2
## Épaisseur du chaperon des murs vus d'en haut (px).
const WALL_CAP := 4
## Le chaperon du mur de devant, sous les fenêtres, brûlait au blanc pur en plein jour (M2-9) :
## il est un peu plus sourd que l'enduit clair.
const CAP_FRONT_SHADE := 0.15
## Lumière d'une fenêtre en plein jour : énergie et portée (px).
const WINDOW_ENERGY := 1.3
const WINDOW_RANGE := 128.0
## Une fenêtre du mur de devant donne au sud, sous le chaperon qu'elle éclaire à bout portant :
## moins forte, sinon le chaperon brûle au blanc pur en plein jour (M2-9).
const FRONT_WINDOW_FACTOR := 0.55

var map: MapData
var body: StaticBody2D
var _floor: CanvasTexture
var _wall: CanvasTexture
var _sill: CanvasTexture
var _wall_window: CanvasTexture
var _cap := Color("#c9b99a")
var _glass := Color("#a9c3c8")
## Lumières des fenêtres (groupe « windows »).
var window_lights: Array[PointLight2D] = []
var _floor_size := 64
var _void := Color("#120e0d")
var _rim := Color("#5a3f2c")
## Fond de vide, dessiné sous la pièce et jamais éclairé.
var void_fill: ColorRect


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
		if d.has("wall_window"):
			_wall_window = AssetsDB.canvas_texture(d["wall_window"]["texture"], d["wall_window"]["normal"])
		_void = Color(d["colors"]["void"])
		_rim = Color(d["colors"]["rim"])
		_cap = Color(d["colors"].get("cap", _cap.to_html()))
		_glass = Color(d["colors"].get("glass", _glass.to_html()))
	void_fill = ColorRect.new()
	void_fill.name = "Void"
	void_fill.color = _void
	void_fill.light_mask = 0
	void_fill.show_behind_parent = true
	void_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	void_fill.position = -Vector2.ONE * MARGIN
	void_fill.size = m.size_px() + Vector2.ONE * MARGIN * 2.0
	add_child(void_fill)
	body = StaticBody2D.new()
	body.name = "Walls"
	add_child(body)
	WaterBody.add_rows(body, m, m.is_wall)
	_add_window_lights()
	queue_redraw()


## Une lumière par fenêtre, posée dans la pièce juste devant elle : sous le mur du fond (elle
## éclaire le plancher vers le bas), ou juste au-dessus du mur de devant.
func _add_window_lights() -> void:
	var cs := float(map.cell)
	for y in map.height:
		for x in map.width:
			var c := Vector2i(x, y)
			if not map.is_window(c):
				continue
			var part := wall_part(c)
			var pos := Vector2((x + 0.5) * cs, 0.0)
			var energy := WINDOW_ENERGY
			if part["kind"] == "face":
				pos.y = (y + WALL_CELLS - int(part["row"])) * cs + cs * 0.5   # premier rang du plancher
			else:
				pos.y = y * cs - cs * 0.5                                      # rang du plancher au-dessus
				energy *= FRONT_WINDOW_FACTOR
			var l := PointLight2D.new()
			l.name = "Window_%d_%d" % [x, y]
			l.texture = AssetsDB.light_texture()
			l.texture_scale = WINDOW_RANGE / 128.0
			l.position = pos
			l.height = 16.0
			l.energy = energy
			l.set_meta("base_energy", energy)
			l.add_to_group("windows")
			add_child(l)
			window_lights.append(l)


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
				var tex := _wall
				if _wall_window and _face_has_window(c, int(part["row"])):
					tex = _wall_window
				draw_texture_rect_region(tex, r, Rect2(0, int(part["row"]) * cs, cs, cs))
				_draw_jambs(c, r)
			elif part["kind"] == "sill" and _sill:
				draw_texture_rect(_sill, r, false)
			else:
				_draw_rims(c, r)


## Une colonne du mur du fond est percée d'une fenêtre si l'une de ses deux cases est un `F`.
func _face_has_window(c: Vector2i, row: int) -> bool:
	var top := c - Vector2i(0, row)
	for k in WALL_CELLS:
		if map.is_window(top + Vector2i(0, k)):
			return true
	return false


## Jambages de bois d'un passage percé dans le mur du fond (plancher à gauche ou à droite).
func _draw_jambs(c: Vector2i, r: Rect2) -> void:
	if _touches_floor(c + Vector2i.RIGHT):
		draw_rect(Rect2(r.end.x - 3, r.position.y, 3, r.size.y), _rim.darkened(0.2))
		draw_rect(Rect2(r.end.x - 1, r.position.y, 1, r.size.y), _rim.darkened(0.5))
	if _touches_floor(c + Vector2i.LEFT):
		draw_rect(Rect2(r.position.x, r.position.y, 3, r.size.y), _rim.lightened(0.15))


## Chaperon d'un mur vu d'en haut, du côté où il touche le plancher (murs de côté, mur de devant) :
## une bande d'enduit claire bordée d'une arête de bois ; une fenêtre du mur de devant y montre
## un liseré de verre.
func _draw_rims(c: Vector2i, r: Rect2) -> void:
	var t := float(WALL_CAP)
	if _touches_floor(c + Vector2i.RIGHT):
		draw_rect(Rect2(r.end.x - t, r.position.y, t, r.size.y), _cap.darkened(0.25))
		draw_rect(Rect2(r.end.x - t, r.position.y, 1, r.size.y), _rim.darkened(0.35))
	if _touches_floor(c + Vector2i.LEFT):
		draw_rect(Rect2(r.position.x, r.position.y, t, r.size.y), _cap.darkened(0.45))
		draw_rect(Rect2(r.position.x + t - 1, r.position.y, 1, r.size.y), _rim.darkened(0.5))
	if _touches_floor(c + Vector2i.UP):
		draw_rect(Rect2(r.position.x, r.position.y, r.size.x, t), _cap.darkened(CAP_FRONT_SHADE))
		draw_rect(Rect2(r.position.x, r.position.y + t - 1, r.size.x, 1), _rim.lightened(0.1))
		if map.is_window(c):
			draw_rect(Rect2(r.position.x + 3, r.position.y + 1, r.size.x - 6, 2), _glass)
			draw_rect(Rect2(r.position.x + 7, r.position.y + 1, 2, 2), _rim)


func _touches_floor(c: Vector2i) -> bool:
	return Rect2i(0, 0, map.width, map.height).has_point(c) and map.is_floor(c)
