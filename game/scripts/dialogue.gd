# version 0.1.0
class_name Dialogue
extends RefCounted
## Dialogues (M2-3, D-031, D-034) : lecture d'un fichier `game/dialogues/<pnj>.txt` et
## déroulement d'une conversation. Format complet : `game/dialogues/LISEZMOI.md`.
##
##   == nœud                      ouvre un passage (on commence à « debut », sinon au premier)
##   Nom : texte                  une réplique (sans « Nom : », c'est une description)
##   * Réponse -> nœud            un choix ; plusieurs `*` qui se suivent forment une question
##   -> nœud                      va au nœud (« -> fin » termine la conversation)
##   ~ retiens fait / ~ oublie fait   mémorise ou efface un fait pour la partie (Facts)
##   [si fait] [si non fait]      condition, devant n'importe quelle ligne ou dans un choix
##   # …                          commentaire
##
## Utilisation : `var d := Dialogue.load_file(path)`, puis `d.start()`, et `d.step()` rend
## l'étape à montrer : {kind: "line", speaker, text}, {kind: "choices", options: [texte…]}
## ou {kind: "end"}. Après une réplique : `d.step()` ; après une question : `d.choose(i)`.

const END := "fin"
## Réponses visibles en même temps, au plus (MECANIQUES § Dialogues : 2 à 4).
const MAX_CHOICES := 4
const START := "debut"

## nœud → liste d'entrées {kind, conds, …, line}
var nodes: Dictionary = {}
var first_node := ""
var errors: PackedStringArray = []
var path := ""

var _node := ""
var _index := 0
## Choix visibles proposés à la dernière étape : liste de cibles.
var _targets: Array[String] = []
var _ended := true

static var _cond_re: RegEx
static var _fact_re: RegEx


static func _regexes() -> void:
	if _cond_re == null:
		_cond_re = RegEx.create_from_string("\\[\\s*si\\s+(non\\s+)?([A-Za-z0-9_]+)\\s*\\]")
		_fact_re = RegEx.create_from_string("^[A-Za-z0-9_]+$")


static func load_file(p_path: String) -> Dialogue:
	var f := FileAccess.open(p_path, FileAccess.READ)
	if f == null:
		var d := Dialogue.new()
		d.path = p_path
		d.errors.append("fichier introuvable : %s" % p_path)
		return d
	var dl := parse(f.get_as_text())
	dl.path = p_path
	return dl


static func parse(text: String) -> Dialogue:
	_regexes()
	var d := Dialogue.new()
	var current := ""
	var n := 0
	for raw in text.split("\n"):
		n += 1
		var line := raw.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		if line.begins_with("=="):
			current = line.trim_prefix("==").strip_edges()
			if current.is_empty() or not _fact_re.search(current):
				d.errors.append("ligne %d : nom de nœud invalide « %s »" % [n, current])
			elif d.nodes.has(current):
				d.errors.append("ligne %d : nœud « %s » déjà défini" % [n, current])
			d.nodes[current] = []
			if d.first_node.is_empty():
				d.first_node = current
			continue
		if current.is_empty():
			d.errors.append("ligne %d : texte avant le premier « == nœud »" % n)
			continue
		var conds: Array = []
		for m in _cond_re.search_all(line):
			conds.append({"fact": m.get_string(2), "neg": not m.get_string(1).is_empty()})
		line = _cond_re.sub(line, "", true).strip_edges()
		var e := {"conds": conds, "line": n}
		if line.begins_with("*"):
			var parts := line.substr(1).split("->", true, 1)
			e["kind"] = "choice"
			e["text"] = typo(parts[0].strip_edges())
			e["target"] = parts[1].strip_edges() if parts.size() > 1 else ""
			if e["target"].is_empty():
				d.errors.append("ligne %d : choix sans « -> nœud »" % n)
			if e["text"].is_empty():
				d.errors.append("ligne %d : choix sans texte" % n)
		elif line.begins_with("->"):
			e["kind"] = "goto"
			e["target"] = line.substr(2).strip_edges()
		elif line.begins_with("~"):
			var words := line.substr(1).strip_edges().split(" ", false)
			if words.size() != 2 or not words[0] in ["retiens", "oublie"] or not _fact_re.search(words[1]):
				d.errors.append("ligne %d : « ~ retiens fait » ou « ~ oublie fait » attendu" % n)
				continue
			e["kind"] = "remember" if words[0] == "retiens" else "forget"
			e["fact"] = words[1]
		else:
			var sp := _split_speaker(line)
			e["kind"] = "say"
			e["speaker"] = sp[0]
			e["text"] = typo(sp[1])
		d.nodes[current].append(e)
	if d.nodes.is_empty():
		d.errors.append("aucun nœud « == … »")
	for node: String in d.nodes:
		var run: Array = []
		for e: Dictionary in d.nodes[node] + [{"kind": "", "line": 0}]:
			if e["kind"] == "choice":
				run.append(e)
				continue
			if max_visible(run) > MAX_CHOICES:
				d.errors.append("ligne %d : plus de %d réponses visibles à la fois" % [run[0]["line"], MAX_CHOICES])
			run = []
		for e: Dictionary in d.nodes[node]:
			if e.has("target") and not e["target"].is_empty() and e["target"] != END and not d.nodes.has(e["target"]):
				d.errors.append("ligne %d : nœud « %s » inconnu" % [e["line"], e["target"]])
	return d


