# version 0.10.0
class_name SaveGame
extends RefCounted
## Sauvegarde de la partie (M3-5, MECANIQUES § Sauvegarde) : tout l'état de jeu dans un fichier
## JSON lisible, dans `user://` (sur le web, le stockage du navigateur).
## - un **emplacement** choisi par le joueur (menu Échap, « Sauvegarder ») ;
## - une **sauvegarde automatique** à chaque passage de porte.
##
## Ce qui est écrit : carte, case et regard du héros, jour et heure, faits retenus, PNJ (où ils
## sont, quelle tranche), inventaire, coffres, objets au sol, cartes déjà semées, quêtes (M3-6),
## plantes cueillies (M4-1), plantes reconnues et cueillettes comptées (M4-2). Ce qui ne l'est
## pas : les réglages du menu de débogage (vitesse du temps, passe-muraille…), gardés tels quels.
##
## Le fichier porte le nom du jeu et un numéro de format (`FORMAT`). Une sauvegarde illisible,
## d'un autre jeu, d'un format inconnu ou dont la carte n'existe plus est refusée avec un
## message, sans rien changer à la partie en cours.

## Numéro du format. À augmenter quand la forme du fichier change ; `read()` saura alors
## convertit les anciens formats (`upgrade`). Format 2 : l'alchimie en trois phases (M4-12).
const FORMAT := 2
const GAME := "athlan"
const MAP_DIR := "res://maps/"

## Chemins des deux fichiers (les tests les détournent).
static var slot_path := "user://sauvegarde.json"
static var auto_path := "user://sauvegarde_auto.json"


## État complet de la partie en cours, prêt à écrire. `main` = la scène principale.
static func capture(main: Node) -> Dictionary:
	var hero: Hero = main.hero
	var dn: DayNight = main.day_night
	if main.town != null and is_instance_valid(main.town):
		main.town.save_states()  # où en sont les PNJ de la carte courante, au pas près
	return {
		"game": GAME,
		"format": FORMAT,
		"saved_at": Time.get_datetime_string_from_system(false, true),
		"summary": summary_text(dn),
		"map": main.map.id,
		"hero": {"x": snappedf(hero.position.x, 0.01), "y": snappedf(hero.position.y, 0.01),
			"facing": hero.sprite.direction},
		"day": dn.day,
		"hour": dn.hour,
		"facts": Array(Facts.all()),
		"npcs": Townsfolk.to_dict(),
		"inventory": Inventory.hero().to_dict(),
		"world": WorldItems.to_dict(),
		"quests": Quests.to_dict(),  # M3-6 ; absent d'une sauvegarde plus ancienne : aucune quête
		"plants": Plants.to_dict(),  # M4-1 ; absent d'une sauvegarde plus ancienne : tout est sur pied
		"botany": Botany.to_dict(),  # M4-2 ; absent : on ne connaît que les plantes du départ
		"racks": HerbRack.to_dict(),  # M4-3 ; absent : les séchoirs sont vides
		"alchemy": Alchemy.to_dict(),  # M4-5a ; absent : aucun composant connu
		"books": Books.to_dict(),  # M4-11a ; absent : repris de l'herbier et du grimoire
		"fishing": Fishing.to_dict(),  # M4-6a ; absent : hameçon nu, aucune prise
		"body": Body.to_dict(),  # M4-5c ; absent : rien n'agit, aucune charge toxique
	}


## Écrit un état dans un fichier. Rend "" si tout va bien, sinon le message d'erreur.
static func write(path: String, data: Dictionary) -> String:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return "Impossible d'écrire la sauvegarde (%s)." % error_string(FileAccess.get_open_error())
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	return ""


static func exists(path: String) -> bool:
	return FileAccess.file_exists(path)


## Lit et vérifie un fichier. Rend {data: Dictionary, map: MapData} si la sauvegarde est bonne,
## sinon {error: "message"}. Ne change rien à la partie.
static func read(path: String, map_override: MapData = null) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"error": "Aucune sauvegarde."}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"error": "Sauvegarde illisible (%s)." % error_string(FileAccess.get_open_error())}
	return parse(f.get_as_text(), map_override)


