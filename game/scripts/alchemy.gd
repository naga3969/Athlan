# version 0.4.0
class_name Alchemy
extends RefCounted
## Composants et préparations (M4-5a, `docs/mecaniques/alchimiste.md` § 1 et § 4, D-066).
##
## - Une **partie cueillie** contient les composants de sa fiche d'objet (`composants :`, le grand
##   livre), à une concentration multipliée par la **qualité** de la cueillette : ×0,5 à qualité 0,
##   ×1,5 à qualité 100 (`botanique.md` § 4). Un objet sans qualité garde la concentration écrite.
## - Une **préparation** (pâte, teinture, extrait : `game/objets/preparations.txt`) est un objet à
##   état : sa clé de pile porte ses composants en **dixièmes de Ȼ**, du plus concentré au moins
##   concentré (« pate#varbulle=10+phillipenne=3 » : Varbulle Ȼ 1, Phillipenne Ȼ 0,3). Deux
##   préparations identiques ont la même clé, donc s'empilent ; une pile = des doses.
## - Le **savoir** : les composants connus, une fois pour toutes et partout (fiche § 4). Au départ,
##   aucun : le héros est un pur débutant (Antoine, Q41) ; travailler les ingrédients (gestes,
##   M4-5b), l'analyse (M4-5d), un livre ou un maître les feront connaître (`learn`).
##   Dans le sac, un composant connu s'écrit en clair, les autres en « ? ».
## - **À peu près, puis exact** (M4-11a, Q51) : la concentration ne se lit en chiffres (« Varbulle
##   Ȼ 0,9 ») que si l'analyse l'a mesurée dans cette partie de cette plante ; sinon, « Varbulle,
##   beaucoup ». Une préparation suit les plantes dont elle vient (`precision`).
## - Les **effets ressentis** (M4-5c) : pour chaque composant, le plus haut seuil dont on a senti
##   l'effet en usant d'une préparation (`Body`) ; le grimoire (M4-5e) les lit, seuil par seuil.
## - Le **grimoire** (M4-5e, fiche § 4, D-077) : chaque préparation faite garde sa **recette**, l'arbre
##   des gestes qui l'ont donnée depuis les plantes cueillies (`origin`) ; une préparation dont on a
##   usé et dont on a **senti un effet** est une préparation **réussie** : sa recette s'écrit au
##   grimoire (`recipes`), et la table d'alchimiste sait la refaire (`AlchemyKit.redo`) *(proposé)*.
##   Une recette est un Dictionary : {i: objet} pour une plante cueillie ; {g: geste, a: recette,
##   b: recette (mélanger), o: 0 ou 1 (décanter : l'extrait ou le reste)} pour un geste.
## Comme Botany, cet état vit hors de la scène et la sauvegarde l'écrit.

const PREP_SEP := "#"
const PREP_CATEGORY := "preparations"
## Multiplicateur de concentration, en pour cent, à qualité 0 (×0,5) ; il monte d'un point par
## point de qualité, jusqu'à ×1,5 à qualité 100.
const QUALITY_FACTOR_MIN_PCT := 50

## Composant → comment on l'a connu ("analyse", "livre", "maitre", "essai").
static var _known: Dictionary = {}
## Composant → indice du plus haut seuil dont on a ressenti l'effet (M4-5c).
static var _seen: Dictionary = {}
## Composant → seuils dont on a ressenti l'effet (indices), pour le grimoire (M4-5e).
static var _felt: Dictionary = {}
## Clé de préparation → recette qui l'a faite (la dernière) ; on n'en garde que MAX_ORIGINS.
static var _origins: Dictionary = {}
## Préparations réussies : [{node, key, felt: [textes]}], dans l'ordre où on les a réussies.
static var _recipes: Array = []
const MAX_ORIGINS := 64
## Augmente à chaque composant appris : les écrans peuvent s'en servir pour se relire.
static var version := 0


static func reset() -> void:
	_known.clear()
	_seen.clear()
	_felt.clear()
	_origins.clear()
	_recipes.clear()
	version += 1


static func is_known(comp: String) -> bool:
	return _known.has(comp)


## Composants connus, dans l'ordre du fichier des composants.
static func known() -> Array:
	return AlchemyDB.ids().filter(func(c: String) -> bool: return _known.has(c))


## Apprend le composant `comp`. Rend vrai si on ne le connaissait pas.
static func learn(comp: String, how := "analyse") -> bool:
	if _known.has(comp) or not AlchemyDB.has(comp):
		return false
	_known[comp] = how
	version += 1
	Facts.remember("composant:" + comp)  # les dialogues et les quêtes peuvent le lire
	return true


## Comment on a connu `comp` : "analyse", "geste", "maitre", "livre", "essai" ; "" s'il est inconnu.
static func how_known(comp: String) -> String:
	return str(_known.get(comp, ""))


