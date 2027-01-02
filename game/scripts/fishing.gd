# version 0.2.0
class_name Fishing
extends RefCounted
## Les règles de la pêche (M4-6a, docs/mecaniques/peche.md) : où l'on pêche, quel poisson mord, et
## ce que le héros a monté au bout de sa ligne et pris. Le geste lui-même est dans `FishingRod`.
##
## L'eau se lit dans la carte : **torrent** (elle a un courant) ou **lac** (elle dort) ; le **fond**
## se calcule par la distance à la rive, de 1 (le bord) à 5. Une espèce ne mord que dans son eau, à
## son fond et à son heure ; un appât qui ne lui plaît pas la rend dix fois plus rare, l'hameçon nu
## fait attendre trois fois plus.
##
## Antoine (Q50) : la compétence ne change rien ici ; l'adresse et l'équipement comptent.

const ROD := "canne_peche"
const WORM := "ver"
const SPADE := "houlette"
const BAIT_TAG := "appat"
## Ce qui est écrit dans les fiches pour l'hameçon nu.
const BARE := "nu"
## On cherche des vers jusqu'à en avoir six, comme l'eau du puits *(proposé)*.
const WORMS_MAX := 6
## Creuser prend un quart d'heure de jeu, comme cueillir.
const DIG_HOURS := 0.25
const WRONG_BAIT := 0.1
const BARE_WAIT := 3.0
const TORRENT_WAIT := 0.6
## Un poisson de ponton ou de roseaux, loin d'eux, est cinq fois plus rare *(proposé)*.
const AWAY := 0.2
const CORNER_CELLS := 5
## Ligne cassée (M4-6b) : on la renoue avec du crin, en une minute de jeu ; une mèche fait cinq nœuds.
const HAIR := "crin"
const KNOTS := 5
const KNOT_HOURS := 1.0 / 60.0
## Un pain s'émiette en six boulettes.
const BREAD := "pain_seigle"
const CRUMB := "mie"
const CRUMBS := 6
const HOPPER := "sauterelle"
## Une sauterelle prise, il en revient une au même endroit le lendemain.
const HOPPER_HOURS := 24.0
## Appuis pour ferrer : trois, et un de plus dès ces poids, en grammes (fiche § 3.4).
const MORE_PRESSES := [700, 2000]
## Attente avant une touche, en secondes réelles (fiche § 3.2) ; au-delà de GIVE_UP, rien ne mordra.
const WAIT_MIN := 10.0
const WAIT_MAX := 40.0
const GIVE_UP := 90.0
## Prises après lesquelles on sait l'heure et la taille d'une espèce (`AquaBook`).
const KNOWN_AFTER := 3

## Appât monté au flotteur ("" : hameçon nu). Il reste dans le sac ; une touche en use un.
static var bait := ""
## Espèce → {n: prises, best: la plus lourde en grammes}.
static var catches: Dictionary = {}
## Ligne cassée, pas encore renouée ; nœuds qui restent dans la mèche entamée.
static var broken := false
static var knots := 0
## « carte:x,y » → heure de jeu où l'on y a pris une sauterelle.
static var hoppers: Dictionary = {}


static func reset() -> void:
	bait = ""
	catches = {}
	broken = false
	knots = 0
	hoppers = {}


# --- L'eau -----------------------------------------------------------------------------------

## « lac », « torrent », ou "" si ce n'est pas une eau où pêcher.
static func water_kind(map: MapData, c: Vector2i) -> String:
	if map.interior or not _inside(map, c) or not map.is_open_water(c):
		return ""
	return "lac" if map.flow_at(c) == Vector2.ZERO else "torrent"


static func _inside(map: MapData, c: Vector2i) -> bool:
	return Rect2i(0, 0, map.width, map.height).has_point(c)


## Distance à la rive, en cases, de 1 à 5. Un ponton n'est pas une rive, et le lac continue
## au-delà du bord de la carte.
static func depth(map: MapData, c: Vector2i) -> int:
	for r in range(1, FishDB.MAX_DEPTH):
		for y in range(c.y - r, c.y + r + 1):
			for x in range(c.x - r, c.x + r + 1):
				var q := Vector2i(x, y)
				if _inside(map, q) and not map.is_water(q):
					return r
	return FishDB.MAX_DEPTH


