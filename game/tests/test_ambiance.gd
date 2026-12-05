# version 0.2.0
extends TestCase
## Ambiance vivante (M1-9) : fumée des cheminées, lucioles la nuit, herbe qui ondule,
## ombres de nuages le jour ; tout se coupe d'un bouton (menu de débogage).

const MAIN := preload("res://scenes/main.tscn")
# Une maison de bois (cheminée) et une écurie (sans cheminée), une mare bordée d'herbe.
const VALLON := """
[terrain]
..........................
..........................
..........................
..........................
..........................
..........................
...~~~~...................
...~~~~...................
..........................
[objets]
..........................
..........................
.....W..........E.........
..........................
..........................
..........................
..........................
..........................
.........@................
"""


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.parse(VALLON)
	add_child(main)
	return main


func _building(main: Node2D, b_name: String) -> Building:
	for n in main.world.get_children():
		if n is Building and (n as Building).building_name == b_name:
			return n
	return null


func test_effets_au_manifeste() -> void:
	var d: Dictionary = AssetsDB.manifest().get("ambient", {})
	for key in ["smoke", "firefly", "clouds"]:
		check(d.has(key), "effet %s absent du manifeste" % key)
		if d.has(key):
			check(load(d[key]["texture"]) != null, "%s : image manquante" % key)
	var smoke: Texture2D = load(d["smoke"]["texture"])
	check_eq(smoke.get_width(), int(d["smoke"]["frame"]) * int(d["smoke"]["frames"]), "planche de fumée : images côte à côte")
	# les bâtiments à cheminée savent d'où part la fumée ; une bouche au-dessus du faîtage
	for b in ["inn", "house", "log_house"]:
		var bd := AssetsDB.building(b)
		check(bd.has("chimney"), "%s : bouche de cheminée au manifeste" % b)
		if bd.has("chimney"):
			check(float(bd["chimney"][1]) < float(bd["roof_rect"][1]) + 30.0, "%s : la bouche est en haut du toit" % b)
	for b in ["stable", "barn"]:
		check(not AssetsDB.building(b).has("chimney"), "%s : pas de cheminée, pas de fumée" % b)


func test_les_cheminees_fument() -> void:
	var main := _monde()
	await frames(3)
	var house := _building(main, "log_house")
	var stable := _building(main, "stable")
	check(house != null and house.smoke != null, "la maison de bois fume")
	check(stable != null and stable.smoke == null, "l'écurie ne fume pas")
	if house and house.smoke:
		var p0: Dictionary = house.smoke.puff(0)
		# en vieillissant, une bouffée monte, part vers l'est et grossit
		var young := {}
		var old := {}
		for i in ChimneySmoke.AMOUNT:
			var p := house.smoke.puff(i)
			if young.is_empty() or p["pos"].y > young["pos"].y:
				young = p
			if old.is_empty() or p["pos"].y < old["pos"].y:
				old = p
		check(old["pos"].y < young["pos"].y - 20, "la fumée monte")
		check(old["pos"].x > young["pos"].x, "le vent la pousse vers l'est")
		check(old["frame"] > young["frame"], "elle grossit en montant")
		check(p0["pos"] == (p0["pos"] as Vector2).round(), "positions arrondies au pixel")
		# passe de DA (M1-10) : la bouffée reste pleine jusqu'aux deux tiers de sa montée,
		# sinon la fumée n'est plus qu'un fil de points clairs
		var half := 0
		for i in ChimneySmoke.AMOUNT:
			var p := house.smoke.puff(i)
			if p["frame"] >= 2 and p["alpha"] > 0.95:
				half += 1
		check(half >= 1, "les grosses bouffées sont pleines avant de s'effacer")
	main.queue_free()


func test_lucioles_la_nuit_seulement() -> void:
	var main := _monde()
	await frames(2)
	var ff: Fireflies = main.ambience.fireflies
	check(ff.swarms.size() >= 1, "un essaim au bord de la mare")
	for s in ff.swarms:
		var c := Vector2i(s / 16.0)
		check(c.x >= 1 and c.x <= 8 and c.y >= 3 and c.y <= 10, "essaim près de l'eau (case %s)" % c)
	main.day_night.set_phase(0)
	check(not ff.visible and ff.lit_count() == 0, "pas de lucioles le jour")
	main.day_night.set_phase(2)
	await frames(2)
	check(ff.visible, "lucioles visibles la nuit")
	var lit := 0
	for i in 40:   # elles clignotent : sur quelques instants, plusieurs sont allumées
		ff._t = float(i) * 0.37
		lit = maxi(lit, ff.lit_count())
	check(lit >= 3, "plusieurs lucioles allumées la nuit (%d)" % lit)
	main.queue_free()


func test_ombres_de_nuages_le_jour() -> void:
	var main := _monde()
	await frames(2)
	var amb: Ambience = main.ambience
	main.day_night.set_phase(0)
	check(amb.cloud_strength() > 0.0 and amb.clouds.visible, "ombres de nuages en plein jour")
	main.day_night.set_phase(2)
	check(amb.cloud_strength() == 0.0 and not amb.clouds.visible, "pas d'ombres de nuages la nuit")
	main.day_night.set_hour(19.5)
	check(amb.cloud_strength() < Ambience.CLOUD_STRENGTH, "ombres plus faibles au crépuscule")
	main.queue_free()


func test_tout_se_coupe() -> void:
	var main := _monde()
	await frames(2)
	var gm := main.ground.material as ShaderMaterial
	check(float(gm.get_shader_parameter("wind_strength")) > 0.0, "l'herbe ondule")
	main.debug_menu.set_ambience(false)
	check(float(gm.get_shader_parameter("wind_strength")) == 0.0, "l'herbe ne bouge plus")
	check(not main.ambience.clouds.visible, "plus de nuages")
	main.day_night.set_phase(2)
	check(not main.ambience.fireflies.visible, "plus de lucioles")
	check(not _building(main, "log_house").smoke.visible, "plus de fumée")
	main.debug_menu.set_ambience(true)
	check(main.ambience.fireflies.visible and _building(main, "log_house").smoke.visible, "tout revient")
	main.queue_free()
