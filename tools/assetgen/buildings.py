"""assetgen.buildings — version 0.9.0

Bâtiments modulaires de Geberg (M1-4, toits M1-5, bois M1-5b, grange M1-5c) : « pierre et bois se marient ».
Deux constructions (Antoine, Q11 : la pierre est réservée aux bâtiments assez riches) :
- `stone` : rez-de-chaussée en moellons, étage à colombages (auberge, maison de notable) ;
- `log` : tout en madriers de mélèze assemblés aux angles, sur un solin de pierre sèche
  (maisons modestes, écurie, grange).

Un bâtiment se décrit en quelques lignes (voir BUILDINGS en bas du fichier) :
- sa largeur et sa profondeur en cases (emprise au sol, collision),
- la suite de ses **travées** (une travée = une case de large) pour chaque étage :
    rez-de-chaussée en pierre : `w` mur plein, `f` fenêtre, `d` porte ;
    étage à colombages : `w` mur (croix de Saint-André ou décharge), `f` fenêtre à volets et jardinière ;
    en madriers (`log`) : mêmes lettres, plus `D` porte d'écurie à deux vantaux (haut ouvert)
    au rez-de-chaussée et `h` porte de fenil (foin qui dépasse) à l'étage ;
    `C` porte charretière (deux `C` côte à côte ou plus = une seule grande porte à deux vantaux)
    au rez-de-chaussée et `s` bardage de planches à claire-voie (aération du foin) à l'étage ;
- les fenêtres éclairées la nuit (`lit`, indices de travées) ;
- la forme du toit (`front` ou `gable`) et sa matière (`shingle` ou `sod`), voir « Toits » ;
- (M1-8b, village organique) facultatifs : un étage ou pas (`upper=""` : maison de plain-pied),
  la pente du pignon (`pitch`, 0,8 par défaut), un appentis bûcher accolé à gauche ou à droite
  (`lean_to=("r", 2)` : 2 cases à droite, comprises dans la largeur `cells`), voir « Appentis ».

Chaque morceau (maçonnerie, chaîne d'angle, pan de bois, fenêtre, porte, seuil) est une fonction
qui peint dans la toile : on assemble une façade comme un jeu de construction.
Le générateur produit trois images par bâtiment :
- `buildings/<nom>.png` (+ normal map) : les murs ;
- `buildings/<nom>_roof.png` (+ normal map) : le toit (pignon compris), à part pour que le jeu
  l'efface quand le héros passe derrière.
Lumière peinte du haut-gauche, comme partout (DA.md).
"""
import re

import numpy as np

from core import BAYER, PAL, Canvas, hash2, hx, lit, mix, noise, quant, voronoi

CELL = PAL["pixel"]["cell"]
GROUND_H = 38     # rez-de-chaussée en pierre : porte à hauteur d'homme (31 px pour des personnages de 32)
UPPER_H = 30      # étage à colombages
WALL_H = GROUND_H + UPPER_H
GABLE_PITCH_DEFAULT = 0.8
MARGIN_L = 7      # place pour le débord du toit à gauche
MARGIN_R = 16     # débord du toit et ombre portée à droite
CHIMNEY = 12      # place au-dessus du faîtage pour la cheminée

BUILDINGS = {}


def wall_h(spec):
    """Hauteur des murs : un rez-de-chaussée, plus un étage s'il y en a un."""
    return GROUND_H + (UPPER_H if spec["upper"] else 0)


def building(name, cells, ground, upper, lit=(), roof="front", material="shingle", roof_h=None,
             chimney=None, seed=0, construction="stone", pitch=GABLE_PITCH_DEFAULT, lean_to=None,
             big_chimney=False):
    side, n = lean_to or ("r", 0)
    assert side in ("l", "r") and n in (0, 1, 2), name
    body = cells[0] - n
    assert len(ground) == body and len(upper) in (0, body), name
    assert upper or all(i < 100 for i in lit), name          # plain-pied : pas de fenêtre d'étage
    assert roof == "gable" or pitch == GABLE_PITCH_DEFAULT, name
    assert roof in ("front", "gable") and material in ("shingle", "sod"), name
    assert construction in ("stone", "log"), name
    assert set(ground) <= set("wfdDC") and set(upper) <= set("wfhs"), name
    assert construction == "log" or not (set(ground + upper) & set("DhCs")), name
    assert all(len(r) >= 2 for r in re.findall("C+", ground)), name   # porte charretière : 2 travées au moins
    spec = dict(cells=cells, ground=ground, upper=upper, lit=tuple(lit), roof=roof, material=material,
                chimney=chimney, seed=seed, construction=construction, pitch=pitch,
                lean_to=(side, n), body=body, big_chimney=big_chimney)
    spec["roof_h"] = roof_h or roof_height(spec)
    BUILDINGS[name] = spec


def ramp(prefix, n):
    return [hx(f"{prefix}_{i}") for i in range(n)]


def ramp_pick(rmp, l, x, y, spread=0.9):
    n = len(rmp)
    v = (np.clip(l, -1, 1) + 1) / 2 * (n - 1) + (BAYER[y & 3, x & 3] - 0.47) * spread
    idx = np.clip(np.round(v), 0, n - 1).astype(int)
    out = np.zeros(idx.shape + (3,))
    for i, col in enumerate(rmp):
        out[idx == i] = col
    return out


def rect(c, x0, y0, w, h):
    return (c.x >= x0) & (c.x < x0 + w) & (c.y >= y0) & (c.y < y0 + h)


# --- Morceaux ------------------------------------------------------------------------------

def masonry(c, x0, y0, w, h, seed):
    """Moellons irréguliers (Voronoï aplati) hourdés à la chaux ; pied humide et moussu."""
    m = rect(c, x0, y0, w, h)
    d1, d2, cid, sx, sy = voronoi(c.x * 0.8, c.y * 1.15, 5.2, seed)
    joint = (d2 - d1) < 1.05
    u = (c.x * 0.8 - sx) / 5.2
    v = (c.y * 1.15 - sy) / 5.2
    base = np.where((hash2(cid, 1, seed) < 0.4)[..., None], hx("stone_a"),
                    np.where((hash2(cid, 2, seed) < 0.5)[..., None], hx("stone_b"), hx("stone_c")))
    base = mix(base, hx("stone_c"), noise(c.x, c.y, seed + 3, 3) * 0.35)
    t = (c.y - y0) / h                       # 0 en haut, 1 au pied
    l = -(u + v) * 0.55 + 0.12 - t * 0.25 + (hash2(cid, 3, seed) - 0.5) * 0.25
    # bord bas-droit de chaque pierre dans l'ombre, bord haut-gauche au soleil
    near = (d2 - d1) < 2.0
    l = l - near * ((u + v) > 0) * 0.3 + near * ((u + v) < -0.2) * 0.15
    rgb = lit(base, quant(l, c.x, c.y, 4))
    mortar = lit(hx("mortar_lime"), quant(-0.1 - t * 0.3 + (hash2(c.x, c.y, seed + 4) - 0.5) * 0.3, c.x, c.y, 3))
    # le joint sous une pierre (côté ombre) est plus sombre
    deep = joint & ((u + v) > 0.3)
    mortar = np.where(deep[..., None], mix(mortar, hx("mortar"), 0.6), mortar)
    rgb = np.where(joint[..., None], mortar, rgb)
    # pied humide, mousse en touffes
    damp = m & (c.y >= y0 + h - 6) & (noise(c.x, c.y, seed + 5, 3) > 0.35 + (y0 + h - c.y) * 0.08)
    rgb = np.where(damp[..., None], mix(rgb, hx("moss"), 0.55), rgb)
    hgt = np.where(joint, 2.0, 3.0 + np.sqrt(np.clip(1 - (u * u + v * v), 0, 1)))
    c.paint(m, rgb, hgt)


def quoins(c, x, y0, h, side, seed):
    """Chaîne d'angle : grosses pierres taillées, alternativement longues et courtes."""
    y = y0 + h
    k = 0
    while y > y0:
        bh = 6 if k % 2 == 0 else 5
        bw = 9 if k % 2 == 0 else 6
        bx = x if side < 0 else x - bw
        top = max(y0, y - bh)
        blk = rect(c, bx, top, bw, y - top)
        inner = rect(c, bx, top + 1, bw - 1, y - top - 1) if side < 0 else rect(c, bx + 1, top + 1, bw - 1, y - top - 1)
        dx = (c.x - bx) / bw
        dy = (c.y - top) / max(1, y - top)
        l = 0.25 - (dx + dy) * 0.35 - (k * 0.01) + (hash2(c.x, c.y, seed + k) - 0.5) * 0.2
        rgb = lit(mix(hx("stone_c"), hx("stone_a"), hash2(k, 0, seed) * 0.6), quant(l, c.x, c.y, 4))
        c.paint(blk, lit(hx("mortar_lime"), np.full(c.x.shape, -0.2)), 2.0)
        c.paint(inner, rgb, 3.6)
        y -= bh
        k += 1


