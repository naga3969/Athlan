# version 0.5.1
class_name ExchangeNotice
extends CanvasLayer
## Petite notification des échanges (M3-4) : « + Pain de seigle », « – 1 ◎ », en haut à gauche,
## sur une planche de l'interface, quelques secondes. Les plus récentes en bas de la pile.
## Calque à part, au-dessus de la boîte de dialogue : la nuit ne l'assombrit pas.
## M3-6 : aussi les annonces des quêtes (« Nouvelle quête — Les pommes du jardinier »), plus
## longues (QUEST_TIME), avec le texte de l'étape en dessous (`push_quest`).
## Passe de DA de M3 : tant qu'un écran plein (sac, coffre, journal, grande carte, pause) est
## ouvert, la pile se cache et ses minuteries s'arrêtent ; elle reprend à la fermeture.

## Durée d'affichage d'une ligne, en secondes.
const SHOW_TIME := 3.0
## Durée d'une annonce de quête (M3-6).
const QUEST_TIME := 5.0
## Largeur du texte d'une annonce de quête, au plus (le texte de l'étape passe à la ligne).
const QUEST_W := 300.0
## Lignes de texte d'étape montrées sous une annonce, au plus.
const QUEST_LINES := 2
const MAX_LINES := 4
const MARGIN := 6
const LINE_H := 20
## Écrans pleins de `Main` qui retiennent la pile (passe de DA de M3).
const SCREENS := ["inventory_screen", "container_screen", "alchemy_screen", "journal", "books_screen", "mini_map", "pause_menu"]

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


## Annonce de quête (M3-6) : `head` en accent ou en sourdine (« Nouvelle quête », « Quête
## réussie »), suivi du titre ; `body` (le texte de l'étape) en dessous, coupé à `max_lines` lignes
## (QUEST_LINES ; 3 pour ce qu'on ressent en usant d'une préparation, M4-5c).
func push_quest(head: String, title: String, body := "", tone := "accent", max_lines := QUEST_LINES) -> void:
	var wrapped := UiStyle.wrap(body, QUEST_W) if not body.is_empty() else PackedStringArray()
	if wrapped.size() > max_lines:
		wrapped = wrapped.slice(0, max_lines)
		wrapped[max_lines - 1] = wrapped[max_lines - 1].trim_suffix(".") + "…"
	lines.append({"change": {"quest": true, "head": head, "title": title, "body": wrapped, "tone": tone},
		"left": QUEST_TIME})
	while lines.size() > MAX_LINES:
		lines.pop_front()
	canvas.queue_redraw()


## Ajoute une ligne ; deux échanges du même objet dans le même sens se cumulent.
func push(change: Dictionary) -> void:
	for l in lines:
		var c: Dictionary = l["change"]
		if c.has("quest"):
			continue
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


## Vrai si un écran plein est ouvert (passe de DA de M3) : une annonce glissée sous sa planche
## se lisait à moitié à travers le voile, et finissait de s'écouler sans être vue.
func screen_open() -> bool:
	var main := get_parent()  # le jeu (`Main`) : le premier parent qui tient les écrans
	while main != null and not ("pause_menu" in main):
		main = main.get_parent()
	if main == null:
		return false
	for k in SCREENS:
		var s = main.get(k)
		if s is Object and is_instance_valid(s) and s.get("is_open") == true:
			return true
	return false


## Texte d'une ligne sans les pièces : « + Pain de seigle ×2 », « – » (suivi des pièces).
static func label(change: Dictionary) -> String:
	var sign := "+ " if change["gain"] else "– "
	var id := str(change["id"])
	if id.is_empty():
		return sign
	var t: String = sign + ItemDB.name_of(id)
	var st := ItemState.short_label(id)  # M4-3 : « + Fleurs de muguet (bonne) »
	if not st.is_empty():
		t += " (%s)" % st
	if int(change["n"]) > 1:
		t += " ×%d" % int(change["n"])
	return t


func _process(delta: float) -> void:
	var held := screen_open()
	canvas.visible = not held
	if lines.is_empty() or held:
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
		if c.has("quest"):
			y += _draw_quest(c, y) + 2
			continue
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


## Une annonce de quête à la hauteur `y` ; rend sa hauteur.
func _draw_quest(c: Dictionary, y: float) -> float:
	var asc := UiStyle.ascent()
	var lh := UiStyle.line_height()
	var head := str(c["head"]) + " — "
	var body: PackedStringArray = c["body"]
	var w := UiStyle.text_width(head) + UiStyle.text_width(c["title"])
	for b in body:
		w = maxf(w, UiStyle.text_width(b))
	var h := LINE_H - 2 + body.size() * lh
	var r := Rect2(MARGIN, y, w + 10.0, h)
	canvas.draw_style_box(UiStyle.panel(), r)
	var x := r.position.x + 5
	var base := r.position.y + 3 + asc
	var tone := UiStyle.color(str(c["tone"]))
	UiStyle.draw_text(canvas, Vector2(x, base), head, tone)
	UiStyle.draw_text(canvas, Vector2(x + UiStyle.text_width(head), base), c["title"], UiStyle.color("text"))
	for b in body:
		base += lh
		UiStyle.draw_text(canvas, Vector2(x, base), b, UiStyle.color("dim"))
	return h
