# version 0.5.0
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
##
## M4-2 : l'invite nomme la plante, « Cueillir — Muguet », ou, tant qu'on ne la connaît pas, dit
## seulement son aspect : « Cueillir — clochettes blanches » (`Botany`). Chaque cueillette est
## comptée ; à force, on finit par la reconnaître.
##
## M4-4 (fiche § 1 et § 4) : une plante **rare** (`rare` dans sa fiche) n'a **pas d'invite** tant
## qu'on ne l'a pas repérée : on peut passer devant l'aubépine sans la voir. Quand le héros passe à
## moins de SPOT_RADIUS, un jet de Botanique + Perception − 10 × rareté (`Botany.try_spot`) ; raté,
## on peut réessayer une demi-heure de jeu plus tard (SPOT_RETRY_HOURS) en repassant ou en restant
## là. Repérée, elle l'est une fois pour toutes (`Plants.spot`, sauvegardé) et une annonce le dit.
## Une plante dangereuse (pied de veuf) se cueille sans risque avec des **gants** dans le sac :
## l'invite redevient ordinaire.
##
## M4-3 : ce qu'on cueille a une **qualité** (`PlantDB.harvest_quality` : compétence, outil, jet),
## arrondie au palier, et part **fraîche** (`ItemState`).
##
## M4-11a : s'approcher d'une plante ouvre sa page au grand livre de la flore ; la cueillir y note la
## partie prise et le lieu (`FloraBook`).

## Temps que prend une cueillette, en heures de jeu (fiche § 2 : « quelques minutes »).
const HARVEST_HOURS := 0.25
## Distance (pieds du héros → pied de la plante) en deçà de laquelle on peut repérer une plante
## rare : quatre cases *(proposé)*.
const SPOT_RADIUS := 64.0
## Délai avant un nouvel essai, en heures de jeu (une demi-heure = 30 s réelles) *(proposé)*.
const SPOT_RETRY_HOURS := 0.5
## Objet qui rend sûre la cueillette d'une plante dangereuse.
const GLOVES := "gants"

var species_id := ""
var species: Dictionary = {}
var plant_key := ""
## Nom du lieu où elle pousse (`MapData.place_name`), pour le grand livre ; "" s'il n'en a pas.
var grows_at := ""
var _whole := true
var _check_t := 0.0
## Parties proposées par la dernière ouverture du choix.
var _offered: Array = []
## `Botany.version` lue au dernier étiquetage.
var _botany_version := -1
## Gants dans le sac au dernier étiquetage (une plante dangereuse change d'invite avec eux).
var _gloved := false
## Heure de jeu à partir de laquelle un nouvel essai de repérage est permis (plante rare).
var _next_spot_try := -INF


## `sp_id` : espèce (game/plantes/) ; `p_map`, `p_cell` : où elle pousse.
func setup_plant(sp_id: String, p_map: String, p_cell: Vector2i) -> void:
	species_id = sp_id
	species = PlantDB.species(sp_id)
	map_id = p_map
	cell = p_cell
	plant_key = WorldItems.key(p_map, p_cell)
	setup(str(species.get("drawing", "")))
	name = "Plante_%s_%d_%d" % [sp_id, p_cell.x, p_cell.y]
	interact = {}
	_label()
	add_to_group("interactable")
	add_to_group("plants")
	_whole = true
	refresh()
	set_process(true)


## Verbe et nom de l'invite, selon ce que le héros sait de l'espèce et ce qu'il porte. Une
## plante rare pas encore repérée n'a pas d'invite (entrée `interact` vide).
func _label() -> void:
	_botany_version = Botany.version
	_gloved = Inventory.hero().has(GLOVES)
	interact.clear()
	if is_hidden():
		return
	var label := Botany.plant_label(species_id)
	interact["name"] = label if Botany.is_known(species_id) else label.substr(0, 1).to_upper() + label.substr(1)
	if not str(species.get("danger", "")).is_empty() and not _gloved:
		interact["verb"] = "Cueillir sans gants — " + label
		interact["danger"] = true
	else:
		interact["verb"] = "Cueillir — " + label


## Vrai pour une plante rare que le héros n'a pas encore repérée (M4-4).
func is_hidden() -> bool:
	return PlantDB.is_rare(species_id) and not Plants.is_spotted(plant_key)


## Un essai de repérage, si le héros est assez près et que le délai est passé. Rend vrai si la
## plante vient d'être repérée.
func try_spot(hero_feet: Vector2) -> bool:
	if not is_hidden() or hero_feet.distance_to(global_position) > SPOT_RADIUS:
		return false
	var now := Plants.now()
	if now < _next_spot_try:
		return false
	_next_spot_try = now + SPOT_RETRY_HOURS
	if not Botany.try_spot(species_id):
		return false
	Plants.spot(plant_key)
	Facts.remember("repere:" + species_id)  # les dialogues et les quêtes peuvent le lire
	_label()
	var notice := ExchangeNotice.current
	if notice != null and is_instance_valid(notice):
		var label := Botany.plant_label(species_id)
		notice.push_quest("Trouvaille", label.substr(0, 1).to_upper() + label.substr(1), "Je ne l'avais pas remarquée.")
	return true


## Remet le dessin d'accord avec l'état : sur pied, ou cueillie ; et l'invite, avec le savoir.
func refresh() -> void:
	var stale := _botany_version != Botany.version or is_hidden() != interact.is_empty()
	if stale or (not str(species.get("danger", "")).is_empty() and _gloved != Inventory.hero().has(GLOVES)):
		_label()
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
	# La repousse se voit à la seconde près, c'est assez ; une plante cachée regarde plus souvent
	# si le héros passe (il marche vite).
	if _check_t >= (0.2 if is_hidden() else 1.0):
		_check_t = 0.0
		refresh()
		if is_hidden() and Plants.hero != null and is_instance_valid(Plants.hero):
			try_spot(Plants.hero.global_position)


## Appelé par Interaction quand la plante est devant le héros, avec son invite (M4-11a).
func note_seen() -> void:
	FloraBook.note_seen(species_id)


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
	var key := ItemState.make(item, PlantDB.harvest_quality(part, inv), ItemState.FRESH)
	inv.add(key, 1)
	Plants.harvest(plant_key, part)
	Facts.remember("cueilli:" + species_id)  # les dialogues et les quêtes peuvent le lire
	FloraBook.note_harvest(species_id, part, grows_at)
	var learnt := Botany.note_harvest(species_id)
	if Plants.clock != null and is_instance_valid(Plants.clock):
		Plants.clock.advance(HARVEST_HOURS)
	ExchangeNotice.announce({"gain": true, "id": key, "n": 1, "piastres": 0})
	refresh()
	if not learnt.is_empty():
		Botany.announce(species_id)
		return learnt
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
	var nm := ItemDB.name_of(item_id).to_lower()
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
