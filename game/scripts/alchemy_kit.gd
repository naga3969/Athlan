# version 0.2.0
class_name AlchemyKit
extends RefCounted
## La trousse d'alchimiste et ses gestes (M4-5b, `docs/mecaniques/alchimiste.md` § 2, D-072).
##
## La trousse (mortier, pilon, fioles) se porte dans le sac : partout, on peut
## - **piler** une partie cueillie → une **pâte**, tous ses composants sans perte (10 min) ;
## - **macérer** une partie cueillie → une **teinture**, tous ses composants ×0,8 (une nuit, 8 h) ;
## - **décanter** une teinture → un **extrait** (le composant le plus concentré ×0,6, mêlé d'un
##   quart de chacun des autres) et une teinture du **reste** (les autres, à leur concentration) ;
##   quand les deux plus concentrés sont à égalité, rien ne se sépare (une nuit, 8 h) ;
## - **mélanger** deux préparations, une dose de chacune → deux doses à la moyenne (5 min) ; pas
##   encore de réactions (fiche § 7, Q38) ;
## - **diluer** une teinture ou un extrait → deux doses à la moitié (5 min).
##
## Les concentrations sont en dixièmes de Ȼ (comme `Alchemy`) ; chaque calcul arrondit au dixième
## le plus proche, la moitié vers le bas (Ȼ 0,05 → 0) : ce qui tombe sous Ȼ 0,1 disparaît, et
## diluer sans fin finit par ne plus rien laisser *(proposé)*.
##
## Faire un geste sur **toute une pile** d'un coup (touche R de la fenêtre) : piler, mélanger et
## diluer prennent leur temps pour chaque dose ; macérer et décanter, une seule nuit pour toutes
## les fioles, qui reposent côte à côte *(proposé)*. L'eau (pour macérer, diluer) et les fioles
## vides ne se comptent pas encore *(proposé)*.
##
## **Apprendre en travaillant** (Antoine, Q41 ; fiche § 4) : un geste fait sur une partie **déjà
## reconnue** (piler, macérer) est aussi une petite leçon : jet de 1 à 100 sous Alchimie (30) +
## Intelligence (0) − 10 × (difficulté du composant + 2), jamais moins de 5 % *(proposé : sans ce
## plancher, tout composant de difficulté 1 ou plus serait impossible à apprendre à 30, Q46)* ; une réussite fait connaître
## le composant le plus concentré de cette partie qu'on ignorait encore. Un jet par geste, même
## sur toute une pile *(proposé)*.
##
## Ici, rien que la règle : `preview` dit ce qu'un geste donnerait (ou pourquoi il ne se fait
## pas), `perform` le fait dans un inventaire et fait passer le temps. La fenêtre est
## `AlchemyScreen`.

const KIT_ID := "trousse"

const POUND := "piler"
const MACERATE := "macerer"
const DECANT := "decanter"
const MIX := "melanger"
const DILUTE := "diluer"
## Ordre de la fenêtre.
const GESTURES := [POUND, MACERATE, DECANT, MIX, DILUTE]
const NAMES := {POUND: "Piler", MACERATE: "Macérer", DECANT: "Décanter", MIX: "Mélanger", DILUTE: "Diluer"}
## Temps d'un geste, en heures de jeu (fiche § 2).
const HOURS := {POUND: 1.0 / 6.0, MACERATE: 8.0, DECANT: 8.0, MIX: 1.0 / 12.0, DILUTE: 1.0 / 12.0}
## Gestes dont le temps ne se multiplie pas par le nombre de doses : les fioles reposent ensemble.
const PARALLEL := [MACERATE, DECANT]
## Facteurs, en pour cent (fiche § 2).
const MACERATE_PCT := 80
const DECANT_TOP_PCT := 60
const DECANT_REST_PCT := 25
const DILUTE_PCT := 50

