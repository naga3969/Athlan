# version 0.1.0
extends TestCase
## Pièces dessinées (M3-3b, INBOX du 2026-12-07) : une image par pièce, de taille croissante,
## et le décompte en pièces que montre la bourse.


func test_une_image_par_piece() -> void:
	var last := 0
	for i in range(Money.UNITS.size() - 1, -1, -1):  # de la piastre au tournoi
		var unit: String = Money.UNITS[i][0]
		var tex := Money.coin_icon(unit)
		check(tex != null, "image de la pièce « %s » au manifeste" % unit)
		if tex == null:
			continue
		check(tex.get_width() > last, "« %s » plus grande que la pièce d'en dessous" % unit)
		check(tex.get_height() <= 14, "« %s » tient à peu près dans une ligne de texte" % unit)
		last = tex.get_width()
	check(Money.coin_icon("ecu") == null, "pas d'image pour une pièce inconnue")


func test_decompte_en_pieces() -> void:
	check_eq(Money.split(0), [], "bourse vide : aucune pièce")
	check_eq(Money.split(5), [["piastre", 5]], "menue monnaie")
	check_eq(Money.split(Money.parse("1 liard 3 deniers 6 piastres")),
		[["liard", 1], ["denier", 3], ["piastre", 6]], "bourse de départ")
	check_eq(Money.split(Money.parse("1 tournoi 1 ob")), [["tournoi", 1], ["ob", 1]], "pas de pièce à zéro")
	var total := 0
	for part in Money.split(20000):
		total += int(part[1]) * Money.unit_value(part[0])
	check_eq(total, 20000, "le décompte rend le même total")


func test_largeur_dessinee() -> void:
	check_eq(UiStyle.coins_width(0), 0.0, "rien à dessiner pour 0")
	var one := UiStyle.coins_width(1)
	var two := UiStyle.coins_width(17)
	check(one > 0.0, "une piastre prend de la place")
	check(two > one, "deux pièces prennent plus de place qu'une")
