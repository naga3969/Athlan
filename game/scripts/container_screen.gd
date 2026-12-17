# version 0.3.0
class_name ContainerScreen
extends CanvasLayer
## Fenêtre du coffre (M3-3, MECANIQUES § Prendre, poser, donner, DA § Interface) : deux colonnes,
## le coffre à gauche et le sac à droite. Elle s'ouvre quand on active un coffre (Interaction
## émet `container_requested`) ; le temps s'arrête et le héros ne bouge plus, comme dans le sac.
##
##   ┌ Coffre ──────────────────── Appartient à : palefrenier ┐
##   │ Dans le coffre             │ Sac                      │
##   │ icône  nom          × n    │ icône  nom        × n    │
##   │ …                          │ …                        │
##   │ E Prendre   R Tout prendre      Porté 12,4 / 30 kg  Tab Fermer │
##   └───────────────────────────────────────────────────────┘
##
## Gauche / droite : colonne ; haut / bas : objet ; E ou Entrée : Prendre (colonne du coffre) ou
## Déposer (colonne du sac), un exemplaire à la fois ; R : Tout prendre ; Tab, I ou Échap : fermer.
## Souris : clic sur une ligne pour la choisir, sur une action pour la faire ; molette.
## Dans le coffre de quelqu'un, « Prendre » devient « Voler » (en rouge) et chaque prise retient
## les faits « vole:… » (WorldItems.note_theft) ; rien d'autre en M3. Un objet que le propriétaire
## a permis (M3-10, `~ permets … objet N`) se prend sans voler, dans la limite du nombre permis :
## sa ligne porte « permis » (avec le nombre), et le verbe suit la ligne choisie.

signal opened
signal closed

const PANEL := Rect2(70, 34, 500, 292)
const PAD := 8
const HEAD_Y := 22
const LIST_TOP := 40
const ROW_H := 18
const COL_W := 237
const COL_GAP := 10
const FOOTER_H := 20
const MESSAGE_TIME := 2.5
const CHEST := 0
const BAG := 1

var hero: Hero
var day_night: DayNight
var inventory: Inventory
var is_open := false
## Coffre ouvert (Prop) et sa clé dans WorldItems.
var chest: Node2D
var key := ""
var owner_name := ""
var title := "Coffre"
## Texte affiché quand le coffre est vide.
var empty_text := ""
## Colonne active (CHEST ou BAG), ligne choisie et défilement de chaque colonne.
var column := CHEST
var selected := [0, 0]
var scroll := [0, 0]
## Lignes : coffre [{id, count}], sac [{id, count, where}].
var rows := [[], []]
var message := ""
var _message_left := 0.0
var canvas: Control
var _action_rects: Dictionary = {}
var _veil: ColorRect


func setup(p_hero: Hero, dn: DayNight) -> void:
	hero = p_hero
	day_night = dn


func _ready() -> void:
	name = "ContainerScreen"
	layer = 8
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
	visible = false


# --- Ouvrir, fermer --------------------------------------------------------------------------

## Ouvre la fenêtre sur un coffre (un nœud qui a `container_key` et `owner_name`).
func open_for(p_chest: Node2D) -> void:
	if is_open:
		return
	chest = p_chest
	key = str(p_chest.get("container_key"))
	owner_name = str(p_chest.get("owner_name"))
	title = str(p_chest.interact.get("name", "Coffre"))
	empty_text = str(p_chest.interact.get("text", ""))
	inventory = Inventory.hero()
	inventory.age_to(Plants.now())  # M4-3
	is_open = true
	visible = true
	column = CHEST
	selected = [0, 0]
	scroll = [0, 0]
	message = ""
	if hero:
		hero.frozen = true
	if day_night:
		day_night.paused = true
	_rebuild()
	if rows[CHEST].is_empty() and not rows[BAG].is_empty():
		column = BAG
	opened.emit()


func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	chest = null
	if hero and is_instance_valid(hero):
		hero.frozen = false
	if day_night and is_instance_valid(day_night):
		day_night.paused = false
		day_night.apply_lights()  # une lanterne a pu être déposée
	closed.emit()


func _rebuild() -> void:
	rows[CHEST] = WorldItems.container_entries(key)
	rows[BAG] = inventory.entries()
	for c in 2:
		selected[c] = clampi(selected[c], 0, maxi(0, rows[c].size() - 1))
		_keep_visible(c)
	canvas.queue_redraw()


func visible_rows() -> int:
	return int((PANEL.size.y - LIST_TOP - FOOTER_H - 4) / ROW_H)


