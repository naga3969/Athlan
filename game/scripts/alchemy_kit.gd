# version 0.7.0
class_name AlchemyKit
extends RefCounted
## Les gestes de l'alchimie, en trois phases (M4-12, `docs/mecaniques/alchimie-trois-phases.md`,
## D-084, D-085 ; ils remplacent ceux de M4-5b et M4-5d).
##
## **1. Réduire** une partie cueillie en **extrait** :
## - **piler** → 1 dose, tous les composants, sans perte (10 min) ;
## - **presser** un fruit → 2 doses, ×0,6 (10 min) ;
## - **macérer** → 1 dose, ×0,8, sans les **traces** (Ȼ 0,25 et moins au grand livre), qui restent dans
##   la plante (une nuit, 8 h).
## **2. Travailler** l'extrait :
## - **mélanger** deux extraits, une dose de chacun → 2 doses à la moyenne (5 min) ;
## - **distiller** → **deux** extraits : le composant le plus fort seul, ×0,5 à ×0,9 selon Alchimie +
##   Intelligence (×0,6 à 30), et le reste ×0,7 ; à égalité, rien ne se sépare (2 h par dose) ;
## - **calciner** → le même extrait sans son composant le plus fort, détruit (à égalité, les deux) ; le
##   reste intact (30 min) ;
## - **concentrer** deux doses → une, ×2 puis 10 % de perte, 5 % pour un bon alchimiste (1 h) ;
## - **conjoindre** (M4-12d, D-086) : deux composants du même extrait, à Ȼ 0,5 au moins chacun et
##   faits l'un pour l'autre (`game/alchimie/conjonctions.txt`), disparaissent à parts égales et en
##   donnent un troisième, en même quantité (2 h par dose). S'il y a plusieurs unions possibles, celle
##   qui donne le plus se fait. Rien de prévu : l'extrait reste tel quel, seul le temps est perdu.
##   Tant qu'on n'a pas essayé, l'aperçu ne dit rien (`unsure`) ; une union trouvée fait connaître ses
##   trois composants *(proposé)* ; des paires déjà essayées pour rien ne se retentent pas.
## **3. Mettre en base** (`BIND`) : une dose d'extrait et une dose de base → 1, 2 ou 3 doses de pâte, de
## potion ou d'huile ; la concentration est multipliée par la **force** de la base et divisée par le
## nombre de doses (5 min). La **durée** de la base joue quand on en use (`Body.dose_hours`). Une
## préparation finie ne se travaille plus.
##
## **Où** (Antoine, INBOX du 2026-12-30) : sur soi, avec la **trousse** (mortier, linge, fioles), le
## minimum : piler, presser, mélanger, mettre en base. Ce qui demande un feu, un alambic ou un
## creuset se fait à la **table d'alchimiste** (plus tard aussi au campement), qui fait aussi le reste.
##
## Les concentrations sont en dixièmes de Ȼ (comme `Alchemy`) ; chaque calcul arrondit au dixième
## le plus proche, la moitié vers le bas : ce qui tombe sous Ȼ 0,1 disparaît *(proposé)*.
##
## Faire un geste sur **toute une pile** d'un coup (touche R de la fenêtre) : chaque dose prend son
## temps, sauf macérer, une seule nuit pour toutes les fioles *(proposé)*.
##
## **Apprendre en travaillant** (Antoine, Q41 ; fiche § 6) : un geste fait sur une partie
## **déjà reconnue** (piler, presser, macérer) est aussi une petite leçon : jet de 1 à 100 sous
## Alchimie (30) + Intelligence (0) − 10 × (difficulté du composant + 2), jamais moins de 5 % (Q46) ;
## une réussite fait connaître le composant le plus concentré de cette partie qu'on ignorait encore.
## Un jet par geste, même sur toute une pile *(proposé)*.
##
## **Analyser** (à la table, M4-5d) une partie déjà reconnue : l'exemplaire est **consommé**, réussi ou
## non ; jet sous Alchimie + Intelligence + 30 − 10 × difficulté, entre 10 et 95 % (Q48) ; une
## réussite **mesure** (Q51) le plus concentré des composants qu'on n'a pas encore mesurés dans cette
## partie (une heure). Rien à apprendre : on ne gâche rien.
##
## **Refaire** (M4-5e, D-077) : chaque geste note d'où vient ce qu'il donne (`Alchemy.note_origin`) ;
## une préparation réussie s'écrit au grimoire avec sa recette, base comprise, que la table refait
## d'un coup (`redo`) avec les plantes et les bases du sac ; rien n'est pris s'il en manque une.
##
## Ici, rien que la règle : `preview` dit ce qu'un geste donnerait (ou pourquoi il ne se fait
## pas), `perform` le fait dans un inventaire et fait passer le temps. La fenêtre est
## `AlchemyScreen`.

