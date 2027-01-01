# version 0.7.0
class_name AlchemyScreen
extends CanvasLayer
## Fenêtre de la trousse d'alchimiste (M4-5b, `docs/mecaniques/alchimie-trois-phases.md` § 1 à § 3, D-072). Elle
## s'ouvre par E Ouvrir sur la trousse, dans le sac ; Échap ou Tab la ferment. Comme le sac, elle
## arrête le temps du monde et le héros ; un geste, lui, fait passer d'un coup le temps qu'il prend.
##
##   ┌ Trousse d'alchimiste ─────────────────────────────────────────────────┐
##   │ Ingrédients et préparations │ Geste      │ Donne                       │
##   │ liste (icône, nom, état, ×n)│ ▸ Piler     │ icône, nom ×n              │
##   │                             │   Macérer   │ composants (« ? » inconnus)│
##   │                             │   …         │ Prend : 10 min             │
##   │ message                         E Faire   R Toute la pile   Échap Fermer │
##   └───────────────────────────────────────────────────────────────────────┘
##
## Haut / bas : ingrédient ; gauche / droite : geste ; E : faire le geste sur une dose ; R : sur
## toute la pile. Mélanger : E pose le premier extrait (« Avec quoi ? »), on en choisit un second, E
## mélange ; Échap repose le premier. **Mettre en base** (M4-12a) : E pose l'extrait, la liste montre
## alors les bases du sac ; gauche / droite : 1, 2 ou 3 doses ; E lie. Souris : clic sur une ligne, un geste, une action.
## La règle des gestes est dans `AlchemyKit`.
##
## À la **table d'alchimiste** (M4-5d, `open_table`) : la même fenêtre, titrée « Table
## d'alchimiste », avec les gestes qui demandent un feu ou un alambic (`AlchemyKit.TABLE_GESTURES`) ; la trousse n'y est pas
## nécessaire. Analyser montre la chance de réussite et ce que l'analyse consomme. Conjoindre
## (M4-12d) ne dit pas d'avance ce qu'une union jamais essayée donnerait, et n'en tente qu'une à la fois.
##
## M4-5e : à la table, une dernière ligne, **Refaire** : la liste de gauche montre alors les
## préparations réussies du grimoire ; E refait la recette choisie d'un coup (`AlchemyKit.redo`).

signal opened
signal closed

const PANEL := Rect2(70, 34, 500, 292)
const PAD := 8
const HEAD_Y := 22
const LIST_TOP := 40
const ROW_H := 18
const LIST_W := 214
const GEST_X := 234
const GEST_W := 82
const OUT_X := 330
const FOOTER_H := 20
const MESSAGE_TIME := 3.0
const TABLE_TITLE := "Table d'alchimiste"

var hero: Hero
var day_night: DayNight
var inventory: Inventory
var is_open := false
## Ouverte à la table d'alchimiste (M4-5d) plutôt que sur la trousse.
var at_table := false
## Lignes : {key, count}, une par pile (tous sacs confondus).
var rows: Array[Dictionary] = []
var selected := 0
var scroll := 0
var gesture := 0
## Extrait posé pour Mélanger ou Mettre en base ("" : aucun).
var pinned := ""
## Doses qu'on tire d'une dose d'extrait en la mettant en base (1 à 3).
var doses := 1
var _dose_rects: Array[Rect2] = []
var message := ""
var _message_left := 0.0
var canvas: Control
var _veil: ColorRect
var _action_rects: Dictionary = {}


func setup(p_hero: Hero, dn: DayNight) -> void:
	hero = p_hero
	day_night = dn


func _ready() -> void:
	name = "AlchemyScreen"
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

func open() -> void:
	_open(false)


## Ouvre la fenêtre à la table d'alchimiste (M4-5d) : les gestes de l'atelier en plus.
func open_table() -> void:
	_open(true)


func _open(table: bool) -> void:
	if is_open:
		return
	at_table = table
	gesture = clampi(gesture, 0, gesture_list().size() - 1)
	inventory = Inventory.hero()
	inventory.age_to(Plants.now())
	is_open = true
	visible = true
	if hero:
		hero.frozen = true
	if day_night:
		day_night.paused = true
	message = ""
	pinned = ""
	doses = 1
	_fill_rows()
	opened.emit()


