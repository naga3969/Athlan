# version 0.2.0
class_name Plants
extends RefCounted
## État des plantes posées sur les cartes (M4-1, `docs/mecaniques/botanique.md` § 1) : pour
## chaque plante (« carte:x,y »), l'heure de jeu où chacune de ses parties a été cueillie. Une
## partie est **mûre** si elle n'a jamais été cueillie, ou si ses jours de repousse sont passés
## (`PlantDB.REGROW_DAYS`). Comme WorldItems, cet état vit hors de la scène (il survit aux
## changements de carte) et la sauvegarde l'écrit.
##
## L'heure de jeu est comptée en heures depuis le début de la partie : (jour − 1) × 24 + heure.
## La scène principale donne son horloge (`clock`) ; sans horloge (tests), `manual_now` sert.
##
## M4-4 : les plantes **rares** déjà repérées (une fois pour toutes, plante par plante), écrites
## dans la sauvegarde sous la clé `_reperees` du même dictionnaire.

## Clé des plantes repérées dans `to_dict()`.
const SPOTTED_KEY := "_reperees"

## « carte:x,y » → {partie: heure de jeu de la cueillette}.
static var _taken: Dictionary = {}
## Horloge de la carte affichée (DayNight), posée par Main.load_map.
static var clock: DayNight
## Héros de la carte affichée, posé par Main.load_map : les plantes rares regardent s'il passe (M4-4).
static var hero: Node2D
## Heure de jeu utilisée quand il n'y a pas d'horloge (tests).
static var manual_now := 0.0
## « carte:x,y » des plantes rares repérées → vrai.
static var _spotted: Dictionary = {}


static func clear() -> void:
	_taken.clear()
	_spotted.clear()
	manual_now = 0.0


## La plante rare `k` a-t-elle été repérée ?
static func is_spotted(k: String) -> bool:
	return _spotted.has(k)


static func spot(k: String) -> void:
	_spotted[k] = true


## Heure de jeu actuelle, en heures depuis le début de la partie.
static func now() -> float:
	if clock != null and is_instance_valid(clock):
		return (clock.day - 1) * 24.0 + clock.hour
	return manual_now


## La partie `part` de la plante `k` est-elle bonne à cueillir ?
static func is_ripe(k: String, part: String) -> bool:
	var taken: Dictionary = _taken.get(k, {})
	if not taken.has(part):
		return true
	return now() >= float(taken[part]) + float(PlantDB.REGROW_DAYS.get(part, 3)) * 24.0


## Parties mûres de l'espèce `sp` sur la plante `k`, dans l'ordre de la fiche : [{part, item}].
static func ripe_parts(k: String, sp: Dictionary) -> Array:
	var out := []
	for p: Dictionary in sp.get("parts", []):
		if is_ripe(k, p["part"]):
			out.append(p)
	return out


## Vrai si toutes les parties ont repoussé (la plante a de nouveau son dessin « sur pied »).
static func is_whole(k: String, sp: Dictionary) -> bool:
	return ripe_parts(k, sp).size() == (sp.get("parts", []) as Array).size()


## Heures avant que la partie `part` soit de nouveau mûre (0 si elle l'est).
static func hours_left(k: String, part: String) -> float:
	var taken: Dictionary = _taken.get(k, {})
	if not taken.has(part):
		return 0.0
	return maxf(0.0, float(taken[part]) + float(PlantDB.REGROW_DAYS.get(part, 3)) * 24.0 - now())


## Note la cueillette de `part` maintenant.
static func harvest(k: String, part: String) -> void:
	if not _taken.has(k):
		_taken[k] = {}
	_taken[k][part] = now()


## Les parties ayant toutes repoussé, la plante est oubliée (la sauvegarde reste courte).
static func tidy() -> void:
	for k: String in _taken.keys():
		var parts: Dictionary = _taken[k]
		for part: String in parts.keys():
			if is_ripe(k, part):
				parts.erase(part)
		if parts.is_empty():
			_taken.erase(k)


static func to_dict() -> Dictionary:
	tidy()
	var d := _taken.duplicate(true)
	if not _spotted.is_empty():
		var keys := _spotted.keys()
		keys.sort()
		d[SPOTTED_KEY] = keys
	return d


## Relit l'état écrit par `to_dict()` (sauvegarde) ; remplace l'état courant. Une plante ou une
## partie mal écrite est laissée de côté.
static func from_dict(d) -> void:
	_taken.clear()
	_spotted.clear()
	if not d is Dictionary:
		return
	if d.get(SPOTTED_KEY) is Array:
		for k in d[SPOTTED_KEY]:
			_spotted[str(k)] = true
	for k in d:
		if not d[k] is Dictionary:
			continue
		var parts := {}
		for part in d[k]:
			if str(part) in PlantDB.PARTS and (d[k][part] is float or d[k][part] is int):
				parts[str(part)] = float(d[k][part])
		if not parts.is_empty():
			_taken[str(k)] = parts