const KIT_ID := "trousse"

const POUND := "piler"
const PRESS := "presser"
const MACERATE := "macerer"
const MIX := "melanger"
const DISTILL := "distiller"
const CALCINE := "calciner"
const REDUCE := "concentrer"
const CONJOIN := "conjoindre"
const BIND := "lier"
const ANALYZE := "analyser"
## Refaire une recette du grimoire, à la table (M4-5e) : ce n'est pas un geste de la règle, mais la
## fenêtre le range avec eux.
const REDO := "refaire"
## Ordre de la fenêtre : les gestes de la trousse, puis ceux de la table.
const GESTURES := [POUND, PRESS, MIX, BIND]
const TABLE_GESTURES := [MACERATE, DISTILL, CALCINE, REDUCE, CONJOIN, ANALYZE]
const NAMES := {POUND: "Piler", PRESS: "Presser", MACERATE: "Macérer", MIX: "Mélanger", DISTILL: "Distiller",
	CALCINE: "Calciner", REDUCE: "Concentrer", CONJOIN: "Conjoindre", BIND: "Mettre en base", ANALYZE: "Analyser", REDO: "Refaire"}
## Gestes qui demandent un second ingrédient : un autre extrait, ou une base.
const PAIRED := [MIX, BIND]
## Temps d'un geste, en heures de jeu ; l'analyse : une heure *(proposé)*.
const HOURS := {POUND: 1.0 / 6.0, PRESS: 1.0 / 6.0, MACERATE: 8.0, MIX: 1.0 / 12.0, DISTILL: 2.0,
	CALCINE: 0.5, REDUCE: 1.0, CONJOIN: 2.0, BIND: 1.0 / 12.0, ANALYZE: 1.0}
## Gestes dont le temps ne se multiplie pas par le nombre de doses : les fioles reposent ensemble.
const PARALLEL := [MACERATE]
## Facteurs, en pour cent (fiche § 1 et § 2).
const PRESS_PCT := 60
const MACERATE_PCT := 80
const DISTILL_REST_PCT := 70
## Concentration du grand livre, en centièmes de Ȼ, sous laquelle un composant n'est qu'une trace :
## macérer la laisse dans la plante.
const TRACE := 25
## Concentration, en dixièmes de Ȼ, qu'il faut à chacun des deux composants pour s'unir.
const CONJOIN_MIN := 5
## Ce qu'on peut tirer d'une dose d'extrait en la mettant en base.
const MAX_DOSES := 3

## Apprendre en travaillant (fiche § 6) : compétence et caractéristique en attendant C-1, et le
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


## Ce qui se montre dans la fenêtre : une partie à composants, ou une préparation.
static func is_workable(key: String) -> bool:
	return is_raw(key) or (ItemDB.has(key) and Alchemy.is_prep(key))


static func is_extract(key: String) -> bool:
	return ItemDB.has(key) and ItemState.base(key) == Alchemy.EXTRACT


## Un fruit, une baie : ce qu'on peut presser.
static func is_juicy(key: String) -> bool:
	return is_raw(key) and str(PlantDB.species_of_item(ItemState.base(key)).get("part", "")) == "fruit"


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


