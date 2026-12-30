# version 0.1.2
class_name PauseMenu
extends CanvasLayer
## Menu Échap (M3-5, MECANIQUES § Sauvegarde, DA § Interface) : le temps s'arrête, le héros ne
## bouge plus, comme dans l'inventaire. Calque à part : la nuit ne l'assombrit pas.
##
##          ┌ Pause ───────────────────────────┐
##          │ ▸ Reprendre                      │
##          │   Sauvegarder   Jour 3 — 14 h 20 │
##          │   Charger       Jour 3 — 14 h 20 │
##          │   Charger l'auto  Jour 3 — 9 h 05│
##          │   Quitter                        │
##          │ Partie sauvegardée.  Échap Reprendre│
##          └──────────────────────────────────┘
##
## Haut / bas : ligne ; E ou Entrée : choisir ; Échap : reprendre ; souris : survol et clic.
## À droite de « Sauvegarder » et « Charger », le moment de la partie sauvegardée (« aucune » à
## droite de « Charger » s'il n'y en a pas). « Quitter » demande une seconde confirmation si on n'a pas sauvegardé depuis
## l'ouverture du menu ; il n'existe pas dans la version web (on ferme l'onglet).
## Une sauvegarde refusée (illisible, d'un autre format…) s'explique en bas, sans rien changer.

signal opened
signal closed

const PANEL_W := 236
const PAD := 8
const TITLE_H := 20
const ROW_H := 18
const FOOTER_H := 20
## Durée d'affichage d'un message, en secondes.
const MESSAGE_TIME := 3.0

const RESUME := "resume"
const SAVE := "save"
const LOAD := "load"
const LOAD_AUTO := "load_auto"
const QUIT := "quit"
const LABELS := {RESUME: "Reprendre", SAVE: "Sauvegarder", LOAD: "Charger",
	LOAD_AUTO: "Charger l'auto", QUIT: "Quitter"}

var main: Node
var is_open := false
## Lignes affichées, dans l'ordre (sans « Quitter » sur le web).
var entries: PackedStringArray = []
var selected := 0
var message := ""
## Vrai si le message est une erreur (écrit en rouge d'interface).
var message_is_error := false
var _message_left := 0.0
## Résumés des deux fichiers, relus à l'ouverture et après une sauvegarde.
var slot_summary := ""
var auto_summary := ""
## Une sauvegarde a été faite depuis l'ouverture du menu.
var saved_since_open := false
## « Quitter » a été choisi une fois sans sauvegarde : la seconde fois quitte.
var quit_armed := false
var canvas: Control
var _veil: ColorRect
var _row_rects: Array[Rect2] = []


func setup(p_main: Node) -> void:
	main = p_main


func _ready() -> void:
	name = "PauseMenu"
	layer = 9
	_veil = ColorRect.new()
	_veil.color = Color(UiStyle.color("shadow"), 0.55)
	_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_veil)
	canvas = Control.new()
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.draw.connect(_draw_menu)
	add_child(canvas)
	entries = PackedStringArray([RESUME, SAVE, LOAD, LOAD_AUTO])
	if not OS.has_feature("web"):
		entries.append(QUIT)
	visible = false


# --- Ouvrir, fermer --------------------------------------------------------------------------

func open() -> void:
	if is_open:
		return
	is_open = true
	visible = true
	selected = 0
	message = ""
	saved_since_open = false
	quit_armed = false
	_freeze(true)
	refresh_summaries()
	opened.emit()


func close() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	_freeze(false)
	closed.emit()


func _freeze(on: bool) -> void:
	var hero = main.get("hero") if main else null
	if hero != null and is_instance_valid(hero):
		hero.frozen = on
	var dn = main.get("day_night") if main else null
	if dn != null and is_instance_valid(dn):
		dn.paused = on


func refresh_summaries() -> void:
	slot_summary = SaveGame.summary(SaveGame.slot_path)
	auto_summary = SaveGame.summary(SaveGame.auto_path)
	_redraw()


func select(i: int) -> void:
	selected = clampi(i, 0, entries.size() - 1)
	_redraw()


# --- Choisir ---------------------------------------------------------------------------------

