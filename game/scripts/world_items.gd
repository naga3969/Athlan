# version 0.5.0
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
## Un propriétaire peut **permettre** au héros de prendre un objet dans son coffre (M3-8, `~ permets`
## des dialogues) : **seulement cet objet, et le nombre dit** (Q28, option b, M3-10). La permission
## se consomme à chaque prise ; le reste du coffre se vole toujours. Le fait
## « permis:<carte>:x,y:<objet> » est retenu pour les dialogues et les quêtes.

## Contenu des coffres : clé « carte:x,y » → {identifiant: nombre}.
static var _containers: Dictionary = {}
## Propriétaire des coffres : clé « carte:x,y » → qui.
static var _container_owners: Dictionary = {}
## Permissions : clé « carte:x,y » → {identifiant: nombre encore permis} (M3-10).
static var _allowances: Dictionary = {}
## Objets au sol : carte → Array de {cell: Vector2i, id, count, owner}.
static var _ground: Dictionary = {}
## Cartes déjà semées.
static var _seeded: Dictionary = {}


static func clear() -> void:
	_containers.clear()
	_container_owners.clear()
	_allowances.clear()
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


## Propriétaire d'un coffre, ou "" s'il est à personne. Une permission ne change pas le
## propriétaire : elle ne vaut que pour un objet (M3-10, voir `allowance`).
static func container_owner(k: String) -> String:
	return str(_container_owners.get(k, ""))


## Nombre d'exemplaires de `id` que le héros peut encore prendre dans le coffre sans voler.
static func allowance(k: String, id: String) -> int:
	return int((_allowances.get(k, {}) as Dictionary).get(ItemState.base(id), 0))


## Vrai s'il reste au moins un objet permis dans ce coffre (l'invite n'est alors pas rouge).
static func permitted(k: String) -> bool:
	for id: String in _allowances.get(k, {}):
		if allowance(k, id) > 0:
			return true
	return false


## Vrai si prendre un exemplaire de `id` dans ce coffre serait un vol.
static func is_theft(k: String, id: String) -> bool:
	return not container_owner(k).is_empty() and allowance(k, id) <= 0


## Le propriétaire permet au héros de prendre `n` exemplaires de `id` dans le coffre « carte:x,y »
## (M3-10). Une nouvelle permission pour le même objet s'ajoute à ce qui reste.
static func permit(k: String, id: String, n := 1) -> void:
	if n <= 0:
		return
	if not _allowances.has(k):
		_allowances[k] = {}
	_allowances[k][id] = allowance(k, id) + n
	Facts.remember("permis:%s:%s" % [k, id])


## Consomme jusqu'à `n` exemplaires permis de `id` ; rend le nombre consommé (le reste est volé).
static func use_allowance(k: String, key_or_id: String, n := 1) -> int:
	var id := ItemState.base(key_or_id)
	var t := mini(allowance(k, id), n)
	if t <= 0:
		return 0
	var left := allowance(k, id) - t
	if left > 0:
		_allowances[k][id] = left
	else:
		_allowances[k].erase(id)
		if (_allowances[k] as Dictionary).is_empty():
			_allowances.erase(k)
	return t


## Lignes d'un coffre, dans l'ordre des fiches : [{id, count}] ; `id` est la clé de pile (une
## plante y garde sa qualité et sa fraîcheur, M4-3 ; elle ne vieillit pas dans un coffre).
static func container_entries(k: String) -> Array[Dictionary]:
	var d := container(k)
	var out: Array[Dictionary] = []
	for id: String in ItemState.sort_keys(d.keys()):
		if ItemDB.has(id) and int(d.get(id, 0)) > 0:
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
		"allowances": _allowances.duplicate(true), "ground": g, "seeded": _seeded.keys()}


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
	var allow = d.get("allowances", {})
	if allow is Dictionary:
		for k in allow:
			if allow[k] is Dictionary:
				for id in allow[k]:
					if ItemDB.has(str(id)) and int(allow[k][id]) > 0:
						if not _allowances.has(str(k)):
							_allowances[str(k)] = {}
						_allowances[str(k)][str(id)] = int(allow[k][id])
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
