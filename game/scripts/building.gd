# version 0.1.0
class_name Building
extends StaticBody2D
## Bâtiment modulaire (M1-4), construit à partir de son entrée « buildings » du manifeste :
## murs (couleur + normal map), toit à part (pour pouvoir l'effacer en M1-5),
## collision sur toute l'emprise au sol, fenêtres éclairées à la tombée du jour.
## L'origine du nœud = le milieu bas de la case d'ancrage (cf. MapData) : elle règle le tri en profondeur.

var building_name := ""
var walls: Sprite2D
var roof: Sprite2D
var lights: Array[PointLight2D] = []


func setup(b_name: String) -> void:
	building_name = b_name
	name = b_name.capitalize().replace(" ", "")
	var d := AssetsDB.building(b_name)
	if d.is_empty():
		push_error("Bâtiment inconnu dans le manifeste : " + b_name)
		return
	var offset := -Vector2(d["pivot"][0], d["pivot"][1])
	walls = _sprite("Walls", d["texture"], d["normal"], offset)
	roof = _sprite("Roof", d["roof"], d["roof_normal"], offset)
	var fp: Array = d["footprint"]
	var shape := RectangleShape2D.new()
	shape.size = Vector2(fp[2], fp[3])
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(fp[0] + fp[2] * 0.5, fp[1] + fp[3] * 0.5)
	add_child(cs)
	for ld: Dictionary in d.get("lights", []):
		_add_window_light(ld)


func _sprite(n: String, tex: String, nrm: String, offset: Vector2) -> Sprite2D:
	var spr := Sprite2D.new()
	spr.name = n
	spr.centered = false
	spr.texture = AssetsDB.canvas_texture(tex, nrm)
	spr.offset = offset
	add_child(spr)
	return spr


## Fenêtre éclairée : une lueur serrée et forte fait briller la vitre ; au rez-de-chaussée,
## une seconde lumière, plus large, déborde sur le mur et le sol devant la façade.
## Groupe « lamps » : allumées avec les lampadaires (crépuscule et nuit).
func _add_window_light(ld: Dictionary) -> void:
	var at := Vector2(ld["offset"][0], ld["offset"][1])
	_light(at, 3.0, 16.0, 2.0)
	if ld.get("kind", "") == "ground":
		_light(at + Vector2(0, 12), 1.1, 64.0, 10.0)


func _light(at: Vector2, energy: float, radius: float, height: float) -> void:
	var l := PointLight2D.new()
	l.texture = AssetsDB.light_texture()
	l.color = Color("#ffa850")
	l.position = at
	l.energy = energy
	l.texture_scale = radius / 128.0
	l.height = height
	l.enabled = false
	l.add_to_group("lamps")
	add_child(l)
	lights.append(l)
