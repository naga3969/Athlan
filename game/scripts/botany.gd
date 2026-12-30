# version 0.4.0
class_name Botany
extends RefCounted
## Ce que le héros sait des plantes (M4-2, `docs/mecaniques/botanique.md` § 3) : les espèces
## **reconnues**, une fois pour toutes et partout (Q31 a), et le nombre de cueillettes de chacune.
##
## Tant qu'une espèce n'est pas reconnue, on ne voit d'elle que son aspect : l'invite dit
## « Cueillir — clochettes blanches » et ce qu'on cueille s'appelle « Fleur inconnue (clochettes
## blanches) ». Dès qu'elle l'est, tout porte son nom, y compris ce qu'on a déjà dans le sac
## (le nom est calculé à l'affichage : `ItemDB.name_of`).
##
## On la reconnaît :
## - en **examinant** un exemplaire cueilli (« Examiner » dans le sac) : jet de Botanique, réussi
##   si un tirage de 1 à 100 tombe sous compétence + Intelligence − 10 × difficulté (règle de
##   C-1) ; réussi ou non, l'exemplaire est **usé** (Q31 a) ;
## - **à force d'en cueillir** : la difficulté baisse d'un point toutes les cinq cueillettes, et
##   quand elle passe sous −2, on la reconnaît en la cueillant *(proposé)* ;
## - plus tard : un livre, un PNJ qui l'enseigne (`learn`).
## Ce qu'on apprend d'elle ensuite (parties, lieux, composants) s'écrit au grand livre de la flore
## (M4-11a, `Books`, `FloraBook`).
## Comme Plants, cet état vit hors de la scène et la sauvegarde l'écrit.
##
## M4-4 (fiche § 4) : **repérer** une plante rare, jet de Botanique + Perception − 10 × rareté
## (`spot_chance`, `try_spot`).

## Compétence Botanique et Intelligence, en attendant C-1 (fiche § 4 : « comme si la compétence
## valait 30 et chaque caractéristique 0 »).
const SKILL := 30
const INTELLIGENCE := 0
const PERCEPTION := 0
## La difficulté baisse d'un point toutes les HARVESTS_PER_STEP cueillettes de l'espèce.
const HARVESTS_PER_STEP := 5
## Sous cette difficulté (après les cueillettes), l'espèce est reconnue en la cueillant.
const AUTO_BELOW := -2
## Espèces connues en début de partie : celles du paquetage, « cueillies en route » (M3-1).
const STARTING_KNOWN := ["arnica", "millepertuis"]

## Espèce → comment on l'a reconnue ("depart", "examen", "cueillette", "livre", "maitre").
static var _known: Dictionary = _starting()
## Espèce → nombre de cueillettes.
static var _harvests: Dictionary = {}
## Tirage imposé (tests) : de 1 à 100, ou −1 pour tirer au hasard.
static var forced_roll := -1
## Augmente à chaque espèce reconnue : les plantes et les écrans s'en servent pour se relire.
static var version := 0


static func _starting() -> Dictionary:
	var d := {}
	for sp: String in STARTING_KNOWN:
		d[sp] = "depart"
	return d


static func reset() -> void:
	_known = _starting()
	_harvests.clear()
	forced_roll = -1
	Books.reset()
	version += 1


static func is_known(sp: String) -> bool:
	return _known.has(sp)


## Comment on a reconnu `sp` (« examen », « cueillette »…), "" si on ne la connaît pas.
static func how_known(sp: String) -> String:
	return str(_known.get(sp, ""))


## Espèces reconnues, triées par nom.
static func known() -> Array:
	var out: Array = []
	for sp: String in _known:
		if PlantDB.has(sp):
			out.append(sp)
	out.sort_custom(func(a, b): return str(PlantDB.species(a)["name"]).naturalnocasecmp_to(str(PlantDB.species(b)["name"])) < 0)
	return out


static func harvests(sp: String) -> int:
	return int(_harvests.get(sp, 0))


## Reconnaît l'espèce `sp`. Rend vrai si on ne la connaissait pas.
static func learn(sp: String, how := "examen") -> bool:
	if _known.has(sp) or not PlantDB.has(sp):
		return false
	_known[sp] = how
	version += 1
	Facts.remember("reconnu:" + sp)  # les dialogues et les quêtes peuvent le lire
	return true


## L'objet `item_id` vient-il d'une plante qu'on ne connaît pas encore ?
static func is_unknown_item(item_id: String) -> bool:
	var src := PlantDB.species_of_item(item_id)
	return not src.is_empty() and not is_known(src["species"])


## Nom d'un exemplaire cueilli d'une espèce inconnue : « Fleur inconnue (clochettes blanches) ».
static func unknown_name(item_id: String) -> String:
	var src := PlantDB.species_of_item(item_id)
	if src.is_empty():
		return ""
	var sp := PlantDB.species(src["species"])
	return "%s (%s)" % [PlantDB.UNKNOWN_NAMES.get(src["part"], "Plante inconnue"), sp.get("aspect", "?")]


