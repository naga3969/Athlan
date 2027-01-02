# version 0.8.1
class_name Inventory
extends RefCounted
## Ce que porte le héros (M3-2, MECANIQUES § Inventaire et objets, Q20, Q23) :
## - le **sac principal**, au poids, sans cases : identifiant → nombre (les objets pareils s'empilent) ;
## - deux **sacs spécialisés** (ceinture, bandoulière) : un sac a un type accepté, une contenance
##   et une fraction du poids comptée (`compte : 1/2`) ; un objet du bon type y va tout seul tant
##   qu'il reste de la place, sinon dans le sac principal ; un objet d'un autre type n'y entre pas ;
## - l'**équipement** : main, autre main, tête, corps, pieds (un objet équipé pèse toujours) ;
## - la **bourse**, en piastres, sans poids.
## Au-delà de la charge (30 kg), on marche plus lentement ; au-delà d'une fois et demie, on ne
## peut plus rien ramasser (M3-3).
##
## L'inventaire du héros est gardé ici (`Inventory.hero()`), comme les faits : il survit aux
## changements de carte (le héros est recréé à chaque carte). La sauvegarde (M3-5) écrit `to_dict()`
## et relit `from_dict()`.
##
## M4-3 : une plante cueillie porte un **état** (qualité, fraîcheur) écrit dans sa **clé de pile**
## (`ItemState`) : « muguet_fleur@55:f3 ». Les dictionnaires des sacs vont donc de clé de pile à
## nombre. On peut demander un objet par son identifiant seul (`count("arnica")`, `remove`,
## `has`) : toutes ses piles comptent, et l'on retire d'abord les moins bonnes. `age_to` fait
## vieillir les plantes fraîches (plus lentement dans le sac à herbes) jusqu'à les flétrir.

## Charge de base, en grammes (≈ 30 kg proposés ; la Constitution la modifiera, C-1).
const BASE_CAPACITY_G := 30000
## Au-delà de cette part de la charge, on ne ramasse plus rien.
const MAX_LOAD := 1.5
## Vitesse juste au-dessus de la charge, puis à une fois et demie (et au-delà).
const SLOW_START := 0.8
const SLOW_END := 0.45
const BAG_SLOTS := ["ceinture", "bandouliere"]
const EQUIP_SLOTS := ["main", "autre_main", "tete", "corps", "pieds"]

## Sac principal : clé de pile (identifiant, ou identifiant et état) → nombre.
var main: Dictionary = {}
## Sacs spécialisés : emplacement → {id: sac porté ("" = aucun), items: {identifiant → nombre}}.
var bags: Dictionary = {}
## Équipement : emplacement → identifiant ("" = rien).
var equipped: Dictionary = {}
## Bourse, en piastres.
var purse := 0
var capacity_g := BASE_CAPACITY_G
## Heure de jeu jusqu'où les plantes fraîches ont vieilli (−1 : pas encore commencé).
var aged_until := -1.0

static var _hero: Inventory


func _init() -> void:
	for s in BAG_SLOTS:
		bags[s] = {"id": "", "items": {}}
	for s in EQUIP_SLOTS:
		equipped[s] = ""


## Inventaire du héros (créé avec le paquetage de départ à la première demande).
static func hero() -> Inventory:
	if _hero == null:
		_hero = starting_kit()
	return _hero


## Remet le paquetage de départ (nouvelle partie, tests).
static func reset_hero() -> void:
	_hero = starting_kit()


## Paquetage de départ *(proposé)* : de quoi manger, se couper, s'éclairer, et le sac à herbes
## à la ceinture avec quelques plantes cueillies en route, séchées, ordinaires (M4-3), et la trousse
## d'alchimiste (M4-5b) avec de quoi lier trois pâtes et trois potions (M4-12a), et la canne de
## noisetier (M4-6a, peche.md § 2) avec une mèche de crin pour renouer la ligne (M4-6b).
static func starting_kit() -> Inventory:
	var inv := Inventory.new()
	for pair in [["lanterne", 1], ["couteau", 1], ["sac_herbes", 1], ["pain_seigle", 2], ["fromage", 1],
			["pomme", 3], ["couverture", 1], ["corde", 1], ["chandelle", 2], ["trousse", 1], ["canne_peche", 1], ["crin", 1], ["saindoux", 3], ["eau", 3],
			[ItemState.make("arnica", 35, ItemState.DRY), 3],
			[ItemState.make("millepertuis", 35, ItemState.DRY), 2], ["lettre_cachetee", 1]]:
		inv.add(pair[0], pair[1])
	inv.equip("lanterne")
	inv.equip("couteau")
	inv.equip("sac_herbes")  # les plantes passent du sac principal dans le sac à herbes
	inv.purse = Money.parse("1 liard 3 deniers 6 piastres")
	return inv