func _keep_visible(c: int) -> void:
	var n := visible_rows()
	if selected[c] < scroll[c]:
		scroll[c] = selected[c]
	elif selected[c] >= scroll[c] + n:
		scroll[c] = selected[c] - n + 1
	scroll[c] = clampi(scroll[c], 0, maxi(0, rows[c].size() - n))


func set_column(c: int) -> void:
	column = clampi(c, CHEST, BAG)
	canvas.queue_redraw()


func move_selection(d: int) -> void:
	if rows[column].is_empty():
		return
	selected[column] = clampi(selected[column] + d, 0, rows[column].size() - 1)
	_keep_visible(column)
	canvas.queue_redraw()


func selected_id(c := -1) -> String:
	var col := column if c < 0 else c
	if rows[col].is_empty():
		return ""
	return str(rows[col][selected[col]]["id"])


# --- Actions ---------------------------------------------------------------------------------

## Verbe de l'action principale dans la colonne active ("" = aucune).
func primary_verb() -> String:
	var id := selected_id()
	if id.is_empty():
		return ""
	if column == CHEST:
		return "Voler" if WorldItems.is_theft(key, id) else "Prendre"
	return "Déposer" if inventory.can_drop(id) else ""


func do_primary() -> void:
	match primary_verb():
		"Prendre", "Voler":
			take(selected_id(), 1)
		"Déposer":
			deposit(selected_id(), 1)


## Prend `n` exemplaires du coffre (s'arrête si le héros porte bien trop). Rend le nombre pris.
## Ce qui dépasse la permission est volé (M3-10).
func take(id: String, n := 1) -> int:
	var got := 0
	var stolen := 0
	while got < n and inventory.can_pick_up() and WorldItems.take_from_container(key, id, 1) == 1:
		stolen += _take_one(id)
		got += 1
	if got > 0:
		var item_name := ItemDB.name_of(id).to_lower()
		if stolen == 0:
			_say("Tu prends : %s%s." % [item_name, " × %d" % got if got > 1 else ""])
		elif stolen == got:
			_say("Tu voles : %s%s." % [item_name, " × %d" % got if got > 1 else ""])
		else:
			_say("Tu prends : %s × %d, et en voles %d." % [item_name, got - stolen, stolen])
	elif not inventory.can_pick_up():
		_say("Tu portes déjà bien trop lourd.")
	_after_change()
	return got


## Dépose `n` exemplaires du sac dans le coffre. Rend le nombre déposé.
func deposit(id: String, n := 1) -> int:
	if not inventory.can_drop(id):
		return 0
	var done := inventory.remove(id, n)
	WorldItems.put_in_container(key, id, done)
	if done > 0:
		_say("Tu déposes : %s." % ItemDB.name_of(id).to_lower())
	_after_change()
	return done


## Tout prendre : chaque pile du coffre, tant que le héros peut porter. Rend le nombre pris.
func take_all() -> int:
	var got := 0
	var stolen := 0
	var any_left := false
	for row: Dictionary in WorldItems.container_entries(key):
		var id: String = row["id"]
		var n := int(row["count"])
		for i in n:
			if not inventory.can_pick_up():
				any_left = true
				break
			WorldItems.take_from_container(key, id, 1)
			stolen += _take_one(id)
			got += 1
	if any_left:
		_say("Tu portes déjà bien trop lourd : le reste attendra.")
	elif got > 0:
		_say("Tu %s tout." % ("voles" if stolen > 0 else "prends"))
	_after_change()
	return got


## Un exemplaire déjà sorti du coffre passe dans le sac : permis s'il en reste, volé sinon (faits
## « vole:… »). Rend 1 s'il est volé, 0 sinon.
func _take_one(id: String) -> int:
	inventory.add(id, 1)
	if owner_name.is_empty() or WorldItems.use_allowance(key, id, 1) == 1:
		return 0
	_note_theft()
	return 1


## Vrai si « Tout prendre » volerait au moins un objet.
func take_all_steals() -> bool:
	if owner_name.is_empty():
		return false
	for row: Dictionary in rows[CHEST]:
		if WorldItems.allowance(key, str(row["id"])) < int(row["count"]):
			return true
	return false


func _note_theft() -> void:
	if owner_name.is_empty() or chest == null:
		return
	WorldItems.note_theft(str(chest.get("map_id")), chest.get("cell"), owner_name)


func _after_change() -> void:
	_rebuild()


func _say(text: String) -> void:
	message = text
	_message_left = MESSAGE_TIME if not text.is_empty() else 0.0
	canvas.queue_redraw()


func _process(delta: float) -> void:
	if _message_left > 0.0:
		_message_left -= delta
		if _message_left <= 0.0:
			message = ""
			canvas.queue_redraw()


