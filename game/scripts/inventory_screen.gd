# version 0.11.0
class_name InventoryScreen
extends CanvasLayer
## Écran d'inventaire (M3-2, MECANIQUES § L'écran d'inventaire, DA § Interface) : Tab ou I
## l'ouvre et le ferme, Échap le ferme. Le temps s'arrête et le héros ne bouge plus, comme pendant
## un dialogue. Calque à part : la nuit ne l'assombrit pas.
##
##   ┌ Sac ─────────────────────────────────── Bourse  1 ◎ 3 ◎ 6 ◎ ┐
##   │ Tout  Outils  Nourriture  …  Équipé                            │
##   │ liste (icône, nom, ×n, poids)   │  grande icône, nom, catégorie │
##   │                                 │  description, poids, valeur   │
##   │                                 │  E Manger / Équiper / Ôter    │
##   │ Porté : 12,4 / 30 kg                              X Jeter       │
##   └─────────────────────────────────────────────── Tab Fermer ─────┘
##
## Gauche / droite : onglets ; haut / bas : objets ; E ou Entrée : action principale (Manger,
## Équiper, Ôter, Examiner une plante inconnue — M4-2, l'examen use l'exemplaire) ; X : Jeter ; souris : clic sur un onglet, un objet, une action ; molette.
## Jeter (M3-3) : l'objet quitte le sac et le signal `dropped` le fait poser au sol, aux pieds du
## héros (la scène principale s'en charge).
## M4-3 : une plante cueillie montre son palier et sa fraîcheur à côté du nom (« bonne »,
## « belle, sèche ») ; le détail dit quand elle flétrira.
## M4-5b : E Ouvrir sur la trousse d'alchimiste ferme le sac et demande la fenêtre d'alchimie
## (signal `kit_requested`, que la scène principale relie à `AlchemyScreen`).

signal opened
signal closed
## Un exemplaire de l'objet vient d'être jeté (M3-3) : à poser au sol.
signal dropped(id: String)
## E Boire (potion), Appliquer (pâte) ou Enduire (huile, sur l'objet en main) (M4-5c, M4-12b, `Body`) : une dose ;
## le sac se ferme et ce qu'on ressent s'annonce au coin de l'écran.
## E Ouvrir sur la trousse (M4-5b) : le sac se ferme, la fenêtre d'alchimie doit s'ouvrir.
signal kit_requested

const PANEL := Rect2(70, 34, 500, 292)
const PAD := 8
const TABS_Y := 22
const LIST_TOP := 40
const ROW_H := 18
const LIST_W := 262
const DETAIL_X := 282
const FOOTER_H := 20
## Durée d'affichage d'un message (« Tu manges : pomme. »), en secondes.
const MESSAGE_TIME := 2.5
const TAB_ALL := ""
const TAB_EQUIPPED := "equipe"
## Description d'une plante cueillie qu'on ne connaît pas encore (M4-2).
const UNKNOWN_TEXT := "Je ne sais pas ce que c'est. En l'examinant, je pourrais la reconnaître, mais l'examen use l'exemplaire."

var hero: Hero
var day_night: DayNight
var inventory: Inventory
var is_open := false
## Onglets affichés : "" (Tout), catégories non vides, "equipe".
var tabs: PackedStringArray = []
var tab := 0
var selected := 0
var scroll := 0
## Lignes de l'onglet courant : {id, count, where} ; sur l'onglet Équipé : {slot, id}.
var rows: Array[Dictionary] = []
var message := ""
var _message_left := 0.0
var canvas: Control
var _tab_rects: Array[Rect2] = []
var _action_rects: Dictionary = {}
## Bourse (M3-3b) : sa place à l'écran, et la souris dessus (le nom des pièces s'affiche alors).
var _purse_rect := Rect2()
var purse_hover := false
## Voile sombre sur le monde, derrière le panneau.
var _veil: ColorRect


func setup(p_hero: Hero, dn: DayNight) -> void:
	hero = p_hero
	day_night = dn


func _ready() -> void:
	name = "InventoryScreen"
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
	if is_open:
		return
	inventory = Inventory.hero()
	inventory.age_to(Plants.now())  # M4-3 : les plantes ont pu flétrir depuis la dernière fois
	is_open = true
	visible = true
	if hero:
		hero.frozen = true
	if day_night:
		day_night.paused = true
	message = ""
	_rebuild()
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
		day_night.apply_lights()  # la lanterne a pu être ôtée ou remise
	closed.emit()


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


