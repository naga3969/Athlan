# version 0.3.0
class_name QuestJournal
extends CanvasLayer
## Journal des quêtes (M3-6, MECANIQUES § Quêtes, DA § Interface) : J l'ouvre et le ferme, Échap
## le ferme ; le temps s'arrête et le héros ne bouge plus. Il tient aussi le carnet en jeu : quatre
## fois par seconde de jeu, il fait regarder le monde aux quêtes (`Quests.update`), annonce ce qui
## arrive (notifications) et met le repère de la mini-carte à jour.
##
##   ┌ Journal ──────────────────────────────────────────────────────────┐
##   │ En cours  Masquées  Terminées                                       │
##   │ L'ABERU                       │ Les pommes du jardinier             │
##   │ ◆ Les pommes du jardinier     │ Petite — L'Aberu                    │
##   │ CREST-OGEL                    │ résumé                              │
##   │   …                           │ le carnet du héros, étape par étape │
##   │                               │ E Suivre   H Masquer                │
##   └──────────────────────────────────────────────────── J Fermer ─────┘
##
## Rangé par lieu puis par importance (Q26) ; pas d'abandon : on **masque** une quête qu'on ne
## veut pas voir pour l'instant (H), elle passe dans « Masquées » et n'est plus suivie.
##
## M4-2 : quatrième onglet, l'**herbier** (`docs/mecaniques/botanique.md` § 3) : une page par
## plante reconnue (dessin, nom, milieu, parties qu'on cueille, notes à la première personne), et
## le compte « 3 plantes sur 8 ».
##
## M4-5e : cinquième onglet, le **grimoire** (`docs/mecaniques/alchimiste.md` § 4) : les composants
## connus (élément, comment je l'ai appris, où je le trouve, ses effets par seuil, « ? » pour ceux
## que je n'ai pas encore sentis), puis les préparations réussies (leurs gestes dans l'ordre, ce
## qu'elles font) ; on les refait à la table d'alchimiste.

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
## Intervalle entre deux regards des quêtes sur le monde (s de jeu).
const TICK := 0.25
const TABS := ["en_cours", "masquees", "terminees", "herbier", "grimoire"]
const TAB_NAMES := {"en_cours": "En cours", "masquees": "Masquées", "terminees": "Terminées", "herbier": "Herbier",
	"grimoire": "Grimoire"}
## Comment on a connu un composant, à la première personne (grimoire).
const HOW_KNOWN := {"analyse": "en l'analysant à la table", "geste": "en travaillant une plante",
	"maitre": "auprès d'un maître", "livre": "dans un livre", "essai": "en l'essayant sur moi"}

var hero: Hero
var day_night: DayNight
## Carte courante (pour `[si lieu …]`).
var map: MapData
var is_open := false
var tab := 0
## Lignes de la liste : {head: lieu} ou {id: quête}.
var rows: Array[Dictionary] = []
var selected := 0
var scroll := 0
var canvas: Control
var _veil: ColorRect
var _tab_rects: Array[Rect2] = []
var _action_rects: Dictionary = {}
var _tick_left := 0.0


func setup(p_hero: Hero, dn: DayNight, m: MapData) -> void:
	hero = p_hero
	day_night = dn
	map = m


func _ready() -> void:
	name = "QuestJournal"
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
	_veil.visible = false
	canvas.visible = false
	tend()


# --- Le carnet en jeu ------------------------------------------------------------------------

func _process(delta: float) -> void:
	_note_place()
	if day_night != null and day_night.paused:
		return  # temps arrêté (dialogue, écran) : les quêtes attendent
	_tick_left -= delta
	if _tick_left > 0.0:
		return
	_tick_left = TICK
	tend()


## Où se tient le héros, pour `[si lieu …]` (aussi lu par les dialogues).
func _note_place() -> void:
	if map != null and hero != null and is_instance_valid(hero):
		Quests.here_map = map.id
		Quests.here_cell = Vector2i(floori(hero.position.x / map.cell), floori(hero.position.y / map.cell))


## Fait regarder le monde aux quêtes, annonce ce qui est arrivé, met le repère à jour.
func tend() -> void:
	_note_place()
	Quests.update()
	announce_pending()
	Quests.sync_waypoint(day_night.hour if day_night != null else 12.0)
	if is_open:
		_fill_rows()


