# version 0.5.0
class_name Body
extends RefCounted
## Le corps du héros et ce qu'il a pris (M4-5c, D-073 ; M4-12, D-084, D-085 ;
## `docs/mecaniques/alchimie-trois-phases.md` § 3, § 4 et § 7).
##
## - **User d'une préparation** depuis le sac, une dose à la fois : on **boit** une potion, on
##   **applique** une pâte sur la peau, on **enduit** d'huile l'objet qu'on tient en main. Un extrait
##   ne sert pas tel quel : il lui faut une base.
## - **L'effet dépend de la base** (M4-12b) : chaque composant a ses seuils pour chacune des trois ;
##   parfois il ne fait rien (la Varbulle n'agit qu'en pâte, sur les yeux).
## - **Seuils** (Q38) : pour chaque composant, l'effet du **plus haut seuil atteint** agit ; sous le
##   premier seuil, rien.
## - **Durée** : une heure de jeu par dose (Q47), multipliée par la durée de la base (`dose_hours`) ;
##   une nouvelle dose du même composant garde la fin la plus lointaine et le plus haut seuil des
##   deux *(proposé)*. `status_lines` écrit l'état en cours et le temps restant.
## - **Une huile** reste sur l'objet le temps de sa base ; une autre la remplace *(proposé)*. Elle se
##   garde et s'affiche, mais n'a pas encore d'effet au combat (C-4).
## - Les effets qui ont déjà un sens en jeu (fiche § 7) :
##   **Varbulle** : voir dans le noir (la nuit s'éclaircit, `DayNight`) ;
##   **Soladune** : on s'endort, le temps avance de SLEEP_HOURS *(proposé)* ;
##   **fatigue** (Ignias, Virelle, Amérine) : on marche plus vite (pas léger, ×FATIGUE_SPEED_PCT %)
##   *(proposé : il n'y a pas encore de fatigue, c'est la marche qui la montre)* ;
##   **Maillilis** : le prochain jet raté (examiner une plante, apprendre en travaillant) se relance
##   une fois (`Botany.check`) ; la chance se garde jusqu'à ce qu'elle serve *(proposé)*.
##   **Belara** (M4-12d) : l'antidote, bu, fait tomber la charge toxique : de moitié au premier
##   seuil, toute à partir du second *(proposé, en attendant les niveaux de poison, C-4)*.
##   Les autres effets sont seulement **ressentis** : on les lit en prenant la préparation.
## - La **charge toxique** : chaque poison pris ajoute sa concentration × la dose ; elle baisse de
##   Ȼ 1 par heure de jeu (fiche § 7) et s'affiche sous la mini-carte. Rien n'en meurt encore (C-4).
##   Les poisons ne se sentent pas en les prenant (Q33 c : la Phillipenne agit des heures après).
##
## Les concentrations sont en dixièmes de Ȼ, l'heure en heures de jeu depuis le début de la partie
## (`Plants.now()`). Comme `Alchemy`, cet état vit hors de la scène et la sauvegarde l'écrit.

const DRINK := "boire"
const APPLY := "appliquer"
const COAT := "enduire"
## Types de préparation et façon d'en user.
const ROUTES := {"potion": DRINK, "pate": APPLY, "huile": COAT}
const VERBS := {DRINK: "Boire", APPLY: "Appliquer", COAT: "Enduire"}
const HEADS := {DRINK: "Je bois", APPLY: "J'applique", COAT: "J'enduis"}
## Emplacement de l'objet qu'on enduit d'huile.
const COAT_SLOT := "main"
const DOSE_HOURS := 1.0
const SLEEP_HOURS := 8.0
const FATIGUE := ["ignias", "virelle", "amerine"]
const FATIGUE_SPEED_PCT := 115
const NIGHT_SIGHT := "varbulle"
const SLEEP := "soladune"
const LUCK := "maillilis"
const ANTIDOTE := "belara"
## Part de la charge toxique qui reste après l'antidote, en pour cent, par seuil atteint.
const PURGE_LEFT_PCT := [50, 0, 0]
## Baisse de la charge toxique, en dixièmes de Ȼ par heure de jeu.
const TOXIC_DECAY := 10

