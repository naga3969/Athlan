# version 0.3.0
class_name Npc
extends StaticBody2D
## PNJ immobile qui se tourne vers le héros quand il approche. Avec « interact » au manifeste
## (« Parler »), il rejoint le groupe « interactable » (M2-2) et regarde le héros pendant l'échange.

const LOOK_DISTANCE := 56.0

var npc_name := ""
var target: Node2D
var sprite: CharacterSprite
var interact: Dictionary = {}
var _pivot := Vector2(12, 34)
var _frame := Vector2(24, 36)
var _talking := false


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
	shape.size = Vector2(12, 5)
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -2.5)
	add_child(cs)


func _process(_delta: float) -> void:
	if target == null or sprite == null or _talking:
		return
	var to := target.global_position - global_position
	sprite.direction = CharacterSprite.direction_from(to) if to.length() < LOOK_DISTANCE else "down"


func reach_rect() -> Rect2:
	return Rect2(global_position + Vector2(-6, -5), Vector2(12, 5))


func sprite_rect() -> Rect2:
	return Rect2(global_position - _pivot, _frame)


## Au-dessus de la tête (le haut de la toile laisse 2 à 3 px vides).
func prompt_anchor() -> Vector2:
	return global_position + Vector2(0, -_pivot.y + 2)


func face_towards(p: Vector2) -> void:
	_talking = true
	sprite.direction = CharacterSprite.direction_from(p - global_position)


func end_interaction() -> void:
	_talking = false
