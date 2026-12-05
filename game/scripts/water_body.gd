# version 0.1.0
class_name WaterBody
extends StaticBody2D
## Rend l'eau infranchissable à pied : un rectangle de collision par suite de cases d'eau
## sur une même ligne (moins de formes qu'une par case). Le dessin de l'eau est fait
## par le shader du sol (shaders/ground.gdshader).


func setup(map: MapData) -> void:
	name = "Water"
	for y in map.height:
		var x := 0
		while x < map.width:
			if not map.is_water(Vector2i(x, y)):
				x += 1
				continue
			var start := x
			while x < map.width and map.is_water(Vector2i(x, y)):
				x += 1
			var shape := RectangleShape2D.new()
			shape.size = Vector2((x - start) * map.cell, map.cell)
			var cs := CollisionShape2D.new()
			cs.shape = shape
			cs.position = Vector2((start + x) * 0.5 * map.cell, (y + 0.5) * map.cell)
			add_child(cs)


func shape_count() -> int:
	return get_child_count()
