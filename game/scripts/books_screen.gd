# version 0.1.1
class_name BooksScreen
extends CanvasLayer
## L'écran des grands livres (M4-11a, `docs/mecaniques/grands-livres.md` § 5) : L l'ouvre et le
## ferme, Échap le ferme ; le temps s'arrête et le héros ne bouge plus, comme pour le carnet. Un
## onglet par livre (`Books.all()`), la liste des pages par chapitre à gauche, la page à droite :
## l'écran ne connaît aucun livre en particulier, il dessine ce que chacun déclare (`Book`).

signal opened
signal closed

const PANEL := Rect2(70, 34, 500, 292)
const PAD := 8
const TABS_Y := 22
const LIST_TOP := 40
const ROW_H := 16
const LIST_W := 196
const DETAIL_X := 216
const FOOTER_H := 20

var hero: Hero
var day_night: DayNight
var is_open := false
var books: Array[Book] = []
var tab := 0
## Lignes de la liste : {head: chapitre} ou {page: identifiant, title, state}.
var rows: Array[Dictionary] = []
var selected := 0
var scroll := 0
var canvas: Control
var _veil: ColorRect
var _tab_rects: Array[Rect2] = []
var _close_rect := Rect2()
## Dessins des pages, gardés ici : une texture libérée avant le rendu s'affiche en blanc.
var _pictures: Dictionary = {}


func setup(p_hero: Hero, dn: DayNight) -> void:
	hero = p_hero
	day_night = dn


func _ready() -> void:
	name = "BooksScreen"
	layer = 8
	books = Books.all()
	_veil = ColorRect.new()
	_veil.color = Color(UiStyle.color("shadow"), 0.55)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_veil)
	canvas = Control.new()
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.draw.connect(_draw_screen)
	add_child(canvas)
	_veil.visible = false
	canvas.visible = false


# --- Ouvrir, fermer --------------------------------------------------------------------------

func open() -> void:
	if is_open:
		return
	is_open = true
	_veil.visible = true
	canvas.visible = true
	if hero:
		hero.frozen = true
	if day_night:
		day_night.paused = true
	_fill_rows()
	opened.emit()


func close() -> void:
	if not is_open:
		return
	is_open = false
	_veil.visible = false
	canvas.visible = false
	if hero:
		hero.frozen = false
	if day_night:
		day_night.paused = false
	closed.emit()


# --- Liste -----------------------------------------------------------------------------------

func book() -> Book:
	return books[tab]


func set_tab(i: int) -> void:
	tab = posmod(i, books.size())
	selected = 0
	scroll = 0
	_fill_rows()


func _fill_rows() -> void:
	var keep := selected_page()  # on rouvre à la page où l'on était
	rows.clear()
	var chapter := ""
	for p: Dictionary in book().pages():
		if p["chapter"] != chapter:
			chapter = p["chapter"]
			rows.append({"head": chapter})
		rows.append({"page": p["id"], "title": p["title"], "state": p["state"]})
	selected = clampi(selected, 0, maxi(0, rows.size() - 1))
	if not keep.is_empty():
		select_page(keep)
	_skip_heads(1)
	_keep_visible()
	canvas.queue_redraw()


func selected_page() -> String:
	return "" if selected >= rows.size() else str(rows[selected].get("page", ""))


## Va à la page `id` du livre ouvert. Rend faux si elle n'y est pas (encore).
func select_page(id: String) -> bool:
	for i in rows.size():
		if rows[i].get("page", "") == id:
			selected = i
			_keep_visible()
			canvas.queue_redraw()
			return true
	return false


## La sélection ne s'arrête pas sur un titre de chapitre : elle va au suivant dans le sens `d`, ou
## revient s'il n'y a plus rien.
func _skip_heads(d: int) -> void:
	for step: int in [d, -d]:
		var i := selected
		while i >= 0 and i < rows.size() and rows[i].has("head"):
			i += step
		if i >= 0 and i < rows.size():
			selected = i
			return


func move_selection(d: int) -> void:
	if rows.is_empty():
		return
	selected = clampi(selected + d, 0, rows.size() - 1)
	_skip_heads(d)
	_keep_visible()
	canvas.queue_redraw()


