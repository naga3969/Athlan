# version 0.4.0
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


## Cartouche élargi pour un mot (« Tab », « Échap », M3-2) : bords de 3 px de la texture,
## milieu étiré. Une lettre large (« M », M3-7) l'élargit aussi. Rend la largeur dessinée.
static func draw_key_label(ci: CanvasItem, pos: Vector2, label: String) -> float:
	if label.length() <= 1 and text_width(label) - 1.0 <= key_texture().get_width() - 4:
		draw_key(ci, pos, label)
		return float(key_texture().get_width())
	var tex := key_texture()
	var th := float(tex.get_height())
	var tw := float(tex.get_width())
	var text_w := text_width(label) - 1.0
	var w := maxf(tw, text_w + 4.0)
	var edge := 3.0
	ci.draw_texture_rect_region(tex, Rect2(pos, Vector2(edge, th)), Rect2(0, 0, edge, th))
	ci.draw_texture_rect_region(tex, Rect2(pos + Vector2(edge, 0), Vector2(w - edge * 2.0, th)), Rect2(edge, 0, tw - edge * 2.0, th))
	ci.draw_texture_rect_region(tex, Rect2(pos + Vector2(w - edge, 0), Vector2(edge, th)), Rect2(tw - edge, 0, edge, th))
	var x := pos.x + floorf((w - text_w) * 0.5)
	ci.draw_string(font(), Vector2(x, pos.y + 9), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size(), color("key_text"))
	return w


## Écart entre le nombre et sa pièce, puis entre deux pièces (M3-3b).
const COIN_GAP := 2
const COIN_SPACE := 6


## Largeur d'un montant dessiné en pièces (« 1 ◎ 3 ◎ 6 ◎ »), voir `draw_coins`.
static func coins_width(piastres: int) -> float:
	var w := 0.0
	for part in Money.split(piastres):
		var tex := Money.coin_icon(part[0])
		w += text_width(str(part[1])) - 1.0 + COIN_GAP + (tex.get_width() if tex else 0) + COIN_SPACE
	return maxf(w - COIN_SPACE, 0.0)


## Montant en pièces (M3-3b, INBOX du 2026-12-07) : pour chaque pièce, le nombre puis son image,
## centrée sur le milieu des minuscules. `baseline` = ligne de base du texte, bord gauche.
## Rend la largeur dessinée. Rien n'est dessiné pour 0.
static func draw_coins(ci: CanvasItem, baseline: Vector2, piastres: int, col: Color) -> float:
	var x := baseline.x
	var mid := baseline.y - 3.0
	for part in Money.split(piastres):
		var n := str(part[1])
		draw_text(ci, Vector2(x, baseline.y), n, col)
		x += text_width(n) - 1.0 + COIN_GAP
		var tex := Money.coin_icon(part[0])
		if tex:
			ci.draw_texture(tex, Vector2(x, floorf(mid - (tex.get_height() - 1) * 0.5)))
			x += tex.get_width()
		x += COIN_SPACE
	return maxf(x - COIN_SPACE - baseline.x, 0.0)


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


## Coupe un texte trop long d'un « … ».
static func fit(text: String, width: float) -> String:
	if text_width(text) <= width:
		return text
	var t := text
	while t.length() > 1 and text_width(t + "…") > width:
		t = t.substr(0, t.length() - 1)
	return t.strip_edges() + "…"


## Marque de la ligne choisie d'une liste : un petit triangle.
static func draw_marker(ci: CanvasItem, p: Vector2) -> void:
	for pass_i in 2:
		var col := color("shadow") if pass_i == 0 else color("accent")
		var q := p + (Vector2(0, 1) if pass_i == 0 else Vector2.ZERO)
		ci.draw_rect(Rect2(q, Vector2(1, 5)), col)
		ci.draw_rect(Rect2(q + Vector2(1, 1), Vector2(1, 3)), col)
		ci.draw_rect(Rect2(q + Vector2(2, 2), Vector2(1, 1)), col)


## Applique la police pixel à un Label (horloge, menus), avec son ombre d'un pixel.
static func apply_to_label(label: Label, col: Color) -> void:
	label.add_theme_font_override("font", font())
	label.add_theme_font_size_override("font_size", font_size())
	label.add_theme_color_override("font_color", col)
	label.add_theme_color_override("font_shadow_color", color("shadow"))
	label.add_theme_constant_override("shadow_offset_x", 0)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.add_theme_constant_override("line_spacing", 0)
