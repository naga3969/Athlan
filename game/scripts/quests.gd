# version 0.1.0
class_name Quests
extends RefCounted
## Les quêtes de la partie (M3-6, MECANIQUES § Quêtes, D-052) : les fiches lues dans
## `game/quetes/`, et où en est chacune. État de partie, comme Facts : la sauvegarde l'écrit
## (`to_dict()`) et le relit (`from_dict()`).
##
## `update()` regarde le monde (faits, sac, lieu du héros) : une quête commence quand une de ses
## lignes `debut` tient, puis passe d'étape en étape tant qu'une ligne `fin` tient (une étape dont
## la fin est déjà vraie est sautée). Ce qui arrive (nouvelle quête, étape suivante, fin) est mis
## dans `pending`, que le journal (`QuestLog`) transforme en notifications.
##
## Faits posés : `quete:<id>` (commencée), `quete:<id>:<etape>` (chaque étape atteinte, gardés),
## `quete:<id>:reussie` ou `quete:<id>:ratee`.
##
## État d'une quête : {stage, status ("en_cours", "reussie", "ratee"), hidden, order, history}.

const DIR := "res://quetes/"
const RUNNING := "en_cours"
## Étapes franchies d'un coup au plus (boucle « a -> b -> a » toujours vraie : on coupe).
const MAX_HOPS := 20

static var _defs: Dictionary = {}
static var _loaded := false
static var states: Dictionary = {}
## Quête suivie (son repère est sur la mini-carte) ; "" = aucune.
static var tracked := ""
## Compteur des quêtes commencées : range le journal, désigne la dernière commencée.
static var _counter := 0
## Ce qui vient d'arriver, à annoncer : {kind: "start" | "stage" | "end", id, status}.
static var pending: Array[Dictionary] = []
## Où se tient le héros (pour `[si lieu …]`), mis à jour par QuestLog.
static var here_map := ""
static var here_cell := Vector2i(-1, -1)
## Vrai si le repère de la mini-carte a été posé par une quête (on ne touche pas aux autres).
static var owns_waypoint := false


# --- Fiches ----------------------------------------------------------------------------------

## Fiches de quête, lues une fois. Une fiche fautive est signalée et laissée de côté.
static func defs() -> Dictionary:
	if not _loaded:
		_loaded = true
		for f in DirAccess.get_files_at(DIR):
			if not f.ends_with(".txt"):
				continue
			var q := Quest.load_file(DIR + f)
			for e in q.errors:
				push_error("Quête %s : %s" % [f, e])
			if q.errors.is_empty():
				_defs[q.id] = q
	return _defs


static func def(id: String) -> Quest:
	return defs().get(id)


## Vrai si le fichier de la quête existe (sert à vérifier `~ quete` dans les dialogues).
static func exists(id: String) -> bool:
	return _defs.has(id) or FileAccess.file_exists(DIR + id + ".txt")


## Remplace les fiches lues dans `game/quetes/` (tests) ; `reset_defs` les relit.
static func use(list: Array[Quest]) -> void:
	_loaded = true
	_defs.clear()
	for q in list:
		_defs[q.id] = q
	clear()


static func reset_defs() -> void:
	_loaded = false
	_defs.clear()
	clear()


## Nouvelle partie : aucune quête commencée.
static func clear() -> void:
	states.clear()
	tracked = ""
	_counter = 0
	pending.clear()
	if owns_waypoint:
		Waypoint.clear()
	owns_waypoint = false


# --- Avancer ---------------------------------------------------------------------------------

static func state(id: String) -> Dictionary:
	return states.get(id, {})


static func running(id: String) -> bool:
	return state(id).get("status", "") == RUNNING


## Commence une quête (ligne `debut`, ou `~ quete` dans un dialogue). Sans effet si elle est
## déjà commencée ou inconnue. Rend vrai si elle vient de commencer.
static func start(id: String) -> bool:
	var q := def(id)
	if q == null:
		push_warning("Quête inconnue « %s »" % id)
		return false
	if states.has(id):
		return false
	_counter += 1
	states[id] = {"stage": "", "status": RUNNING, "hidden": false, "order": _counter, "history": []}
	Facts.remember("quete:" + id)
	pending.append({"kind": "start", "id": id})
	if tracked.is_empty():
		tracked = id
	_enter(q, q.first_stage)
	_advance(q)
	return true