## Note qu'on a ressenti l'effet du seuil `lvl` de `comp`. Rend vrai si ce seuil est nouveau.
static func see_effect(comp: String, lvl: int) -> bool:
	if not AlchemyDB.has(comp) or lvl < 0 or felt_levels(comp).has(lvl):
		return false
	_seen[comp] = maxi(lvl, int(_seen.get(comp, -1)))
	var f: Array = _felt.get(comp, [])
	f.append(lvl)
	f.sort()
	_felt[comp] = f
	version += 1
	return true


## Seuils de `comp` dont on a ressenti l'effet (indices, du plus bas au plus haut).
static func felt_levels(comp: String) -> Array:
	return (_felt.get(comp, []) as Array).duplicate()


# --- Recettes (M4-5e) ------------------------------------------------------------------------

## Note que la préparation `key` vient de la recette `node`.
static func note_origin(key: String, node: Dictionary) -> void:
	if key.is_empty() or node.is_empty():
		return
	_origins.erase(key)  # la plus récente passe à la fin
	_origins[key] = clean_node(node)
	while _origins.size() > MAX_ORIGINS:
		_origins.erase(_origins.keys()[0])


## Une recette remise au propre (types fixes : relue d'une sauvegarde, 0 redevient un entier), ou
## {} si elle est mal faite.
static func clean_node(node) -> Dictionary:
	if not node is Dictionary:
		return {}
	if node.has("i"):
		return {"i": str(node["i"])} if ItemDB.has(str(node["i"])) else {}
	var g := str(node.get("g", ""))
	if not AlchemyKit.NAMES.has(g) or g == AlchemyKit.ANALYZE:
		return {}
	var a := clean_node(node.get("a", null))
	if a.is_empty():
		return {}
	var out := {"g": g, "a": a}
	if node.has("b"):
		var b := clean_node(node["b"])
		if b.is_empty():
			return {}
		out["b"] = b
	if int(node.get("o", 0)) != 0:
		out["o"] = int(node["o"])
	return out


## Recette d'une clé : {i: objet} pour une plante cueillie, la recette notée pour une préparation,
## {} si on ne sait pas d'où elle vient (achetée, donnée, d'une ancienne sauvegarde).
static func origin(key: String) -> Dictionary:
	if is_prep(key):
		return (_origins.get(key, {}) as Dictionary).duplicate(true)
	if ItemDB.has(key) and not (ItemDB.item(key).get("components", {}) as Dictionary).is_empty():
		return {"i": ItemState.base(key)}
	return {}


## La préparation `key` a fait son effet (`felt` : ce qu'on a senti) : sa recette s'écrit au
## grimoire, si on la connaît. Une recette déjà écrite garde sa place et prend la dernière
## préparation et ce qu'on vient de sentir. Rend vrai si la recette est nouvelle.
static func note_success(key: String, felt: Array) -> bool:
	var node := origin(key)
	if node.is_empty() or node.has("i"):
		return false
	node = clean_node(node)
	if node.is_empty():
		return false
	var sig := JSON.stringify(node)
	for r: Dictionary in _recipes:
		if JSON.stringify(r["node"]) == sig:
			r["key"] = key
			r["felt"] = felt.duplicate()
			version += 1
			return false
	_recipes.append({"node": node, "key": key, "felt": felt.duplicate()})
	version += 1
	return true


## Préparations réussies : [{node, key, felt}].
static func recipes() -> Array:
	return _recipes.duplicate(true)


## Type de ce que donne une recette : « pate », « teinture », « extrait » (ou l'objet d'une plante).
static func node_type(node: Dictionary) -> String:
	if node.has("i"):
		return str(node["i"])
	match str(node.get("g", "")):
		AlchemyKit.POUND:
			return "pate"
		AlchemyKit.MACERATE:
			return "teinture"
		AlchemyKit.DECANT:
			return "extrait" if int(node.get("o", 0)) == 0 else "teinture"
		AlchemyKit.DISTILL:
			return "extrait"
		AlchemyKit.MIX:
			return AlchemyKit.mix_type(node_type(node.get("a", {})), node_type(node.get("b", {})))
	return node_type(node.get("a", {}))


## Plantes d'une recette (objets, sans doublon, dans l'ordre où elles entrent).
static func node_leaves(node: Dictionary) -> Array:
	var out: Array = []
	if node.has("i"):
		out.append(str(node["i"]))
		return out
	for side in ["a", "b"]:
		if node.has(side):
			for l in node_leaves(node[side]):
				if not out.has(l):
					out.append(l)
	return out


## Nom d'une recette : « Pâte · racine de belladone », « Teinture · fleur de muguet, racine d'arnica ».
static func recipe_name(node: Dictionary) -> String:
	var names: PackedStringArray = []
	for l: String in node_leaves(node):
		names.append(ItemDB.name_of(l).to_lower())
	return "%s · %s" % [ItemDB.name_of(node_type(node)), ", ".join(names)]