## Composant → {level: indice du seuil atteint, until: heure de fin}.
static var _active: Dictionary = {}
## Charge toxique, en dixièmes de Ȼ, à l'heure `_toxic_at`.
static var _toxic := 0
static var _toxic_at := 0.0
## Objet (identifiant) → {key: l'huile qui le couvre, until: heure de fin}.
static var _coats: Dictionary = {}
## Relances en réserve (Maillilis).
static var _luck := 0
## Augmente à chaque changement : la nuit et l'affichage s'en servent pour se relire.
static var version := 0


static func reset() -> void:
	_active.clear()
	_coats.clear()
	_toxic = 0
	_toxic_at = 0.0
	_luck = 0
	version += 1


## « boire », « appliquer », « enduire », ou "" si `key` n'est pas une préparation dont on peut user.
static func route_of(key: String) -> String:
	if not ItemDB.has(key) or not Alchemy.is_prep(key):
		return ""
	return str(ROUTES.get(ItemState.base(key), ""))


## Verbe de l'action du sac : « Boire », « Appliquer », « Enduire », ou "".
static func verb(key: String) -> String:
	return str(VERBS.get(route_of(key), ""))


## Heures de jeu pendant lesquelles agit une dose de `key` : une heure × la durée de sa base.
static func dose_hours(key: String) -> float:
	return DOSE_HOURS * int(Alchemy.base_info(Alchemy.base_of(key)).get("duration_pct", 100)) / 100.0


static func is_poison(c: String) -> bool:
	return str(AlchemyDB.component(c).get("usage", "")).begins_with("poison")


## Indice du plus haut seuil de `c` atteint à `tenths` dixièmes de Ȼ dans la base `type` ("potion",
## "pate", "huile"), ou -1 (Q38 ; -1 aussi quand il ne fait rien dans cette base).
static func level_of(c: String, type: String, tenths: int) -> int:
	var lvl := -1
	var th := AlchemyDB.thresholds(c, type)
	for i in th.size():
		if tenths >= int(th[i]["at"]):
			lvl = i
	return lvl


static func effect_text(c: String, type: String, lvl: int) -> String:
	var th := AlchemyDB.thresholds(c, type)
	return str(th[lvl]["effect"]) if lvl >= 0 and lvl < th.size() else ""


