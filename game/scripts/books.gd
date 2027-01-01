# version 0.2.0
class_name Books
extends RefCounted
## Les grands livres (M4-11a, `docs/mecaniques/grands-livres.md`) : ce que le héros a appris, ligne
## par ligne. Ils sont toujours avec lui, ne pèsent rien et ne se perdent pas (Antoine, Q51).
##
## Une ligne a un identifiant stable, « livre/page/… » :
## - « flore/belladone/vue » : j'en ai déjà vu une ;
## - « flore/belladone/racine » : j'en ai déjà pris la racine ;
## - « flore/belladone/lieu/Bord du lac » : j'en ai cueilli là ;
## - « flore/belladone/racine/varbulle » : ce que contient la racine, **à peu près** (`ABOUT`, en la
##   travaillant : « Varbulle, beaucoup ») ou **exactement** (`EXACT`, à l'analyse : « Varbulle Ȼ 1 »).
## Ce qui est su l'est pour toujours : une ligne ne redescend jamais.
##
## Les plantes reconnues restent dans `Botany`, les composants connus et leurs effets dans
## `Alchemy` : ici, seulement ce qu'ils ne savaient pas dire. Comme eux, cet état vit hors de la
## scène et la sauvegarde l'écrit ; une sauvegarde d'avant les livres est convertie (`from_dict`).

const ABOUT := 1
const EXACT := 2
## Lignes sues au départ : les deux plantes du paquetage, cueillies en route (M3-1).
const STARTING := ["flore/arnica/vue", "flore/arnica/fleur", "flore/millepertuis/vue", "flore/millepertuis/fleur"]

## Identifiant → {s: état, how: comment on l'a apprise}.
static var _lines: Dictionary = _starting()
## Augmente à chaque ligne apprise : l'écran s'en sert pour se relire.
static var version := 0


static func _starting() -> Dictionary:
	var d := {}
	for l: String in STARTING:
		d[l] = {"s": EXACT, "how": "depart"}
	return d


static func reset() -> void:
	_lines = _starting()
	version += 1


## Les livres du héros, dans l'ordre des onglets.
static func all() -> Array[Book]:
	return [FloraBook.new(), AquaBook.new()]


## Apprend la ligne `line`. Rend vrai si on en sait plus qu'avant.
static func learn(line: String, state := EXACT, how := "") -> bool:
	if line.is_empty() or state <= state_of(line):
		return false
	_lines[line] = {"s": mini(state, EXACT), "how": how}
	version += 1
	return true


## 0 (inconnue), ABOUT ou EXACT.
static func state_of(line: String) -> int:
	return int(_lines[line]["s"]) if _lines.has(line) else 0


## Comment on a appris la ligne (« geste », « analyse », « cueillette »…), "" si on l'ignore.
static func how(line: String) -> String:
	return str(_lines[line]["how"]) if _lines.has(line) else ""


## Fins des lignes sues qui commencent par `prefix`, triées (« flore/muguet/lieu/ » → les lieux).
static func known_under(prefix: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for l: String in _lines:
		if l.begins_with(prefix):
			out.append(l.substr(prefix.length()))
	out.sort()
	return out


static func to_dict() -> Dictionary:
	return {"lines": _lines.duplicate(true)}


## Relit l'état écrit par `to_dict()`. À appeler après `Botany.from_dict` et `Alchemy.from_dict` :
## une sauvegarde d'avant les livres (`d` absent) est convertie d'après ce qu'ils savent.
static func from_dict(d) -> void:
	reset()
	if not d is Dictionary or not d.get("lines") is Dictionary:
		FloraBook.adopt_old_save()
		return
	for l in d["lines"]:
		var v = d["lines"][l]
		if v is Dictionary and (v.get("s") is float or v.get("s") is int):
			learn(str(l), int(v["s"]), str(v.get("how", "")))
