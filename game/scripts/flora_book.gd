# version 0.1.0
class_name FloraBook
extends Book
## Le grand livre de la flore et de la faune (M4-11a, `docs/mecaniques/grands-livres.md` § 2) : une
## page par ingrédient. Il remplace l'herbier du carnet (M4-2). Une page est **aperçue** dès qu'on
## s'est approché de la plante (« Clochettes pourpres ? »), **ouverte** quand on la reconnaît.
##
## Ses lignes : le nom, le milieu et les notes (en la reconnaissant) ; chaque lieu où elle pousse
## (en l'y cueillant) ; chaque partie (en la prenant) ; et pour chaque partie, chacun de ses
## composants, à peu près puis exactement.
##
## Seules les plantes et les champignons du jeu y sont ; roches et produits d'animaux viendront
## avec leurs métiers. La saison n'y est pas : le jeu n'en a pas encore.

const ID := "flore"
const CHAPTERS := ["Flore", "Champignons"]
## Carte d'essai : ce qui n'y pousse que là ne compte pas.
const SANDBOX := "bac_a_sable"
const HOW_KNOWN := {"depart": "Je la connaissais déjà.", "examen": "Reconnue en l'examinant.",
	"cueillette": "Reconnue à force d'en cueillir.", "livre": "Reconnue dans un livre.",
	"maitre": "On me l'a apprise."}

## Espèce → noms des lieux où elle pousse, d'après les cartes du jeu (lues une fois).
static var _places: Dictionary = {}
static var _places_read := false


func id() -> String:
	return ID


func title() -> String:
	return "Flore et faune"


func empty_text() -> String:
	return "Aucune plante encore."


# --- Identifiants des lignes -----------------------------------------------------------------

static func seen_line(sp: String) -> String:
	return "%s/%s/vue" % [ID, sp]


static func part_line(sp: String, part: String) -> String:
	return "%s/%s/%s" % [ID, sp, part]


static func place_line(sp: String, place: String) -> String:
	return "%s/%s/lieu/%s" % [ID, sp, place]


## Ligne du composant `comp` dans l'objet cueilli `item` ; "" si ce n'est pas une plante cueillie.
static func component_line(item: String, comp: String) -> String:
	var src := PlantDB.species_of_item(item)
	return "" if src.is_empty() else "%s/%s/%s/%s" % [ID, src["species"], src["part"], comp]


# --- Apprendre -------------------------------------------------------------------------------

## Le héros s'approche d'une plante : sa page est aperçue.
static func note_seen(sp: String) -> void:
	Books.learn(seen_line(sp), Books.EXACT, "vue")


## Le héros a pris `part` d'une plante `sp`, à l'endroit nommé `place` ("" : nulle part de connu).
static func note_harvest(sp: String, part: String, place := "") -> void:
	note_seen(sp)
	Books.learn(part_line(sp, part), Books.EXACT, "cueillette")
	if not place.is_empty():
		Books.learn(place_line(sp, place), Books.EXACT, "cueillette")


## Le héros a travaillé `key`, une plante cueillie : s'il l'a reconnue, il y retrouve, à peu près,
## les composants qu'il connaît. Rend ceux qu'il n'y savait pas encore.
static func note_worked(key: String) -> Array:
	var out: Array = []
	if Botany.is_unknown_item(key):
		return out
	for c: String in Alchemy.sorted_ids(Alchemy.components_of(key)):
		if Alchemy.is_known(c) and Books.learn(component_line(key, c), Books.ABOUT, "geste"):
			out.append(c)
	return out


## Sauvegarde d'avant les livres : l'herbier montrait toutes les parties des plantes reconnues, et le
## grimoire toutes les sources des composants connus ; ils reviennent, les sources à peu près.
static func adopt_old_save() -> void:
	for sp: String in PlantDB.ids():
		if Botany.harvests(sp) > 0 or Botany.is_known(sp):
			Books.learn(seen_line(sp), Books.EXACT, "carnet")
		if not Botany.is_known(sp):
			continue
		for p: Dictionary in PlantDB.species(sp)["parts"]:
			Books.learn(part_line(sp, p["part"]), Books.EXACT, "carnet")
			for c: String in raw_components(p["item"]):
				if Alchemy.is_known(c):
					Books.learn(component_line(p["item"], c), Books.ABOUT, "carnet")


# --- Lire ------------------------------------------------------------------------------------

## Composants d'un ingrédient au grand livre, en centièmes de Ȼ, sans la qualité de la cueillette.
static func raw_components(item: String) -> Dictionary:
	return ItemDB.item(item).get("components", {})


static func chapter_of(sp: String) -> String:
	for p: Dictionary in PlantDB.species(sp).get("parts", []):
		if p["part"] == "tout":
			return CHAPTERS[1]
	return CHAPTERS[0]


