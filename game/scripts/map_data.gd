# version 0.23.0
class_name MapData
extends RefCounted
## Carte au format texte (game/maps/*.txt) : une lettre = une case de 16 px.
## Deux calques de même taille : [terrain] puis [objets]. Lignes commençant par # = commentaires.
## Format pensé pour être lu et modifié en diff, par un humain comme par Claude.
## Section facultative [reperes] : une ligne « Nom : x,y » par point d'intérêt (case), pour la
## téléportation du menu de débogage.
## Section facultative [contenus] (M2-4, M3-3) : une ligne « x,y : objet n, objet n » par coffre,
## la liste des objets qu'il contient au début de la partie (`pain_seigle 2, chandelle 3` ; sans
## nombre, un seul). Un coffre sans ligne est vide.
## Section facultative [au_sol] (M3-3) : une ligne « x,y : objet n, … » par case où des objets
## sont posés par terre au début de la partie (case franchissable).
## Section facultative [proprietaires] (M3-3) : une ligne « x,y : qui » : le coffre ou les objets
## au sol de cette case appartiennent à quelqu'un ; les prendre, c'est voler.
## Section facultative [portes] (M2-5) : une ligne « x,y : carte x,y » par porte : la case de la
## porte, la carte où elle mène et la case de la porte d'arrivée dans cette carte (on arrive sur
## son seuil). Une porte est la case de porte d'un bâtiment (dehors) ou une case de mur qui
## touche le plancher (dedans) ; son seuil est la case franchissable voisine.
## Section facultative [plantes] (M4-1) : une ligne « x,y : espèce » par plante qu'on cueille
## (`game/plantes/`), sur une case franchissable, sans objet ni autre plante.
## Section facultative [sauterelles] (M4-6b) : une ligne « x,y » par endroit où l'on en prend.
##
## Intérieurs (M2-5) : `_` = plancher, `X` = mur (infranchissable), `F` = mur percé d'une
## fenêtre (M2-6 : le jour entre par là, selon l'heure). Une carte qui a du plancher est un
## intérieur : dessinée par Interior au lieu du shader du sol.

