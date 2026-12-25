# version 0.2.0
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
## - Les **effets ressentis** (M4-5c) : pour chaque composant, le plus haut seuil dont on a senti
##   l'effet en usant d'une préparation (`Body`) ; le grimoire (M4-5e) les lira.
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
## Augmente à chaque composant appris : les écrans peuvent s'en servir pour se relire.
static var version := 0


static func reset() -> void:
	_known.clear()
	_seen.clear()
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


## Note qu'on a ressenti l'effet du seuil `lvl` de `comp`. Rend vrai si c'est nouveau.
static func see_effect(comp: String, lvl: int) -> bool:
	if not AlchemyDB.has(comp) or lvl < 0 or int(_seen.get(comp, -1)) >= lvl:
		return false
	_seen[comp] = lvl
	version += 1
	return true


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


## « Varbulle Ȼ 1 · ? » : les composants connus en clair avec leur concentration, les autres en « ? ».
static func describe(comps: Dictionary) -> String:
	var parts: PackedStringArray = []
	for c: String in sorted_ids(comps):
		if is_known(c):
			parts.append("%s Ȼ %s" % [AlchemyDB.name_of(c), format_tenths(int(comps[c]))])
		else:
			parts.append("?")
	return " · ".join(parts)


## Mot court de la liste du sac pour une préparation : ses composants (« Varbulle Ȼ 1 · ? »),
## « vide » si elle n'en a pas ; "" pour un autre objet.
static func short_label(key: String) -> String:
	if not is_prep(key):
		return ""
	var comps := components_of(key)
	return "vide" if comps.is_empty() else describe(comps)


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
	out.append("Composants : " + describe(comps))
	return out


static func to_dict() -> Dictionary:
	return {"known": _known.duplicate(), "seen": _seen.duplicate()}


## Relit l'état écrit par `to_dict()`. Une sauvegarde plus ancienne (sans alchimie) : on ne connaît
## aucun composant. Ce qui est mal écrit ou n'existe plus est laissé de côté.
static func from_dict(d) -> void:
	_known.clear()
	_seen.clear()
	version += 1
	if not d is Dictionary:
		return
	var sn = d.get("seen", {})
	if sn is Dictionary:
		for c in sn:
			if AlchemyDB.has(str(c)):
				_seen[str(c)] = int(sn[c])
	var k = d.get("known", {})
	if k is Dictionary:
		for c in k:
			if AlchemyDB.has(str(c)):
				_known[str(c)] = str(k[c])