const LIQUIDS := ["teinture", "extrait"]
## Apprendre en travaillant (fiche § 4) : compétence et caractéristique en attendant C-1, et le
## malus de la leçon (en points de difficulté).
const SKILL := 30
const INTELLIGENCE := 0
const LESSON_MALUS := 2
## Chance minimale d'une leçon, en pour cent (Q46).
const LESSON_MIN := 5


## Le héros a-t-il une trousse (dans un sac ou en main) ?
static func has_kit(inv: Inventory) -> bool:
	return inv.count(KIT_ID) > 0 or inv.slot_of(KIT_ID) != ""


## Une partie cueillie (ou un autre ingrédient) qui porte des composants : on peut la piler ou la
## macérer. Une préparation n'en est pas une.
static func is_raw(key: String) -> bool:
	if not ItemDB.has(key) or Alchemy.is_prep(key):
		return false
	return not (ItemDB.item(key).get("components", {}) as Dictionary).is_empty()


## Ce que la trousse peut travailler : une partie à composants, ou une préparation.
static func is_workable(key: String) -> bool:
	return is_raw(key) or (ItemDB.has(key) and Alchemy.is_prep(key))


## `t` dixièmes × `pct` %, arrondi au plus proche, la moitié vers le bas.
static func scale(t: int, pct: int) -> int:
	return maxi(0, (t * pct + 49) / 100)


static func scaled(comps: Dictionary, pct: int) -> Dictionary:
	var out := {}
	for c: String in comps:
		var v := scale(int(comps[c]), pct)
		if v > 0:
			out[c] = v
	return out


## Ce que donne le geste `g` sur une dose de `a` (et une de `b` pour mélanger) :
## {ok, why, out: [{key, n}], use: [{key, n}], hours}. `why` dit pourquoi le geste ne se fait pas
## (ok = false) ; `n` = nombre de doses traitées d'un coup (une pile entière : R).
static func preview(g: String, a: String, b := "", n := 1) -> Dictionary:
	var res := {"ok": false, "why": "", "out": [], "use": [], "hours": 0.0}
	if a.is_empty() or not ItemDB.has(a):
		res["why"] = "Rien à travailler."
		return res
	n = maxi(1, n)
	var ca := Alchemy.components_of(a)
	var type := ItemState.base(a)
	match g:
		POUND, MACERATE:
			if not is_raw(a):
				res["why"] = "On ne %s qu'une plante cueillie." % ("pile" if g == POUND else "macère")
				return res
			if g == POUND:
				_add(res["out"], Alchemy.make_prep("pate", ca), n)
			else:
				_add(res["out"], Alchemy.make_prep("teinture", scaled(ca, MACERATE_PCT)), n)
			_add(res["use"], a, n)
		DECANT:
			if type != "teinture":
				res["why"] = "On ne décante qu'une teinture."
				return res
			var ids := Alchemy.sorted_ids(ca)
			if ids.size() < 2:
				res["why"] = "Il n'y a qu'un composant : rien à séparer."
				return res
			if int(ca[ids[0]]) == int(ca[ids[1]]):
				res["why"] = "Les deux plus forts sont à égalité : rien ne se sépare."
				return res
			var top: String = ids[0]
			var ext := {top: scale(int(ca[top]), DECANT_TOP_PCT)}
			var rest := {}
			for c: String in ids.slice(1):
				ext[c] = scale(int(ca[c]), DECANT_REST_PCT)
				rest[c] = int(ca[c])
			_add(res["out"], Alchemy.make_prep("extrait", ext), n)
			_add(res["out"], Alchemy.make_prep("teinture", rest), n)
			_add(res["use"], a, n)
		MIX:
			if not Alchemy.is_prep(a):
				res["why"] = "On ne mélange que des préparations."
				return res
			if b.is_empty():
				res["why"] = "Avec quoi ? Choisis une seconde préparation."
				return res
			if not ItemDB.has(b) or not Alchemy.is_prep(b):
				res["why"] = "On ne mélange que des préparations."
				return res
			if a == b:
				res["why"] = "C'est la même préparation."
				return res
			var cb := Alchemy.components_of(b)
			var mix := {}
			for c: String in ca:
				mix[c] = int(ca[c])
			for c: String in cb:
				mix[c] = int(mix.get(c, 0)) + int(cb[c])
			_add(res["out"], Alchemy.make_prep(mix_type(type, ItemState.base(b)), scaled(mix, 50)), 2 * n)
			_add(res["use"], a, n)
			_add(res["use"], b, n)
		DILUTE:
			if not LIQUIDS.has(type):
				res["why"] = "On ne dilue qu'une teinture ou un extrait."
				return res
			_add(res["out"], Alchemy.make_prep(type, scaled(ca, DILUTE_PCT)), 2 * n)
			_add(res["use"], a, n)
		_:
			res["why"] = "Geste inconnu."
			return res
	res["ok"] = true
	res["hours"] = float(HOURS[g]) * (1 if PARALLEL.has(g) else n)
	return res


