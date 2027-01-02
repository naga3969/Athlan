"""assetgen.items — version 0.11.0

Icônes d'objets (M3-1, D-045) : 16 × 16, dessinées au pixel près dans des grilles de lettres,
une lettre = une couleur de la palette (légende `LEGEND`). La lumière vient du haut à gauche
(DA § Règles générales) : chaque dessin porte déjà ses tons clairs en haut à gauche et sombres
en bas à droite ; le générateur ajoute seulement le contour sombre, **côté ombre** (bas et
droite), comme pour les volumes du monde.

Le dessin tient dans 15 × 15 : la 16e colonne et la 16e ligne gardent la place du contour.

Sorties : `game/assets/items/<identifiant>.png` (pas de normal map : l'interface n'est pas
éclairée) et la planche `docs/apercu_objets.png` (icônes et noms, sur le fond des panneaux).
Les identifiants sont ceux des fiches `game/objets/*.txt` ; un test vérifie que chaque objet
a son icône.
"""
import os

import numpy as np
from PIL import Image

from core import PAL, REPO, hx, save_png

SIZE = 16

# Une lettre = une couleur. « . » = transparent.
LEGEND = {
    # bois
    "w": "wood_light", "W": "wood_a", "d": "wood_b", "D": "wood_dark",
    "Q": "bark_a", "Z": "bark_b",
    # fer et acier
    "s": "item_steel_light", "S": "item_steel", "i": "item_iron_mid", "I": "iron",
    "k": "outline",
    # pain, fromage, pomme
    "b": "item_bread_light", "B": "item_bread", "r": "item_bread_dark",
    "c": "item_cheese_light", "C": "item_cheese", "h": "item_cheese_rind",
    "a": "item_apple_light", "A": "item_apple", "x": "item_apple_dark",
    # parchemin, cire, flamme, laiton
    "p": "item_parchment_light", "P": "linen", "q": "item_parchment_shade",
    "e": "item_wax_red_light", "E": "item_wax_red",
    "f": "item_flame", "F": "item_flame_core", "8": "lantern_glass",
    "6": "brass", "7": "item_brass_light",
    # truite
    "j": "item_trout_belly", "R": "item_trout_side", "K": "item_trout_back", "J": "item_trout_dark",
    # plantes
    "H": "leaf_5", "g": "leaf_4", "G": "leaf_3", "v": "leaf_2",
    "y": "flower_yellow", "Y": "item_flower_yellow_light", "o": "wool_ochre",
    "u": "flower_blue", "U": "item_gentian_light", "X": "item_gentian_dark",
    # paille et corde, cuir, laine
    "l": "straw_3", "L": "straw_2", "m": "straw_1", "M": "straw_0",
    "t": "leather", "T": "leather_dark",
    "n": "item_wool_red_light", "N": "wool_madder", "z": "item_wool_red_dark",
    # roche et rouille
    "1": "rock_a", "2": "rock_b", "3": "cliff_1", "4": "item_rust", "5": "item_rust_light",
    # plantes cueillies (M4-1)
    "0": "plant_white", "9": "plant_berry", "+": "plant_berry_shine",
    "%": "plant_bell_purple", "&": "plant_bell_purple_light",
    "V": "plant_heather", "@": "plant_heather_light",
    "(": "mushroom_blue", ")": "mushroom_blue_light", "[": "mushroom_stem", "]": "mushroom_gill",
    "{": "mushroom_widow", "}": "mushroom_widow_light",
    "O": "item_root", "=": "item_root_light",
    # aubépine (M4-4)
    "*": "plant_white_shade", "!": "plant_haw", "?": "plant_haw_light",
}

