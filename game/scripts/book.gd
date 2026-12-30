# version 0.1.0
class_name Book
extends RefCounted
## Un grand livre (M4-11a, `docs/mecaniques/grands-livres.md` § 1 et § 6) : des **pages**, une par
## élément du monde, faites de **lignes** qui s'apprennent une à une. Un livre se déclare en
## héritant de cette classe et en s'ajoutant à `Books.all()` ; un seul écran (`BooksScreen`) les
## dessine tous.
##
## Le livre ne garde rien : il lit ce que savent `Botany`, `Alchemy` et `Books`.

## États d'une page (fiche § 1). Une page ignorée ne se montre pas ; elle compte seulement.
const IGNORED := 0
const SEEN := 1
const OPEN := 2


## Identifiant du livre, première partie de l'identifiant de ses lignes (« flore »).
func id() -> String:
	return ""


## Titre de l'onglet.
func title() -> String:
	return ""


## Ce que dit la liste d'un livre encore vide.
func empty_text() -> String:
	return "Rien encore."


## Toutes les pages du livre, dans l'ordre : [{id, chapter, title, state}].
func all_pages() -> Array:
	return []


## Les pages qu'on voit : aperçues ou ouvertes.
func pages() -> Array:
	return all_pages().filter(func(p: Dictionary) -> bool: return int(p["state"]) != IGNORED)


## Les lignes de la page `page` qu'on peut apprendre dans le jeu tel qu'il est : [{id, state}],
## l'état valant 0, `Books.ABOUT` ou `Books.EXACT`. Ce sont elles que la barre comptera (M4-11c).
func lines(_page: String) -> Array:
	return []


## Ce que la page montre : {title, texture (chemin ou ""), facts: [textes], body: [[couleur, texte]]}
## (« gap » : un petit blanc).
func content(_page: String) -> Dictionary:
	return {"title": "", "texture": "", "facts": [], "body": []}


## « 3 pages ouvertes sur 10 ».
func count_text() -> String:
	var all := all_pages()
	var n := all.filter(func(p: Dictionary) -> bool: return int(p["state"]) == OPEN).size()
	return "%d %s sur %d" % [n, "page ouverte" if n < 2 else "pages ouvertes", all.size()]