## Type d'un mélange : une pâte reste une pâte (on y incorpore le liquide) ; deux extraits donnent
## un extrait ; sinon une teinture *(proposé)*.
static func mix_type(ta: String, tb: String) -> String:
	if ta == "pate" or tb == "pate":
		return "pate"
	if ta == "extrait" and tb == "extrait":
		return "extrait"
	return "teinture"


static func _add(list: Array, key: String, n: int) -> void:
	list.append({"key": key, "n": n})


## Fait le geste dans `inv` : retire ce qu'il use, ajoute ce qu'il donne, fait passer le temps.
## Rend le résultat de `preview`, avec ok = false (et rien de changé) si le geste ne se fait pas,
## s'il manque la trousse ou si le sac n'a pas assez de doses.
static func perform(inv: Inventory, g: String, a: String, b := "", n := 1) -> Dictionary:
	var res := preview(g, a, b, n)
	if not res["ok"]:
		return res
	if not has_kit(inv):
		res["ok"] = false
		res["why"] = "Il me faudrait ma trousse."
		return res
	for u: Dictionary in res["use"]:
		if inv.count(u["key"]) < int(u["n"]):
			res["ok"] = false
			res["why"] = "Je n'en ai pas assez."
			return res
	for u: Dictionary in res["use"]:
		inv.remove(u["key"], int(u["n"]))
	for o: Dictionary in res["out"]:
		var key: String = o["key"]
		if Alchemy.components_of(key).is_empty():
			continue  # une fiole où il ne reste rien : on la vide
		inv.add(key, int(o["n"]))
	pass_time(float(res["hours"]))
	res["learnt"] = ""
	var c := lesson_component(a)
	if not c.is_empty() and Botany.roll() <= lesson_chance(c) and Alchemy.learn(c, "geste"):
		res["learnt"] = c
	return res


## Composant qu'un geste sur `a` peut apprendre : le plus concentré qu'on ignore d'une partie
## déjà reconnue ; "" pour une préparation, une plante inconnue ou une partie tout apprise.
static func lesson_component(a: String) -> String:
	if not is_raw(a) or Botany.is_unknown_item(a):
		return ""
	for c: String in Alchemy.sorted_ids(Alchemy.components_of(a)):
		if not Alchemy.is_known(c):
			return c
	return ""


## Chance, en pour cent, d'apprendre `c` en travaillant.
static func lesson_chance(c: String) -> int:
	var d := int(AlchemyDB.component(c).get("difficulty", 0))
	return clampi(SKILL + INTELLIGENCE - 10 * (d + LESSON_MALUS), LESSON_MIN, 100)


## Fait passer `h` heures de jeu : l'horloge de la carte, ou l'heure des tests.
static func pass_time(h: float) -> void:
	if Plants.clock != null and is_instance_valid(Plants.clock):
		Plants.clock.advance(h)
	else:
		Plants.manual_now += h


## « 10 min », « 5 min », « 8 h », « 1 h 20 ».
static func format_hours(h: float) -> String:
	var m := int(round(h * 60.0))
	if m < 60:
		return "%d min" % m
	if m % 60 == 0:
		return "%d h" % (m / 60)
	return "%d h %02d" % [m / 60, m % 60]