## Transforme les événements des quêtes en notifications (ExchangeNotice) : une annonce par
## quête et par regard, la plus parlante (« Quête réussie » l'emporte sur « Nouvelle quête »,
## qui l'emporte sur « Étape suivante »), avec le texte de l'étape où elle en est.
func announce_pending() -> void:
	var events := Quests.pending.duplicate()
	Quests.pending.clear()
	var notice := ExchangeNotice.current
	if notice == null or not is_instance_valid(notice):
		return
	var order: Array[String] = []
	var what := {}
	var weight := {"stage": 0, "start": 1, "end": 2}
	for ev: Dictionary in events:
		var id: String = ev["id"]
		if not what.has(id):
			order.append(id)
			what[id] = ev
		elif weight[ev["kind"]] >= weight[what[id]["kind"]]:
			what[id] = ev
	for id in order:
		var q := Quests.def(id)
		if q == null:
			continue
		var ev: Dictionary = what[id]
		if ev["kind"] == "end":
			var ok: bool = ev["status"] == Quest.SUCCESS
			notice.push_quest("Quête réussie" if ok else "Quête ratée", q.title,
				q.success_text if ok else q.failure_text, "accent" if ok else "dim")
			continue
		var text: String = q.stages.get(Quests.state(id).get("stage", ""), {}).get("text", "")
		notice.push_quest("Nouvelle quête" if ev["kind"] == "start" else "Étape suivante", q.title, text)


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
	# On ouvre sur la quête suivie.
	for i in rows.size():
		if rows[i].get("id", "") == Quests.tracked and not Quests.tracked.is_empty():
			selected = i
	_keep_visible()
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


func toggle() -> void:
	if is_open:
		close()
	else:
		open()


# --- Liste -----------------------------------------------------------------------------------

func set_tab(i: int) -> void:
	tab = posmod(i, TABS.size())
	selected = 0
	scroll = 0
	_fill_rows()


func _fill_rows() -> void:
	var keep := selected_id()
	rows.clear()
	if TABS[tab] == "herbier":
		var keep_plant := selected_plant()
		for sp: String in Botany.known():
			rows.append({"plant": sp})
			if sp == keep_plant:
				selected = rows.size() - 1
		selected = clampi(selected, 0, maxi(0, rows.size() - 1))
		_keep_visible()
		canvas.queue_redraw()
		return
	if TABS[tab] == "grimoire":
		_fill_grimoire()
		return
	var place := "\t"
	for id in Quests.listed(TABS[tab]):
		var q := Quests.def(id)
		if q.place != place:
			place = q.place
			rows.append({"head": place if not place.is_empty() else "Ailleurs"})
		rows.append({"id": id})
	selected = clampi(selected, 0, maxi(0, rows.size() - 1))
	if not keep.is_empty():
		for i in rows.size():
			if rows[i].get("id", "") == keep:
				selected = i
	_skip_heads(1)
	_keep_visible()
	canvas.queue_redraw()


## Lignes du grimoire : les composants connus, puis les préparations réussies, chacun sous son titre.
func _fill_grimoire() -> void:
	var keep := selected_entry()
	var comps := Alchemy.known()
	var recs := Alchemy.recipes()
	if not comps.is_empty():
		rows.append({"head": "Composants"})
		for c: String in comps:
			rows.append({"comp": c})
	if not recs.is_empty():
		rows.append({"head": "Préparations"})
		for i in recs.size():
			rows.append({"recipe": i})
	for i in rows.size():
		if not keep.is_empty() and str(rows[i].get("comp", "")) == keep.get("comp", "\t") \
				or rows[i].has("recipe") and keep.has("recipe") and int(rows[i]["recipe"]) == int(keep["recipe"]):
			selected = i
	selected = clampi(selected, 0, maxi(0, rows.size() - 1))
	_skip_heads(1)
	_keep_visible()
	canvas.queue_redraw()


## Ligne choisie du grimoire : {comp} ou {recipe}, {} ailleurs.
func selected_entry() -> Dictionary:
	if rows.is_empty() or selected >= rows.size():
		return {}
	var r := rows[selected]
	if r.has("comp"):
		return {"comp": r["comp"]}
	if r.has("recipe"):
		return {"recipe": r["recipe"]}
	return {}