## Nombre de réponses d'une question visibles ensemble dans le pire des cas (toutes les
## combinaisons des faits dont elles dépendent).
static func max_visible(choices: Array) -> int:
	var facts: Array = []
	for c: Dictionary in choices:
		for k: Dictionary in c["conds"]:
			if not k["fact"] in facts:
				facts.append(k["fact"])
	if facts.size() > 10:
		return choices.size()
	var best := 0
	for mask in 1 << facts.size():
		var n := 0
		for c: Dictionary in choices:
			var ok := true
			for k: Dictionary in c["conds"]:
				var on := (mask >> facts.find(k["fact"])) & 1 == 1
				ok = ok and on != k["neg"]
			n += 1 if ok else 0
		best = maxi(best, n)
	return best


## « Nom : texte » → [nom, texte]. Le nom fait au plus 3 mots, sans ponctuation. Une ligne
## sans nom, ou entre parenthèses (« (Il hausse les épaules.) »), est une description.
static func _split_speaker(line: String) -> Array:
	if line.begins_with("(") and line.ends_with(")"):
		return ["", line.substr(1, line.length() - 2).strip_edges()]
	var i := line.find(" : ")
	if i > 0:
		var who := line.substr(0, i).strip_edges()
		var punct := false
		for p in [",", ".", "!", "?", ";", "«", "("]:
			punct = punct or who.contains(p)
		if not punct and who.split(" ", false).size() <= 3:
			return [who, line.substr(i + 3).strip_edges()]
	return ["", line]


## Typographie française : espace insécable avant « : ; ! ? » et à l'intérieur des guillemets,
## pour qu'on puisse écrire les dialogues avec des espaces ordinaires (D-033).
static func typo(s: String) -> String:
	for p in [":", ";", "!", "?", "»"]:
		s = s.replace(" " + p, " " + p)
	return s.replace("« ", "« ")


func entry_node() -> String:
	return START if nodes.has(START) else first_node


func start(node := "") -> void:
	_node = node if not node.is_empty() else entry_node()
	_index = 0
	_targets.clear()
	_ended = not nodes.has(_node)


func is_running() -> bool:
	return not _ended


static func _holds(conds: Array) -> bool:
	for c: Dictionary in conds:
		if Facts.has(c["fact"]) == c["neg"]:
			return false
	return true


## Avance jusqu'à la prochaine réplique ou question visible et la rend.
func step() -> Dictionary:
	var guard := 0
	while not _ended:
		guard += 1
		if guard > 1000:  # boucle sans réplique (« -> a » dans a) : on coupe
			push_error("Dialogue %s : boucle sans fin au nœud « %s »" % [path, _node])
			_ended = true
			break
		var list: Array = nodes[_node]
		if _index >= list.size():
			_ended = true
			break
		var e: Dictionary = list[_index]
		if e["kind"] == "choice":
			var opts: Array = []
			_targets.clear()
			while _index < list.size() and list[_index]["kind"] == "choice":
				var c: Dictionary = list[_index]
				if _holds(c["conds"]):
					opts.append(c["text"])
					_targets.append(c["target"])
				_index += 1
			if not opts.is_empty():
				return {"kind": "choices", "options": opts}
			continue
		_index += 1
		if not _holds(e["conds"]):
			continue
		match e["kind"]:
			"say":
				return {"kind": "line", "speaker": e["speaker"], "text": e["text"]}
			"goto":
				_jump(e["target"])
			"remember":
				Facts.remember(e["fact"])
			"forget":
				Facts.forget(e["fact"])
	return {"kind": "end"}


## Choisit la réponse `i` (0 = la première affichée) et rend l'étape suivante.
func choose(i: int) -> Dictionary:
	if i < 0 or i >= _targets.size():
		return step()
	var t := _targets[i]
	_targets.clear()
	_jump(t)
	return step()


func _jump(target: String) -> void:
	if target == END or not nodes.has(target):
		_ended = true
		return
	_node = target
	_index = 0