## Prend une dose de `key` dans `inv`. Rend {ok, head, title, text, felt: [textes], slept: bool,
## recipe: bool (une recette nouvelle au grimoire, M4-5e)}.
static func use(inv: Inventory, key: String) -> Dictionary:
	var res := {"ok": false, "text": "", "head": "", "title": "", "felt": [], "slept": false}
	var route := route_of(key)
	if route.is_empty():
		res["text"] = "Je ne sais pas comment en user."
		return res
	if inv == null or inv.count(key) <= 0:
		res["text"] = "Je n'en ai plus."
		return res
	var held := ItemState.base(str(inv.equipped.get(COAT_SLOT, "")))
	if route == COAT and held.is_empty():
		res["text"] = "Il me faut un objet en main, à enduire."
		return res
	inv.remove(key, 1)
	res["ok"] = true
	var now := Plants.now()
	var until := now + dose_hours(key)
	_settle_toxic(now)
	var type := ItemState.base(key)
	var comps := Alchemy.components_of(key)
	if route == COAT:
		_coats[held] = {"key": key, "until": until}
	var sleep := false
	var purge := -1
	for c: String in Alchemy.sorted_ids(comps):
		var t := int(comps[c])
		if is_poison(c):  # par la peau, il n'entre pas ; bu, il ne se sent pas (Q33 c) ; sur un objet, rien ne se voit
			_toxic += t if route == DRINK else 0
			continue
		var lvl := level_of(c, type, t)
		if lvl < 0:
			continue
		if route == COAT:
			pass  # l'effet est sur l'objet, pas dans le corps
		elif c == SLEEP:
			sleep = true
		elif c == LUCK:
			_luck = 1
		else:
			var old: Dictionary = _active[c] if is_active(c) else {}
			_active[c] = {"level": maxi(lvl, int(old.get("level", -1))),
				"until": maxf(until, float(old.get("until", 0.0)))}
		if c == ANTIDOTE and route == DRINK:
			purge = lvl
		Alchemy.see_effect(c, type, lvl)
		res["felt"].append(effect_text(c, type, lvl))
	if purge >= 0:  # après la boucle : les poisons de la même potion comptent aussi
		_toxic = _toxic * int(PURGE_LEFT_PCT[mini(purge, PURGE_LEFT_PCT.size() - 1)]) / 100
	version += 1
	# M4-5e : une préparation qui a fait son effet est réussie ; sa recette s'écrit au grimoire.
	res["recipe"] = not res["felt"].is_empty() and Alchemy.note_success(key, res["felt"])
	res["head"] = HEADS[route]
	res["title"] = ItemDB.name_of(key if route != COAT else held)
	if res["felt"].is_empty():
		res["text"] = "Je ne sens rien." if route != COAT else "Rien ne se voit."
	else:
		var felt := " ; ".join(PackedStringArray(res["felt"]))
		res["text"] = ("Je sens : " if route != COAT else "L'effet : ") + felt.left(1).to_lower() + felt.substr(1) + "."
		if res["recipe"]:
			res["text"] += " Je note la recette dans mon grimoire."
	if sleep:
		res["slept"] = true
		res["text"] += " Je m'endors…"
		AlchemyKit.pass_time(SLEEP_HOURS)
	return res


## Annonce ce qu'on vient de prendre (coin de l'écran, comme une quête), d'après `use`.
static func announce(res: Dictionary) -> void:
	var notice := ExchangeNotice.current
	if res.get("ok", false) and notice != null and is_instance_valid(notice):
		notice.push_quest(str(res["head"]), str(res["title"]), str(res["text"]), "accent", 3)


## Ramène la charge toxique à l'heure `now` (elle baisse de TOXIC_DECAY par heure).
static func _settle_toxic(now: float) -> void:
	if now > _toxic_at:
		_toxic = maxi(0, _toxic - int(floor((now - _toxic_at) * TOXIC_DECAY)))
	_toxic_at = now


## Charge toxique à l'heure qu'il est, en dixièmes de Ȼ.
static func toxic() -> int:
	var now := Plants.now()
	if now <= _toxic_at:
		return _toxic
	return maxi(0, _toxic - int(floor((now - _toxic_at) * TOXIC_DECAY)))


## L'effet de `c` agit-il encore ?
static func is_active(c: String) -> bool:
	return _active.has(c) and Plants.now() < float(_active[c]["until"])


## L'huile qui couvre encore l'objet `id` : {key, left (heures)} ; {} s'il n'est pas enduit.
static func coat_of(id: String) -> Dictionary:
	var c: Dictionary = _coats.get(ItemState.base(id), {})
	if c.is_empty() or Plants.now() >= float(c["until"]):
		return {}
	return {"key": str(c["key"]), "left": float(c["until"]) - Plants.now()}


## Lignes de détail d'un objet enduit, pour le sac.
static func coat_lines(id: String) -> PackedStringArray:
	var c := coat_of(id)
	if c.is_empty():
		return PackedStringArray()
	return PackedStringArray(["Enduit d'huile : encore " + format_left(c["left"]), "Dans l'huile : " + Alchemy.describe(c["key"])])