## Ce que donne le geste `g` sur une dose de `a` (et une de `b` pour mélanger ou mettre en base, dont
## on tire `doses` doses) : {ok, why, out: [{key, n}], use: [{key, n}], hours}. `why` dit pourquoi le
## geste ne se fait pas (ok = false) ; `n` = nombre de doses traitées d'un coup (une pile entière : R).
static func preview(g: String, a: String, b := "", n := 1, doses := 1) -> Dictionary:
	var res := {"ok": false, "why": "", "out": [], "use": [], "hours": 0.0}
	if a.is_empty() or not ItemDB.has(a):
		res["why"] = "Rien à travailler."
		return res
	n = maxi(1, n)
	var ca := Alchemy.components_of(a)
	match g:
		POUND, PRESS, MACERATE:
			if not is_raw(a):
				res["why"] = "On ne %s qu'une plante cueillie." % {POUND: "pile", PRESS: "presse", MACERATE: "macère"}[g]
				return res
			if g == PRESS and not is_juicy(a):
				res["why"] = "On ne presse qu'un fruit ou des baies."
				return res
			var got := ca
			if g == PRESS:
				got = scaled(ca, PRESS_PCT)
			elif g == MACERATE:
				var raw: Dictionary = ItemDB.item(a)["components"]
				got = scaled(ca, MACERATE_PCT)
				for c: String in raw:
					if int(raw[c]) <= TRACE:
						got.erase(c)
				if got.is_empty():
					res["why"] = "Il n'en sortirait rien : elle n'a que des traces."
					return res
			_add(res["out"], Alchemy.make_prep(Alchemy.EXTRACT, got), 2 * n if g == PRESS else n)
			_add(res["use"], a, n)
		MIX:
			if not is_extract(a):
				res["why"] = _only_extract(a, "mélange")
				return res
			if b.is_empty():
				res["why"] = "Avec quoi ? Choisis un second extrait."
				return res
			if not is_extract(b):
				res["why"] = _only_extract(b, "mélange")
				return res
			if a == b:
				res["why"] = "C'est le même extrait."
				return res
			var cb := Alchemy.components_of(b)
			var mix := {}
			for c: String in ca:
				mix[c] = int(ca[c])
			for c: String in cb:
				mix[c] = int(mix.get(c, 0)) + int(cb[c])
			_add(res["out"], Alchemy.make_prep(Alchemy.EXTRACT, scaled(mix, 50)), 2 * n)
			_add(res["use"], a, n)
			_add(res["use"], b, n)
		REDUCE:
			if not is_extract(a):
				res["why"] = _only_extract(a, "concentre")
				return res
			# ×2 puis la perte : deux doses en donnent une
			_add(res["out"], Alchemy.make_prep(Alchemy.EXTRACT, scaled(ca, 2 * (100 - reduce_loss_pct()))), n)
			_add(res["use"], a, 2 * n)
		DISTILL, CALCINE:
			if not is_extract(a):
				res["why"] = _only_extract(a, "distille" if g == DISTILL else "calcine")
				return res
			var ids := Alchemy.sorted_ids(ca)
			if ids.size() < 2:
				res["why"] = "Il n'y a qu'un composant : %s." % ("rien à séparer" if g == DISTILL else "il ne resterait rien")
				return res
			var top := int(ca[ids[0]])
			var rest := {}
			for c: String in ids:
				if int(ca[c]) < top:
					rest[c] = int(ca[c])
			if g == DISTILL:
				if int(ca[ids[1]]) == top:
					res["why"] = "Les deux plus forts sont à égalité : rien ne se sépare."
					return res
				_add(res["out"], Alchemy.make_prep(Alchemy.EXTRACT, {ids[0]: scale(top, distill_pct())}), n)
				_add(res["out"], Alchemy.make_prep(Alchemy.EXTRACT, scaled(rest, DISTILL_REST_PCT)), n)
			else:
				if rest.is_empty():
					res["why"] = "Ils sont tous à égalité : il ne resterait rien."
					return res
				_add(res["out"], Alchemy.make_prep(Alchemy.EXTRACT, rest), n)
			_add(res["use"], a, n)
		CONJOIN:
			if not is_extract(a):
				res["why"] = _only_extract(a, "conjoint")
				return res
			var pairs := conjoinable_pairs(ca)
			if pairs.is_empty():
				res["why"] = "Il faut deux composants à Ȼ 0,5 au moins, dans le même extrait."
				return res
			var cj := best_conjunction(ca)
			if cj.is_empty() and pairs.all(func(p: Array) -> bool: return Alchemy.pair_tried(p[0], p[1])):
				res["why"] = "J'ai déjà essayé : ils ne s'unissent pas."
				return res
			res["conjunction"] = cj
			res["unsure"] = cj.is_empty() or not Alchemy.pair_united(cj["a"], cj["b"])
			_add(res["out"], a if cj.is_empty() else Alchemy.make_prep(Alchemy.EXTRACT, conjoined(ca, cj)), n)
			_add(res["use"], a, n)
		BIND:
			if not is_extract(a):
				res["why"] = _only_extract(a, "met en base")
				return res
			if b.is_empty():
				res["why"] = "Dans quoi ? Choisis une base."
				return res
			var info := Alchemy.base_info(b)
			if info.is_empty():
				res["why"] = "Ce n'est pas une base."
				return res
			doses = clampi(doses, 1, MAX_DOSES)
			_add(res["out"], Alchemy.make_prep(info["type"], based(ca, int(info["force_pct"]), doses), b), doses * n)
			_add(res["use"], a, n)
			_add(res["use"], b, n)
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


