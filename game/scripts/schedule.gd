# version 0.1.0
class_name Schedule
extends RefCounted
## Emploi du temps d'un PNJ (M2-7) : fichier `game/pnj/<nom>.txt`, format dans `game/pnj/LISEZMOI.md`.
##
##   personnage : innkeeper
##   5 h 30 : auberge 101,27 haut : soigne les chevaux
##   22 h : auberge_salle 1,3 haut : monte se coucher ~ cache
##
## Une ligne = une tranche : l'heure où le PNJ part, la carte et la case où il va, son regard une
## fois arrivé (haut, bas, gauche, droite ; bas par défaut), puis ce qu'il y fait. « ~ cache » : il
## disparaît une fois arrivé (il monte se coucher) et revient à la tranche suivante.
## Les tranches sont rangées par heure ; la dernière dure jusqu'à la première du lendemain.

const DIRECTIONS := {"haut": "up", "bas": "down", "gauche": "left", "droite": "right"}

## Nom du personnage au manifeste (ligne « personnage : … »).
var character := ""
var path := ""
## Tranches rangées par heure : {hour: float, map: String, cell: Vector2i, facing: String,
## action: String, hide: bool, line: int}.
var entries: Array[Dictionary] = []
var errors: PackedStringArray = []


static func load_file(p: String) -> Schedule:
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		var s := Schedule.new()
		s.path = p
		s.errors.append("Fichier introuvable : " + p)
		return s
	var s := parse(f.get_as_text())
	s.path = p
	return s


static func parse(text: String) -> Schedule:
	var s := Schedule.new()
	var re := RegEx.create_from_string("^(\\d{1,2})\\s*(?:h|:)\\s*(\\d{2})?$")
	var n := 0
	for raw in text.split("\n"):
		n += 1
		var line := raw.strip_edges()
		if line == "" or line.begins_with("#"):
			continue
		var parts := line.split(":", true, 2)
		# « 5 h 30 : … » : l'heure ne contient pas de deux-points ; « 5:30 » non plus n'est pas permis
		# (il couperait la ligne au mauvais endroit) : on écrit « 5 h 30 ».
		if parts.size() >= 2 and parts[0].strip_edges() == "personnage":
			s.character = parts[1].strip_edges()
			continue
		if parts.size() < 3:
			s.errors.append("Ligne %d : « heure : carte x,y : action » attendu" % n)
			continue
		var m := re.search(parts[0].strip_edges())
		if m == null:
			s.errors.append("Ligne %d : heure illisible « %s » (ex. « 6 h », « 5 h 30 »)" % [n, parts[0].strip_edges()])
			continue
		var hour := float(m.get_string(1)) + (float(m.get_string(2)) / 60.0 if m.get_string(2) != "" else 0.0)
		if hour >= 24.0:
			s.errors.append("Ligne %d : heure hors de la journée" % n)
			continue
		var place := parts[1].strip_edges().split(" ", false)
		if place.size() < 2 or place.size() > 3 or place[1].split(",").size() != 2:
			s.errors.append("Ligne %d : lieu « carte x,y [regard] » attendu" % n)
			continue
		var xy := place[1].split(",")
		var facing := "down"
		if place.size() == 3:
			if not DIRECTIONS.has(place[2]):
				s.errors.append("Ligne %d : regard « %s » inconnu (haut, bas, gauche, droite)" % [n, place[2]])
				continue
			facing = DIRECTIONS[place[2]]
		var action := parts[2].strip_edges()
		var hide := action.ends_with("~ cache")
		if hide:
			action = action.trim_suffix("~ cache").strip_edges()
		s.entries.append({"hour": hour, "map": place[0], "cell": Vector2i(int(xy[0]), int(xy[1])),
			"facing": facing, "action": action, "hide": hide, "line": n})
	if s.character == "":
		s.errors.append("Ligne « personnage : <nom au manifeste> » manquante")
	if s.entries.is_empty():
		s.errors.append("Aucune tranche horaire")
	s.entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["hour"] < b["hour"])
	return s


## Indice de la tranche en cours à l'heure `h` (la dernière commencée, la veille au besoin).
func index_at(h: float) -> int:
	if entries.is_empty():
		return -1
	var idx := entries.size() - 1
	for i in entries.size():
		if entries[i]["hour"] <= h:
			idx = i
	return idx


## Heures écoulées depuis le début de la tranche `i` à l'heure `h`.
func elapsed(i: int, h: float) -> float:
	return fposmod(h - float(entries[i]["hour"]), 24.0)


## Cartes où passe ce PNJ : sur ces cartes, c'est l'emploi du temps qui le place (pas la lettre N).
func maps() -> PackedStringArray:
	var out := PackedStringArray()
	for e in entries:
		if not out.has(e["map"]):
			out.append(e["map"])
	return out
