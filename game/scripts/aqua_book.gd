# version 0.1.0
class_name AquaBook
extends Book
## Le grand livre de la faune aquatique (M4-11e, docs/mecaniques/grands-livres.md § 2) : une page
## par poisson, ouverte à la première prise. Ses lignes : le nom et l'eau (à la première prise),
## chaque façon de le prendre (en le prenant ainsi), l'heure et la taille (après trois prises). La
## plus belle prise s'y lit aussi, hors barre. Le combat viendra avec lui (M4-6b), et la page
## aperçue avec le pêcheur qui raconte (M4-6d).

const ID := "aquatique"
const TIME_NAMES := {"jour": "le jour", "crepuscule": "au crépuscule", "nuit": "la nuit", "aube": "à l'aube"}
const WATER_NAMES := {"lac": "le lac", "torrent": "le torrent"}


func id() -> String:
	return ID


func title() -> String:
	return "Faune aquatique"


func empty_text() -> String:
	return "Aucun poisson encore."


static func line(sp: String, what: String) -> String:
	return "%s/%s/%s" % [ID, sp, what]


## Une prise, avec cet appât ("" : hameçon nu). `Fishing.note_catch` l'a déjà comptée.
static func note_catch(sp: String, with: String) -> void:
	Books.learn(line(sp, "nom"), Books.EXACT, "peche")
	Books.learn(line(sp, "eau"), Books.EXACT, "peche")
	Books.learn(line(sp, "facon/" + (Fishing.BARE if with.is_empty() else with)), Books.EXACT, "peche")
	if Fishing.caught(sp) >= Fishing.KNOWN_AFTER:
		Books.learn(line(sp, "heure"), Books.EXACT, "peche")
		Books.learn(line(sp, "taille"), Books.EXACT, "peche")


func all_pages() -> Array:
	var out: Array = []
	for sp: String in FishDB.ids():
		out.append({"id": sp, "chapter": "Poissons", "title": ItemDB.name_of(FishDB.species(sp)["item"]),
			"state": OPEN if Books.state_of(line(sp, "nom")) > 0 else IGNORED})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["title"]).naturalnocasecmp_to(str(b["title"])) < 0)
	return out


## Seuls les appâts qui existent dans le jeu comptent : la mie et le vif viendront.
func lines(page: String) -> Array:
	var ends: Array = ["nom", "eau", "heure", "taille"]
	for b: String in FishDB.species(page).get("baits", []):
		if b == Fishing.BARE or Fishing.is_bait(b):
			ends.append("facon/" + b)
	return ends.map(func(e: String) -> Dictionary: return {"id": line(page, e), "state": Books.state_of(line(page, e))})


func content(page: String) -> Dictionary:
	var sp := FishDB.species(page)
	var ways: Array = []
	for b in Books.known_under(line(page, "facon/")):
		ways.append("hameçon nu" if b == Fishing.BARE else ItemDB.name_of(b).to_lower())
	var waters := " et ".join(PackedStringArray(Array(sp["waters"]).map(func(w: String) -> String: return WATER_NAMES[w])))
	if sp["corner"]:
		waters += ", près des pontons et des roseaux"
	elif sp["depth"].y <= 2:
		waters += ", près du bord"
	var times := ", ".join(PackedStringArray(Array(sp["times"]).map(func(t: String) -> String: return TIME_NAMES[t])))
	var n := Fishing.caught(page)
	var g: Vector2i = sp["grams"]
	return {"title": ItemDB.name_of(sp["item"]), "texture": ItemDB.item(sp["item"]).get("icon", ""),
		"facts": ["Prises : %d" % n, "Ma plus belle prise : " + ItemDB.format_weight(Fishing.best(page))],
		"body": [
			["text", "Eau : %s." % waters],
			["text", "Au flotteur : %s." % " · ".join(PackedStringArray(ways))],
			_later(page, "heure", "Heure : %s." % times, "Heure : ?"),
			_later(page, "taille", "Taille : de %s à %s." % [ItemDB.format_weight(g.x).trim_suffix(" kg"), ItemDB.format_weight(g.y)], "Taille : ?"),
			["gap", ""], ["text", sp["notes"]]]}


func _later(page: String, what: String, known: String, unknown: String) -> Array:
	return ["text", known] if Books.state_of(line(page, what)) > 0 else ["dim", unknown]