# --- Ajouter, retirer, compter -----------------------------------------------------------------

## Ajoute `n` exemplaires ; chaque exemplaire va dans un sac spécialisé qui l'accepte et a la
## place, sinon dans le sac principal. Rend le nombre ajouté (0 si l'objet n'existe pas).
## `id` peut être une clé de pile ; une plante donnée sans état est ordinaire et fraîche (M4-3).
func add(id: String, n := 1) -> int:
	if n <= 0 or not ItemDB.has(id):
		return 0
	id = ItemState.normalize(id)
	if ItemState.has_state(id):
		age_to(Plants.now())  # ce qui est déjà là vieillit d'abord : le nouveau venu part de maintenant
	for i in n:
		var slot := _bag_for(id)
		var dest: Dictionary = main if slot.is_empty() else bags[slot]["items"]
		dest[id] = int(dest.get(id, 0)) + 1
	return n


## Retire jusqu'à `n` exemplaires, du sac principal d'abord, puis des sacs spécialisés (pas de
## l'équipement). Rend le nombre retiré.
## Une clé de pile ne retire que cette pile ; un identifiant seul, ses piles les moins bonnes d'abord.
func remove(id: String, n := 1) -> int:
	var done := _take_matching(main, id, n)
	for s in BAG_SLOTS:
		if done < n:
			done += _take_matching(bags[s]["items"], id, n - done)
	return done


## Nombre d'exemplaires dans les sacs (sans l'équipement) : d'une pile (clé de pile), ou de
## toutes les piles d'un objet (identifiant seul).
func count(id: String) -> int:
	var c := count_in("", id)
	for s in BAG_SLOTS:
		c += count_in(s, id)
	return c


## Nombre d'exemplaires dans le sac principal (`where` = "") ou dans un sac spécialisé.
func count_in(where: String, id: String) -> int:
	var d: Dictionary = main if where.is_empty() else bags[where]["items"]
	if d.has(id):
		return int(d[id])
	if ItemState.has_state(id):
		return 0
	var c := 0
	for k: String in d:
		if ItemState.base(k) == id:
			c += int(d[k])
	return c


## Vrai si le héros a au moins `n` exemplaires, sacs et équipement compris.
func has(id: String, n := 1) -> bool:
	var c := count(id)
	for s in EQUIP_SLOTS:
		if equipped[s] == id:
			c += 1
	for s in BAG_SLOTS:
		if bags[s]["id"] == id:
			c += 1
	return c >= n


func is_equipped(id: String) -> bool:
	return equipped.values().has(id) or _bag_slot_of(id) != ""


# --- Poids ---------------------------------------------------------------------------------

## Poids porté (grammes) : sac principal, équipement, sacs spécialisés (leur propre poids plus la
## part comptée de leur contenu).
func carried_g() -> int:
	var w := _weight(main)
	for s in EQUIP_SLOTS:
		if equipped[s] != "":
			w += int(ItemDB.item(equipped[s])["weight_g"])
	for s in BAG_SLOTS:
		var b: Dictionary = bags[s]
		if b["id"] != "":
			w += int(ItemDB.item(b["id"])["weight_g"]) + bag_counted_g(s)
	return w


## Poids réel de ce que contient un sac spécialisé (grammes).
func bag_load_g(slot: String) -> int:
	return _weight(bags[slot]["items"])


## Part comptée du contenu d'un sac spécialisé (grammes) : poids réel × fraction du sac.
func bag_counted_g(slot: String) -> int:
	var b: Dictionary = bags[slot]
	if b["id"] == "":
		return 0
	var info: Dictionary = ItemDB.item(b["id"])["bag"]
	return int(ceil(float(bag_load_g(slot) * int(info["num"])) / float(info["den"])))


## Poids compté d'une pile (grammes), là où elle est rangée (`where` = "" ou un emplacement de sac).
func stack_counted_g(id: String, n: int, where := "") -> int:
	var w := int(ItemDB.item(id).get("weight_g", 0)) * n
	if where == "" or bags[where]["id"] == "":
		return w
	var info: Dictionary = ItemDB.item(bags[where]["id"])["bag"]
	return int(ceil(float(w * int(info["num"])) / float(info["den"])))


