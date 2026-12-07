# version 0.1.0
class_name Money
extends RefCounted
## Monnaie de l'Empire (Q21, `docs/monde/monnaie.md`, D-045) : le jeu compte tout en
## **piastres** (un entier) et l'écrit dans les plus grandes pièces possibles.
##
##   16 piastres = 1 denier ; 8 deniers = 1 liard ; 16 liards = 1 ob ; 8 obs = 1 tournoi

## Du plus grand au plus petit : [singulier, pluriel, valeur en piastres].
const UNITS := [
	["tournoi", "tournois", 16384],
	["ob", "obs", 2048],
	["liard", "liards", 128],
	["denier", "deniers", 16],
	["piastre", "piastres", 1],
]
const NO_VALUE := "aucune"

static var _token_re: RegEx


## Texte d'une fiche (« 1 liard 4 deniers », « 5 piastres », « aucune ») → piastres.
## Rend -1 si le texte ne se lit pas.
static func parse(text: String) -> int:
	var t := text.strip_edges().to_lower()
	if t == NO_VALUE:
		return 0
	if t.is_empty():
		return -1
	if _token_re == null:
		_token_re = RegEx.create_from_string("(\\d+)\\s+([a-z]+)")
	var total := 0
	var consumed := 0
	for m in _token_re.search_all(t):
		# Rien d'autre que des espaces entre deux montants.
		if not t.substr(consumed, m.get_start() - consumed).strip_edges().is_empty():
			return -1
		consumed = m.get_end()
		var worth := unit_value(m.get_string(2))
		if worth == 0:
			return -1
		total += int(m.get_string(1)) * worth
	if consumed == 0 or not t.substr(consumed).strip_edges().is_empty():
		return -1
	return total


## Valeur d'une pièce par son nom (singulier ou pluriel) ; 0 si inconnue.
static func unit_value(word: String) -> int:
	for u in UNITS:
		if word == u[0] or word == u[1]:
			return u[2]
	return 0


## Piastres → « 1 liard 4 deniers 12 piastres » ; « sans valeur » pour 0.
static func format(piastres: int) -> String:
	if piastres <= 0:
		return "sans valeur"
	var parts: PackedStringArray = []
	var rest := piastres
	for u in UNITS:
		var n: int = rest / int(u[2])
		if n > 0:
			parts.append("%d %s" % [n, u[0] if n == 1 else u[1]])
			rest -= n * int(u[2])
	return " ".join(parts)