## Les paires de composants assez concentrés pour s'unir, du plus fort au plus faible.
static func conjoinable_pairs(comps: Dictionary) -> Array:
	var strong := Alchemy.sorted_ids(comps).filter(func(c: String) -> bool: return int(comps[c]) >= CONJOIN_MIN)
	var out: Array = []
	for i in strong.size():
		for j in range(i + 1, strong.size()):
			out.append([strong[i], strong[j]])
	return out


## La conjonction qui se fait dans `comps` : celle qui donne le plus, puis la première du fichier ; {}
## s'il n'y en a pas.
static func best_conjunction(comps: Dictionary) -> Dictionary:
	var best := {}
	var most := CONJOIN_MIN - 1
	for cj: Dictionary in AlchemyDB.conjunctions():
		var m := mini(int(comps.get(cj["a"], 0)), int(comps.get(cj["b"], 0)))
		if m > most:
			most = m
			best = cj
	return best


## `comps` après la conjonction `cj` : les deux perdent autant l'un que l'autre, le troisième le gagne.
static func conjoined(comps: Dictionary, cj: Dictionary) -> Dictionary:
	var out := comps.duplicate()
	var m := mini(int(comps.get(cj["a"], 0)), int(comps.get(cj["b"], 0)))
	out[cj["a"]] = int(comps.get(cj["a"], 0)) - m
	out[cj["b"]] = int(comps.get(cj["b"], 0)) - m
	out[cj["gives"]] = int(comps.get(cj["gives"], 0)) + m
	return out


## Pourquoi `key` ne se travaille pas comme un extrait.
static func _only_extract(key: String, verb: String) -> String:
	if Alchemy.is_final(key):
		return "C'est déjà en base : ça ne se travaille plus."
	return "On ne %s qu'un extrait : il faut d'abord réduire la plante." % verb


## Concentrations de `comps` mises dans une base de force `force_pct`, réparties en `doses` doses.
## Un seul arrondi, la moitié vers le bas.
static func based(comps: Dictionary, force_pct: int, doses: int) -> Dictionary:
	var out := {}
	for c: String in comps:
		var v := (int(comps[c]) * force_pct + 50 * doses - 1) / (100 * doses)
		if v > 0:
			out[c] = v
	return out


static func _add(list: Array, key: String, n: int) -> void:
	list.append({"key": key, "n": n})