const TERRAIN_CHARS := {
	".": "grass", ":": "dirt", "#": "cobble",
	"~": "water", ">": "water", "<": "water", "^": "water", "v": "water",
	"%": "grass",
	"=": "water",
	"_": "dirt", "X": "dirt", "F": "dirt",
}
## Intérieurs (M2-5) : plancher et mur. Le terrain de la case ne sert pas (pas de shader du sol).
const FLOOR_CHAR := "_"
const WALL_CHAR := "X"
## Fenêtre (M2-6) : une case de mur percée d'une fenêtre (mur du fond ou mur de devant).
const WINDOW_CHAR := "F"
## Ponton (`=`, M2-3b) : de l'eau dessous (dessinée par le shader), mais on y marche ; le jeu
## y pose une planche à plat choisie selon les cases de ponton voisines (pier_tiles()).
const PIER_CHAR := "="
const PIER_WEST := 1
const PIER_EAST := 2
const PIER_END := 4
## Falaise (`%`) : case du haut plateau rocheux, infranchissable. Le shader du sol y dessine
## la face de roche (en bas de chaque colonne de `%`) et le dessus du plateau ; sous le dessin,
## le terrain de la case vaut de l'herbe (pour les bords déformés des terrains voisins).
const CLIFF_CHAR := "%"
## Hauteur minimale d'une falaise en cases (face ≈ 3 cases + un peu de dessus de plateau).
const CLIFF_MIN_CELLS := 4
## Eau courante : le caractère donne le sens du courant. `~` = eau dormante (mare).
const FLOW_CHARS := {">": Vector2.RIGHT, "<": Vector2.LEFT, "^": Vector2.UP, "v": Vector2.DOWN}
const WATER := "water"
const OBJECT_CHARS := {
	"B": "barrel", "C": "crate", "T": "oak", "P": "pine", "M": "larch",
	"R": "rock", "G": "boulder", "b": "bush", "L": "lamp_post", "i": "reeds", "o": "pebbles",
	# cour de l'auberge (M1-6)
	"p": "well", "a": "trough", "f": "hay", "n": "bench", "e": "inn_sign", "c": "cart", "m": "dry_wall",
	# entrée de Crest-Ogel (M1-8)
	"l": "wash_house", "j": "vegetable_patch", "k": "fence",
	# rive du grand lac (M2-3b)
	"s": "net_rack", "q": "boat",
	# coffres (M2-4)
	"x": "chest",
	# auvent devant une façade (M2-4c)
	"u": "awning",
	# forge du maréchal-ferrant (M2-4d)
	"g": "forge",
	# mobilier des intérieurs (M2-6) : cheminées, comptoir, tables, banc, vaisselier, escalier
	"h": "hearth", "w": "kitchen_hearth", "r": "counter", "t": "table", "v": "kitchen_table",
	"z": "inn_bench", "d": "dresser", "S": "stairs",
	# séchoir à herbes (M4-3)
	"y": "herb_rack",
	# table d'alchimiste (M4-5d) : toutes les minuscules sont prises
	"O": "alchemy_table",
}
const NPC_CHARS := {"N": "innkeeper"}
## Bâtiments (M1-4) : la lettre marque la case d'ancrage, au milieu du bas de la façade
## (pour une largeur paire, la case juste à gauche du milieu). L'emprise s'en déduit (manifeste).
const BUILDING_CHARS := {
	"A": "inn", "H": "house", "W": "log_house", "E": "stable", "F": "barn",
	# village organique (M1-8b) : chalet de plain-pied, maison haute, maison à appentis, longère
	"Q": "cottage", "K": "tall_house", "V": "shed_house", "U": "longhouse",
	# rive du grand lac (M2-3b)
	"Y": "fisher_hut",
	# auberge en complexe (M2-4b) : aile du dortoir des rouliers et de la remise
	"D": "inn_annex",
	# bâtiments qui cassent la ligne (M2-4c) : aile de la cuisine, en L devant l'auberge
	"J": "inn_kitchen",
}
const SPAWN_CHAR := "@"

var width := 0
var height := 0
var cell := 16
var terrain := PackedByteArray()   ## identifiant de terrain par case (cf. manifeste)
var water := PackedByteArray()     ## 1 si la case est de l'eau (infranchissable à pied)
var cliff := PackedByteArray()     ## 1 si la case est une falaise (infranchissable)
var pier := PackedByteArray()      ## 1 si la case est un ponton (eau dessous, mais on y marche)
var floor_cells := PackedByteArray()  ## 1 si la case est du plancher (intérieur, M2-5)
var wall := PackedByteArray()      ## 1 si la case est un mur d'intérieur (infranchissable)
var window := PackedByteArray()    ## 1 si ce mur est percé d'une fenêtre (M2-6)
var interior := false              ## vrai si la carte a du plancher : c'est un intérieur
var doors := {}  ## section [portes] : case de la porte (Vector2i) → {map: String, door: Vector2i}
var flow := PackedVector2Array()   ## sens du courant par case (zéro = eau dormante ou terre)
var objects: Array[Dictionary] = []  ## {kind: "prop"|"npc"|"building", name, cell: Vector2i}
var occupied := PackedByteArray()  ## 1 si la case est sous un bâtiment
var spawn := Vector2i.ZERO
var landmarks: Array[Dictionary] = []  ## repères nommés de la section [reperes] : {name, cell}
var contents := {}  ## section [contenus] : case (Vector2i) → {identifiant: nombre}
var ground_items := {}  ## section [au_sol] : case (Vector2i) → {identifiant: nombre}
var plants := {}  ## section [plantes] (M4-1) : case (Vector2i) → espèce (identifiant de game/plantes/)
var hoppers: Array[Vector2i] = []  ## section [sauterelles] (M4-6b) : cases où l'on en prend, le jour
var owners := {}  ## section [proprietaires] : case (Vector2i) → qui (texte)
var id := ""  ## nom de la carte (fichier sans « .txt ») : sert aux faits retenus (coffre ouvert)
var errors: PackedStringArray = []


