# version 0.3.2
class_name MiniMap
extends CanvasLayer
## Mini-carte et grande carte (M3-7, DA § Interface « Mini-carte »).
##
## La carte est **dessinée depuis la carte texte** : un pixel par case dehors (trois dans un
## intérieur, trop petit sinon), des encres sourdes de la palette (herbe, chemins, pavés, eau et
## rive, falaises, emprise des bâtiments, portes, arbres en taches, plancher, murs, meubles).
## L'image est faite une fois au chargement de la carte (`build_image`).
##
## - **Mini-carte** : en haut à droite, sous l'horloge, sur la planche de l'interface ; le héros
##   au centre (sauf près des bords de la carte, comme la caméra ; flèche dans le sens du regard) ; le repère suivi (`Waypoint`) en losange, ou une
##   pointe au bord s'il est hors du cadre ; sur une autre carte, le repère montre la porte par
##   laquelle on s'en rapproche.
## - **Grande carte** : touche **M** *(proposé)* : la carte entière sur la grande planche des
##   écrans (comme l'inventaire), avec le nom des repères de la carte (section `[reperes]`) ;
##   le temps s'arrête ; M ou Échap la ferme.
## Calque à part : la nuit ne l'assombrit pas.

signal opened
signal closed

## Cadre de la mini-carte (bord de planche compris), en haut à droite sous l'horloge.
const FRAME_SIZE := Vector2(96, 64)
const MARGIN := 6
const FRAME_TOP := 20
## Bord de la planche autour du dessin.
const INSET := 4
## Grande carte : même planche que l'inventaire.
const PANEL := Rect2(70, 34, 500, 292)
const PAD := 8
const FOOTER_H := 20
const TITLE_H := 20
## Pixels par case : dehors, dans un intérieur ; grande carte : au plus.
const SCALE_OUT := 1
const SCALE_IN := 3
const BIG_SCALE_MAX := 12
## Étiquette sous les noms de repères de la grande carte (passe de DA de M3) : hauteur et opacité.
const LABEL_H := 12
const LABEL_PLATE_ALPHA := 0.72
const TREES := ["oak", "pine", "larch"]
## Meubles (intérieurs) : largeur en cases ; 3 = centré sur sa case, 2 = sa case et celle de droite.
const FURNITURE := {"hearth": 3, "kitchen_hearth": 3, "counter": 3, "table": 2, "kitchen_table": 2,
	"inn_bench": 2, "dresser": 2, "stairs": 2, "barrel": 1, "crate": 1, "chest": 1}

var map: MapData
var hero: Hero
var day_night: DayNight
var texture: ImageTexture
## Grande carte ouverte.
var is_open := false
## Cadre de la mini-carte à l'écran (calculé d'après la taille de la vue).
var frame := Rect2()
var small: Control
var big: Control
var _veil: ColorRect
## Noms des repères placés à la dernière image de la grande carte (tests).
var placed_labels: PackedStringArray = []
## Étiquettes des noms écrits sur la grande carte, en coordonnées d'écran (passe de DA de M3).
var label_rects: Array[Rect2] = []


func setup(m: MapData, p_hero: Hero, dn: DayNight) -> void:
	map = m
	hero = p_hero
	day_night = dn


func _ready() -> void:
	name = "MiniMap"
	layer = 5
	texture = ImageTexture.create_from_image(build_image(map))
	var view := get_viewport().get_visible_rect().size if get_viewport() else Vector2(640, 360)
	frame = Rect2(Vector2(view.x - MARGIN - FRAME_SIZE.x, FRAME_TOP), FRAME_SIZE)
	small = Control.new()
	small.mouse_filter = Control.MOUSE_FILTER_IGNORE
	small.set_anchors_preset(Control.PRESET_FULL_RECT)
	small.draw.connect(_draw_small)
	add_child(small)
	# La grande carte est sur un calque plus haut (comme l'inventaire) : un second CanvasLayer.
	var top := CanvasLayer.new()
	top.layer = 8
	add_child(top)
	_veil = ColorRect.new()
	_veil.color = Color(UiStyle.color("shadow"), 0.55)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	top.add_child(_veil)
	big = Control.new()
	big.mouse_filter = Control.MOUSE_FILTER_IGNORE
	big.set_anchors_preset(Control.PRESET_FULL_RECT)
	big.draw.connect(_draw_big)
	top.add_child(big)
	_veil.visible = false
	big.visible = false


