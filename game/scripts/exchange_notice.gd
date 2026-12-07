# version 0.1.0
class_name ExchangeNotice
extends CanvasLayer
## Petite notification des échanges (M3-4) : « + Pain de seigle », « – 1 ◎ », en haut à gauche,
## sur une planche de l'interface, quelques secondes. Les plus récentes en bas de la pile.
## Calque à part, au-dessus de la boîte de dialogue : la nuit ne l'assombrit pas.

## Durée d'affichage d'une ligne, en secondes.
const SHOW_TIME := 3.0
const MAX_LINES := 4
const MARGIN := 6
const LINE_H := 20

## Notification en jeu (celle d'`Interaction`), pour `announce` ; null hors du jeu.
static var current: ExchangeNotice

## Lignes affichées : {change (comme `Dialogue.exchanged`), left}.
var lines: Array[Dictionary] = []
var canvas: Control


func _ready() -> void:
	name = "ExchangeNotice"
	layer = 7
	canvas = Control.new()
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.draw.connect(_draw_lines)
	add_child(canvas)
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


## Annonce un échange hors d'un dialogue (objet ramassé au sol) ; sans effet hors du jeu.
static func announce(change: Dictionary) -> void:
	if current != null and is_instance_valid(current):
		current.push(change)


## Ajoute une ligne ; deux échanges du même objet dans le même sens se cumulent.
func push(change: Dictionary) -> void:
	for l in lines:
		var c: Dictionary = l["change"]
		if c["gain"] == change["gain"] and c["id"] == change["id"]:
			c["n"] = int(c["n"]) + int(change["n"])
			c["piastres"] = int(c["piastres"]) + int(change["piastres"])
			l["left"] = SHOW_TIME
			canvas.queue_redraw()
			return
	lines.append({"change": change.duplicate(), "left": SHOW_TIME})
	while lines.size() > MAX_LINES:
		lines.pop_front()
	canvas.queue_redraw()


## Texte d'une ligne sans les pièces : « + Pain de seigle ×2 », « – » (suivi des pièces).
static func label(change: Dictionary) -> String:
	var sign := "+ " if change["gain"] else "– "
	var id := str(change["id"])
	if id.is_empty():
		return sign
	var t: String = sign + str(ItemDB.item(id).get("name", id))
	if int(change["n"]) > 1:
		t += " ×%d" % int(change["n"])
	return t


func _process(delta: float) -> void:
	if lines.is_empty():
		return
	for l in lines:
		l["left"] = float(l["left"]) - delta
	var before := lines.size()
	lines = lines.filter(func(l: Dictionary) -> bool: return float(l["left"]) > 0.0)
	if lines.size() != before:
		canvas.queue_redraw()


func _draw_lines() -> void:
	var asc := UiStyle.ascent()
	var y := float(MARGIN)
	for l in lines:
		var c: Dictionary = l["change"]
		var t := label(c)
		var tex: Texture2D = ItemDB.icon(c["id"]) if not str(c["id"]).is_empty() else null
		var w := UiStyle.text_width(t) + 10.0
		if tex:
			w += 18.0
		if str(c["id"]).is_empty():
			w += UiStyle.coins_width(int(c["piastres"])) + 2.0
		var r := Rect2(MARGIN, y, w, LINE_H - 2)
		canvas.draw_style_box(UiStyle.panel(), r)
		var col := UiStyle.color("accent") if c["gain"] else UiStyle.color("text")
		var x := r.position.x + 5
		var base := r.position.y + 3 + asc
		var sign := t.substr(0, 2)
		UiStyle.draw_text(canvas, Vector2(x, base), sign, col)
		x += UiStyle.text_width(sign)
		if tex:
			canvas.draw_texture(tex, Vector2(x, r.position.y + 1))
			x += 18
		if str(c["id"]).is_empty():
			UiStyle.draw_coins(canvas, Vector2(x, base), int(c["piastres"]), col)
		else:
			UiStyle.draw_text(canvas, Vector2(x, base), t.substr(2), col)
		y += LINE_H
