# version 0.2.0
class_name ItemState
extends RefCounted
## Objets à état (M4-3, `docs/mecaniques/botanique.md` § 4 et § 5, D-062) : une plante cueillie a
## une **qualité** (1 à 100) et une **fraîcheur** (fraîche, flétrie, sèche). Deux objets d'état
## différent ne s'empilent pas (fiche inventaire) ; l'état est donc écrit dans la **clé de pile**,
## à la suite de l'identifiant de l'objet :
##
##   muguet_fleur@55:f3     fleurs de muguet, qualité 55 (bonne), fraîches, âge 3 quarts de jour
##   muguet_fleur@27:w      flétries (qualité tombée de moitié)
##   muguet_fleur@45:s      sèches (qualité −10), se gardent indéfiniment
##
## Une clé sans « @ » est un objet ordinaire (pain, couteau). `ItemDB` lit la fiche de la clé en
## ne gardant que l'identifiant (`ItemDB.base`) : partout ailleurs, une clé se manie comme un
## identifiant. La qualité est arrondie à cinq **paliers** dès la cueillette, pour que la liste du
## sac reste lisible ; les retouches (flétrir, sécher) partent de la valeur du palier.
##
## L'âge se compte en **quarts de jour** (6 h) : une plante fraîche vieillit de 2 quarts toutes les
## 12 h de jeu, d'un seul dans le sac à herbes (qui double le temps, fiche § 5) ; elle flétrit
## quand son âge atteint ses jours de fraîcheur × 4.

const FRESH := "f"
const WILTED := "w"
const DRY := "s"
## Paliers de qualité, du plus bas au plus haut (fiche § 5).
const TIERS := ["médiocre", "ordinaire", "bonne", "belle", "parfaite"]
## Jours avant de flétrir, selon la partie (fiche § 5 ; tige et champignon *(proposés)*).
const FRESH_DAYS := {"fleur": 2, "feuille": 3, "fruit": 4, "tige": 3, "racine": 10, "tout": 2}
## Qualité d'un objet cueilli ajouté sans état (coffre de carte, dialogue) : ordinaire.
const DEFAULT_QUALITY := 35
## Une plante séchée perd ces points de qualité (fiche § 5).
const DRY_LOSS := 10
## Quarts de jour gagnés toutes les 12 h, hors du sac à herbes et dedans.
const AGE_OUT := 2
const AGE_IN_HERB_BAG := 1


## Identifiant d'objet d'une clé de pile (« muguet_fleur@55:f3 » → « muguet_fleur ») ; une
## préparation (M4-5a) porte ses composants après « # » (« pate#varbulle=10+phillipenne=3 », `Alchemy`).
static func base(key: String) -> String:
	var i := key.find("@")
	var j := key.find("#")
	if j >= 0 and (i < 0 or j < i):
		i = j
	return key if i < 0 else key.substr(0, i)


static func has_state(key: String) -> bool:
	return key.contains("@")


## L'objet `id` porte-t-il un état ? Les parties de plante cueillies (M4-3).
static func is_stateful(id: String) -> bool:
	return not PlantDB.species_of_item(base(id)).is_empty()


## Clé de pile : `fresh` = FRESH, WILTED ou DRY ; `age` ne compte que pour FRESH.
static func make(id: String, quality: int, fresh: String, age := 0) -> String:
	var k := "%s@%d:%s" % [base(id), clampi(quality, 1, 100), fresh]
	if fresh == FRESH:
		k += str(maxi(age, 0))
	return k


## Clé de pile complète pour `key` : une plante sans état reçoit l'état par défaut (ordinaire,
## fraîche) ; un objet ordinaire garde son identifiant.
static func normalize(key: String) -> String:
	if has_state(key) or not is_stateful(key):
		return key
	return make(key, DEFAULT_QUALITY, FRESH, 0)


## {id, quality, fresh, age} ; quality = 0 et fresh = "" pour un objet sans état.
static func parse(key: String) -> Dictionary:
	var out := {"id": base(key), "quality": 0, "fresh": "", "age": 0}
	var i := key.find("@")
	if i < 0:
		return out
	var rest := key.substr(i + 1)
	var colon := rest.find(":")
	if colon < 0:
		return out
	out["quality"] = clampi(int(rest.substr(0, colon)), 1, 100)
	var st := rest.substr(colon + 1)
	out["fresh"] = st.substr(0, 1)
	if out["fresh"] == FRESH:
		out["age"] = maxi(int(st.substr(1)), 0)
	return out