## Heures de jeu pendant lesquelles l'effet de `c` agit encore (0 s'il n'agit pas).
static func remaining(c: String) -> float:
	return maxf(0.0, float(_active[c]["until"]) - Plants.now()) if _active.has(c) else 0.0


## Le plus long temps restant parmi `comps` (la fatigue a trois remèdes, qui ne s'ajoutent pas).
static func longest(comps: Array) -> float:
	var h := 0.0
	for c: String in comps:
		h = maxf(h, remaining(c))
	return h


## Un temps restant, à la minute de jeu entamée : « 48 min », « 1 h », « 1 h 05 ».
static func format_left(hours: float) -> String:
	var m := int(ceil(hours * 60.0 - 0.001))  # 0,001 : une heure pile ne fait pas 61 minutes
	if m < 60:
		return "%d min" % m
	return "%d h" % (m / 60) if m % 60 == 0 else "%d h %02d" % [m / 60, m % 60]


## Composants qui agissent encore, dans l'ordre du fichier des composants.
static func active() -> Array:
	return AlchemyDB.ids().filter(func(c: String) -> bool: return is_active(c))


static func sees_in_dark() -> bool:
	return is_active(NIGHT_SIGHT)


## Multiplicateur de la marche (1,0 sans rien ; plus vite quand la fatigue est levée).
static func speed_factor() -> float:
	for c: String in FATIGUE:
		if is_active(c):
			return FATIGUE_SPEED_PCT / 100.0
	return 1.0


static func has_luck() -> bool:
	return _luck > 0


## Use la chance s'il en reste : vrai si on peut relancer.
static func spend_luck() -> bool:
	if _luck <= 0:
		return false
	_luck -= 1
	version += 1
	return true


## Lignes courtes de l'état du corps, pour l'affichage sous la mini-carte : ce qui agit et, quand
## l'effet a une fin, le temps qu'il lui reste (Q47). La chance attend de servir ; la charge toxique
## baisse sous nos yeux.
static func status_lines() -> PackedStringArray:
	var out: PackedStringArray = []
	if sees_in_dark():
		out.append("Yeux de nuit — " + format_left(remaining(NIGHT_SIGHT)))
	if speed_factor() > 1.0:
		out.append("Pas léger — " + format_left(longest(FATIGUE)))
	if has_luck():
		out.append("Chance")
	for id: String in _coats:
		var c := coat_of(id)
		if not c.is_empty():
			out.append("%s, huile — %s" % [ItemDB.name_of(id), format_left(c["left"])])
	var tox := toxic()
	if tox > 0:
		out.append("Charge toxique Ȼ " + Alchemy.format_tenths(tox))
	return out


static func to_dict() -> Dictionary:
	_settle_toxic(Plants.now())
	return {"active": _active.duplicate(true), "coats": _coats.duplicate(true), "toxic": _toxic, "toxic_at": _toxic_at, "luck": _luck}


## Relit l'état écrit par `to_dict()`. Une sauvegarde plus ancienne : rien n'agit.
static func from_dict(d) -> void:
	reset()
	if not d is Dictionary:
		return
	var a = d.get("active", {})
	if a is Dictionary:
		for c in a:
			if AlchemyDB.has(str(c)) and a[c] is Dictionary:
				_active[str(c)] = {"level": int(a[c].get("level", 0)), "until": float(a[c].get("until", 0.0))}
	var co = d.get("coats", {})  # M4-12b ; absent : rien n'est enduit
	if co is Dictionary:
		for id in co:
			if ItemDB.has(str(id)) and co[id] is Dictionary and ItemState.base(str(co[id].get("key", ""))) == "huile":
				_coats[str(id)] = {"key": str(co[id]["key"]), "until": float(co[id].get("until", 0.0))}
	_toxic = maxi(0, int(d.get("toxic", 0)))
	_toxic_at = float(d.get("toxic_at", 0.0))
	_luck = maxi(0, int(d.get("luck", 0)))
