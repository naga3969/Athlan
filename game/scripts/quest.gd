# version 0.1.0
class_name Quest
extends RefCounted
## Une quête (M3-6, MECANIQUES § Quêtes, D-052) : lecture d'un fichier `game/quetes/<id>.txt`.
## La quête **regarde** le monde (faits, sac, lieu du héros) et avance quand une condition
## devient vraie ; c'est `Quests` qui tient son état. Format complet : `game/quetes/LISEZMOI.md`.
##
##   titre : Les pommes du jardinier
##   genre : petite                       grande, secondaire ou petite (rangement du journal)
##   lieu : L'Aberu                       où elle se passe (rangement du journal, Q26)
##   resume : …                           sous le titre, dans le journal
##   debut : [si …] [si …]                commence quand toute la ligne tient ; plusieurs lignes : l'une suffit
##   reussite : …  /  echec : …           dernière ligne du journal quand elle se termine
##   == etape                             une étape (la première du fichier : celle où l'on commence)
##   texte : …                            le journal du héros, à la première personne (Q26)
##   repere : auberge 93,29               repère précis ; « zone auberge 131,40 5 » : une zone ;
##                                        « pnj jardinier » : là où il est ; sans ligne : aucun (Q27)
##   fin : [si …] -> etape                passe à l'étape ; « -> reussie » ou « -> ratee » termine
##   ~ retiens fait, ~ donne …            sous une étape : ce qui se passe en y entrant

const GENRES := ["grande", "secondaire", "petite"]
const GENRE_NAMES := {"grande": "Grande histoire", "secondaire": "Secondaire", "petite": "Petite"}
const SUCCESS := "reussie"
const FAILURE := "ratee"
const MAP_DIR := "res://maps/"

var id := ""
var path := ""
var title := ""
var genre := "petite"
var place := ""
var summary := ""
var success_text := ""
var failure_text := ""
## Lignes `debut` : liste de listes de conditions (une ligne suffit).
var starts: Array = []
## Étapes dans l'ordre du fichier : nom → {name, text, marker, ends: [{conds, target, line}], enter: Dialogue|null}
var stages: Dictionary = {}
var first_stage := ""
var errors: PackedStringArray = []

static var _key_re: RegEx
static var _id_re: RegEx


static func load_file(p_path: String) -> Quest:
	var f := FileAccess.open(p_path, FileAccess.READ)
	var q: Quest
	if f == null:
		q = Quest.new()
		q.errors.append("fichier introuvable : %s" % p_path)
	else:
		q = parse(f.get_as_text())
	q.path = p_path
	q.id = p_path.get_file().get_basename()
	return q


static func parse(text: String) -> Quest:
	if _key_re == null:
		_key_re = RegEx.create_from_string("^([a-z]+)\\s*:\\s*(.*)$")
		_id_re = RegEx.create_from_string("^[A-Za-z0-9_]+$")
	var q := Quest.new()
	var current := ""
	var enter_lines: Dictionary = {}
	var n := 0
	for raw in text.split("\n"):
		n += 1
		var line := raw.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		if line.begins_with("=="):
			current = line.trim_prefix("==").strip_edges()
			if not _id_re.search(current) or current in [SUCCESS, FAILURE]:
				q.errors.append("ligne %d : nom d'étape invalide « %s »" % [n, current])
			elif q.stages.has(current):
				q.errors.append("ligne %d : étape « %s » déjà définie" % [n, current])
			if not q.stages.has(current):
				q.stages[current] = {"name": current, "text": "", "marker": {}, "ends": [], "enter": null}
			if q.first_stage.is_empty():
				q.first_stage = current
			continue
		if line.begins_with("~"):
			if current.is_empty():
				q.errors.append("ligne %d : « ~ … » hors d'une étape" % n)
				continue
			if not enter_lines.has(current):
				enter_lines[current] = []
			enter_lines[current].append([n, line])
			continue
		var m := _key_re.search(line)
		if m == null:
			q.errors.append("ligne %d : « clé : valeur » attendu" % n)
			continue
		var key := m.get_string(1)
		var value := m.get_string(2).strip_edges()
		var header := current.is_empty()
		match key:
			"titre", "genre", "lieu", "resume", "debut", "reussite", "echec":
				if not header:
					q.errors.append("ligne %d : « %s » va en tête du fichier, avant la première étape" % [n, key])
					continue
				q._header(key, value, n)
			"texte", "repere", "fin":
				if header:
					q.errors.append("ligne %d : « %s » hors d'une étape (« == etape » d'abord)" % [n, key])
					continue
				q._stage_line(current, key, value, n)
			_:
				q.errors.append("ligne %d : clé inconnue « %s »" % [n, key])
	if q.title.is_empty():
		q.errors.append("il manque « titre : … »")
	if q.stages.is_empty():
		q.errors.append("aucune étape « == … »")
	for st: Dictionary in q.stages.values():
		if str(st["text"]).is_empty():
			q.errors.append("étape « %s » sans « texte : … »" % st["name"])
		for e: Dictionary in st["ends"]:
			var t: String = e["target"]
			if t != SUCCESS and t != FAILURE and not q.stages.has(t):
				q.errors.append("ligne %d : étape « %s » inconnue" % [e["line"], t])
	# Ce qui se passe en entrant dans une étape : les lignes « ~ » des dialogues.
	for st_name: String in enter_lines:
		var src := "== entree\n"
		for pair: Array in enter_lines[st_name]:
			src += str(pair[1]) + "\n"
		var d := Dialogue.parse(src)
		for err in d.errors:
			q.errors.append("étape « %s » : %s" % [st_name, err.replace("ligne ", "ligne interne ")])
		if q.stages.has(st_name):
			q.stages[st_name]["enter"] = d
	return q