def beam(c, mask, along, seed, light=0.0):
    """Pièce de bois (mélèze bruni) : fil du bois dans le sens `along` ('x', 'y' ou 'd'),
    arête haut-gauche claire, arête bas-droite sombre."""
    if along == "x":
        grain = noise(c.x * 0.25, c.y * 3.0, seed, 1.5)
    elif along == "y":
        grain = noise(c.x * 3.0, c.y * 0.25, seed, 1.5)
    else:
        grain = noise((c.x + c.y) * 0.3, (c.x - c.y) * 2.0, seed, 1.5)
    pad = np.pad(mask, 1)
    top = mask & ~pad[:-2, 1:-1]
    left = mask & ~pad[1:-1, :-2]
    bot = mask & ~pad[2:, 1:-1]
    right = mask & ~pad[1:-1, 2:]
    l = light - 0.15 + (grain - 0.5) * 0.7 + (top | left) * 0.45 - (bot | right) * 0.45
    c.paint(mask, ramp_pick(ramp("timber", 5), l, c.x, c.y, 0.7), 4.0 - (bot | right) * 0.6)


def line_mask(c, x0, y0, x1, y1, w):
    """Bande de largeur w entre deux points (pour les écharpes et croix des pans de bois)."""
    px, py = c.x + 0.5 - x0, c.y + 0.5 - y0
    dx, dy = x1 - x0, y1 - y0
    ln2 = dx * dx + dy * dy
    s = np.clip((px * dx + py * dy) / ln2, 0, 1)
    d = np.hypot(px - s * dx, py - s * dy)
    return d <= w / 2


def plaster(c, x0, y0, w, h, seed):
    """Enduit à la chaux entre les bois : ton ocre clair, salissures sous les bois, coulures."""
    m = rect(c, x0, y0, w, h)
    base = mix(hx("plaster_a"), hx("plaster_b"), noise(c.x, c.y, seed, 5) * 0.8 + noise(c.x, c.y, seed + 1, 2) * 0.3)
    t = (c.y - y0) / h
    l = 0.18 - t * 0.2 + (hash2(c.x, c.y, seed + 2) - 0.5) * 0.18
    drip = (noise(c.x * 1.0, c.y * 0.15, seed + 3, 2) > 0.62) & (t < 0.7)
    base = np.where(drip[..., None], mix(base, hx("plaster_stain"), 0.45), base)
    c.paint(m, lit(base, quant(l, c.x, c.y, 3)), 3.0)


def window(c, cx, top, w, h, upper, lit_window, seed, glass_mask, wood=False):
    """Fenêtre à petits carreaux : embrasure, cadre, meneau, vitres (reflet de ciel le jour),
    appui de pierre (rez-de-chaussée) ou volets et jardinière fleurie (étage)."""
    x0 = cx - w // 2
    # embrasure : ombre portée par le linteau, dans le mur
    reveal = rect(c, x0 - 1, top - 1, w + 2, h + 2)
    c.paint(reveal, lit(hx("timber_1"), np.full(c.x.shape, -0.3)), 1.5)
    frame = rect(c, x0, top, w, h)
    inner = rect(c, x0 + 1, top + 1, w - 2, h - 2)
    beam(c, frame & ~inner, "y", seed, light=0.1)
    gx = (c.x - x0 - 1) / max(1, w - 2)
    gy = (c.y - top - 1) / max(1, h - 2)
    mid_x = x0 + w // 2
    mid_y = top + h // 2
    mullion = inner & ((c.x == mid_x) | (c.y == mid_y))
    glass = inner & ~mullion
    refl = ((c.x - c.y + seed) % 7 < 2) & (gy < 0.7)
    if lit_window:
        # vitre d'une pièce habitée : sombre et chaude le jour, la lumière du jeu l'allume la nuit
        warm = np.clip(1 - np.hypot(gx - 0.5, gy - 0.7) * 1.5, 0, 1)
        g = mix(mix(hx("glass_dark"), hx("window_dim"), 0.45), hx("window_lit"), warm * 0.35)
        g = np.where(refl[..., None], mix(g, hx("glass_sky"), 0.55), g)
    else:
        g = np.where(refl[..., None], hx("glass_sky"), hx("glass_dark"))
    g = np.where(((c.y == top + 1) | (c.x == x0 + 1))[..., None], mix(g, hx("timber_0"), 0.5), g)
    c.paint(glass, g, 1.0)
    glass_mask |= glass
    beam(c, mullion, "y", seed + 1, light=-0.1)
    if upper:
        # volets ouverts de part et d'autre : planches verticales, écharpe en Z
        for s in (-1, 1):
            sx = x0 - 3 if s < 0 else x0 + w
            sh = rect(c, sx, top, 3, h)
            board = mix(hx("wood_a"), hx("wood_b"), hash2(c.x, 0, seed + 7))
            l = np.where(c.x == sx, 0.25, np.where(c.x == sx + 2, -0.35, 0.0)) + (c.y == top) * 0.2
            l = l - np.isin(c.y - top, [2, h - 3]) * 0.4
            c.paint(sh, lit(board, quant(l, c.x, c.y, 3)), 3.5)
        # jardinière et géraniums
        by = top + h
        box = rect(c, x0 - 1, by, w + 2, 3)
        beam(c, box, "x", seed + 8, light=0.1)
        for i in range(w + 3):
            for j in range(3):
                fx, fy = x0 - 1 + i, by - 1 - j + (i % 2)
                r = hash2(i, j, seed + 9)
                if j == 2 and r < 0.5:
                    continue
                if r < 0.45:
                    col, l = hx("geranium"), 0.3 - j * 0.1 - (i > w) * 0.3
                else:
                    col, l = hx("leaf_3"), -0.1 - j * 0.1 + (i < 2) * 0.2
                c.paint((c.x == fx) & (c.y == fy), lit(col, np.array(l)), 4.5)
    elif wood:
        # maison de bois : appui et linteau sont des madriers plus courts, qui débordent un peu
        beam(c, rect(c, x0 - 2, top + h, w + 4, 2), "x", seed + 2, light=0.15)
        beam(c, rect(c, x0 - 2, top - 3, w + 4, 2), "x", seed + 3)
    else:
        # appui de fenêtre en pierre, qui déborde un peu
        sill = rect(c, x0 - 2, top + h, w + 4, 2)
        l = np.where(c.y == top + h, 0.35, -0.35)
        c.paint(sill, lit(hx("stone_c"), quant(l, c.x, c.y, 3)), 4.0)
        lint = rect(c, x0 - 2, top - 3, w + 4, 2)
        beam(c, lint, "x", seed + 3)


