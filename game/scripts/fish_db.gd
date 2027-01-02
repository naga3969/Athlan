# version 0.2.0
class_name FishDB
extends RefCounted
## Fiches de poissons (M4-6a, docs/mecaniques/peche.md § 4) : lecture de `game/peche/*.txt`.
## Format complet : `game/peche/LISEZMOI.md`.
##
## Une espèce est un Dictionary : {id, item (objet de game/objets/), waters (PackedStringArray),
## depth (Vector2i : du bord au large), times (moments de la journée), baits (appâts qui lui
## plaisent ; « nu » : l'hameçon nu), corner (se tient près des pontons et des roseaux), mouth (dans
## le lac, seulement au débouché d'un torrent), weight (poids du tirage), grams (Vector2i), strength,
## endurance, turns (combat, M4-6b : `FishFight` ; force 0 : il vient à la main), notes, file, line}.

const FOLDER := "res://peche"
const WATERS := ["lac", "torrent"]
## Dans l'ordre de `DayNight.PHASES`.
const TIMES := ["jour", "crepuscule", "nuit", "aube"]
## Poids du tirage selon la rareté (fiche § 4).
const RARITY := {"tres_commun": 40, "commun": 25, "peu_commun": 10, "rare": 3}
const FIELDS := ["objet", "eau", "fond", "quand", "appats", "coin", "rarete", "poids", "force", "endurance", "change", "notes"]
## Le combat : les trois, ou aucun.
const FIGHT := ["force", "endurance", "change"]
const REQUIRED := ["objet", "eau", "fond", "quand", "appats", "rarete", "poids"]
const MAX_DEPTH := 5

static var _species: Dictionary = {}
static var _errors: PackedStringArray = []
static var _loaded := false


static func load_all() -> void:
	if _loaded:
		return
	_loaded = true
	for f in DirAccess.get_files_at(FOLDER):
		if not f.ends_with(".txt"):
			continue
		var res := parse(FileAccess.get_file_as_string("%s/%s" % [FOLDER, f]), f)
		_errors.append_array(res["errors"])
		for sp: Dictionary in res["species"]:
			if _species.has(sp["id"]):
				_errors.append("%s ligne %d : espèce « %s » déjà définie" % [f, sp["line"], sp["id"]])
			else:
				_species[sp["id"]] = sp


static func errors() -> PackedStringArray:
	load_all()
	return _errors


static func ids() -> Array:
	load_all()
	return _species.keys()


static func species(id: String) -> Dictionary:
	load_all()
	return _species.get(id, {})


## Lit un fichier d'espèces. Rend {species: Array, errors: PackedStringArray}.
static func parse(text: String, file := "poissons.txt") -> Dictionary:
	var out: Array = []
	var errs: PackedStringArray = []
	var id_re := RegEx.create_from_string("^[a-z0-9_]+$")
	var cur: Dictionary = {}
	var n := 0
	for raw in text.split("\n"):
		n += 1
		var line := raw.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		if line.begins_with("=="):
			_finish(cur, out, errs, file)
			var id := line.trim_prefix("==").strip_edges()
			cur = {"id": id, "item": "", "waters": PackedStringArray(), "depth": Vector2i(1, MAX_DEPTH),
				"times": PackedStringArray(), "baits": PackedStringArray(), "corner": false, "mouth": false, "weight": 0,
				"grams": Vector2i.ZERO, "strength": 0.0, "endurance": 0.0, "turns": Vector2.ZERO, "notes": "", "file": file, "line": n, "_seen": {}, "_bad": false}
			if not id_re.search(id):
				errs.append("%s ligne %d : identifiant invalide « %s » (minuscules sans accent, chiffres, _)" % [file, n, id])
				cur["_bad"] = true
			continue
		var colon := line.find(":")
		var key := line.substr(0, colon).strip_edges()
		if cur.is_empty() or colon < 0:
			errs.append("%s ligne %d : ligne illisible (écrire « champ : valeur » sous un « == espèce »)" % [file, n])
			continue
		var err := _field(cur, key, line.substr(colon + 1).strip_edges())
		cur["_seen"][key] = true
		if not err.is_empty():
			errs.append("%s ligne %d : %s" % [file, n, err])
			cur["_bad"] = true
	_finish(cur, out, errs, file)
	return {"species": out, "errors": errs}


