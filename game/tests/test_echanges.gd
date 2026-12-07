# version 0.1.0
extends TestCase
## Donner et recevoir en parlant (M3-4) : conditions sur le sac et la bourse, « ~ donne »,
## « ~ prends » (tout ou rien), erreurs signalées, notification.

const SAMPLE := """
== debut
[si a pomme] Toi : J'ai une pomme.
[si a 3 pomme] Toi : J'en ai même trois.
[si non a pain_seigle] Toi : Pas de pain.
[si a 2 deniers] Toi : Et de quoi payer.
* Donne-moi une pomme. [si a pomme] -> prise
* Je n'ai rien. [si non a pomme] -> fin

== prise
~ prends pomme
~ donne 2 pain_seigle
~ prends 1 denier
Marchand : Marché conclu.
~ prends 5 truite
Marchand : Et tes truites ?
~ donne 3 piastres
"""


func _inv(apples: int, purse: int) -> Inventory:
	var inv := Inventory.new()
	inv.add("pomme", apples)
	inv.purse = purse
	return inv


func _lines(d: Dialogue) -> PackedStringArray:
	var out: PackedStringArray = []
	var st := d.step()
	while st["kind"] == "line":
		out.append(st["text"])
		st = d.step()
	return out


func test_conditions_sur_le_sac_et_la_bourse() -> void:
	var d := Dialogue.parse(SAMPLE)
	check(d.errors.is_empty(), "exemple valide (%s)" % ", ".join(d.errors))
	d.inventory = _inv(1, 40)
	d.start()
	var said := _lines(d)
	check_eq(said, PackedStringArray(["J'ai une pomme.", "Pas de pain.", "Et de quoi payer."]),
		"une pomme, pas trois ; pas de pain ; 40 piastres ≥ 2 deniers")
	d.inventory = _inv(3, 10)
	d.start()
	said = _lines(d)
	check_eq(said, PackedStringArray(["J'ai une pomme.", "J'en ai même trois.", "Pas de pain."]),
		"trois pommes ; 10 piastres < 2 deniers")
	d.inventory = _inv(0, 0)
	d.start()
	var st := d.step()
	while st["kind"] == "line":
		st = d.step()
	check_eq(st["kind"], "choices", "une question")
	check_eq(st["options"], ["Je n'ai rien."], "sans pomme, seule la réponse « je n'ai rien »")


func test_don_et_prise() -> void:
	var d := Dialogue.parse(SAMPLE)
	var inv := _inv(2, 20)
	d.inventory = inv
	var seen: Array = []
	d.exchanged.connect(func(c: Dictionary) -> void: seen.append(c))
	d.start("prise")
	check_eq(d.step()["text"], "Marché conclu.", "la réplique après les échanges")
	check_eq(inv.count("pomme"), 1, "« ~ prends pomme » retire une pomme")
	check_eq(inv.count("pain_seigle"), 2, "« ~ donne 2 pain_seigle » en ajoute deux")
	check_eq(inv.purse, 4, "« ~ prends 1 denier » retire 16 piastres")
	check_eq(seen.size(), 3, "trois échanges annoncés")
	check_eq(seen[1], {"gain": true, "id": "pain_seigle", "n": 2, "piastres": 0}, "le don est annoncé")
	check_eq(seen[2], {"gain": false, "id": "", "n": 0, "piastres": 16}, "le paiement est annoncé")
	check(not d.refused, "rien de refusé jusque-là")
	check_eq(d.step()["text"], Dialogue.typo("Et tes truites ?"), "la conversation continue")
	check(d.refused, "« ~ prends 5 truite » sans truite est refusé")
	check_eq(seen.size(), 3, "une prise refusée n'est pas annoncée")
	check_eq(inv.count("pomme"), 1, "et ne retire rien d'autre")
	d.step()
	check_eq(inv.purse, 7, "« ~ donne 3 piastres » remplit la bourse")


func test_prise_refusee_si_bourse_trop_maigre() -> void:
	var d := Dialogue.parse("== a\n~ prends 2 liards\nX : fin")
	var inv := _inv(0, 200)
	d.inventory = inv
	d.start()
	d.step()
	check(d.refused, "2 liards = 256 piastres > 200 : refusé")
	check_eq(inv.purse, 200, "tout ou rien : la bourse n'est pas entamée")


func test_on_donne_aussi_ce_qu_on_porte() -> void:
	var inv := Inventory.new()
	inv.add("couteau")
	inv.equip("couteau")
	check(inv.give_away("couteau"), "un objet tenu en main se donne")
	check(not inv.has("couteau"), "il n'est plus là")
	check_eq(inv.slot_of("couteau"), "", "ni équipé")
	check(not inv.give_away("couteau"), "on ne donne pas ce qu'on n'a pas")


func test_erreurs_signalees() -> void:
	var bad := Dialogue.parse("== a\n[si a licorne] X : non\n~ donne 0 pomme\n~ prends\n~ donne 3 écus")
	check_eq(bad.errors.size(), 4, "quatre lignes fautives (%s)" % ", ".join(bad.errors))
	check(bad.errors[0].begins_with("ligne 2") and bad.errors[0].contains("licorne"), "objet inconnu, avec sa ligne")
	check(bad.errors[1].begins_with("ligne 3"), "nombre nul refusé")
	check(bad.errors[2].begins_with("ligne 4"), "« ~ prends » sans objet refusé")
	check(bad.errors[3].contains("écus"), "pièce inconnue refusée")


func test_notification() -> void:
	var n := ExchangeNotice.new()
	add_child(n)
	n.push({"gain": true, "id": "pain_seigle", "n": 1, "piastres": 0})
	n.push({"gain": true, "id": "pain_seigle", "n": 1, "piastres": 0})
	n.push({"gain": false, "id": "", "n": 0, "piastres": 16})
	check_eq(n.lines.size(), 2, "deux dons du même objet se cumulent")
	check_eq(ExchangeNotice.label(n.lines[0]["change"]), "+ Pain de seigle ×2", "texte du don")
	check_eq(ExchangeNotice.label(n.lines[1]["change"]), "– ", "un paiement s'écrit en pièces")
	ExchangeNotice.announce({"gain": true, "id": "pomme", "n": 2, "piastres": 0})
	check_eq(n.lines.size(), 3, "un objet ramassé s'annonce aussi")
	n._process(ExchangeNotice.SHOW_TIME + 0.1)
	check(n.lines.is_empty(), "la notification s'efface")
	n.queue_free()
