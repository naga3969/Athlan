# version 0.1.1
class_name UiStyle
extends RefCounted
## Matières de l'interface (DA § Interface), toutes lues dans le manifeste (`ui`) :
## police pixel générée par assetgen, planche de bois en neuf morceaux, cartouche de touche,
## couleurs de la palette. Le texte est dessiné avec un pixel d'ombre dessous.

static var _font: Font
static var _panel: StyleBoxTexture
## Gardée ici : chargée à chaque `_draw` sans référence durable, la texture était libérée avant
## le rendu et le cartouche sortait tout blanc (passe de DA M2-9).
static var _key: Texture2D


static func data() -> Dictionary:
	return AssetsDB.manifest().get("ui", {})


static func font() -> Font:
	if _font == null:
		_font = load(data().get("font", "")) as Font
		if _font == null:
			push_error("Police pixel introuvable (lancer tools/assetgen/build.py)")
			_font = ThemeDB.fallback_font
	return _font


static func font_size() -> int:
	return int(data().get("font_size", 11))


static func line_height() -> int:
	return int(data().get("line_height", 12))


## Distance du haut d'une ligne à sa ligne de base (police pixel : 9 px).
static func ascent() -> int:
	return int(font().get_ascent(font_size()))


static func color(key: String) -> Color:
	return Color(data().get("colors", {}).get(key, "#ffffff"))


static func panel() -> StyleBoxTexture:
	if _panel == null:
		var p: Dictionary = data().get("panel", {})
		var m := float(p.get("margin", 4))
		_panel = StyleBoxTexture.new()
		_panel.texture = load(p.get("texture", ""))
		_panel.texture_margin_left = m
		_panel.texture_margin_right = m
		_panel.texture_margin_top = m
		_panel.texture_margin_bottom = m
		_panel.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		_panel.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return _panel


static func key_texture() -> Texture2D:
	if _key == null:
		_key = load(data().get("key", {}).get("texture", ""))
	return _key


static func text_width(text: String) -> float:
	return font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size()).x


## Dessine un texte avec un pixel d'ombre dessous. `baseline` = position de la ligne de base.
static func draw_text(ci: CanvasItem, baseline: Vector2, text: String, col: Color, shadow := true) -> void:
	var f := font()
	if shadow:
		ci.draw_string(f, baseline + Vector2(0, 1), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size(), color("shadow"))
	ci.draw_string(f, baseline, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size(), col)


## Cartouche de touche avec sa lettre ; `pos` = coin haut gauche.
static func draw_key(ci: CanvasItem, pos: Vector2, letter: String) -> void:
	var tex := key_texture()
	ci.draw_texture(tex, pos)
	var w := text_width(letter) - 1.0  # sans le pixel d'espacement final
	var x := pos.x + floorf((tex.get_width() - w) * 0.5)
	ci.draw_string(font(), Vector2(x, pos.y + 9), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size(), color("key_text"))


## Coupe un texte en lignes d'au plus `width` pixels (coupure aux espaces).
static func wrap(text: String, width: float) -> PackedStringArray:
	var lines: PackedStringArray = []
	for para in text.split("\n"):
		var line := ""
		for word in para.split(" ", false):
			var attempt := word if line.is_empty() else line + " " + word
			if line.is_empty() or text_width(attempt) <= width:
				line = attempt
			else:
				lines.append(line)
				line = word
		lines.append(line)
	return lines


## Applique la police pixel à un Label (horloge, menus), avec son ombre d'un pixel.
static func apply_to_label(label: Label, col: Color) -> void:
	label.add_theme_font_override("font", font())
	label.add_theme_font_size_override("font_size", font_size())
	label.add_theme_color_override("font_color", col)
	label.add_theme_color_override("font_shadow_color", color("shadow"))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.add_theme_constant_override("line_spacing", 0)
