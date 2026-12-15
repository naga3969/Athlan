# version 0.3.1
class_name GroundItem
extends Node2D
## Une pile d'objets posée par terre (M3-3, MECANIQUES § Prendre, poser, donner) : l'icône de
## l'objet, à plat sur le sol, avec une petite ombre. E (ou clic) la ramasse : « Ramasser », ou
## « Voler » en rouge si elle appartient à quelqu'un. La pile elle-même est tenue par WorldItems ;
## ce nœud n'en est que l'image.
##
## On ramasse toute la pile d'un coup, tant qu'on n'est pas « bien trop chargé » (une fois et
## demie la charge) ; sinon la boîte dit qu'on porte trop, et ce qui reste reste par terre.

## Les piles d'une même case s'écartent un peu les unes des autres (px).
const SPREAD := [Vector2(0, 0), Vector2(-8, -3), Vector2(8, -2), Vector2(-5, 4), Vector2(6, 4)]

var map_id := ""
var pile: Dictionary = {}
var interact: Dictionary = {}
var _sprite: Sprite2D


func setup(p_map: String, p_pile: Dictionary, index := 0) -> void:
	map_id = p_map
	pile = p_pile
	var it := ItemDB.item(pile["id"])
	name = "Sol_%s" % pile["id"]
	z_index = -5  # à plat : sous les personnages, comme les planches du ponton
	var shadow := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 10:
		var a := TAU * i / 10.0
		pts.append(Vector2(cos(a) * 6.0, sin(a) * 2.0 - 1.0))
	shadow.polygon = pts
	shadow.color = Color(UiStyle.color("shadow"), 0.45)
	add_child(shadow)
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.texture = ItemDB.icon(pile["id"])
	_sprite.offset = Vector2(-8, -14)
	add_child(_sprite)
	position += SPREAD[index % SPREAD.size()]
	_refresh(it)
	add_to_group("interactable")


func _refresh(it: Dictionary) -> void:
	var n := int(pile["count"])
	var label: String = ItemDB.name_of(str(pile["id"])) if not it.is_empty() else str(pile["id"])
	if n > 1:
		label += " × %d" % n
	var owned := not str(pile.get("owner", "")).is_empty()
	interact = {"verb": "Voler" if owned else "Ramasser", "name": label, "silent": true}
	if owned:
		interact["danger"] = true


## E ou clic (Interaction) : ramasse la pile ; si le héros porte trop, rien ne bouge et la boîte
## le dit.
func on_activate() -> void:
	var inv := Inventory.hero()
	var taken := 0
	while int(pile["count"]) > 0 and inv.can_pick_up():
		WorldItems.pick(map_id, pile, 1)
		inv.add(pile["id"], 1)
		taken += 1
	if taken > 0:
		WorldItems.note_theft(map_id, pile["cell"], str(pile.get("owner", "")))
		Facts.remember("ramasse:" + WorldItems.key(map_id, pile["cell"]))  # M3-6 : les quêtes le lisent
		ExchangeNotice.announce({"gain": true, "id": pile["id"], "n": taken, "piastres": 0})  # M3-4
	if int(pile["count"]) <= 0:
		remove_from_group("interactable")
		queue_free()
		return
	_refresh(ItemDB.item(pile["id"]))
	interact["silent"] = false
	interact["text"] = "Tu portes déjà bien trop lourd pour prendre ça."


## Emprise au sol (portée d'interaction) : la case, ou presque.
func reach_rect() -> Rect2:
	return Rect2(global_position + Vector2(-6, -8), Vector2(12, 8))


## Image (clic de souris).
func sprite_rect() -> Rect2:
	return Rect2(global_position + _sprite.offset, Vector2(16, 16))


func prompt_anchor() -> Vector2:
	return global_position + Vector2(0, -12)