static func load_file(path: String) -> MapData:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		var m := MapData.new()
		m.errors.append("Fichier de carte introuvable : " + path)
		return m
	var m := parse(f.get_as_text())
	m.id = path.get_file().get_basename()
	return m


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
		if current == "reperes" and line != "":
			m._parse_landmark(line)
		elif current == "contenus" and line != "":
			m._parse_items_line(line, m.contents, "Contenu")
		elif current == "au_sol" and line != "":
			m._parse_items_line(line, m.ground_items, "Objet au sol")
		elif current == "proprietaires" and line != "":
			m._parse_owner(line)
		elif current == "plantes" and line != "":
			m._parse_plant(line)
		elif current == "sauterelles" and line != "":
			var hc := _parse_cell(line)
			if hc.x < 0:
				m.errors.append("Sauterelle mal écrite : « %s » (écrire « x,y »)" % line)
			else:
				m.hoppers.append(hc)
		elif current == "portes" and line != "":
			m._parse_door(line)
		elif current in layers and line != "":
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
	m.cliff.resize(m.width * m.height)
	m.flow.resize(m.width * m.height)
	m.pier.resize(m.width * m.height)
	m.floor_cells.resize(m.width * m.height)
	m.wall.resize(m.width * m.height)
	m.window.resize(m.width * m.height)
	for y in m.height:
		var row: String = rows[y]
		if row.length() != m.width:
			m.errors.append("Ligne %d du terrain : %d cases au lieu de %d" % [y, row.length(), m.width])
		for x in m.width:
			var ch := row[x] if x < row.length() else "."
			var t_name: String = TERRAIN_CHARS.get(ch, "grass")
			m.terrain[y * m.width + x] = ids.get(t_name, 0)
			m.water[y * m.width + x] = 1 if t_name == WATER else 0
			m.cliff[y * m.width + x] = 1 if ch == CLIFF_CHAR else 0
			m.pier[y * m.width + x] = 1 if ch == PIER_CHAR else 0
			m.floor_cells[y * m.width + x] = 1 if ch == FLOOR_CHAR else 0
			m.wall[y * m.width + x] = 1 if ch == WALL_CHAR or ch == WINDOW_CHAR else 0
			m.window[y * m.width + x] = 1 if ch == WINDOW_CHAR else 0
			m.interior = m.interior or ch == FLOOR_CHAR
			m.flow[y * m.width + x] = FLOW_CHARS.get(ch, Vector2.ZERO)
	var orows: Array = layers["objets"]
	for y in orows.size():
		var row: String = orows[y]
		for x in row.length():
			var ch := row[x]
			if ch in OBJECT_CHARS:
				m.objects.append({"kind": "prop", "name": OBJECT_CHARS[ch], "cell": Vector2i(x, y)})
			elif ch in BUILDING_CHARS:
				m.objects.append({"kind": "building", "name": BUILDING_CHARS[ch], "cell": Vector2i(x, y)})
			elif ch in NPC_CHARS:
				m.objects.append({"kind": "npc", "name": NPC_CHARS[ch], "cell": Vector2i(x, y)})
			elif ch == SPAWN_CHAR:
				m.spawn = Vector2i(x, y)
	if m.spawn.x < m.width and m.spawn.y < m.height and m.is_water(m.spawn):
		m.errors.append("Le héros démarre dans l'eau (case %s)" % m.spawn)
	if m.spawn.x < m.width and m.spawn.y < m.height and m.is_cliff(m.spawn):
		m.errors.append("Le héros démarre dans une falaise (case %s)" % m.spawn)
	m._check_cliffs()
	m._place_buildings()
	m._check_landmarks()
	m._check_contents()
	m._check_doors()
	return m


