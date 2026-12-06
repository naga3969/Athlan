"""assetgen.interactions — version 0.5.0

Ce qu'on peut faire avec un objet ou un personnage (M2-2, MECANIQUES § Interagir) :
un verbe court (affiché dans l'invite « E Verbe ») et le texte montré dans la boîte.
Un objet absent de cette table n'est pas interactif. Ajouter une ligne ici suffit à rendre
un nouvel objet interactif, sans toucher au code du jeu (le manifeste porte l'entrée).

Textes *(proposés)* : écrits par Claude, à corriger librement par Antoine (une ligne chacun).
Objet qui s'ouvre (coffre, M2-4) : `verb` sert tant qu'il est fermé, `open_verb` une fois ouvert ;
`text` dit ce qu'il contient (une carte peut le remplacer coffre par coffre, section [contenus]).
`name` (facultatif) s'affiche en tête de la boîte, en couleur d'accent.
Typographie : espace insécable (\u00a0) avant « : ; ! ? » et à l'intérieur des guillemets,
pour que la boîte ne coupe jamais la ligne à cet endroit.
"""

PROPS = {
    "well": {
        "verb": "Examiner",
        "text": "Un puits profond, à la margelle polie par les seaux. L'eau qu'on remonte est glacée, même en plein été.",
    },
    "trough": {
        "verb": "Examiner",
        "text": "L'abreuvoir de pierre qui a donné son nom à l'auberge. Un filet d'eau y coule sans fin, et les chevaux du col y boivent.",
    },
    "inn_sign": {
        "verb": "Lire",
        "text": "Une chope mousseuse peinte sur le panneau. Dessous, à demi effacé\u00a0: «\u00a0Auberge de l'Aberu\u00a0».",
    },
    "wash_house": {
        "verb": "Examiner",
        "text": "Le lavoir de Crest-Ogel. L'eau du bassin est froide et sent la cendre du savon\u00a0; la pierre est usée là où l'on frotte.",
    },
    "boat": {
        "verb": "Examiner",
        "text": "Une barque à fond plat, goudronnée de frais. Deux avirons reposent sous les bancs, et l'odeur du poisson ne la quitte plus.",
    },
    "chest": {
        "verb": "Ouvrir",
        "open_verb": "Regarder",
        "name": "Coffre",
        "text": "Une couverture de laine pliée et trois chandelles de suif.",
    },
    "forge": {
        "verb": "Examiner",
        "text": "La forge du maréchal-ferrant. Les braises couvent sous la cendre, et des fers neufs attendent les chevaux qui montent au col.",
    },
    "net_rack": {
        "verb": "Examiner",
        "text": "Des filets de chanvre mis à sécher, lestés de pierres percées. Quelques mailles déchirées attendent d'être reprisées.",
    },
}

# Personnages : le verbe « Parler ». `dialogue` nomme le fichier de `game/dialogues/` (sans
# « .txt ») joué à la place du texte (M2-3) ; `text` reste la réplique de secours.
CHARACTERS = {
    "innkeeper": {
        "verb": "Parler",
        "name": "Aubergiste",
        "dialogue": "aubergiste",
        "text": "Bienvenue à l'Aberu, voyageur\u00a0! Entre te réchauffer, la soupe est sur le feu.",
    },
}
