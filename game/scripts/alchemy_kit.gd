# version 0.5.0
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
## Intelligence (0) − 10 × (difficulté du composant + 2), jamais moins de 5 % (plancher validé par
## Antoine, Q46 : c'est la chance d'**apprendre**, le geste, lui, réussit toujours) ; une réussite fait connaître
## le composant le plus concentré de cette partie qu'on ignorait encore. Un jet par geste, même
## sur toute une pile *(proposé)*.
##
## **À la table d'alchimiste** (M4-5d, fiche § 2 et § 4, D-074 ; la première est dans la cuisine de
## l'Aberu, décor `alchemy_table`) : feu, alambic et cornue ajoutent trois gestes à ceux de la trousse, qui
## s'y font aussi sans elle (la table a son mortier et ses fioles *(proposé)*) :
## - **réduire** deux doses d'une teinture ou d'un extrait → une dose, ×2 puis 10 % de perte (5 %
##   pour un bon alchimiste ; Alchimie + Dextérité) : ×1,8 à 30 (une heure par dose obtenue) ;
## - **distiller** une teinture ou un extrait → un **extrait** du seul composant le plus concentré,
##   ×0,5 à ×0,9 selon Alchimie + Intelligence (30 + compétence + Intelligence, en pour cent : ×0,6
##   à 30), le reste part en résidu ; à égalité, rien ne se sépare (deux heures par dose) ;
## - **analyser** une partie déjà reconnue : l'exemplaire est **consommé**, réussi ou non ; jet sous
##   Alchimie + Intelligence + 30 (les instruments de la table) − 10 × difficulté, entre 10 et 95 %
##   *(proposé)* ; une réussite fait connaître le plus concentré des composants qu'on ignore
##   (une heure). Rien à apprendre (tout est connu, plante pas reconnue) : on ne gâche rien.
## M4-11a (Q51) : l'analyse **mesure** : elle cherche le plus concentré des composants qu'on n'a pas
## encore mesurés dans cette partie, connu ou non ; travailler une partie y fait retrouver, à peu
## près, les composants qu'on connaît déjà (`FloraBook.note_worked`).
## Pas d'échec qui brûle la fiole tant que C-1 n'est pas là *(proposé)*.
##
## **Refaire** (M4-5e, fiche § 4, D-077) : chaque geste note d'où vient ce qu'il donne
## (`Alchemy.note_origin`) ; une préparation réussie s'écrit au grimoire avec sa recette, que la
## table refait d'un coup (`redo`) : tous les gestes, dans l'ordre, avec les plantes du sac (pour
## chacune, la pile rangée la première qui en a assez : sèche, fraîche, puis la meilleure), autant
## de fois qu'il le faut pour une dose (réduire en demande deux) ; le temps de tous les gestes passe.
## Rien n'est pris s'il manque une plante *(proposé)*.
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
const REDUCE := "reduire"
const DISTILL := "distiller"
const ANALYZE := "analyser"
## Refaire une recette du grimoire, à la table (M4-5e) : ce n'est pas un geste de la règle, mais la
## fenêtre le range avec eux.
const REDO := "refaire"
## Ordre de la fenêtre : les gestes de la trousse, puis ceux de la table (M4-5d).
const GESTURES := [POUND, MACERATE, DECANT, MIX, DILUTE]
const TABLE_GESTURES := [REDUCE, DISTILL, ANALYZE]
const NAMES := {POUND: "Piler", MACERATE: "Macérer", DECANT: "Décanter", MIX: "Mélanger", DILUTE: "Diluer",
	REDUCE: "Réduire", DISTILL: "Distiller", ANALYZE: "Analyser", REDO: "Refaire"}