func _parse_landmark(line: String) -> void:
	var parts := line.rsplit(":", true, 1)
	var xy := parts[1].split(",") if parts.size() == 2 else PackedStringArray()
	if xy.size() != 2 or not xy[0].strip_edges().is_valid_int() or not xy[1].strip_edges().is_valid_int():
		errors.append("Repère mal écrit (attendu « Nom : x,y ») : " + line)
		return
	landmarks.append({"name": parts[0].strip_edges(), "cell": Vector2i(int(xy[0]), int(xy[1]))})


## « x,y : objet n, objet n » (M3-3) dans `into` ; `what` nomme la section dans les erreurs.
func _parse_items_line(line: String, into: Dictionary, what: String) -> void:
	var parts := line.split(":", true, 1)
	var cell := _parse_cell(parts[0]) if parts.size() == 2 else Vector2i(-1, -1)
	if cell.x < 0 or parts[1].strip_edges() == "":
		errors.append("%s mal écrit (attendu « x,y : objet n, objet n ») : %s" % [what, line])
		return
	var items := parse_item_list(parts[1])
	for e: String in items["errors"]:
		errors.append("%s en %d,%d : %s" % [what, cell.x, cell.y, e])
	var d: Dictionary = into.get(cell, {})
	for id: String in items["items"]:
		d[id] = int(d.get(id, 0)) + int(items["items"][id])
	into[cell] = d


## Liste d'objets « pain_seigle 2, chandelle, corde 1 » → {items: {id: n}, errors}.
static func parse_item_list(text: String) -> Dictionary:
	var items := {}
	var errs: PackedStringArray = []
	for chunk in text.split(",", false):
		var words := chunk.strip_edges().split(" ", false)
		if words.is_empty():
			continue
		var n := 1
		if words.size() == 2 and words[1].is_valid_int() and int(words[1]) > 0:
			n = int(words[1])
		elif words.size() != 1:
			errs.append("« %s » : attendu « objet » ou « objet nombre »" % chunk.strip_edges())
			continue
		if not ItemDB.has(words[0]):
			errs.append("objet inconnu « %s » (voir game/objets/)" % words[0])
			continue
		items[words[0]] = int(items.get(words[0], 0)) + n
	return {"items": items, "errors": errs}


## « x,y : qui » (M3-3).
func _parse_owner(line: String) -> void:
	var parts := line.split(":", true, 1)
	var cell := _parse_cell(parts[0]) if parts.size() == 2 else Vector2i(-1, -1)
	if cell.x < 0 or parts[1].strip_edges() == "":
		errors.append("Propriétaire mal écrit (attendu « x,y : qui ») : " + line)
		return
	owners[cell] = parts[1].strip_edges()


## « x,y : espèce » (M4-1).
func _parse_plant(line: String) -> void:
	var parts := line.split(":", true, 1)
	var c := _parse_cell(parts[0]) if parts.size() == 2 else Vector2i(-1, -1)
	var sp := parts[1].strip_edges() if parts.size() == 2 else ""
	if c.x < 0 or sp.is_empty():
		errors.append("Plante mal écrite : « %s » (écrire « x,y : espèce »)" % line)
	elif not PlantDB.has(sp):
		errors.append("Plante en %s : espèce inconnue « %s » (game/plantes/)" % [c, sp])
	elif plants.has(c):
		errors.append("Plante en %s : il y en a déjà une sur cette case" % c)
	else:
		plants[c] = sp


## « x,y » → case ; (-1, -1) si mal écrit.
static func _parse_cell(text: String) -> Vector2i:
	var xy := text.split(",")
	if xy.size() != 2 or not xy[0].strip_edges().is_valid_int() or not xy[1].strip_edges().is_valid_int():
		return Vector2i(-1, -1)
	return Vector2i(int(xy[0]), int(xy[1]))


