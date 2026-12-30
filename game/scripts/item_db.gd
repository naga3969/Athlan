# version 0.6.0
class_name ItemDB
extends RefCounted
## Fiches d'objets (M3-1, D-045) : lecture de `game/objets/<catégorie>.txt`.
## Format complet : `game/objets/LISEZMOI.md`.
##
##   == pain_seigle               ouvre la fiche d'un objet (identifiant)
##   nom : Pain de seigle         champs : nom, poids (kg), valeur (pièces), types
##   Une miche dense et brune…    toute autre ligne : la description
##   # …                          commentaire
##
## Un objet est un Dictionary : {id, name, category, weight_g (grammes, entier),
## value (piastres, entier), tags (PackedStringArray), description, icon (chemin), file, line,
## slot (emplacement d'équipement, "" sinon), bag ({} sauf pour un sac : accept, capacity_g, num, den)}.
##
## M3-2 : `emplacement` (main, autre_main, tete, corps, pieds, sac) ; un sac porte en plus
## `accepte` (le type qu'il prend), `contenance` (kg) et `compte` (fraction du poids comptée : 1/2).
## M4-5a : `composants : maillilis 0,5 · alcyne 0,25` (concentrations du grand livre, en Ȼ) →
## `components` ({id du composant: centièmes de Ȼ}) ; la catégorie `preparations` (extrait, pâte…).
## M4-12a : `base : pate · durée 2 · force 0,8` (une base d'alchimie : ce qu'elle donne, et ce qu'elle
## fait à la durée et à la concentration) → `base` {type, duration_pct, force_pct} ({} sinon).

const FOLDER := "res://objets"
## Catégories, dans l'ordre des onglets de l'inventaire ; une par fichier.
const CATEGORIES := ["outils", "armes", "vetements", "nourriture", "ingredients", "preparations", "matieres", "objets", "quete"]
const CATEGORY_NAMES := {
	"outils": "Outils", "armes": "Armes", "vetements": "Vêtements", "nourriture": "Nourriture",
	"ingredients": "Ingrédients", "preparations": "Préparations", "matieres": "Matières", "objets": "Objets", "quete": "Quête",
}
const FIELDS := ["nom", "poids", "valeur", "types", "emplacement", "accepte", "contenance", "compte", "composants", "base"]
## Ce qu'une base peut donner (M4-12a).
const BASE_TYPES := ["pate", "potion", "huile"]
## Emplacements d'équipement (M3-2) ; « sac » = l'un des emplacements de sac de l'inventaire.
const SLOTS := ["main", "autre_main", "tete", "corps", "pieds", "sac"]
const SLOT_NAMES := {
	"main": "Main", "autre_main": "Autre main", "tete": "Tête", "corps": "Corps", "pieds": "Pieds",
	"sac": "Sac", "ceinture": "Ceinture", "bandouliere": "Bandoulière",
}

static var _items: Dictionary = {}
static var _errors: PackedStringArray = []
static var _loaded := false
## Les textures d'icônes sont gardées ici : une texture libérée s'affiche en blanc (JOURNAL M2-9).
static var _icons: Dictionary = {}
static var _id_re: RegEx
static var _field_re: RegEx
static var _weight_re: RegEx
static var _frac_re: RegEx


static func _regexes() -> void:
	if _id_re == null:
		_id_re = RegEx.create_from_string("^[a-z0-9_]+$")
		_field_re = RegEx.create_from_string("^([a-zàâçéèêëîïôûù]+)\\s*:\\s*(.*)$")
		_weight_re = RegEx.create_from_string("^(\\d+)(?:[.,](\\d{1,3}))?(?:\\s*kg)?$")
		_frac_re = RegEx.create_from_string("^(\\d+)\\s*/\\s*(\\d+)$")


## Lit tous les fichiers du dossier (une seule fois, sauf `force`).
static func load_all(force := false) -> void:
	if _loaded and not force:
		return
	_items = {}
	_errors = []
	_loaded = true
	var files := DirAccess.get_files_at(FOLDER)
	for f in files:
		if not f.ends_with(".txt"):
			continue
		var category := f.get_basename()
		var fa := FileAccess.open("%s/%s" % [FOLDER, f], FileAccess.READ)
		if fa == null:
			_errors.append("%s : illisible" % f)
			continue
		var res := parse(fa.get_as_text(), category, f)
		_errors.append_array(res["errors"])
		for it: Dictionary in res["items"]:
			if _items.has(it["id"]):
				var other: Dictionary = _items[it["id"]]
				_errors.append("%s ligne %d : objet « %s » déjà défini dans %s ligne %d" % [f, it["line"], it["id"], other["file"], other["line"]])
				continue
			_items[it["id"]] = it
			for c: String in it["components"]:
				if not AlchemyDB.has(c):
					_errors.append("%s ligne %d : composant inconnu « %s » (game/alchimie/composants.txt)" % [f, it["line"], c])


