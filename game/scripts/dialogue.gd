# version 0.5.0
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
##   [si a pomme] [si a 3 pomme] [si a 2 deniers] [si non a …]   condition sur le sac ou la bourse (M3-4)
##   ~ donne [N] objet            le personnage donne au héros (objet ou pièces, M3-4)
##   ~ prends [N] objet           le héros donne au personnage : tout ou rien
##   [si lieu carte x,y r]        le héros est sur cette carte, à r cases au plus de x,y (M3-6)
##   [si quete:pommes:rapporter]  les faits peuvent contenir « : » et « , » (faits posés par le jeu)
##   ~ quete pommes               commence la quête `game/quetes/pommes.txt` (M3-6)
##   ~ permets auberge 75,30 fer_a_cheval 1   le personnage permet d'y prendre cet objet, ce nombre (M3-8, M3-10)
##   # …                          commentaire
##
## Utilisation : `var d := Dialogue.load_file(path)`, puis `d.start()`, et `d.step()` rend
## l'étape à montrer : {kind: "line", speaker, text}, {kind: "choices", options: [texte…]}
## ou {kind: "end"}. Après une réplique : `d.step()` ; après une question : `d.choose(i)`.
## Les échanges touchent `inventory` (le héros, `Inventory.hero()`, si rien n'est donné) et
## émettent `exchanged` pour la petite notification « + Pain de seigle ».

## Un échange vient d'avoir lieu : {gain: vrai si le héros reçoit, id: objet ("" pour des pièces),
## n: nombre d'objets, piastres: montant}.
signal exchanged(change: Dictionary)

const END := "fin"
## Réponses visibles en même temps, au plus (MECANIQUES § Dialogues : 2 à 4).
const MAX_CHOICES := 4
const START := "debut"

## nœud → liste d'entrées {kind, conds, …, line}
var nodes: Dictionary = {}
var first_node := ""
var errors: PackedStringArray = []
var path := ""
## Inventaire touché par les échanges (null = celui du héros).
var inventory: Inventory
## Dernière prise refusée (« ~ prends » sans avoir l'objet) : vrai jusqu'au prochain échange.
var refused := false

var _node := ""
var _index := 0
## Choix visibles proposés à la dernière étape : liste de cibles.
var _targets: Array[String] = []
var _ended := true

static var _cond_re: RegEx
static var _fact_re: RegEx
static var _permit_re: RegEx


static func _regexes() -> void:
	if _cond_re == null:
		# Groupes : 1 non ; 2-5 lieu (carte, x, y, rayon) ; 6-7 objet (nombre, id) ; 8 fait.
		_cond_re = RegEx.create_from_string(
			"\\[\\s*si\\s+(non\\s+)?(?:lieu\\s+([A-Za-z0-9_]+)\\s+(\\d+)\\s*,\\s*(\\d+)(?:\\s+(\\d+))?"
			+ "|a\\s+(?:(\\d+)\\s+)?([A-Za-z0-9_]+)|([A-Za-z0-9_:,]+))\\s*\\]")
		_fact_re = RegEx.create_from_string("^[A-Za-z0-9_]+$")
		_permit_re = RegEx.create_from_string(
			"^([A-Za-z0-9_]+)\\s+(\\d+)\\s*,\\s*(\\d+)\\s+([A-Za-z0-9_]+)(?:\\s+(\\d+))?$")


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
		var pc := parse_conds(line)
		for err: String in pc["errors"]:
			d.errors.append("ligne %d : %s" % [n, err])
		var conds: Array = pc["conds"]
		line = pc["rest"]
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
		elif line.begins_with("~ donne") or line.begins_with("~ prends") or line.begins_with("~donne") or line.begins_with("~prends"):
			var words := line.substr(1).strip_edges().split(" ", false)
			var g := goods(words.slice(1)) if words.size() in [2, 3] else {"error": "« ~ %s [nombre] objet » attendu" % words[0]}
			if g.has("error"):
				d.errors.append("ligne %d : %s" % [n, g["error"]])
				continue
			e.merge(g)
			e["kind"] = "give" if words[0] == "donne" else "take"
		elif line.begins_with("~ quete") or line.begins_with("~quete"):
			var qw := line.substr(1).strip_edges().split(" ", false)
			if qw.size() != 2 or not _fact_re.search(qw[1]):
				d.errors.append("ligne %d : « ~ quete identifiant » attendu" % n)
				continue
			if not Quests.exists(qw[1]):
				d.errors.append("ligne %d : quête inconnue « %s » (voir game/quetes/)" % [n, qw[1]])
				continue
			e["kind"] = "quest"
			e["quest"] = qw[1]
		elif line.begins_with("~ permets") or line.begins_with("~permets"):
			var pw := line.substr(1).strip_edges().trim_prefix("permets").strip_edges()
			var pm := _permit_re.search(pw)
			if pm == null:
				d.errors.append("ligne %d : « ~ permets carte x,y objet [nombre] » attendu" % n)
				continue
			if not ItemDB.has(pm.get_string(4)):
				d.errors.append("ligne %d : objet inconnu « %s » (voir game/objets/)" % [n, pm.get_string(4)])
				continue
			var pn := 1 if pm.get_string(5).is_empty() else int(pm.get_string(5))
			if pn <= 0:
				d.errors.append("ligne %d : « ~ permets » : nombre au moins 1" % n)
				continue
			e["kind"] = "permit"
			e["key"] = WorldItems.key(pm.get_string(1), Vector2i(int(pm.get_string(2)), int(pm.get_string(3))))
			e["id"] = pm.get_string(4)
			e["n"] = pn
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