func visible_rows() -> int:
	return int((PANEL.size.y - LIST_TOP - FOOTER_H - 4) / ROW_H)


func _keep_visible() -> void:
	var n := visible_rows()
	var top := selected
	if top > 0 and rows[top - 1].has("head"):
		top -= 1  # on voit le chapitre de la page choisie
	if top < scroll:
		scroll = top
	elif selected >= scroll + n:
		scroll = selected - n + 1
	scroll = clampi(scroll, 0, maxi(0, rows.size() - n))


# --- Entrées ---------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not is_open:
		if event.is_action_pressed("books") and not event.is_echo() and _may_open():
			open()
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()  # rien ne passe au monde tant que les livres sont ouverts
	if event is InputEventMouseButton and event.pressed:
		_click(event)
		return
	var vertical := event.is_action("move_up") or event.is_action("move_down") or event.is_action("ui_up") or event.is_action("ui_down")
	if not event.is_pressed() or event.is_echo() and not vertical:
		return
	if event.is_action("books") or event.is_action("ui_cancel"):
		close()
	elif event.is_action("move_left") or event.is_action("ui_left"):
		set_tab(tab - 1)
	elif event.is_action("move_right") or event.is_action("ui_right"):
		set_tab(tab + 1)
	elif event.is_action("move_up") or event.is_action("ui_up"):
		move_selection(-1)
	elif event.is_action("move_down") or event.is_action("ui_down"):
		move_selection(1)


## Pas de livre par-dessus une conversation, un autre écran ou un passage de porte.
func _may_open() -> bool:
	if hero == null or not is_instance_valid(hero):
		return false
	var main := get_parent()
	if main == null:
		return true
	if main.get("travelling") == true:
		return false
	var inter = main.get("interaction")
	if inter != null and is_instance_valid(inter) and inter.showing != null:
		return false
	for k in ["inventory_screen", "container_screen", "alchemy_screen", "pause_menu", "journal", "mini_map"]:
		var s = main.get(k)
		if s != null and is_instance_valid(s) and s.is_open:
			return false
	return true


func _click(event: InputEventMouseButton) -> void:
	var p: Vector2 = event.position
	if event.button_index == MOUSE_BUTTON_WHEEL_UP:
		move_selection(-1)
		return
	if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		move_selection(1)
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	for i in _tab_rects.size():
		if _tab_rects[i].has_point(p):
			set_tab(i)
			return
	var list := Rect2(PANEL.position + Vector2(PAD, LIST_TOP), Vector2(LIST_W, visible_rows() * ROW_H))
	if list.has_point(p):
		var i := scroll + int((p.y - list.position.y) / ROW_H)
		if i < rows.size() and rows[i].has("page"):
			selected = i
			canvas.queue_redraw()
		return
	if not PANEL.has_point(p) or _close_rect.has_point(p):
		close()


# --- Dessin ----------------------------------------------------------------------------------

func _draw_screen() -> void:
	var ci := canvas
	var o := PANEL.position
	ci.draw_style_box(UiStyle.panel(), PANEL)
	var asc := UiStyle.ascent()
	var accent := UiStyle.color("accent")
	UiStyle.draw_text(ci, o + Vector2(PAD, 4 + asc), "Grands livres", accent)
	_tab_rects.clear()
	var x := o.x + PAD
	for i in books.size():
		var label := books[i].title()
		var w := UiStyle.text_width(label) - 1.0
		_tab_rects.append(Rect2(x - 3, o.y + TABS_Y - 2, w + 6, 13))
		UiStyle.draw_text(ci, Vector2(x, o.y + TABS_Y + asc - 1), label, accent if i == tab else UiStyle.color("dim"))
		if i == tab:
			ci.draw_rect(Rect2(x, o.y + TABS_Y + asc + 2, w, 1), accent)
		x += w + 12
	var line := UiStyle.color("shadow")
	ci.draw_rect(Rect2(o.x + 4, o.y + LIST_TOP - 4, PANEL.size.x - 8, 1), line)
	ci.draw_rect(Rect2(o.x + 4, PANEL.end.y - FOOTER_H, PANEL.size.x - 8, 1), line)
	ci.draw_rect(Rect2(o.x + DETAIL_X - 10, o.y + LIST_TOP - 3, 1, PANEL.size.y - LIST_TOP - FOOTER_H + 3), line)
	_draw_list(ci)
	_draw_page(ci)
	_draw_footer(ci)


