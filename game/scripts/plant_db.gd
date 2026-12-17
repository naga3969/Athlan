# version 0.4.0
class_name PlantDB
extends RefCounted
## Les espèces de plantes qu'on cueille (M4-1, `docs/mecaniques/botanique.md`), lues dans
## `res://plantes/*.txt` (format : `game/plantes/LISEZMOI.md`). Une espèce a un nom, un dessin au
## sol (prop du manifeste, avec son état « cueillie »), une ou plusieurs **parties** dont chacune
## donne un objet (`game/objets/`), et peut-être un danger.
##
## Les règles communes à toutes les espèces (fiche § 1 et § 2) sont ici : jours de repousse de
## chaque partie, outil qu'il faut pour la cueillir.
##
## M4-2 (fiche § 3) : une espèce a aussi un **aspect** (ce qu'on voit d'elle tant qu'on ne la
## connaît pas : « clochettes blanches »), une **difficulté** à l'identifier (0 à 9), un **milieu**
## et une page d'**herbier** à la première personne. Chaque objet cueilli appartient à une seule
## espèce (`species_of_item`) : c'est ce qui permet de l'appeler « Fleur inconnue (…) ».
##
## M4-4 (fiche § 1 et § 4) : une espèce **rare** porte `rare : N`, la difficulté à la repérer
## (0 à 9) ; elle n'a pas d'invite tant que le héros ne l'a pas repérée (`Plant`, `Botany`).

const FOLDER := "res://plantes"
## Parties connues, dans l'ordre où le choix les propose, et leur nom dans les phrases.
const PARTS := ["fleur", "feuille", "fruit", "tige", "racine", "tout"]
const PART_LABELS := {"fleur": "Fleurs", "feuille": "Feuilles", "fruit": "Fruits", "tige": "Tiges",
	"racine": "Racine", "tout": "Tout le champignon"}
## Repousse, en jours de jeu (fiche § 1, chiffres proposés ; Q31 b : la racine repousse aussi).
const REGROW_DAYS := {"fleur": 3, "feuille": 3, "tige": 3, "fruit": 5, "racine": 10, "tout": 3}
## Outil sans lequel une partie ne se cueille pas (fiche § 2) ; les autres se cueillent à la main.
## (La sève, au couteau et dans une fiole, viendra avec la première plante à sève.)
const REQUIRED_TOOL := {"tige": ["faucille", "couteau"], "racine": ["houlette"]}
const FIELDS := ["nom", "dessin", "danger", "aspect", "difficulte", "milieu", "herbier", "rare"]
## Nom d'un exemplaire cueilli d'une espèce qu'on ne connaît pas, selon la partie (fiche § 3).
const UNKNOWN_NAMES := {"fleur": "Fleur inconnue", "feuille": "Feuille inconnue", "fruit": "Fruit inconnu",
	"tige": "Tige inconnue", "racine": "Racine inconnue", "tout": "Champignon inconnu"}
## Qualité de la cueillette (M4-3, fiche § 4 *(proposé)*) : Botanique (30 en attendant C-1) +
## Dextérité (0) + outil + un jet de 1 à 40, arrondie au palier. Une fleur ou une feuille cueillie
## à la main, sans faucille ni couteau, perd 20 points.
const DEXTERITY := 0
const HARVEST_ROLL := 40
const BY_HAND_LOSS := 20
## Parties qu'un outil coupe mieux que la main (fiche § 2).
const BETTER_WITH_TOOL := {"fleur": ["faucille", "couteau"], "feuille": ["faucille", "couteau"]}
## Jet imposé (tests, captures) ; 0 = jet au hasard.
static var forced_roll := 0
## Difficulté d'identification quand la fiche n'en donne pas.
const DEFAULT_DIFFICULTY := 2

static var _species: Dictionary = {}
static var _errors: PackedStringArray = []
static var _loaded := false
## Objet cueilli → {species, part}.
static var _by_item: Dictionary = {}


