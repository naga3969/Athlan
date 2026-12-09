# version 0.1.0
extends TestCase
## Passe de DA de M3 (M3-9) : corrections relevées contre `DA.md` § Interface.

const MAIN := preload("res://scenes/main.tscn")


func _monde() -> Node2D:
	var main: Node2D = MAIN.instantiate()
	main.map_override = MapData.load_file("res://maps/auberge.txt")
	add_child(main)
	return main


## Une annonce ne s'écoule pas sous la planche d'un écran : elle attend qu'on le referme.
func test_les_annonces_attendent_la_fin_des_ecrans() -> void:
	var main := _monde()
	await get_tree().process_frame
	var n: ExchangeNotice = main.interaction.notice
	n.lines.clear()
	check(not n.screen_open(), "aucun écran ouvert au départ")
	n.push({"gain": true, "id": "pain_seigle", "n": 1, "piastres": 0})
	for k in ["inventory_screen", "journal", "mini_map", "pause_menu"]:
		var screen = main.get(k)
		screen.open()
		check(n.screen_open(), "%s ouvert : la pile est retenue" % k)
		n._process(ExchangeNotice.SHOW_TIME + 1.0)
		check_eq(n.lines.size(), 1, "%s : l'annonce attend" % k)
		check(not n.canvas.visible, "%s : la pile est cachée" % k)
		screen.close()
	n._process(0.01)
	check(n.canvas.visible, "écrans fermés : la pile revient")
	check_eq(n.lines.size(), 1, "l'annonce est encore là")
	n._process(ExchangeNotice.SHOW_TIME)
	check(n.lines.is_empty(), "puis elle s'écoule normalement")
	main.queue_free()


## Les noms de la grande carte sont posés sur une étiquette sombre, sans se chevaucher.
func test_etiquettes_des_noms_de_la_grande_carte() -> void:
	var main := _monde()
	await get_tree().process_frame
	var mm: MiniMap = main.mini_map
	mm.open()
	await get_tree().process_frame
	await get_tree().process_frame
	check_eq(mm.label_rects.size(), mm.placed_labels.size(), "une étiquette par nom écrit")
	check(mm.label_rects.size() >= 5, "des noms sont écrits (%d)" % mm.label_rects.size())
	var inside := MiniMap.PANEL.grow(-MiniMap.PAD)
	for i in mm.label_rects.size():
		var r: Rect2 = mm.label_rects[i]
		check(inside.encloses(r), "« %s » dans la planche" % mm.placed_labels[i])
		check_eq(r.size.y, float(MiniMap.LABEL_H), "« %s » : hauteur de l'étiquette" % mm.placed_labels[i])
		check(r.size.x >= UiStyle.text_width(mm.placed_labels[i]) + 2.0, "« %s » : l'étiquette déborde du texte" % mm.placed_labels[i])
		for j in range(i + 1, mm.label_rects.size()):
			check(not r.intersects(mm.label_rects[j]), "« %s » et « %s » ne se chevauchent pas" % [mm.placed_labels[i], mm.placed_labels[j]])
	check(MiniMap.LABEL_PLATE_ALPHA >= 0.6 and MiniMap.LABEL_PLATE_ALPHA < 1.0, "étiquette sombre qui laisse deviner la carte")
	mm.close()
	main.queue_free()