## Range un champ dans la fiche ; rend l'erreur, ou "".
static func _field(cur: Dictionary, key: String, val: String) -> String:
	match key:
		"objet":
			if not ItemDB.has(val):
				return "objet inconnu « %s » (game/objets/)" % val
			cur["item"] = val
		"eau":
			cur["waters"] = _words(val)
			return _unknown(cur["waters"], WATERS, "eau inconnue")
		"quand":
			cur["times"] = _words(val)
			return _unknown(cur["times"], TIMES, "moment inconnu")
		"appats":
			cur["baits"] = _words(val)
			for b: String in cur["baits"]:
				if b != "nu" and not Array(ItemDB.item(b).get("tags", [])).has("appat"):
					return "appât inconnu « %s » (« nu », ou un objet de type appat)" % b
		"fond":
			var d := _range(val, 1)
			if d.x < 1 or d.y > MAX_DEPTH:
				return "fond illisible « %s » (de 1 à %d : « 1-2 »)" % [val, MAX_DEPTH]
			cur["depth"] = d
		"poids":
			cur["grams"] = _range(val, 1000)
			if cur["grams"].x < 1:
				return "poids illisible « %s » (en kg : « 0,1-0,6 »)" % val
		"rarete":
			if not RARITY.has(val):
				return "rareté inconnue « %s » (%s)" % [val, ", ".join(RARITY.keys())]
			cur["weight"] = RARITY[val]
		"coin":
			if not val in ["oui", "embouchure"]:
				return "coin inconnu « %s » (oui, embouchure)" % val
			cur["corner"] = val == "oui"
			cur["mouth"] = val == "embouchure"
		"force", "endurance":
			var f := float(val.replace(",", ".")) if val.replace(",", ".").is_valid_float() else 0.0
			if f <= 0.0:
				return "%s illisible « %s » (un nombre : « 0,5 »)" % [key, val]
			cur["strength" if key == "force" else "endurance"] = f
		"change":
			var s := Vector2(_range(val, 10)) / 10.0
			if s.x <= 0.0:
				return "changement de côté illisible « %s » (en secondes : « 1-2,5 »)" % val
			cur["turns"] = s
		"notes":
			cur["notes"] = (str(cur["notes"]) + " " + val).strip_edges()
		_:
			return "champ inconnu « %s » (%s)" % [key, ", ".join(FIELDS)]
	return ""


static func _words(val: String) -> PackedStringArray:
	return val.replace(",", " ").split(" ", false)


static func _unknown(words: PackedStringArray, allowed: Array, what: String) -> String:
	for w in words:
		if not allowed.has(w):
			return "%s « %s » (%s)" % [what, w, ", ".join(allowed)]
	return ""


## « 0,1-0,6 » → les deux bornes × `scale` ; (0, 0) si c'est illisible.
static func _range(val: String, scale: int) -> Vector2i:
	var ab := val.replace(",", ".").split("-")
	if ab.size() != 2 or not ab[0].strip_edges().is_valid_float() or not ab[1].strip_edges().is_valid_float():
		return Vector2i.ZERO
	var v := Vector2i(roundi(float(ab[0]) * scale), roundi(float(ab[1]) * scale))
	return v if v.x <= v.y else Vector2i.ZERO


static func _finish(cur: Dictionary, out: Array, errs: PackedStringArray, file: String) -> void:
	if cur.is_empty():
		return
	var missing := REQUIRED.filter(func(k: String) -> bool: return not cur["_seen"].has(k))
	var fight := FIGHT.filter(func(k: String) -> bool: return cur["_seen"].has(k))
	if not fight.is_empty() and fight.size() < FIGHT.size():
		missing.append_array(FIGHT.filter(func(k: String) -> bool: return not fight.has(k)))
	if not missing.is_empty():
		errs.append("%s ligne %d : poisson « %s » sans %s" % [file, cur["line"], cur["id"], ", ".join(missing)])
	elif not cur["_bad"]:
		cur.erase("_seen")
		cur.erase("_bad")
		out.append(cur)