static func load_all(force := false) -> void:
	if _loaded and not force:
		return
	_species = {}
	_errors = []
	_by_item = {}
	_loaded = true
	for f in DirAccess.get_files_at(FOLDER):
		if not f.ends_with(".txt"):
			continue
		var fa := FileAccess.open("%s/%s" % [FOLDER, f], FileAccess.READ)
		if fa == null:
			_errors.append("%s : illisible" % f)
			continue
		var res := parse(fa.get_as_text(), f)
		_errors.append_array(res["errors"])
		for sp: Dictionary in res["species"]:
			if _species.has(sp["id"]):
				_errors.append("%s ligne %d : espèce « %s » déjà définie dans %s" % [f, sp["line"], sp["id"], _species[sp["id"]]["file"]])
				continue
			_species[sp["id"]] = sp
			for p: Dictionary in sp["parts"]:
				if _by_item.has(p["item"]):
					_errors.append("%s ligne %d : l'objet « %s » est déjà une partie de « %s »" % [f, sp["line"], p["item"], _by_item[p["item"]]["species"]])
				else:
					_by_item[p["item"]] = {"species": sp["id"], "part": p["part"]}


static func errors() -> PackedStringArray:
	load_all()
	return _errors


static func has(id: String) -> bool:
	load_all()
	return _species.has(id)


## {id, name, drawing, parts: [{part, item}], danger, aspect, difficulty, habitat, herbarium,
## rare (−1 : commune), file, line} ; vide si inconnue.
static func species(id: String) -> Dictionary:
	load_all()
	return _species.get(id, {})


## Vrai si l'espèce `id` est rare : il faut la repérer avant de pouvoir la cueillir (M4-4).
static func is_rare(id: String) -> bool:
	return int(species(id).get("rare", -1)) >= 0


static func ids() -> Array:
	load_all()
	return _species.keys()


## L'espèce et la partie dont vient l'objet `item_id` ({species, part}), ou {} s'il n'est pas cueilli.
static func species_of_item(item_id: String) -> Dictionary:
	load_all()
	return _by_item.get(ItemState.base(item_id), {})


## Lit un fichier d'espèces. Rend {species: Array, errors: PackedStringArray}.
static func parse(text: String, file := "plantes.txt") -> Dictionary:
	var out: Array = []
	var errors: PackedStringArray = []
	var id_re := RegEx.create_from_string("^[a-z0-9_]+$")
	var field_re := RegEx.create_from_string("^([a-zàâçéèêëîïôûù]+)\\s*:\\s*(.*)$")
	var cur: Dictionary = {}
	var n := 0
	for raw in text.split("\n"):
		n += 1
		var line := raw.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		if line.begins_with("=="):
			_finish(cur, out, errors, file)
			var id := line.trim_prefix("==").strip_edges()
			cur = {"id": id, "name": "", "drawing": "", "parts": [], "danger": "", "aspect": "",
				"difficulty": DEFAULT_DIFFICULTY, "habitat": "", "herbarium": "", "rare": -1, "file": file, "line": n}
			if not id_re.search(id):
				errors.append("%s ligne %d : identifiant invalide « %s » (minuscules sans accent, chiffres, _)" % [file, n, id])
				cur["_bad"] = true
			continue
		if cur.is_empty():
			errors.append("%s ligne %d : texte avant le premier « == espèce »" % [file, n])
			continue
		var m := field_re.search(line)
		if m == null:
			errors.append("%s ligne %d : ligne illisible (écrire « champ : valeur »)" % [file, n])
			continue
		var key := m.get_string(1)
		var val := m.get_string(2).strip_edges()
		if key in PARTS:
			if not ItemDB.has(val):
				errors.append("%s ligne %d : objet inconnu « %s » (game/objets/)" % [file, n, val])
			elif _has_part(cur, key):
				errors.append("%s ligne %d : partie « %s » déjà donnée" % [file, n, key])
			else:
				cur["parts"].append({"part": key, "item": val})
		elif key == "nom":
			cur["name"] = val
		elif key == "dessin":
			if AssetsDB.prop(val).is_empty() or not AssetsDB.prop(val).has("open_texture"):
				errors.append("%s ligne %d : dessin inconnu « %s » (il faut un prop « plant_… » sur pied et cueilli)" % [file, n, val])
			cur["drawing"] = val
		elif key == "danger":
			cur["danger"] = val
		elif key == "aspect":
			cur["aspect"] = val
		elif key == "difficulte":
			if not val.is_valid_int() or int(val) < 0 or int(val) > 9:
				errors.append("%s ligne %d : difficulté « %s » (un nombre de 0 à 9)" % [file, n, val])
			else:
				cur["difficulty"] = int(val)
		elif key == "rare":
			if not val.is_valid_int() or int(val) < 0 or int(val) > 9:
				errors.append("%s ligne %d : rareté « %s » (difficulté à la repérer, un nombre de 0 à 9)" % [file, n, val])
			else:
				cur["rare"] = int(val)
		elif key == "milieu":
			cur["habitat"] = val
		elif key == "herbier":
			cur["herbarium"] = (str(cur["herbarium"]) + " " + val).strip_edges()
		else:
			errors.append("%s ligne %d : champ inconnu « %s » (%s, ou une partie : %s)" % [file, n, key, ", ".join(FIELDS), ", ".join(PARTS)])
	_finish(cur, out, errors, file)
	return {"species": out, "errors": errors}


