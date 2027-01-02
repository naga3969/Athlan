"""assetgen.ui — version 0.6.0

Interface (M2-2, DA § Interface) : police pixel, planche de fond et touche.

- Police : glyphes dessinés ici à la main (majuscules de 7 px, minuscules de 5 px,
  jambages de 2 px, accents français complets), assemblés en une planche PNG et un fichier
  BMFont texte (`.fnt`) que Godot importe tel quel. Les lettres sont blanches : le jeu les
  colore (texte clair, nom en couleur d'accent) et leur ajoute un pixel d'ombre dessous.
- Planche : fond de bois sombre en neuf morceaux (NinePatchRect), bord d'un pixel plus clair,
  coins coupés, pour l'invite et la boîte de texte.
- Touche : petit cartouche clair pour la lettre de la touche (« E »).
- Mini-carte (M3-7) : les couleurs d'encre de la carte dessinée (terrains, bâtiments, arbres,
  portes, héros, repère), prises dans la palette, sourdes pour se lire sur la planche sombre.

Hauteur d'une ligne : 2 rangs pour les accents des majuscules + 7 de majuscule + 2 de jambage
= 11 px, plus 1 px d'interligne ; la ligne de base est à 9 px du haut.
"""
import numpy as np

from core import hx, save_png

ASCENT_EXTRA = 2   # rangs au-dessus des majuscules (accents de À, É…)
CAP = 7
DESC = 2
GLYPH_H = ASCENT_EXTRA + CAP + DESC   # 11
LINE_H = GLYPH_H + 1
BASE = ASCENT_EXTRA + CAP             # 9
SPACING = 1                           # pixel vide après chaque lettre
FONT_SIZE = GLYPH_H