## Regarde le monde : commence les quêtes dont un `debut` tient, fait avancer celles en cours.
static func update(inv: Inventory = null) -> void:
	if inv == null:
		inv = Inventory.hero()
	for id: String in defs():
		var q: Quest = _defs[id]
		if not states.has(id):
			for conds: Array in q.starts:
				if Dialogue.holds(conds, inv):
					start(id)
					break
		elif running(id):
			_advance(q, inv)


## Passe d'étape en étape tant qu'une ligne `fin` de l'étape courante tient.
static func _advance(q: Quest, inv: Inventory = null) -> void:
	if inv == null:
		inv = Inventory.hero()
	var st: Dictionary = states[q.id]
	for hop in MAX_HOPS:
		if st["status"] != RUNNING:
			return
		var stage: Dictionary = q.stages.get(st["stage"], {})
		var moved := false
		for e: Dictionary in stage.get("ends", []):
			if Dialogue.holds(e["conds"], inv):
				var t: String = e["target"]
				if t == Quest.SUCCESS or t == Quest.FAILURE:
					_finish(q, t)
				else:
					_enter(q, t)
					pending.append({"kind": "stage", "id": q.id})
				moved = true
				break
		if not moved:
			return
	push_warning("Quête %s : l'étape « %s » boucle, arrêt" % [q.id, st["stage"]])


static func _enter(q: Quest, stage_name: String) -> void:
	var st: Dictionary = states[q.id]
	st["stage"] = stage_name
	(st["history"] as Array).append(stage_name)
	Facts.remember("quete:%s:%s" % [q.id, stage_name])
	var d: Dialogue = q.stages[stage_name]["enter"]
	if d != null:
		if not d.has_meta("announced"):
			d.set_meta("announced", true)
			d.exchanged.connect(func(c: Dictionary) -> void: ExchangeNotice.announce(c))
		d.start()
		d.step()  # pas de réplique : toutes les actions s'exécutent d'un coup


static func _finish(q: Quest, status: String) -> void:
	var st: Dictionary = states[q.id]
	st["status"] = status
	Facts.remember("quete:%s:%s" % [q.id, status])
	pending.append({"kind": "end", "id": q.id, "status": status})
	if tracked == q.id:
		tracked = ""
		_track_latest()


# --- Suivre, masquer -------------------------------------------------------------------------

## Suit une quête en cours (une seule à la fois) ; une quête masquée redevient visible.
static func track(id: String) -> void:
	if not running(id):
		return
	states[id]["hidden"] = false
	tracked = id


## Masque une quête du journal (Q26 : on ne l'abandonne pas, on la range « pour plus tard »).
## Une quête masquée n'est plus suivie.
static func set_hidden(id: String, on: bool) -> void:
	if not states.has(id):
		return
	states[id]["hidden"] = on
	if on and tracked == id:
		tracked = ""
		_track_latest()
	elif not on and tracked.is_empty() and running(id):
		tracked = id


## Suit la dernière quête commencée, en cours et non masquée, s'il y en a une.
static func _track_latest() -> void:
	var best := ""
	var best_order := -1
	for id: String in states:
		var st: Dictionary = states[id]
		if st["status"] == RUNNING and not st["hidden"] and int(st["order"]) > best_order and def(id) != null:
			best = id
			best_order = int(st["order"])
	tracked = best