## La sélection ne s'arrête pas sur un titre de lieu.
func _skip_heads(d: int) -> void:
	if rows.is_empty():
		return
	var i := selected
	while i >= 0 and i < rows.size() and rows[i].has("head"):
		i += d
	if i < 0 or i >= rows.size():
		i = selected
		while i >= 0 and i < rows.size() and rows[i].has("head"):
			i -= d
	selected = clampi(i, 0, rows.size() - 1)


func move_selection(d: int) -> void:
	if rows.is_empty():
		return
	var old := selected
	selected = clampi(selected + d, 0, rows.size() - 1)
	_skip_heads(d)
	if rows[selected].has("head"):
		selected = old
	_keep_visible()
	canvas.queue_redraw()


func visible_rows() -> int:
	return int((PANEL.size.y - LIST_TOP - FOOTER_H - 4) / ROW_H)


func _keep_visible() -> void:
	var n := visible_rows()
	var top := selected
	if top > 0 and rows[top - 1].has("head"):
		top -= 1  # on voit le lieu de la quête choisie
	if top < scroll:
		scroll = top
	elif selected >= scroll + n:
		scroll = selected - n + 1
	scroll = clampi(scroll, 0, maxi(0, rows.size() - n))


func selected_id() -> String:
	if rows.is_empty() or selected >= rows.size():
		return ""
	return str(rows[selected].get("id", ""))


## Espèce de la page choisie dans l'herbier ("" ailleurs).
func selected_plant() -> String:
	if rows.is_empty() or selected >= rows.size():
		return ""
	return str(rows[selected].get("plant", ""))


# --- Actions ---------------------------------------------------------------------------------

func can_track() -> bool:
	var id := selected_id()
	return not id.is_empty() and Quests.running(id) and Quests.tracked != id


func hide_verb() -> String:
	var id := selected_id()
	if id.is_empty() or not Quests.running(id):
		return ""
	return "Montrer" if Quests.state(id)["hidden"] else "Masquer"


func do_track() -> void:
	if not can_track():
		return
	Quests.track(selected_id())
	Quests.sync_waypoint(day_night.hour if day_night != null else 12.0)
	if TABS[tab] == "masquees":
		set_tab(0)
	_fill_rows()


func do_hide() -> void:
	var verb := hide_verb()
	if verb.is_empty():
		return
	Quests.set_hidden(selected_id(), verb == "Masquer")
	Quests.sync_waypoint(day_night.hour if day_night != null else 12.0)
	_fill_rows()


# --- Entrées ---------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if not is_open:
		if event.is_action_pressed("journal") and not event.is_echo() and _may_open():
			open()
			get_viewport().set_input_as_handled()
		return
	get_viewport().set_input_as_handled()  # rien ne passe au monde tant que le journal est ouvert
	if event is InputEventMouseButton and event.pressed:
		_click(event)
		return
	if not event.is_pressed() or event.is_echo() and not (event.is_action("move_up") or event.is_action("move_down") or event.is_action("ui_up") or event.is_action("ui_down")):
		return
	if event.is_action_pressed("journal") or event.is_action_pressed("ui_cancel"):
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
		do_track()
	elif event.is_action_pressed("hide_quest"):
		do_hide()


## Pas de journal par-dessus une conversation, un autre écran ou un passage de porte.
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
	for k in ["inventory_screen", "container_screen", "alchemy_screen", "pause_menu"]:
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
	if _action_rects.has("track") and (_action_rects["track"] as Rect2).has_point(p):
		do_track()
		return
	if _action_rects.has("hide") and (_action_rects["hide"] as Rect2).has_point(p):
		do_hide()
		return
	var list := Rect2(PANEL.position + Vector2(PAD, LIST_TOP), Vector2(LIST_W, visible_rows() * ROW_H))
	if list.has_point(p):
		var i := scroll + int((p.y - list.position.y) / ROW_H)
		if i < rows.size() and (rows[i].has("id") or rows[i].has("plant") or rows[i].has("comp") or rows[i].has("recipe")):
			selected = i
			canvas.queue_redraw()
		return
	if not PANEL.has_point(p):
		close()


# --- Dessin ----------------------------------------------------------------------------------