static func errors() -> PackedStringArray:
	load_all()
	return _errors


## `id` peut être une clé de pile à état (« muguet_fleur@55:f0 », M4-3, `ItemState`) : la fiche
## est celle de l'objet, sans l'état. De même pour `item`, `name_of` et `icon`.
static func has(id: String) -> bool:
	load_all()
	return _items.has(ItemState.base(id))


## Fiche d'un objet ({} s'il n'existe pas).
static func item(id: String) -> Dictionary:
	load_all()
	return _items.get(ItemState.base(id), {})


## Nom affiché d'un objet : son nom, ou, pour une plante cueillie qu'on ne connaît pas encore,
## « Fleur inconnue (clochettes blanches) » (M4-2, `Botany`). À préférer à `item(id)["name"]`
## partout où le joueur lit le nom.
static func name_of(id: String) -> String:
	if Botany.is_unknown_item(id):
		return Botany.unknown_name(id)
	return str(item(id).get("name", id))


## Identifiants, rangés par catégorie (ordre des onglets) puis par ordre du fichier.
static func ids() -> Array[String]:
	load_all()
	var list: Array[String] = []
	for id: String in _items:
		list.append(id)
	list.sort_custom(func(a: String, b: String) -> bool:
		var ia: Dictionary = _items[a]
		var ib: Dictionary = _items[b]
		var ca := CATEGORIES.find(ia["category"])
		var cb := CATEGORIES.find(ib["category"])
		return ca < cb if ca != cb else int(ia["line"]) < int(ib["line"]))
	return list


## Icône d'un objet (null si absente du manifeste).
static func icon(key: String) -> Texture2D:
	var id := ItemState.base(key)
	if _icons.has(id):
		return _icons[id]
	var path: String = AssetsDB.manifest().get("items", {}).get(id, "")
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var tex: Texture2D = load(path)
	_icons[id] = tex
	return tex


## Poids lisible : 500 → « 0,5 kg », 2000 → « 2 kg », 50 → « 0,05 kg ».
static func format_weight(grams: int) -> String:
	var kg := grams / 1000
	var rest := grams % 1000
	if rest == 0:
		return "%d kg" % kg
	var dec := ("%03d" % rest).rstrip("0")
	return "%d,%s kg" % [kg, dec]


