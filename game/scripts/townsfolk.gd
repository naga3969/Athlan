# version 0.2.0
class_name Townsfolk
extends RefCounted
## Où sont les PNJ qui ont un emploi du temps (M2-7), y compris sur les cartes qui ne sont pas
## chargées. Le monde ne garde qu'une carte à la fois : la scène (TownLife) fait marcher les PNJ
## de la carte courante ; les autres « sautent » d'un lieu à l'autre sans calculer leurs pas.
## État de partie, comme Facts : la sauvegarde (M3-5) l'écrit (`to_dict()`) et le relit (`from_dict()`).
##
## État d'un PNJ : {map, cell, slot, arrived, hidden}
##   map, cell : où il est (ou, s'il n'est pas arrivé, le seuil par où il entre dans `map`) ;
##   slot : indice de la tranche de son emploi du temps qu'il suit ;
##   arrived : vrai une fois sur le lieu de la tranche ; hidden : caché (« ~ cache », il dort).

const DIR := "res://pnj/"
## Au premier placement, si la tranche en cours a commencé il y a moins que ça (heures), le PNJ
## part du lieu de la tranche précédente : il est en chemin.
const EN_ROUTE_HOURS := 0.5

static var _schedules: Dictionary = {}
static var _loaded := false
static var states: Dictionary = {}
## Emplois du temps suspendus : les PNJ restent où ils sont (tests).
static var hold := false
## Menu de débogage : dessiner le chemin des PNJ.
static var show_paths := false


## Emplois du temps par personnage (nom au manifeste), lus une fois dans `game/pnj/`.
static func schedules() -> Dictionary:
	if not _loaded:
		_loaded = true
		for f in DirAccess.get_files_at(DIR):
			if not f.ends_with(".txt"):
				continue
			var s := Schedule.load_file(DIR + f)
			for e in s.errors:
				push_error("PNJ %s : %s" % [f, e])
			if s.errors.is_empty():
				_schedules[s.character] = s
	return _schedules


static func schedule(npc: String) -> Schedule:
	return schedules().get(npc)


## Vrai si l'emploi du temps de ce PNJ passe par la carte `map_id` : c'est lui qui l'y place.
static func manages(npc: String, map_id: String) -> bool:
	var s := schedule(npc)
	return s != null and map_id != "" and s.maps().has(map_id)


## État du PNJ, créé au premier appel d'après l'heure `h` (voir EN_ROUTE_HOURS).
static func state(npc: String, h: float) -> Dictionary:
	if states.has(npc):
		return states[npc]
	var s := schedule(npc)
	var i := s.index_at(h)
	var st := {}
	if s.entries.size() > 1 and s.elapsed(i, h) < EN_ROUTE_HOURS:
		var prev: Dictionary = s.entries[posmod(i - 1, s.entries.size())]
		st = {"map": prev["map"], "cell": prev["cell"], "slot": i, "arrived": false, "hidden": false}
	else:
		var e: Dictionary = s.entries[i]
		st = {"map": e["map"], "cell": e["cell"], "slot": i, "arrived": true, "hidden": e["hide"]}
	states[npc] = st
	return st


## Pose un PNJ quelque part, arrivé et visible, sans changer de tranche (tests, débogage).
static func place(npc: String, map_id: String, cell: Vector2i, h := 12.0) -> void:
	var st := state(npc, h)
	st["map"] = map_id
	st["cell"] = cell
	st["arrived"] = true
	st["hidden"] = false


## Remplace les emplois du temps lus dans `game/pnj/` (tests) ; `reset_schedules` les relit.
static func use(list: Array[Schedule]) -> void:
	_loaded = true
	_schedules.clear()
	for s in list:
		_schedules[s.character] = s
	states.clear()


static func reset_schedules() -> void:
	_loaded = false
	_schedules.clear()
	states.clear()


## Oublie où sont les PNJ (nouvelle partie, tests).
static func clear() -> void:
	states.clear()
	hold = false


## États des PNJ, prêts pour une sauvegarde (cases en [x, y]).
static func to_dict() -> Dictionary:
	var out := {}
	for npc: String in states:
		var st: Dictionary = states[npc]
		out[npc] = {"map": st["map"], "cell": [st["cell"].x, st["cell"].y], "slot": st["slot"],
			"arrived": st["arrived"], "hidden": st["hidden"]}
	return out


## Relit les états d'une sauvegarde. Un PNJ qui n'a plus d'emploi du temps, ou dont la tranche
## n'existe plus, est oublié : il sera replacé d'après l'heure, comme en début de partie.
static func from_dict(d: Dictionary) -> void:
	states.clear()
	for npc in d:
		var st = d[npc]
		var s := schedule(str(npc))
		if s == null or not st is Dictionary:
			continue
		var c = st.get("cell", [])
		var slot := int(st.get("slot", -1))
		if not c is Array or c.size() != 2 or slot < 0 or slot >= s.entries.size():
			continue
		states[str(npc)] = {"map": str(st.get("map", "")), "cell": Vector2i(int(c[0]), int(c[1])),
			"slot": slot, "arrived": bool(st.get("arrived", true)), "hidden": bool(st.get("hidden", false))}
