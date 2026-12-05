# version 0.3.0
class_name Building
extends StaticBody2D
## Bâtiment modulaire (M1-4), construit à partir de son entrée « buildings » du manifeste :
## murs (couleur + normal map), toit à part (pour pouvoir l'effacer en M1-5),
## collision sur toute l'emprise au sol, fenêtres éclairées à la tombée du jour.
## L'origine du nœud = le milieu bas de la case d'ancrage (cf. MapData) : elle règle le tri en profondeur.
## Le toit s'efface (M1-5) quand le personnage suivi (`watched`, le héros) passe derrière ou dedans.
## Une cheminée (manifeste « chimney ») fume en continu (M1-9), poussée vers l'est par le vent.

## Opacité du toit quand le héros est dessous : assez pour deviner sa forme, assez peu pour voir le héros.
const ROOF_HIDDEN_ALPHA := 0.25
## Vitesse du fondu (opacité par seconde).
const ROOF_FADE_SPEED := 4.0
## Silhouette du héros relative à ses pieds (personnages de 16 × 32).
const BODY := Rect2(-7, -30, 14, 30)

var building_name := ""
var walls: Sprite2D
var roof: Sprite2D
var lights: Array[PointLight2D] = []
var smoke: ChimneySmoke
## Rectangle opaque du toit, relatif à l'origine du bâtiment (manifeste « roof_rect »).
var roof_rect := Rect2()
## Emprise au sol, relative à l'origine du bâtiment (manifeste « footprint »).
var footprint := Rect2()
## Personnage dont on suit la position pour effacer le toit (posé par main.gd).
var watched: Node2D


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
	var rr: Array = d.get("roof_rect", [0, 0, 0, 0])
	roof_rect = Rect2(rr[0], rr[1], rr[2], rr[3])
	var fp: Array = d["footprint"]
	footprint = Rect2(fp[0], fp[1], fp[2], fp[3])
	var shape := RectangleShape2D.new()
	shape.size = Vector2(fp[2], fp[3])
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(fp[0] + fp[2] * 0.5, fp[1] + fp[3] * 0.5)
	add_child(cs)
	for ld: Dictionary in d.get("lights", []):
		_add_window_light(ld)
	if d.has("chimney"):
		_add_smoke(Vector2(d["chimney"][0], d["chimney"][1]))


## Vrai si un personnage dont les pieds sont en `feet` (coordonnées du parent) est caché par le toit :
## sa silhouette touche le toit et il est derrière la façade, ou il est dans l'emprise (passe-muraille).
func roof_hides(feet: Vector2) -> bool:
	var local := feet - position
	if local.y > 0.0:
		return false
	if footprint.has_point(local):
		return true
	return roof_rect.intersects(Rect2(local + BODY.position, BODY.size))


func _process(delta: float) -> void:
	if roof == null or watched == null or not is_instance_valid(watched):
		return
	var target := ROOF_HIDDEN_ALPHA if roof_hides(watched.position) else 1.0
	roof.modulate.a = move_toward(roof.modulate.a, target, ROOF_FADE_SPEED * delta)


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


## Fumée de cheminée (ChimneySmoke), dessinée au-dessus du toit.
func _add_smoke(at: Vector2) -> void:
	smoke = ChimneySmoke.new()
	smoke.setup(float(building_name.hash() % 1000) / 100.0)
	smoke.position = at
	add_child(smoke)