## Temps d'un geste, en heures de jeu (fiche § 2) ; l'analyse : une heure *(proposé)*.
const HOURS := {POUND: 1.0 / 6.0, MACERATE: 8.0, DECANT: 8.0, MIX: 1.0 / 12.0, DILUTE: 1.0 / 12.0,
	REDUCE: 1.0, DISTILL: 2.0, ANALYZE: 1.0}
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
## Table d'alchimiste (M4-5d) : Dextérité en attendant C-1 ; perte de la réduction, en pour cent,
## pour un débutant et pour un bon alchimiste (fiche § 2) ; rendement de la distillation.
const DEXTERITY := 0
const REDUCE_LOSS_MAX := 10
const REDUCE_LOSS_MIN := 5
const DISTILL_MIN := 50
const DISTILL_MAX := 90
## Analyse : ce que les instruments de la table ajoutent au jet, et ses bornes *(proposé)*.
const ANALYZE_BONUS := 30
const ANALYZE_MIN := 10
const ANALYZE_MAX := 95


## Les gestes qu'on peut faire : ceux de la trousse, et à la table ceux de la table en plus.
static func gestures(at_table := false) -> Array:
	return GESTURES + TABLE_GESTURES if at_table else GESTURES.duplicate()


static func is_table_gesture(g: String) -> bool:
	return TABLE_GESTURES.has(g)


## Perte de la réduction, en pour cent : 10 % à 30 (Alchimie + Dextérité), 5 % à 80 et plus.
static func reduce_loss_pct() -> int:
	return clampi(REDUCE_LOSS_MAX - (SKILL + DEXTERITY - 30) / 10, REDUCE_LOSS_MIN, REDUCE_LOSS_MAX)


## Rendement de la distillation, en pour cent : 30 + Alchimie + Intelligence, de 50 à 90.
static func distill_pct() -> int:
	return clampi(30 + SKILL + INTELLIGENCE, DISTILL_MIN, DISTILL_MAX)


## Chance, en pour cent, que l'analyse révèle `c`.
static func analyze_chance(c: String) -> int:
	var d := int(AlchemyDB.component(c).get("difficulty", 0))
	return clampi(SKILL + INTELLIGENCE + ANALYZE_BONUS - 10 * d, ANALYZE_MIN, ANALYZE_MAX)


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
		REDUCE:
			if not LIQUIDS.has(type):
				res["why"] = "On ne réduit qu'une teinture ou un extrait."
				return res
			# ×2 puis la perte : deux doses en donnent une
			_add(res["out"], Alchemy.make_prep(type, scaled(ca, 2 * (100 - reduce_loss_pct()))), n)
			_add(res["use"], a, 2 * n)
		DISTILL:
			if not LIQUIDS.has(type):
				res["why"] = "On ne distille qu'une teinture ou un extrait."
				return res
			var ids := Alchemy.sorted_ids(ca)
			if ids.size() < 2:
				res["why"] = "Il n'y a qu'un composant : rien à séparer."
				return res
			if int(ca[ids[0]]) == int(ca[ids[1]]):
				res["why"] = "Les deux plus forts sont à égalité : rien ne se sépare."
				return res
			_add(res["out"], Alchemy.make_prep("extrait", {ids[0]: scale(int(ca[ids[0]]), distill_pct())}), n)
			_add(res["use"], a, n)
		ANALYZE:
			if not is_raw(a):
				res["why"] = "On n'analyse qu'une plante cueillie."
				return res
			if Botany.is_unknown_item(a):
				res["why"] = "Il faudrait d'abord savoir quelle plante c'est."
				return res
			var c := analysis_component(a)
			if c.is_empty():
				res["why"] = "Je connais déjà tout ce qu'elle contient."
				return res
			n = 1  # une analyse à la fois : on regarde le résultat avant d'en gâcher une autre
			res["chance"] = analyze_chance(c)
			_add(res["use"], a, 1)
		_:
			res["why"] = "Geste inconnu."
			return res
	res["ok"] = true
	res["hours"] = float(HOURS[g]) * (1 if PARALLEL.has(g) else n)
	res["n"] = n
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
## s'il manque la trousse (ou la table, `at_table`) ou si le sac n'a pas assez de doses.
## `learnt` : le composant révélé par l'analyse ou la leçon ("" sinon) ; `noted` : ceux qu'on
## connaissait et qu'on retrouve dans cette partie.
static func perform(inv: Inventory, g: String, a: String, b := "", n := 1, at_table := false) -> Dictionary:
	var res := preview(g, a, b, n)
	if not res["ok"]:
		return res
	if is_table_gesture(g) and not at_table:
		res["ok"] = false
		res["why"] = "Il me faudrait une table d'alchimiste."
		return res
	if not at_table and not has_kit(inv):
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
	res["noted"] = []
	_note_origins(g, a, b, res["out"])
	if g == ANALYZE:
		var found := analysis_component(a)
		if Botany.check(int(res["chance"])):
			Alchemy.learn(found, "analyse")
			Books.learn(FloraBook.component_line(a, found), Books.EXACT, "analyse")
			res["learnt"] = found
		return res
	if is_table_gesture(g):
		return res  # réduire et distiller travaillent des préparations : pas de leçon
	var c := lesson_component(a)
	if not c.is_empty() and Botany.check(lesson_chance(c)) and Alchemy.learn(c, "geste"):
		res["learnt"] = c
	if is_raw(a):
		res["noted"] = FloraBook.note_worked(a).filter(func(x: String) -> bool: return x != res["learnt"])
	return res