# --- Onglets et lignes -----------------------------------------------------------------------

func _rebuild() -> void:
	var current := tabs[tab] if tab < tabs.size() else TAB_ALL
	tabs = PackedStringArray([TAB_ALL])
	tabs.append_array(inventory.categories())
	tabs.append(TAB_EQUIPPED)
	tab = maxi(0, tabs.find(current))
	_fill_rows()


func _fill_rows() -> void:
	rows.clear()
	if tabs[tab] == TAB_EQUIPPED:
		for s: String in Inventory.EQUIP_SLOTS:
			rows.append({"slot": s, "id": inventory.equipped[s]})
		for s: String in Inventory.BAG_SLOTS:
			rows.append({"slot": s, "id": inventory.bags[s]["id"]})
	else:
		rows.assign(inventory.entries(tabs[tab]))
	selected = clampi(selected, 0, maxi(0, rows.size() - 1))
	_keep_visible()
	canvas.queue_redraw()


func tab_name(t: String) -> String:
	if t == TAB_ALL:
		return "Tout"
	if t == TAB_EQUIPPED:
		return "Équipé"
	return ItemDB.CATEGORY_NAMES.get(t, t)


func set_tab(i: int) -> void:
	tab = posmod(i, tabs.size())
	selected = 0
	scroll = 0
	_fill_rows()


func move_selection(d: int) -> void:
	if rows.is_empty():
		return
	selected = clampi(selected + d, 0, rows.size() - 1)
	_keep_visible()
	canvas.queue_redraw()


func visible_rows() -> int:
	return int((PANEL.size.y - LIST_TOP - FOOTER_H - 4) / ROW_H)


func _keep_visible() -> void:
	var n := visible_rows()
	if selected < scroll:
		scroll = selected
	elif selected >= scroll + n:
		scroll = selected - n + 1
	scroll = clampi(scroll, 0, maxi(0, rows.size() - n))


## Identifiant de l'objet de la ligne choisie ("" s'il n'y en a pas).
func selected_id() -> String:
	if rows.is_empty():
		return ""
	return str(rows[selected].get("id", ""))


# --- Actions ---------------------------------------------------------------------------------

## Verbe de l'action principale pour la ligne choisie ("" = aucune).
func primary_verb() -> String:
	var id := selected_id()
	if id.is_empty():
		return ""
	if tabs[tab] == TAB_EQUIPPED:
		return "Ôter"
	if Botany.is_unknown_item(id):
		return "Examiner"
	if ItemState.base(id) == AlchemyKit.KIT_ID:
		return "Ouvrir"
	if not Body.verb(id).is_empty():
		return Body.verb(id)
	if Fishing.is_bait(id):
		return Fishing.verb(id)  # M4-6a
	if inventory.can_use(id):
		return "Manger"
	if ItemDB.item(id).get("slot", "") != "":
		return "Équiper"
	return ""


## Second geste (R) pour la ligne choisie : émietter un pain (M4-6b). "" s'il n'y en a pas.
func second_verb() -> String:
	return "Émietter" if tabs[tab] != TAB_EQUIPPED and selected_id() == Fishing.BREAD else ""


func do_second() -> void:
	if not second_verb().is_empty():
		_say(Fishing.crumble(inventory))
		_after_change()


func can_drop_selected() -> bool:
	var id := selected_id()
	return tabs[tab] != TAB_EQUIPPED and not id.is_empty() and inventory.can_drop(id)


func do_primary() -> void:
	var id := selected_id()
	match primary_verb():
		"Manger":
			_say(inventory.use(id))
		"Équiper":
			if inventory.equip(id):
				_say("%s : %s." % [ItemDB.SLOT_NAMES.get(inventory.slot_of(id), ""), ItemDB.name_of(id)])
		"Examiner":
			var src := PlantDB.species_of_item(id)
			var res := Botany.examine(id, inventory)
			_say(res["text"])
			if res["ok"]:
				Botany.announce(src["species"])
		"Boire", "Appliquer", "Enduire":
			var res := Body.use(inventory, id)
			if not res["ok"]:
				_say(res["text"])
				return
			close()  # ce qu'on ressent s'annonce au coin de l'écran, sur le jeu
			Body.announce(res)
			if day_night:
				day_night.set_hour(day_night.hour)  # Varbulle : la nuit s'éclaircit tout de suite
			return
		"Monter", "Décrocher":
			_say(Fishing.toggle_bait(id, inventory))
		"Ouvrir":
			close()
			kit_requested.emit()
			return
		"Ôter":
			if inventory.unequip(str(rows[selected]["slot"])):
				_say("%s rangé dans le sac." % ItemDB.name_of(id))
		_:
			return
	_after_change()