## Vérifie le texte d'une sauvegarde (voir `read`). `map_override` : carte à utiliser si son
## identifiant est celui de la sauvegarde (tests : cartes sans fichier).
static func parse(text: String, map_override: MapData = null) -> Dictionary:
	var json := JSON.new()
	if json.parse(text) != OK or not json.data is Dictionary:
		return {"error": "Sauvegarde illisible : le fichier est abîmé."}
	var d: Dictionary = json.data
	if d.get("game") != GAME:
		return {"error": "Sauvegarde illisible : ce n'est pas une partie d'Athlan."}
	var fmt = d.get("format")
	if not (fmt is float or fmt is int):
		return {"error": "Sauvegarde illisible : pas de numéro de format."}
	if int(fmt) > FORMAT:
		return {"error": "Sauvegarde faite par une version plus récente du jeu (format %d)." % int(fmt)}
	if int(fmt) < 1:
		return {"error": "Sauvegarde illisible : format %d inconnu." % int(fmt)}
	for k: String in ["map", "hero", "day", "hour", "facts", "npcs", "inventory", "world"]:
		if not d.has(k):
			return {"error": "Sauvegarde illisible : il manque « %s »." % k}
	if not (d["hero"] is Dictionary and d["facts"] is Array and d["npcs"] is Dictionary
			and d["inventory"] is Dictionary and d["world"] is Dictionary):
		return {"error": "Sauvegarde illisible : une partie du fichier est abîmée."}
	if int(fmt) < 2:
		d = upgrade(d)
	var map_id := str(d["map"])
	var m: MapData
	if map_override != null and map_override.id == map_id:
		m = map_override
	elif map_id.is_valid_filename() and not map_id.is_empty() and FileAccess.file_exists(MAP_DIR + map_id + ".txt"):
		m = MapData.load_file(MAP_DIR + map_id + ".txt")
	else:
		return {"error": "Sauvegarde illisible : la carte « %s » n'existe plus." % map_id}
	if not m.errors.is_empty():
		return {"error": "Sauvegarde illisible : la carte « %s » a des erreurs." % map_id}
	return {"data": d, "map": m}


## Format 1 → 2 (M4-12) : une pâte devient une pâte au saindoux, une teinture une potion à l'eau ;
## un extrait reste un extrait. Les recettes prennent les gestes d'aujourd'hui et finissent par leur
## base ; les effets ressentis se rangent par base.
static func upgrade(d: Dictionary) -> Dictionary:
	d = _upgrade_keys(d)
	d["format"] = 2
	var al = d.get("alchemy")
	if not al is Dictionary:
		return d
	var origins := {}
	if al.get("origins") is Dictionary:
		for k: String in al["origins"]:
			origins[k] = _upgrade_recipe(al["origins"][k], ItemState.base(k))
	al["origins"] = origins
	if al.get("recipes") is Array:
		for r in al["recipes"]:
			if r is Dictionary:
				# une recette réussie a été bue ou appliquée : un extrait y devient une potion à l'eau
				var key := str(r.get("key", ""))
				if ItemState.base(key) == "extrait":
					key = Alchemy.make_prep("potion", Alchemy.components_of(key))
				r["key"] = key
				r["node"] = _upgrade_recipe(r.get("node"), ItemState.base(key))
	var old = al.get("felt")
	if not old is Dictionary:  # d'avant le grimoire : on n'avait gardé que le plus haut seuil
		old = {}
		if al.get("seen") is Dictionary:
			for c in al["seen"]:
				old[c] = [al["seen"][c]]
	var felt := {}
	for c: String in old:
		if not old[c] is Array:
			continue
		var by_base := {}
		for x in old[c]:
			var type := "potion"
			var lvl := int(x)
			if c == "arnide":  # appliquée (seuil 0) puis bue (seuil 1)
				type = "pate" if lvl == 0 else "potion"
				lvl = 0
			elif AlchemyDB.thresholds(c, type).is_empty():
				type = "pate"
			lvl = mini(lvl, AlchemyDB.thresholds(c, type).size() - 1)
			if lvl >= 0:
				by_base[type] = by_base.get(type, []) + [lvl]
		felt[c] = by_base
	al["felt"] = felt
	return d