## Recette de la `k`-ième sortie du geste `g` sur `a` (et `b`) ; {} si on ne sait pas d'où ils viennent.
static func out_node(g: String, a: String, b := "", k := 0) -> Dictionary:
	var node := {"g": g, "a": Alchemy.origin(a)}
	if g == ANALYZE or node["a"].is_empty():
		return {}
	if not b.is_empty():
		node["b"] = Alchemy.origin(b)
		if node["b"].is_empty():
			return {}
	if k > 0:
		node["o"] = k
	return node


## Note la recette de chaque préparation obtenue (M4-5e), si on sait d'où viennent `a` (et `b`).
static func _note_origins(g: String, a: String, b: String, outs: Array) -> void:
	var nodes := range(outs.size()).map(func(k: int) -> Dictionary: return out_node(g, a, b, k))
	for k in outs.size():  # après coup : une sortie peut avoir la clé de l'entrée
		Alchemy.note_origin(str(outs[k]["key"]), nodes[k])


# --- Refaire (M4-5e) -------------------------------------------------------------------------

## Ce que demande la recette `node` pour `n` doses : {ok, why, need: {objet: nombre}, pick: {objet:
## clé de pile}, hours, type}. `pick` dit quelle pile du sac servira pour chaque plante.
static func redo_plan(inv: Inventory, node: Dictionary, n := 1) -> Dictionary:
	var res := {"ok": false, "why": "", "need": {}, "pick": {}, "hours": 0.0, "type": Alchemy.node_type(node)}
	node = Alchemy.clean_node(node)
	if node.is_empty() or node.has("i"):
		res["why"] = "Je ne sais pas refaire ça."
		return res
	res["hours"] = _plan(node, n, res["need"])
	var missing: PackedStringArray = []
	for id: String in res["need"]:
		var k := best_stack(inv, id, int(res["need"][id]))
		if k.is_empty():
			missing.append("%s (%d)" % [ItemDB.name_of(id).to_lower(), int(res["need"][id])])
		else:
			res["pick"][id] = k
	if not missing.is_empty():
		res["why"] = "Il me manque : %s." % ", ".join(missing)
		return res
	res["ok"] = true
	return res


## Doses à faire d'un geste pour en avoir `n` : réduire en use deux pour une ; mélanger et diluer
## en donnent deux pour une.
static func _batches(g: String, n: int) -> int:
	return (n + 1) / 2 if g == MIX or g == DILUTE else n


## Doses de `a` que demande un geste fait `batches` fois.
static func _input_need(g: String, batches: int) -> int:
	return 2 * batches if g == REDUCE else batches


