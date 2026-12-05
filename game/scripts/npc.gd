# version 0.2.0
class_name Npc
extends StaticBody2D
## PNJ immobile qui se tourne vers le héros quand il approche.

const LOOK_DISTANCE := 56.0

var npc_name := ""
var target: Node2D
var sprite: CharacterSprite


func setup(p_name: String) -> void:
	npc_name = p_name
	name = p_name.capitalize()
	sprite = CharacterSprite.new()
	add_child(sprite)
	sprite.setup(p_name)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12, 5)
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -2.5)
	add_child(cs)


func _process(_delta: float) -> void:
	if target == null or sprite == null:
		return
	var to := target.global_position - global_position
	sprite.direction = CharacterSprite.direction_from(to) if to.length() < LOOK_DISTANCE else "down"
