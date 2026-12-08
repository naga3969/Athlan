# version 0.3.0
class_name WorldItems
extends RefCounted
## Les objets du monde hors du sac du héros (M3-3, MECANIQUES § Prendre, poser, donner) :
## - le **contenu des coffres**, par coffre (« carte:x,y » → {identifiant: nombre}) ;
## - les **objets au sol**, par carte : des piles posées sur une case, avec un propriétaire
##   éventuel (« » = à personne, ou au héros qui les a jetées).
##
## Comme les faits et l'inventaire, cet état est gardé ici, hors de la scène : il survit aux
## changements de carte. Une carte est « semée » à sa première visite (sections [contenus],
## [au_sol] et [proprietaires]) ; ensuite, seul ce qui s'est passé en jeu compte. La sauvegarde
## (M3-5) écrit `to_dict()` et relit `from_dict()`.
##
## Un propriétaire peut **permettre** au héros de se servir dans un coffre (M3-8, `~ permets` des
## dialogues) : le fait « permis:<carte>:x,y » est retenu, et le coffre se prend sans voler.

## Contenu des coffres : clé « carte:x,y » → {identifiant: nombre}.
static var _containers: Dictionary = {}
## Propriétaire des coffres : clé « carte:x,y » → qui.
static var _container_owners: Dictionary = {}
## Objets au sol : carte → Array de {cell: Vector2i, id, count, owner}.
static var _ground: Dictionary = {}
## Cartes déjà semées.
static var _seeded: Dictionary = {}


static func clear() -> void:
	_containers.clear()
	_container_owners.clear()
	_ground.clear()
	_seeded.clear()


static func key(map_id: String, cell: Vector2i) -> String:
	return "%s:%d,%d" % [map_id, cell.x, cell.y]


## Première visite d'une carte : chaque coffre reçoit sa liste (ou rien), les objets au sol sont
## posés, les propriétaires notés. Sans effet aux visites suivantes.
static func seed(m: MapData) -> void:
	if m.id.is_empty() or _seeded.has(m.id):
		return
	_seeded[m.id] = true
	for o in m.objects:
		var c: Vector2i = o["cell"]
		if o["kind"] == "prop" and m.is_container(c):
			var k := key(m.id, c)
			_containers[k] = (m.contents.get(c, {}) as Dictionary).duplicate()
			if m.owners.has(c):
				_container_owners[k] = m.owners[c]
	var piles: Array = _ground.get(m.id, [])
	for c: Vector2i in m.ground_items:
		var d: Dictionary = m.ground_items[c]
		for id: String in d:
			piles.append({"cell": c, "id": id, "count": int(d[id]), "owner": str(m.owners.get(c, ""))})
	_ground[m.id] = piles


# --- Coffres ---------------------------------------------------------------------------------

## Contenu d'un coffre (le dictionnaire lui-même : le modifier, c'est modifier le coffre).
static func container(k: String) -> Dictionary:
	if not _containers.has(k):
		_containers[k] = {}
	return _containers[k]


## Propriétaire d'un coffre, ou "" s'il est à personne ou si son propriétaire a permis au héros
## de s'y servir (M3-8).
static func container_owner(k: String) -> String:
	if permitted(k):
		return ""
	return str(_container_owners.get(k, ""))


## Propriétaire écrit sur la carte, permission ou non.
static func container_owner_raw(k: String) -> String:
	return str(_container_owners.get(k, ""))


## Vrai si le propriétaire du coffre « carte:x,y » a permis au héros de s'y servir (M3-8).
static func permitted(k: String) -> bool:
	return Facts.has("permis:" + k)


## Le propriétaire permet au héros de se servir dans le coffre « carte:x,y » (fait retenu).
static func permit(k: String) -> void:
	Facts.remember("permis:" + k)


## Lignes d'un coffre, dans l'ordre des fiches : [{id, count}].
static func container_entries(k: String) -> Array[Dictionary]:
	var d := container(k)
	var out: Array[Dictionary] = []
	for id in ItemDB.ids():
		if int(d.get(id, 0)) > 0:
			out.append({"id": id, "count": int(d[id])})
	return out