func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	if hero:
		hero.frozen = false
	if day_night:
		day_night.paused = false
		day_night.apply_lights()
	closed.emit()


# --- Lignes, choix ---------------------------------------------------------------------------

func _fill_rows() -> void:
	var keep := selected_key()
	rows.clear()
	if redo_mode():
		var recs := Alchemy.recipes()
		for i in recs.size():
			rows.append({"key": "", "recipe": i, "count": 1})
		selected = clampi(selected, 0, maxi(0, rows.size() - 1))
		_keep_visible()
		canvas.queue_redraw()
		return
	if not pinned.is_empty() and inventory.count(pinned) <= 0:
		pinned = ""
	var at := {}
	for e: Dictionary in inventory.entries():
		var k: String = e["id"]
		if not (Alchemy.is_base(k) if base_mode() else AlchemyKit.is_workable(k)):
			continue
		if at.has(k):
			rows[at[k]]["count"] = int(rows[at[k]]["count"]) + int(e["count"])
		else:
			at[k] = rows.size()
			rows.append({"key": k, "count": int(e["count"])})
	if not keep.is_empty() and at.has(keep):
		selected = at[keep]
	selected = clampi(selected, 0, maxi(0, rows.size() - 1))
	_keep_visible()
	canvas.queue_redraw()


func selected_key() -> String:
	if rows.is_empty() or selected >= rows.size():
		return ""
	return str(rows[selected]["key"])


## Indice de la recette choisie (mode Refaire), ou -1.
func selected_recipe() -> int:
	if not redo_mode() or rows.is_empty() or selected >= rows.size():
		return -1
	return int(rows[selected].get("recipe", -1))


func gesture_list() -> Array:
	var list := AlchemyKit.gestures(at_table)
	if at_table:
		list.append(AlchemyKit.REDO)
	return list


## La ligne Refaire est choisie (à la table) : la liste montre les recettes du grimoire.
func redo_mode() -> bool:
	return gesture < gesture_list().size() and gesture_id() == AlchemyKit.REDO


## Un extrait est posé, on choisit sa base : la liste ne montre que les bases.
func base_mode() -> bool:
	return not pinned.is_empty() and gesture_id() == AlchemyKit.BIND


func is_paired() -> bool:
	return AlchemyKit.PAIRED.has(gesture_id())


## Repose l'extrait posé ; la liste redevient celle du sac, sur lui.
func unpin() -> void:
	var key := pinned
	pinned = ""
	doses = 1
	_fill_rows()
	if not key.is_empty():
		select_key(key)


func set_doses(n: int) -> void:
	doses = clampi(n, 1, AlchemyKit.MAX_DOSES)
	canvas.queue_redraw()


func gesture_id() -> String:
	return gesture_list()[gesture]


func visible_rows() -> int:
	return int((PANEL.size.y - LIST_TOP - FOOTER_H - 4) / ROW_H)


func _keep_visible() -> void:
	var n := visible_rows()
	if selected < scroll:
		scroll = selected
	elif selected >= scroll + n:
		scroll = selected - n + 1
	scroll = clampi(scroll, 0, maxi(0, rows.size() - n))


func move_selection(d: int) -> void:
	if rows.is_empty():
		return
	selected = clampi(selected + d, 0, rows.size() - 1)
	_keep_visible()
	canvas.queue_redraw()


func set_gesture(i: int) -> void:
	var was_redo := redo_mode()
	if not pinned.is_empty() and posmod(i, gesture_list().size()) != gesture:
		unpin()
	gesture = posmod(i, gesture_list().size())
	if was_redo != redo_mode():
		selected = 0
		scroll = 0
		_fill_rows()
	canvas.queue_redraw()


## Choisit le geste par son identifiant (`AlchemyKit.POUND`…) ; faux s'il n'existe pas.
func choose_gesture(g: String) -> bool:
	var i := gesture_list().find(g)
	if i < 0:
		return false
	set_gesture(i)
	return true


## Choisit la ligne de la pile `key` ; faux si elle n'est pas dans la liste.
func select_key(key: String) -> bool:
	for i in rows.size():
		if rows[i]["key"] == key:
			selected = i
			_keep_visible()
			canvas.queue_redraw()
			return true
	return false