static func colors() -> Dictionary:
	return AssetsDB.manifest().get("ui", {}).get("minimap", {})


static func col(key: String) -> Color:
	return Color(colors().get(key, "#ff00ff"))


## Pixels par case sur la mini-carte.
func scale_px() -> int:
	return SCALE_IN if map.interior else SCALE_OUT


# --- L'image de la carte ---------------------------------------------------------------------

## Image de la carte, un pixel par case (transparent hors des intérieurs).
static func build_image(m: MapData) -> Image:
	var img := Image.create(maxi(m.width, 1), maxi(m.height, 1), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var terrains: Dictionary = AssetsDB.manifest().get("terrains", {})
	var dirt := int(terrains.get("dirt", {}).get("id", -1))
	var cobble := int(terrains.get("cobble", {}).get("id", -1))
	for y in m.height:
		for x in m.width:
			var c := Vector2i(x, y)
			var k := ""
			if m.interior:
				if m.is_floor(c):
					k = "floor"
				elif m.is_wall(c) and _near_floor(m, c):
					k = "wall"  # seulement les murs qui bordent une pièce : le reste est du vide
			elif m.is_pier(c):
				k = "pier"
			elif m.is_water(c):
				k = "shore" if _touches_land(m, c) else "water"
			elif m.is_cliff(c):
				k = "cliff_edge" if _cliff_face(m, c) else "cliff"
			else:
				var t := m.terrain_at(c)
				k = "dirt" if t == dirt else ("cobble" if t == cobble else "grass")
			if not k.is_empty():
				img.set_pixel(x, y, col(k))
	var building := col("building")
	for y in m.height:
		for x in m.width:
			if m.is_occupied(Vector2i(x, y)):
				img.set_pixel(x, y, building)
	for o: Dictionary in m.objects:
		var c: Vector2i = o["cell"]
		if o["kind"] != "prop":
			continue
		if o["name"] in TREES:
			# Une tache de 3 × 3, plus sombre au cœur, sans manger les bâtiments ni l'eau : des
			# arbres espacés de 3 ou 4 cases font une forêt d'un seul tenant, piquée de cœurs.
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var p := c + Vector2i(dx, dy)
					if _inside(m, p) and not m.is_occupied(p) and not m.is_water(p) and img.get_pixelv(p) != col("tree_core"):
						img.set_pixelv(p, col("tree_core") if dx == 0 and dy == 0 else col("tree"))
		elif m.interior and FURNITURE.has(o["name"]):
			var w: int = FURNITURE[o["name"]]
			var x0: int = c.x - 1 if w == 3 else c.x
			for x in range(x0, x0 + w):
				if _inside(m, Vector2i(x, c.y)):
					img.set_pixel(x, c.y, col("furniture"))
	var door := col("door_in") if m.interior else col("door")
	for c: Vector2i in m.doors:
		if _inside(m, c):
			img.set_pixel(c.x, c.y, door)
	return img


static func _inside(m: MapData, c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < m.width and c.y < m.height


static func _near_floor(m: MapData, c: Vector2i) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var p := c + Vector2i(dx, dy)
			if _inside(m, p) and m.is_floor(p):
				return true
	return false


static func _touches_land(m: MapData, c: Vector2i) -> bool:
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var p := c + d
		if _inside(m, p) and not m.is_water(p):
			return true
	return false


## Les trois cases du bas d'une colonne de falaise : la face de roche.
static func _cliff_face(m: MapData, c: Vector2i) -> bool:
	for k in range(1, 4):
		var p := c + Vector2i(0, k)
		if _inside(m, p) and not m.is_cliff(p):
			return true
	return false


# --- Ce que la carte montre ------------------------------------------------------------------

func hero_cell() -> Vector2i:
	return Vector2i(floori(hero.position.x / map.cell), floori(hero.position.y / map.cell))


## Case du repère sur cette carte (le repère, ou la porte qui s'en rapproche) ; NONE sinon.
func target_cell() -> Vector2i:
	return Waypoint.cell_on(map, hero_cell())


## Rectangle de la carte (en cases) que montre la mini-carte : centré sur le héros, mais retenu
## aux bords de la carte comme la caméra (pas de vide inutile) ; une carte plus petite que le
## cadre y est centrée.
func view_cells() -> Rect2:
	var s := float(scale_px())
	var inner := frame.grow(-INSET)
	var size := inner.size / s
	var center := hero.position / float(map.cell)
	var pos := (center - size * 0.5).floor()
	var dims := Vector2(map.width, map.height)
	for i in 2:
		if dims[i] <= size[i]:
			pos[i] = floorf((dims[i] - size[i]) * 0.5)
		else:
			pos[i] = clampf(pos[i], 0.0, dims[i] - size[i])
	return Rect2(pos, size)


## Position à l'écran du milieu d'une case, sur la mini-carte ; `clamped` = ramenée au bord.
func small_point(c: Vector2i) -> Dictionary:
	var s := float(scale_px())
	var inner := frame.grow(-INSET)
	var v := view_cells()
	var p := inner.position + (Vector2(c) - v.position) * s + Vector2(s, s) * 0.5
	p = p.floor()
	var box := inner.grow(-3)
	var q := p.clamp(box.position, box.end - Vector2.ONE)
	return {"pos": q, "clamped": q != p, "raw": p}


# --- Ouvrir, fermer la grande carte ----------------------------------------------------------

func open() -> void:
	if is_open:
		return
	is_open = true
	_veil.visible = true
	big.visible = true
	small.visible = false
	if hero:
		hero.frozen = true
	if day_night:
		day_night.paused = true
	big.queue_redraw()
	opened.emit()


func close() -> void:
	if not is_open:
		return
	is_open = false
	_veil.visible = false
	big.visible = false
	small.visible = true
	if hero:
		hero.frozen = false
	if day_night:
		day_night.paused = false
	closed.emit()


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


func _process(_delta: float) -> void:
	if small.visible:
		small.queue_redraw()


func _input(event: InputEvent) -> void:
	if not is_open:
		if event.is_action_pressed("map") and not event.is_echo() and _may_open():
			open()
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()  # rien ne passe au monde tant que la carte est ouverte
	if event.is_echo():
		return
	if event.is_action_pressed("map") or event.is_action_pressed("ui_cancel"):
		close()
	elif event is InputEventMouseButton and event.pressed and not PANEL.has_point(event.position):
		close()


## Pas de grande carte par-dessus une conversation, un autre écran ou un passage de porte.
func _may_open() -> bool:
	if hero == null or not is_instance_valid(hero):
		return false
	var main := get_parent()
	if main == null:
		return true
	if main.get("travelling") == true:
		return false
	var inter = main.get("interaction")
	if inter != null and is_instance_valid(inter) and inter.showing != null:
		return false
	for k in ["inventory_screen", "container_screen", "alchemy_screen", "pause_menu", "journal", "books_screen"]:
		var s = main.get(k)
		if s != null and is_instance_valid(s) and s.is_open:
			return false
	return true


# --- Dessin ----------------------------------------------------------------------------------

func _draw_small() -> void:
	if map == null or hero == null:
		return
	var ci := small
	ci.draw_style_box(UiStyle.panel(), frame)
	var inner := frame.grow(-INSET)
	ci.draw_rect(inner, col("void"))
	var s := float(scale_px())
	var v := view_cells()
	# Partie de l'image dans le cadre (le reste est le vide, hors de la carte).
	var src := v.intersection(Rect2(Vector2.ZERO, Vector2(map.width, map.height)))
	if src.size.x > 0 and src.size.y > 0:
		var dst := Rect2(inner.position + (src.position - v.position) * s, src.size * s)
		ci.draw_texture_rect_region(texture, dst, src)
	var t := target_cell()
	if t != Waypoint.NONE:
		var tp := small_point(t)
		var zone := zone_px(s)
		if zone > 0.0 and not inner.grow(zone).has_point(tp["raw"]):
			_draw_pointer(ci, tp["pos"], (tp["raw"] - tp["pos"]).normalized())
		elif zone > 0.0:
			_draw_zone(ci, tp["raw"], zone, inner)
		elif tp["clamped"]:
			_draw_pointer(ci, tp["pos"], (tp["raw"] - tp["pos"]).normalized())
		else:
			_draw_diamond(ci, tp["pos"])
	_draw_hero(ci, small_point(hero_cell())["pos"], hero.sprite.direction if hero.sprite else "down")


func big_scale() -> int:
	var area := Vector2(PANEL.size.x - PAD * 2, PANEL.size.y - TITLE_H - FOOTER_H - 8)
	return clampi(int(floorf(minf(area.x / map.width, area.y / map.height))), 1, BIG_SCALE_MAX)


## Coin haut gauche du dessin de la grande carte.
func big_origin() -> Vector2:
	var s := big_scale()
	var area := Rect2(PANEL.position + Vector2(PAD, TITLE_H + 4), Vector2(PANEL.size.x - PAD * 2, PANEL.size.y - TITLE_H - FOOTER_H - 8))
	return (area.position + (area.size - Vector2(map.width, map.height) * s) * 0.5).floor()


func _draw_big() -> void:
	if map == null or hero == null:
		return
	var ci := big
	var o := PANEL.position
	var asc := UiStyle.ascent()
	ci.draw_style_box(UiStyle.panel(), PANEL)
	UiStyle.draw_text(ci, o + Vector2(PAD, 4 + asc), "Carte", UiStyle.color("accent"))
	var s := float(big_scale())
	var org := big_origin()
	var size := Vector2(map.width, map.height) * s
	ci.draw_rect(Rect2(org - Vector2.ONE, size + Vector2(2, 2)), UiStyle.color("shadow"))
	ci.draw_texture_rect(texture, Rect2(org, size), false)
	var half := Vector2(s, s) * 0.5
	# Noms des repères : à droite du point, sinon à gauche ; un nom qui en chevaucherait un autre
	# ou sortirait de la planche n'est pas écrit.
	placed_labels.clear()
	label_rects.clear()
	var taken := label_rects
	var inside := PANEL.grow(-PAD)
	for lm: Dictionary in map.landmarks:
		var p := (org + Vector2(lm["cell"]) * s + half).floor()
		var w := UiStyle.text_width(lm["name"]) - 1.0
		for side in [1, -1]:
			var x: float = p.x + 4.0 if side == 1 else p.x - 4.0 - w
			# Étiquette sombre sous le nom (passe de DA de M3) : sans elle, un nom en sourdine
			# posé sur les pavés, un toit ou le ponton ne se lisait plus.
			var r := Rect2(x - 2, p.y - 4, w + 4, LABEL_H)
			if not inside.encloses(r):
				continue
			var free := true
			for q in taken:
				if q.intersects(r):
					free = false
					break
			if not free:
				continue
			taken.append(r)
			var plate := UiStyle.color("shadow")
			plate.a = LABEL_PLATE_ALPHA
			ci.draw_rect(r, plate)
			ci.draw_rect(Rect2(p - Vector2.ONE, Vector2(3, 3)), UiStyle.color("shadow"))
			ci.draw_rect(Rect2(p, Vector2.ONE), UiStyle.color("text"))
			UiStyle.draw_text(ci, Vector2(x, p.y + 4), lm["name"], UiStyle.color("dim"))
			placed_labels.append(lm["name"])
			break
	var t := target_cell()
	if t != Waypoint.NONE:
		var zp := (org + Vector2(t) * s + half).floor()
		if zone_px(s) > 0.0:
			_draw_zone(ci, zp, zone_px(s), Rect2(org, Vector2(map.width, map.height) * s))
		else:
			_draw_diamond(ci, zp)
	_draw_hero(ci, (org + Vector2(hero_cell()) * s + half).floor(), hero.sprite.direction if hero.sprite else "down")
	# Pied : repère suivi, et la touche pour fermer.
	var fy := o.y + PANEL.size.y - FOOTER_H
	ci.draw_rect(Rect2(o.x + PAD, fy, PANEL.size.x - PAD * 2, 1), UiStyle.color("shadow"))
	var base := fy + 5 + asc
	if Waypoint.active():
		var txt := Waypoint.label if not Waypoint.label.is_empty() else "Repère suivi"
		_draw_diamond(ci, Vector2(o.x + PAD + 3, fy + 10))
		UiStyle.draw_text(ci, Vector2(o.x + PAD + 10, base), txt, UiStyle.color("text"))
	var close_w := UiStyle.text_width("Fermer") - 1.0
	var key_w := maxf(UiStyle.key_texture().get_width(), UiStyle.text_width("M") + 3.0)
	var kx := o.x + PANEL.size.x - PAD - close_w - 4 - key_w
	UiStyle.draw_key_label(ci, Vector2(kx, fy + 4), "M")
	UiStyle.draw_text(ci, Vector2(kx + key_w + 4, base), "Fermer", UiStyle.color("dim"))


## Flèche du héros (5 × 3 px pointe comprise, contour sombre), dans le sens du regard.
func _draw_hero(ci: CanvasItem, p: Vector2, dir: String) -> void:
	var pts := [Vector2(0, -2), Vector2(-1, -1), Vector2(0, -1), Vector2(1, -1),
		Vector2(-2, 0), Vector2(-1, 0), Vector2(0, 0), Vector2(1, 0), Vector2(2, 0),
		Vector2(-1, 1), Vector2(0, 1), Vector2(1, 1)]
	var shape: Array[Vector2] = []
	for q: Vector2 in pts:
		match dir:
			"down":
				shape.append(Vector2(q.x, -q.y))
			"left":
				shape.append(Vector2(q.y, q.x))
			"right":
				shape.append(Vector2(-q.y, q.x))
			_:
				shape.append(q)
	_draw_pixels(ci, p, shape, col("hero"))


## Rayon à l'écran de la zone du repère (Q27), à `s` px par case ; 0 si le repère est précis ou
## si l'on montre une porte (le repère est sur une autre carte).
func zone_px(s: float) -> float:
	if Waypoint.radius <= 0 or map == null or Waypoint.map_id != map.id:
		return 0.0
	return maxf(Waypoint.radius * s, 3.0)


## Zone du repère (Q27) : un disque pâle cerclé de la couleur du repère, coupé au cadre `clip`.
## Pas de centre marqué : la zone dit « par ici », pas « là ».
func _draw_zone(ci: CanvasItem, center: Vector2, rad: float, clip: Rect2) -> void:
	var c := col("target")
	var fill := Color(c, 0.22)
	var ring := Color(c, 0.85)
	var n := ceili(rad) + 1
	for y in range(-n, n + 1):
		for x in range(-n, n + 1):
			var p := center.floor() + Vector2(x, y)
			if not clip.has_point(p):
				continue
			var d := Vector2(x, y).length()
			if d > rad:
				continue
			ci.draw_rect(Rect2(p, Vector2.ONE), ring if d > rad - 1.0 else fill)


## Losange du repère (5 × 5), contour sombre.
func _draw_diamond(ci: CanvasItem, p: Vector2) -> void:
	var shape: Array[Vector2] = []
	for y in range(-2, 3):
		for x in range(-2, 3):
			if absi(x) + absi(y) <= 2:
				shape.append(Vector2(x, y))
	_draw_pixels(ci, p, shape, col("target"))


## Pointe au bord de la mini-carte, tournée vers le repère hors du cadre.
func _draw_pointer(ci: CanvasItem, p: Vector2, dir: Vector2) -> void:
	var shape: Array[Vector2] = []
	var side := Vector2(-dir.y, dir.x)
	for k in range(0, 3):
		for w in range(-(2 - k), 3 - k):
			shape.append((dir * (k - 1) + side * w).round())
	_draw_pixels(ci, p, shape, col("target"))


## Dessine des pixels pleins avec un contour d'un pixel (les 8 voisins libres).
func _draw_pixels(ci: CanvasItem, p: Vector2, shape: Array[Vector2], c: Color) -> void:
	var filled := {}
	for q in shape:
		filled[q] = true
	var outline := col("outline")
	for q in shape:
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				var n := q + Vector2(dx, dy)
				if not filled.has(n):
					ci.draw_rect(Rect2(p + n, Vector2.ONE), outline)
	for q in shape:
		ci.draw_rect(Rect2(p + q, Vector2.ONE), c)