## Retire du coffre jusqu'à `n` exemplaires ; rend le nombre retiré.
static func take_from_container(k: String, id: String, n := 1) -> int:
	var d := container(k)
	var have := int(d.get(id, 0))
	var t := mini(have, n)
	if t <= 0:
		return 0
	if have - t > 0:
		d[id] = have - t
	else:
		d.erase(id)
	return t


static func put_in_container(k: String, id: String, n := 1) -> void:
	if n <= 0:
		return
	var d := container(k)
	d[id] = int(d.get(id, 0)) + n


# --- Au sol ----------------------------------------------------------------------------------

## Piles posées sur une carte (le tableau lui-même).
static func ground(map_id: String) -> Array:
	if not _ground.has(map_id):
		_ground[map_id] = []
	return _ground[map_id]


## Pose `n` exemplaires sur une case. Une pile du même objet et du même propriétaire déjà posée
## là grossit ; sinon une nouvelle pile. Rend la pile.
static func drop(map_id: String, cell: Vector2i, id: String, n := 1, owner := "") -> Dictionary:
	for p: Dictionary in ground(map_id):
		if p["cell"] == cell and p["id"] == id and p["owner"] == owner:
			p["count"] = int(p["count"]) + n
			return p
	var pile := {"cell": cell, "id": id, "count": n, "owner": owner}
	ground(map_id).append(pile)
	return pile


## Retire jusqu'à `n` exemplaires d'une pile (la pile disparaît vide) ; rend le nombre retiré.
static func pick(map_id: String, pile: Dictionary, n := 1) -> int:
	var t := mini(int(pile["count"]), n)
	pile["count"] = int(pile["count"]) - t
	if int(pile["count"]) <= 0:
		var list := ground(map_id)
		for i in list.size():
			if is_same(list[i], pile):
				list.remove_at(i)
				break
	return t


## Le héros a pris ce qui appartient à `owner` (case `cell` de la carte) : deux faits sont retenus,
## « vole:<qui> » et « vole:<carte>:x,y ». Rien d'autre en M3 ; la réputation (C-2) s'en servira.
static func note_theft(map_id: String, cell: Vector2i, owner: String) -> void:
	if owner.is_empty():
		return
	Facts.remember("vole:" + owner)
	Facts.remember("vole:" + key(map_id, cell))


static func to_dict() -> Dictionary:
	var g := {}
	for m: String in _ground:
		var list := []
		for p: Dictionary in _ground[m]:
			list.append({"cell": [p["cell"].x, p["cell"].y], "id": p["id"], "count": p["count"], "owner": p["owner"]})
		g[m] = list
	return {"containers": _containers.duplicate(true), "owners": _container_owners.duplicate(),
		"ground": g, "seeded": _seeded.keys()}


## Relit l'état écrit par `to_dict()` (sauvegarde, M3-5) : remplace tout l'état courant. Les
## objets qui n'existent plus dans les fiches sont laissés de côté.
static func from_dict(d: Dictionary) -> void:
	clear()
	var cont = d.get("containers", {})
	if cont is Dictionary:
		for k in cont:
			var items := {}
			if cont[k] is Dictionary:
				for id in cont[k]:
					if ItemDB.has(str(id)) and int(cont[k][id]) > 0:
						items[str(id)] = int(cont[k][id])
			_containers[str(k)] = items
	var own = d.get("owners", {})
	if own is Dictionary:
		for k in own:
			_container_owners[str(k)] = str(own[k])
	var g = d.get("ground", {})
	if g is Dictionary:
		for m in g:
			var piles := []
			if g[m] is Array:
				for p in g[m]:
					if not p is Dictionary or not ItemDB.has(str(p.get("id", ""))):
						continue
					var c = p.get("cell", [])
					if not c is Array or c.size() != 2 or int(p.get("count", 0)) <= 0:
						continue
					piles.append({"cell": Vector2i(int(c[0]), int(c[1])), "id": str(p["id"]),
						"count": int(p["count"]), "owner": str(p.get("owner", ""))})
			_ground[str(m)] = piles
	var seeded = d.get("seeded", [])
	if seeded is Array:
		for m in seeded:
			_seeded[str(m)] = true
