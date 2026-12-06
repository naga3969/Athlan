# version 0.4.0
class_name Npc
extends StaticBody2D
## PNJ qui se tourne vers le héros quand il approche. Avec « interact » au manifeste
## (« Parler »), il rejoint le groupe « interactable » (M2-2) et regarde le héros pendant l'échange.
##
## M2-7 : un PNJ qui a un emploi du temps (Townsfolk, TownLife) marche de case en case sur un chemin
## calculé (WalkGrid). Il s'arrête pendant une conversation et quand le temps est suspendu. Si le
## héros lui barre la route, il attend WAIT_BEFORE_DETOUR, puis cherche un chemin qui le contourne ;
## si le héros est planté sur sa case d'arrivée, il abandonne au bout de GIVE_UP (voir TownLife).

signal arrived(npc: Npc)

const LOOK_DISTANCE := 56.0
## Vitesse de marche (px/s) : un peu plus de la moitié de celle du héros (72).
const WALK_SPEED := 40.0
## Attente derrière le héros avant de chercher un détour (s).
const WAIT_BEFORE_DETOUR := 0.8
## Le héros reste planté sur la case d'arrivée (le seuil d'une porte) : au bout de ce temps, le PNJ
## s'arrête là où il est et tient son trajet pour fini (s).
const GIVE_UP := 3.0
## Emprise au sol (pieds au milieu du bord bas).
const FEET := Rect2(-6, -5, 12, 5)
const HERO_FEET := Rect2(-5, -5, 10, 5)

var npc_name := ""
var target: Node2D
var sprite: CharacterSprite
var interact: Dictionary = {}
## Regard au repos, loin du héros (fin de trajet : celui de la tranche de l'emploi du temps).
var rest_direction := "down"
## Grille de marche de la carte (posée par TownLife) ; null = PNJ immobile.
var grid: WalkGrid
## Temps du monde : le PNJ s'arrête quand il est suspendu (dialogue).
var day_night: DayNight
## Points de passage restants (pieds, coordonnées du monde) et case d'arrivée.
var walk_path: Array[Vector2] = []
var goal := Vector2i(-1, -1)
## Porte que le PNJ va franchir en arrivant sur son seuil (TownLife).
var exit_door: Door
var asleep := false
var _pivot := Vector2(12, 34)
var _frame := Vector2(24, 36)
var _talking := false
var _wait := 0.0
var _waited := 0.0
var _shape: CollisionShape2D


func setup(p_name: String) -> void:
	npc_name = p_name
	name = p_name.capitalize()
	sprite = CharacterSprite.new()
	add_child(sprite)
	sprite.setup(p_name)
	var d := AssetsDB.character(p_name)
	if d.has("pivot"):
		_pivot = Vector2(d["pivot"][0], d["pivot"][1])
		_frame = Vector2(d["frame"][0], d["frame"][1])
	if d.get("interact") is Dictionary:
		interact = d["interact"]
		add_to_group("interactable")
	var shape := RectangleShape2D.new()
	shape.size = FEET.size
	_shape = CollisionShape2D.new()
	_shape.shape = shape
	_shape.position = FEET.get_center()
	add_child(_shape)


func _process(_delta: float) -> void:
	if sprite == null or _talking or sprite.walking:
		return
	if target == null:
		sprite.direction = rest_direction
		return
	var to := target.global_position - global_position
	sprite.direction = CharacterSprite.direction_from(to) if to.length() < LOOK_DISTANCE else rest_direction


func _physics_process(delta: float) -> void:
	if walk_path.is_empty() or _talking or (day_night != null and day_night.paused):
		if sprite:
			sprite.walking = false
		return
	var to := walk_path[0] - position
	if _hero_in_the_way(to):
		sprite.walking = false
		_wait += delta
		_waited += delta
		if _waited >= GIVE_UP and _hero_cell() == goal:
			_waited = 0.0
			walk_path.clear()
			sprite.direction = rest_direction
			arrived.emit(self)
		elif _wait >= WAIT_BEFORE_DETOUR:
			_wait = 0.0
			_detour()
		return
	_wait = 0.0
	_waited = 0.0
	var step := WALK_SPEED * delta
	sprite.walking = true
	sprite.direction = CharacterSprite.direction_from(to)
	if to.length() <= step:
		position = walk_path.pop_front()
		if walk_path.is_empty():
			sprite.walking = false
			sprite.direction = rest_direction
			arrived.emit(self)
	else:
		position += to.normalized() * step


## Case où sont les pieds du PNJ.
func cell() -> Vector2i:
	if grid == null:
		return Vector2i.ZERO
	return Vector2i((position / float(grid.map.cell)).floor())


## Part vers la case `to` ; faux s'il n'y a pas de chemin (il reste où il est).
func go(to: Vector2i, avoid: Array[Vector2i] = []) -> bool:
	goal = to
	walk_path.clear()
	if grid == null:
		return false
	var cells := grid.find(cell(), to, avoid)
	if cells.is_empty():
		return cell() == to
	for c in cells:
		walk_path.append(grid.map.cell_to_feet(c))
	# Le premier point est la case de départ : on ne garde que le recentrage s'il est utile.
	if walk_path[0].distance_to(position) < 0.5:
		walk_path.pop_front()
	if walk_path.is_empty():
		arrived.emit.call_deferred(self)
	return true


func is_walking() -> bool:
	return not walk_path.is_empty()


## Le héros est-il juste devant, dans le sens de la marche ?
func _hero_in_the_way(to: Vector2) -> bool:
	if target == null or to.length() < 0.01:
		return false
	var ahead := position + to.normalized() * 4.0
	var mine := Rect2(ahead + FEET.position, FEET.size)
	var his := Rect2(target.global_position + HERO_FEET.position, HERO_FEET.size)
	return mine.intersects(his)


func _hero_cell() -> Vector2i:
	if grid == null or target == null:
		return Vector2i(-1, -1)
	return Vector2i((target.global_position / float(grid.map.cell)).floor())


## Contourne le héros : nouveau chemin qui évite les cases qu'il occupe ; sinon on attend encore.
func _detour() -> void:
	if grid == null or target == null:
		return
	var avoid: Array[Vector2i] = []
	var his := Rect2(target.global_position + HERO_FEET.position, HERO_FEET.size)
	for p in [his.position, his.end - Vector2.ONE, Vector2(his.position.x, his.end.y - 1), Vector2(his.end.x - 1, his.position.y)]:
		var c := Vector2i((p / float(grid.map.cell)).floor())
		if not avoid.has(c):
			avoid.append(c)
	var keep := walk_path.duplicate()
	if not go(goal, avoid) or walk_path.is_empty():
		walk_path = keep


## Caché (il dort à l'étage) : invisible, sans collision, hors des cibles d'interaction.
func set_hidden(on: bool) -> void:
	asleep = on
	visible = not on
	_shape.set_deferred("disabled", on)
	if interact.is_empty():
		return
	if on:
		remove_from_group("interactable")
	else:
		add_to_group("interactable")


func reach_rect() -> Rect2:
	return Rect2(global_position + FEET.position, FEET.size)


func sprite_rect() -> Rect2:
	return Rect2(global_position - _pivot, _frame)


## Au-dessus de la tête (le haut de la toile laisse 2 à 3 px vides).
func prompt_anchor() -> Vector2:
	return global_position + Vector2(0, -_pivot.y + 2)


func face_towards(p: Vector2) -> void:
	_talking = true
	sprite.walking = false
	sprite.direction = CharacterSprite.direction_from(p - global_position)


func end_interaction() -> void:
	_talking = false
