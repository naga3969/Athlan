# version 0.3.0
class_name MapData
extends RefCounted
## Carte au format texte (game/maps/*.txt) : une lettre = une case de 16 px.
## Deux calques de même taille : [terrain] puis [objets]. Lignes commençant par # = commentaires.
## Format pensé pour être lu et modifié en diff, par un humain comme par Claude.

const TERRAIN_CHARS := {
	".": "grass", ":": "dirt", "#": "cobble",
	"~": "water", ">": "water", "<": "water", "^": "water", "v": "water",
}
## Eau courante : le caractère donne le sens du courant. `~` = eau dormante (mare).
const FLOW_CHARS := {">": Vector2.RIGHT, "<": Vector2.LEFT, "^": Vector2.UP, "v": Vector2.DOWN}
const WATER := "water"
const OBJECT_CHARS := {
	"B": "barrel", "C": "crate", "T": "oak", "P": "pine", "M": "larch",
	"R": "rock", "b": "bush", "L": "lamp_post", "i": "reeds", "o": "pebbles",
}
const NPC_CHARS := {"N": "innkeeper"}
const SPAWN_CHAR := "@"

var width := 0
var height := 0
var cell := 16
var terrain := PackedByteArray()   ## identifiant de terrain par case (cf. manifeste)
var water := PackedByteArray()     ## 1 si la case est de l'eau (infranchissable à pied)
var flow := PackedVector2Array()   ## sens du courant par case (zéro = eau dormante ou terre)
var objects: Array[Dictionary] = []  ## {kind: "prop"|"npc", name, cell: Vector2i}
var spawn := Vector2i.ZERO
var errors: PackedStringArray = []


static func load_file(path: String) -> MapData:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		var m := MapData.new()
		m.errors.append("Fichier de carte introuvable : " + path)
		return m
	return parse(f.get_as_text())


static func parse(text: String) -> MapData:
	var m := MapData.new()
	var layers := {"terrain": [], "objets": []}
	var current := ""
	for raw_line in text.split("\n"):
		var line := raw_line.strip_edges(false, true)
		if line.begins_with("#"):
			continue
		if line.begins_with("[") and line.ends_with("]"):
			current = line.substr(1, line.length() - 2)
			continue
		if current in layers and line != "":
			layers[current].append(line)
	var rows: Array = layers["terrain"]
	if rows.is_empty():
		m.errors.append("Calque [terrain] vide")
		return m
	m.height = rows.size()
	m.width = rows[0].length()
	var ids := {}
	for t: Dictionary in AssetsDB.terrains():
		ids[t["name"]] = t["id"]
	m.terrain.resize(m.width * m.height)
	m.water.resize(m.width * m.height)
	m.flow.resize(m.width * m.height)
	for y in m.height:
		var row: String = rows[y]
		if row.length() != m.width:
			m.errors.append("Ligne %d du terrain : %d cases au lieu de %d" % [y, row.length(), m.width])
		for x in m.width:
			var ch := row[x] if x < row.length() else "."
			var t_name: String = TERRAIN_CHARS.get(ch, "grass")
			m.terrain[y * m.width + x] = ids.get(t_name, 0)
			m.water[y * m.width + x] = 1 if t_name == WATER else 0
			m.flow[y * m.width + x] = FLOW_CHARS.get(ch, Vector2.ZERO)
	var orows: Array = layers["objets"]
	for y in orows.size():
		var row: String = orows[y]
		for x in row.length():
			var ch := row[x]
			if ch in OBJECT_CHARS:
				m.objects.append({"kind": "prop", "name": OBJECT_CHARS[ch], "cell": Vector2i(x, y)})
			elif ch in NPC_CHARS:
				m.objects.append({"kind": "npc", "name": NPC_CHARS[ch], "cell": Vector2i(x, y)})
			elif ch == SPAWN_CHAR:
				m.spawn = Vector2i(x, y)
	if m.spawn.x < m.width and m.spawn.y < m.height and m.is_water(m.spawn):
		m.errors.append("Le héros démarre dans l'eau (case %s)" % m.spawn)
	return m


func terrain_at(c: Vector2i) -> int:
	return terrain[c.y * width + c.x]


func is_water(c: Vector2i) -> bool:
	return water[c.y * width + c.x] == 1


func flow_at(c: Vector2i) -> Vector2:
	return flow[c.y * width + c.x]


## Position des pieds d'un objet posé dans une case (milieu bas de la case).
func cell_to_feet(c: Vector2i) -> Vector2:
	return Vector2(c.x * cell + cell * 0.5, c.y * cell + cell - 1)


func size_px() -> Vector2:
	return Vector2(width, height) * cell