func _draw_screen() -> void:
	var ci := canvas
	var o := PANEL.position
	ci.draw_style_box(UiStyle.panel(), PANEL)
	var asc := UiStyle.ascent()
	var accent := UiStyle.color("accent")
	var dim := UiStyle.color("dim")
	UiStyle.draw_text(ci, o + Vector2(PAD, 4 + asc), "Carnet", accent)
	_tab_rects.clear()
	var x := o.x + PAD
	for i in TABS.size():
		var label: String = TAB_NAMES[TABS[i]]
		var n := Quests.listed(TABS[i]).size() if TABS[i] in ["en_cours", "masquees", "terminees"] else 0
		if n > 0:
			label += " (%d)" % n
		var w := UiStyle.text_width(label) - 1.0
		_tab_rects.append(Rect2(x - 3, o.y + TABS_Y - 2, w + 6, 13))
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


func _hline(ci: CanvasItem, y: float) -> void:
	ci.draw_rect(Rect2(PANEL.position.x + 4, y, PANEL.size.x - 8, 1), UiStyle.color("shadow"))


func _draw_list(ci: CanvasItem) -> void:
	var o := PANEL.position + Vector2(PAD, LIST_TOP)
	var asc := UiStyle.ascent()
	if rows.is_empty():
		var empty := {"en_cours": "Rien en cours.", "masquees": "Aucune quête masquée.", "terminees": "Rien de terminé.",
			"herbier": "Aucune plante reconnue.", "grimoire": "Je ne connais encore aucun composant."}
		UiStyle.draw_text(ci, o + Vector2(6, 4 + asc), empty[TABS[tab]], UiStyle.color("dim"))
		return
	for k in visible_rows():
		var i := scroll + k
		if i >= rows.size():
			break
		var row := rows[i]
		var y := o.y + k * ROW_H
		var base := y + 3 + asc - 1
		if row.has("head"):
			UiStyle.draw_text(ci, Vector2(o.x, base), str(row["head"]).to_upper(), UiStyle.color("dim"))
			ci.draw_rect(Rect2(o.x, y + ROW_H - 3, LIST_W - 4, 1), UiStyle.color("shadow"))
			continue
		if row.has("comp") or row.has("recipe"):
			if i == selected:
				_draw_marker(ci, Vector2(o.x, y + 5))
			var label := AlchemyDB.name_of(row["comp"]) if row.has("comp") \
				else Alchemy.recipe_name(Alchemy.recipes()[int(row["recipe"])]["node"])
			UiStyle.draw_text(ci, Vector2(o.x + 15, base), _fit(label, LIST_W - 22), UiStyle.color("accent" if i == selected else "text"))
			continue
		if row.has("plant"):
			if i == selected:
				_draw_marker(ci, Vector2(o.x, y + 5))
			var pname := str(PlantDB.species(row["plant"]).get("name", row["plant"]))
			UiStyle.draw_text(ci, Vector2(o.x + 15, base), _fit(pname, LIST_W - 22), UiStyle.color("accent" if i == selected else "text"))
			continue
		var id: String = row["id"]
		var q := Quests.def(id)
		var on := i == selected
		if on:
			_draw_marker(ci, Vector2(o.x, y + 5))
		if id == Quests.tracked:
			_draw_diamond(ci, Vector2(o.x + 9, y + 7))
		var col := UiStyle.color("accent" if on else "text")
		if TABS[tab] == "terminees" and Quests.state(id)["status"] == Quest.FAILURE:
			col = UiStyle.color("dim")
		var title := _fit(q.title, LIST_W - 22)
		UiStyle.draw_text(ci, Vector2(o.x + 15, base), title, col)