# Glyphes sur 7 rangs (majuscules, chiffres) ou 9 rangs (minuscules avec jambage).
# Le rang 0 est le haut d'une majuscule, le rang 6 repose sur la ligne de base.
G = {
    "A": [".###.", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "B": ["####.", "#...#", "#...#", "####.", "#...#", "#...#", "####."],
    "C": [".###.", "#...#", "#....", "#....", "#....", "#...#", ".###."],
    "D": ["####.", "#...#", "#...#", "#...#", "#...#", "#...#", "####."],
    "E": ["####", "#...", "#...", "###.", "#...", "#...", "####"],
    "F": ["####", "#...", "#...", "###.", "#...", "#...", "#..."],
    "G": [".###.", "#...#", "#....", "#.###", "#...#", "#...#", ".###."],
    "H": ["#...#", "#...#", "#...#", "#####", "#...#", "#...#", "#...#"],
    "I": ["###", ".#.", ".#.", ".#.", ".#.", ".#.", "###"],
    "J": ["...#", "...#", "...#", "...#", "#..#", "#..#", ".##."],
    "K": ["#...#", "#..#.", "#.#..", "##...", "#.#..", "#..#.", "#...#"],
    "L": ["#...", "#...", "#...", "#...", "#...", "#...", "####"],
    "M": ["#...#", "##.##", "#.#.#", "#.#.#", "#...#", "#...#", "#...#"],
    "N": ["#...#", "##..#", "#.#.#", "#..##", "#...#", "#...#", "#...#"],
    "O": [".###.", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "P": ["####.", "#...#", "#...#", "####.", "#....", "#....", "#...."],
    "Q": [".###.", "#...#", "#...#", "#...#", "#.#.#", "#..#.", ".##.#"],
    "R": ["####.", "#...#", "#...#", "####.", "#.#..", "#..#.", "#...#"],
    "S": [".###.", "#...#", "#....", ".###.", "....#", "#...#", ".###."],
    "T": ["#####", "..#..", "..#..", "..#..", "..#..", "..#..", "..#.."],
    "U": ["#...#", "#...#", "#...#", "#...#", "#...#", "#...#", ".###."],
    "V": ["#...#", "#...#", "#...#", "#...#", ".#.#.", ".#.#.", "..#.."],
    "W": ["#...#", "#...#", "#...#", "#.#.#", "#.#.#", "##.##", "#...#"],
    "X": ["#...#", "#...#", ".#.#.", "..#..", ".#.#.", "#...#", "#...#"],
    "Y": ["#...#", "#...#", ".#.#.", "..#..", "..#..", "..#..", "..#.."],
    "Z": ["#####", "....#", "...#.", "..#..", ".#...", "#....", "#####"],
    "Œ": [".#####", "#..#..", "#..#..", "#..###", "#..#..", "#..#..", ".#####"],
    "a": ["....", "....", ".##.", "...#", ".###", "#..#", ".###"],
    "b": ["#...", "#...", "###.", "#..#", "#..#", "#..#", "###."],
    "c": ["...", "...", ".##", "#..", "#..", "#..", ".##"],
    "d": ["...#", "...#", ".###", "#..#", "#..#", "#..#", ".###"],
    "e": ["....", "....", ".##.", "#..#", "####", "#...", ".###"],
    "f": [".##", "#..", "###", "#..", "#..", "#..", "#.."],
    "g": ["....", "....", ".###", "#..#", "#..#", "#..#", ".###", "...#", ".##."],
    "h": ["#...", "#...", "###.", "#..#", "#..#", "#..#", "#..#"],
    "i": ["#", ".", "#", "#", "#", "#", "#"],
    "ı": [".", ".", "#", "#", "#", "#", "#"],   # i sans point (sert à î et ï)
    "j": [".#", "..", ".#", ".#", ".#", ".#", ".#", ".#", "#."],
    "k": ["#...", "#...", "#..#", "#.#.", "##..", "#.#.", "#..#"],
    "l": ["#.", "#.", "#.", "#.", "#.", "#.", ".#"],
    "m": [".....", ".....", "##.#.", "#.#.#", "#.#.#", "#.#.#", "#.#.#"],
    "n": ["....", "....", "###.", "#..#", "#..#", "#..#", "#..#"],
    "o": ["....", "....", ".##.", "#..#", "#..#", "#..#", ".##."],
    "p": ["....", "....", "###.", "#..#", "#..#", "#..#", "###.", "#...", "#..."],
    "q": ["....", "....", ".###", "#..#", "#..#", "#..#", ".###", "...#", "...#"],
    "r": ["...", "...", "#.#", "##.", "#..", "#..", "#.."],
    "s": ["....", "....", ".###", "#...", ".##.", "...#", "###."],
    "t": [".#.", ".#.", "###", ".#.", ".#.", ".#.", "..#"],
    "u": ["....", "....", "#..#", "#..#", "#..#", "#..#", ".###"],
    "v": [".....", ".....", "#...#", "#...#", ".#.#.", ".#.#.", "..#.."],
    "w": [".....", ".....", "#...#", "#...#", "#.#.#", "#.#.#", ".#.#."],
    "x": [".....", ".....", "#...#", ".#.#.", "..#..", ".#.#.", "#...#"],
    "y": ["....", "....", "#..#", "#..#", "#..#", "#..#", ".###", "...#", ".##."],
    "z": ["....", "....", "####", "...#", ".##.", "#...", "####"],
    "œ": [".......", ".......", ".##.##.", "#..#..#", "#..####", "#..#...", ".##.###"],
    "0": [".##.", "#..#", "#..#", "#..#", "#..#", "#..#", ".##."],
    "1": [".#.", "##.", ".#.", ".#.", ".#.", ".#.", "###"],
    "2": [".##.", "#..#", "...#", "..#.", ".#..", "#...", "####"],
    "3": ["###.", "...#", "...#", ".##.", "...#", "...#", "###."],
    "4": ["#..#", "#..#", "#..#", "####", "...#", "...#", "...#"],
    "5": ["####", "#...", "#...", "###.", "...#", "...#", "###."],
    "6": [".##.", "#...", "#...", "###.", "#..#", "#..#", ".##."],
    "7": ["####", "...#", "...#", "..#.", ".#..", ".#..", ".#.."],
    "8": [".##.", "#..#", "#..#", ".##.", "#..#", "#..#", ".##."],
    "9": [".##.", "#..#", "#..#", ".###", "...#", "...#", ".##."],
    ".": [".", ".", ".", ".", ".", ".", "#"],
    ",": ["..", "..", "..", "..", "..", "..", ".#", ".#", "#."],
    ";": ["..", "..", "..", ".#", "..", "..", ".#", ".#", "#."],
    ":": [".", ".", ".", "#", ".", ".", "#"],
    "!": ["#", "#", "#", "#", "#", ".", "#"],
    "?": [".##.", "#..#", "...#", "..#.", ".#..", "....", ".#.."],
    "'": ["#", "#"],
    "\"": ["#.#", "#.#"],
    "-": ["...", "...", "...", "...", "###"],
    "–": ["....", "....", "....", "....", "####"],
    "—": ["......", "......", "......", "......", "######"],
    "(": [".#", "#.", "#.", "#.", "#.", "#.", ".#"],
    ")": ["#.", ".#", ".#", ".#", ".#", ".#", "#."],
    "«": ["....", "....", "....", ".#.#", "#.#.", ".#.#"],
    "»": ["....", "....", "....", "#.#.", ".#.#", "#.#."],
    "/": ["..#", "..#", ".#.", ".#.", ".#.", "#..", "#.."],
    "+": ["...", "...", "...", ".#.", "###", ".#."],
    "=": ["...", "...", "...", "###", "...", "###"],
    "*": ["...", "#.#", ".#.", "#.#"],
    "_": ["....", "....", "....", "....", "....", "....", "....", "####"],
    "…": [".....", ".....", ".....", ".....", ".....", ".....", "#.#.#"],
    "×": ["...", "...", "#.#", ".#.", "#.#"],  # M3-2 : « × 3 » dans l'inventaire
    "Ȼ": [".###.#", "#...#.", "#..#..", "#.#...", "##....", "#...#.", ".###.."],  # M4-5a : concentration
    "·": [".", ".", ".", "#"],  # M4-5a : séparateur des composants
}
G["’"] = G["'"]
SPACES = {" ": 3, " ": 3, " ": 2}

# Accents : motif et rang du haut (rang -2 = au-dessus des majuscules, -1 = au-dessus des minuscules).
ACCENTS = {
    "aigu": [".#", "#."],
    "grave": ["#.", ".#"],
    "circ": [".#.", "#.#"],
    "trema": ["#.#"],
    "cedille": [".#", "#."],
}
COMPOSED = {
    "à": ("a", "grave"), "â": ("a", "circ"), "ä": ("a", "trema"),
    "é": ("e", "aigu"), "è": ("e", "grave"), "ê": ("e", "circ"), "ë": ("e", "trema"),
    "î": ("ı", "circ"), "ï": ("ı", "trema"),
    "ô": ("o", "circ"), "ö": ("o", "trema"),
    "ù": ("u", "grave"), "û": ("u", "circ"), "ü": ("u", "trema"), "ÿ": ("y", "trema"),
    "ç": ("c", "cedille"),
    "À": ("A", "grave"), "Â": ("A", "circ"), "É": ("E", "aigu"), "È": ("E", "grave"),
    "Ê": ("E", "circ"), "Ë": ("E", "trema"), "Î": ("I", "circ"), "Ï": ("I", "trema"),
    "Ô": ("O", "circ"), "Ù": ("U", "grave"), "Û": ("U", "circ"), "Ü": ("U", "trema"),
    "Ç": ("C", "cedille"),
}


def _bitmap(rows):
    """Motif -> tableau booléen GLYPH_H × largeur (rang 0 du motif = haut des majuscules)."""
    w = max(len(r) for r in rows) if rows else 0
    out = np.zeros((GLYPH_H, w), dtype=bool)
    for j, r in enumerate(rows):
        for i, ch in enumerate(r):
            if ch == "#":
                out[ASCENT_EXTRA + j, i] = True
    return out


def _compose(base_ch, accent):
    base = _bitmap(G[base_ch])
    pat = ACCENTS[accent]
    if accent == "trema" and base.shape[1] >= 4:  # points écartés sur une lettre large
        pat = ["#" + "." * (base.shape[1] - 2) + "#"]
    aw = len(pat[0])
    w = max(base.shape[1], aw)
    out = np.zeros((GLYPH_H, w), dtype=bool)
    bx = (w - base.shape[1]) // 2
    out[:, bx:bx + base.shape[1]] = base
    ax = (w - aw + 1) // 2
    if accent == "cedille":
        top = BASE  # sous la ligne de base
        ax = bx + max(base.shape[1] // 2 - 1, 0)
    elif base_ch.isupper():
        top = ASCENT_EXTRA - len(pat)
    else:
        top = ASCENT_EXTRA + 1 - len(pat)  # rangs 0-1 au-dessus de la minuscule (rang 2 du motif)
        if accent == "trema":
            top = ASCENT_EXTRA
    for j, r in enumerate(pat):
        for i, ch in enumerate(r):
            if ch == "#":
                out[top + j, ax + i] = True
    return out


def glyphs():
    """Tous les glyphes : caractère -> tableau booléen (None pour une espace, avec sa chasse)."""
    out = {}
    for ch, rows in G.items():
        if ch != "ı":
            out[ch] = _bitmap(rows)
    for ch, (b, a) in COMPOSED.items():
        out[ch] = _compose(b, a)
    for ch, adv in SPACES.items():
        out[ch] = np.zeros((GLYPH_H, adv - SPACING), dtype=bool)
    return out


def text_width(text):
    gl = glyphs()
    return sum(gl[c].shape[1] + SPACING for c in text if c in gl)


def build_font():
    gl = glyphs()
    chars = sorted(gl, key=ord)
    cols = 16
    cell_w = max(g.shape[1] for g in gl.values()) + 1
    cell_h = GLYPH_H + 1
    rows = (len(chars) + cols - 1) // cols
    W, H = cols * cell_w, rows * cell_h
    img = np.zeros((H, W, 4), dtype=np.uint8)
    lines = []
    for k, ch in enumerate(chars):
        g = gl[ch]
        x0, y0 = (k % cols) * cell_w, (k // cols) * cell_h
        h, w = g.shape
        img[y0:y0 + h, x0:x0 + w][g] = (255, 255, 255, 255)
        lines.append(f"char id={ord(ch)} x={x0} y={y0} width={w} height={h} xoffset=0 yoffset=0 "
                     f"xadvance={w + SPACING} page=0 chnl=15")
    save_png("ui/pixel_font.png", img)
    head = [
        f'info face="Athlan pixel" size={FONT_SIZE} bold=0 italic=0 charset="" unicode=1 stretchH=100 '
        f'smooth=0 aa=1 padding=0,0,0,0 spacing=1,1 outline=0',
        f"common lineHeight={LINE_H} base={BASE} scaleW={W} scaleH={H} pages=1 packed=0 "
        f"alphaChnl=0 redChnl=0 greenChnl=0 blueChnl=0",
        'page id=0 file="pixel_font.png"',
        f"chars count={len(chars)}",
    ]
    from core import OUT
    import os
    with open(os.path.join(OUT, "ui", "pixel_font.fnt"), "w", encoding="utf-8") as f:
        f.write("\n".join(head + lines) + "\n")
    return len(chars)


def build_panel():
    """Planche de bois sombre 24 × 24 en neuf morceaux (marges de 4 px) : fil du bois horizontal,
    bord clair d'un pixel, coins coupés, liseré sombre à l'intérieur du bord."""
    n = 24
    y, x = np.mgrid[0:n, 0:n]
    base = hx("wood_dark")
    grain = hx("timber_1")
    rgb = np.broadcast_to(base, (n, n, 3)).copy()
    # fil du bois : deux veines plus sombres, raccordables (période 8 sur x pour le centre étiré en mosaïque)
    vein = ((y % 6 == 2) & ((x % 8) != 5)) | ((y % 6 == 5) & ((x % 8) == 1))
    rgb[vein] = grain
    border = (x == 0) | (y == 0) | (x == n - 1) | (y == n - 1)
    inner = (x == 1) | (y == 1) | (x == n - 2) | (y == n - 2)
    rgb[inner & ~border] = hx("timber_0")
    rgb[border] = hx("wood_light")
    rgb[(y == 0) | (x == 0)] = hx("timber_4")  # bord éclairé en haut à gauche
    a = np.full((n, n), 255, dtype=np.uint8)
    for cx, cy in ((0, 0), (n - 1, 0), (0, n - 1), (n - 1, n - 1)):
        a[cy, cx] = 0
    # pixel d'angle intérieur pour garder le bord continu après la coupe
    for cx, cy in ((1, 1), (n - 2, 1), (1, n - 2), (n - 2, n - 2)):
        rgb[cy, cx] = hx("wood_light")
    img = np.dstack([np.clip(rgb, 0, 255).astype(np.uint8), a])
    save_png("ui/panel.png", img)
    return {"texture": "res://assets/ui/panel.png", "margin": 4}


def build_key():
    """Cartouche de touche 8 × 11 : face claire de parchemin (6 × 8, une lettre de 4 × 7 y tient
    avec un pixel de marge), flanc sombre en bas."""
    w, h = 8, 11
    y, x = np.mgrid[0:h, 0:w]
    rgb = np.broadcast_to(hx("plaster_a"), (h, w, 3)).copy()
    rgb[y >= h - 2] = hx("plaster_stain")
    rgb[(x == 0) | (x == w - 1) | (y == 0) | (y == h - 1)] = hx("timber_1")
    a = np.full((h, w), 255, dtype=np.uint8)
    for cx, cy in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        a[cy, cx] = 0
    save_png("ui/key.png", np.dstack([np.clip(rgb, 0, 255).astype(np.uint8), a]))
    return {"texture": "res://assets/ui/key.png", "size": [w, h]}


def _hex(name):
    v = hx(name).astype(int)
    return "#%02x%02x%02x" % tuple(v)


def build():
    n = build_font()
    return {
        "font": "res://assets/ui/pixel_font.fnt",
        "font_size": FONT_SIZE,
        "line_height": LINE_H,
        "glyphs": n,
        "panel": build_panel(),
        "key": build_key(),
        "colors": {
            "text": _hex("linen"),
            "accent": _hex("lantern_glass"),
            "shadow": _hex("timber_0"),
            "key_text": _hex("timber_0"),
            "dim": _hex("plaster_b"),
            "danger": _hex("ui_danger"),
            "good": _hex("leaf_5"),  # la ligne est souple (pêche, M4-6b)
        },
        "minimap": build_minimap_colors(),
    }


def build_minimap_colors():
    """Couleurs de la mini-carte (M3-7, DA § Interface « Mini-carte ») : une case de carte = un
    pixel (dehors) ; des teintes de la palette, sourdes, pour que la carte reste un dessin discret
    sur la planche sombre, de jour comme de nuit. Le héros et le repère sont les seules taches
    claires."""
    return {
        "void": _hex("void"),            # hors de la carte, vide des intérieurs
        "grass": _hex("grass_clump"),    # l'herbe : le fond de la carte
        "dirt": _hex("dirt_a"),          # chemins de terre
        "cobble": _hex("stone_a"),       # pavés
        "water": _hex("water_mid"),      # eau
        "shore": _hex("water_light"),    # eau qui touche la terre (la rive se lit)
        "pier": _hex("wood_light"),      # ponton
        "cliff": _hex("cliff_1"),        # falaise et plateau
        "cliff_edge": _hex("cliff_3"),   # pied de la falaise (face de roche)
        "tree": _hex("spruce_1"),        # arbres en taches
        "tree_core": _hex("spruce_0"),
        "building": _hex("plaster_b"),   # emprise des bâtiments : la tache la plus claire
        "door": _hex("timber_0"),        # portes : un trou sombre dans le bâtiment
        "door_in": _hex("plaster_a"),    # portes d'un intérieur : le jour dans le mur
        "floor": _hex("timber_3"),       # plancher des intérieurs
        "wall": _hex("timber_1"),        # murs des intérieurs
        "furniture": _hex("timber_2"),   # meubles
        "hero": _hex("linen"),           # le héros (flèche)
        "target": _hex("lantern_glass"), # le repère de la quête suivie
        "outline": _hex("timber_0"),     # contour du héros et du repère
    }