## Exécute la ligne choisie.
func activate() -> void:
	var e := entries[selected]
	if e != QUIT:
		quit_armed = false
	match e:
		RESUME:
			close()
		SAVE:
			do_save()
		LOAD:
			do_load(SaveGame.slot_path)
		LOAD_AUTO:
			do_load(SaveGame.auto_path)
		QUIT:
			do_quit()


func do_save() -> void:
	var err: String = main.save_game(SaveGame.slot_path)
	if err.is_empty():
		saved_since_open = true
		refresh_summaries()
		_say("Partie sauvegardée.")
	else:
		_say(err, true)


## Charge un fichier : s'il est refusé, le message le dit et rien ne change ; sinon le menu se
## ferme et la partie reprend là où elle avait été sauvegardée.
func do_load(path: String) -> void:
	var check := SaveGame.read(path, main.get("map_override"))
	if check.has("error"):
		_say(check["error"], true)
		return
	close()
	var err: String = main.load_game(path)
	if not err.is_empty():
		push_error(err)


func do_quit() -> void:
	if not saved_since_open and not quit_armed:
		quit_armed = true
		_say("Rien n'est sauvegardé : encore une fois pour quitter.", true)
		return
	get_tree().quit()


func _say(text: String, error := false) -> void:
	message = text
	message_is_error = error
	_message_left = MESSAGE_TIME
	_redraw()


func _redraw() -> void:
	if canvas:
		canvas.queue_redraw()


func _process(delta: float) -> void:
	if _message_left > 0.0:
		_message_left -= delta
		if _message_left <= 0.0:
			message = ""
			quit_armed = false
			_redraw()


# --- Entrées ---------------------------------------------------------------------------------

## Échap ouvre le menu quand rien d'autre ne le prend : l'inventaire et le coffre le lisent avant
## (`_input`) pour se fermer, une conversation aussi ; ici on ne reçoit que ce qui reste.
func _unhandled_input(event: InputEvent) -> void:
	if is_open or not event.is_action_pressed("ui_cancel") or event.is_echo():
		return
	if _may_open():
		open()
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if not is_open:
		return
	get_viewport().set_input_as_handled()  # rien ne passe au monde tant que le menu est ouvert
	if event is InputEventMouseMotion:
		var i := _row_at(event.position)
		if i >= 0 and i != selected:
			select(i)
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var i := _row_at(event.position)
		if i >= 0:
			select(i)
			activate()
		elif not panel_rect().has_point(event.position):
			close()
		return
	if not event.is_pressed():
		return
	var up := event.is_action_pressed("move_up") or event.is_action_pressed("ui_up")
	var down := event.is_action_pressed("move_down") or event.is_action_pressed("ui_down")
	if event.is_echo() and not (up or down):
		return
	if event.is_action_pressed("ui_cancel"):
		close()
	elif up:
		select(posmod(selected - 1, entries.size()))
	elif down:
		select(posmod(selected + 1, entries.size()))
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		activate()


## Pas pendant un passage de porte, une conversation ou un autre écran ouvert.
func _may_open() -> bool:
	if main == null:
		return false
	if main.get("travelling") == true:
		return false
	var hero = main.get("hero")
	if hero == null or not is_instance_valid(hero):
		return false
	for k in ["inventory_screen", "container_screen", "alchemy_screen", "journal", "books_screen"]:
		var s = main.get(k)
		if s != null and is_instance_valid(s) and s.is_open:
			return false
	var inter = main.get("interaction")
	if inter != null and is_instance_valid(inter) and inter.showing != null:
		return false
	return true


func _row_at(p: Vector2) -> int:
	for i in _row_rects.size():
		if _row_rects[i].has_point(p):
			return i
	return -1


# --- Dessin ----------------------------------------------------------------------------------

func panel_rect() -> Rect2:
	var view := Vector2(640, 360)
	if is_inside_tree():
		view = get_viewport().get_visible_rect().size
	var h := TITLE_H + entries.size() * ROW_H + 6 + FOOTER_H
	return Rect2(floorf((view.x - PANEL_W) * 0.5), floorf((view.y - h) * 0.5), PANEL_W, h)


