# version 0.1.0
class_name CliffBody
extends StaticBody2D
## Rend les falaises (`%`) infranchissables : mêmes rectangles fusionnés par ligne que l'eau.
## Le dessin (face de roche, dessus du plateau) est fait par le shader du sol.


func setup(map: MapData) -> void:
	name = "Cliffs"
	WaterBody.add_rows(self, map, map.is_cliff)


func shape_count() -> int:
	return get_child_count()