## Vrai si un objet qui s'ouvre (coffre) est posé sur cette case.
func is_container(c: Vector2i) -> bool:
	for o in objects:
		if o["cell"] == c and o["kind"] == "prop" and AssetsDB.prop(o["name"]).has("open_texture"):
			return true
	return false


## « x,y : carte x,y » (M2-5).
func _parse_door(line: String) -> void:
	var parts := line.split(":", true, 1)
	var xy := parts[0].split(",") if parts.size() == 2 else PackedStringArray()
	var rest := parts[1].strip_edges().split(" ", false) if parts.size() == 2 else PackedStringArray()
	var to := rest[1].split(",") if rest.size() == 2 else PackedStringArray()
	if xy.size() != 2 or to.size() != 2 or not (xy[0].strip_edges().is_valid_int() and xy[1].strip_edges().is_valid_int()
			and to[0].is_valid_int() and to[1].is_valid_int()):
		errors.append("Porte mal écrite (attendu « x,y : carte x,y ») : " + line)
		return
	doors[Vector2i(int(xy[0]), int(xy[1]))] = {"map": rest[0], "door": Vector2i(int(to[0]), int(to[1]))}


## Une porte doit être une case de porte de bâtiment (dehors) ou un mur qui touche le plancher
## (dedans), et avoir un seuil où le héros peut se tenir.
func _check_doors() -> void:
	var building_doors := {}
	for o in objects:
		if o["kind"] == "building":
			for c in door_cells(o["name"], o["cell"]):
				building_doors[c] = true
	for c: Vector2i in doors:
		if not Rect2i(0, 0, width, height).has_point(c):
			errors.append("Porte hors de la carte (case %s)" % c)
		elif not building_doors.has(c) and not is_wall(c):
			errors.append("Porte en %s : ni une porte de bâtiment ni un mur d'intérieur" % c)
		elif threshold(c) == c:
			errors.append("Porte en %s : aucune case libre devant (seuil)" % c)