## Conditions `[si …]` d'une ligne : {conds, rest (la ligne sans elles), errors}. Partagé avec
## les quêtes (M3-6). Chaque condition : {fact, neg} ; {id, n} ou {piastres} pour le sac et la
## bourse ; {lieu, cell, r} pour l'endroit où se tient le héros. « fact » sert aussi de clé unique.
static func parse_conds(line: String) -> Dictionary:
	_regexes()
	var conds: Array = []
	var errors: PackedStringArray = []
	for m in _cond_re.search_all(line):
		var neg := not m.get_string(1).is_empty()
		if not m.get_string(2).is_empty():
			var c := Vector2i(int(m.get_string(3)), int(m.get_string(4)))
			var r := int(m.get_string(5)) if not m.get_string(5).is_empty() else 0
			conds.append({"lieu": m.get_string(2), "cell": c, "r": r, "neg": neg,
				"fact": "lieu %s %d,%d %d" % [m.get_string(2), c.x, c.y, r]})
		elif m.get_string(8).is_empty():
			# [si a N objet] : condition sur le sac ou la bourse.
			var words := [m.get_string(6), m.get_string(7)] if not m.get_string(6).is_empty() else [m.get_string(7)]
			var g := goods(words)
			if g.has("error"):
				errors.append(g["error"])
				continue
			g["neg"] = neg
			g["fact"] = "a %d %s" % [int(g.get("n", 0)) + int(g.get("piastres", 0)), g.get("id", "pieces")]
			conds.append(g)
		else:
			conds.append({"fact": m.get_string(8), "neg": neg})
	var rest := _cond_re.sub(line, "", true).strip_edges()
	if rest.contains("[si") or rest.contains("[ si"):
		errors.append("condition « [si …] » mal écrite")
	return {"conds": conds, "rest": rest, "errors": errors}


## Vrai si toutes les conditions tiennent (sac et bourse de `inv`, faits, lieu du héros).
static func holds(conds: Array, inv: Inventory) -> bool:
	for c: Dictionary in conds:
		var on: bool
		if c.has("lieu"):
			on = Quests.here_map == c["lieu"] and Vector2(Quests.here_cell - c["cell"]).length() <= float(c["r"]) + 0.01
		elif c.has("piastres"):
			on = inv.purse >= int(c["piastres"])
		elif c.has("id"):
			on = inv.has(c["id"], int(c["n"]))
		else:
			on = Facts.has(c["fact"])
		if on == c["neg"]:
			return false
	return true


## « [N] objet » d'une condition ou d'un échange → {id, n} pour un objet, {piastres} pour des
## pièces (« 3 deniers », « 1 liard »), ou {error}. Sans nombre : un seul.
static func goods(words: Array) -> Dictionary:
	var count := 1
	var what: String = words[-1] if not words.is_empty() else ""
	if words.size() == 2:
		if not str(words[0]).is_valid_int() or int(words[0]) <= 0:
			return {"error": "nombre invalide « %s »" % words[0]}
		count = int(words[0])
	elif words.size() != 1:
		return {"error": "« [nombre] objet » attendu"}
	var coin := Money.unit_value(what.to_lower())
	if coin > 0:
		return {"piastres": count * coin}
	if not ItemDB.has(what):
		return {"error": "objet inconnu « %s » (voir game/objets/)" % what}
	return {"id": what, "n": count}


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


func _inv() -> Inventory:
	return inventory if inventory != null else Inventory.hero()


func _holds(conds: Array) -> bool:
	return holds(conds, _inv())


## « ~ donne » (gain) ou « ~ prends » : objet ou pièces. Une prise que le héros ne peut pas
## honorer ne retire rien (`refused`).
func _exchange(e: Dictionary, gain: bool) -> void:
	var inv := _inv()
	var piastres := int(e.get("piastres", 0))
	var id := str(e.get("id", ""))
	var n := int(e.get("n", 0))
	var ok := true
	if gain:
		if id.is_empty():
			inv.purse += piastres
		else:
			ok = inv.add(id, n) == n
	else:
		ok = inv.pay(piastres) if id.is_empty() else inv.give_away(id, n)
	refused = not ok and not gain
	if not ok:
		push_warning("Dialogue %s, ligne %d : échange impossible (%s)" % [path, e["line"], "le héros n'a pas de quoi donner" if not gain else "le sac refuse l'objet"])
		return
	exchanged.emit({"gain": gain, "id": id, "n": n, "piastres": piastres})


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
			"give":
				_exchange(e, true)
			"take":
				_exchange(e, false)
			"quest":
				Quests.start(e["quest"])
			"permit":
				WorldItems.permit(e["key"], e["id"], e["n"])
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
