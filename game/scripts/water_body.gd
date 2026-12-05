# version 0.3.0
class_name WaterBody
extends StaticBody2D
## Rend l'eau infranchissable à pied : un rectangle de collision par suite de cases d'eau
## sur une même ligne (moins de formes qu'une par case). Le dessin de l'eau est fait
## par le shader du sol (shaders/ground.gdshader). Sert aussi aux falaises (CliffBody).


func setup(map: MapData) -> void:
	name = "Water"
	add_rows(self, map, map.is_open_water)  # le ponton se traverse (M2-3b)


## Ajoute à `body` un rectangle par suite de cases consécutives d'une ligne où `blocked(case)` est vrai.
static func add_rows(body: Node2D, map: MapData, blocked: Callable) -> void:
	for y in map.height:
		var x := 0
		while x < map.width:
			if not blocked.call(Vector2i(x, y)):
				x += 1
				continue
			var start := x
			while x < map.width and blocked.call(Vector2i(x, y)):
				x += 1
			var shape := RectangleShape2D.new()
			shape.size = Vector2((x - start) * map.cell, map.cell)
			var cs := CollisionShape2D.new()
			cs.shape = shape
			cs.position = Vector2((start + x) * 0.5 * map.cell, (y + 0.5) * map.cell)
			body.add_child(cs)


func shape_count() -> int:
	return get_child_count()