# --- Entrées ---------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not is_open:
		return
	get_viewport().set_input_as_handled()  # rien ne passe au monde tant que la fenêtre est ouverte
	if event is InputEventMouseButton and event.pressed:
		_click(event)
		return
	if not event.is_pressed() or event.is_echo() and not _repeatable(event):
		return
	if event.is_action_pressed("inventory") or event.is_action_pressed("ui_cancel"):
		close()
	elif event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		set_column(CHEST)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		set_column(BAG)
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		move_selection(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		move_selection(1)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		do_primary()
	elif event.is_action_pressed("take_all"):
		take_all()


func _repeatable(event: InputEvent) -> bool:
	return event.is_action("move_up") or event.is_action("move_down") or event.is_action("ui_up") \
		or event.is_action("ui_down") or event.is_action("interact")


func _col_rect(c: int) -> Rect2:
	var x := PANEL.position.x + PAD + c * (COL_W + COL_GAP)
	return Rect2(x, PANEL.position.y + LIST_TOP, COL_W, visible_rows() * ROW_H)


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
	for a: String in _action_rects:
		if (_action_rects[a] as Rect2).has_point(p):
			if a == "primary":
				do_primary()
			elif a == "all":
				take_all()
			elif a == "close":
				close()
			return
	for c in 2:
		var r := _col_rect(c)
		if r.has_point(p):
			column = c
			var i: int = scroll[c] + int((p.y - r.position.y) / ROW_H)
			if i < rows[c].size():
				selected[c] = i
			canvas.queue_redraw()
			return
	if not PANEL.has_point(p):
		close()


# --- Dessin ----------------------------------------------------------------------------------

func _draw_screen() -> void:
	if inventory == null:
		return
	var ci := canvas
	var o := PANEL.position
	ci.draw_style_box(UiStyle.panel(), PANEL)
	var asc := UiStyle.ascent()
	var accent := UiStyle.color("accent")
	UiStyle.draw_text(ci, o + Vector2(PAD, 4 + asc), title, accent)
	if not owner_name.is_empty():
		var who := "Appartient à : " + owner_name
		UiStyle.draw_text(ci, o + Vector2(PANEL.size.x - PAD - UiStyle.text_width(who) + 1, 4 + asc), who, UiStyle.color("danger"))
	var heads := ["Dans le coffre", "Sac"]
	for c in 2:
		var x := _col_rect(c).position.x
		var on := c == column
		UiStyle.draw_text(ci, Vector2(x, o.y + HEAD_Y + asc - 1), heads[c], accent if on else UiStyle.color("dim"))
		if on:
			ci.draw_rect(Rect2(x, o.y + HEAD_Y + asc + 2, UiStyle.text_width(heads[c]) - 1.0, 1), accent)
		_draw_column(ci, c)
	_hline(ci, o.y + LIST_TOP - 4)
	_hline(ci, o.y + PANEL.size.y - FOOTER_H)
	ci.draw_rect(Rect2(o.x + PAD + COL_W + COL_GAP * 0.5, o.y + LIST_TOP - 3, 1, PANEL.size.y - LIST_TOP - FOOTER_H + 3), UiStyle.color("shadow"))
	_draw_footer(ci)


func _hline(ci: CanvasItem, y: float) -> void:
	ci.draw_rect(Rect2(PANEL.position.x + 4, y, PANEL.size.x - 8, 1), UiStyle.color("shadow"))


func _draw_column(ci: CanvasItem, c: int) -> void:
	var r := _col_rect(c)
	var asc := UiStyle.ascent()
	var list: Array = rows[c]
	if list.is_empty():
		var t := empty_text if c == CHEST else "Le sac est vide."
		var y := r.position.y + 4 + asc
		for l in UiStyle.wrap(t, COL_W - 20):
			UiStyle.draw_text(ci, Vector2(r.position.x + 10, y), l, UiStyle.color("dim"))
			y += UiStyle.line_height()
		return
	for k in visible_rows():
		var i: int = scroll[c] + k
		if i >= list.size():
			break
		var row: Dictionary = list[i]
		var y := r.position.y + k * ROW_H
		var on: bool = c == column and i == selected[c]
		if on:
			_draw_marker(ci, Vector2(r.position.x, y + 6))
		var id := str(row["id"])
		var tex := ItemDB.icon(id)
		if tex:
			ci.draw_texture(tex, Vector2(r.position.x + 6, y + 1))
		var base := y + 4 + asc - 1
		var col := UiStyle.color("accent") if on else UiStyle.color("text")
		var nm := ItemDB.name_of(id)
		UiStyle.draw_text(ci, Vector2(r.position.x + 26, base), nm, col)
		var cx := r.end.x - 2
		# M4-3 : palier d'une plante, en sourdine, s'il y a la place
		var tier := "" if not ItemState.has_state(id) else ItemState.tier_name(int(ItemState.parse(id)["quality"]))
		var tx := r.position.x + 26 + UiStyle.text_width(nm) + 5
		if not tier.is_empty() and tx + UiStyle.text_width(tier) < cx - 40:
			UiStyle.draw_text(ci, Vector2(tx, base), tier, UiStyle.color("dim"))
		if int(row["count"]) > 1:
			var ctxt := "×%d" % int(row["count"])
			cx -= UiStyle.text_width(ctxt) - 1
			UiStyle.draw_text(ci, Vector2(cx, base), ctxt, UiStyle.color("dim"))
			cx -= 6
		if c == CHEST and not owner_name.is_empty():
			var allowed := WorldItems.allowance(key, id)
			if allowed > 0:
				var ptxt := permit_label(allowed, int(row["count"]))
				cx -= UiStyle.text_width(ptxt) - 1
				UiStyle.draw_text(ci, Vector2(cx, base), ptxt, UiStyle.color("text"))
	if list.size() > visible_rows():
		var more := "%d / %d" % [selected[c] + 1, list.size()]
		UiStyle.draw_text(ci, Vector2(r.end.x - UiStyle.text_width(more), PANEL.end.y - FOOTER_H - 2), more, UiStyle.color("dim"))


## Mention d'une ligne permise : « permis » si tout ce qui est là l'est, sinon « 1 permis ».
static func permit_label(allowed: int, count: int) -> String:
	return "permis" if allowed >= count else "%d permis" % allowed


func _draw_footer(ci: CanvasItem) -> void:
	_action_rects.clear()
	var y := PANEL.end.y - FOOTER_H + 4
	var x := PANEL.position.x + PAD
	var verb := primary_verb()
	if not verb.is_empty():
		var kw := UiStyle.draw_key_label(ci, Vector2(x, y), "E")
		var vc := UiStyle.color("danger") if verb == "Voler" else UiStyle.color("text")
		UiStyle.draw_text(ci, Vector2(x + kw + 3, y + 9), verb, vc)
		var rw := kw + 3 + UiStyle.text_width(verb)
		_action_rects["primary"] = Rect2(x - 2, y - 2, rw + 4, 15)
		x += rw + 12
	if not rows[CHEST].is_empty():
		var steals := take_all_steals()
		var label := "Tout voler" if steals else "Tout prendre"
		var kw2 := UiStyle.draw_key_label(ci, Vector2(x, y), "R")
		UiStyle.draw_text(ci, Vector2(x + kw2 + 3, y + 9), label, UiStyle.color("danger") if steals else UiStyle.color("text"))
		var rw2 := kw2 + 3 + UiStyle.text_width(label)
		_action_rects["all"] = Rect2(x - 2, y - 2, rw2 + 4, 15)
		x += rw2 + 12
	# Message, ou poids porté
	var carried := inventory.carried_g()
	var tenths := ceili(carried / 100.0) * 100
	var info := message
	var info_col := UiStyle.color("dim")
	if info.is_empty():
		info = "Porté : %s / %s" % [ItemDB.format_weight(tenths).trim_suffix(" kg"), ItemDB.format_weight(inventory.capacity_g)]
		if not inventory.can_pick_up():
			info_col = UiStyle.color("accent")
	UiStyle.draw_text(ci, Vector2(x + 4, y + 9), info, info_col)
	var close_label := "Fermer"
	var cw := UiStyle.text_width(close_label)
	var kx := PANEL.end.x - PAD - cw - 3
	UiStyle.draw_text(ci, Vector2(kx, y + 9), close_label, UiStyle.color("dim"))
	var key_w := UiStyle.text_width("Tab") + 3.0
	UiStyle.draw_key_label(ci, Vector2(kx - key_w - 3, y), "Tab")
	_action_rects["close"] = Rect2(kx - key_w - 5, y - 2, key_w + cw + 8, 15)


## Marque de la ligne choisie : le même petit triangle que l'inventaire et les dialogues.
func _draw_marker(ci: CanvasItem, p: Vector2) -> void:
	for pass_i in 2:
		var col := UiStyle.color("shadow") if pass_i == 0 else UiStyle.color("accent")
		var q := p + (Vector2(0, 1) if pass_i == 0 else Vector2.ZERO)
		ci.draw_rect(Rect2(q, Vector2(1, 5)), col)
		ci.draw_rect(Rect2(q + Vector2(1, 1), Vector2(1, 3)), col)
		ci.draw_rect(Rect2(q + Vector2(2, 2), Vector2(1, 1)), col)
