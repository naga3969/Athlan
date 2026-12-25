# version 0.7.0
class_name Hero
extends CharacterBody2D
## Héros contrôlé au clavier. Porte une lanterne allumée la nuit (si elle est équipée, M3-2).
## Trop chargé, il marche plus lentement (Inventory.speed_factor) ; la fatigue levée (M4-5c), plus vite (Body).

const SPEED := 72.0

## Multiplicateur de vitesse (menu de débogage).
var speed_factor := 1.0
## Passe-muraille (menu de débogage) : le héros ne heurte plus rien.
var ghost := false:
	set(v):
		ghost = v
		collision_mask = 0 if v else 1

## Direction imposée (tests automatiques, cinématiques). Vector2.ZERO = clavier.
var input_override := Vector2.ZERO
## Immobilisé (boîte de texte ou dialogue ouverts, M2-2).
var frozen := false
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
	lantern.range_item_cull_mask = 1 | 2  # éclaire aussi les abris (auvents, M2-4c)
	lantern.add_to_group("hero_light")
	add_child(lantern)


func _physics_process(_delta: float) -> void:
	if frozen:
		velocity = Vector2.ZERO
		sprite.walking = false
		return
	var dir := move_input()
	velocity = dir.normalized() * SPEED * speed_factor * Inventory.hero().speed_factor() * Body.speed_factor() if dir != Vector2.ZERO else Vector2.ZERO
	move_and_slide()
	sprite.walking = dir != Vector2.ZERO
	if sprite.walking:
		sprite.direction = CharacterSprite.direction_from(dir)


## Direction demandée (imposée, sinon le clavier) ; zéro si le héros est immobilisé.
## Sert aussi aux portes (M2-5) : pousser vers une porte depuis son seuil la fait franchir.
func move_input() -> Vector2:
	if frozen:
		return Vector2.ZERO
	if input_override != Vector2.ZERO:
		return input_override
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")


## Regard du héros (vecteur unitaire), d'après la direction de son image.
func facing() -> Vector2:
	match sprite.direction:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN


func face_towards(p: Vector2) -> void:
	var to := p - reach_center()
	if to.length() > 0.5:
		sprite.direction = CharacterSprite.direction_from(to)


## Centre de l'emprise au sol (rectangle de collision) : point de départ de la portée d'interaction.
func reach_center() -> Vector2:
	return global_position + Vector2(0, -2.5)