## Ajoute à `need` les plantes de `node` pour `n` doses ; rend les heures de tous ses gestes.
static func _plan(node: Dictionary, n: int, need: Dictionary) -> float:
	if node.has("i"):
		need[node["i"]] = int(need.get(node["i"], 0)) + n
		return 0.0
	var g := str(node["g"])
	var batches := _batches(g, n)
	var h := float(HOURS[g]) * (1 if PARALLEL.has(g) else batches)
	h += _plan(node["a"], _input_need(g, batches), need)
	if node.has("b"):
		h += _plan(node["b"], batches, need)
	return h


## Pile de l'objet `id` qui servira : la première dans l'ordre du sac qui en a au moins `n`.
static func best_stack(inv: Inventory, id: String, n: int) -> String:
	var counts := {}
	for e: Dictionary in inv.entries():
		if ItemState.base(e["id"]) == id:
			counts[e["id"]] = int(counts.get(e["id"], 0)) + int(e["count"])
	for k: String in ItemState.sort_keys(counts.keys()):
		if int(counts[k]) >= n:
			return k
	return ""


## Refait la recette `node` à la table : une dose (au moins) de sa préparation. Rend {ok, why, key,
## n, hours, learnt: [composants appris en route]}.
static func redo(inv: Inventory, node: Dictionary) -> Dictionary:
	var plan := redo_plan(inv, node)
	var res := {"ok": false, "why": plan["why"], "key": "", "n": 0, "hours": 0.0, "learnt": []}
	if not plan["ok"]:
		return res
	var h0 := Plants.now()
	var made := _make(inv, Alchemy.clean_node(node), 1, plan["pick"], res)
	res["hours"] = Plants.now() - h0
	if made.is_empty():
		if str(res["why"]).is_empty():
			res["why"] = "Ça n'a pas donné la même chose."
		return res
	res["ok"] = true
	res["key"] = made
	return res


static func _make(inv: Inventory, node: Dictionary, n: int, pick: Dictionary, res: Dictionary) -> String:
	if node.has("i"):
		return str(pick.get(node["i"], ""))
	var g := str(node["g"])
	var batches := _batches(g, n)
	var a := _make(inv, node["a"], _input_need(g, batches), pick, res)
	if a.is_empty():
		return ""
	var b := ""
	if node.has("b"):
		b = _make(inv, node["b"], batches, pick, res)
		if b.is_empty():
			return ""
	var r := perform(inv, g, a, b, batches, true)
	if not r["ok"]:
		res["why"] = str(r["why"])
		return ""
	if not str(r.get("learnt", "")).is_empty():
		res["learnt"].append(r["learnt"])
	var o := int(node.get("o", 0))
	if o >= r["out"].size():
		return ""
	var key := str(r["out"][o]["key"])
	if Alchemy.components_of(key).is_empty():
		res["why"] = "Il ne reste rien de bon."
		return ""
	res["n"] = int(r["out"][o]["n"])
	return key


## Composant qu'un geste sur `a` peut apprendre : le plus concentré qu'on ignore d'une partie
## déjà reconnue ; "" pour une préparation, une plante inconnue ou une partie tout apprise.
static func lesson_component(a: String) -> String:
	if not is_raw(a) or Botany.is_unknown_item(a):
		return ""
	for c: String in Alchemy.sorted_ids(Alchemy.components_of(a)):
		if not Alchemy.is_known(c):
			return c
	return ""


## Composant que l'analyse de `a` cherche : le plus concentré qu'on n'a pas encore mesuré dans cette
## partie ; "" si la plante n'est pas reconnue ou si tout est mesuré.
static func analysis_component(a: String) -> String:
	if not is_raw(a) or Botany.is_unknown_item(a):
		return ""
	for c: String in Alchemy.sorted_ids(Alchemy.components_of(a)):
		if Alchemy.precision(a, c) != Books.EXACT:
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