func overloaded() -> bool:
	return carried_g() > capacity_g


## On ramasse encore tant qu'on n'a pas dépassé une fois et demie la charge (M3-3).
func can_pick_up() -> bool:
	return carried_g() <= int(capacity_g * MAX_LOAD)


## Multiplicateur de la vitesse de marche : 1 sous la charge ; au-dessus, de 0,8 à 0,45 entre la
## charge et une fois et demie la charge, 0,45 au-delà.
func speed_factor() -> float:
	var w := carried_g()
	if w <= capacity_g:
		return 1.0
	var t := clampf(float(w - capacity_g) / (capacity_g * (MAX_LOAD - 1.0)), 0.0, 1.0)
	return lerpf(SLOW_START, SLOW_END, t)


# --- Équiper ---------------------------------------------------------------------------------

## Équipe un objet pris dans les sacs. Ce qui occupait l'emplacement retourne au sac principal.
## Un sac va dans le premier emplacement de sac libre (sinon il remplace celui de la ceinture) ;
## les objets de son type passent du sac principal dans le sac, tant qu'il y a la place.
func equip(id: String) -> bool:
	var it := ItemDB.item(id)
	var slot: String = it.get("slot", "")
	if slot.is_empty() or count(id) <= 0:
		return false
	remove(id, 1)
	if slot == "sac":
		var target := ""
		for s in BAG_SLOTS:
			if bags[s]["id"] == "":
				target = s
				break
		if target.is_empty():
			target = BAG_SLOTS[0]
			unequip(target)
		bags[target]["id"] = id
		_fill_bag(target)
		return true
	if equipped[slot] != "":
		unequip(slot)
	equipped[slot] = id
	return true


## Ôte ce qui occupe un emplacement (équipement ou sac) : l'objet retourne au sac principal ; un
## sac ôté vide son contenu dans le sac principal (ou dans l'autre sac s'il l'accepte).
func unequip(slot: String) -> bool:
	if equipped.has(slot):
		if equipped[slot] == "":
			return false
		var id: String = equipped[slot]
		equipped[slot] = ""
		main[id] = int(main.get(id, 0)) + 1
		return true
	if bags.has(slot):
		var b: Dictionary = bags[slot]
		if b["id"] == "":
			return false
		var content: Dictionary = b["items"]
		var bag_id: String = b["id"]
		b["id"] = ""
		b["items"] = {}
		main[bag_id] = int(main.get(bag_id, 0)) + 1
		for id: String in content:
			add(id, int(content[id]))
		return true
	return false


## Emplacement où est équipé l'objet `id` ("" s'il ne l'est pas).
func slot_of(id: String) -> String:
	for s in EQUIP_SLOTS:
		if equipped[s] == id:
			return s
	return _bag_slot_of(id)


# --- Utiliser, jeter -------------------------------------------------------------------------

## Peut-on « Utiliser » cet objet ? En M3 : manger ce qui est de la nourriture.
func can_use(id: String) -> bool:
	return ItemDB.item(id).get("category", "") == "nourriture" and count(id) > 0


## Utilise un exemplaire ; rend la phrase à afficher ("" si rien ne s'est passé).
func use(id: String) -> String:
	if not can_use(id):
		return ""
	remove(id, 1)
	return "Tu manges : %s." % ItemDB.name_of(id).to_lower()


# --- Donner et payer (M3-4) ----------------------------------------------------------------------

## Donne `n` exemplaires à quelqu'un (« ~ prends » d'un dialogue) : tout ou rien. Les sacs
## d'abord, puis ce qu'on porte (ôté pour l'occasion). Rend faux, sans rien retirer, si le héros
## n'en a pas assez.
func give_away(id: String, n := 1) -> bool:
	if n <= 0 or not has(id, n):
		return false
	var done := remove(id, n)
	for s in EQUIP_SLOTS:
		if done < n and equipped[s] == id:
			unequip(s)
			done += remove(id, 1)
	for s in BAG_SLOTS:
		if done < n and bags[s]["id"] == id:
			unequip(s)
			done += remove(id, 1)
	return done == n


## Paie `piastres` : tout ou rien. Rend faux, sans rien retirer, si la bourse n'y suffit pas.
func pay(piastres: int) -> bool:
	if piastres < 0 or purse < piastres:
		return false
	purse -= piastres
	return true