## Ce que l'invite montre d'une plante sur pied : son nom, ou son aspect.
static func plant_label(sp: String) -> String:
	var d := PlantDB.species(sp)
	if is_known(sp):
		return str(d.get("name", sp))
	return str(d.get("aspect", sp))


## Difficulté d'identification de `sp`, une fois retirés les points gagnés à la cueillette.
static func difficulty(sp: String) -> int:
	return int(PlantDB.species(sp).get("difficulty", PlantDB.DEFAULT_DIFFICULTY)) - harvests(sp) / HARVESTS_PER_STEP


## Chance de reconnaître `sp` en l'examinant, en pour cent (0 à 100).
static func chance(sp: String) -> int:
	return clampi(SKILL + INTELLIGENCE - 10 * difficulty(sp), 0, 100)


## Chance de repérer la plante rare `sp` à un essai, en pour cent (M4-4, fiche § 4).
static func spot_chance(sp: String) -> int:
	return clampi(SKILL + PERCEPTION - 10 * int(PlantDB.species(sp).get("rare", 0)), 0, 100)


## Un essai pour repérer `sp` : vrai si le tirage (de 1 à 100, ou `forced_roll`) tombe sous la chance.
static func try_spot(sp: String) -> bool:
	return roll() <= spot_chance(sp)


## Tirage de 1 à 100, ou `forced_roll` dans les tests.
static func roll() -> int:
	return forced_roll if forced_roll >= 1 else randi_range(1, 100)


## Un jet sous `chance` (en pour cent) ; raté, il se relance une fois si le héros a de la chance
## (Maillilis, M4-5c : `Body`), qui est alors usée.
static func check(chance: int) -> bool:
	if roll() <= chance:
		return true
	return Body.spend_luck() and roll() <= chance


## Note une cueillette de `sp`. Rend le texte à annoncer si, à force, on vient de la reconnaître.
static func note_harvest(sp: String) -> String:
	_harvests[sp] = harvests(sp) + 1
	if not is_known(sp) and difficulty(sp) < AUTO_BELOW and learn(sp, "cueillette"):
		return "À force d'en cueillir, je la reconnais : c'est %s." % _with_article(sp)
	return ""


## Examine un exemplaire de `item_id` pris dans `inv` : il est usé, que l'on reconnaisse la plante
## ou non. Rend {ok: bool, text: String} ; ok est faux aussi quand rien n'est examiné (texte vide).
static func examine(item_id: String, inv: Inventory) -> Dictionary:
	if not is_unknown_item(item_id) or inv == null or inv.count(item_id) <= 0:
		return {"ok": false, "text": ""}
	var sp: String = PlantDB.species_of_item(item_id)["species"]
	inv.remove(item_id, 1)
	if check(chance(sp)):
		learn(sp, "examen")
		return {"ok": true, "text": "Je la froisse et la goûte : c'est %s !" % _with_article(sp)}
	return {"ok": false, "text": "Je l'ai abîmée à l'examiner, sans la reconnaître."}


## Annonce une page ouverte au grand livre de la flore (coin de l'écran, comme une quête).
static func announce(sp: String) -> void:
	var notice := ExchangeNotice.current
	if notice != null and is_instance_valid(notice):
		notice.push_quest("Grand livre", str(PlantDB.species(sp).get("name", sp)), "Une page de plus à lire (L).")


## Nombre d'espèces reconnues, et d'espèces connues du jeu (« 3 plantes sur 8 »).
static func count_known() -> int:
	return known().size()


static func count_all() -> int:
	return PlantDB.ids().size()


static func _with_article(sp: String) -> String:
	var nm := str(PlantDB.species(sp).get("name", sp))
	var low := nm.to_lower()
	if low.begins_with("a") or low.begins_with("e") or low.begins_with("i") or low.begins_with("o") or low.begins_with("u") or low.begins_with("h"):
		return "de l'" + low
	if FEMININE.has(sp):
		return "de la " + low
	return "du " + low


## Espèces au féminin, pour « c'est de la belladone » (le reste : « du muguet »).
const FEMININE := ["belladone", "bruyere", "forelle", "gentiane"]


static func to_dict() -> Dictionary:
	return {"known": _known.duplicate(), "harvests": _harvests.duplicate()}


## Relit l'état écrit par `to_dict()`. Une sauvegarde plus ancienne (sans botanique) : on ne
## connaît que les plantes du départ. Ce qui est mal écrit est laissé de côté.
static func from_dict(d) -> void:
	_known = _starting()
	_harvests.clear()
	version += 1
	if not d is Dictionary:
		return
	var k = d.get("known", {})
	if k is Dictionary:
		for sp in k:
			_known[str(sp)] = str(k[sp])
	var h = d.get("harvests", {})
	if h is Dictionary:
		for sp in h:
			if h[sp] is float or h[sp] is int:
				_harvests[str(sp)] = int(h[sp])
