# version 0.1.0
class_name Grasshopper
extends Node2D
## Une sauterelle dans l'herbe (M4-6b, docs/mecaniques/peche.md § 2) : un appât pour la truite. Section
## `[sauterelles]` d'une carte. Elle n'est là que le jour, et saute de temps en temps ; E l'attrape, une
## autre revient le lendemain (`Fishing.hoppers`).

## Un saut : durée (s), hauteur et écart à sa case (px).
const HOP_TIME := 0.35
const HOP_HEIGHT := 9.0
const ROAM := 7.0

var key := ""
var interact: Dictionary = {}
var _sprite: Sprite2D
var _from := Vector2.ZERO
var _to := Vector2.ZERO
var _t := HOP_TIME
var _wait := 1.0


func setup(p_map: String, p_cell: Vector2i) -> void:
	key = WorldItems.key(p_map, p_cell)
	name = "Sauterelle_%d_%d" % [p_cell.x, p_cell.y]
	var d: Dictionary = AssetsDB.manifest()["fishing"]["grasshopper"]
	_sprite = Sprite2D.new()
	_sprite.texture = load(d["texture"])
	_sprite.hframes = int(d["frames"])
	_sprite.centered = false
	_sprite.offset = Vector2(-d["pivot"][0], -d["pivot"][1])
	add_child(_sprite)
	add_to_group("interactable")
	refresh()


## Là ou pas, selon l'heure et ce qu'on a déjà pris.
func refresh() -> void:
	var hour := Plants.clock.hour if Plants.clock != null and is_instance_valid(Plants.clock) else 12.0
	visible = Fishing.hopper_out(key, hour)
	if visible == interact.is_empty():
		interact = {"verb": "Attraper — sauterelle", "name": "Sauterelle", "silent": true} if visible else {}


func _process(delta: float) -> void:
	refresh()
	if not visible:
		return
	_t += delta
	var k := minf(_t / HOP_TIME, 1.0)
	_sprite.frame = 1 if k < 1.0 else 0
	_sprite.position = (_from.lerp(_to, k) - Vector2(0, sin(k * PI) * HOP_HEIGHT)).round()
	if _t > HOP_TIME + _wait:
		_from = _to
		_to = Vector2(randf_range(-ROAM, ROAM), randf_range(-ROAM * 0.5, ROAM * 0.5))
		_sprite.flip_h = _to.x > _from.x
		_wait = randf_range(1.5, 5.0)
		_t = 0.0


## E ou clic (Interaction).
func on_activate() -> void:
	var inv := Inventory.hero()
	interact["silent"] = inv.can_pick_up()
	if not interact["silent"]:
		interact["text"] = "Je porte déjà bien trop lourd pour courir après."
		return
	Fishing.take_hopper(key, inv)
	ExchangeNotice.announce({"gain": true, "id": Fishing.HOPPER, "n": 1, "piastres": 0})
	visible = false


func reach_rect() -> Rect2:
	return Rect2(global_position + Vector2(-6, -8), Vector2(12, 8))


func sprite_rect() -> Rect2:
	return Rect2(global_position + _sprite.position + Vector2(-6, -9), Vector2(12, 11))


func prompt_anchor() -> Vector2:
	return global_position + Vector2(0, -10)