## Cases de porte d'un bâtiment posé en `anchor` : les travées « d » (porte) et « D » (porte
## d'écurie) du rez-de-chaussée, sur le rang du bas de l'emprise (la façade).
static func door_cells(b_name: String, anchor: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var d := AssetsDB.building(b_name)
	if d.is_empty():
		return out
	var r := building_rect(b_name, anchor)
	var left := 0
	if d.get("lean_to") is Dictionary and d["lean_to"]["side"] == "l":
		left = int(d["lean_to"]["cells"])
	var ground := String(d.get("ground", ""))
	for i in ground.length():
		if ground[i] == "d" or ground[i] == "D":
			out.append(Vector2i(r.position.x + left + i, r.end.y - 1))
	return out


## Seuil d'une porte : la case voisine où le héros se tient pour la franchir (d'abord au sud,
## puis au nord, à l'ouest, à l'est). Renvoie la porte elle-même s'il n'y en a pas.
func threshold(door: Vector2i) -> Vector2i:
	for dir in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
		var c: Vector2i = door + dir
		if Rect2i(0, 0, width, height).has_point(c) and not is_blocked(c) and not is_occupied(c):
			return c
	return door


## Un contenu doit désigner la case d'un objet qui s'ouvre (coffre) ; des objets au sol, une case
## où le héros peut aller ; un propriétaire, un coffre ou des objets au sol (M3-3).
func _check_contents() -> void:
	var bounds := Rect2i(0, 0, width, height)
	for c: Vector2i in contents:
		if not is_container(c):
			errors.append("Contenu pour la case %s : il n'y a pas de coffre sur cette case" % c)
	for c: Vector2i in ground_items:
		if not bounds.has_point(c) or is_blocked(c) or is_occupied(c):
			errors.append("Objets au sol en %s : case hors de la carte ou infranchissable" % c)
	var props_at := {}
	for o in objects:
		props_at[o["cell"]] = true
	for c: Vector2i in plants:
		if not bounds.has_point(c) or is_blocked(c) or is_occupied(c) or props_at.has(c) or c == spawn:
			errors.append("Plante en %s : case hors de la carte, infranchissable ou déjà prise" % c)
	for c in hoppers:
		if not bounds.has_point(c) or is_blocked(c) or is_occupied(c) or props_at.has(c) or plants.has(c):
			errors.append("Sauterelle en %s : case hors de la carte, infranchissable ou déjà prise" % c)
	for c: Vector2i in owners:
		if not is_container(c) and not ground_items.has(c):
			errors.append("Propriétaire en %s : ni coffre ni objet au sol sur cette case" % c)


## Un repère doit tomber sur une case où le héros peut se tenir.
## Nom du lieu où se trouve la case `c` : le repère le plus proche, "" si la carte n'en a pas. Les
## grands livres disent ainsi où pousse une plante (M4-11a).
func place_name(c: Vector2i) -> String:
	var best := ""
	var best_d := INF
	for l in landmarks:
		var d := Vector2(l["cell"] - c).length()
		if d < best_d:
			best = l["name"]
			best_d = d
	return best


func _check_landmarks() -> void:
	for l in landmarks:
		var c: Vector2i = l["cell"]
		if not Rect2i(0, 0, width, height).has_point(c):
			errors.append("Repère « %s » hors de la carte (case %s)" % [l["name"], c])
		elif is_blocked(c) or is_occupied(c):
			errors.append("Repère « %s » sur une case infranchissable (case %s)" % [l["name"], c])


## Points d'intérêt pour la téléportation : départ, devant chaque bâtiment, puis les repères.
func points_of_interest() -> Array[Dictionary]:
	var out: Array[Dictionary] = [{"name": "Départ", "cell": spawn}]
	var names := {"inn": "Auberge", "house": "Maison", "log_house": "Maison de bois", "stable": "Écurie", "barn": "Grange",
		"cottage": "Chalet", "tall_house": "Maison haute", "shed_house": "Maison à appentis", "longhouse": "Longère",
		"fisher_hut": "Cabane du pêcheur", "inn_annex": "Aile de l'auberge",
		"inn_kitchen": "Cuisine de l'auberge"}
	for o in objects:
		if o["kind"] == "building":
			out.append({"name": names.get(o["name"], o["name"]), "cell": o["cell"] + Vector2i(0, 1)})
	for c: Vector2i in doors:
		out.append({"name": "Porte vers %s" % doors[c]["map"], "cell": threshold(c)})
	out.append_array(landmarks)
	return out


## Emprise d'un bâtiment en cases, depuis sa case d'ancrage.
static func building_rect(b_name: String, anchor: Vector2i) -> Rect2i:
	var d := AssetsDB.building(b_name)
	if d.is_empty():
		return Rect2i(anchor, Vector2i.ONE)
	return Rect2i(anchor - Vector2i(d["anchor"][0], d["anchor"][1]), Vector2i(d["cells"][0], d["cells"][1]))


## Réserve les cases des bâtiments et signale ce qui ne va pas : bâtiment hors de la carte,
## posé sur l'eau ou une falaise, chevauchant un autre bâtiment, ou objet pris dans ses murs.
func _place_buildings() -> void:
	occupied.resize(width * height)
	occupied.fill(0)
	var bounds := Rect2i(0, 0, width, height)
	for o in objects:
		if o["kind"] != "building":
			continue
		if AssetsDB.building(o["name"]).is_empty():
			errors.append("Bâtiment sans asset : %s" % o["name"])
			continue
		var r := building_rect(o["name"], o["cell"])
		if not bounds.encloses(r):
			errors.append("Bâtiment %s hors de la carte (cases %s)" % [o["name"], r])
			continue
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				var c := Vector2i(x, y)
				if is_blocked(c):
					errors.append("Bâtiment %s posé sur l'eau ou une falaise (case %s)" % [o["name"], c])
				if occupied[y * width + x] == 1:
					errors.append("Deux bâtiments se chevauchent (case %s)" % c)
				occupied[y * width + x] = 1
	for o in objects:
		if o["kind"] != "building" and is_occupied(o["cell"]):
			errors.append("Objet %s pris dans un bâtiment (case %s)" % [o["name"], o["cell"]])
	if spawn.x < width and spawn.y < height and is_occupied(spawn):
		errors.append("Le héros démarre dans un bâtiment (case %s)" % spawn)


func is_occupied(c: Vector2i) -> bool:
	return occupied.size() == width * height and occupied[c.y * width + c.x] == 1


## Une falaise trop basse n'a pas la place de montrer sa face : on le signale.
## Une colonne de falaise qui touche le haut de la carte est supposée continuer au-delà.
func _check_cliffs() -> void:
	for x in width:
		var y := 0
		while y < height:
			if not is_cliff(Vector2i(x, y)):
				y += 1
				continue
			var start := y
			while y < height and is_cliff(Vector2i(x, y)):
				y += 1
			if start > 0 and y - start < CLIFF_MIN_CELLS:
				errors.append("Falaise trop basse en colonne %d (lignes %d à %d) : au moins %d cases" % [x, start, y - 1, CLIFF_MIN_CELLS])


func terrain_at(c: Vector2i) -> int:
	return terrain[c.y * width + c.x]


func is_water(c: Vector2i) -> bool:
	return water[c.y * width + c.x] == 1


func is_cliff(c: Vector2i) -> bool:
	return cliff[c.y * width + c.x] == 1


func is_pier(c: Vector2i) -> bool:
	return pier.size() == width * height and pier[c.y * width + c.x] == 1


## Eau où l'on ne peut pas marcher (l'eau sous un ponton se traverse).
func is_open_water(c: Vector2i) -> bool:
	return is_water(c) and not is_pier(c)


## Case infranchissable par le terrain (eau hors ponton, falaise ou mur d'intérieur).
func is_blocked(c: Vector2i) -> bool:
	return is_open_water(c) or is_cliff(c) or is_wall(c)


func is_wall(c: Vector2i) -> bool:
	return wall.size() == width * height and wall[c.y * width + c.x] == 1


func is_window(c: Vector2i) -> bool:
	return window.size() == width * height and Rect2i(0, 0, width, height).has_point(c) \
		and window[c.y * width + c.x] == 1


func is_floor(c: Vector2i) -> bool:
	return floor_cells.size() == width * height and floor_cells[c.y * width + c.x] == 1


## Planches du ponton : une par case `=`, nommée `jetty_<bords>_<variante>` (voir assetgen/lake.py) :
## bords = PIER_WEST si la case à l'ouest n'est pas du ponton, + PIER_EAST, + PIER_END si rien au nord ;
## variante = parité de la ligne.
func pier_tiles() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for y in height:
		for x in width:
			var c := Vector2i(x, y)
			if not is_pier(c):
				continue
			var edges := 0
			if x == 0 or not is_pier(c + Vector2i.LEFT):
				edges += PIER_WEST
			if x == width - 1 or not is_pier(c + Vector2i.RIGHT):
				edges += PIER_EAST
			if y == 0 or not is_pier(c + Vector2i.UP):
				edges += PIER_END
			out.append({"cell": c, "name": "jetty_%d_%d" % [edges, y % 2]})
	return out


func flow_at(c: Vector2i) -> Vector2:
	return flow[c.y * width + c.x]


## Position des pieds d'un objet posé dans une case (milieu bas de la case).
func cell_to_feet(c: Vector2i) -> Vector2:
	return Vector2(c.x * cell + cell * 0.5, c.y * cell + cell - 1)


func size_px() -> Vector2:
	return Vector2(width, height) * cell