func do_drop() -> void:
	if not can_drop_selected():
		return
	var id := selected_id()
	if inventory.drop(id):
		_say("Tu poses par terre : %s." % ItemDB.name_of(id).to_lower())
		dropped.emit(id)
	_after_change()


func _after_change() -> void:
	_rebuild()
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


# --- Entrées ---------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not is_open:
		if event.is_action_pressed("inventory") and _may_open():
			open()
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()  # rien ne passe au monde tant que l'écran est ouvert
	if event is InputEventMouseMotion:
		var hover := _purse_rect.has_point(event.position)
		if hover != purse_hover:
			purse_hover = hover
			canvas.queue_redraw()
		return
	if event is InputEventMouseButton and event.pressed:
		_click(event)
		return
	if not event.is_pressed() or event.is_echo() and not _repeatable(event):
		return
	if event.is_action_pressed("inventory") or event.is_action_pressed("ui_cancel"):
		close()
	elif event.is_action_pressed("move_left") or event.is_action_pressed("ui_left"):
		set_tab(tab - 1)
	elif event.is_action_pressed("move_right") or event.is_action_pressed("ui_right"):
		set_tab(tab + 1)
	elif event.is_action_pressed("move_up") or event.is_action_pressed("ui_up"):
		move_selection(-1)
	elif event.is_action_pressed("move_down") or event.is_action_pressed("ui_down"):
		move_selection(1)
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		do_primary()
	elif event.is_action_pressed("take_all"):
		do_second()
	elif event.is_action_pressed("drop_item"):
		do_drop()


func _repeatable(event: InputEvent) -> bool:
	return event.is_action("move_up") or event.is_action("move_down") or event.is_action("ui_up") or event.is_action("ui_down")


## On n'ouvre pas le sac au milieu d'une conversation, d'un passage de porte ou du menu B.
func _may_open() -> bool:
	if hero == null or not is_instance_valid(hero):
		return false
	var main := get_parent()
	if main != null:
		if main.get("travelling") == true:
			return false
		var inter = main.get("interaction")
		if inter != null and is_instance_valid(inter) and inter.showing != null:
			return false
		for k in ["container_screen", "alchemy_screen", "books_screen"]:
			var cs = main.get(k)
			if cs != null and is_instance_valid(cs) and cs.is_open:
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
	if _action_rects.has("primary") and (_action_rects["primary"] as Rect2).has_point(p):
		do_primary()
		return
	if _action_rects.has("second") and (_action_rects["second"] as Rect2).has_point(p):
		do_second()
		return
	if _action_rects.has("drop") and (_action_rects["drop"] as Rect2).has_point(p):
		do_drop()
		return
	var list := Rect2(PANEL.position + Vector2(PAD, LIST_TOP), Vector2(LIST_W, visible_rows() * ROW_H))
	if list.has_point(p):
		var i := scroll + int((p.y - list.position.y) / ROW_H)
		if i < rows.size():
			selected = i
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
	var text := UiStyle.color("text")
	var dim := UiStyle.color("dim")
	var accent := UiStyle.color("accent")
	# Titre et bourse
	UiStyle.draw_text(ci, o + Vector2(PAD, 4 + asc), "Sac", accent)
	# Bourse en pièces dessinées (M3-3b) ; leurs noms s'écrivent dessous au survol de la souris.
	var right := o.x + PANEL.size.x - PAD
	if inventory.purse > 0:
		var cw := UiStyle.coins_width(inventory.purse)
		UiStyle.draw_coins(ci, Vector2(right - cw, o.y + 4 + asc), inventory.purse, text)
		_purse_rect = Rect2(right - cw - 2, o.y + 1, cw + 4, 15)
		right -= cw + 8
	else:
		var empty := "vide"
		UiStyle.draw_text(ci, Vector2(right - UiStyle.text_width(empty) + 1, o.y + 4 + asc), empty, dim)
		right -= UiStyle.text_width(empty) + 7
	UiStyle.draw_text(ci, Vector2(right - UiStyle.text_width("Bourse") + 1, o.y + 4 + asc), "Bourse", dim)
	# Onglets
	_tab_rects.clear()
	var x := o.x + PAD
	for i in tabs.size():
		var label := tab_name(tabs[i])
		var w := UiStyle.text_width(label) - 1.0
		var r := Rect2(x - 3, o.y + TABS_Y - 2, w + 6, 13)
		_tab_rects.append(r)
		var on := i == tab
		UiStyle.draw_text(ci, Vector2(x, o.y + TABS_Y + asc - 1), label, accent if on else dim)
		if on:
			ci.draw_rect(Rect2(x, o.y + TABS_Y + asc + 2, w, 1), accent)
		x += w + 12
	_hline(ci, o.y + LIST_TOP - 4)
	_hline(ci, o.y + PANEL.size.y - FOOTER_H)
	ci.draw_rect(Rect2(o.x + DETAIL_X - 10, o.y + LIST_TOP - 3, 1, PANEL.size.y - LIST_TOP - FOOTER_H + 3), UiStyle.color("shadow"))
	_draw_list(ci)
	_draw_detail(ci)
	_draw_footer(ci)
	if purse_hover and inventory.purse > 0:
		_draw_tooltip(ci, Vector2(o.x + PANEL.size.x - 4, o.y + 17), Money.format(inventory.purse))


