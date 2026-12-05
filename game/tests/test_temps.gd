# version 0.1.0
extends TestCase
## Le temps qui passe (M2-1) : horloge qui tourne seule, jours, aube, affichage.

const MAIN := preload("res://scenes/main.tscn")
const MINI := """
[terrain]
........
........
[objets]
........
.@....L.
"""


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(MINI)
	add_child(main)
	return main


func test_le_temps_passe_tout_seul() -> void:
	var main := _monde()
	await frames(2)
	var dn: DayNight = main.day_night
	check_eq(dn.time_speed, DayNight.NORMAL_SPEED, "le temps tourne à la vitesse normale au lancement")
	check(is_equal_approx(DayNight.NORMAL_SPEED * 60.0, 1.0), "1 minute réelle = 1 heure de jeu")
	dn.set_hour(10.0)
	await get_tree().create_timer(0.6).timeout
	# 0,6 s réelle = 0,01 h de jeu à la vitesse normale (moins quelques images de marge).
	check(dn.hour > 10.005 and dn.hour < 10.05, "l'heure avance doucement (heure %.4f)" % dn.hour)
	main.queue_free()


func test_le_jour_change_a_minuit() -> void:
	var main := _monde()
	await frames(2)
	var dn: DayNight = main.day_night
	dn.time_speed = 0.0
	var seen: Array[int] = []
	dn.day_changed.connect(func(d: int) -> void: seen.append(d))
	check_eq(dn.day, 1, "la partie commence au jour 1")
	dn.set_hour(23.9)
	dn.advance(0.2)
	check_eq(dn.day, 2, "minuit passé : jour 2")
	check(absf(dn.hour - 0.1) < 0.001, "et l'heure repart de 0 (%.3f)" % dn.hour)
	check_eq(seen, [2] as Array[int], "le signal day_changed est émis une fois")
	dn.set_hour(23.0)
	check_eq(dn.day, 2, "régler l'heure (débogage) ne change pas de jour")
	dn.advance(24.0 * 6)
	check_eq(dn.day, 8, "six jours plus tard : jour 8")
	check_eq(dn.weekday(), 1, "le jour 8 est le premier jour de la semaine")
	main.queue_free()


func test_le_temps_s_arrete() -> void:
	var main := _monde()
	await frames(2)
	var dn: DayNight = main.day_night
	dn.time_speed = 2.0
	dn.paused = true
	var h := dn.hour
	await frames(10)
	check_eq(dn.hour, h, "suspendu (dialogue), le temps ne bouge pas")
	dn.paused = false
	main.debug_menu.set_time_speed(0.0)
	h = dn.hour
	await frames(10)
	check_eq(dn.hour, h, "arrêté par le menu de débogage")
	main.debug_menu.set_time_speed(60.0)
	await frames(10)
	check(dn.hour > h, "relancé par le menu de débogage")
	main.queue_free()


func test_l_aube_a_sa_propre_teinte() -> void:
	var main := _monde()
	await frames(2)
	var dn: DayNight = main.day_night
	dn.time_speed = 0.0
	dn.set_phase(3)
	check_eq(DayNight.PHASES[3]["label"], "aube", "le quatrième moment est l'aube")
	check_eq(dn.phase, 3, "6 h 30 est l'aube")
	var dawn: Color = dn.color
	dn.set_phase(1)
	check(not dawn.is_equal_approx(dn.color), "l'aube ne reprend plus la teinte du crépuscule")
	check(dawn.b > dawn.r, "l'aube est plus froide (bleutée) que le crépuscule")
	check_eq(DayNight.nearest_phase(6.0), 3, "6 h : aube")
	check_eq(DayNight.nearest_phase(20.0), 1, "20 h : crépuscule")
	var order: Array[int] = []
	dn.set_phase(0)
	for i in 4:
		var ev := InputEventAction.new()
		ev.action = "cycle_time"
		ev.pressed = true
		dn._unhandled_input(ev)
		order.append(dn.phase)
	check_eq(order, [1, 2, 3, 0] as Array[int], "T suit la journée : crépuscule, nuit, aube, jour")
	main.queue_free()


func test_l_horloge_s_affiche() -> void:
	var main := _monde()
	await frames(2)
	var dn: DayNight = main.day_night
	dn.time_speed = 0.0
	dn.day = 3
	dn.set_hour(14.75)
	check_eq(dn.clock_text(), "Jour 3 — 14 h", "format de l'horloge")
	check_eq(main.clock.label.text, "Jour 3 — 14 h", "l'horloge affichée suit l'heure")
	dn.set_hour(23.5)
	dn.advance(1.0)
	check_eq(main.clock.label.text, "Jour 4 — 0 h", "et le jour")
	check(main.clock.label.get_global_rect().position.x > 640 / 2, "l'horloge est à droite de l'écran")
	main.queue_free()