## Quêtes d'une liste du journal : "en_cours" (non masquées), "masquees", "terminees" ; rangées
## par lieu, puis par importance (grande, secondaire, petite), puis de la plus récente à la plus
## ancienne (Q26).
static func listed(which: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in states:
		var q := def(id)
		if q == null:
			continue
		var st: Dictionary = states[id]
		var on: bool
		match which:
			"en_cours":
				on = st["status"] == RUNNING and not st["hidden"]
			"masquees":
				on = st["status"] == RUNNING and st["hidden"]
			_:
				on = st["status"] != RUNNING
		if on:
			out.append(id)
	out.sort_custom(func(a: String, b: String) -> bool:
		var qa := def(a)
		var qb := def(b)
		if qa.place != qb.place:
			return qa.place.naturalnocasecmp_to(qb.place) < 0
		if qa.rank() != qb.rank():
			return qa.rank() < qb.rank()
		return int(states[a]["order"]) > int(states[b]["order"]))
	return out


# --- Repère ----------------------------------------------------------------------------------

## Repère de l'étape en cours de la quête suivie : {map, cell, r} ou {} s'il n'y en a pas.
## `hour` : pour placer un PNJ que le jeu n'a pas encore placé.
static func marker(hour := 12.0) -> Dictionary:
	if tracked.is_empty() or not running(tracked):
		return {}
	var q := def(tracked)
	if q == null:
		return {}
	var mk: Dictionary = q.stages.get(states[tracked]["stage"], {}).get("marker", {})
	match str(mk.get("kind", "")):
		"cell":
			return {"map": mk["map"], "cell": mk["cell"], "r": 0}
		"zone":
			return {"map": mk["map"], "cell": mk["cell"], "r": mk["r"]}
		"npc":
			var who := npc_character(mk["npc"])
			if who.is_empty():
				return {}
			var ns := Townsfolk.state(who, hour)
			return {"map": ns["map"], "cell": ns["cell"], "r": 0}
	return {}


## Personnage (nom au manifeste) d'un PNJ nommé dans une quête : le nom de son fichier d'emploi
## du temps (« jardinier ») ou son personnage (« gardener »). "" s'il n'en a pas.
static func npc_character(name: String) -> String:
	for s: Schedule in Townsfolk.schedules().values():
		if s.character == name or s.path.get_file().get_basename() == name:
			return s.character
	return ""


## Met le repère de la mini-carte à jour d'après la quête suivie. Un repère posé autrement
## (captures, `--waypoint`) n'est pas effacé tant qu'aucune quête n'en pose un.
static func sync_waypoint(hour := 12.0) -> void:
	var mk := marker(hour)
	if mk.is_empty():
		if owns_waypoint:
			Waypoint.clear()
			owns_waypoint = false
		return
	var label := def(tracked).title
	if Waypoint.map_id != mk["map"] or Waypoint.cell != mk["cell"] or Waypoint.radius != int(mk["r"]) or Waypoint.label != label:
		Waypoint.set_target(mk["map"], mk["cell"], label, int(mk["r"]))
	owns_waypoint = true


# --- Sauvegarde ------------------------------------------------------------------------------

static func to_dict() -> Dictionary:
	var out := {}
	for id: String in states:
		var st: Dictionary = states[id]
		out[id] = {"stage": st["stage"], "status": st["status"], "hidden": st["hidden"],
			"order": st["order"], "history": (st["history"] as Array).duplicate()}
	return {"states": out, "tracked": tracked, "counter": _counter}


## Relit une sauvegarde. Une quête dont la fiche a disparu est oubliée ; une étape disparue
## ramène à la première.
static func from_dict(d: Dictionary) -> void:
	clear()
	var src = d.get("states", {})
	if not src is Dictionary:
		return
	for id in src:
		var q := def(str(id))
		var st = src[id]
		if q == null or not st is Dictionary:
			continue
		var stage := str(st.get("stage", ""))
		if not q.stages.has(stage):
			stage = q.first_stage
		var status := str(st.get("status", RUNNING))
		if not status in [RUNNING, Quest.SUCCESS, Quest.FAILURE]:
			status = RUNNING
		var history: Array = []
		for h in st.get("history", []):
			if q.stages.has(str(h)):
				history.append(str(h))
		if history.is_empty():
			history.append(stage)
		states[str(id)] = {"stage": stage, "status": status, "hidden": bool(st.get("hidden", false)),
			"order": int(st.get("order", 0)), "history": history}
	_counter = int(d.get("counter", states.size()))
	var t := str(d.get("tracked", ""))
	tracked = t if running(t) else ""