## Bulle de texte sur une planche, coin haut droit en `top_right` (survol de la bourse).
func _draw_tooltip(ci: CanvasItem, top_right: Vector2, label: String) -> void:
	var w := UiStyle.text_width(label) + 9.0
	var r := Rect2(top_right.x - w, top_right.y, w, 15)
	ci.draw_style_box(UiStyle.panel(), r)
	UiStyle.draw_text(ci, Vector2(r.position.x + 5, r.position.y + 2 + UiStyle.ascent()), label, UiStyle.color("text"))


func _hline(ci: CanvasItem, y: float) -> void:
	ci.draw_rect(Rect2(PANEL.position.x + 4, y, PANEL.size.x - 8, 1), UiStyle.color("shadow"))


func _draw_list(ci: CanvasItem) -> void:
	var o := PANEL.position + Vector2(PAD, LIST_TOP)
	var asc := UiStyle.ascent()
	if rows.is_empty():
		UiStyle.draw_text(ci, o + Vector2(10, 4 + asc), "Le sac est vide.", UiStyle.color("dim"))
		return
	var equipped_tab := tabs[tab] == TAB_EQUIPPED
	for k in visible_rows():
		var i := scroll + k
		if i >= rows.size():
			break
		var row := rows[i]
		var y := o.y + k * ROW_H
		var on := i == selected
		var id := str(row.get("id", ""))
		if on:
			_draw_marker(ci, Vector2(o.x, y + 6))
		var ix := o.x + 6
		var tx := ix + 20
		var base := y + 4 + asc - 1
		if equipped_tab:
			UiStyle.draw_text(ci, Vector2(tx, base), ItemDB.SLOT_NAMES[row["slot"]], UiStyle.color("dim"))
			tx += 62
			if id.is_empty():
				UiStyle.draw_text(ci, Vector2(tx, base), "—", UiStyle.color("dim"))
				continue
		var tex := ItemDB.icon(id)
		if tex:
			ci.draw_texture(tex, Vector2(ix, y + 1))
		var item_name: String = ItemDB.name_of(id)
		UiStyle.draw_text(ci, Vector2(tx, base), item_name, UiStyle.color("accent" if on else "text"))
		if equipped_tab:
			continue
		var right := o.x + LIST_W - 2
		var state := ItemState.short_label(id)  # M4-3 : palier et fraîcheur, en sourdine
		if state.is_empty():
			state = Alchemy.short_label(id)  # M4-5a : composants d'une préparation
		if not state.is_empty():
			var sx := tx + UiStyle.text_width(item_name) + 5
			if sx + UiStyle.text_width(state) > right - 80 and ItemState.has_state(id):
				state = ItemState.tier_name(int(ItemState.parse(id)["quality"]))
			while sx + UiStyle.text_width(state) > right - 80 and state.contains(" · "):
				state = state.substr(0, state.rfind(" · ")) + "…"  # trop long : la fin tombe
			if sx + UiStyle.text_width(state) <= right - 80:
				UiStyle.draw_text(ci, Vector2(sx, base), state, UiStyle.color("dim"))
		var wtxt := ItemDB.format_weight(inventory.stack_counted_g(id, int(row["count"]), str(row["where"])))
		UiStyle.draw_text(ci, Vector2(right - UiStyle.text_width(wtxt) + 1, base), wtxt, UiStyle.color("dim"))
		var cx := right - 52
		if int(row["count"]) > 1:
			var ctxt := "×%d" % int(row["count"])
			UiStyle.draw_text(ci, Vector2(cx - UiStyle.text_width(ctxt) + 1, base), ctxt, UiStyle.color("text"))
	if rows.size() > visible_rows():
		var more := "%d / %d" % [selected + 1, rows.size()]
		UiStyle.draw_text(ci, Vector2(o.x + LIST_W - UiStyle.text_width(more), PANEL.end.y - FOOTER_H - 2), more, UiStyle.color("dim"))