func _draw_detail(ci: CanvasItem) -> void:
	_action_rects.clear()
	if TABS[tab] == "herbier":
		_draw_page(ci)
		return
	if TABS[tab] == "grimoire":
		_draw_grimoire_page(ci)
		return
	var id := selected_id()
	if id.is_empty():
		return
	var q := Quests.def(id)
	var st := Quests.state(id)
	var o := PANEL.position + Vector2(DETAIL_X, LIST_TOP)
	var w := PANEL.size.x - DETAIL_X - PAD
	var asc := UiStyle.ascent()
	var lh := UiStyle.line_height()
	UiStyle.draw_text(ci, Vector2(o.x, o.y + asc), q.title, UiStyle.color("accent"))
	var sub: String = Quest.GENRE_NAMES.get(q.genre, q.genre)
	if not q.place.is_empty():
		sub += " — " + q.place
	if id == Quests.tracked:
		sub += " — suivie"
	UiStyle.draw_text(ci, Vector2(o.x, o.y + 12 + asc), sub, UiStyle.color("dim"))
	var y := o.y + 28 + asc
	var bottom := PANEL.end.y - FOOTER_H - 20
	# Le résumé, puis le carnet du héros : les étapes franchies en sourdine, l'étape en cours en
	# clair ; à la fin, la conclusion. Si tout ne tient pas, on garde les dernières pages.
	var blocks: Array = []
	if not q.summary.is_empty():
		blocks.append({"text": q.summary, "col": "text", "keep": true})
	var history: Array = st.get("history", [])
	for k in history.size():
		var s_name: String = history[k]
		var current: bool = k == history.size() - 1 and st["status"] == Quests.RUNNING
		blocks.append({"text": q.stages[s_name]["text"], "col": "text" if current else "dim"})
	if st["status"] == Quest.SUCCESS:
		blocks.append({"text": q.success_text if not q.success_text.is_empty() else "Quête réussie.", "col": "accent"})
	elif st["status"] == Quest.FAILURE:
		blocks.append({"text": q.failure_text if not q.failure_text.is_empty() else "Quête ratée.", "col": "dim"})
	var wrapped: Array = []
	for b: Dictionary in blocks:
		wrapped.append({"lines": UiStyle.wrap(b["text"], w), "col": b["col"], "keep": b.get("keep", false)})
	var room := int((bottom - y) / lh)
	var used := 0
	for b: Dictionary in wrapped:
		used += (b["lines"] as PackedStringArray).size() + 1
	var cut := false
	while used - 1 > room and wrapped.size() > 2:
		var drop_i := 1 if (wrapped[0]["keep"] as bool) else 0
		used -= (wrapped[drop_i]["lines"] as PackedStringArray).size() + 1
		wrapped.remove_at(drop_i)
		cut = true
	for b: Dictionary in wrapped:
		if cut and not b["keep"]:
			UiStyle.draw_text(ci, Vector2(o.x, y), "…", UiStyle.color("dim"))
			y += lh
			cut = false
		for l: String in b["lines"]:
			if y > bottom:
				break
			UiStyle.draw_text(ci, Vector2(o.x, y), l, UiStyle.color(b["col"]))
			y += lh
		y += 4
	# Actions, en bas de la colonne
	var ay := PANEL.end.y - FOOTER_H - 16
	var ax := o.x
	if can_track():
		var kw := UiStyle.draw_key_label(ci, Vector2(ax, ay), "E")
		UiStyle.draw_text(ci, Vector2(ax + kw + 3, ay + 9), "Suivre", UiStyle.color("text"))
		var rw := kw + 3 + UiStyle.text_width("Suivre")
		_action_rects["track"] = Rect2(ax - 2, ay - 2, rw + 4, 15)
		ax += rw + 14
	var hv := hide_verb()
	if not hv.is_empty():
		var kw2 := UiStyle.draw_key_label(ci, Vector2(ax, ay), "H")
		UiStyle.draw_text(ci, Vector2(ax + kw2 + 3, ay + 9), hv, UiStyle.color("text"))
		_action_rects["hide"] = Rect2(ax - 2, ay - 2, kw2 + 3 + UiStyle.text_width(hv) + 4, 15)


func _draw_footer(ci: CanvasItem) -> void:
	var y := PANEL.end.y - FOOTER_H + 4
	var close_label := "Fermer"
	var cw := UiStyle.text_width(close_label)
	var kx := PANEL.end.x - PAD - cw - 3
	UiStyle.draw_text(ci, Vector2(kx, y + 9), close_label, UiStyle.color("dim"))
	var key_w := maxf(UiStyle.key_texture().get_width(), UiStyle.text_width("J") + 3.0)
	UiStyle.draw_key_label(ci, Vector2(kx - key_w - 3, y), "J")
	if TABS[tab] == "herbier":
		var count := "%d plantes sur %d" % [Botany.count_known(), Botany.count_all()]
		UiStyle.draw_text(ci, Vector2(PANEL.position.x + PAD, y + 9), count, UiStyle.color("dim"))
	if TABS[tab] == "grimoire":
		var count := "%d composants sur %d" % [Alchemy.known().size(), AlchemyDB.ids().size()]
		UiStyle.draw_text(ci, Vector2(PANEL.position.x + PAD, y + 9), count, UiStyle.color("dim"))
	if TABS[tab] == "en_cours" and Quests.tracked.is_empty() and not rows.is_empty():
		UiStyle.draw_text(ci, Vector2(PANEL.position.x + PAD, y + 9), "Aucune quête suivie", UiStyle.color("dim"))