## Texte à droite d'une ligne (le moment sauvegardé), et s'il est atténué.
func row_note(e: String) -> String:
	match e:
		SAVE:
			return slot_summary  # ce qui sera remplacé ; rien s'il n'y a pas encore de sauvegarde
		LOAD:
			return slot_summary if not slot_summary.is_empty() else "aucune"
		LOAD_AUTO:
			return auto_summary if not auto_summary.is_empty() else "aucune"
	return ""


func _draw_menu() -> void:
	var ci := canvas
	var r := panel_rect()
	var o := r.position
	ci.draw_style_box(UiStyle.panel(), r)
	var asc := UiStyle.ascent()
	var text := UiStyle.color("text")
	var dim := UiStyle.color("dim")
	var accent := UiStyle.color("accent")
	UiStyle.draw_text(ci, o + Vector2(PAD, 4 + asc), "Pause", accent)
	_hline(ci, o.y + TITLE_H - 3, r)
	_row_rects.clear()
	var y := o.y + TITLE_H
	for i in entries.size():
		var e := entries[i]
		var on := i == selected
		var row := Rect2(o.x + 3, y, r.size.x - 6, ROW_H)
		_row_rects.append(row)
		if on:
			ci.draw_rect(Rect2(row.position + Vector2(1, 1), row.size - Vector2(2, 2)), Color(UiStyle.color("shadow"), 0.35))
			_draw_marker(ci, Vector2(o.x + PAD, y + 6))
		var base := y + 4 + asc
		var label: String = LABELS[e]
		var empty := (e == LOAD and slot_summary.is_empty()) or (e == LOAD_AUTO and auto_summary.is_empty())
		UiStyle.draw_text(ci, Vector2(o.x + PAD + 8, base), label, dim if empty else (accent if on else text))
		var note := row_note(e)
		if not note.is_empty():
			UiStyle.draw_text(ci, Vector2(r.end.x - PAD - UiStyle.text_width(note) + 1, base), note, dim)
		y += ROW_H
	var fy := r.end.y - FOOTER_H
	_hline(ci, fy, r)
	var label := "Reprendre"
	var lw := UiStyle.text_width(label)
	var kx := r.end.x - PAD - lw - 3
	UiStyle.draw_text(ci, Vector2(kx, fy + 13), label, dim)
	var key_w := UiStyle.text_width("Échap") + 3.0
	UiStyle.draw_key_label(ci, Vector2(kx - key_w - 3, fy + 4), "Échap")
	if not message.is_empty():
		# Un long message (sauvegarde refusée) s'écrit au-dessus du panneau, sur sa propre planche.
		var col := UiStyle.color("danger") if message_is_error else text
		var mw := UiStyle.text_width(message) + 10.0
		if mw <= kx - key_w - 3 - (o.x + PAD) - 4:
			UiStyle.draw_text(ci, Vector2(o.x + PAD, fy + 13), message, col)
		else:
			var mr := Rect2(floorf(r.get_center().x - mw * 0.5), r.end.y + 4, mw, 15)
			ci.draw_style_box(UiStyle.panel(), mr)
			UiStyle.draw_text(ci, Vector2(mr.position.x + 5, mr.position.y + 2 + asc), message, col)


func _hline(ci: CanvasItem, y: float, r: Rect2) -> void:
	ci.draw_rect(Rect2(r.position.x + PAD - 2, y, r.size.x - PAD * 2 + 4, 1), UiStyle.color("shadow"))


## Marque de la ligne choisie : le même petit triangle que l'inventaire et les dialogues.
func _draw_marker(ci: CanvasItem, p: Vector2) -> void:
	for pass_i in 2:
		var col := UiStyle.color("shadow") if pass_i == 0 else UiStyle.color("accent")
		var q := p + (Vector2(0, 1) if pass_i == 0 else Vector2.ZERO)
		ci.draw_rect(Rect2(q, Vector2(1, 5)), col)
		ci.draw_rect(Rect2(q + Vector2(1, 1), Vector2(1, 3)), col)
		ci.draw_rect(Rect2(q + Vector2(2, 2), Vector2(1, 1)), col)