func _header(key: String, value: String, n: int) -> void:
	match key:
		"titre":
			title = Dialogue.typo(value)
		"genre":
			if not value in GENRES:
				errors.append("ligne %d : genre « %s » inconnu (%s)" % [n, value, ", ".join(GENRES)])
			genre = value
		"lieu":
			place = Dialogue.typo(value)
		"resume":
			summary = _join(summary, value)
		"reussite":
			success_text = _join(success_text, value)
		"echec":
			failure_text = _join(failure_text, value)
		"debut":
			var pc := Dialogue.parse_conds(value)
			for err: String in pc["errors"]:
				errors.append("ligne %d : %s" % [n, err])
			if (pc["conds"] as Array).is_empty() or not str(pc["rest"]).is_empty():
				errors.append("ligne %d : « debut : [si …] » attendu" % n)
				return
			starts.append(pc["conds"])


func _stage_line(st_name: String, key: String, value: String, n: int) -> void:
	var st: Dictionary = stages[st_name]
	match key:
		"texte":
			st["text"] = _join(st["text"], value)
		"repere":
			if not (st["marker"] as Dictionary).is_empty():
				errors.append("ligne %d : un seul repère par étape" % n)
				return
			var mk := parse_marker(value)
			if mk.has("error"):
				errors.append("ligne %d : %s" % [n, mk["error"]])
				return
			st["marker"] = mk
		"fin":
			var parts := value.split("->", true, 1)
			if parts.size() != 2 or parts[1].strip_edges().is_empty():
				errors.append("ligne %d : « fin : [si …] -> etape » attendu" % n)
				return
			var pc := Dialogue.parse_conds(parts[0])
			for err: String in pc["errors"]:
				errors.append("ligne %d : %s" % [n, err])
			if (pc["conds"] as Array).is_empty() or not str(pc["rest"]).is_empty():
				errors.append("ligne %d : « fin : [si …] -> etape » attendu" % n)
				return
			st["ends"].append({"conds": pc["conds"], "target": parts[1].strip_edges(), "line": n})


## « auberge 93,29 » → {kind: "cell", map, cell} ; « zone auberge 131,40 5 » → {kind: "zone",
## map, cell, r} ; « pnj jardinier » → {kind: "npc", npc} ; sinon {error}.
static func parse_marker(value: String) -> Dictionary:
	var w := value.split(" ", false)
	if w.size() == 2 and w[0] == "pnj":
		return {"kind": "npc", "npc": w[1]}
	var zone := w.size() == 4 and w[0] == "zone"
	if zone:
		w = w.slice(1)
	if w.size() < 2:
		return {"error": "repère : « carte x,y », « zone carte x,y r » ou « pnj nom » attendu"}
	var xy := w[1].split(",")
	if xy.size() != 2 or not xy[0].is_valid_int() or not xy[1].is_valid_int():
		return {"error": "repère : case « x,y » attendue (« %s »)" % w[1]}
	if (zone and w.size() != 3) or (not zone and w.size() != 2):
		return {"error": "repère : « carte x,y », « zone carte x,y r » ou « pnj nom » attendu"}
	if not FileAccess.file_exists(MAP_DIR + w[0] + ".txt"):
		return {"error": "repère : carte « %s » inconnue" % w[0]}
	var out := {"kind": "cell", "map": w[0], "cell": Vector2i(int(xy[0]), int(xy[1]))}
	if zone:
		if not w[2].is_valid_int() or int(w[2]) < 1:
			return {"error": "repère : rayon de zone invalide « %s »" % w[2]}
		out["kind"] = "zone"
		out["r"] = int(w[2])
	return out


static func _join(a: String, b: String) -> String:
	b = Dialogue.typo(b)
	return b if a.is_empty() else a + " " + b


## Ordre d'importance pour le journal : grande, secondaire, petite.
func rank() -> int:
	return maxi(0, GENRES.find(genre))
