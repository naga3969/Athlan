# version 0.2.0
class_name AlchemyDB
extends RefCounted
## Fiches des composants de l'alchimie (M4-5a, `docs/mecaniques/alchimiste.md`, D-066) : lecture de
## `game/alchimie/composants.txt`. Format complet : `game/alchimie/LISEZMOI.md`.
##
##   == varbulle                       ouvre la fiche d'un composant (identifiant)
##   nom : Varbulle                    champs : nom, élément, usage, analyse, et un effet par base
##   potion : rien                     bu, il ne fait rien
##   pâte : 1 : voir dans le noir      sur la peau, à partir de cette concentration (Ȼ), cet effet
##   huile : 1 : …                     sur un objet (répétable : un seuil par ligne)
##   Permet aux yeux de voir…          toute autre ligne : la description
##
## Un composant est un Dictionary : {id, name, element, usage, difficulty, thresholds, description,
## line, waiting}. `thresholds` (M4-12b) donne pour chaque base ("potion", "pate", "huile") la liste de ses
## seuils {at (dixièmes de Ȼ, entier), effect}, du plus bas au plus haut ; vide : le composant ne fait
## rien dans cette base. `waiting` : ses effets attendent Antoine (« en attente »).
## Les concentrations se comptent partout en **dixièmes de Ȼ** (fiche § 1 : arrondi au dixième).

const FILE := "res://alchimie/composants.txt"
const FIELDS := ["nom", "élément", "usage", "analyse", "potion", "pâte", "huile"]
## Champ de la fiche → base (type de préparation) ; chaque fiche doit remplir les trois.
const BASE_FIELDS := {"potion": "potion", "pâte": "pate", "huile": "huile"}
const NOTHING := "rien"
const WAITING := "en attente"
const ELEMENTS := ["feu", "eau", "air", "terre", "lumière", "obscurité", "ombre", "aucun"]

static var _comps: Dictionary = {}
static var _order: Array[String] = []
static var _errors: PackedStringArray = []
static var _loaded := false


static func load_all(force := false) -> void:
	if _loaded and not force:
		return
	_loaded = true
	var fa := FileAccess.open(FILE, FileAccess.READ)
	if fa == null:
		_comps = {}
		_order = []
		_errors = PackedStringArray(["composants.txt : illisible"])
		return
	var res := parse(fa.get_as_text())
	_errors = res["errors"]
	_comps = {}
	_order = []
	for c: Dictionary in res["components"]:
		_comps[c["id"]] = c
		_order.append(c["id"])


static func errors() -> PackedStringArray:
	load_all()
	return _errors


static func has(id: String) -> bool:
	load_all()
	return _comps.has(id)


static func component(id: String) -> Dictionary:
	load_all()
	return _comps.get(id, {})


static func name_of(id: String) -> String:
	return str(component(id).get("name", id))


## Seuils du composant `id` dans la base `type` ("potion", "pate", "huile") ; [] s'il n'y fait rien.
static func thresholds(id: String, type: String) -> Array:
	return (component(id).get("thresholds", {}) as Dictionary).get(type, [])


## Identifiants, dans l'ordre du fichier.
static func ids() -> Array[String]:
	load_all()
	return _order.duplicate()


## Concentration écrite (« 0,5 », « 1 », « 0,05 ») en centièmes de Ȼ ; −1 si illisible.
static func parse_hundredths(text: String) -> int:
	var re := RegEx.create_from_string("^(\\d+)(?:[.,](\\d{1,2}))?$")
	var m := re.search(text.strip_edges())
	if m == null:
		return -1
	var dec := m.get_string(2).rpad(2, "0") if not m.get_string(2).is_empty() else "00"
	return int(m.get_string(1)) * 100 + int(dec)


