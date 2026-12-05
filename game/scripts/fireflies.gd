# version 0.1.0
class_name Fireflies
extends Node2D
## Lucioles (M1-9) : de petits essaims au bord de l'eau, visibles seulement la nuit.
## Un seul nœud dessine toutes les lucioles (pas une lumière par luciole : trop coûteux dans la
## version web). Chaque luciole flotte autour de son point d'attache sur une courbe lente et
## clignote en trois paliers (éteinte, faible, vive), positions arrondies au pixel.
## La couleur est divisée par la teinte ambiante (CanvasModulate) : sous le bleu de la nuit,
## la luciole garde exactement ses couleurs de la palette, comme si elle émettait sa propre lumière.

## Nombre maximal d'essaims et de lucioles par essaim.
const MAX_SWARMS := 10
const PER_SWARM := 9
## Écart minimal entre deux essaims, en cases.
const SWARM_GAP := 9
## Distance maximale à l'eau d'une case d'herbe qui accueille un essaim, en cases.
const NEAR_WATER := 2
## Amplitude de vol autour du point d'attache, en px.
const RANGE := Vector2(26, 14)

## 0 le jour, 1 en pleine nuit (posé par Ambience).
var strength := 0.0
## Teinte ambiante du moment (couleur du CanvasModulate de DayNight), posée par Ambience.
var ambient := Color(1, 1, 1)
var swarms: Array[Vector2] = []
var _flies: Array[Dictionary] = []
var _texture: Texture2D
var _t := 0.0


func setup(map: MapData) -> void:
	name = "Fireflies"
	var d: Dictionary = AssetsDB.manifest().get("ambient", {}).get("firefly", {})
	if not d.is_empty():
		_texture = load(d["texture"])
	swarms.clear()
	_flies.clear()
	var cells := _candidate_cells(map)
	# ordre pseudo-aléatoire mais stable : les essaims ne changent pas d'une partie à l'autre
	cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return _hash(a) < _hash(b))
	var chosen: Array[Vector2i] = []
	for c in cells:
		if chosen.size() >= MAX_SWARMS:
			break
		var far := true
		for o in chosen:
			if absi(o.x - c.x) < SWARM_GAP and absi(o.y - c.y) < SWARM_GAP:
				far = false
				break
		if far:
			chosen.append(c)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for c in chosen:
		var home := map.cell_to_feet(c) - Vector2(0, 10)
		swarms.append(home)
		for i in PER_SWARM:
			_flies.append({
				"home": home + Vector2(rng.randf_range(-20, 20), rng.randf_range(-10, 10)),
				"fx": rng.randf_range(0.15, 0.4), "fy": rng.randf_range(0.2, 0.5),
				"px": rng.randf() * TAU, "py": rng.randf() * TAU,
				"blink": rng.randf_range(0.6, 1.4), "pb": rng.randf() * TAU,
			})
	visible = false


## Cases d'herbe libres à moins de NEAR_WATER cases de l'eau.
func _candidate_cells(map: MapData) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var grass_id := -1
	for t: Dictionary in AssetsDB.terrains():
		if t["name"] == "grass":
			grass_id = int(t["id"])
	for y in map.height:
		for x in map.width:
			var c := Vector2i(x, y)
			if map.terrain_at(c) != grass_id or map.is_blocked(c) or map.is_occupied(c):
				continue
			var near := false
			for dy in range(-NEAR_WATER, NEAR_WATER + 1):
				for dx in range(-NEAR_WATER, NEAR_WATER + 1):
					var n := c + Vector2i(dx, dy)
					if n.x >= 0 and n.y >= 0 and n.x < map.width and n.y < map.height and map.is_water(n):
						near = true
			if near:
				out.append(c)
	return out


static func _hash(c: Vector2i) -> int:
	return (c.x * 73856093) ^ (c.y * 19349663)


func count() -> int:
	return _flies.size()


## Nombre de lucioles allumées en ce moment (0 le jour).
func lit_count() -> int:
	if strength <= 0.0:
		return 0
	var n := 0
	for f in _flies:
		if _brightness(f) > 0.0:
			n += 1
	return n


func set_strength(s: float) -> void:
	strength = clampf(s, 0.0, 1.0)
	visible = strength > 0.0 and _texture != null


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	queue_redraw()


func _brightness(f: Dictionary) -> float:
	var b := sin(_t * f["blink"] + f["pb"]) + sin(_t * f["blink"] * 2.7 + f["pb"]) * 0.4
	if b > 0.55:
		return 1.0
	if b > -0.1:
		return 0.45
	return 0.0


func _draw() -> void:
	for f in _flies:
		var k := _brightness(f) * strength
		if k <= 0.0:
			continue
		var p: Vector2 = f["home"] + Vector2(
			sin(_t * f["fx"] + f["px"]) * RANGE.x * 0.5 + sin(_t * f["fx"] * 2.3 + f["py"]) * 4.0,
			sin(_t * f["fy"] + f["py"]) * RANGE.y * 0.5 + sin(_t * 1.7 + f["px"]) * 2.0)
		var mod := Color(1.0 / maxf(ambient.r, 0.05), 1.0 / maxf(ambient.g, 0.05), 1.0 / maxf(ambient.b, 0.05),
			minf(1.0, k * 1.6))
		if k < 1.0:   # palier faible : couleur assombrie, pas transparente
			mod = Color(mod.r * 0.6, mod.g * 0.6, mod.b * 0.6, 1.0)
		draw_texture(_texture, p.round() - Vector2(1, 1), mod)
