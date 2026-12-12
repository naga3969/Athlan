# version 0.1.0
class_name Plant
extends Prop
## Une plante qu'on cueille (M4-1, `docs/mecaniques/botanique.md` § 1 et § 2), posée par la
## section `[plantes]` d'une carte. Son dessin vient du manifeste (prop « plant_… ») : sur pied
## tant que toutes ses parties sont mûres, **cueillie** (tiges coupées) dès qu'on en a pris une,
## jusqu'à ce que tout ait repoussé. L'état (ce qui a été cueilli, et quand) est tenu par Plants.
##
## E Cueillir : s'il n'y a qu'une partie mûre, on la cueille tout de suite (annonce « + Fleurs de
## muguet ») ; s'il y en a plusieurs, la boîte propose le choix (« Fleurs · Feuilles · Racine ») ;
## s'il n'y a plus rien, elle dit quand ça repoussera. Une partie qui demande un outil (tige :
## faucille ou couteau, racine : houlette) ne se cueille pas sans lui. La cueillette prend un quart
## d'heure de jeu. Une plante dangereuse (pied de veuf) a son invite en rouge.

## Temps que prend une cueillette, en heures de jeu (fiche § 2 : « quelques minutes »).
const HARVEST_HOURS := 0.25

var species_id := ""
var species: Dictionary = {}
var plant_key := ""
var _whole := true
var _check_t := 0.0
## Parties proposées par la dernière ouverture du choix.
var _offered: Array = []


## `sp_id` : espèce (game/plantes/) ; `p_map`, `p_cell` : où elle pousse.
func setup_plant(sp_id: String, p_map: String, p_cell: Vector2i) -> void:
	species_id = sp_id
	species = PlantDB.species(sp_id)
	map_id = p_map
	cell = p_cell
	plant_key = WorldItems.key(p_map, p_cell)
	setup(str(species.get("drawing", "")))
	name = "Plante_%s_%d_%d" % [sp_id, p_cell.x, p_cell.y]
	interact = {"verb": "Cueillir", "name": str(species.get("name", sp_id))}
	if not str(species.get("danger", "")).is_empty():
		interact["verb"] = "Cueillir sans gants"
		interact["danger"] = true
	add_to_group("interactable")
	add_to_group("plants")
	_whole = true
	refresh()
	set_process(true)


## Remet le dessin d'accord avec l'état : sur pied, ou cueillie.
func refresh() -> void:
	var whole := Plants.is_whole(plant_key, species)
	if whole == _whole and _sprite != null:
		return
	_whole = whole
	is_open = not whole
	if whole:
		_sprite.texture = AssetsDB.canvas_texture(_data["texture"], _data["normal"])
	else:
		_sprite.texture = AssetsDB.canvas_texture(_data["open_texture"], _data["open_normal"])


func is_whole() -> bool:
	return _whole


func _process(delta: float) -> void:
	super(delta)
	_check_t += delta
	if _check_t >= 1.0:  # la repousse se voit à la seconde près, c'est assez
		_check_t = 0.0
		refresh()


## Appelé par Interaction (E ou clic) avant d'afficher quoi que ce soit : prépare la boîte (texte,
## choix) ou cueille tout de suite. L'entrée `interact` est modifiée sur place (Interaction la lit
## après cet appel).
func on_activate() -> void:
	for k in ["silent", "choices", "text"]:
		interact.erase(k)
	var ripe := Plants.ripe_parts(plant_key, species)
	if ripe.is_empty():
		interact["text"] = _regrow_text()
		return
	if ripe.size() == 1:
		var t := harvest(ripe[0]["part"])
		if t.is_empty():
			interact["silent"] = true
		else:
			interact["text"] = t
		return
	_offered = ripe
	var labels: Array = []
	for p: Dictionary in ripe:
		var label: String = PlantDB.PART_LABELS.get(p["part"], p["part"])
		var tool := PlantDB.missing_tool(p["part"], Inventory.hero())
		if not tool.is_empty():
			label += " (il faut %s)" % _with_article(tool)
		labels.append(label)
	interact["text"] = "Que cueillir ?"
	interact["choices"] = labels


## Réponse choisie dans la boîte (Interaction) : cueille la partie. Rend le texte à montrer
## ensuite (vide : la boîte se ferme).
func on_choose(i: int) -> String:
	if i < 0 or i >= _offered.size():
		return ""
	return harvest(_offered[i]["part"])


## Cueille `part` : l'objet va dans le sac (le sac à herbes s'il y a de la place), la partie est
## notée cueillie, le temps passe. Rend "" si c'est fait, sinon la raison (outil, charge).
func harvest(part: String) -> String:
	if not Plants.is_ripe(plant_key, part):
		return _regrow_text()
	var item := ""
	for p: Dictionary in species.get("parts", []):
		if p["part"] == part:
			item = p["item"]
	if item.is_empty():
		return ""
	var inv := Inventory.hero()
	var tool := PlantDB.missing_tool(part, inv)
	if not tool.is_empty():
		return "Il me faudrait %s pour %s." % [_with_article(tool), _gesture(part)]
	if not inv.can_pick_up():
		return "Je porte déjà bien trop lourd pour m'encombrer de ça."
	inv.add(item, 1)
	Plants.harvest(plant_key, part)
	Facts.remember("cueilli:" + species_id)  # les dialogues et les quêtes peuvent le lire
	if Plants.clock != null and is_instance_valid(Plants.clock):
		Plants.clock.advance(HARVEST_HOURS)
	ExchangeNotice.announce({"gain": true, "id": item, "n": 1, "piastres": 0})
	refresh()
	return ""


func _regrow_text() -> String:
	var h := 0.0
	for p: Dictionary in species.get("parts", []):
		var left := Plants.hours_left(plant_key, p["part"])
		if h == 0.0 or (left > 0.0 and left < h):
			h = left
	var days := ceili(h / 24.0)
	if days <= 1:
		return "Il n'y a plus rien à cueillir ici. Ça aura repoussé demain."
	return "Il n'y a plus rien à cueillir ici. Ça repoussera dans %d jours." % days


static func _with_article(item_id: String) -> String:
	var nm := str(ItemDB.item(item_id).get("name", item_id)).to_lower()
	return ("une " if nm.ends_with("e") else "un ") + nm


static func _gesture(part: String) -> String:
	match part:
		"racine":
			return "lever la racine"
		"tige":
			return "couper les tiges"
	return "la cueillir"


## Pas de coffre ici : rien à relire (Interaction l'appelle sur toute cible qui l'a).
func refresh_owner() -> void:
	pass