## Les deux ingrédients du geste : (a, b). Pour Mélanger et Mettre en base, a est l'extrait posé.
func operands() -> Array:
	var key := selected_key()
	if is_paired():
		if pinned.is_empty():
			return [key, ""]
		return [pinned, key]
	return [key, ""]


## Nombre de doses que R traiterait : toute la pile (pour Mélanger et Mettre en base, la plus petite des deux).
func pile_count() -> int:
	if redo_mode():
		return 1
	var ab := operands()
	var n := inventory.count(ab[0]) if not str(ab[0]).is_empty() else 0
	if not str(ab[1]).is_empty():
		n = mini(n, inventory.count(ab[1]))
	if gesture_id() == AlchemyKit.REDUCE:
		n /= 2  # deux doses pour une
	elif gesture_id() == AlchemyKit.ANALYZE:
		n = 1
	elif gesture_id() == AlchemyKit.CONJOIN and current_preview().get("unsure", false):
		n = 1  # un essai à la fois : chaque dose coûte deux heures
	return maxi(n, 1)


func current_preview(n := 1) -> Dictionary:
	if redo_mode():
		return redo_preview()
	var ab := operands()
	return AlchemyKit.preview(gesture_id(), ab[0], ab[1], n, doses)


## Ce que Refaire demanderait pour la recette choisie, à la façon de `AlchemyKit.preview` :
## {ok, why, out: [la dernière préparation faite ainsi], use: [les plantes du sac], hours}.
func redo_preview() -> Dictionary:
	var res := {"ok": false, "why": "", "out": [], "use": [], "hours": 0.0}
	var ri := selected_recipe()
	var recs := Alchemy.recipes()
	if ri < 0 or ri >= recs.size():
		res["why"] = "Mon grimoire n'a encore aucune préparation réussie."
		return res
	var plan := AlchemyKit.redo_plan(inventory, recs[ri]["node"])
	res["hours"] = plan["hours"]
	if not plan["ok"]:
		res["why"] = plan["why"]
		return res
	res["ok"] = true
	res["out"].append({"key": str(recs[ri]["key"]), "n": 1})
	for id: String in plan["need"]:
		res["use"].append({"key": str(plan["pick"][id]), "n": int(plan["need"][id])})
	return res


# --- Faire ----------------------------------------------------------------------------------

## Refait la recette choisie (M4-5e).
func do_redo() -> void:
	var ri := selected_recipe()
	if ri < 0:
		return
	var before := redo_preview()
	var res := AlchemyKit.redo(inventory, Alchemy.recipes()[ri]["node"])
	inventory.age_to(Plants.now())
	if not res["ok"]:
		_say(str(res["why"]))
		return
	for u: Dictionary in before["use"]:
		ExchangeNotice.announce({"gain": false, "id": u["key"], "n": int(u["n"]), "piastres": 0})
	ExchangeNotice.announce({"gain": true, "id": res["key"], "n": int(res["n"]), "piastres": 0})
	var said := "J'obtiens : %s%s." % ["%d × " % int(res["n"]) if int(res["n"]) > 1 else "", ItemDB.name_of(res["key"]).to_lower()]
	for c: String in res["learnt"]:
		said += " J'y reconnais : %s." % AlchemyDB.name_of(c)
	_say("%s (%s)" % [said, AlchemyKit.format_hours(float(res["hours"]))])
	_fill_rows()
	if day_night:
		day_night.apply_lights()