## Palier (0 à 4) d'une qualité de 1 à 100 : 1-20 médiocre, 21-40 ordinaire, 41-60 bonne,
## 61-80 belle, 81-100 parfaite.
static func tier(quality: int) -> int:
	return clampi(ceili(quality / 20.0) - 1, 0, TIERS.size() - 1)


static func tier_name(quality: int) -> String:
	return TIERS[tier(quality)]


## Valeur gardée pour un palier : 15, 35, 55, 75, 95 (sécher, −10, ne fait pas toujours changer
## de palier ; flétrir, ÷2, si).
static func snap(quality: int) -> int:
	return tier(quality) * 20 + 15


## Âge (en quarts de jour) auquel la partie de l'objet `id` flétrit.
static func wilt_age(id: String) -> int:
	var src := PlantDB.species_of_item(base(id))
	return int(FRESH_DAYS.get(src.get("part", ""), 3)) * 4


## La pile `key` après `ticks` périodes de 12 h, dans le sac à herbes ou non.
static func aged(key: String, ticks: int, in_herb_bag: bool) -> String:
	var s := parse(key)
	if s["fresh"] != FRESH or ticks <= 0:
		return key
	var age: int = s["age"] + ticks * (AGE_IN_HERB_BAG if in_herb_bag else AGE_OUT)
	if age >= wilt_age(key):
		return wilted(key)
	return make(key, s["quality"], FRESH, age)


## La pile `key` flétrie : qualité de moitié (fiche § 5).
static func wilted(key: String) -> String:
	var s := parse(key)
	if s["fresh"] != FRESH:
		return key
	return make(key, maxi(1, int(s["quality"]) / 2), WILTED)


## La pile `key` séchée : qualité −10, ne bouge plus. Une plante déjà sèche ne change pas.
static func dried(key: String) -> String:
	var s := parse(normalize(key))
	if s["fresh"] == "" or s["fresh"] == DRY:
		return key
	return make(key, maxi(1, int(s["quality"]) - DRY_LOSS), DRY)


## Peut-on mettre cette pile au séchoir ? Une plante fraîche ou flétrie.
static func can_dry(key: String) -> bool:
	var f: String = parse(normalize(key))["fresh"]
	return f == FRESH or f == WILTED


## Mot court pour la liste du sac : « bonne », « belle, sèche », « médiocre, flétrie ».
static func short_label(key: String) -> String:
	var s := parse(key)
	if s["fresh"] == "":
		return ""
	var t := tier_name(s["quality"])
	match s["fresh"]:
		WILTED:
			return t + ", flétrie"
		DRY:
			return t + ", sèche"
	return t


## Lignes de détail : « Qualité : bonne », « Fraîche : flétrira dans 2 jours ».
static func detail_lines(key: String, in_herb_bag: bool) -> PackedStringArray:
	var s := parse(key)
	var out: PackedStringArray = []
	if s["fresh"] == "":
		return out
	out.append("Qualité : " + tier_name(s["quality"]))
	match s["fresh"]:
		WILTED:
			out.append("Flétrie : elle a perdu la moitié de sa qualité")
		DRY:
			out.append("Sèche : elle se gardera")
		_:
			var left_q: int = wilt_age(key) - int(s["age"])
			var hours := left_q * 6 * (2 if in_herb_bag else 1)
			var days := ceili(hours / 24.0)
			out.append("Fraîche : flétrira demain" if days <= 1 else "Fraîche : flétrira dans %d jours" % days)
	return out


## Trie des clés de pile comme la liste du sac : ordre des fiches (`ItemDB.ids()`), puis, pour un
## même objet, sèches, fraîches, flétries, et de la meilleure qualité à la moins bonne.
static func sort_keys(keys: Array) -> Array:
	var order := {}
	var ids := ItemDB.ids()
	for i in ids.size():
		order[ids[i]] = i
	var out := keys.duplicate()
	out.sort_custom(func(a: String, b: String) -> bool:
		var oa: int = order.get(base(a), 1 << 20)
		var ob: int = order.get(base(b), 1 << 20)
		if oa != ob:
			return oa < ob
		var sa := parse(a)
		var sb := parse(b)
		var fa := "sfw".find(str(sa["fresh"]))
		var fb := "sfw".find(str(sb["fresh"]))
		if fa != fb:
			return fa < fb
		if sa["quality"] != sb["quality"]:
			return sa["quality"] > sb["quality"]
		if sa["age"] != sb["age"]:
			return sa["age"] < sb["age"]
		return a < b)  # préparations d'un même type (M4-5a) : ordre stable
	return out
