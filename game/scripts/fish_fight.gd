# version 0.1.0
class_name FishFight
extends RefCounted
## Le combat (M4-6b, docs/mecaniques/peche.md § 3.5) : ramener un poisson ferré sans casser la ligne.
## Règles seules, sans dessin ni touches ; `FishingRod` le fait avancer (`step`) et tire (`pull`).
##
## Le poisson tire d'un **côté** (−1 ou 1) et en change. La canne penche à l'**opposé** : il se
## fatigue vite et la ligne souffre peu ; du même côté, c'est l'inverse ; droite, entre les deux.
## Chaque appui ramène un bout de ligne et monte la **tension** ; sans appui elle retombe, et le
## poisson reprend du fil. Un changement de côté est une **ruade** : la tension bondit. Plus d'une
## demi-seconde dans le rouge, la ligne casse. Un poisson qui n'est pas fatigué ne se laisse pas
## sortir de l'eau : il reste au bord. Tous les chiffres sont *(proposés)*.

enum Result { GOING, CAUGHT, BROKEN }

const YELLOW := 0.55
const RED := 0.8
const RED_TIME := 0.5
## Un appui : pixels ramenés, tension prise (poisson en pleine force).
const REEL := 7.0
const PULL_TENSION := 0.12
## Tension par seconde : ce que tire le poisson, ce que rend la ligne (plus vite quand elle est tendue).
const DRAG := 0.38
const RELAX := 0.12
const RELAX_TENSE := 0.55
const KICK := 0.35
## Endurance usée par seconde et poids du poisson sur la ligne, selon la canne : opposée, droite, du même côté.
const TIRE := [1.0, 0.4, 0.1]
const LOAD := [0.5, 1.0, 1.35]
## Sans appui pendant ce temps, il reprend du fil (pixels par seconde, en pleine force) ; deux cases au plus.
const SLACK_AFTER := 0.5
const RUN := 14.0
const RUN_MAX := 32.0
## Ligne ramenée jusque-là : il est au bord.
const LAND := 20.0
## Part d'endurance sous laquelle il se laisse sortir de l'eau.
const TIRED := 0.3

var strength := 0.5
var endurance := 1.0
## Secondes entre deux changements de côté.
var every := Vector2(1.0, 4.0)
var stamina := 1.0
var dist := 0.0
var dist_max := 0.0
var tension := 0.1
var side := 1
## Canne : −1 (haut ou gauche de l'écran), 0 (droite), 1 (bas ou droite).
var lean := 0
var red_t := 0.0
var turn_in := 2.0
var rng: RandomNumberGenerator
var _idle := 0.0


## Ce poisson se défend-il ? Un vairon vient à la main dès qu'il est ferré.
static func needed(sp: String) -> bool:
	return float(FishDB.species(sp).get("strength", 0.0)) > 0.0


## `p_dist` : longueur de ligne, en pixels. Un gros tire un peu plus fort et plus longtemps qu'un petit.
func _init(sp: String, grams: int, p_dist: float, p_rng: RandomNumberGenerator) -> void:
	rng = p_rng
	var d := FishDB.species(sp)
	var g: Vector2i = d["grams"]
	var big := clampf(inverse_lerp(g.x, g.y, grams), 0.0, 1.0)
	strength = float(d["strength"]) * lerpf(0.85, 1.15, big)
	endurance = float(d["endurance"]) * lerpf(0.75, 1.25, big)
	every = d["turns"]
	stamina = endurance
	dist = p_dist
	dist_max = p_dist + RUN_MAX
	side = 1 if rng.randf() < 0.5 else -1
	turn_in = rng.randf_range(every.x, every.y)


## Ce qui lui reste de force, de 1 (frais) à 0 (épuisé).
func freshness() -> float:
	return stamina / endurance


## Ce qu'il tire : épuisé, il ne pèse presque plus.
func vigor() -> float:
	return strength * (0.15 + 0.85 * freshness())


## 0 : canne à l'opposé du poisson ; 1 : droite ; 2 : du même côté.
func stance() -> int:
	return lean * side + 1


func is_red() -> bool:
	return tension >= RED


## Un appui sur Espace.
func pull() -> void:
	_idle = 0.0
	tension = minf(tension + PULL_TENSION * (0.25 + vigor()) * lerpf(0.8, 1.2, stance() * 0.5), 1.0)
	dist = maxf(dist - REEL, LAND)


func step(delta: float) -> Result:
	_idle += delta
	stamina = maxf(stamina - TIRE[stance()] * delta, 0.0)
	turn_in -= delta
	if turn_in <= 0.0:
		side = -side
		turn_in = rng.randf_range(every.x, every.y)
		tension += KICK * vigor()
	tension = clampf(tension + (DRAG * vigor() * LOAD[stance()] - RELAX - RELAX_TENSE * tension) * delta, 0.0, 1.0)
	if _idle > SLACK_AFTER:
		dist = minf(dist + RUN * vigor() * delta, dist_max)
	red_t = red_t + delta if is_red() else 0.0
	if red_t > RED_TIME:
		return Result.BROKEN
	return Result.CAUGHT if dist <= LAND and freshness() <= TIRED else Result.GOING
