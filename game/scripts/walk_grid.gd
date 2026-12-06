# version 0.1.0
class_name WalkGrid
extends RefCounted
## Grille de marche des PNJ (M2-7) : une case de carte = une case de grille, recherche de chemin
## A* (AStarGrid2D). Sont infranchissables : l'eau hors ponton, les falaises, les murs et le vide
## d'un intérieur, l'emprise des bâtiments (porte comprise : on s'arrête sur le seuil) et les cases
## touchées par l'emprise au sol d'un décor solide (manifeste « footprint »).
## Diagonales permises seulement si les deux cases voisines sont libres : pas de coin coupé.

var map: MapData
var astar := AStarGrid2D.new()


func _init(m: MapData) -> void:
	map = m
	astar.region = Rect2i(0, 0, m.width, m.height)
	astar.cell_size = Vector2(m.cell, m.cell)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()
	for y in m.height:
		for x in m.width:
			var c := Vector2i(x, y)
			if m.is_blocked(c) or m.is_occupied(c) or (m.interior and not m.is_floor(c)):
				astar.set_point_solid(c)
	for o: Dictionary in m.objects:
		if o["kind"] == "prop":
			for c in prop_cells(m, o["name"], o["cell"]):
				astar.set_point_solid(c)


## Cases touchées par l'emprise au sol d'un décor solide posé en `cell` (vide s'il n'est pas solide).
static func prop_cells(m: MapData, p_name: String, cell: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var d := AssetsDB.prop(p_name)
	if d.is_empty() or not d.get("solid", true) or d.get("flat", false):
		return out
	var fp: Array = d["footprint"]
	var feet := m.cell_to_feet(cell)
	var r := Rect2(feet + Vector2(fp[0], fp[1]), Vector2(fp[2], fp[3]))
	var c0 := Vector2i(floori((r.position.x + 0.5) / m.cell), floori((r.position.y + 0.5) / m.cell))
	var c1 := Vector2i(floori((r.end.x - 0.5) / m.cell), floori((r.end.y - 0.5) / m.cell))
	for y in range(c0.y, c1.y + 1):
		for x in range(c0.x, c1.x + 1):
			if x >= 0 and y >= 0 and x < m.width and y < m.height:
				out.append(Vector2i(x, y))
	return out


func is_walkable(c: Vector2i) -> bool:
	return astar.is_in_boundsv(c) and not astar.is_point_solid(c)


## Chemin de case en case de `from` à `to` (les deux comprises) ; vide s'il n'y en a pas.
## `avoid` : cases à éviter pour cette recherche seulement (le héros qui barre le passage).
func find(from: Vector2i, to: Vector2i, avoid: Array[Vector2i] = []) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not is_walkable(to) or not astar.is_in_boundsv(from):
		return out
	var restore: Array[Vector2i] = []
	for c in avoid:
		if c != from and c != to and is_walkable(c):
			astar.set_point_solid(c)
			restore.append(c)
	var was_solid := astar.is_point_solid(from)
	astar.set_point_solid(from, false)  # le PNJ peut être posé de travers au départ
	out.assign(astar.get_id_path(from, to))
	astar.set_point_solid(from, was_solid)
	for c in restore:
		astar.set_point_solid(c, false)
	return out
