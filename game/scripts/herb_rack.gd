# version 0.1.0
class_name HerbRack
extends Prop
## Séchoir à herbes (M4-3, `docs/mecaniques/botanique.md` § 5, D-062) : un décor `herb_rack`
## posé sur une carte (lettre `h`, `game/maps/LEGENDE.md`). E :
## - vide : on y **suspend** toutes les plantes fraîches ou flétries du sac (« Suspendre mes
##   herbes ») ; le séchoir se montre chargé ;
## - chargé, avant une nuit (12 h de jeu) : il dit quand elles seront sèches ;
## - chargé, une nuit passée : on **décroche** les herbes, sèches (qualité −10, `ItemState.dried`)
##   et qui ne flétriront plus.
## L'état de chaque séchoir (« carte:x,y » → ce qui sèche et depuis quand) vit ici, hors de la
## scène, comme les plantes (Plants) ; la sauvegarde l'écrit (`to_dict`).

## Une nuit, en heures de jeu (fiche § 5).
const DRY_HOURS := 12.0
const NAME := "Séchoir à herbes"

## « carte:x,y » → {items: {clé de pile: nombre}, since: heure de jeu}.
static var _racks: Dictionary = {}

var rack_key := ""


static func clear() -> void:
	_racks.clear()


## Ce qui sèche sur le séchoir `k` ({} s'il est vide).
static func contents(k: String) -> Dictionary:
	return (_racks.get(k, {}) as Dictionary).get("items", {})


## Heures avant que ce qui sèche sur `k` soit sec (0 s'il l'est, ou s'il n'y a rien).
static func hours_left(k: String) -> float:
	if not _racks.has(k):
		return 0.0
	return maxf(0.0, float(_racks[k]["since"]) + DRY_HOURS - Plants.now())


## Suspend au séchoir `k` toutes les plantes à sécher de `inv`. Rend le nombre d'exemplaires
## suspendus (0 : rien à sécher, ou le séchoir est déjà chargé).
static func hang(k: String, inv: Inventory) -> int:
	if _racks.has(k):
		return 0
	inv.age_to(Plants.now())
	var got := inv.take_dryable()
	if got.is_empty():
		return 0
	_racks[k] = {"items": got, "since": Plants.now()}
	var n := 0
	for key: String in got:
		n += int(got[key])
	return n


## Décroche ce qui a séché sur `k` et le met dans `inv`, sec. Rend {clé de pile sèche: nombre}
## ({} si rien n'est encore sec).
static func take_down(k: String, inv: Inventory) -> Dictionary:
	if not _racks.has(k) or hours_left(k) > 0.0:
		return {}
	var out := {}
	var items: Dictionary = _racks[k]["items"]
	for key: String in items:
		var dry := ItemState.dried(key)
		out[dry] = int(out.get(dry, 0)) + int(items[key])
	_racks.erase(k)
	for key: String in out:
		inv.add(key, int(out[key]))
	return out


static func to_dict() -> Dictionary:
	return _racks.duplicate(true)


## Relit l'état écrit par `to_dict()` ; un objet qui n'existe plus est laissé de côté.
static func from_dict(d) -> void:
	_racks.clear()
	if not d is Dictionary:
		return
	for k in d:
		var r = d[k]
		if not r is Dictionary or not r.get("items") is Dictionary:
			continue
		var items := {}
		for key in r["items"]:
			if ItemDB.has(str(key)) and int(r["items"][key]) > 0:
				items[str(key)] = int(r["items"][key])
		if not items.is_empty():
			_racks[str(k)] = {"items": items, "since": float(r.get("since", 0.0))}


# --- Le décor -----------------------------------------------------------------------------------

func setup_rack(p_map: String, p_cell: Vector2i) -> void:
	setup("herb_rack")
	map_id = p_map
	cell = p_cell
	rack_key = WorldItems.key(p_map, p_cell)
	interact = {"name": NAME}
	add_to_group("interactable")
	refresh()


## Le séchoir n'est pas un coffre : l'image « ouverte » montre qu'il est chargé.
func is_openable() -> bool:
	return false


func refresh() -> void:
	var loaded := _racks.has(rack_key)
	is_open = loaded
	if _sprite != null:
		if loaded:
			_sprite.texture = AssetsDB.canvas_texture(_data["open_texture"], _data["open_normal"])
		else:
			_sprite.texture = AssetsDB.canvas_texture(_data["texture"], _data["normal"])
	if not loaded:
		interact["verb"] = "Suspendre mes herbes"
	elif hours_left(rack_key) > 0.0:
		interact["verb"] = "Regarder les herbes"
	else:
		interact["verb"] = "Décrocher les herbes sèches"


func _process(delta: float) -> void:
	super(delta)
	if is_open and hours_left(rack_key) <= 0.0 and interact.get("verb") != "Décrocher les herbes sèches":
		refresh()


## Appelé par Interaction avant d'afficher la boîte (comme une plante).
func on_activate() -> void:
	interact.erase("text")
	interact.erase("silent")
	var inv := Inventory.hero()
	if not _racks.has(rack_key):
		var n := hang(rack_key, inv)
		if n == 0:
			interact["text"] = "Je n'ai rien à faire sécher : il me faudrait des herbes fraîchement cueillies."
		else:
			interact["text"] = "Je suspends %s, tête en bas. Il leur faut une nuit pour sécher." % _bunches(n)
			for key: String in contents(rack_key):
				ExchangeNotice.announce({"gain": false, "id": key, "n": int(contents(rack_key)[key]), "piastres": 0})
	elif hours_left(rack_key) > 0.0:
		var h := ceili(hours_left(rack_key))
		interact["text"] = "Elles sèchent encore. Encore %s." % ("une heure" if h <= 1 else "%d heures" % h)
	else:
		var got := take_down(rack_key, inv)
		var n := 0
		for key: String in got:
			n += int(got[key])
			ExchangeNotice.announce({"gain": true, "id": key, "n": int(got[key]), "piastres": 0})
		interact["text"] = "Les herbes sont sèches et sentent le foin. Je décroche %s." % _bunches(n)
	refresh()


static func _bunches(n: int) -> String:
	return "un bouquet" if n == 1 else "%d bouquets" % n


func refresh_owner() -> void:
	pass
