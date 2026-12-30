# version 0.3.0
class_name Body
extends RefCounted
## Le corps du héros et ce qu'il a pris (M4-5c, `docs/mecaniques/alchimiste.md` § 3 et § 5, D-073).
##
## - **User d'une préparation** depuis le sac : on **boit** une teinture ou un extrait (les
##   composants agissent par la bouche), on **applique** une pâte (par la peau : les poisons par
##   ingestion ne passent pas, c'est ce qui fait voir la nuit à la pâte de belladone sans
##   empoisonner, canon de la belladone). Une dose à la fois.
## - **Seuils** (Q38) : pour chaque composant, l'effet du **plus haut seuil atteint** agit ; sous le
##   premier seuil, rien.
## - **Durée** : une heure de jeu par dose (fiche § 3) ; une nouvelle dose du même composant
##   repart pour une heure et garde le plus haut seuil des deux *(proposé)*.
##   Validée par Antoine (Q47), qui veut voir l'état en cours **et le temps restant** :
##   `status_lines` l'écrit (M4-5f, « Yeux de nuit — 48 min »).
## - Les effets qui ont déjà un sens en jeu (fiche § 5) :
##   **Varbulle** : voir dans le noir (la nuit s'éclaircit, `DayNight`) ;
##   **Soladune** : on s'endort, le temps avance de SLEEP_HOURS *(proposé)* ;
##   **fatigue** (Ignias, Virelle, Amérine) : on marche plus vite (pas léger, ×FATIGUE_SPEED_PCT %)
##   *(proposé : il n'y a pas encore de fatigue, c'est la marche qui la montre)* ;
##   **Maillilis** : le prochain jet raté (examiner une plante, apprendre en travaillant) se relance
##   une fois (`Botany.check`) ; la chance se garde jusqu'à ce qu'elle serve *(proposé)*.
##   Les autres effets sont seulement **ressentis** : on les lit en prenant la préparation.
## - La **charge toxique** : chaque poison pris ajoute sa concentration × la dose ; elle baisse de
##   Ȼ 1 par heure de jeu (fiche § 3) et s'affiche sous la mini-carte. Rien n'en meurt encore (C-4).
##   Les poisons ne se sentent pas en les prenant (Q33 c : la Phillipenne agit des heures après).
##
## Les concentrations sont en dixièmes de Ȼ, l'heure en heures de jeu depuis le début de la partie
## (`Plants.now()`). Comme `Alchemy`, cet état vit hors de la scène et la sauvegarde l'écrit.

const DRINK := "boire"
const APPLY := "appliquer"
## Types de préparation et façon d'en user.
const ROUTES := {"teinture": DRINK, "extrait": DRINK, "pate": APPLY}
const DOSE_HOURS := 1.0
const SLEEP_HOURS := 8.0
const FATIGUE := ["ignias", "virelle", "amerine"]
const FATIGUE_SPEED_PCT := 115
const NIGHT_SIGHT := "varbulle"
const SLEEP := "soladune"
const LUCK := "maillilis"
## Baisse de la charge toxique, en dixièmes de Ȼ par heure de jeu.
const TOXIC_DECAY := 10

## Composant → {level: indice du seuil atteint, until: heure de fin}.
static var _active: Dictionary = {}
## Charge toxique, en dixièmes de Ȼ, à l'heure `_toxic_at`.
static var _toxic := 0
static var _toxic_at := 0.0
## Relances en réserve (Maillilis).
static var _luck := 0
## Augmente à chaque changement : la nuit et l'affichage s'en servent pour se relire.
static var version := 0


static func reset() -> void:
	_active.clear()
	_toxic = 0
	_toxic_at = 0.0
	_luck = 0
	version += 1


## « boire », « appliquer », ou "" si `key` n'est pas une préparation dont on peut user.
static func route_of(key: String) -> String:
	if not ItemDB.has(key) or not Alchemy.is_prep(key):
		return ""
	return str(ROUTES.get(ItemState.base(key), ""))


## Verbe de l'action du sac : « Boire », « Appliquer », ou "".
static func verb(key: String) -> String:
	match route_of(key):
		DRINK:
			return "Boire"
		APPLY:
			return "Appliquer"
	return ""


static func is_poison(c: String) -> bool:
	return str(AlchemyDB.component(c).get("usage", "")).contains("poison")


## Le composant `c` agit-il par cette voie ? Par la peau, les poisons n'entrent pas *(proposé :
## l'Epharimine, « au contact du sang », attend les plaies et les lames, C-4)*.
static func acts(c: String, route: String) -> bool:
	return route == DRINK or not is_poison(c)


## Indice du plus haut seuil de `c` atteint à `tenths` dixièmes de Ȼ, ou -1 (Q38).
static func level_of(c: String, tenths: int) -> int:
	var lvl := -1
	var th: Array = AlchemyDB.component(c).get("thresholds", [])
	for i in th.size():
		if tenths >= int(th[i]["at"]):
			lvl = i
	return lvl


static func effect_text(c: String, lvl: int) -> String:
	var th: Array = AlchemyDB.component(c).get("thresholds", [])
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
	inv.remove(key, 1)
	res["ok"] = true
	var now := Plants.now()
	_settle_toxic(now)
	var comps := Alchemy.components_of(key)
	var sleep := false
	for c: String in Alchemy.sorted_ids(comps):
		if not acts(c, route):
			continue
		var t := int(comps[c])
		if is_poison(c):
			_toxic += t
			continue  # ne se sent pas (Q33 c)
		var lvl := level_of(c, t)
		if lvl < 0:
			continue
		if c == SLEEP:
			sleep = true
		elif c == LUCK:
			_luck = 1
		else:
			var old: Dictionary = _active.get(c, {})
			_active[c] = {"level": maxi(lvl, int(old.get("level", -1))),
				"until": maxf(now + DOSE_HOURS, float(old.get("until", 0.0)))}
		Alchemy.see_effect(c, lvl)
		res["felt"].append(effect_text(c, lvl))
	version += 1
	# M4-5e : une préparation qui a fait son effet est réussie ; sa recette s'écrit au grimoire.
	res["recipe"] = not res["felt"].is_empty() and Alchemy.note_success(key, res["felt"])
	res["head"] = "Je bois" if route == DRINK else "J'applique"
	res["title"] = ItemDB.name_of(key)
	if res["felt"].is_empty():
		res["text"] = "Je ne sens rien."
	else:
		var felt := " ; ".join(PackedStringArray(res["felt"]))
		res["text"] = "Je sens : " + felt.left(1).to_lower() + felt.substr(1) + "."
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
	var tox := toxic()
	if tox > 0:
		out.append("Charge toxique Ȼ " + Alchemy.format_tenths(tox))
	return out


static func to_dict() -> Dictionary:
	_settle_toxic(Plants.now())
	return {"active": _active.duplicate(true), "toxic": _toxic, "toxic_at": _toxic_at, "luck": _luck}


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
	_toxic = maxi(0, int(d.get("toxic", 0)))
	_toxic_at = float(d.get("toxic_at", 0.0))
	_luck = maxi(0, int(d.get("luck", 0)))