## Lieux où `sp` pousse dans le jeu, d'après toutes ses cartes sauf le bac à sable.
static func places_of(sp: String) -> Array:
	if not _places_read:
		_places_read = true
		for f in DirAccess.get_files_at("res://maps"):
			if not f.ends_with(".txt") or f.get_basename() == SANDBOX:
				continue
			var m := MapData.load_file("res://maps/" + f)
			for c: Vector2i in m.plants:
				var place := m.place_name(c)
				var list: Array = _places.get_or_add(m.plants[c], [])
				if not place.is_empty() and not list.has(place):
					list.append(place)
	return _places.get(sp, [])


func all_pages() -> Array:
	var out: Array = []
	for sp: String in PlantDB.ids():
		var state := OPEN if Botany.is_known(sp) else (SEEN if Books.state_of(seen_line(sp)) > 0 else IGNORED)
		out.append({"id": sp, "chapter": chapter_of(sp), "title": page_title(sp), "state": state})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if a["chapter"] != b["chapter"]:
			return CHAPTERS.find(a["chapter"]) < CHAPTERS.find(b["chapter"])
		return str(a["title"]).naturalnocasecmp_to(str(b["title"])) < 0)
	return out


## « Belladone », ou « Clochettes pourpres ? » tant qu'on ne l'a pas reconnue.
static func page_title(sp: String) -> String:
	var label := Botany.plant_label(sp)
	return label if Botany.is_known(sp) else label.left(1).to_upper() + label.substr(1) + " ?"


func lines(page: String) -> Array:
	var out: Array = []
	var known := Books.EXACT if Botany.is_known(page) else 0
	for k in ["nom", "milieu", "notes"]:
		out.append({"id": "%s/%s/%s" % [ID, page, k], "state": known})
	for place: String in places_of(page):
		out.append(_line(place_line(page, place)))
	for p: Dictionary in PlantDB.species(page).get("parts", []):
		out.append(_line(part_line(page, p["part"])))
		for c: String in raw_components(p["item"]):
			out.append(_line(component_line(p["item"], c)))
	return out


func _line(line: String) -> Dictionary:
	return {"id": line, "state": Books.state_of(line)}


func content(page: String) -> Dictionary:
	var d := PlantDB.species(page)
	var known := Botany.is_known(page)
	var facts: Array = []
	var body: Array = []
	if known:
		facts.append("Milieu : " + (str(d["habitat"]) if not str(d.get("habitat", "")).is_empty() else "?"))
	else:
		facts.append("Je ne sais pas ce que c'est.")
	var places := Books.known_under(place_line(page, ""))
	facts.append("Cueillie près de : " + (", ".join(places) if not places.is_empty() else "?"))
	var n := Botany.harvests(page)
	if n > 0:
		facts.append("Cueillie %d fois." % n)
	if known:
		facts.append(HOW_KNOWN.get(Botany.how_known(page), ""))
	facts = facts.filter(func(f: String) -> bool: return not f.is_empty())
	for p: Dictionary in d.get("parts", []):
		var taken := Books.state_of(part_line(page, p["part"])) > 0
		if known or taken:
			body.append(["text" if taken else "dim", part_text(page, p)])
	body.append(["gap", ""])
	if known:
		body.append(["text", str(d.get("herbarium", ""))])
	else:
		body.append(["dim", "Si j'en examine un exemplaire dans mon sac, je la reconnaîtrai peut-être."])
	return {"title": page_title(page), "texture": str(AssetsDB.prop(str(d.get("drawing", ""))).get("texture", "")),
		"facts": facts, "body": body}


## « Racine (houlette) : Varbulle, beaucoup · ? » ; « Racine : ? » tant qu'on ne l'a jamais prise.
func part_text(sp: String, p: Dictionary) -> String:
	var label: String = PlantDB.PART_LABELS.get(p["part"], p["part"])
	if Books.state_of(part_line(sp, p["part"])) == 0:
		return label + " : ?"
	var tools: Array = PlantDB.REQUIRED_TOOL.get(p["part"], [])
	if not tools.is_empty():
		label += " (%s)" % " ou ".join(PackedStringArray(tools.map(func(t: String) -> String: return ItemDB.name_of(t).to_lower())))
	var comps := raw_components(p["item"])
	if comps.is_empty():
		return label + "."
	var parts: PackedStringArray = []
	for c: String in Alchemy.sorted_ids(comps):
		parts.append(component_text(c, int(comps[c]), Books.state_of(component_line(p["item"], c))))
	return label + " : " + " · ".join(parts)


## « ? », « Varbulle, beaucoup » ou « Varbulle Ȼ 0,25 », selon ce qu'on sait. `hundredths` : la
## concentration du grand livre, en centièmes.
static func component_text(c: String, hundredths: int, state: int) -> String:
	if state == 0 or not Alchemy.is_known(c):
		return "?"
	if state == Books.ABOUT:
		return "%s, %s" % [AlchemyDB.name_of(c), Alchemy.about(roundi(hundredths / 10.0))]
	return "%s Ȼ %s" % [AlchemyDB.name_of(c), format_hundredths(hundredths)]


static func format_hundredths(h: int) -> String:
	return Alchemy.format_tenths(h / 10) if h % 10 == 0 else "%d,%02d" % [h / 100, h % 100]