## Les gestes d'une recette, dans l'ordre où on les fait, à la première personne :
## « Je pile : racine de belladone. », « Je réduis la teinture. »
static func recipe_steps(node: Dictionary) -> PackedStringArray:
	var out: PackedStringArray = []
	_steps(node, out)
	return out


const STEP_VERBS := {"piler": "Je pile", "macerer": "Je fais macérer", "decanter": "Je décante",
	"melanger": "Je mélange", "diluer": "Je dilue", "reduire": "Je réduis", "distiller": "Je distille"}


static func _steps(node: Dictionary, out: PackedStringArray) -> void:
	if node.has("i"):
		return
	for side in ["a", "b"]:
		if node.has(side):
			_steps(node[side], out)
	var g := str(node.get("g", ""))
	var what := _input_label(node.get("a", {}))
	if node.has("b"):
		what += " et " + _input_label(node["b"])
	# une plante cueillie s'écrit comme dans le sac, après deux points (« Je pile : racine de belladone »)
	var sep := " : " if (node.get("a", {}) as Dictionary).has("i") else " "
	var line := "%s%s%s" % [STEP_VERBS.get(g, g), sep, what]
	if g == AlchemyKit.DECANT:
		line += " (j'en garde %s)" % ("l'extrait" if int(node.get("o", 0)) == 0 else "le reste")
	out.append(line + ".")


static func _input_label(node: Dictionary) -> String:
	if node.has("i"):
		return ItemDB.name_of(str(node["i"])).to_lower()
	var t := node_type(node)
	return ("la " if t != "extrait" else "l'") + ItemDB.name_of(t).to_lower()


## Plus haut seuil ressenti de `comp`, ou -1.
static func seen_level(comp: String) -> int:
	return int(_seen.get(comp, -1))


## Multiplicateur de concentration d'une qualité de 0 à 100, en pour cent (50 à 150).
static func quality_factor_pct(quality: int) -> int:
	return QUALITY_FACTOR_MIN_PCT + clampi(quality, 0, 100)


## La clé `key` est-elle une préparation (pâte, teinture, extrait) ?
static func is_prep(key: String) -> bool:
	return str(ItemDB.item(key).get("category", "")) == PREP_CATEGORY


## Clé de pile d'une préparation de type `type` (« pate ») qui porte `comps` ({composant: dixièmes}).
## Les composants à 0 disparaissent ; l'ordre est fixe, pour que deux préparations égales s'empilent.
static func make_prep(type: String, comps: Dictionary) -> String:
	var parts: PackedStringArray = []
	for c: String in sorted_ids(comps):
		parts.append("%s=%d" % [c, int(comps[c])])
	if parts.is_empty():
		return ItemState.base(type)
	return ItemState.base(type) + PREP_SEP + "+".join(parts)


## Composants d'une clé, en dixièmes de Ȼ : ceux d'une préparation, ou ceux d'une partie cueillie
## (fiche d'objet × qualité, arrondis au dixième). {} pour un objet qui n'en a pas.
static func components_of(key: String) -> Dictionary:
	var out := {}
	var i := key.find(PREP_SEP)
	if i >= 0 and is_prep(key):
		for part in key.substr(i + 1).split("+", false):
			var kv := part.split("=")
			if kv.size() == 2 and kv[1].is_valid_int() and int(kv[1]) > 0:
				out[kv[0]] = int(kv[1])
		return out
	var raw: Dictionary = ItemDB.item(key).get("components", {})
	if raw.is_empty():
		return out
	var s := ItemState.parse(ItemState.normalize(key))
	var pct := quality_factor_pct(int(s["quality"])) if str(s["fresh"]) != "" else 100
	for c: String in raw:
		var t := (int(raw[c]) * pct + 500) / 1000  # centièmes × pour cent → dixièmes, arrondi
		if t > 0:
			out[c] = t
	return out


## Identifiants de `comps`, du plus concentré au moins concentré (puis par identifiant).
static func sorted_ids(comps: Dictionary) -> Array:
	var ids := comps.keys().filter(func(c) -> bool: return int(comps[c]) > 0)
	ids.sort_custom(func(a: String, b: String) -> bool:
		if int(comps[a]) != int(comps[b]):
			return int(comps[a]) > int(comps[b])
		return a < b)
	return ids


## Une concentration en dixièmes, comme on l'écrit : 10 → « 1 », 12 → « 1,2 », 3 → « 0,3 ».
static func format_tenths(t: int) -> String:
	if t % 10 == 0:
		return str(t / 10)
	return "%d,%d" % [t / 10, t % 10]