def door(c, cx, bottom, w, h, seed, wood=False):
    """Porte de planches : jambages de pierre taillée (ou poteaux de bois dans une maison de madriers),
    linteau de bois, pentures de fer, anneau, seuil."""
    x0 = cx - w // 2
    top = bottom - h
    # jambages
    for s in (-1, 1):
        jx = x0 - 2 if s < 0 else x0 + w
        if wood:
            beam(c, rect(c, jx, top, 2, h), "y", seed + 5 + s, light=0.1 if s < 0 else -0.2)
            continue
        for k in range(0, h, 5):
            blk = rect(c, jx + (k // 5 % 2) * (-1 if s < 0 else 0), top + k, 2 + (k // 5 % 2), min(5, h - k) - 1)
            l = 0.3 - ((c.y - top - k) / 5) * 0.5 + (s > 0) * -0.25
            c.paint(blk, lit(hx("stone_c"), quant(l, c.x, c.y, 3)), 3.8)
    lint = rect(c, x0 - 4, top - 3, w + 8, 3)
    beam(c, lint, "x", seed, light=0.05)
    # vantail en retrait : ombre du linteau en haut
    leaf = rect(c, x0, top, w, h)
    board = np.floor((c.x - x0) / 3)
    base = mix(hx("wood_a"), hx("wood_b"), hash2(board, 0, seed + 1))
    grain = noise(c.x * 3, c.y * 0.3, seed + 2, 1.5)
    groove = ((c.x - x0) % 3 == 2)
    l = 0.05 + (grain - 0.5) * 0.4 - groove * 0.45 + ((c.x - x0) % 3 == 0) * 0.15 - (c.y < top + 2) * 0.5
    ledge = np.isin(c.y - top, [4, 5, h - 7, h - 6])
    l = l + np.where(ledge, np.where(np.isin(c.y - top, [4, h - 7]), 0.25, -0.35), 0)
    c.paint(leaf, lit(base, quant(l, c.x, c.y, 4)), 2.0 + ledge * 0.6)
    # pentures de fer et anneau
    strap = leaf & np.isin(c.y - top, [5, h - 6]) & (c.x < x0 + w - 3)
    c.paint(strap, lit(hx("iron"), np.where(c.x < x0 + 3, 0.2, -0.1)), 2.8)
    ring = (np.abs(np.hypot(c.x - (x0 + w - 3), c.y - (top + h // 2 + 1)) - 1.5) < 0.6)
    c.paint(ring, lit(hx("iron"), np.full(c.x.shape, 0.1)), 2.8)
    # seuil de pierre, plus large, qui avance sur le sol
    step = rect(c, x0 - 3, bottom - 1, w + 6, 3)
    l = np.where(c.y == bottom - 1, 0.35, np.where(c.y == bottom + 1, -0.45, -0.05))
    c.paint(step, lit(hx("stone_c"), quant(l + (hash2(c.x, 0, seed + 4) - 0.5) * 0.2, c.x, c.y, 3)), 4.2)


def timber_frame(c, x0, y0, w, h, bays, seed, glass_mask, lit_bays):
    """Étage à colombages : sablière basse et haute, poteaux à chaque travée,
    croix de Saint-André ou décharges dans les travées pleines, fenêtres dans les autres."""
    plaster(c, x0, y0, w, h, seed)
    bw = 3
    posts = np.zeros(c.a.shape, bool)
    for i in range(len(bays) + 1):
        px = x0 + i * CELL - (bw if i == len(bays) else (1 if i else 0))
        posts |= rect(c, px, y0, bw, h)
    braces = np.zeros(c.a.shape, bool)
    rails = np.zeros(c.a.shape, bool)
    for i, b in enumerate(bays):
        bx0, bx1 = x0 + i * CELL + 2, x0 + (i + 1) * CELL - 1
        if b == "w":
            if hash2(i, 0, seed) < 0.5:   # croix de Saint-André
                braces |= line_mask(c, bx0, y0 + 3, bx1, y0 + h - 3, 2.6)
                braces |= line_mask(c, bx1, y0 + 3, bx0, y0 + h - 3, 2.6)
            else:                          # décharge simple, vers le poteau le plus proche du centre
                if i < len(bays) / 2:
                    braces |= line_mask(c, bx0, y0 + h - 3, bx1, y0 + 3, 2.6)
                else:
                    braces |= line_mask(c, bx0, y0 + 3, bx1, y0 + h - 3, 2.6)
        elif b == "f":
            rails |= rect(c, bx0, y0 + 6, bx1 - bx0, 2) | rect(c, bx0, y0 + h - 7, bx1 - bx0, 2)
    beam(c, braces, "d", seed + 10)
    beam(c, rails, "x", seed + 11, light=-0.05)
    beam(c, posts, "y", seed + 12)
    beam(c, rect(c, x0, y0 + h - 4, w, 4), "x", seed + 13, light=0.05)   # sablière basse
    beam(c, rect(c, x0, y0, w, 3), "x", seed + 14, light=-0.2)           # sablière haute
    for i, b in enumerate(bays):
        if b == "f":
            window(c, x0 + i * CELL + CELL // 2 + 1, y0 + 9, 8, 11, True, i in lit_bays, seed + 20 + i, glass_mask)


# --- Madriers (M1-5b) ---------------------------------------------------------------------
#
# Maisons modestes, écurie et grange : murs de madriers de mélèze (troncs équarris posés à plat),
# assemblés à mi-bois aux angles, où leurs abouts dépassent ; joints calfeutrés de mousse ;
# un solin de pierre sèche les garde du sol humide. Le mélèze brunit au soleil : ton sombre et chaud.

LOG_H = 5          # hauteur d'un madrier (4 px de face + 1 px de joint)
LOG_OUT = 3        # dépassement des abouts aux angles
PLINTH_H = 7       # solin de pierre sèche


def log_wall(c, x0, y0, w, h, seed, light=0.0):
    """Mur de madriers : rangs de LOG_H px comptés depuis le bas, arête haute au soleil, dessous
    dans l'ombre, fil du bois, fentes de séchage, joints sombres moussus ; sur les murs longs,
    des aboutages décalés d'un rang à l'autre. Les abouts des angles sont peints par log_corners."""
    m = rect(c, x0, y0, w, h)
    rel = (y0 + h - 1) - c.y
    row = rel // LOG_H
    r = rel % LOG_H                                  # 0 = joint (bas), LOG_H - 1 = arête haute
    grain = noise(c.x * 0.22, c.y * 2.5, seed, 1.5)
    tone = hash2(row, 0, seed)
    l = light - 0.12 + (grain - 0.5) * 0.55 + (tone - 0.5) * 0.35
    l = l + (r == LOG_H - 1) * 0.45 - (r == 1) * 0.4
    # fentes de séchage : courts traits sombres au milieu du madrier
    check = (r == 2) & (noise(c.x * 0.6, row * 7.0, seed + 1, 2) > 0.74)
    l = l - check * 0.55
    # aboutages : deux madriers bout à bout sur les murs de plus de 3 cases
    butt = np.zeros(c.a.shape, bool)
    if w > 3 * CELL:
        pos = x0 + 12 + (hash2(row, 1, seed) * (w - 24)).astype(np.int64)
        butt = (c.x == pos) & (r > 0)
        l = l - butt * 0.6 + (c.x == pos + 1) * (r > 0) * 0.25
    rgb = ramp_pick(ramp("timber", 5), l, c.x, c.y, 0.7)
    # joint : calfeutrage de mousse sèche, presque noir, verdi par endroits
    joint = r == 0
    jcol = np.where((noise(c.x, row * 5.0, seed + 2, 3) > 0.55)[..., None],
                    mix(hx("timber_0"), hx("moss"), 0.45), hx("timber_0"))
    rgb = np.where(joint[..., None], jcol, rgb)
    hgt = np.where(joint, 2.0, 3.6 - (r == 1) * 0.5 + (r == LOG_H - 1) * 0.3)
    c.paint(m, rgb, hgt)


def log_corners(c, x0, y0, w, h, seed):
    """Angles assemblés à mi-bois : un rang sur deux, le madrier de façade dépasse de LOG_OUT px ;
    l'autre rang montre l'about du madrier de côté (bois de bout clair, cernes, fente)."""
    nrows = h // LOG_H
    for side in (-1, 1):
        edge = x0 if side < 0 else x0 + w
        for k in range(nrows):
            bot = y0 + h - 1 - k * LOG_H                # pixel du joint de ce rang
            top = bot - LOG_H + 1
            if k % 2 == 0:
                # le madrier de façade continue au-delà de l'angle, bout coupé net
                ex = edge - LOG_OUT if side < 0 else edge
                m = rect(c, ex, top, LOG_OUT, LOG_H - 1)
                l = np.where(c.y == top, 0.3, np.where(c.y == bot - 1, -0.45, -0.05))
                l = l + (-0.35 if side > 0 else 0.1) * (c.x == (ex if side < 0 else ex + LOG_OUT - 1))
                c.paint(m, ramp_pick(ramp("timber", 5), l + (hash2(k, side, seed) - 0.5) * 0.3, c.x, c.y, 0.6), 4.2)
            else:
                # about du madrier de côté, vu de face : bois de bout, plus clair, cernes
                ex = edge - LOG_OUT - 1 if side < 0 else edge - 2
                ew = LOG_OUT + 3
                m = rect(c, ex, top, ew, LOG_H - 1)
                cxe, cye = ex + ew / 2 - 0.5, top + (LOG_H - 1) / 2 - 0.5
                d = np.hypot((c.x - cxe) * 0.8, c.y - cye)
                ring = (np.floor(d * 1.4) % 2 == 1)
                l = 0.2 - ((c.x - ex) / ew + (c.y - top) / LOG_H) * 0.5 - ring * 0.2
                l = l - (side > 0) * 0.25
                base = mix(hx("wood_light"), hx("timber_3"), 0.35 + hash2(k, side + 3, seed) * 0.3)
                rgb = lit(base, quant(l, c.x, c.y, 3))
                c.paint(m, rgb, 4.5)
                # fente radiale et arête sombre du bas
                split = m & (c.x == int(round(cxe))) & (c.y < int(round(cye)))
                c.paint(split, hx("timber_1"), 4.0)
                c.paint(m & (c.y == bot - 1), lit(hx("timber_1"), np.full(c.x.shape, -0.1)), 4.0)


def plinth(c, x0, y0, w, h, seed):
    """Solin de pierre sèche sous les madriers : grosses pierres plates, sans mortier."""
    m = rect(c, x0 - 1, y0, w + 2, h)
    d1, d2, cid, sx, sy = voronoi(c.x * 0.55, c.y * 1.4, 5.5, seed)
    joint = (d2 - d1) < 1.1
    u = (c.x * 0.55 - sx) / 5.5
    v = (c.y * 1.4 - sy) / 5.5
    base = np.where((hash2(cid, 1, seed) < 0.5)[..., None], hx("stone_a"), hx("stone_b"))
    l = -(u + v) * 0.6 + 0.05 + (hash2(cid, 3, seed) - 0.5) * 0.3 - (c.y - y0) / h * 0.2
    rgb = lit(base, quant(l, c.x, c.y, 4))
    rgb = np.where(joint[..., None], lit(hx("timber_0"), np.full(c.x.shape, 0.1)), rgb)
    moss = noise(c.x, c.y, seed + 5, 3) > 0.62
    rgb = np.where((moss & ~joint)[..., None], mix(rgb, hx("moss"), 0.5), rgb)
    # ombre portée par le premier madrier
    rgb = np.where((c.y == y0)[..., None], mix(rgb, hx("shadow_tint"), 0.45), rgb)
    c.paint(m, rgb, np.where(joint, 1.5, 3.0))


def stable_door(c, cx, bottom, w, h, seed):
    """Porte d'écurie à deux vantaux superposés : le vantail du bas fermé (planches, écharpe en Z),
    celui du haut ouvert vers l'intérieur, sur la pénombre, où l'on devine le foin du râtelier."""
    x0 = cx - w // 2
    top = bottom - h
    mid = top + h // 2 - 1
    for s in (-1, 1):
        jx = x0 - 2 if s < 0 else x0 + w
        beam(c, rect(c, jx, top, 2, h), "y", seed + 5 + s, light=0.1 if s < 0 else -0.2)
    beam(c, rect(c, x0 - 4, top - 3, w + 8, 3), "x", seed, light=0.05)
    # haut ouvert : pénombre, foin sur le râtelier au fond, rayon de jour en haut à gauche
    dark = rect(c, x0, top, w, mid - top)
    c.paint(dark, mix(hx("timber_0"), hx("shadow_tint"), 0.3), 0.5)
    hay = dark & (c.y > mid - 5) & (hash2(c.x, c.y, seed + 1) < 0.4 - (mid - c.y) * 0.08)
    c.paint(hay, lit(hx("grass_dry"), np.full(c.x.shape, -0.55)), 1.0)
    c.paint(rect(c, x0 + 2, top + 2, w - 4, 1), lit(hx("timber_1"), np.full(c.x.shape, -0.2)), 1.2)   # râtelier
    # vantail du bas
    leaf = rect(c, x0, mid, w, bottom - mid)
    board = np.floor((c.x - x0) / 3)
    base = mix(hx("wood_a"), hx("wood_b"), hash2(board, 0, seed + 3))
    grain = noise(c.x * 3, c.y * 0.3, seed + 4, 1.5)
    groove = ((c.x - x0) % 3 == 2)
    l = 0.0 + (grain - 0.5) * 0.4 - groove * 0.45 + ((c.x - x0) % 3 == 0) * 0.15
    c.paint(leaf, lit(base, quant(l, c.x, c.y, 4)), 2.2)
    brace = leaf & (line_mask(c, x0 + 1, bottom - 3, x0 + w - 1, mid + 3, 2.2)
                    | rect(c, x0, mid + 1, w, 2) | rect(c, x0, bottom - 4, w, 2))
    beam(c, brace, "d", seed + 6, light=0.1)
    # appui du vantail (on s'y accoude), verrou de fer
    beam(c, rect(c, x0 - 1, mid - 1, w + 2, 2), "x", seed + 7, light=0.2)
    c.paint(rect(c, x0 + w - 4, mid + 5, 3, 1), lit(hx("iron"), np.full(c.x.shape, 0.1)), 2.8)
    # seuil de terre battue usé par les sabots : rien de plus que le gravier du pied de mur


def hayloft_door(c, cx, top, w, h, seed):
    """Porte de fenil à l'étage : planches, pentures, poulie au-dessus, foin qui dépasse du seuil."""
    x0 = cx - w // 2
    c.paint(rect(c, x0 - 1, top - 1, w + 2, h + 2), lit(hx("timber_1"), np.full(c.x.shape, -0.3)), 1.5)
    leaf = rect(c, x0, top, w, h)
    board = np.floor((c.x - x0) / 3)
    base = mix(hx("wood_light"), hx("wood_a"), hash2(board, 0, seed))
    groove = ((c.x - x0) % 3 == 2)
    l = 0.0 + (noise(c.x * 3, c.y * 0.3, seed + 1, 1.5) - 0.5) * 0.4 - groove * 0.45
    c.paint(leaf, lit(base, quant(l, c.x, c.y, 4)), 2.2)
    strap = leaf & np.isin(c.y - top, [2, h - 3]) & (c.x < x0 + w - 2)
    c.paint(strap, lit(hx("iron"), np.full(c.x.shape, 0.0)), 2.8)
    # foin qui déborde du seuil et pend un peu
    for i in range(-2, w + 2):
        n = 2 + int(hash2(i, 0, seed + 2) * 3)
        for j in range(n):
            if hash2(i, j, seed + 3) < 0.25:
                continue
            col = hx("grass_dry") if hash2(i, j, seed + 4) < 0.7 else hx("reed_dry")
            c.paint((c.x == x0 + i) & (c.y == top + h - 2 + j), lit(col, np.array(0.3 - j * 0.15 - (i > w // 2) * 0.2)), 4.5)
    # poutre de levage au-dessus, avec sa poulie et sa corde
    beam(c, rect(c, cx - 2, top - 5, 5, 3), "x", seed + 5, light=0.15)
    c.paint(rect(c, cx, top - 2, 1, 6), lit(hx("reed_dry"), np.full(c.x.shape, -0.1)), 4.6)


def carriage_door(c, x0, x1, bottom, h, seed):
    """Porte charretière (M1-5c) : deux grands vantaux de planches entre de gros poteaux, sous un
    linteau massif ; chaque vantail est raidi par deux traverses et une écharpe qui descend vers
    la penture ; le vantail droit, un peu entrouvert, laisse voir la pénombre et le foin."""
    w = x1 - x0
    top = bottom - h
    for s in (-1, 1):
        jx = x0 - 3 if s < 0 else x1
        beam(c, rect(c, jx, top, 3, h), "y", seed + 5 + s, light=0.15 if s < 0 else -0.25)
    beam(c, rect(c, x0 - 5, top - 4, w + 10, 4), "x", seed, light=0.1)
    # ombre du linteau sur le haut des vantaux
    half = w // 2
    gap = 3                                          # le vantail droit est entrouvert
    dark = rect(c, x0 + half, top, gap, h)
    c.paint(dark, mix(hx("timber_0"), hx("shadow_tint"), 0.3), 0.5)
    hay = dark & (c.y > top + h * 0.45) & (hash2(c.x, c.y, seed + 1) < 0.35)
    c.paint(hay, lit(hx("grass_dry"), np.full(c.x.shape, -0.5)), 0.8)
    for k, (lx, lw, light) in enumerate(((x0, half, 0.05), (x0 + half + gap, w - half - gap, -0.2))):
        leaf = rect(c, lx, top, lw, h)
        board = np.floor((c.x - lx) / 4)
        base = mix(hx("wood_a"), hx("wood_b"), hash2(board, k, seed + 3))
        grain = noise(c.x * 3, c.y * 0.3, seed + 4 + k, 1.5)
        groove = ((c.x - lx) % 4 == 3)
        l = light + (grain - 0.5) * 0.4 - groove * 0.45 + ((c.x - lx) % 4 == 0) * 0.12 - (c.y < top + 2) * 0.5
        c.paint(leaf, lit(base, quant(l, c.x, c.y, 4)), 2.0)
        rails = rect(c, lx, top + 4, lw, 3) | rect(c, lx, bottom - 7, lw, 3)
        if k == 0:
            brace = line_mask(c, lx + 1, bottom - 6, lx + lw - 1, top + 6, 2.6)
        else:
            brace = line_mask(c, lx + lw - 1, bottom - 6, lx + 1, top + 6, 2.6)
        beam(c, leaf & (rails | brace), "d", seed + 6 + k, light=light + 0.1)
        # pentures de fer du côté des gonds
        for ry in (top + 5, bottom - 6):
            hx0 = lx if k == 0 else lx + lw - 7
            c.paint(rect(c, hx0, ry, 7, 1), lit(hx("iron"), np.full(c.x.shape, 0.15 + light)), 2.8)
    # poignée et verrou sur le vantail gauche, au bord
    c.paint(rect(c, x0 + half - 3, top + h // 2, 1, 4), lit(hx("iron"), np.full(c.x.shape, 0.2)), 3.0)
    # passage de terre usé devant la porte : gravier plus large que le seuil d'une porte d'homme
    c.paint(rect(c, x0 - 2, bottom - 1, w + 4, 2) & (c.a == 0), lit(hx("dirt_b"), np.full(c.x.shape, -0.2)), 0.5)


def slat_cladding(c, x0, y0, w, h, seed):
    """Bardage à claire-voie de l'étage d'une grange : planches verticales de largeur inégale,
    clouées sur les madriers, avec un jour sombre entre deux, où l'on devine le foin."""
    m = rect(c, x0, y0, w, h)
    xs, k = [], 0
    x = x0
    while x < x0 + w:
        bw = 3 + int(hash2(k, 0, seed) * 2.5)
        xs.append((x, min(bw, x0 + w - x)))
        x += bw + 1
        k += 1
    # jours entre les planches : pénombre, foin par endroits
    gap = lit(mix(hx("timber_0"), hx("shadow_tint"), 0.25), np.full(c.x.shape, 0.0))
    hay = hash2(c.x, c.y // 2, seed + 1) < 0.3
    gap = np.where(hay[..., None], lit(hx("grass_dry"), np.full(c.x.shape, -0.6)), gap)
    c.paint(m, gap, 0.8)
    for k, (bx, bw) in enumerate(xs):
        board = rect(c, bx, y0, bw, h - (hash2(k, 2, seed) < 0.3))
        base = mix(hx("wood_a"), hx("timber_3"), 0.3 + hash2(k, 1, seed) * 0.5)
        grain = noise(c.x * 3, c.y * 0.3, seed + 2, 1.5)
        l = -0.05 + (grain - 0.5) * 0.4 + (c.x == bx) * 0.25 - (c.x == bx + bw - 1) * 0.3
        l = l - (c.y < y0 + 4) * 0.4                 # ombre du débord du toit
        c.paint(board, lit(base, quant(l, c.x, c.y, 4)), 3.0)
    # deux lisses horizontales qui tiennent les planches, clous en tête
    for ly in (y0 + 6, y0 + h - 6):
        beam(c, rect(c, x0, ly, w, 2), "x", seed + 3 + ly, light=-0.05)


def log_storey(c, x0, y0, w, h, bays, seed, glass_mask, lit_bays, ground):
    """Un étage en madriers : le mur, puis les ouvertures de chaque travée."""
    log_wall(c, x0, y0, w, h, seed)
    # bardage à claire-voie : par suites de travées `s`, posé sur les madriers
    i = 0
    while i < len(bays):
        if bays[i] == "s":
            j = i
            while j < len(bays) and bays[j] == "s":
                j += 1
            slat_cladding(c, x0 + i * CELL + (2 if i == 0 else 0), y0 + 1,
                          (j - i) * CELL - (2 if i == 0 else 0) - (2 if j == len(bays) else 0), h - 1, seed + 60 + i)
            i = j
        else:
            i += 1
    out = []
    i = 0
    while i < len(bays):
        if bays[i] == "C":
            j = i
            while j < len(bays) and bays[j] == "C":
                j += 1
            carriage_door(c, x0 + i * CELL + 5, x0 + j * CELL - 5, y0 + h + PLINTH_H, 35, seed + 70 + i)
            i = j
        else:
            i += 1
    for i, b in enumerate(bays):
        cx = x0 + i * CELL + CELL // 2
        if b == "f":
            if ground:
                window(c, cx, y0 + h - 25, 8, 11, False, i in lit_bays, seed + 20 + i, glass_mask, wood=True)
                if i in lit_bays:
                    out.append((cx, y0 + h - 20, "ground"))
            else:
                window(c, cx + 1, y0 + 9, 8, 11, True, i in lit_bays, seed + 20 + i, glass_mask)
                if i in lit_bays:
                    out.append((cx + 1, y0 + 14, "upper"))
        elif b == "d":
            door(c, cx, y0 + h + PLINTH_H, 11, 31, seed + 40 + i, wood=True)
        elif b == "D":
            stable_door(c, cx, y0 + h + PLINTH_H, 12, 32, seed + 40 + i)
        elif b == "h":
            hayloft_door(c, cx, y0 + 7, 12, 16, seed + 40 + i)
    return out


def log_walls(c, spec, L, glass):
    """Bâtiment tout en bois : solin, rez-de-chaussée et étage en madriers séparés par la
    sablière du plancher, angles assemblés."""
    seed = spec["seed"]
    x0, w, top, py = L["x0"], L["w"], L["wall_top"], L["pivot"][1]
    gy = py + 1 - GROUND_H
    plinth(c, x0, py + 1 - PLINTH_H, w, PLINTH_H, seed + 90)
    lights = log_storey(c, x0, gy, w, GROUND_H - PLINTH_H, spec["ground"], seed + 100, glass,
                        set(i for i in spec["lit"] if i < 100), True)
    log_corners(c, x0, gy, w, GROUND_H - PLINTH_H, seed + 150)
    if not spec["upper"]:
        # plain-pied : une sablière sous l'égout, dans l'ombre du débord
        beam(c, rect(c, x0 - 1, gy, w + 2, 3), "x", seed + 260, light=-0.25)
        return lights
    lights += log_storey(c, x0, top, w, UPPER_H, spec["upper"], seed + 200, glass,
                         {i - 100 for i in spec["lit"] if i >= 100}, False)
    log_corners(c, x0, top, w, UPPER_H - 3, seed + 250)
    # sablière du plancher : poutre continue, un peu en saillie, ombre portée dessous
    beam(c, rect(c, x0 - 2, gy - 3, w + 4, 3), "x", seed + 260, light=0.1)
    c.paint(rect(c, x0, gy, w, 1) & ~glass, hx("drop_shadow"), alpha=0.35)
    # porte : le seuil de pierre passe par-dessus le solin, comme pour la maison de pierre
    return lights


# --- Appentis (M1-8b) ---------------------------------------------------------------------
#
# Un appentis bûcher accolé au pignon casse le rectangle de la maison : toit à un seul pan qui
# descend en s'éloignant du corps de logis, poteaux de bois, bois de chauffage empilé à l'abri.
# Vu de face, l'égout est une ligne qui descend du côté du mur vers l'extérieur.

LEAN_HI = 33          # hauteur de l'égout contre le corps de logis
LEAN_LO = 22          # hauteur de l'égout du côté extérieur


def lean_to_geom(spec, L):
    side, n = spec["lean_to"]
    if side == "r":
        ix = L["x0"] + L["w"]
        ox = ix + n * CELL
    else:
        ix = L["x0"]
        ox = ix - n * CELL
    return side, min(ix, ox), max(ix, ox), ix


def lean_eave(c, spec, L, x):
    """Ordonnée de l'égout de l'appentis au-dessus de la colonne x (descend vers l'extérieur)."""
    side, a, b, ix = lean_to_geom(spec, L)
    t = np.clip(np.abs(x + 0.5 - ix) / (b - a), 0, 1)
    return L["pivot"][1] + 1 - (LEAN_HI + (LEAN_LO - LEAN_HI) * t)


def firewood(c, x0, x1, top, bottom, seed):
    """Pile de bûches vues par le bout : rangs décalés de rondins, bois de bout clair à cernes,
    écorce sombre au pourtour, quelques bûches fendues (quartiers) plus claires."""
    r = 2.6
    row_h = 4.4
    y = bottom - r
    k = 0
    while y - r >= top:
        x = x0 + r + (k % 2) * r
        j = 0
        while x + r <= x1:
            jx = x + (hash2(j, k, seed) - 0.5) * 0.8
            d = np.hypot(c.x + 0.5 - jx, c.y + 0.5 - y)
            m = d < r
            split = hash2(j, k + 50, seed) < 0.3
            du, dv = (c.x + 0.5 - jx) / r, (c.y + 0.5 - y) / r
            l = 0.25 - (du + dv) * 0.35 - (np.floor(d * 1.3) % 2) * 0.15 + (hash2(j, k + 9, seed) - 0.5) * 0.3
            end = lit(mix(hx("wood_b"), hx("straw_1"), 0.2 + split * 0.45), quant(l, c.x, c.y, 3))
            bark = d > r - 0.9
            rgb = np.where(bark[..., None], lit(hx("timber_1"), np.where(du + dv < 0, -0.05, -0.45)), end)
            c.paint(m, rgb, 3.2 - d * 0.3)
            x += 2 * r + 0.2
            j += 1
        y -= row_h
        k += 1


def lean_to_walls(c, spec, L):
    """Face de l'appentis : fond dans l'ombre, bûches empilées jusqu'aux deux tiers, poteaux et
    sablière rampante sous l'égout."""
    seed = spec["seed"] + 700
    side, a, b, ix = lean_to_geom(spec, L)
    py = L["pivot"][1]
    ye = lean_eave(c, spec, L, c.x)
    inside = (c.x >= a) & (c.x < b) & (c.y >= ye) & (c.y <= py)
    # fond : planches de la paroi arrière, dans la pénombre sous le toit
    back = mix(hx("timber_0"), hx("timber_1"), noise(c.x * 2, c.y * 0.3, seed, 1.5) * 0.6)
    c.paint(inside, lit(back, np.where((c.x - a) % 4 == 3, -0.5, -0.3)), 1.0)
    # bois de chauffage : jusqu'aux deux tiers de la hauteur basse
    stack_top = py + 1 - int(LEAN_LO * 0.85)
    firewood(c, a + 3, b - 3, stack_top, py + 1, seed + 1)
    # quelques bûches posées en travers sur la pile, côté corps de logis
    log = rect(c, a + 4, stack_top - 3, (b - a) // 2, 3)
    beam(c, log, "x", seed + 2, light=0.05)
    # poteaux : un à l'extérieur, un au milieu pour deux cases ; la sablière rampante dessus
    posts = [b - 3] if side == "r" else [a]
    if spec["lean_to"][1] == 2:
        posts.append((a + b) // 2 - 1)
    for px in posts:
        pm = (c.x >= px) & (c.x < px + 3) & (c.y >= ye) & (c.y <= py)
        beam(c, pm, "y", seed + 3 + px, light=0.05 if px < ix else -0.15)
    plate = (c.x >= a) & (c.x < b) & (c.y >= ye) & (c.y < ye + 3)
    beam(c, plate, "d", seed + 4, light=-0.2)
    # pierre plate sous chaque poteau
    for px in posts:
        c.paint(rect(c, px - 1, py - 1, 5, 2), lit(hx("stone_b"), np.where(c.y == py - 1, 0.2, -0.3)), 3.0)


def lean_to_roof(c, spec, L, seed):
    """Toit de l'appentis : un pan de bardeaux, parallélogramme qui fuit vers l'arrière ;
    rive extérieure, bordure d'égout rampante, ombre portée sur la face."""
    side, a, b, ix = lean_to_geom(spec, L)
    dc = spec["cells"][1]
    depth = dc * CELL * GABLE_DEPTH * 0.75
    ox_over = 3                                     # débord de la rive extérieure
    a2, b2 = (a, b + ox_over) if side == "r" else (a - ox_over, b)
    ye = lean_eave(c, spec, L, c.x) + 2             # le bord du toit déborde un peu de la face
    inx = (c.x >= a2) & (c.x < b2)
    plane = inx & (c.y <= ye) & (c.y >= ye - depth)
    sh = (c.x >= a) & (c.x < b) & (c.y > ye) & (c.y <= ye + 3)
    c.paint(sh, hx("drop_shadow"), alpha=0.5)
    u = np.abs(c.x - ix).astype(np.float64) * 1.0
    v = (ye - c.y).astype(np.float64)
    # les rangs de bardeaux suivent l'égout rampant : coordonnée v comptée depuis l'égout
    shingles(c, plane, u, v, -0.15, depth, seed)
    eave = inx & (c.y <= ye) & (c.y > ye - 2)
    beam(c, eave, "d", seed + 1, light=-0.2)
    outer = (c.x >= (b2 - 2 if side == "r" else a2)) & (c.x < (b2 if side == "r" else a2 + 2))
    beam(c, outer & (c.y <= ye) & (c.y >= ye - depth), "y", seed + 2, light=-0.3 if side == "r" else 0.15)
    back = inx & (c.y >= ye - depth) & (c.y < ye - depth + 1)
    c.paint(back, lit(hx("timber_1"), np.full(c.x.shape, -0.2)), 3.0)


# --- Assemblage ---------------------------------------------------------------------------

def layout(spec):
    wc, dc = spec["cells"]
    side, n = spec["lean_to"]
    w = spec["body"] * CELL                # corps de logis (sans l'appentis)
    fw = wc * CELL                         # emprise complète
    roof_h = spec["roof_h"]
    cw = MARGIN_L + fw + MARGIN_R
    wall_top = CHIMNEY + roof_h - 2
    pivot_y = wall_top + wall_h(spec) - 1
    ch = pivot_y + 4
    ax = (wc - 1) // 2                     # case d'ancrage : milieu bas de l'emprise
    pivot = (MARGIN_L + ax * CELL + CELL // 2, pivot_y)
    x0 = MARGIN_L + (n * CELL if side == "l" else 0)
    return dict(w=w, cw=cw, ch=ch, x0=x0, fx0=MARGIN_L, fw=fw, wall_top=wall_top, pivot=pivot, ax=ax,
                roof_h=roof_h)


def walls(spec, L):
    seed = spec["seed"]
    c = Canvas(L["cw"], L["ch"])
    x0, w, top, py = L["x0"], L["w"], L["wall_top"], L["pivot"][1]
    dc = spec["cells"][1]
    # ombre portée au sol à droite du bâtiment (lumière du haut-gauche), appentis compris
    rx = L["fx0"] + L["fw"]
    sh = (c.x >= rx) & (c.x < rx + 11) & (c.y > py - dc * CELL + (c.x - rx)) & (c.y <= py + 1)
    jit = (BAYER[c.y & 3, c.x & 3] - 0.5) * 2
    sh &= (c.x - rx) + jit < 10
    c.paint(sh, hx("drop_shadow"), alpha=PAL["shading"]["drop_shadow_alpha"] * 1.2)
    glass = np.zeros(c.a.shape, bool)
    gy = py + 1 - GROUND_H
    if spec["lean_to"][1]:
        lean_to_walls(c, spec, L)
    if spec["construction"] == "log":
        lights = log_walls(c, spec, L, glass)
        return finish_walls(c, spec, L), lights
    masonry(c, x0, gy, w, GROUND_H, seed + 100)
    quoins(c, x0, gy, GROUND_H, -1, seed + 110)
    quoins(c, x0 + w, gy, GROUND_H, 1, seed + 120)
    if spec["upper"]:
        timber_frame(c, x0, top, w, UPPER_H, spec["upper"], seed + 200, glass,
                     {i - 100 for i in spec["lit"] if i >= 100})
    lights = []
    for i, b in enumerate(spec["ground"]):
        cx = x0 + i * CELL + CELL // 2
        if b == "f":
            lit_w = i in spec["lit"]
            window(c, cx, gy + 11, 9, 13, False, lit_w, seed + 300 + i, glass)
            if lit_w:
                lights.append((cx, gy + 17, "ground"))  # centre de la vitre
        elif b == "d":
            door(c, cx, py + 1, 11, 31, seed + 400 + i)
    for i in spec["lit"]:
        if i >= 100:
            lights.append((x0 + (i - 100) * CELL + CELL // 2 + 1, top + 14, "upper"))  # centre de la vitre
    return finish_walls(c, spec, L), lights


def finish_walls(c, spec, L):
    seed = spec["seed"]
    x0, w, py = L["fx0"], L["fw"], L["pivot"][1]
    # bas du mur : le pied du mur s'assombrit au contact du sol
    foot = (c.a > 0) & (c.y >= py - 1) & (c.y <= py) & (c.x >= x0) & (c.x < x0 + w)
    c.rgb[foot] = mix(c.rgb[foot], hx("shadow_tint"), 0.25)
    # bande de terre et de gravier au pied (l'eau du toit y rejaillit, l'herbe n'y pousse pas)
    grit = (c.y > py) & (c.y <= py + 1 + (hash2(c.x, 0, seed + 30) > 0.6)) & (c.x >= x0 - 1) & (c.x < x0 + w + 1)
    grit &= c.a == 0
    gcol = np.where((hash2(c.x, c.y, seed + 31) > 0.7)[..., None], hx("dirt_pebble"), hx("dirt_b"))
    c.paint(grit, lit(gcol, np.where(c.y == py + 1, -0.35, -0.1)), 0.5)
    return c


# --- Toits (M1-5) -------------------------------------------------------------------------
#
# Deux formes (Antoine, Q11) :
# - `front` : toit de face, faîtage parallèle à la façade (bâtiments importants : l'auberge) ;
# - `gable` : pignon sur la rue, faîtage perpendiculaire à la façade (les autres maisons).
# Deux matières (notes/Empire § Geberg : « toits végétalisés », pins et mélèzes) :
# - `shingle` : bardeaux de mélèze grisés par le temps, lestés de pierres sur des perches ;
# - `sod` : toit végétalisé, herbe drue et fleurs alpines, retenu par des rondins à l'égout.
# Chaque pan reçoit des coordonnées propres (u le long de l'égout, v de l'égout vers le faîtage,
# en pixels) : une matière se peint de la même façon sur un toit de face ou sur un pan de pignon.

GABLE_PITCH = GABLE_PITCH_DEFAULT  # montée du pignon par pixel de demi-largeur (réglable : `pitch`)
GABLE_DEPTH = 0.6      # profondeur apparente d'une case (vue de dessus inclinée)
OVERHANG = 4           # débord du toit à pignon de chaque côté


def roof_height(spec):
    """Hauteur du toit au-dessus du haut des murs, sans la cheminée."""
    wc, dc = spec["cells"]
    if spec["roof"] == "gable":
        half = wc * CELL / 2 + OVERHANG
        return int(round(half * spec["pitch"] + dc * CELL * GABLE_DEPTH)) + 3
    return dc * 11 + 2


def shingles(c, m, u, v, l0, vmax, seed):
    """Bardeaux de mélèze : rangs de 4 px parallèles à l'égout, bardeaux de largeur inégale.
    Le bas de chaque rang (l'about) prend la lumière, le haut est dans l'ombre de l'about du rang
    supérieur. Bois grisé, quelques bardeaux neufs plus roux, lichen ; mousse près de l'égout."""
    vi = np.floor(v).astype(np.int64)
    row = vi // 4
    r = vi % 4                                   # 0 = about, 3 = sous le rang du dessus
    off = hash2(row, 0, seed) * 9
    wid = 4 + (hash2(row, 1, seed) > 0.5)
    uu = u + off
    sid = row * 1009 + np.floor(uu / wid).astype(np.int64)
    joint = (np.floor(uu) % wid) == 0
    tone = hash2(sid, 2, seed)
    l = l0 + (tone - 0.5) * 0.45 + (r == 0) * 0.22 - (r == 3) * 0.5 - joint * 0.35 + (v / vmax) * 0.12
    rgb = ramp_pick(ramp("shingle", 5), l, c.x, c.y, 0.6)
    fresh = hash2(sid, 3, seed) < 0.025
    rgb = np.where(fresh[..., None], mix(rgb, lit(hx("wood_b"), quant(l * 0.8 - 0.1, c.x, c.y, 3)), 0.6), rgb)
    lich = (noise(u, v, seed + 1, 4) > 0.68) & (r < 3)
    rgb = np.where(lich[..., None], mix(rgb, hx("lichen"), 0.35), rgb)
    moss = noise(u, v, seed + 2, 4) > 0.6 + v / vmax * 0.6
    rgb = np.where(moss[..., None], mix(rgb, hx("moss"), 0.55), rgb)
    c.paint(m, rgb, 3.0 + r * 0.25)


FLOWERS = ("flower_white", "flower_yellow", "flower_blue", "flower_pink")


def sod(c, m, u, v, l0, vmax, seed):
    """Toit végétalisé : herbe drue en touffes (petites cellules éclairées du haut-gauche),
    plus sèche vers le faîtage, fleurs alpines semées par plages."""
    d1, d2, cid, sx, sy = voronoi(c.x * 1.0, c.y * 1.3, 3.0, seed)
    du = (c.x - sx) / 3.0
    dv = (c.y * 1.3 - sy) / 3.0
    gap = (d2 - d1) < 0.45
    l = l0 + 0.05 - (du + dv) * 0.4 + (hash2(cid, 1, seed) - 0.5) * 0.3 - gap * 0.4
    dry = noise(c.x, c.y, seed + 2, 6) * 0.6 + v / vmax * 0.45
    base = np.where((hash2(cid, 2, seed) < 0.5)[..., None], hx("grass_a"), hx("grass_b"))
    base = mix(base, hx("grass_dry"), np.clip(dry - 0.55, 0, 1) * 1.6)
    base = np.where(gap[..., None], hx("grass_clump"), base)
    rgb = lit(base, quant(l, c.x, c.y, 4))
    tip = ~gap & (du + dv < -0.55)
    rgb = np.where(tip[..., None], lit(hx("grass_blade_tip"), np.full(c.x.shape, l0)), rgb)
    patch = noise(c.x, c.y, seed + 3, 7)
    flower = (patch > 0.55) & (hash2(cid, 4, seed) < 0.35) & (np.abs(du) < 0.25) & (np.abs(dv) < 0.25)
    kind = np.floor(noise(c.x, c.y, seed + 5, 9) * 3.99).astype(np.int64)
    for i, name in enumerate(FLOWERS):
        f = flower & (kind == i)
        rgb = np.where(f[..., None], lit(hx(name), np.full(c.x.shape, 0.15 + l0 * 0.5)), rgb)
    c.paint(m, rgb, 3.0 + (~gap) * 1.0 + tip * 0.5)


MATERIALS = {"shingle": shingles, "sod": sod}


def weights(c, x0, w, y, seed):
    """Perche de lestage et ses pierres rondes, posées en travers d'un toit de bardeaux."""
    beam(c, rect(c, x0, y, w, 2), "x", seed, light=0.05)
    x = x0 + 2 + int(hash2(y, 0, seed) * 5)
    k = 0
    while x < x0 + w - 8:
        sw = 5 + int(hash2(k, 1, seed) * 3)
        sh_ = 4 + (hash2(k, 4, seed) > 0.6)
        cx, cy = x + sw / 2 - 0.5, y + 1 - sh_ / 2
        # ombre portée de la pierre sur les bardeaux, en bas à droite
        shadow = (((c.x - cx - 1.5) / (sw / 2)) ** 2 + ((c.y - cy - 1.5) / (sh_ / 2)) ** 2 < 1)
        c.paint(shadow, hx("drop_shadow"), alpha=0.55)
        blob = ((c.x + 0.5 - cx - 0.5) / (sw / 2)) ** 2 + ((c.y + 0.5 - cy - 0.5) / (sh_ / 2)) ** 2 < 1
        du, dv = (c.x - cx) / (sw / 2), (c.y - cy) / (sh_ / 2)
        l = 0.35 - (du + dv) * 0.55 + (hash2(c.x, c.y, seed + k) - 0.5) * 0.15
        base = mix(hx("stone_c"), hx("rock_a"), hash2(k, 2, seed))
        c.paint(blob, lit(base, quant(l, c.x, c.y, 4)), 5.5 - (du * du + dv * dv))
        x += sw + 3 + int(hash2(k, 3, seed) * 8)
        k += 1


def chimney(c, cx, foot, seed, h=18, w=9):
    """Cheminée de pierre posée sur le toit : souche en moellons, flanc droit dans l'ombre,
    dalle de couverture, ombre portée sur le toit à droite. `w` et `h` plus grands pour la
    grande cheminée d'une cuisine (M2-4c, Q17)."""
    top = foot - h
    base_sh = rect(c, cx + w, foot - 9, 4, 12) & (c.x - cx - w < (c.y - foot + 9) * 0.4 + 2)
    c.paint(base_sh, hx("drop_shadow"), alpha=0.4)
    stack = rect(c, cx, top, w, h)
    masonry(c, cx, top, w, h, seed)
    c.paint(stack & (c.x >= cx + w - 2), lit(hx("stone_b"), np.full(c.x.shape, -0.45)), 3.0)
    capm = rect(c, cx - 1, top - 2, w + 2, 2)
    c.paint(capm, lit(hx("stone_c"), np.where(c.y == top - 2, 0.35, -0.3)), 6.0)
    c.paint(rect(c, cx + 2, top - 1, w - 4, 1), hx("timber_0"), 5.0)
    return (cx + w // 2, top - 2)     # bouche de la cheminée : la fumée part de là (M1-9)


def roof_front(c, spec, L, seed):
    """Toit de face : un seul pan, de l'égout (bas) au faîtage (haut), rives de chaque côté."""
    x0, w, top = L["x0"] - 5, L["w"] + 10, L["wall_top"]
    eave = top + 3
    rh = L["roof_h"]
    rtop = eave - rh
    # ombre du débord sur le haut du mur
    sh = (c.x >= L["x0"]) & (c.x < L["x0"] + L["w"]) & (c.y > eave) & (c.y <= eave + 4 + (hash2(c.x, 0, seed) > 0.5))
    c.paint(sh, hx("drop_shadow"), alpha=0.45)
    plane = rect(c, x0, rtop, w, eave - rtop + 1)
    u = c.x.astype(np.float64)
    v = (eave - c.y).astype(np.float64)
    MATERIALS[spec["material"]](c, plane, u, v, 0.05, rh, seed)
    if spec["material"] == "shingle":
        for k, frac in enumerate((0.3, 0.68)):
            weights(c, x0 + 3, w - 6, eave - int(frac * rh), seed + 20 + k)
    # rives, bordure d'égout et faîtage
    beam(c, rect(c, x0, rtop, 2, eave - rtop + 1), "y", seed + 3, light=0.15)
    beam(c, rect(c, x0 + w - 2, rtop, 2, eave - rtop + 1), "y", seed + 4, light=-0.25)
    beam(c, rect(c, x0, eave - 1, w, 2), "x", seed + 5, light=-0.2)
    beam(c, rect(c, x0, rtop, w, 3), "x", seed + 6, light=0.2)
    if spec["chimney"] is not None:
        return chimney(c, L["x0"] + spec["chimney"] * CELL + 3, rtop + 9, seed + 7)
    return None


def roof_gable(c, spec, L, seed):
    """Toit à pignon sur la rue : deux pans vus de dessus (gauche au soleil, droit à l'ombre),
    séparés par le faîtage qui fuit vers l'arrière ; devant, le pignon en planches sous les rives."""
    wc, dc = spec["cells"]
    xl, xr = L["x0"] - OVERHANG, L["x0"] + L["w"] + OVERHANG
    xc = (xl + xr) / 2
    half = (xr - xl) / 2
    y0 = L["wall_top"]                          # égout : haut des murs
    rise = half * spec["pitch"]
    depth = dc * CELL * GABLE_DEPTH
    px = c.x + 0.5
    s = np.clip(1 - np.abs(px - xc) / half, 0, 1)   # 0 à l'égout, 1 au faîtage
    yf = y0 - rise * s                              # rive avant
    yb = yf - depth                                 # rive arrière (silhouette)
    inx = (c.x >= xl) & (c.x < xr)
    left = px < xc
    plane = inx & (c.y >= np.floor(yb)) & (c.y <= yf + 2)
    u = (yf - c.y)
    v = s * half * 1.3
    paint = MATERIALS[spec["material"]]
    paint(c, plane & left, u, v, 0.2, half * 1.3, seed)
    paint(c, plane & ~left, u, v, -0.5, half * 1.3, seed + 1)
    # faîtage : le pan à l'ombre commence par une ligne plus sombre
    ridge = plane & ~left & (px - xc < 1.5)
    c.rgb[ridge] = mix(c.rgb[ridge], hx("shadow_tint"), 0.3)
    if spec["material"] == "sod":
        # rondins qui retiennent la terre à l'égout, de chaque côté
        beam(c, inx & (c.x < xl + 2) & (c.y >= yb - 1) & (c.y <= yf + 2), "y", seed + 2, light=0.1)
        beam(c, inx & (c.x >= xr - 2) & (c.y >= yb - 1) & (c.y <= yf + 2), "y", seed + 3, light=-0.3)
        # brins d'herbe qui dépassent de la silhouette
        blade = inx & (c.x > xl + 1) & (c.x < xr - 2) & (c.y < np.floor(yb)) & (c.y >= np.floor(yb) - 2)
        blade &= hash2(c.x, 0, seed + 4) < np.where(c.y == np.floor(yb) - 1, 0.45, 0.15)
        c.paint(blade, lit(hx("grass_blade_tip"), np.where(left, 0.1, -0.3)), 4.5)
    else:
        beam(c, inx & (np.abs(px - xc) < 1.6) & (c.y >= yb) & (c.y <= yf), "y", seed + 2, light=0.0)
        c.paint(inx & (c.y >= np.floor(yb)) & (c.y < np.floor(yb) + 1), lit(hx("timber_1"), np.full(c.x.shape, -0.2)), 3.0)
    # pignon : planches verticales sous les rives, ombre du débord en haut, lucarne d'aération
    x0, w = L["x0"], L["w"]
    gable = (c.x >= x0) & (c.x < x0 + w) & (c.y > yf + 2) & (c.y < y0)
    board = np.floor((c.x - x0) / 3)
    base = mix(hx("wood_a"), hx("wood_b"), hash2(board, 0, seed + 5) * 0.8)
    grain = noise(c.x * 3, c.y * 0.3, seed + 6, 1.5)
    groove = ((c.x - x0) % 3 == 2)
    l = -0.05 + (grain - 0.5) * 0.35 - groove * 0.4 + ((c.x - x0) % 3 == 0) * 0.12
    l = l - (c.y <= yf + 6) * 0.45
    c.paint(gable, lit(base, quant(l, c.x, c.y, 4)), 2.5 - groove * 0.4)
    vx, vy = int(round(xc)) - 3, int(round(y0 - rise * 0.55))
    c.paint(rect(c, vx - 1, vy - 1, 8, 9), lit(hx("timber_2"), np.where(c.y == vy - 1, 0.2, -0.1)), 3.2)
    vent = rect(c, vx, vy, 6, 7)
    slat = vent & ((c.y - vy) % 2 == 0)
    c.paint(vent, hx("timber_0"), 1.0)
    c.paint(slat, lit(hx("wood_b"), np.where(c.y == vy, -0.5, 0.0)), 1.8)
    # rives avant (planches de rive) et croix de faîtage
    verge = inx & (c.y >= yf) & (c.y <= yf + 2)
    beam(c, verge & left, "d", seed + 7, light=0.15)
    beam(c, verge & ~left, "d", seed + 8, light=-0.15)
    ax, ay = xc, y0 - rise
    cross = line_mask(c, ax - 5, ay + 3, ax + 3, ay - 5, 2.2) | line_mask(c, ax + 5, ay + 3, ax - 3, ay - 5, 2.2)
    beam(c, cross, "d", seed + 9, light=0.05)
    if spec["chimney"] is not None:
        cx = x0 + spec["chimney"] * CELL + 3
        sx = np.clip(1 - abs(cx + 4.5 - xc) / half, 0, 1)
        cw, chh = (13, 24) if spec["big_chimney"] else (9, 18)
        return chimney(c, cx, int(round(y0 - rise * sx - depth * 0.55)) + 3, seed + 10, h=chh, w=cw)
    return None


def roof(spec, L):
    """Toit : une image à part des murs, que le jeu efface quand le héros passe derrière."""
    seed = spec["seed"] + 500
    c = Canvas(L["cw"], L["ch"])
    if spec["lean_to"][1]:
        lean_to_roof(c, spec, L, seed + 40)     # sous le débord du toit principal
    if spec["roof"] == "gable":
        mouth = roof_gable(c, spec, L, seed)
    else:
        mouth = roof_front(c, spec, L, seed)
    return c, mouth

def build():
    entries = {}
    for name, spec in BUILDINGS.items():
        L = layout(spec)
        c, lights = walls(spec, L)
        c.save(f"buildings/{name}.png", k=1.5)
        r, mouth = roof(spec, L)
        r.save(f"buildings/{name}_roof.png", k=1.5)
        ys, xs = np.nonzero(r.a >= 0.99)        # toit opaque (sans les ombres portées)
        px, py = L["pivot"]
        wc, dc = spec["cells"]
        entries[name] = {
            "texture": f"res://assets/buildings/{name}.png",
            "normal": f"res://assets/buildings/{name}_n.png",
            "roof": f"res://assets/buildings/{name}_roof.png",
            "roof_normal": f"res://assets/buildings/{name}_roof_n.png",
            "size": [c.w, c.h],
            "pivot": [px, py],
            "cells": [wc, dc],
            "anchor": [L["ax"], dc - 1],
            # emprise au sol relative au pivot : toutes les cases du bâtiment
            "footprint": [-(L["ax"] * CELL + CELL // 2), -(dc * CELL) + 1, wc * CELL, dc * CELL],
            "roof_kind": spec["roof"],
            "roof_material": spec["material"],
            "construction": spec["construction"],
            # rectangle opaque du toit relatif au pivot : le jeu l'efface si le héros est dessous
            "roof_rect": [int(xs.min()) - px, int(ys.min()) - py, int(xs.max() - xs.min()) + 1,
                          int(ys.max() - ys.min()) + 1],
            "ground": spec["ground"],
            "upper": spec["upper"],
            "storeys": 2 if spec["upper"] else 1,
            "body_cells": spec["body"],
            "lean_to": {"side": spec["lean_to"][0], "cells": spec["lean_to"][1]} if spec["lean_to"][1] else None,
            "wall_height": wall_h(spec),
            "lights": [
                {"offset": [x - px, y - py], "kind": k} for x, y, k in lights
            ],
        }
        if mouth is not None:   # bouche de la cheminée relative au pivot (fumée, M1-9)
            entries[name]["chimney"] = [mouth[0] - px, mouth[1] - py]
    return entries


# --- Catalogue ----------------------------------------------------------------------------
# lit : indices des travées éclairées la nuit ; rez-de-chaussée = 0.., étage = 100..

# roof : « front » (toit de face, bâtiments importants) ou « gable » (pignon sur la rue), Q11.
# material : « shingle » (bardeaux de mélèze lestés de pierres) ou « sod » (toit végétalisé fleuri).

# auberge en complexe (M2-4b, Q17) : corps principal de 11 × 6 cases, assez pour une salle commune
# (comptoir, cheminée, quatre tables) et une cuisine à l'échelle des personnages (DA § Échelle).
# Les travées 0 à 3 sont cachées par l'aile de la cuisine (M2-4c) : pas de lumière derrière.
building("inn", cells=(11, 6), ground="fwfwfdfwfwf", upper="wfwfwfwfwfw", lit=(4, 6, 8, 105, 107, 109),
         roof="front", material="shingle", roof_h=58, chimney=8, seed=7000)
# aile de l'auberge (M2-4b) : dortoir des rouliers à gauche, remise à charrettes (porte charretière) à droite.
building("inn_annex", cells=(6, 4), ground="fdfwCC", upper="wfwfss", lit=(0, 2, 101, 103),
         roof="front", material="shingle", chimney=1, seed=7050, construction="log")
# aile de la cuisine (M2-4c, Q17) : en L, elle avance vers la route devant la gauche de l'auberge ;
# vue par son pignon, pierre et colombages comme le corps principal, grande cheminée de cuisine.
building("inn_kitchen", cells=(4, 4), ground="wfdf", upper="fwwf", lit=(1, 3, 100),
         roof="gable", material="shingle", pitch=0.85, chimney=0, seed=7060, big_chimney=True)
building("house", cells=(4, 3), ground="wdfw", upper="fwwf", lit=(2, 100),
         roof="gable", material="sod", chimney=2, seed=7100)
# construction : « stone » (moellons et colombages, bâtiments riches) ou « log » (tout en madriers), Q11.
building("log_house", cells=(4, 3), ground="fdwf", upper="fwwf", lit=(0, 103),
         roof="gable", material="shingle", chimney=1, seed=7200, construction="log")
# écurie (M2-4c, retour d'Antoine) : tournée, vue par son pignon ; trois stalles en profondeur.
building("stable", cells=(3, 5), ground="wDw", upper="whw", lit=(),
         roof="gable", material="sod", seed=7300, construction="log")
# grange (M1-5c) : porte charretière sur deux travées, étage de fenil en planches à claire-voie.
building("barn", cells=(6, 4), ground="wwCCwd", upper="shsshs", lit=(),
         roof="gable", material="shingle", seed=7400, construction="log")
# village organique (M1-8b) : des maisons de hauteurs et de silhouettes différentes.
# pitch : pente du pignon (0,8 par défaut) ; upper="" : plain-pied ; lean_to : appentis bûcher.
building("cottage", cells=(3, 3), ground="fdw", upper="", lit=(0,),
         roof="gable", material="sod", pitch=1.0, chimney=1, seed=7500, construction="log")
building("tall_house", cells=(3, 3), ground="wdf", upper="fwf", lit=(2, 101),
         roof="gable", material="shingle", pitch=1.45, chimney=0, seed=7600)
building("shed_house", cells=(6, 3), ground="fwdf", upper="wffw", lit=(3, 102),
         roof="gable", material="sod", pitch=0.7, chimney=2, seed=7700, construction="log",
         lean_to=("r", 2))
building("longhouse", cells=(6, 3), ground="fwfd", upper="", lit=(0, 2),
         roof="gable", material="shingle", pitch=0.55, chimney=1, seed=7800, construction="log",
         lean_to=("l", 2))
# rive du grand lac (M2-3b) : cabane du pêcheur, basse, avec un appentis à droite pour les filets et les rames.
building("fisher_hut", cells=(5, 3), ground="wdf", upper="", lit=(2,),
         roof="gable", material="shingle", pitch=0.9, chimney=0, seed=7850, construction="log",
         lean_to=("r", 2))