# Dessins *(proposés)*. Une ligne absente ou courte est complétée par du transparent.
ICONS = {
    # --- nourriture
    "pain_seigle": [
        "",
        "",
        "",
        "....bbbbbb",
        "..bbbbbbbbbB",
        ".bbbbprbbprbBB",
        ".bbbprbbprbBrB",
        "bbbprbbprbBrBB",
        "bbprbbprbBrBBr",
        "bBbBBBBBBBBBrr",
        ".BBBBBBBBBBrrr",
        "..rBBBBBBBrrr",
        "...rrrrrrrrr",
    ],
    "fromage": [
        "", "", "",
        "...........cc",
        ".........ccccc",
        ".......cccccccc",
        "....cccccccccc",
        "...cccccccccccc",
        ".ccccccccccccch",
        "CCCCCCCCCCCCCCh",
        "CChCCCCCCChCCCh",
        "ChhCCCCCChhCCCh",
        "CCCCCChCCCCCChh",
        "hhhhhhhhhhhhhh",
    ],
    "pomme": [
        "",
        ".......D",
        ".......D.gg",
        "......D.gGG",
        "...aaaDAAA",
        "..apaaaAAAA",
        ".apaaaaAAAAx",
        ".aaaaaaAAAAx",
        ".aaaaaAAAAAx",
        ".aaaaAAAAAxx",
        "..aaAAAAAAxx",
        "..AAAAAAAxx",
        "...AAxxAxx",
        "....xx.xx",
    ],
    "truite": [
        "", "", "", "",
        ".....KKKKK",
        "...KKKJKKJKK..K",
        ".KKKKKKKKKKKKKK",
        "KkjRRRRRRRRRKK",
        "jjjjjjjjjjjJJK",
        ".jjjjjjjjjJJ.JK",
        "...JJJJJJJ....J",
    ],
    # --- outils
    "faucille": [
        "....ssss",
        "..ssSSSSS",
        ".sSS....SS",
        "sS.......SI",
        "s.........SI",
        "..........SI",
        ".........SSI",
        "........SII",
        ".......kI",
        "......wd",
        ".....wd",
        "....wd",
        "...wd",
        "..wd",
        ".Dd",
    ],
    "hache": [
        "......ssS",
        ".....sSSSi",
        "....sSSSSiI",
        "....sSSSiIIw",
        ".....sSiIIwdI",
        "......iIIwdII",
        "........wd.I",
        ".......wd",
        "......wd",
        ".....wd",
        "....wd",
        "...wd",
        "..wd",
        ".wd",
        "Dd",
    ],
    "couteau": [
        "",
        "............s",
        "...........sS",
        "..........sSI",
        ".........sSI",
        "........sSI",
        ".......sSI",
        "......sSI",
        ".....kkI",
        "....tT",
        "...t7T",
        "..tT",
        ".t7T",
        ".TT",
    ],
    "canne_peche": [
        "..............w",
        ".............wq",
        "............wdq",
        "...........wd.q",
        "..........wd..q",
        ".........wd...q",
        "........wd....q",
        ".......wd.....q",
        "......wd.....eE",
        ".....wd......pP",
        "....bB........",
        "...b6B",
        "..bB",
        ".bB",
        "rr",
    ],
    "lanterne": [
        "......ii",
        ".....i..i",
        ".....i..i",
        "....iiiiii",
        "...IIIIIIII",
        "...I8ff8iiI",
        "...I8fF8iiI",
        "...I8fF8iiI",
        "...I88f8iiI",
        "...I8888iiI",
        "...IIIIIIII",
        "....IIIIII",
    ],
    # --- objets
    "chandelle": [
        "",
        ".......f",
        "......fFf",
        "......fFf",
        ".......k",
        "......pPq",
        "......pPq",
        "......pPq",
        "......pPq",
        "......pPq",
        "......pPq",
        "...77766666..6",
        "..7666666666.6",
        "...666666666666",
    ],
    # --- M3-2 : un sac spécialisé et un vêtement
    "sac_herbes": [
        "",
        "....H..g",
        "...HgH.Hg.H",
        "..HgGgHgGHg",
        ".TtttttttttT",
        ".TttttttttttT",
        ".qTttttttttTq",
        ".pqTTtT67TTqq",
        ".ppppTT6Tpqqq",
        ".pPPPPPPPPPqq",
        ".pPPPPPPPPPqq",
        ".pPPPPPPPPqqq",
        "..qqqqqqqqqq",
    ],
    # --- préparations (M4-5a, M4-12a) : linge d'extrait, pot de pâte, fiole de potion, burette d'huile
    "extrait": [
        "",
        "",
        "",
        "......LL",
        ".....pLLq",
        "....pppPPq",
        "...ppPPPPPq",
        "..ppPgHgPPqq",
        "..pPgHgGGPPq",
        "..pPPgGGvPqq",
        "..PPPPGvPPqq",
        "...PPPPPqqq",
        ".....qqqq",
    ],
    "pate": [
        "",
        "",
        "",
        "",
        ".....gGgG",
        "...gGHGGHGg",
        "..WGHGGGHGGW",
        "..wWWWWWWWWd",
        "..wwWWWWWWdd",
        "...wWWWWWWd",
        "....dddddd",
    ],
    "potion": [
        "",
        "......tt",
        "......TT",
        ".....8888",
        "......88",
        ".....8HH8",
        "....8HgHg8",
        "...8HgHggG8",
        "...8HgggGG8",
        "...8gggGGG8",
        "....8GGGG8",
        ".....8888",
    ],
    "huile": [
        "",
        "",
        "..........77",
        ".........76",
        "....77..76",
        "....66.76",
        "...7777766",
        "..7FFyyy6",
        "..7Fyyoo6",
        "..7yyyoo6",
        "..7yyooo6",
        "...66666",
    ],
    # --- bases de l'alchimie (M4-12a) : graisses, liquides, huiles
    "saindoux": [
        "",
        "",
        "",
        "",
        ".....pppp",
        "...pppppPPP",
        "..3pppPPPPq2",
        "..12PPqqqq23",
        "..1122222233",
        "..1112222223",
        "...12222233",
        "....333333",
    ],
    "graisse_mouton": [
        "",
        "",
        "",
        "",
        ".....YYYY",
        "...YYYlllll",
        "..YYlllllLLL",
        "..YlllllLLLL",
        "..lllllLLLLm",
        "..llLLLLLLmm",
        "..LLLLLmmmm",
        "...mmmmm",
    ],
    "beurre_coco": [
        "",
        "",
        "",
        "...rrrrrrrr",
        "..rpppppppPr",
        ".Qrppp000pPrZ",
        ".Qrpp000ppPrZ",
        ".QQrpppppPrZZ",
        "..QQrrrrrrZZ",
        "..QQQQQQZZZ",
        "...QQQZZZZ",
        ".....ZZZ",
    ],
    "eau": [
        "",
        "......tt",
        "......TT",
        "......88",
        "......88",
        "......88",
        ".....8008",
        "....8U0UU8",
        "...8U0UUUu8",
        "...8UUUUuu8",
        "...8UUuuuu8",
        "....8uuuu8",
        ".....8888",
    ],
    "vin": [
        "",
        "......TT",
        ".....1122",
        "......12",
        "......12.33",
        ".....1122.3",
        "....111222.3",
        "...11nNNz223",
        "...11NNNz223",
        "...11NNzz22",
        "...111222223",
        "....1122223",
        ".....33333",
    ],
    "eau_de_vie": [
        "",
        "......tT",
        "......88",
        "......88",
        "......88",
        ".....8888",
        "....8YYyy8",
        "....8Yyyy8",
        "....8pppP8",
        "....8pPPq8",
        "....8yyyo8",
        "....8yyoo8",
        ".....8888",
    ],
    "huile_lin": [
        "",
        "",
        ".....wWWd",
        ".....wWWd",
        "....888888",
        "...8FFyyyy8",
        "...8Fyyyyo8",
        "...8yyUuyo8",
        "...8yyuXyo8",
        "...8yyyyoo8",
        "...8yyoooo8",
        "....888888",
    ],
    "huile_poix": [
        "",
        "",
        "",
        "...S.....I",
        "...iSSSSSI",
        "..SiIIIIIIk",
        "..SIIiIIIkk",
        "..SiIIIIIIk",
        "..iiIIIIIkk",
        "..iiIIIIIkk",
        "...iIIIIkk",
        "....kkkkk",
    ],
    "huile_noix": [
        "",
        "......tT",
        "......88",
        ".....8888",
        "....8oBBo8",
        "...8BBBBBr8",
        "...8BBBBrr8",
        "...8BBBrr8",
        "...8BBrr8.wWd",
        "....8rr8.wWdWd",
        ".....88..WdWWD",
        "..........dDD",
    ],
    "gants": [
        "",
        "...t.t",
        "..tttttt",
        "..tttttT",
        "..tttttT.t",
        "..tttttTtT",
        "..ttttttT",
        "...tttTT",
        "...TTTTT",
        "...wwwww",
        "...dddddd",
        "",
    ],
    "chaperon": [
        "",
        "......nnn",
        "....nnnnNN",
        "...nnnNNNNz",
        "..nnNDDDDNz",
        "..nNDDDDDDNz",
        "..nNDDDDDDNz",
        "..nNDDDDDNNz",
        ".nnnNDDDNNNzz",
        "nnnnnNNNNNNNzz",
        "nnnnNNNNNNNNNz",
        "nNNNNNNNNNNNzz",
        ".zNNNNNNNNNzz",
        "..zzzzzzzzzz",
    ],
    "couverture": [
        "", "", "",
        "..nnnnnnnnnnn",
        ".nnnnnnnnnnnnN",
        "nNNNNNNNNNNNNN",
        "nllllllllllllN",
        "nnnnnnnnnnnnnN",
        "NNNNNNNNNNNNNz",
        "nllllllllllllz",
        "nnnnnnnnnnnnnz",
        "NNNNNNNNNNNNNz",
        ".zzzzzzzzzzzz",
    ],
    "corde": [
        "", "",
        ".....lllll",
        "...llLLLLLll",
        "..lLLmmmmmLLm",
        ".lLmlllllmLLm",
        "lLmlLMMMLlmLm",
        "lLmlM...MlmLm",
        "lLmlLMMMLlmLm",
        ".lLmlllllmLm",
        ".mLLmmmmmLLm",
        "..mmLLLLLmm.l",
        "....mmmmm..lL",
        "............lm",
    ],
    "fer_a_cheval": [
        "",
        "....sssssS",
        "..sSSiiiiSSI",
        ".sSSi....iiII",
        ".ski......ikI",
        ".sSi......iiI",
        ".SSi......iII",
        ".Ski......ikI",
        ".SSi......iII",
        ".Sii......III",
        ".ii........II",
    ],
    "cle_fer": [
        "", "", "", "",
        ".SSi",
        "S..iI",
        "S..iSSSSSSSSS",
        "i..IiiiiiiiiI",
        ".iII......I.I",
        "..........III",
    ],
    "lettre_cachetee": [
        "", "",
        "Pppppppppppppq",
        "pqpppppppppqPq",
        "ppqpppppppqppq",
        "pppqpppppqpppq",
        "ppppqeeEqppppq",
        "pppppeEEpppppq",
        "ppppppEEppppPq",
        "pppppppppppppq",
        "PPPPPPPPPPPPPq",
        "qqqqqqqqqqqqqq",
    ],
    # --- ingrédients
    "arnica": [
        "",
        "....y..y",
        "..y.yYyY.y",
        "...yYooYy",
        ".yyYooooYyy",
        "...yYooYy",
        "..y.yYyy.y",
        "....y.G.y",
        "......G",
        "..gg..G",
        ".gGGg.G..gg",
        "..ggGgG.gGGg",
        "....gGGgGg",
        "......G",
    ],
    "gentiane": [
        "",
        ".U.U.U",
        ".UuUuU",
        ".UuuuU...U.U.U",
        "..uuuu...UuUuU",
        "..uuuX...UuuuU",
        "...uX.....uuuu",
        "...G......uuuX",
        "...G.......uX",
        "..gG.......G",
        ".gGG..gg..gG",
        "..gGgGGggGGg",
        "....gGGGGg",
    ],
    "millepertuis": [
        "",
        "...y.....y",
        "..yYy...yYy",
        "...y.y.y.y",
        ".....yYy",
        ".y...Gy..y",
        "yYy..G..yYy",
        ".y.G.G.G.y",
        "...G.G.G",
        "....GGG",
        "..g..G..g",
        ".gGg.G.gGg",
        "..gGgGgGg",
        ".....G",
    ],
    # --- parties cueillies (M4-1)
    "muguet_fleur": [
        "",
        "......GG",
        ".....G..G",
        "....G....G",
        "...G.....0",
        "..0......00",
        ".00...0..0]",
        ".0]..00",
        ".....0]..0",
        "........00",
        "........0]",
        "",
        "",
        "",
    ],
    "muguet_feuille": [
        "",
        "........gH",
        ".......gHG",
        "......gHGG",
        ".....gHGGv",
        "....gHGGv",
        "...gHGGv..gH",
        "..gHGGv..gHG",
        "..gGGv..gHGv",
        ".gGGv..gHGv",
        ".gGv..gHGv",
        ".Gv..gGGv",
        "..G.gGv",
        "...GGv",
        "...G",
    ],
    "forelle": [
        "",
        "",
        "",
        ".....))((",
        "...))((((((",
        "..)(((((((((",
        "..((((((((((",
        "..]]]]]]]]]]",
        ".......[[",
        ".......[[",
        ".......[[",
        "......[[[",
        "......[[[[",
        "",
    ],
    "bruyere": [
        "",
        "..@V....@V",
        "..VV.@V.VV",
        "...V.VV..V..@V",
        "..v.V.V.v...VV",
        "...v.v.v...v",
        "....vvv...v",
        ".....Gv..v",
        ".....G.vv",
        "....G.G",
        "...G..G",
        "..G...G",
        "......G",
    ],
    "belladone_fleur": [
        "",
        "....G",
        "....G...G",
        "...&&...G",
        "..&%%%.&&",
        "..%%%%&%%%",
        "..%%%%%%%%",
        "...%.%%%%%",
        "......%.%",
        "",
        "",
        "",
    ],
    "belladone_fruit": [
        "",
        "......G",
        ".....GG",
        "....G..G",
        "...G....G",
        "..99....99",
        ".9+99..9+99",
        ".9999..9999",
        "..99..G.99",
        "......G",
        ".....99",
        "....9+99",
        "....9999",
        ".....99",
    ],
    "belladone_racine": [
        "",
        "....gG",
        "....GG",
        "....==",
        "....=OO",
        "....=OO",
        "...=OOO",
        "...OOOd",
        "..O.OOd",
        ".O..OOd.O",
        "....OOdO",
        "....Od",
        "...O.d",
        "......d",
    ],
    "aubepine_fleur": [
        "",
        "...00",
        "..00*.00",
        "..0*.00*",
        "...G.0*..00",
        "...G..G.00*",
        "..00G.G..*",
        ".00*.GG.G",
        ".0*...GG",
        ".......G",
        "......G",
        ".....G",
        "....G",
    ],
    "aubepine_feuille": [
        "",
        "......gH",
        "....gHgGGg",
        "...gHGGGGv.",
        "..gHGgGGGv",
        "...GGGGGv",
        "..gHGG.Gv",
        "...GGv.v",
        "......v",
        ".....v",
        "....v",
        "",
    ],
    "airelle_baie": [
        "",
        "",
        ".....gG",
        "....gGGv",
        "......G",
        ".?!..G.?!",
        "?!!!.G?!!!",
        "!!!!G.!!!!",
        ".!!.?!..!!",
        "...?!!!",
        "...!!!!",
        "....!!",
    ],
    "aubepine_fruit": [
        "",
        ".....G",
        "....G.G",
        "...G...G",
        "..G.....G",
        ".??.....??",
        "?!!!...?!!!",
        "?!!!...?!!!",
        ".!!..G..!!",
        "....G",
        "...??",
        "..?!!!",
        "..?!!!",
        "...!!",
    ],
    "pied_de_veuf": [
        "",
        "....}}{{",
        "...}}{{{{",
        "..}{{{{{{{",
        "..{{{{{{{{",
        "..]]]]]]]]",
        ".....[[",
        ".....[[",
        ".....[[",
        ".....[[",
        ".....[[",
        "....[[[[",
        "",
        "",
    ],
    # --- trousse d'alchimiste (M4-5b) : mortier de pierre, pilon, fiole
    "trousse": [
        "........wd",
        ".......wd",
        "......wd....t",
        ".....wd.....T",
        "....wd.....888",
        ".11wd1111...8",
        "1222222221.8U8",
        "1233333321.8u8",
        ".12333321..8u8",
        ".12222221..8u8",
        "..122221...888",
        "..111111",
    ],
    "houlette": [
        "..........ss",
        ".........sSSS",
        "........sSSSI",
        ".......sSSSI",
        "........SSI",
        ".......kI",
        "......wd",
        ".....wd",
        "....wd",
        "...wd",
        "..wd",
        ".wd",
        "Dd",
    ],
    # --- matières
    "buche": [
        "",
        "",
        "",
        "",
        "..wwwdddddddd",
        ".wWWWwQQQQQQQQd",
        "wWdddWwQZZZQQZZ",
        "wWdWdWwQQQQZZZQ",
        "wWdddWwZZQQQQZZ",
        ".wWWWwQQQZZZQQZ",
        "..wwwZZZZZZZZZ",
    ],
    "cuir": [
        "",
        ".....ttt",
        ".tt..tBBt..tT",
        "..tttBBBBttTT",
        "...tBBBBBBBT",
        "...tBBBBBBBT",
        "...tBBBBBBrT",
        "...tBBBBBBrT",
        "...tBBBBBrrT",
        "..ttBBBBrrrTT",
        ".tT.tTrrrTT.TT",
        "....TTTTT",
        ".....TT",
    ],
    "laine": [
        "",
        "",
        "....pppppP",
        "..ppqqqqqPPP",
        ".ppppppppqPPq",
        ".pqqqqpppPqPq",
        "pppppqqPPPqPq",
        "pqqpppPqPPqPq",
        "ppPqPPPqPqPPq",
        "pPPqPPqPPqPqq",
        ".PPqPqPPqPqq",
        ".qPPqPPqPqqq",
        "..qqPPqPqq",
        "....qqqq....q",
        ".............q",
    ],
    # --- pêche (M4-6a)
    "vairon": [
        "", "", "", "", "", "",
        ".....KKK",
        "...KKJKJKK.K",
        "..KkjjRjRjKK",
        "...jjjjjjJ.J",
        ".....JJJ",
    ],
    "perche": [
        "", "",
        "......K.K",
        ".....KJKJK",
        "....KKKKKKK",
        "...gKGgKGgKG..K",
        "..ggKGggKGgKgKK",
        ".gkgKGggKGgKgK",
        "jjjjKjjjKjjJjKK",
        ".jjjjjjjjjJJ.eE",
        "..jjjjjjjJJ...E",
        "....eE..eE",
        ".....E...E",
    ],
    "gardon": [
        "", "", "",
        "......eE",
        "....sSSSSS",
        "..sssSSSSSSS..E",
        ".sssssSSSSSSSeE",
        "sksjjjsjsjsjSe",
        "ejjjjjjjjjjjSeE",
        ".jjjjjjjjjjS..E",
        "..jjjjjjjSS",
        "....eE..eE",
    ],
    "ver": [
        "", "", "",
        "........nn",
        ".......nNNn",
        ".......nz.NN",
        "..nn..nN...Nz",
        ".nNNn.nN...Nz",
        ".Nz.nnNz...nz",
        "nN...NNz...N",
        "nz..........",
        "Nz",
        ".z",
    ],
    # --- pêche, suite (M4-6b)
    "lotte": [
        "",
        "",
        "",
        "",
        "...dddd.dddd",
        ".dWWdDWddDddDd",
        "dskWdddWdDddddD",
        "WWWddDdddddDddD",
        "jjjWddddDdddDD",
        ".jjjjjjdddDDD",
        "..O..d.jjjD",
        "......d",
    ],
    "mie": [
        "", "", "", "",
        ".....bbb",
        "....bpbbB",
        "....bbbbBr",
        ".bbb.bBBr",
        "bpbbB.rr.bbb",
        "bbbBBr..bpbbB",
        "bbBBBr..bbbBBr",
        ".BBrr...bBBBBr",
        "..rr.....BBrr",
    ],
    "sauterelle": [
        "", "", "",
        "D.........gv",
        ".D.......gGGv",
        "..D.....gG.Gv",
        "...D.HHgGG..Gv",
        "..HHHHHGGGGGGv",
        ".HkHHHGGGGGGGGv",
        ".HHHGGGGGGvv.Gv",
        "..HGv.Gv.....Gv",
        "..G.v.G.v....G",
        ".G..v.G..v...GG",
    ],
    "crin": [
        "",
        "",
        "..QQQ....QQQ",
        ".QtTtQ..QtTtQ",
        "QtZ.QtZQtZ.QtZ",
        "Qt...tEEt...tZ",
        "Tt...ZeEZ...tZ",
        "Qt...tEEt...tZ",
        "QtZ.QtZQtZ.QtZ",
        ".QtTtZ..QtTtZ",
        "..QZZ....QZZ.t",
        "............Qt",
    ],
    "minerai_fer": [
        "", "", "",
        ".....1111",
        "...11111111",
        "..1141111222",
        ".114551112222",
        ".1115411224222",
        "11111145222222",
        "1122211542232",
        ".22222222333",
        "..3333333",
    ],
}