## E (all = false) ou R (all = true). Mélanger ou Mettre en base sans extrait posé : E le pose.
func do_gesture(all := false) -> void:
	if redo_mode():
		do_redo()
		return
	var key := selected_key()
	if key.is_empty():
		return
	if is_paired() and pinned.is_empty():
		var first := AlchemyKit.preview(gesture_id(), key)
		if not AlchemyKit.is_extract(key):
			_say(str(first["why"]))
			return
		pinned = key
		if base_mode():
			selected = 0
			scroll = 0
			_fill_rows()
			if rows.is_empty():
				unpin()
				_say("Je n'ai aucune base : graisse, eau, huile…")
				return
		_say(str(first["why"]))
		return
	var n := pile_count() if all else 1
	var ab := operands()
	var res := AlchemyKit.perform(inventory, gesture_id(), ab[0], ab[1], n, at_table, doses)
	if not res["ok"]:
		_say(res["why"])
		return
	if gesture_id() == AlchemyKit.ANALYZE:
		_after_analysis(res)
		return
	if gesture_id() == AlchemyKit.CONJOIN and (res["conjunction"] as Dictionary).is_empty():
		inventory.age_to(Plants.now())
		_say("Rien ne se passe : l'extrait n'a pas changé. (%s)" % AlchemyKit.format_hours(float(res["hours"])))
		_fill_rows()
		if day_night:
			day_night.apply_lights()
		return
	for u: Dictionary in res["use"]:
		ExchangeNotice.announce({"gain": false, "id": u["key"], "n": int(u["n"]), "piastres": 0})
	var made: PackedStringArray = []
	for o: Dictionary in res["out"]:
		if Alchemy.components_of(o["key"]).is_empty():
			continue
		ExchangeNotice.announce({"gain": true, "id": o["key"], "n": int(o["n"]), "piastres": 0})
		made.append(("%d × " % int(o["n"]) if int(o["n"]) > 1 else "") + ItemDB.name_of(o["key"]).to_lower())
	inventory.age_to(Plants.now())  # le temps a passé : les plantes fraîches ont pu flétrir
	pinned = ""
	doses = 1
	var said := "J'obtiens : %s." % ", ".join(made) if not made.is_empty() else "Il ne reste rien de bon."
	if res.has("conjunction"):  # M4-12d : l'union se dit, avec ses trois noms
		said = "Ils s'unissent : %s." % Alchemy.conjunction_label(res["conjunction"])
	if not str(res.get("learnt", "")).is_empty():
		said += " J'y reconnais : %s." % AlchemyDB.name_of(res["learnt"])  # Q41 : apprendre en travaillant
	if not (res["noted"] as Array).is_empty():  # M4-11a : ce qu'on connaissait et qu'on retrouve ici
		said += " J'y retrouve : %s." % ", ".join(PackedStringArray(res["noted"].map(AlchemyDB.name_of)))
	_say("%s (%s)" % [said, AlchemyKit.format_hours(float(res["hours"]))])
	_fill_rows()
	if res["out"].size() > 0:
		select_key(str(res["out"][0]["key"]))  # on suit ce qu'on vient de faire
	if day_night:
		day_night.apply_lights()


## Après une analyse (M4-5d) : l'exemplaire est parti ; ce qu'on a appris, ou rien.
func _after_analysis(res: Dictionary) -> void:
	for u: Dictionary in res["use"]:
		ExchangeNotice.announce({"gain": false, "id": u["key"], "n": int(u["n"]), "piastres": 0})
	var a: String = res["use"][0]["key"]
	inventory.age_to(Plants.now())
	var learnt := str(res.get("learnt", ""))
	var said := "L'analyse n'a rien donné de net."
	if not learnt.is_empty():
		var t := int(Alchemy.components_of(a).get(learnt, 0))
		said = "J'y trouve : %s, Ȼ %s." % [AlchemyDB.name_of(learnt), Alchemy.format_tenths(t)]
	_say("%s (%s)" % [said, AlchemyKit.format_hours(float(res["hours"]))])
	_fill_rows()
	if day_night:
		day_night.apply_lights()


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