## Lit le texte du fichier. Rend {components: Array, errors: PackedStringArray}.
static func parse(text: String, file := "composants.txt") -> Dictionary:
	var id_re := RegEx.create_from_string("^[a-z0-9_]+$")
	var field_re := RegEx.create_from_string("^([a-zàâçéèêëîïôûù]+)\\s*:\\s*(.*)$")
	var out: Array = []
	var errors: PackedStringArray = []
	var cur: Dictionary = {}
	var seen := {}
	var n := 0
	for raw in text.split("\n"):
		n += 1
		var line := raw.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		if line.begins_with("=="):
			_finish(cur, out, errors, file)
			var id := line.trim_prefix("==").strip_edges()
			cur = {"id": id, "line": n, "name": "", "element": "aucun", "usage": "", "difficulty": 3,
				"thresholds": {"potion": [], "pate": [], "huile": []}, "waiting": false, "description": "", "_fields": {}}
			if not id_re.search(id):
				errors.append("%s ligne %d : identifiant invalide « %s » (minuscules sans accent, chiffres, _)" % [file, n, id])
				cur["_bad"] = true
			elif seen.has(id):
				errors.append("%s ligne %d : composant « %s » déjà défini ligne %d" % [file, n, id, seen[id]])
				cur["_bad"] = true
			seen[id] = n
			continue
		if cur.is_empty():
			errors.append("%s ligne %d : texte avant le premier « == identifiant »" % [file, n])
			continue
		var m := field_re.search(line)
		if m != null and str(cur["description"]).is_empty():
			var key := m.get_string(1)
			var val := m.get_string(2).strip_edges()
			if not FIELDS.has(key):
				errors.append("%s ligne %d : champ inconnu « %s » (%s)" % [file, n, key, ", ".join(FIELDS)])
				continue
			var is_base := BASE_FIELDS.has(key)
			if cur["_fields"].has(key) and (not is_base or val == NOTHING or val == WAITING
					or cur["_fields"][key] == NOTHING):
				errors.append("%s ligne %d : champ « %s » déjà donné" % [file, n, key])
				continue
			cur["_fields"][key] = NOTHING if is_base and (val == NOTHING or val == WAITING) else str(n)
			match key:
				"nom":
					cur["name"] = val
				"élément":
					if not ELEMENTS.has(val):
						errors.append("%s ligne %d : élément inconnu « %s » (%s)" % [file, n, val, ", ".join(ELEMENTS)])
					cur["element"] = val
				"usage":
					cur["usage"] = val
				"analyse":
					if not val.is_valid_int() or int(val) < 0 or int(val) > 9:
						errors.append("%s ligne %d : difficulté d'analyse illisible « %s » (de 0 à 9)" % [file, n, val])
					else:
						cur["difficulty"] = int(val)
				"potion", "pâte", "huile":
					if val == NOTHING:
						continue
					if val == WAITING:
						cur["waiting"] = true
						continue
					var colon := val.find(":")
					var at := parse_hundredths(val.substr(0, colon)) if colon > 0 else -1
					var effect := val.substr(colon + 1).strip_edges() if colon > 0 else ""
					if at <= 0 or at % 10 != 0 or effect.is_empty():
						errors.append("%s ligne %d : seuil illisible « %s » (« 2,3 : effet », au dixième de Ȼ, ou « rien »)" % [file, n, val])
						continue
					var th: Array = cur["thresholds"][BASE_FIELDS[key]]
					if not th.is_empty() and int(th[-1]["at"]) >= at / 10:
						errors.append("%s ligne %d : les seuils vont du plus bas au plus haut" % [file, n])
						continue
					th.append({"at": at / 10, "effect": effect})
			continue
		var d: String = cur["description"]
		cur["description"] = line if d.is_empty() else d + " " + line
	_finish(cur, out, errors, file)
	return {"components": out, "errors": errors}


static func _finish(cur: Dictionary, out: Array, errors: PackedStringArray, file: String) -> void:
	if cur.is_empty() or cur.has("_bad"):
		return
	var missing: PackedStringArray = []
	if str(cur["name"]).is_empty():
		missing.append("nom")
	if not cur["_fields"].has("élément"):
		missing.append("élément")
	for b: String in BASE_FIELDS:
		if not cur["_fields"].has(b):
			missing.append(b)
	if str(cur["description"]).is_empty():
		missing.append("description")
	if not missing.is_empty():
		errors.append("%s ligne %d : composant « %s » sans %s" % [file, cur["line"], cur["id"], ", ".join(missing)])
		return
	cur.erase("_fields")
	out.append(cur)