## Y a-t-il un ponton ou des roseaux près de cette case ?
static func near_corner(map: MapData, c: Vector2i) -> bool:
	for y in range(c.y - CORNER_CELLS, c.y + CORNER_CELLS + 1):
		for x in range(c.x - CORNER_CELLS, c.x + CORNER_CELLS + 1):
			if _inside(map, Vector2i(x, y)) and map.is_pier(Vector2i(x, y)):
				return true
	for o in map.objects:
		var d: Vector2i = (o["cell"] as Vector2i) - c
		if o["name"] == "reeds" and maxi(absi(d.x), absi(d.y)) <= CORNER_CELLS:
			return true
	return false


## Un torrent se jette-t-il dans le lac près de cette case ?
static func near_mouth(map: MapData, c: Vector2i) -> bool:
	for y in range(c.y - CORNER_CELLS, c.y + CORNER_CELLS + 1):
		for x in range(c.x - CORNER_CELLS, c.x + CORNER_CELLS + 1):
			if water_kind(map, Vector2i(x, y)) == "torrent":
				return true
	return false


# --- Ce qui mord -----------------------------------------------------------------------------

## Espèces qui peuvent mordre en `c` à l'heure `hour` avec `with` ("" : hameçon nu) : {espèce : poids}.
static func candidates(map: MapData, c: Vector2i, hour: float, with: String) -> Dictionary:
	var out := {}
	var kind := water_kind(map, c)
	if kind.is_empty():
		return out
	var d := depth(map, c)
	var time: String = FishDB.TIMES[DayNight.nearest_phase(hour)]
	var corner := near_corner(map, c)
	for id: String in FishDB.ids():
		var sp := FishDB.species(id)
		if not sp["waters"].has(kind) or not sp["times"].has(time) or d < sp["depth"].x or d > sp["depth"].y:
			continue
		if sp["mouth"] and kind == "lac" and not near_mouth(map, c):
			continue
		var w := float(sp["weight"])
		if not sp["baits"].has(BARE if with.is_empty() else with):
			w *= WRONG_BAIT
		if sp["corner"] and not corner:
			w *= AWAY
		out[id] = w
	return out


## Tire une espèce ; `roll` de 0 à 1. "" s'il n'y en a aucune.
static func pick(weights: Dictionary, roll: float) -> String:
	var total := 0.0
	for id: String in weights:
		total += weights[id]
	var left := clampf(roll, 0.0, 0.9999) * total
	for id: String in weights:
		left -= weights[id]
		if left < 0.0:
			return id
	return ""


## Secondes avant la touche ; INF si rien ne mordra. `roll` de 0 à 1.
static func bite_delay(weights: Dictionary, kind: String, with: String, roll: float) -> float:
	if weights.is_empty():
		return INF
	var t := lerpf(WAIT_MIN, WAIT_MAX, roll)
	if with.is_empty():
		t *= BARE_WAIT
	if kind == "torrent":
		t *= TORRENT_WAIT
	return t if t < GIVE_UP else INF


## Poids d'une prise, en grammes (à dix grammes près dès 100 g) : les gros sont plus rares que les petits.
static func roll_grams(sp: String, roll: float) -> int:
	var g: Vector2i = FishDB.species(sp)["grams"]
	var w := roundi(lerpf(g.x, g.y, roll * roll))
	return w if w < 100 else roundi(w / 10.0) * 10


## Appuis qu'il faut pour ferrer un poisson de ce poids.
static func strike_presses(grams: int) -> int:
	return 3 + MORE_PRESSES.filter(func(g: int) -> bool: return grams >= g).size()


# --- Le bout de la ligne -----------------------------------------------------------------------

static func is_bait(id: String) -> bool:
	return Array(ItemDB.item(id).get("tags", [])).has(BAIT_TAG)


## L'appât qui est vraiment à l'hameçon : celui qu'on a monté, s'il en reste dans le sac.
static func current_bait(inv: Inventory) -> String:
	return bait if not bait.is_empty() and inv.count(bait) > 0 else ""


## Le poisson a pris l'appât, ferré ou non.
static func lose_bait(inv: Inventory) -> void:
	var b := current_bait(inv)
	if not b.is_empty():
		inv.remove(b, 1)


## La ligne casse : l'appât part avec elle.
static func break_line(inv: Inventory) -> void:
	lose_bait(inv)
	broken = true


static func can_mend(inv: Inventory) -> bool:
	return broken and (knots > 0 or inv.count(HAIR) > 0)


## Renoue la ligne : un nœud de la mèche entamée, ou d'une mèche neuve. Faux sans crin.
static func mend(inv: Inventory) -> bool:
	if not can_mend(inv):
		return false
	if knots == 0:
		inv.remove(HAIR, 1)
		knots = KNOTS
	knots -= 1
	broken = false
	return true


