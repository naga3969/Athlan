# version 0.1.0
class_name Door
extends Node2D
## Porte vers une autre carte (M2-5, section [portes]) : on la franchit avec E (ou un clic),
## ou en marchant dedans depuis son seuil (PUSH_TIME de poussée vers la porte suffit).
## Elle ne dessine rien : la porte est déjà peinte sur la façade (dehors) ou le seuil dans le
## mur de devant (dedans, Interior). Elle prévient la scène principale par `used`.
## Interactive (groupe « interactable ») : verbe « Entrer » dehors, « Sortir » dedans ; entrée
## `silent` = pas de boîte de texte, l'activation suffit (Interaction).

signal used(door: Door)

## Temps de poussée vers la porte, depuis le seuil, avant de la franchir (s).
const PUSH_TIME := 0.12
## Hauteur de l'invite au-dessus du bas de la porte (px) : haut d'une porte de façade.
const PROMPT_HEIGHT := 30.0

var cell := Vector2i.ZERO
var sill := Vector2i.ZERO
## Destination : {map, door} (voir MapData.doors).
var link: Dictionary = {}
var interact: Dictionary = {}
var hero: Hero
var _map: MapData
var _push := 0.0


func setup(m: MapData, p_cell: Vector2i, p_link: Dictionary, p_hero: Hero) -> void:
	_map = m
	cell = p_cell
	link = p_link
	hero = p_hero
	sill = m.threshold(p_cell)
	name = "Door_%d_%d" % [cell.x, cell.y]
	position = Vector2(cell.x * m.cell, cell.y * m.cell)
	interact = {"verb": "Sortir" if m.interior else "Entrer", "silent": true}
	add_to_group("interactable")


## Sens du seuil vers la porte (vecteur unitaire de case).
func inward() -> Vector2i:
	return cell - sill


func _physics_process(delta: float) -> void:
	if hero == null or hero.frozen or not is_instance_valid(hero):
		_push = 0.0
		return
	var here := Vector2i((hero.position / float(_map.cell)).floor())
	var dir := hero.move_input()
	if here == sill and dir != Vector2.ZERO and dir.normalized().dot(Vector2(inward())) > 0.7:
		_push += delta
		if _push >= PUSH_TIME:
			_push = 0.0
			used.emit(self)
	else:
		_push = 0.0


func on_activate() -> void:
	used.emit(self)


func reach_rect() -> Rect2:
	return Rect2(position, Vector2.ONE * _map.cell)


func sprite_rect() -> Rect2:
	if _map.interior:
		return Rect2(position, Vector2.ONE * _map.cell)
	return Rect2(position + Vector2(0, _map.cell - PROMPT_HEIGHT), Vector2(_map.cell, PROMPT_HEIGHT))


func prompt_anchor() -> Vector2:
	var r := sprite_rect()
	return Vector2(r.get_center().x, r.position.y)