## Récrit partout les clés de préparations du format 1, dans les valeurs comme dans les clés.
static func _upgrade_keys(v):
	if v is String:
		if v == "teinture":
			return "potion"
		if v.begins_with("pate#") or v.begins_with("teinture#"):
			return Alchemy.make_prep("pate" if v.begins_with("pate") else "potion", _old_components(v))
		return v
	if v is Array:
		return v.map(_upgrade_keys)
	if v is Dictionary:
		var out := {}
		for k in v:
			out[_upgrade_keys(k)] = _upgrade_keys(v[k])
		return out
	return v


static func _old_components(key: String) -> Dictionary:
	return Alchemy.components_of("extrait" + key.substr(key.find("#")))


## Recette du format 1 : les gestes changés de nom, puis la base de ce qu'elle donne (`type`).
static func _upgrade_recipe(node, type: String) -> Dictionary:
	var n := _upgrade_gestures(node)
	if n.is_empty() or n.has("i") or not Alchemy.DEFAULT_BASES.has(type):
		return n
	return {"g": AlchemyKit.BIND, "a": n, "b": {"i": Alchemy.DEFAULT_BASES[type]}}


static func _upgrade_gestures(node) -> Dictionary:
	if not node is Dictionary:
		return {}
	if node.has("i"):
		return node
	var a := _upgrade_gestures(node.get("a"))
	match str(node.get("g", "")):
		"diluer":  # la mise en base le fait
			return a
		"decanter":
			node["g"] = AlchemyKit.DISTILL
		"reduire":
			node["g"] = AlchemyKit.REDUCE
	node["a"] = a
	if node.has("b"):
		node["b"] = _upgrade_gestures(node["b"])
	return node


## Remet en place l'état de partie gardé hors de la scène (faits, PNJ, inventaire, objets du
## monde). La scène principale recharge ensuite la carte et y pose le héros (`Main.load_game`).
## Rend les identifiants d'objets laissés de côté parce qu'ils n'existent plus.
static func restore_state(d: Dictionary) -> PackedStringArray:
	var dropped := PackedStringArray()
	var facts := PackedStringArray()
	for f in d["facts"]:
		facts.append(str(f))
	Facts.set_all(facts)
	Townsfolk.from_dict(d["npcs"])
	Inventory.set_hero(Inventory.from_dict(d["inventory"], dropped))
	WorldItems.from_dict(d["world"])
	var quests = d.get("quests", {})
	Quests.from_dict(quests if quests is Dictionary else {})
	Plants.from_dict(d.get("plants", {}))
	Botany.from_dict(d.get("botany", {}))
	HerbRack.from_dict(d.get("racks", {}))
	Alchemy.from_dict(d.get("alchemy", {}))
	Books.from_dict(d.get("books"))  # après Botany et Alchemy : une ancienne sauvegarde en est convertie
	Body.from_dict(d.get("body", {}))
	Fishing.from_dict(d.get("fishing"))
	return dropped


## Résumé d'une partie pour le menu : « Jour 3 — 14 h 20 » (comme l'horloge, à la minute).
static func summary_text(dn: DayNight) -> String:
	var hm := DayNight.format_hour(dn.hour).split(":")
	return "Jour %d — %d h %s" % [dn.weekday(), int(hm[0]), hm[1]]


## Résumé d'un fichier pour le menu, ou "" s'il n'y en a pas
## (ou s'il est illisible).
static func summary(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var json := JSON.new()
	if json.parse(f.get_as_text()) != OK or not json.data is Dictionary:
		return "illisible"
	return str(json.data.get("summary", ""))