## Un objet de quête ne se jette pas.
func can_drop(id: String) -> bool:
	return ItemDB.item(id).get("category", "") != "quete" and count(id) > 0


## Retire un exemplaire du sac pour le jeter ; c'est l'écran d'inventaire qui le pose au sol
## (signal `dropped`, M3-3). Rend vrai si c'est fait.
func drop(id: String) -> bool:
	if not can_drop(id):
		return false
	return remove(id, 1) == 1


# --- Lignes de l'écran d'inventaire ----------------------------------------------------------

## Piles à afficher, rangées par catégorie (ordre des onglets) puis comme ItemDB.ids() :
## [{id, count, where ("" = sac principal, sinon l'emplacement du sac spécialisé)}].
## `category` = "" pour toutes.
## `id` est la clé de pile (M4-3 : les piles d'un même objet d'état différent font des lignes à part).
func entries(category := "") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var keys := {}
	for k: String in main:
		keys[k] = true
	for s in BAG_SLOTS:
		for k: String in bags[s]["items"]:
			keys[k] = true
	for id: String in ItemState.sort_keys(keys.keys()):
		if not ItemDB.has(id) or (not category.is_empty() and ItemDB.item(id)["category"] != category):
			continue
		for s in BAG_SLOTS:
			var n := int(bags[s]["items"].get(id, 0))
			if n > 0:
				out.append({"id": id, "count": n, "where": s})
		var m := int(main.get(id, 0))
		if m > 0:
			out.append({"id": id, "count": m, "where": ""})
	return out


# --- Fraîcheur (M4-3) --------------------------------------------------------------------------

## Fait vieillir les plantes fraîches jusqu'à l'heure de jeu `now`, par pas de 12 h : deux quarts de
## jour par pas, un seul dans un sac qui prend les plantes (le sac à herbes double le temps). Une
## plante trop vieille flétrit. Le premier appel ne fait que noter l'heure. Rend les clés de pile
## qui viennent de flétrir.
func age_to(now: float) -> PackedStringArray:
	var out: PackedStringArray = []
	if aged_until < 0.0 or now < aged_until:
		aged_until = now
		return out
	var ticks := int(floor((now - aged_until) / 12.0))
	if ticks <= 0:
		return out
	aged_until += ticks * 12.0
	main = _aged(main, ticks, false, out)
	for s in BAG_SLOTS:
		var b: Dictionary = bags[s]
		b["items"] = _aged(b["items"], ticks, is_herb_bag(s), out)
	return out


## Le sac de cet emplacement prend-il les plantes (le sac à herbes) ? Il ralentit alors la fraîcheur.
func is_herb_bag(slot: String) -> bool:
	if not bags.has(slot) or bags[slot]["id"] == "":
		return false
	return str(ItemDB.item(bags[slot]["id"])["bag"].get("accept", "")) == "plante"


func _aged(d: Dictionary, ticks: int, herb_bag: bool, wilted: PackedStringArray) -> Dictionary:
	var out := {}
	for k: String in d:
		var nk := ItemState.aged(k, ticks, herb_bag)
		if nk != k and ItemState.parse(nk)["fresh"] == ItemState.WILTED:
			wilted.append(nk)
		out[nk] = int(out.get(nk, 0)) + int(d[k])
	return out


## Retire du sac toutes les plantes qu'on peut faire sécher (fraîches ou flétries) ; rend
## {clé de pile : nombre} (le séchoir, M4-3).
func take_dryable() -> Dictionary:
	var out := {}
	for d: Dictionary in [main, bags[BAG_SLOTS[0]]["items"], bags[BAG_SLOTS[1]]["items"]]:
		for k: String in d.keys():
			if ItemState.can_dry(k):
				out[k] = int(out.get(k, 0)) + int(d[k])
				d.erase(k)
	return out


## Catégories qui ont au moins un objet dans les sacs, dans l'ordre des onglets.
func categories() -> PackedStringArray:
	var out := PackedStringArray()
	for c: String in ItemDB.CATEGORIES:
		if not entries(c).is_empty():
			out.append(c)
	return out


func to_dict() -> Dictionary:
	return {"main": main.duplicate(), "bags": bags.duplicate(true), "equipped": equipped.duplicate(),
		"purse": purse, "capacity_g": capacity_g, "aged_until": aged_until}


