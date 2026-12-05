# version 0.2.0
class_name CharacterSprite
extends Sprite2D
## Planche de personnage : colonne 0 = repos, colonnes suivantes = temps de marche ; lignes = directions.

const STEP_RATE := 10.0  ## images de marche par seconde

var direction := "down"
var walking := false
var _directions: Array = ["down", "left", "right", "up"]
var _t := 0.0


func setup(char_name: String) -> void:
	var d := AssetsDB.character(char_name)
	if d.is_empty():
		push_error("Personnage inconnu dans le manifeste : " + char_name)
		return
	texture = AssetsDB.canvas_texture(d["texture"], d["normal"])
	_directions = d["directions"]
	hframes = int(d["frames"])
	vframes = _directions.size()
	centered = false
	offset = -Vector2(d["pivot"][0], d["pivot"][1])
	_refresh()


func _process(delta: float) -> void:
	_t = _t + delta * STEP_RATE if walking else 0.0
	_refresh()


func _refresh() -> void:
	var row := maxi(_directions.find(direction), 0)
	var col := 1 + (int(_t) % maxi(hframes - 1, 1)) if walking and hframes > 1 else 0
	frame = row * hframes + col


static func direction_from(v: Vector2) -> String:
	if absf(v.x) > absf(v.y):
		return "left" if v.x < 0 else "right"
	return "up" if v.y < 0 else "down"
