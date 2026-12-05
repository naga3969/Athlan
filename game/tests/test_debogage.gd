# version 0.1.0
extends TestCase
## Menu de débogage (M1-4b) et heure continue du jour.

const MAIN := preload("res://scenes/main.tscn")
const MINI := """
[terrain]
............
............
............
[objets]
............
.@...B..L...
............
[reperes]
Coin : 10,0
"""


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(MINI)
	add_child(main)
	return main


func test_le_menu_s_ouvre_et_se_ferme() -> void:
	var main := _monde()
	await frames(2)
	check(not main.debug_menu.is_open(), "le menu doit être fermé au lancement")
	var ev := InputEventAction.new()
	ev.action = "debug_menu"
	ev.pressed = true
	main.debug_menu._unhandled_input(ev)
	check(main.debug_menu.is_open(), "l'action debug_menu doit ouvrir le menu")
	main.debug_menu.toggle()
	check(not main.debug_menu.is_open(), "un second appui doit fermer le menu")
	main.queue_free()


func test_changer_l_heure_rallume_les_lampes() -> void:
	var main := _monde()
	await frames(2)
	var lamp: Prop = main.world.get_node("LampPost")
	main.debug_menu.set_hour(14.0)
	check(not lamp.light.enabled, "lampe éteinte à 14 h")
	check_eq(main.day_night.phase, 0, "14 h est le jour")
	main.debug_menu.set_hour(19.0)
	check(lamp.light.enabled, "lampe allumée à 19 h")
	check(not main.hero.lantern.enabled, "lanterne encore éteinte à 19 h")
	check_eq(main.day_night.phase, 1, "19 h est le crépuscule")
	main.debug_menu.set_hour(23.0)
	check(main.hero.lantern.enabled, "lanterne allumée à 23 h")
	check_eq(main.day_night.phase, 2, "23 h est la nuit")
	check_eq(main.debug_menu.hour_slider.value, 23.0, "le curseur suit l'heure")
	main.queue_free()


func test_l_heure_est_continue_et_les_moments_inchanges() -> void:
	var main := _monde()
	await frames(2)
	var dn: DayNight = main.day_night
	for i in DayNight.PHASES.size():
		dn.set_phase(i)
		check(dn.color.is_equal_approx(DayNight.PHASES[i]["ambient"]), "teinte du moment %d inchangée" % i)
	dn.set_hour(17.5)
	var day: Color = dn.color
	dn.set_hour(19.5)
	var dusk: Color = dn.color
	dn.set_hour(18.5)
	check(dn.color.is_equal_approx(day.lerp(dusk, 0.5)), "à 18 h 30, teinte entre jour et crépuscule")
	dn.set_hour(25.0)
	check_eq(dn.hour, 1.0, "l'heure se ramène entre 0 et 24")
	check_eq(DayNight.format_hour(7.5), "07:30", "affichage de l'heure")
	main.queue_free()


func test_le_temps_avance() -> void:
	var main := _monde()
	await frames(2)
	main.debug_menu.set_hour(10.0)
	main.debug_menu.set_time_speed(120.0)  # 2 h de jeu par seconde
	await get_tree().create_timer(0.5).timeout
	check(main.day_night.hour > 10.3, "le temps doit avancer (heure %.2f)" % main.day_night.hour)
	main.debug_menu.set_time_speed(0.0)
	var h: float = main.day_night.hour
	await frames(10)
	check_eq(main.day_night.hour, h, "temps arrêté")
	main.queue_free()


func test_passe_muraille_et_vitesse() -> void:
	var main := _monde()
	await frames(2)
	var barrel: Node2D = main.world.get_node("Barrel")
	main.debug_menu.set_ghost(true)
	main.debug_menu.set_hero_speed(2.0)
	main.hero.input_override = Vector2.RIGHT
	await frames(45)
	check(main.hero.position.x > barrel.position.x + 6, "en passe-muraille, le héros traverse le tonneau (x=%.1f)" % main.hero.position.x)
	main.hero.input_override = Vector2.ZERO
	main.debug_menu.set_ghost(false)
	check_eq(main.hero.collision_mask, 1, "les collisions reviennent")
	main.queue_free()


func test_teleportation_aux_points_d_interet() -> void:
	var main := _monde()
	await frames(2)
	var pois: Array[Dictionary] = main.map.points_of_interest()
	check_eq(pois[0]["name"], "Départ", "le départ est le premier point")
	check_eq(pois[-1]["name"], "Coin", "le repère de la carte est proposé")
	main.debug_menu.teleport(pois[-1]["cell"])
	check_eq(main.hero.position, main.map.cell_to_feet(Vector2i(10, 0)), "le héros est téléporté")
	main.queue_free()


func test_reperes_de_la_grande_carte_valides() -> void:
	var m := MapData.load_file("res://maps/auberge.txt")
	check(m.errors.is_empty(), "erreurs : %s" % ", ".join(m.errors))
	check(m.landmarks.size() >= 3, "la grande carte doit proposer des repères")
	var bad := MapData.parse("[terrain]\n~~\n..\n[objets]\n..\n@.\n[reperes]\nEau : 0,0\nLoin : 9,9\nFaux : x\n")
	check_eq(bad.errors.size(), 3, "repère dans l'eau, hors carte, mal écrit : erreurs %s" % ", ".join(bad.errors))


func test_afficher_les_collisions() -> void:
	var main := _monde()
	await frames(2)
	main.debug_menu.set_show_collisions(true)
	check(get_tree().debug_collisions_hint, "l'affichage des collisions est activé")
	main.debug_menu.set_show_collisions(false)
	check(not get_tree().debug_collisions_hint, "et se désactive")
	main.queue_free()