def icon(rows):
    """Grille de lettres -> RGBA 16 × 16, avec le contour sombre côté ombre (bas et droite)."""
    if len(rows) > SIZE - 1:
        raise ValueError("icône trop haute (15 lignes au plus)")
    rgb = np.zeros((SIZE, SIZE, 3))
    a = np.zeros((SIZE, SIZE))
    for y, row in enumerate(rows):
        if len(row) > SIZE - 1:
            raise ValueError(f"ligne {y} trop large (15 au plus) : {row!r}")
        for x, ch in enumerate(row):
            if ch == ".":
                continue
            rgb[y, x] = hx(LEGEND[ch])
            a[y, x] = 1.0
    solid = a > 0
    # Contour : pixels vides dont le voisin de gauche ou du dessus est plein.
    left = np.zeros_like(solid)
    left[:, 1:] = solid[:, :-1]
    up = np.zeros_like(solid)
    up[1:, :] = solid[:-1, :]
    ring = (left | up) & ~solid
    rgb[ring] = hx("outline")
    a[ring] = 1.0
    return np.dstack([np.clip(np.round(rgb), 0, 255), np.round(a * 255)]).astype(np.uint8)


def build():
    out = {}
    for name, rows in ICONS.items():
        save_png(f"items/{name}.png", icon(rows))
        out[name] = f"res://assets/items/{name}.png"
    preview(os.environ.get("ASSETGEN_ITEMS_SHEET") or os.path.join(REPO, "docs", "apercu_objets.png"))
    return out


