# version 0.2.0
class_name Waypoint
extends RefCounted
## Repère suivi (M3-7) : une case d'une carte, que la mini-carte et la grande carte montrent.
## C'est la quête suivie qui le pose (M3-6, `Quests.sync_waypoint`) ; les captures aussi
## (`--waypoint=carte:x,y` ou `carte:x,y:r`). Un rayon `radius` > 0 en fait une **zone** (Q27) :
## la mini-carte dessine un cercle pâle au lieu du losange.
##
## Sur une autre carte que celle du repère, la mini-carte montre la **porte** par laquelle on s'en
## rapproche : le chemin le plus court en portes franchies, d'après les sections `[portes]` des
## cartes (lues une fois, puis gardées).

const MAP_DIR := "res://maps/"
const NONE := Vector2i(-1, -1)

## Carte du repère (nom du fichier sans « .txt ») ; vide = pas de repère.
static var map_id := ""
static var cell := NONE
## Ce que dit le repère (l'étape de quête), écrit sous la grande carte.
static var label := ""
## Rayon de la zone, en cases (0 = repère précis).
static var radius := 0
## Portes de chaque carte déjà lue : id → {case: {map, door}}.
static var _doors := {}


static func set_target(p_map: String, p_cell: Vector2i, p_label := "", p_radius := 0) -> void:
	map_id = p_map
	cell = p_cell
	label = p_label
	radius = maxi(p_radius, 0)


static func clear() -> void:
	map_id = ""
	cell = NONE
	label = ""
	radius = 0


static func active() -> bool:
	return not map_id.is_empty()


## Lit `--waypoint=carte:x,y` ou `carte:x,y:r` (zone) (captures). Rend false si le texte est mal écrit.
static func parse_arg(text: String) -> bool:
	var parts := text.split(":")
	if parts.size() == 3 and parts[2].strip_edges().is_valid_int():
		if not parse_arg(parts[0] + ":" + parts[1]):
			return false
		radius = maxi(int(parts[2]), 0)
		return true
	if parts.size() != 2:
		return false
	var xy := parts[1].split(",")
	if xy.size() != 2 or not xy[0].strip_edges().is_valid_int() or not xy[1].strip_edges().is_valid_int():
		return false
	set_target(parts[0].strip_edges(), Vector2i(int(xy[0]), int(xy[1])))
	return true


## Case à montrer sur la carte `m` : le repère lui-même s'il est sur cette carte, sinon la porte
## de `m` par laquelle on s'en rapproche (la plus proche de `from` à nombre de portes égal).
## NONE s'il n'y a pas de repère ou pas de chemin.
static func cell_on(m: MapData, from := NONE) -> Vector2i:
	if not active() or m == null:
		return NONE
	if m.id == map_id:
		return cell
	_doors[m.id] = m.doors
	var best := NONE
	var best_d := INF
	for c: Vector2i in _first_doors(m.id):
		var d := 0.0 if from == NONE else Vector2(c - from).length()
		if best == NONE or d < best_d:
			best = c
			best_d = d
	return best


## Portes de la carte `from_id` qui commencent un plus court chemin vers la carte du repère.
static func _first_doors(from_id: String) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	# Parcours en largeur : chaque nœud garde la porte de départ qui y mène.
	var frontier: Array = []
	# Carte → profondeur où on l'a vue : deux portes de départ qui mènent à la même carte à la
	# même profondeur sont gardées toutes les deux.
	var seen := {from_id: 0}
	var depth := 0
	for c: Vector2i in doors_of(from_id):
		frontier.append([str(doors_of(from_id)[c]["map"]), c])
	while not frontier.is_empty() and found.is_empty():
		depth += 1
		var next: Array = []
		for pair: Array in frontier:
			var mid: String = pair[0]
			if mid == map_id:
				if not found.has(pair[1]):
					found.append(pair[1])
				continue
			if seen.has(mid) and seen[mid] < depth:
				continue
			seen[mid] = depth
			var links := doors_of(mid)
			for c: Vector2i in links:
				next.append([str(links[c]["map"]), pair[1]])
		frontier = next
	return found


## Portes de la carte `id` (section `[portes]`), lues une fois.
static func doors_of(id: String) -> Dictionary:
	if not _doors.has(id):
		var path := MAP_DIR + id + ".txt"
		_doors[id] = MapData.load_file(path).doors if FileAccess.file_exists(path) else {}
	return _doors[id]