# --- Entrées --------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not is_open:
		return
	get_viewport().set_input_as_handled()
	if event is InputEventMouseButton and event.pressed:
		_click(event)
		return
	if not event.is_pressed() or event.is_echo() and not _repeatable(event):
		return
	if event.is_action_pressed("ui_cancel"):
		if not pinned.is_empty():
			unpin()
			_say("")
		else:
			close()
	elif event.is_action_pressed("inventory"):
		close()
	elif event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		if base_mode():
			set_doses(doses - 1)
		else:
			set_gesture(gesture - 1)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		if base_mode():
			set_doses(doses + 1)
		else:
			set_gesture(gesture + 1)
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		move_selection(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		move_selection(1)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		do_gesture(false)
	elif event.is_action_pressed("take_all"):
		do_gesture(true)


func _repeatable(event: InputEvent) -> bool:
	return event.is_action("move_up") or event.is_action("move_down") or event.is_action("ui_up") or event.is_action("ui_down")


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
	for k: String in _action_rects:
		if (_action_rects[k] as Rect2).has_point(p):
			match k:
				"one":
					do_gesture(false)
				"all":
					do_gesture(true)
				"close":
					close()
			return
	if base_mode():
		for i in _dose_rects.size():
			if _dose_rects[i].has_point(p):
				set_doses(i + 1)
				return
	var list := Rect2(PANEL.position + Vector2(PAD, LIST_TOP), Vector2(LIST_W, visible_rows() * ROW_H))
	if list.has_point(p):
		var i := scroll + int((p.y - list.position.y) / ROW_H)
		if i < rows.size():
			selected = i
			canvas.queue_redraw()
		return
	var gl := Rect2(PANEL.position + Vector2(GEST_X, LIST_TOP), Vector2(GEST_W, gesture_list().size() * ROW_H + 12))
	if gl.has_point(p):
		var gy := p.y - gl.position.y
		var gi := 0
		for i in gesture_list().size():  # les filets décalent les gestes de la table et Refaire
			var g: String = gesture_list()[i]
			var top := i * ROW_H + (4 if AlchemyKit.is_table_gesture(g) else 0) + (8 if g == AlchemyKit.REDO else 0)
			if gy >= top:
				gi = i
		set_gesture(gi)
		return
	if not PANEL.has_point(p):
		close()


# --- Dessin ---------------------------------------------------------------------------------

func _draw_screen() -> void:
	if inventory == null:
		return
	var ci := canvas
	var o := PANEL.position
	var asc := UiStyle.ascent()
	var dim := UiStyle.color("dim")
	ci.draw_style_box(UiStyle.panel(), PANEL)
	var title := TABLE_TITLE if at_table else ItemDB.name_of(AlchemyKit.KIT_ID)
	UiStyle.draw_text(ci, o + Vector2(PAD, 4 + asc), title, UiStyle.color("accent"))
	var head := "Préparations de mon grimoire" if redo_mode() else ("Mes bases" if base_mode() else "Ingrédients et préparations")
	UiStyle.draw_text(ci, Vector2(o.x + PAD, o.y + HEAD_Y + asc - 1), head, dim)
	UiStyle.draw_text(ci, Vector2(o.x + GEST_X, o.y + HEAD_Y + asc - 1), "Geste", dim)
	UiStyle.draw_text(ci, Vector2(o.x + OUT_X, o.y + HEAD_Y + asc - 1), "Donne", dim)
	_hline(ci, o.y + LIST_TOP - 4)
	_hline(ci, o.y + PANEL.size.y - FOOTER_H)
	var col_h := PANEL.size.y - LIST_TOP - FOOTER_H + 3
	ci.draw_rect(Rect2(o.x + GEST_X - 10, o.y + LIST_TOP - 3, 1, col_h), UiStyle.color("shadow"))
	ci.draw_rect(Rect2(o.x + OUT_X - 8, o.y + LIST_TOP - 3, 1, col_h), UiStyle.color("shadow"))
	_draw_list(ci)
	_draw_gestures(ci)
	_draw_result(ci)
	_draw_footer(ci)


func _hline(ci: CanvasItem, y: float) -> void:
	ci.draw_rect(Rect2(PANEL.position.x + 4, y, PANEL.size.x - 8, 1), UiStyle.color("shadow"))


func _draw_list(ci: CanvasItem) -> void:
	var o := PANEL.position + Vector2(PAD, LIST_TOP)
	var asc := UiStyle.ascent()
	if rows.is_empty():
		var empty: Array = ["Rien à travailler :", "il me faut des plantes cueillies."]
		if redo_mode():
			empty = ["Aucune préparation réussie :", "mon grimoire est encore vide."]
		for i in 2:
			var t: String = empty[i]
			UiStyle.draw_text(ci, o + Vector2(10, 4 + asc + i * UiStyle.line_height()), t, UiStyle.color("dim"))
		return
	for k in visible_rows():
		var i := scroll + k
		if i >= rows.size():
			break
		var key := str(rows[i]["key"])
		var y := o.y + k * ROW_H
		var on := i == selected
		if on:
			_draw_marker(ci, Vector2(o.x, y + 6))
		if rows[i].has("recipe"):
			_draw_recipe_row(ci, int(rows[i]["recipe"]), Vector2(o.x + 6, y), on)
			continue
		var ix := o.x + 6
		var tex := ItemDB.icon(key)
		if tex:
			ci.draw_texture(tex, Vector2(ix, y + 1))
		var tx := ix + 20
		var base := y + 4 + asc - 1
		var right := o.x + LIST_W - 2
		var ctxt := "×%d" % int(rows[i]["count"]) if int(rows[i]["count"]) > 1 else ""
		var limit := right - UiStyle.text_width(ctxt) - 4
		var label := ItemDB.name_of(key)
		var col := UiStyle.color("accent" if on else "text")
		if key == pinned:
			col = UiStyle.color("accent")
			label = "1. " + label
		label = _fit(label, limit - tx)
		UiStyle.draw_text(ci, Vector2(tx, base), label, col)
		var state := ItemState.short_label(key)
		if state.is_empty():
			state = Alchemy.short_label(key)
		if state.is_empty():
			state = Alchemy.base_label(key)
		var sx := tx + UiStyle.text_width(label) + 5
		if not state.is_empty() and sx < limit - 12:
			UiStyle.draw_text(ci, Vector2(sx, base), _fit(state, limit - sx), UiStyle.color("dim"))
		if not ctxt.is_empty():
			UiStyle.draw_text(ci, Vector2(right - UiStyle.text_width(ctxt) + 1, base), ctxt, UiStyle.color("text"))
	if rows.size() > visible_rows():
		var more := "%d / %d" % [selected + 1, rows.size()]
		UiStyle.draw_text(ci, Vector2(o.x + LIST_W - UiStyle.text_width(more), PANEL.end.y - FOOTER_H - 2), more, UiStyle.color("dim"))


## Une recette du grimoire dans la liste : l'icône de ce qu'elle donne, son nom.
func _draw_recipe_row(ci: CanvasItem, ri: int, p: Vector2, on: bool) -> void:
	var recs := Alchemy.recipes()
	if ri < 0 or ri >= recs.size():
		return
	var node: Dictionary = recs[ri]["node"]
	var tex := ItemDB.icon(Alchemy.node_type(node))
	if tex:
		ci.draw_texture(tex, p + Vector2(0, 1))
	var label := _fit(Alchemy.recipe_name(node), LIST_W - 30)
	UiStyle.draw_text(ci, Vector2(p.x + 20, p.y + 4 + UiStyle.ascent() - 1), label, UiStyle.color("accent" if on else "text"))


## `text` coupé (« … ») pour tenir dans `w` pixels.
func _fit(text: String, w: float) -> String:
	if UiStyle.text_width(text) <= w:
		return text
	var t := text
	while t.length() > 1 and UiStyle.text_width(t + "…") > w:
		t = t.substr(0, t.length() - 1)
	return t.strip_edges() + "…"


func _draw_gestures(ci: CanvasItem) -> void:
	var o := PANEL.position + Vector2(GEST_X, LIST_TOP)
	var asc := UiStyle.ascent()
	var ab := operands()
	var list := gesture_list()
	for i in list.size():
		var g: String = list[i]
		var y := o.y + i * ROW_H + (4 if AlchemyKit.is_table_gesture(g) else 0) + (8 if g == AlchemyKit.REDO else 0)
		var on := i == gesture
		var ok := false
		if g == AlchemyKit.REDO:
			ok = not Alchemy.recipes().is_empty()
		elif not redo_mode():
			ok = AlchemyKit.preview(g, ab[0] if on else selected_key(), ab[1] if on else "", 1)["ok"]
		if AlchemyKit.PAIRED.has(g) and (not on or pinned.is_empty()):
			ok = AlchemyKit.is_extract(selected_key())
		if on:
			_draw_marker(ci, Vector2(o.x - 2, y + 6))
		var col := UiStyle.color("accent") if on else (UiStyle.color("text") if ok else UiStyle.color("dim"))
		UiStyle.draw_text(ci, Vector2(o.x + 6, y + 4 + asc - 1), AlchemyKit.NAMES[g], col)
		if g == AlchemyKit.TABLE_GESTURES[0] or g == AlchemyKit.REDO:  # filets : la trousse, la table, le grimoire
			ci.draw_rect(Rect2(o.x + 4, y - 3, GEST_W - 14, 1), UiStyle.color("shadow"))


func _draw_result(ci: CanvasItem) -> void:
	var o := PANEL.position + Vector2(OUT_X, LIST_TOP)
	var w := PANEL.end.x - PAD - o.x
	var asc := UiStyle.ascent()
	var lh := UiStyle.line_height()
	var y := o.y
	if is_paired() and not pinned.is_empty():
		for l in UiStyle.wrap("L'extrait : " + Alchemy.describe(pinned), w):
			UiStyle.draw_text(ci, Vector2(o.x, y + asc), l, UiStyle.color("dim"))
			y += lh
		y += 2
		if base_mode():
			y = _draw_doses(ci, Vector2(o.x, y))
	if is_paired() and pinned.is_empty():
		var t := "E : prendre cet extrait, puis en choisir un second."
		if gesture_id() == AlchemyKit.BIND:
			t = "E : prendre cet extrait, puis choisir sa base : une graisse pour une pâte, un liquide pour une potion, une huile pour un objet."
		if not AlchemyKit.is_extract(selected_key()):
			t = str(AlchemyKit.preview(gesture_id(), selected_key())["why"])
		for l in UiStyle.wrap(t, w):
			UiStyle.draw_text(ci, Vector2(o.x, y + asc), l, UiStyle.color("dim"))
			y += lh
		return
	var res := current_preview(1)
	if not res["ok"]:
		for l in UiStyle.wrap(str(res["why"]), w):
			UiStyle.draw_text(ci, Vector2(o.x, y + asc), l, UiStyle.color("dim"))
			y += lh
		if redo_mode() and selected_recipe() >= 0:
			y += 4
			UiStyle.draw_text(ci, Vector2(o.x, y + asc), "Gestes : %d, %s" % [Alchemy.recipe_steps(Alchemy.recipes()[selected_recipe()]["node"]).size(),
				AlchemyKit.format_hours(float(res["hours"]))], UiStyle.color("dim"))
		return
	if redo_mode():
		var steps := Alchemy.recipe_steps(Alchemy.recipes()[selected_recipe()]["node"])
		for l in UiStyle.wrap("Je refais d'un coup les %d gestes de ma recette. La dernière fois :" % steps.size(), w):
			UiStyle.draw_text(ci, Vector2(o.x, y + asc), l, UiStyle.color("text"))
			y += lh
		y += 3
	if gesture_id() == AlchemyKit.ANALYZE:
		var lines: PackedStringArray = [
			"J'y cherche un composant que je n'ai pas encore mesuré.",
			"Chance : %d sur 100" % int(res["chance"]),  # la police n'a pas de « % »
			"L'exemplaire sera perdu, réussi ou non.",
		]
		for k in lines.size():
			for l in UiStyle.wrap(lines[k], w):
				UiStyle.draw_text(ci, Vector2(o.x, y + asc), l, UiStyle.color("accent" if k == 1 else "text"))
				y += lh
			y += 3
	if res.get("unsure", false):  # M4-12d : on ne sait pas d'avance ce qu'une union donnera
		for t: String in ["Je n'ai pas encore essayé de les unir.", "S'ils ne sont pas faits l'un pour l'autre, l'extrait reste tel quel : seul le temps est perdu."]:
			for l in UiStyle.wrap(t, w):
				UiStyle.draw_text(ci, Vector2(o.x, y + asc), l, UiStyle.color("text"))
				y += lh
			y += 3
		UiStyle.draw_text(ci, Vector2(o.x, y + asc), "Prend : " + AlchemyKit.format_hours(float(res["hours"])), UiStyle.color("dim"))
		return
	for oi: int in res["out"].size():
		var out: Dictionary = res["out"][oi]
		var key: String = out["key"]
		if Alchemy.components_of(key).is_empty():
			continue
		var tex := ItemDB.icon(key)
		if tex:
			ci.draw_texture(tex, Vector2(o.x, y))
		var title := ItemDB.name_of(key) + (" ×%d" % int(out["n"]) if int(out["n"]) > 1 else "")
		UiStyle.draw_text(ci, Vector2(o.x + 20, y + 4 + asc - 1), title, UiStyle.color("accent"))
		y += ROW_H
		for l in UiStyle.wrap(Alchemy.describe(key, _out_node(oi)), w):
			UiStyle.draw_text(ci, Vector2(o.x, y + asc), l, UiStyle.color("text"))
			y += lh
		if Alchemy.is_final(key):  # M4-12a : la durée de la base
			UiStyle.draw_text(ci, Vector2(o.x, y + asc), "Agit : " + AlchemyKit.format_hours(Body.dose_hours(key)), UiStyle.color("text"))
			y += lh
		y += 4
	UiStyle.draw_text(ci, Vector2(o.x, y + asc), "Prend : " + AlchemyKit.format_hours(float(res["hours"])), UiStyle.color("dim"))
	y += lh
	var use := "Consomme : "
	var parts: PackedStringArray = []
	for u: Dictionary in res["use"]:
		parts.append(("%d × " % int(u["n"]) if int(u["n"]) > 1 else "") + ItemDB.name_of(u["key"]).to_lower())
	for l in UiStyle.wrap(use + ", ".join(parts), w):
		UiStyle.draw_text(ci, Vector2(o.x, y + asc), l, UiStyle.color("dim"))
		y += lh


## « Doses : 1 2 3 », la choisie en accent. Rend la hauteur de la suite.
func _draw_doses(ci: CanvasItem, p: Vector2) -> float:
	var base := p.y + UiStyle.ascent()
	_dose_rects.clear()
	UiStyle.draw_text(ci, Vector2(p.x, base), "Doses :", UiStyle.color("text"))
	var x := p.x + UiStyle.text_width("Doses :") + 8
	for i in range(1, AlchemyKit.MAX_DOSES + 1):
		if i == doses:
			_draw_marker(ci, Vector2(x - 5, p.y + 3))
		UiStyle.draw_text(ci, Vector2(x, base), str(i), UiStyle.color("accent" if i == doses else "dim"))
		_dose_rects.append(Rect2(x - 5, p.y - 2, 14, 14))
		x += 16
	UiStyle.draw_text(ci, Vector2(x, base), "(gauche, droite)", UiStyle.color("dim"))
	return p.y + UiStyle.line_height() + 4


## Recette de la `k`-ième préparation montrée à droite : elle dit ce qu'on saura de sa concentration.
func _out_node(k: int) -> Dictionary:
	if redo_mode():
		return Alchemy.recipes()[selected_recipe()]["node"]
	var ab := operands()
	return AlchemyKit.out_node(gesture_id(), ab[0], ab[1], k, doses)


func _draw_footer(ci: CanvasItem) -> void:
	_action_rects.clear()
	var y := PANEL.end.y - FOOTER_H + 4
	var x := PANEL.position.x + PAD
	var right := PANEL.end.x - PAD
	# Fermer, puis R et E, de droite à gauche
	var items: Array = [["close", "Échap", "Fermer"]]
	var res := current_preview(1)
	var picking := is_paired() and pinned.is_empty()
	var can := bool(res["ok"]) or (picking and AlchemyKit.is_extract(selected_key()))
	if bool(res["ok"]) and pile_count() > 1:
		items.append(["all", "R", "Toute la pile (%d)" % pile_count()])
	if can:
		items.append(["one", "E", "Prendre" if picking else AlchemyKit.NAMES[gesture_id()]])
	var min_x := right
	for it: Array in items:
		var label: String = it[2]
		var lw := UiStyle.text_width(label)
		var tw := float(UiStyle.key_texture().get_width())
		var kw := tw if it[1].length() <= 1 else maxf(tw, UiStyle.text_width(it[1]) + 3.0)
		var lx := right - lw
		UiStyle.draw_text(ci, Vector2(lx, y + 9), label, UiStyle.color("dim" if it[0] == "close" else "text"))
		var kx := lx - kw - 3
		UiStyle.draw_key_label(ci, Vector2(kx, y), it[1])
		_action_rects[it[0]] = Rect2(kx - 2, y - 2, right - kx + 4, 15)
		right = kx - 12
		min_x = kx
	if not message.is_empty():
		UiStyle.draw_text(ci, Vector2(x, y + 9), _fit(message, min_x - 12 - x), UiStyle.color("dim"))


func _draw_marker(ci: CanvasItem, p: Vector2) -> void:
	for pass_i in 2:
		var col := UiStyle.color("shadow") if pass_i == 0 else UiStyle.color("accent")
		var q := p + (Vector2(0, 1) if pass_i == 0 else Vector2.ZERO)
		ci.draw_rect(Rect2(q, Vector2(1, 5)), col)
		ci.draw_rect(Rect2(q + Vector2(1, 1), Vector2(1, 3)), col)
		ci.draw_rect(Rect2(q + Vector2(2, 2), Vector2(1, 1)), col)
