"""assetgen.interactions — version 0.10.0

Ce qu'on peut faire avec un objet ou un personnage (M2-2, MECANIQUES § Interagir) :
un verbe court (affiché dans l'invite « E Verbe ») et le texte montré dans la boîte.
Un objet absent de cette table n'est pas interactif. Ajouter une ligne ici suffit à rendre
un nouvel objet interactif, sans toucher au code du jeu (le manifeste porte l'entrée).

Textes *(proposés)* : écrits par Claude, à corriger librement par Antoine (une ligne chacun).
Objet qui s'ouvre (coffre, M2-4) : `verb` sert tant qu'il est fermé, `open_verb` une fois ouvert ;
`text` dit ce qu'il contient (une carte peut le remplacer coffre par coffre, section [contenus]).
`fill` et `fill_to` (M4-12a) : un point d'eau, d'où l'on repart avec tant d'exemplaires de cet objet.
`name` (facultatif) s'affiche en tête de la boîte, en couleur d'accent.
Typographie : espace insécable (\u00a0) avant « : ; ! ? » et à l'intérieur des guillemets,
pour que la boîte ne coupe jamais la ligne à cet endroit.
"""

PROPS = {
    "well": {
        "verb": "Puiser",
        "text": "Un puits profond, à la margelle polie par les seaux. L'eau qu'on remonte est glacée, même en plein été.",
        "fill": "eau",
        "fill_to": 6,
    },
    "trough": {
        "verb": "Puiser",
        "text": "L'abreuvoir de pierre qui a donné son nom à l'auberge. Un filet d'eau y coule sans fin, et les chevaux du col y boivent.",
        "fill": "eau",
        "fill_to": 6,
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
        "open_verb": "Fouiller",
        "name": "Coffre",
        # M3-3 : le contenu est une liste d'objets (section [contenus] de la carte) ; ce texte
        # est ce que dit la fenêtre du coffre quand il est vide.
        "text": "Rien qu'un fond de paille et une odeur de vieux bois.",
    },
    "forge": {
        "verb": "Examiner",
        "text": "La forge du maréchal-ferrant. Les braises couvent sous la cendre, et des fers neufs attendent les chevaux qui montent au col.",
    },
    "net_rack": {
        "verb": "Examiner",
        "text": "Des filets de chanvre mis à sécher, lestés de pierres percées. Quelques mailles déchirées attendent d'être reprisées.",
    },
    # intérieur de l'auberge (M2-6)
    "hearth": {
        "verb": "Examiner",
        "text": "Une bonne flambée de mélèze. Les voyageurs du col s'y sèchent les bottes, et l'aubergiste ne la laisse jamais mourir.",
    },
    "kitchen_hearth": {
        "verb": "Examiner",
        "text": "La grande cheminée de la cuisine. Le chaudron mijote sur la crémaillère, et la gueule du four à pain garde la chaleur jusqu'au matin.",
    },
    "alchemy_table": {
        "verb": "Travailler",
        "name": "Table d'alchimiste",
        "alchemy": True,
        "text": "La table d'alchimiste que l'aubergiste me prête, au fond de sa cuisine.",
    },
    "counter": {
        "verb": "Examiner",
        "text": "Le comptoir de l'Aberu, poli par les coudes. Un petit tonneau de bière brune y est couché, robinet de laiton en avant.",
    },
    "stairs": {
        "verb": "Examiner",
        "text": "L'escalier monte aux chambres. Les marches craquent au moindre pas\u00a0: personne ne monte sans que l'aubergiste le sache.",
    },
    "dresser": {
        "verb": "Examiner",
        "text": "Le vaisselier\u00a0: des écuelles de bois et de grès, deux pichets et quelques bouteilles d'eau-de-vie de gentiane.",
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
    # Habitants (M2-8) : rôles et répliques *(proposés)*, Q14.
    "maid": {"verb": "Parler", "name": "Servante", "dialogue": "servante",
             "text": "Pardon, je file\u00a0: la marmite n'attend pas."},
    "stableboy": {"verb": "Parler", "name": "Palefrenier", "dialogue": "palefrenier",
                  "text": "Ton cheval\u00a0? Je m'en occupe, si tu en as un."},
    "washerwoman": {"verb": "Parler", "name": "Lavandière", "dialogue": "lavandiere",
                    "text": "L'eau est glacée ce matin, mais elle lave mieux que n'importe quel savon."},
    "gardener": {"verb": "Parler", "name": "Jardinier", "dialogue": "jardinier",
                 "text": "Attention où tu mets les pieds, les poireaux sont jeunes."},
    "elder": {"verb": "Parler", "name": "Doyen", "dialogue": "doyen",
              "text": "Assieds-toi un moment, si tu as le temps d'écouter un vieux."},
    "smith": {"verb": "Parler", "name": "Forgeron", "dialogue": "forgeron",
              "text": "Un fer à reprendre\u00a0? Laisse-le sur l'enclume."},
}