## Une concentration en mots, quand on ne l'a pas mesurée *(proposé)* : « une trace », « un peu »,
## « pas mal », « beaucoup », « énormément ». `t` en dixièmes de Ȼ.
static func about(t: int) -> String:
	if t <= 2:
		return "une trace"
	if t <= 4:
		return "un peu"
	if t <= 8:
		return "pas mal"
	return "beaucoup" if t < 20 else "énormément"


## Ce qu'on sait de la concentration de `comp` dans `key` : 0 (rien), `Books.ABOUT` ou `Books.EXACT`.
## `node` : la recette de ce qu'on s'apprête à faire (aperçu d'un geste). Une préparation dont on
## ignore la recette (achetée, trouvée) ne se connaît qu'à peu près *(proposé)*.
static func precision(key: String, comp: String, node := {}) -> int:
	if not is_known(comp):
		return 0
	if not is_prep(key):
		var line := FloraBook.component_line(key, comp)
		return Books.state_of(line) if not line.is_empty() else Books.ABOUT
	var state := Books.EXACT
	var found := false
	for item: String in node_leaves(node if not node.is_empty() else origin(key)):
		if FloraBook.raw_components(item).has(comp):
			found = true
			state = mini(state, Books.state_of(FloraBook.component_line(item, comp)))
	if not found:
		return Books.ABOUT
	return state if not node.is_empty() else maxi(state, Books.ABOUT)


## « Varbulle Ȼ 1 · Meloune, un peu · ? » : ce que contient `key`, selon ce qu'on en sait.
static func describe(key: String, node := {}) -> String:
	var comps := components_of(key)
	var parts: PackedStringArray = []
	for c: String in sorted_ids(comps):
		match precision(key, c, node):
			Books.EXACT:
				parts.append("%s Ȼ %s" % [AlchemyDB.name_of(c), format_tenths(int(comps[c]))])
			Books.ABOUT:
				parts.append("%s, %s" % [AlchemyDB.name_of(c), about(int(comps[c]))])
			_:
				parts.append("?")
	return " · ".join(parts)


## Mot court de la liste du sac pour une préparation : ses composants (« Varbulle Ȼ 1 · ? »),
## « vide » si elle n'en a pas ; "" pour un autre objet.
static func short_label(key: String) -> String:
	if not is_prep(key):
		return ""
	var comps := components_of(key)
	return "vide" if comps.is_empty() else describe(key)


## Ligne de détail : « Composants : Varbulle Ȼ 1 · ? ». Rien pour une plante qu'on n'a pas encore
## reconnue (on connaît la plante avant ses composants, Q31 a) ni pour un objet sans composant.
static func detail_lines(key: String) -> PackedStringArray:
	var out: PackedStringArray = []
	if Botany.is_unknown_item(key):
		return out
	var comps := components_of(key)
	if comps.is_empty():
		if is_prep(key):
			out.append("Composants : aucun")
		return out
	out.append("Composants : " + describe(key))
	return out


static func to_dict() -> Dictionary:
	return {"known": _known.duplicate(), "seen": _seen.duplicate(), "felt": _felt.duplicate(true),
		"origins": _origins.duplicate(true), "recipes": _recipes.duplicate(true)}


## Relit l'état écrit par `to_dict()`. Une sauvegarde plus ancienne (sans alchimie) : on ne connaît
## aucun composant. Ce qui est mal écrit ou n'existe plus est laissé de côté.
static func from_dict(d) -> void:
	reset()
	if not d is Dictionary:
		return
	var sn = d.get("seen", {})
	if sn is Dictionary:
		for c in sn:
			if AlchemyDB.has(str(c)):
				_seen[str(c)] = int(sn[c])
	var fl = d.get("felt", null)
	if fl is Dictionary:
		for c in fl:
			if AlchemyDB.has(str(c)) and fl[c] is Array:
				var lv: Array = []
				for x in fl[c]:
					lv.append(int(x))
				lv.sort()
				_felt[str(c)] = lv
	else:  # sauvegarde d'avant le grimoire : on n'avait gardé que le plus haut seuil
		for c: String in _seen:
			_felt[c] = [_seen[c]]
	var og = d.get("origins", {})
	if og is Dictionary:
		for k in og:
			var n := clean_node(og[k])
			if not n.is_empty() and ItemDB.has(str(k)):
				_origins[str(k)] = n
	var rc = d.get("recipes", [])
	if rc is Array:
		for r in rc:
			if not r is Dictionary:
				continue
			var n := clean_node(r.get("node", null))
			if n.is_empty() or n.has("i"):
				continue
			var felt: Array = []
			if r.get("felt", []) is Array:
				for t in r["felt"]:
					felt.append(str(t))
			_recipes.append({"node": n, "key": str(r.get("key", "")), "felt": felt})
	var k = d.get("known", {})
	if k is Dictionary:
		for c in k:
			if AlchemyDB.has(str(c)):
				_known[str(c)] = str(k[c])