## Fait le geste dans `inv` : retire ce qu'il use, ajoute ce qu'il donne, fait passer le temps.
## Rend le résultat de `preview`, avec ok = false (et rien de changé) si le geste ne se fait pas,
## s'il manque la trousse (ou la table, `at_table`) ou si le sac n'a pas assez de doses.
## `learnt` : le composant révélé par l'analyse ou la leçon ("" sinon) ; `noted` : ceux qu'on
## connaissait et qu'on retrouve dans cette partie. Conjoindre : `conjunction` dit l'union qui s'est
## faite ({} : aucune, l'extrait n'a pas bougé).
static func perform(inv: Inventory, g: String, a: String, b := "", n := 1, at_table := false, doses := 1) -> Dictionary:
	var res := preview(g, a, b, n, doses)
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
	if g == CONJOIN and (res["conjunction"] as Dictionary).is_empty():
		pass_time(float(res["hours"]))
		for p: Array in conjoinable_pairs(Alchemy.components_of(a)):
			Alchemy.note_pair(p[0], p[1], false)
		res["learnt"] = ""
		res["noted"] = []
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
	_note_origins(g, a, b, res["out"], doses)
	if g == CONJOIN:
		var cj: Dictionary = res["conjunction"]
		Alchemy.note_pair(cj["a"], cj["b"], true)
		for c: String in [cj["a"], cj["b"], cj["gives"]]:
			Alchemy.learn(c, "union")
		return res
	if g == ANALYZE:
		var found := analysis_component(a)
		if Botany.check(int(res["chance"])):
			Alchemy.learn(found, "analyse")
			Books.learn(FloraBook.component_line(a, found), Books.EXACT, "analyse")
			res["learnt"] = found
		return res
	var c := lesson_component(a)
	if not c.is_empty() and Botany.check(lesson_chance(c)) and Alchemy.learn(c, "geste"):
		res["learnt"] = c
	if is_raw(a):
		res["noted"] = FloraBook.note_worked(a).filter(func(x: String) -> bool: return x != res["learnt"])
	return res


## Recette de la `k`-ième sortie du geste `g` sur `a` (et `b`) ; {} si on ne sait pas d'où ils viennent.
static func out_node(g: String, a: String, b := "", k := 0, doses := 1) -> Dictionary:
	var node := {"g": g, "a": Alchemy.origin(a)}
	if g == ANALYZE or node["a"].is_empty():
		return {}
	if not b.is_empty():
		node["b"] = Alchemy.origin(b)
		if node["b"].is_empty():
			return {}
	if k > 0:
		node["o"] = k
	if g == BIND and doses > 1:
		node["d"] = doses
	return node


## Note la recette de chaque préparation obtenue (M4-5e), si on sait d'où viennent `a` (et `b`).
static func _note_origins(g: String, a: String, b: String, outs: Array, doses := 1) -> void:
	var nodes := range(outs.size()).map(func(k: int) -> Dictionary: return out_node(g, a, b, k, doses))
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


## Fois qu'il faut faire le geste du nœud pour en avoir `n` doses : mélanger et presser en donnent
## deux, mettre en base autant qu'on en a tiré.
static func _batches(node: Dictionary, n: int) -> int:
	var each := 1
	match str(node["g"]):
		MIX, PRESS:
			each = 2
		BIND:
			each = int(node.get("d", 1))
	return (n + each - 1) / each


## Doses de `a` que demande un geste fait `batches` fois.
static func _input_need(g: String, batches: int) -> int:
	return 2 * batches if g == REDUCE else batches


## Ajoute à `need` les plantes et les bases de `node` pour `n` doses ; rend les heures de tous ses gestes.
static func _plan(node: Dictionary, n: int, need: Dictionary) -> float:
	if node.has("i"):
		need[node["i"]] = int(need.get(node["i"], 0)) + n
		return 0.0
	var g := str(node["g"])
	var batches := _batches(node, n)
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
	var batches := _batches(node, n)
	var a := _make(inv, node["a"], _input_need(g, batches), pick, res)
	if a.is_empty():
		return ""
	var b := ""
	if node.has("b"):
		b = _make(inv, node["b"], batches, pick, res)
		if b.is_empty():
			return ""
	var r := perform(inv, g, a, b, batches, true, int(node.get("d", 1)))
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
