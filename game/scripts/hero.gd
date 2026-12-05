# version 0.2.0
class_name Hero
extends CharacterBody2D
## Héros contrôlé au clavier. Porte une lanterne allumée la nuit.

const SPEED := 72.0

## Direction imposée (tests automatiques, cinématiques). Vector2.ZERO = clavier.
var input_override := Vector2.ZERO
var sprite: CharacterSprite
var lantern: PointLight2D


func _ready() -> void:
	name = "Hero"
	sprite = CharacterSprite.new()
	add_child(sprite)
	sprite.setup("hero")
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 5)
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -2.5)
	add_child(cs)
	lantern = PointLight2D.new()
	lantern.texture = AssetsDB.light_texture()
	lantern.position = Vector2(6, -13)
	lantern.color = Color("#ffc070")
	lantern.energy = 0.9
	lantern.texture_scale = 0.7
	lantern.height = 24.0
	lantern.enabled = false
	lantern.add_to_group("hero_light")
	add_child(lantern)


func _physics_process(_delta: float) -> void:
	var dir := input_override
	if dir == Vector2.ZERO:
		dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir.normalized() * SPEED if dir != Vector2.ZERO else Vector2.ZERO
	move_and_slide()
	sprite.walking = dir != Vector2.ZERO
	if sprite.walking:
		sprite.direction = CharacterSprite.direction_from(dir)