## Lit le texte d'un fichier de la catégorie `category`. Rend {items: Array, errors: PackedStringArray}.
static func parse(text: String, category: String, file := "") -> Dictionary:
	_regexes()
	var where := file if not file.is_empty() else "%s.txt" % category
	var items: Array = []
	var errors: PackedStringArray = []
	if not CATEGORIES.has(category):
		errors.append("%s : catégorie inconnue « %s » (le nom du fichier doit être l'une de : %s)" % [where, category, ", ".join(CATEGORIES)])
		return {"items": items, "errors": errors}
	var cur: Dictionary = {}
	var seen := {}
	var n := 0
	for raw in text.split("\n"):
		n += 1
		var line := raw.strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		if line.begins_with("=="):
			if not cur.is_empty():
				_finish(cur, items, errors, where)
			var id := line.trim_prefix("==").strip_edges()
			cur = {"id": id, "category": category, "file": where, "line": n, "name": "", "weight_g": -1,
				"value": -1, "tags": PackedStringArray(), "description": "", "icon": "", "slot": "", "bag": {}, "components": {}, "base": {},
				"_fields": {}}
			if not _id_re.search(id):
				errors.append("%s ligne %d : identifiant invalide « %s » (minuscules sans accent, chiffres, _)" % [where, n, id])
				cur["_bad"] = true
			elif seen.has(id):
				errors.append("%s ligne %d : objet « %s » déjà défini ligne %d" % [where, n, id, seen[id]])
				cur["_bad"] = true
			seen[id] = n
			continue
		if cur.is_empty():
			errors.append("%s ligne %d : texte avant le premier « == identifiant »" % [where, n])
			continue
		var m := _field_re.search(line)
		if m != null and String(cur["description"]).is_empty():
			var key := m.get_string(1)
			var val := m.get_string(2).strip_edges()
			if not FIELDS.has(key):
				errors.append("%s ligne %d : champ inconnu « %s » (%s)" % [where, n, key, ", ".join(FIELDS)])
				continue
			if cur["_fields"].has(key):
				errors.append("%s ligne %d : champ « %s » déjà donné" % [where, n, key])
				continue
			cur["_fields"][key] = n
			match key:
				"nom":
					if val.is_empty():
						errors.append("%s ligne %d : nom vide" % [where, n])
					cur["name"] = val
				"poids":
					var wm := _weight_re.search(val)
					if wm == null:
						errors.append("%s ligne %d : poids illisible « %s » (en kg : 2, 0,5 ou 0,05)" % [where, n, val])
					else:
						var dec := wm.get_string(2).rpad(3, "0") if not wm.get_string(2).is_empty() else "000"
						cur["weight_g"] = int(wm.get_string(1)) * 1000 + int(dec)
				"valeur":
					var v := Money.parse(val)
					if v < 0:
						errors.append("%s ligne %d : valeur illisible « %s » (ex. « 5 piastres », « 1 liard 4 deniers », « aucune »)" % [where, n, val])
					cur["value"] = v
				"types":
					for t in val.replace(",", " ").split(" ", false):
						if not _id_re.search(t):
							errors.append("%s ligne %d : type invalide « %s » (minuscules sans accent)" % [where, n, t])
						else:
							cur["tags"].append(t)
				"emplacement":
					if not SLOTS.has(val):
						errors.append("%s ligne %d : emplacement inconnu « %s » (%s)" % [where, n, val, ", ".join(SLOTS)])
						cur["_bad"] = true
					cur["slot"] = val
				"accepte":
					if not _id_re.search(val):
						errors.append("%s ligne %d : type accepté invalide « %s » (un seul type, minuscules sans accent)" % [where, n, val])
						cur["_bad"] = true
					cur["bag"]["accept"] = val
				"contenance":
					var cm := _weight_re.search(val)
					if cm == null:
						errors.append("%s ligne %d : contenance illisible « %s » (en kg : 4 ou 2,5)" % [where, n, val])
						cur["_bad"] = true
					else:
						var cdec := cm.get_string(2).rpad(3, "0") if not cm.get_string(2).is_empty() else "000"
						cur["bag"]["capacity_g"] = int(cm.get_string(1)) * 1000 + int(cdec)
				"composants":
					for part in val.replace(";", "·").split("·", false):
						var bits := part.strip_edges().split(" ", false)
						var hu := AlchemyDB.parse_hundredths(bits[1]) if bits.size() == 2 else -1
						if hu <= 0 or not _id_re.search(bits[0]):
							errors.append("%s ligne %d : composant illisible « %s » (« varbulle 1 · phillipenne 0,25 »)" % [where, n, part.strip_edges()])
							cur["_bad"] = true
						else:
							cur["components"][bits[0]] = hu
				"base":
					var bb := val.split("·", false)
					var dur := AlchemyDB.parse_hundredths(bb[1].strip_edges().trim_prefix("durée ")) if bb.size() == 3 else -1
					var force := AlchemyDB.parse_hundredths(bb[2].strip_edges().trim_prefix("force ")) if bb.size() == 3 else -1
					if dur <= 0 or force <= 0 or not BASE_TYPES.has(bb[0].strip_edges()):
						errors.append("%s ligne %d : base illisible « %s » (« pate · durée 2 · force 0,8 »)" % [where, n, val])
						cur["_bad"] = true
					else:
						cur["base"] = {"type": bb[0].strip_edges(), "duration_pct": dur, "force_pct": force}
				"compte":
					var fm := _frac_re.search(val)
					if fm == null or int(fm.get_string(2)) == 0 or int(fm.get_string(1)) > int(fm.get_string(2)):
						errors.append("%s ligne %d : « compte » illisible « %s » (une fraction : 1/2, 1/3)" % [where, n, val])
						cur["_bad"] = true
					else:
						cur["bag"]["num"] = int(fm.get_string(1))
						cur["bag"]["den"] = int(fm.get_string(2))
			continue
		var d: String = cur["description"]
		cur["description"] = line if d.is_empty() else d + " " + line
	if not cur.is_empty():
		_finish(cur, items, errors, where)
	return {"items": items, "errors": errors}


static func _finish(cur: Dictionary, items: Array, errors: PackedStringArray, where: String) -> void:
	var missing: PackedStringArray = []
	for key in ["nom", "poids", "valeur"]:
		if not cur["_fields"].has(key):
			missing.append(key)
	if String(cur["description"]).is_empty():
		missing.append("description")
	if not missing.is_empty():
		errors.append("%s ligne %d : objet « %s » sans %s" % [where, cur["line"], cur["id"], ", ".join(missing)])
		return
	var bag_fields := ["accepte", "contenance", "compte"].filter(func(k: String) -> bool: return cur["_fields"].has(k))
	if cur["slot"] == "sac" and bag_fields.size() < 3:
		errors.append("%s ligne %d : le sac « %s » demande accepte, contenance et compte" % [where, cur["line"], cur["id"]])
		return
	if cur["slot"] != "sac" and not bag_fields.is_empty():
		errors.append("%s ligne %d : « %s » n'est pas un sac (emplacement : sac) mais a %s" % [where, cur["line"], cur["id"], ", ".join(bag_fields)])
		return
	if cur.has("_bad") or int(cur["weight_g"]) < 0 or int(cur["value"]) < 0 or String(cur["name"]).is_empty():
		return
	cur.erase("_fields")
	cur["icon"] = "res://assets/items/%s.png" % cur["id"]
	items.append(cur)