def _names():
    """Noms des objets lus dans game/objets/*.txt (ligne « nom : … » après « == id »)."""
    names = {}
    folder = os.path.join(REPO, "game", "objets")
    if not os.path.isdir(folder):
        return names
    for f in sorted(os.listdir(folder)):
        if not f.endswith(".txt"):
            continue
        current = None
        with open(os.path.join(folder, f), encoding="utf-8") as fh:
            for line in fh:
                line = line.strip()
                if line.startswith("=="):
                    current = line[2:].strip()
                elif current and line.split(":")[0].strip() == "nom" and ":" in line:
                    names[current] = line.split(":", 1)[1].strip()
    return names


def preview(path, scale=3):
    """Planche de relecture : chaque icône sur le fond des panneaux, son nom dessous (police du jeu)."""
    import ui  # import tardif : ui importe core, comme nous
    gl = ui.glyphs()
    names = _names()
    cols, cw, ch = 4, 84, 34
    rows_n = (len(ICONS) + cols - 1) // cols
    w, h = cols * cw + 8, rows_n * ch + 8
    bg = hx("wood_dark")
    img = np.zeros((h, w, 4), dtype=np.uint8)
    img[..., :3] = bg
    img[..., 3] = 255
    text = hx("linen")
    for i, name in enumerate(ICONS):
        ox, oy = 4 + (i % cols) * cw, 4 + (i // cols) * ch
        ic = icon(ICONS[name]).astype(np.float64)
        x0 = ox + (cw - SIZE) // 2
        al = ic[..., 3:] / 255.0
        region = img[oy:oy + SIZE, x0:x0 + SIZE, :3].astype(np.float64)
        img[oy:oy + SIZE, x0:x0 + SIZE, :3] = np.round(region * (1 - al) + ic[..., :3] * al).astype(np.uint8)
        label = names.get(name, name)
        tw = sum(gl[c].shape[1] + ui.SPACING for c in label if c in gl)
        tx, ty = ox + max(0, (cw - tw) // 2), oy + SIZE + 3
        for c in label:
            g = gl.get(c)
            if g is None:
                continue
            gh, gw = g.shape
            for yy in range(gh):
                for xx in range(gw):
                    if g[yy, xx] and 0 <= tx + xx < w and ty + yy < h:
                        img[ty + yy, tx + xx, :3] = text
            tx += gw + ui.SPACING
    big = Image.fromarray(img).resize((w * scale, h * scale), Image.NEAREST)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    big.save(path, optimize=True)
    return path