func _draw_list(ci: CanvasItem) -> void:
	var o := PANEL.position + Vector2(PAD, LIST_TOP)
	var asc := UiStyle.ascent()
	if rows.is_empty():
		UiStyle.draw_text(ci, o + Vector2(6, 4 + asc), book().empty_text(), UiStyle.color("dim"))
		return
	for k in mini(visible_rows(), rows.size() - scroll):
		var row := rows[scroll + k]
		var y := o.y + k * ROW_H
		var base := y + 3 + asc - 1
		if row.has("head"):
			UiStyle.draw_text(ci, Vector2(o.x, base), str(row["head"]).to_upper(), UiStyle.color("dim"))
			ci.draw_rect(Rect2(o.x, y + ROW_H - 3, LIST_W - 4, 1), UiStyle.color("shadow"))
			continue
		var col := "text" if int(row["state"]) == Book.OPEN else "dim"
		if scroll + k == selected:
			UiStyle.draw_marker(ci, Vector2(o.x, y + 5))
			col = "accent"
		UiStyle.draw_text(ci, Vector2(o.x + 15, base), UiStyle.fit(str(row["title"]), LIST_W - 22), UiStyle.color(col))


## La page : le dessin à l'échelle 2, son titre et ses faits à côté, puis ses lignes et les notes.
func _draw_page(ci: CanvasItem) -> void:
	var page := selected_page()
	if page.is_empty():
		return
	var c := book().content(page)
	var o := PANEL.position + Vector2(DETAIL_X, LIST_TOP)
	var w := PANEL.size.x - DETAIL_X - PAD
	var asc := UiStyle.ascent()
	var lh := UiStyle.line_height()
	var tx := o.x
	var pic_bottom := o.y
	if not str(c["texture"]).is_empty() and ResourceLoader.exists(str(c["texture"])):
		var tex := picture(str(c["texture"]))
		var sz := tex.get_size() * 2.0
		ci.draw_style_box(UiStyle.panel(), Rect2(o + Vector2(-2, -2), sz + Vector2(4, 4)))
		ci.draw_texture_rect(tex, Rect2(o, sz), false)
		tx += sz.x + 8
		pic_bottom = o.y + sz.y + 2
	var tw := o.x + w - tx
	UiStyle.draw_text(ci, Vector2(tx, o.y + asc), UiStyle.fit(str(c["title"]), tw), UiStyle.color("accent"))
	var y := o.y + 14 + asc
	for f: String in c["facts"]:
		for l in UiStyle.wrap(f, tw):
			UiStyle.draw_text(ci, Vector2(tx, y), l, UiStyle.color("dim"))
			y += lh
	y = maxf(y + 4, pic_bottom + 6 + asc)
	var bottom := PANEL.end.y - FOOTER_H - 4
	for ln: Array in c["body"]:
		if str(ln[0]) == "gap":
			y += 4
			continue
		for l in UiStyle.wrap(str(ln[1]), w):
			if y > bottom:
				return
			UiStyle.draw_text(ci, Vector2(o.x, y), l, UiStyle.color(str(ln[0])))
			y += lh


func picture(path: String) -> Texture2D:
	if not _pictures.has(path):
		_pictures[path] = load(path)
	return _pictures[path]


func _draw_footer(ci: CanvasItem) -> void:
	var y := PANEL.end.y - FOOTER_H + 4
	UiStyle.draw_text(ci, Vector2(PANEL.position.x + PAD, y + 9), book().count_text(), UiStyle.color("dim"))
	var kx := PANEL.end.x - PAD - UiStyle.text_width("Fermer") - 3
	UiStyle.draw_text(ci, Vector2(kx, y + 9), "Fermer", UiStyle.color("dim"))
	var key_w := maxf(UiStyle.key_texture().get_width(), UiStyle.text_width("L") + 3.0)
	UiStyle.draw_key_label(ci, Vector2(kx - key_w - 3, y), "L")
	_close_rect = Rect2(kx - key_w - 5, y - 2, PANEL.end.x - kx + key_w, 15)