static func _has_part(sp: Dictionary, part: String) -> bool:
	for p: Dictionary in sp["parts"]:
		if p["part"] == part:
			return true
	return false


static func _finish(cur: Dictionary, out: Array, errors: PackedStringArray, file: String) -> void:
	if cur.is_empty() or cur.get("_bad", false):
		return
	var ok := true
	if String(cur["name"]).is_empty():
		errors.append("%s ligne %d : espèce « %s » sans nom" % [file, cur["line"], cur["id"]])
		ok = false
	if String(cur["drawing"]).is_empty():
		errors.append("%s ligne %d : espèce « %s » sans dessin" % [file, cur["line"], cur["id"]])
		ok = false
	if String(cur["aspect"]).is_empty():
		errors.append("%s ligne %d : espèce « %s » sans aspect (ce qu'on voit d'elle quand on ne la connaît pas)" % [file, cur["line"], cur["id"]])
		ok = false
	if (cur["parts"] as Array).is_empty():
		errors.append("%s ligne %d : espèce « %s » sans partie à cueillir" % [file, cur["line"], cur["id"]])
		ok = false
	if ok:
		out.append(cur)


## Outil qui manque pour cueillir `part` (son nom d'objet), ou "" si l'on peut.
static func missing_tool(part: String, inv: Inventory) -> String:
	var tools: Array = REQUIRED_TOOL.get(part, [])
	if tools.is_empty():
		return ""
	for t: String in tools:
		if inv.has(t):
			return ""
	return tools[0]


## Points de l'outil pour cueillir `part` : −20 pour une fleur ou une feuille prise à la main,
## 0 sinon (M4-3, fiche § 2).
static func tool_bonus(part: String, inv: Inventory) -> int:
	var tools: Array = BETTER_WITH_TOOL.get(part, [])
	if tools.is_empty():
		return 0
	for t: String in tools:
		if inv.has(t):
			return 0
	return -BY_HAND_LOSS


## Qualité d'une cueillette de `part` (1 à 100, arrondie au palier, `ItemState.snap`).
static func harvest_quality(part: String, inv: Inventory) -> int:
	var roll := forced_roll if forced_roll >= 1 else randi_range(1, HARVEST_ROLL)
	return ItemState.snap(clampi(Botany.SKILL + DEXTERITY + tool_bonus(part, inv) + roll, 1, 100))