static func has_rod(inv: Inventory) -> bool:
	return inv.equipped["main"] == ROD


## Verbe de l'inventaire pour un appât ("" pour tout autre objet).
static func verb(id: String) -> String:
	if not is_bait(id):
		return ""
	return "Décrocher" if bait == ItemState.base(id) else "Monter"


## E Monter / Décrocher dans le sac ; rend la phrase à afficher.
static func toggle_bait(id: String, inv: Inventory) -> String:
	if bait == ItemState.base(id):
		bait = ""
		return "L'hameçon est nu."
	if not inv.has(ROD):
		return "Il me faudrait une canne à pêche."
	bait = ItemState.base(id)
	return "À l'hameçon : %s." % ItemDB.name_of(id).to_lower()


## Ligne de détail de la canne dans le sac.
static func detail_lines(id: String, inv: Inventory) -> PackedStringArray:
	if id != ROD:
		return PackedStringArray()
	if broken:
		return PackedStringArray(["Ligne cassée : à renouer avec du crin"])
	var b := current_bait(inv)
	return PackedStringArray(["Au bout : flotteur, " + ("hameçon nu" if b.is_empty() else ItemDB.name_of(b).to_lower())])


# --- La mie et les sauterelles ------------------------------------------------------------------

## Émiette un pain du sac ; rend la phrase à afficher.
static func crumble(inv: Inventory) -> String:
	if inv.remove(BREAD, 1) < 1:
		return ""
	inv.add(CRUMB, CRUMBS)
	return "J'ai pétri %d boulettes de mie." % CRUMBS


## Y a-t-il une sauterelle à cet endroit (le jour seulement) ?
static func hopper_out(k: String, hour: float) -> bool:
	return FishDB.TIMES[DayNight.nearest_phase(hour)] == "jour" and (not hoppers.has(k) or Plants.now() >= float(hoppers[k]) + HOPPER_HOURS)


static func take_hopper(k: String, inv: Inventory) -> void:
	hoppers[k] = Plants.now()
	inv.add(HOPPER, 1)


# --- Les vers ----------------------------------------------------------------------------------

static func can_dig(inv: Inventory) -> bool:
	return inv.has(SPADE) and (has_rod(inv) or inv.equipped["main"] == SPADE) and inv.count(WORM) < WORMS_MAX


## Retourne la terre mouillée : 1 à 3 vers, six au plus dans le sac. Rend le nombre pris.
static func dig(inv: Inventory, roll: float) -> int:
	if not can_dig(inv):
		return 0
	var n := mini(1 + int(clampf(roll, 0.0, 0.9999) * 3.0), WORMS_MAX - inv.count(WORM))
	inv.add(WORM, n)
	if bait.is_empty():
		bait = WORM  # les premiers vers vont à l'hameçon
	return n


# --- Les prises --------------------------------------------------------------------------------

## Note une prise. Rend vrai si c'est la première de l'espèce, ou la plus belle.
static func note_catch(sp: String, grams: int) -> bool:
	var c: Dictionary = catches.get_or_add(sp, {"n": 0, "best": 0})
	c["n"] = int(c["n"]) + 1
	var best := grams > int(c["best"])
	if best:
		c["best"] = grams
	return best


static func caught(sp: String) -> int:
	return int(catches[sp]["n"]) if catches.has(sp) else 0


static func best(sp: String) -> int:
	return int(catches[sp]["best"]) if catches.has(sp) else 0


static func to_dict() -> Dictionary:
	return {"bait": bait, "catches": catches.duplicate(true), "broken": broken, "knots": knots, "hoppers": hoppers.duplicate()}


static func from_dict(d) -> void:
	reset()
	if not d is Dictionary:
		return
	var b := str(d.get("bait", ""))
	bait = b if is_bait(b) else ""
	broken = d.get("broken") == true
	knots = clampi(int(d.get("knots", 0)), 0, KNOTS)
	if d.get("hoppers") is Dictionary:
		for k in d["hoppers"]:
			hoppers[str(k)] = float(d["hoppers"][k])
	if d.get("catches") is Dictionary:
		for sp: String in d["catches"]:
			var c = d["catches"][sp]
			if c is Dictionary and not FishDB.species(sp).is_empty():
				catches[sp] = {"n": int(c.get("n", 0)), "best": int(c.get("best", 0))}