## Page de l'herbier : le dessin de la plante (sur pied, à l'échelle 2), son nom, son milieu, les
## parties qu'on en cueille, puis les notes du héros.
func _draw_page(ci: CanvasItem) -> void:
	var sp := selected_plant()
	if sp.is_empty():
		return
	var d := PlantDB.species(sp)
	var o := PANEL.position + Vector2(DETAIL_X, LIST_TOP)
	var w := PANEL.size.x - DETAIL_X - PAD
	var asc := UiStyle.ascent()
	var lh := UiStyle.line_height()
	var prop := AssetsDB.prop(str(d.get("drawing", "")))
	var tx := o.x
	var pic_bottom := o.y
	if not prop.is_empty() and ResourceLoader.exists(str(prop["texture"])):
		var tex: Texture2D = load(str(prop["texture"]))
		var sz := tex.get_size() * 2.0
		ci.draw_style_box(UiStyle.panel(), Rect2(o + Vector2(-2, -2), sz + Vector2(4, 4)))
		ci.draw_texture_rect(tex, Rect2(o, sz), false)
		tx += sz.x + 8
		pic_bottom = o.y + sz.y + 2
	var tw := o.x + w - tx
	UiStyle.draw_text(ci, Vector2(tx, o.y + asc), _fit(str(d.get("name", sp)), tw), UiStyle.color("accent"))
	var y := o.y + 14 + asc
	var parts: PackedStringArray = []
	for p: Dictionary in d.get("parts", []):
		parts.append(String(PlantDB.PART_LABELS.get(p["part"], p["part"])).to_lower())
	var facts: PackedStringArray = []
	if not str(d.get("habitat", "")).is_empty():
		facts.append("Milieu : " + str(d["habitat"]))
	facts.append("Je cueille : " + ", ".join(parts))
	var n := Botany.harvests(sp)
	if n > 0:
		facts.append("Cueillie %d fois" % n)
	for f in facts:
		for l in UiStyle.wrap(f, tw):
			UiStyle.draw_text(ci, Vector2(tx, y), l, UiStyle.color("dim"))
			y += lh
	y = maxf(y + 4, pic_bottom + 6 + asc)
	var bottom := PANEL.end.y - FOOTER_H - 4
	var notes := str(d.get("herbarium", ""))
	if not str(d.get("danger", "")).is_empty() and notes.is_empty():
		notes = "Attention : " + str(d["danger"]) + "."
	for l in UiStyle.wrap(notes, w):
		if y > bottom:
			break
		UiStyle.draw_text(ci, Vector2(o.x, y), l, UiStyle.color("text"))
		y += lh


## Page du grimoire : un composant ou une préparation réussie.
func _draw_grimoire_page(ci: CanvasItem) -> void:
	var e := selected_entry()
	if e.is_empty():
		return
	var lines := grimoire_lines(e)
	var o := PANEL.position + Vector2(DETAIL_X, LIST_TOP)
	var w := PANEL.size.x - DETAIL_X - PAD
	var asc := UiStyle.ascent()
	var lh := UiStyle.line_height()
	var bottom := PANEL.end.y - FOOTER_H - 4
	var y := o.y + asc
	for ln: Array in lines:
		if str(ln[0]) == "gap":
			y += 4
			continue
		for l in UiStyle.wrap(str(ln[1]), w):
			if y > bottom:
				return
			UiStyle.draw_text(ci, Vector2(o.x, y), l, UiStyle.color(str(ln[0])))
			y += lh