## Inventaire relu d'une sauvegarde (M3-5). Un objet qui n'existe plus dans les fiches est laissé
## de côté (son identifiant va dans `dropped_ids`) ; les nombres lus en JSON redeviennent entiers.
static func from_dict(d: Dictionary, dropped_ids: PackedStringArray = []) -> Inventory:
	var inv := Inventory.new()
	inv.main = _counts(d.get("main", {}), dropped_ids)
	var bags_in: Dictionary = d.get("bags", {}) if d.get("bags") is Dictionary else {}
	for s in BAG_SLOTS:
		var b: Dictionary = bags_in.get(s, {}) if bags_in.get(s) is Dictionary else {}
		inv.bags[s] = {"id": _known(str(b.get("id", "")), dropped_ids), "items": _counts(b.get("items", {}), dropped_ids)}
	var eq: Dictionary = d.get("equipped", {}) if d.get("equipped") is Dictionary else {}
	for s in EQUIP_SLOTS:
		inv.equipped[s] = _known(str(eq.get(s, "")), dropped_ids)
	inv.purse = maxi(int(d.get("purse", 0)), 0)
	inv.capacity_g = int(d.get("capacity_g", BASE_CAPACITY_G))
	inv.aged_until = float(d.get("aged_until", -1.0))
	return inv


## Remplace l'inventaire du héros (chargement d'une sauvegarde).
static func set_hero(inv: Inventory) -> void:
	_hero = inv


static func _counts(raw, dropped_ids: PackedStringArray) -> Dictionary:
	var out := {}
	if not raw is Dictionary:
		return out
	for id in raw:
		var n := int(raw[id])
		if n <= 0:
			continue
		if ItemDB.has(str(id)):
			var k := ItemState.normalize(str(id))  # une plante d'avant M4-3 devient ordinaire et fraîche
			out[k] = int(out.get(k, 0)) + n
		elif not dropped_ids.has(str(id)):
			dropped_ids.append(str(id))
	return out


static func _known(id: String, dropped_ids: PackedStringArray) -> String:
	if id.is_empty() or ItemDB.has(id):
		return id
	if not dropped_ids.has(id):
		dropped_ids.append(id)
	return ""


# --- Interne ---------------------------------------------------------------------------------

func _weight(d: Dictionary) -> int:
	var w := 0
	for id: String in d:
		w += int(ItemDB.item(id).get("weight_g", 0)) * int(d[id])
	return w


## Retire de `d` jusqu'à `n` exemplaires : de la pile `id`, ou, pour un identifiant seul d'objet à
## état, de ses piles, les moins bonnes d'abord (flétries, puis fraîches, de la plus basse qualité).
func _take_matching(d: Dictionary, id: String, n: int) -> int:
	if d.has(id) or ItemState.has_state(id):
		return _take(d, id, n)
	var keys := []
	for k: String in d:
		if ItemState.base(k) == id:
			keys.append(k)
	keys = ItemState.sort_keys(keys)
	keys.reverse()
	var done := 0
	for k: String in keys:
		if done >= n:
			break
		done += _take(d, k, n - done)
	return done


func _take(d: Dictionary, id: String, n: int) -> int:
	var have := int(d.get(id, 0))
	var k := mini(have, n)
	if k <= 0:
		return 0
	if have - k > 0:
		d[id] = have - k
	else:
		d.erase(id)
	return k


func _bag_slot_of(id: String) -> String:
	for s in BAG_SLOTS:
		if bags[s]["id"] == id:
			return s
	return ""


## Sac spécialisé qui accepte un exemplaire de `id` et a la place ("" sinon).
func _bag_for(id: String) -> String:
	var it := ItemDB.item(id)
	for s in BAG_SLOTS:
		var b: Dictionary = bags[s]
		if b["id"] == "":
			continue
		var info: Dictionary = ItemDB.item(b["id"])["bag"]
		if not Array(it["tags"]).has(info["accept"]):
			continue
		if bag_load_g(s) + int(it["weight_g"]) <= int(info["capacity_g"]):
			return s
	return ""


## Fait passer dans un sac tout juste équipé ce qui lui revient dans le sac principal.
func _fill_bag(slot: String) -> void:
	var info: Dictionary = ItemDB.item(bags[slot]["id"])["bag"]
	for id: String in main.keys():
		var it := ItemDB.item(id)
		if not Array(it["tags"]).has(info["accept"]):
			continue
		while int(main.get(id, 0)) > 0 and bag_load_g(slot) + int(it["weight_g"]) <= int(info["capacity_g"]):
			_take(main, id, 1)
			var dest: Dictionary = bags[slot]["items"]
			dest[id] = int(dest.get(id, 0)) + 1
