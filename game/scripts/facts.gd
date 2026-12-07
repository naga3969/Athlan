# version 0.2.0
class_name Facts
extends RefCounted
## Faits retenus pendant la partie (M2-3) : « a_parle_aubergiste », « a_mange_soupe »…
## Posés et lus par les dialogues (`~ retiens`, `[si …]`). Ils durent le temps de la partie ;
## la sauvegarde (M3-5) les écrit tels quels (`all()`) et les relit (`set_all()`).

static var _facts: Dictionary = {}


static func remember(fact: String) -> void:
	_facts[fact] = true


static func forget(fact: String) -> void:
	_facts.erase(fact)


static func has(fact: String) -> bool:
	return _facts.has(fact)


static func all() -> PackedStringArray:
	var out := PackedStringArray(_facts.keys())
	out.sort()
	return out


static func clear() -> void:
	_facts.clear()


## Remplace tous les faits (chargement d'une sauvegarde).
static func set_all(list: PackedStringArray) -> void:
	_facts.clear()
	for f in list:
		_facts[f] = true