func _draw_detail(ci: CanvasItem) -> void:
	_action_rects.clear()
	var id := selected_id()
	if id.is_empty():
		return
	var it := ItemDB.item(id)
	var o := PANEL.position + Vector2(DETAIL_X, LIST_TOP)
	var w := PANEL.size.x - DETAIL_X - PAD
	var asc := UiStyle.ascent()
	var lh := UiStyle.line_height()
	var tex := ItemDB.icon(id)
	if tex:
		ci.draw_texture_rect(tex, Rect2(o, Vector2(32, 32)), false)
	UiStyle.draw_text(ci, o + Vector2(38, 9 + asc - 2), ItemDB.name_of(id), UiStyle.color("accent"))
	var unknown := Botany.is_unknown_item(id)
	var sub: String = ItemDB.CATEGORY_NAMES.get(it["category"], "")
	var slot := inventory.slot_of(id) if tabs[tab] == TAB_EQUIPPED else ""
	if not slot.is_empty():
		sub += " — " + String(ItemDB.SLOT_NAMES.get(slot, slot)).to_lower()
	UiStyle.draw_text(ci, o + Vector2(38, 21 + asc - 2), sub, UiStyle.color("dim"))
	var y := o.y + 40 + asc
	var desc: String = it["description"]
	if unknown:
		desc = UNKNOWN_TEXT
	for l in UiStyle.wrap(desc, w):
		UiStyle.draw_text(ci, Vector2(o.x, y), l, UiStyle.color("text"))
		y += lh
	y += 4
	var facts: PackedStringArray = []
	facts.append("Poids : " + ItemDB.format_weight(int(it["weight_g"])))
	var row := rows[selected]
	facts.append_array(ItemState.detail_lines(id, inventory.is_herb_bag(str(row.get("where", "")))))
	facts.append_array(Alchemy.detail_lines(id))  # M4-5a
	facts.append_array(Body.coat_lines(id))  # M4-12b
	facts.append_array(Fishing.detail_lines(id, inventory))  # M4-6a
	if str(row.get("where", "")) != "":
		var bag: Dictionary = ItemDB.item(inventory.bags[row["where"]]["id"])
		facts.append("Rangé dans : %s (compte %s)" % [String(bag["name"]).to_lower(), _fraction(bag["bag"])])
	if not it["bag"].is_empty():
		var info: Dictionary = it["bag"]
		facts.append("Prend : %s, %s au plus" % [info["accept"], ItemDB.format_weight(int(info["capacity_g"]))])
		facts.append("Le contenu compte " + _fraction(info))
		var bs := inventory.slot_of(id)
		if bs != "":
			facts.append("Contenu : %s / %s" % [ItemDB.format_weight(inventory.bag_load_g(bs)), ItemDB.format_weight(int(info["capacity_g"]))])
	# Valeur en pièces dessinées (M3-3b), sous le poids.
	var value := int(it["value"])
	var vlabel := "Valeur :" if value > 0 else "Valeur : aucune"
	if unknown:
		value = 0
		vlabel = "Valeur : presque rien"
	facts.insert(1, vlabel)
	for f in facts:
		UiStyle.draw_text(ci, Vector2(o.x, y), f, UiStyle.color("dim"))
		if f == vlabel and value > 0:
			UiStyle.draw_coins(ci, Vector2(o.x + UiStyle.text_width(vlabel) + 3, y), value, UiStyle.color("dim"))
			y += 3  # les plus grosses pièces débordent un peu de la ligne
		y += lh
	# Actions, en bas de la colonne
	var ay := PANEL.end.y - FOOTER_H - 16
	var ax := o.x
	var verb := primary_verb()
	if not verb.is_empty():
		var kw := UiStyle.draw_key_label(ci, Vector2(ax, ay), "E")
		UiStyle.draw_text(ci, Vector2(ax + kw + 3, ay + 9), verb, UiStyle.color("text"))
		var rw := kw + 3 + UiStyle.text_width(verb)
		_action_rects["primary"] = Rect2(ax - 2, ay - 2, rw + 4, 15)
		ax += rw + 14
	var second := second_verb()
	if not second.is_empty():
		var kw3 := UiStyle.draw_key_label(ci, Vector2(ax, ay), "R")
		UiStyle.draw_text(ci, Vector2(ax + kw3 + 3, ay + 9), second, UiStyle.color("text"))
		var sw := kw3 + 3 + UiStyle.text_width(second)
		_action_rects["second"] = Rect2(ax - 2, ay - 2, sw + 4, 15)
		ax += sw + 14
	if can_drop_selected():
		var kw2 := UiStyle.draw_key_label(ci, Vector2(ax, ay), "X")
		UiStyle.draw_text(ci, Vector2(ax + kw2 + 3, ay + 9), "Jeter", UiStyle.color("text"))
		_action_rects["drop"] = Rect2(ax - 2, ay - 2, kw2 + 3 + UiStyle.text_width("Jeter") + 4, 15)


