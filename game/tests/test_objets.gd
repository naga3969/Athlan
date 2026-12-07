# version 0.1.0
extends TestCase
## Objets (M3-1, D-045) : lecture des fiches, lignes fautives refusées avec leur numéro,
## fichiers du jeu valides, une icône pour chaque objet, monnaie de l'Empire (Q21).

const SAMPLE := """
# commentaire
== pain_seigle
nom : Pain de seigle
poids : 0,5
valeur : 5 piastres
Une miche dense et brune.
Elle tient au corps.

== truite
nom : Truite
poids : 0.4 kg
valeur : 1 liard 4 deniers
types : poisson, aliment
Une truite de torrent.
"""


func test_lecture_d_une_fiche() -> void:
	var res := ItemDB.parse(SAMPLE, "nourriture")
	check(res["errors"].is_empty(), "fiche d'exemple valide (%s)" % ", ".join(res["errors"]))
	check_eq(res["items"].size(), 2, "deux objets lus")
	var pain: Dictionary = res["items"][0]
	check_eq(pain["id"], "pain_seigle", "identifiant")
	check_eq(pain["name"], "Pain de seigle", "nom")
	check_eq(pain["category"], "nourriture", "catégorie = nom du fichier")
	check_eq(pain["weight_g"], 500, "0,5 kg = 500 g")
	check_eq(pain["value"], 5, "5 piastres")
	check_eq(pain["description"], "Une miche dense et brune. Elle tient au corps.", "description sur deux lignes")
	var truite: Dictionary = res["items"][1]
	check_eq(truite["weight_g"], 400, "point décimal et « kg » acceptés")
	check_eq(truite["value"], 128 + 4 * 16, "1 liard 4 deniers = 192 piastres")
	check_eq(Array(truite["tags"]), ["poisson", "aliment"], "types séparés par des virgules")


func test_lignes_fautives_refusees() -> void:
	var bad := """
texte perdu
== Pain Seigle
nom : Pain
poids : 0,5
valeur : 5 piastres
Description.
== fromage
nom : Fromage
poids : lourd
valeur : 3 écus
prix : 4
Description.
== pomme
nom : Pomme
valeur : 1 piastre
Une pomme.
== pomme
nom : Pomme
poids : 0,2
valeur : 1 piastre
Une pomme.
== chandelle
nom : Chandelle
poids : 0,1
valeur : 4 piastres
"""
	var res := ItemDB.parse(bad, "objets")
	var all := "\n".join(res["errors"])
	check(all.contains("ligne 2 : texte avant"), "texte avant la première fiche : ligne 2")
	check(all.contains("ligne 3 : identifiant invalide"), "identifiant avec majuscules et espace : ligne 3")
	check(all.contains("ligne 10 : poids illisible"), "poids illisible : ligne 10")
	check(all.contains("ligne 11 : valeur illisible"), "pièce inconnue : ligne 11")
	check(all.contains("ligne 12 : champ inconnu « prix »"), "champ inconnu : ligne 12")
	check(all.contains("ligne 14 : objet « pomme » sans poids"), "champ manquant signalé à la ligne de la fiche")
	check(all.contains("ligne 18 : objet « pomme » déjà défini"), "identifiant en double : ligne 18")
	check(all.contains("« chandelle » sans description"), "description obligatoire")
	check_eq(res["items"].size(), 0, "aucune fiche fautive n'est gardée (la seconde pomme est un doublon)")
	var cat := ItemDB.parse("== a\nnom : A\npoids : 1\nvaleur : aucune\nA.", "babioles")
	check(" ".join(cat["errors"]).contains("catégorie inconnue"), "fichier d'une catégorie inconnue refusé")


func test_fichiers_du_jeu_valides() -> void:
	ItemDB.load_all(true)
	check(ItemDB.errors().is_empty(), "fiches de game/objets valides (%s)" % ", ".join(ItemDB.errors()))
	check(ItemDB.ids().size() >= 20, "une vingtaine d'objets de départ (%d)" % ItemDB.ids().size())
	check_eq(ItemDB.item("pain_seigle").get("name", ""), "Pain de seigle", "le pain est lu depuis nourriture.txt")
	check(ItemDB.item("arnica")["tags"].has("plante"), "l'arnica est une plante (pour le sac à herbes, Q20)")
	check_eq(ItemDB.item("lettre_cachetee")["category"], "quete", "la lettre est un objet de quête")
	check_eq(ItemDB.ids()[0], "faucille", "rangés par onglet : les outils d'abord")


func test_une_icone_pour_chaque_objet() -> void:
	for id in ItemDB.ids():
		var tex := ItemDB.icon(id)
		check(tex != null, "icône de « %s » présente dans le manifeste" % id)
		if tex != null:
			check_eq(tex.get_size(), Vector2(16, 16), "icône de « %s » en 16 × 16" % id)
	check(ItemDB.icon("objet_qui_n_existe_pas") == null, "pas d'icône pour un objet inconnu")


func test_monnaie() -> void:
	check_eq(Money.parse("5 piastres"), 5, "piastres")
	check_eq(Money.parse("1 denier"), 16, "1 denier = 16 piastres")
	check_eq(Money.parse("1 liard"), 128, "1 liard = 8 deniers")
	check_eq(Money.parse("1 ob"), 2048, "1 ob = 16 liards")
	check_eq(Money.parse("1 tournoi"), 16384, "1 tournoi = 8 obs")
	check_eq(Money.parse("2 Liards 3 deniers"), 256 + 48, "majuscules et plusieurs pièces")
	check_eq(Money.parse("aucune"), 0, "« aucune » = 0")
	check_eq(Money.parse("12"), -1, "un nombre sans pièce est refusé")
	check_eq(Money.parse("3 écus"), -1, "pièce inconnue refusée")
	check_eq(Money.parse("3 deniers et 2 piastres"), -1, "mot parasite refusé")
	check_eq(Money.format(140), "1 liard 12 piastres", "140 piastres")
	check_eq(Money.format(16 * 4 + 128 + 5), "1 liard 4 deniers 5 piastres", "écrit dans les plus grandes pièces")
	check_eq(Money.format(2 * 16384 + 2048), "2 tournois 1 ob", "pluriel")
	check_eq(Money.format(0), "sans valeur", "zéro")
	check_eq(ItemDB.format_weight(500), "0,5 kg", "poids : 0,5 kg")
	check_eq(ItemDB.format_weight(2000), "2 kg", "poids : 2 kg")
	check_eq(ItemDB.format_weight(50), "0,05 kg", "poids : 0,05 kg")