## Lignes d'une page du grimoire : [[couleur, texte]] (« gap » : un petit blanc).
func grimoire_lines(e: Dictionary) -> Array:
	var out: Array = []
	if e.has("comp"):
		var c: String = e["comp"]
		var d := AlchemyDB.component(c)
		out.append(["accent", AlchemyDB.name_of(c)])
		out.append(["dim", "Élément : %s — %s" % [str(d.get("element", "?")), str(d.get("usage", "?"))]])
		var how: String = HOW_KNOWN.get(Alchemy.how_known(c), "")
		if not how.is_empty():
			out.append(["dim", "Je l'ai appris " + how + "."])
		out.append(["gap", ""])
		var where := component_sources(c)
		out.append(["text", "Je le trouve dans : " + (", ".join(where) if not where.is_empty() else "je ne sais pas encore quoi") + "."])
		out.append(["gap", ""])
		out.append(["text", "Ses effets :"])
		var felt := Alchemy.felt_levels(c)
		var th: Array = d.get("thresholds", [])
		for i in th.size():
			var known: bool = felt.has(i)
			out.append(["text" if known else "dim", "Ȼ %s : %s" % [Alchemy.format_tenths(int(th[i]["at"])), str(th[i]["effect"]) if known else "?"]])
		return out
	var recs := Alchemy.recipes()
	var ri := int(e["recipe"])
	if ri < 0 or ri >= recs.size():
		return out
	var r: Dictionary = recs[ri]
	out.append(["accent", Alchemy.recipe_name(r["node"])])
	var comps := Alchemy.components_of(str(r["key"]))
	if not comps.is_empty():
		out.append(["dim", "La dernière : " + Alchemy.describe(comps)])
	if not (r["felt"] as Array).is_empty():
		var f := "; ".join(PackedStringArray(r["felt"]))
		out.append(["dim", "Ce qu'elle fait : " + f.left(1).to_lower() + f.substr(1) + "."])
	out.append(["gap", ""])
	var steps := Alchemy.recipe_steps(r["node"])
	for k in steps.size():
		out.append(["text", "%d. %s" % [k + 1, steps[k]]])
	out.append(["gap", ""])
	out.append(["dim", "Je peux la refaire d'un coup à une table d'alchimiste."])
	return out


## Où je trouve le composant `c` : les objets qui en portent, sauf les plantes que je ne connais
## pas encore, avec la concentration du grand livre (« racine de belladone Ȼ 1 »).
func component_sources(c: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for id: String in ItemDB.ids():
		var raw: Dictionary = ItemDB.item(id).get("components", {})
		if not raw.has(c) or Botany.is_unknown_item(id):
			continue
		var h := int(raw[c])  # centièmes de Ȼ
		var conc := Alchemy.format_tenths(h / 10) if h % 10 == 0 else "%d,%02d" % [h / 100, h % 100]
		out.append("%s Ȼ %s" % [ItemDB.name_of(id).to_lower(), conc])
	return out


## Coupe un texte trop long d'un « … ».
func _fit(text: String, width: float) -> String:
	if UiStyle.text_width(text) <= width:
		return text
	var t := text
	while t.length() > 1 and UiStyle.text_width(t + "…") > width:
		t = t.substr(0, t.length() - 1)
	return t.strip_edges() + "…"


## Marque de la ligne choisie : le même petit triangle que l'inventaire.
func _draw_marker(ci: CanvasItem, p: Vector2) -> void:
	for pass_i in 2:
		var col := UiStyle.color("shadow") if pass_i == 0 else UiStyle.color("accent")
		var q := p + (Vector2(0, 1) if pass_i == 0 else Vector2.ZERO)
		ci.draw_rect(Rect2(q, Vector2(1, 5)), col)
		ci.draw_rect(Rect2(q + Vector2(1, 1), Vector2(1, 3)), col)
		ci.draw_rect(Rect2(q + Vector2(2, 2), Vector2(1, 1)), col)


## Losange de la quête suivie, comme le repère de la mini-carte (5 × 5, contour sombre).
func _draw_diamond(ci: CanvasItem, p: Vector2) -> void:
	var c := MiniMap.col("target")
	var outline := MiniMap.col("outline")
	for pass_i in 2:
		for y in range(-3, 4):
			for x in range(-3, 4):
				var d := absi(x) + absi(y)
				if pass_i == 0 and d == 3:
					ci.draw_rect(Rect2(p + Vector2(x, y), Vector2.ONE), outline)
				elif pass_i == 1 and d <= 2:
					ci.draw_rect(Rect2(p + Vector2(x, y), Vector2.ONE), c)