func _draw_footer(ci: CanvasItem) -> void:
	var y := PANEL.end.y - FOOTER_H + 4
	var x := PANEL.position.x + PAD
	var carried := inventory.carried_g()
	# Au dixième de kilo près, arrondi au-dessus : on ne se croit pas plus léger qu'on n'est.
	var tenths := ceili(carried / 100.0) * 100
	var load_text := "Porté : %s / %s" % [ItemDB.format_weight(tenths).trim_suffix(" kg"), ItemDB.format_weight(inventory.capacity_g)]
	UiStyle.draw_text(ci, Vector2(x, y + 9), load_text, UiStyle.color("text"))
	var lx := x + UiStyle.text_width(load_text) + 8
	if not inventory.can_pick_up():
		UiStyle.draw_text(ci, Vector2(lx, y + 9), "Bien trop chargé", UiStyle.color("accent"))
	elif inventory.overloaded():
		UiStyle.draw_text(ci, Vector2(lx, y + 9), "Trop chargé : tu marches lentement", UiStyle.color("accent"))
	elif not message.is_empty():
		UiStyle.draw_text(ci, Vector2(lx, y + 9), message, UiStyle.color("dim"))
	var close_label := "Fermer"
	var cw := UiStyle.text_width(close_label)
	var kx := PANEL.end.x - PAD - cw - 3
	UiStyle.draw_text(ci, Vector2(kx, y + 9), close_label, UiStyle.color("dim"))
	var key_w := UiStyle.text_width("Tab") + 3.0
	UiStyle.draw_key_label(ci, Vector2(kx - key_w - 3, y), "Tab")


func _fraction(info: Dictionary) -> String:
	var n := int(info.get("num", 1))
	var d := int(info.get("den", 1))
	if n == 1 and d == 2:
		return "pour moitié"
	if n == 1 and d == 3:
		return "pour un tiers"
	if n == 1 and d == 4:
		return "pour un quart"
	return "pour %d/%d" % [n, d]


## Marque de la ligne choisie : le même petit triangle que les réponses des dialogues.
func _draw_marker(ci: CanvasItem, p: Vector2) -> void:
	for pass_i in 2:
		var col := UiStyle.color("shadow") if pass_i == 0 else UiStyle.color("accent")
		var q := p + (Vector2(0, 1) if pass_i == 0 else Vector2.ZERO)
		ci.draw_rect(Rect2(q, Vector2(1, 5)), col)
		ci.draw_rect(Rect2(q + Vector2(1, 1), Vector2(1, 3)), col)
		ci.draw_rect(Rect2(q + Vector2(2, 2), Vector2(1, 1)), col)
