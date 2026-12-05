"""assetgen.village — version 0.1.0

Props de l'entrée du village de Crest-Ogel (M1-8) : lavoir couvert, potager, clôture de piquets.

Même convention que props.py : pivot = point de contact au sol, emprise relative au pivot.
Lumière du haut-gauche, ombres froides, ombre portée en bas à droite.
"""
import numpy as np

from buildings import beam, ramp, ramp_pick, rect
from core import Canvas, hash2, hx, lit, mix, noise, quant
from courtyard import _full, _stones
from props import prop


# --- Lavoir couvert ---------------------------------------------------------------------------

@prop("wash_house", pivot=(36, 57), footprint=(-32, -16, 64, 17))
def wash_house():
    """Lavoir couvert : grand bassin de pierre plein d'eau, pierres à laver inclinées sur le
    devant, toit de bardeaux à deux pans (faîtage parallèle à la façade) porté par quatre poteaux
    de mélèze ; un tuyau de bois verse l'eau à gauche, du linge sèche sur le rebord."""
    c = Canvas(72, 60)
    x0, x1 = 6, 66                                   # bords du bassin
    rim, wtop, face, bot = 32, 35, 44, 56            # dessus du rebord, eau, face avant, pied
    eave, ridge = 20, 3                              # égout et faîtage du toit
    c.drop_shadow(40, bot, 34, 4)
    # ombre du toit au sol, sous l'auvent (derrière le bassin)
    # mur du fond en planches verticales, dans l'ombre de l'auvent
    wall = rect(c, x0 + 2, eave, x1 - x0 - 4, rim - eave + 1)
    plank = np.floor((c.x - x0) / 4)
    lw = -0.55 + (hash2(plank, 0, 699) - 0.5) * 0.25 - ((c.x - x0) % 4 == 0) * 0.3 + (c.y - eave) * 0.02
    lw = lw + (noise(c.x * 2, c.y * 0.3, 698, 1.5) - 0.5) * 0.3
    c.paint(wall, ramp_pick(ramp("timber", 5), lw, c.x, c.y, 0.5), 1.0)
    # poteaux du fond (vus entre l'égout et le rebord)
    for px in (x0 + 4, x1 - 7):
        beam(c, rect(c, px, eave, 3, rim - eave + 1), "y", 700 + px, light=-0.35)
    # bassin : face avant en pierres, rebord de dalles, eau
    front = rect(c, x0, face, x1 - x0, bot - face)
    _stones(c, front, 701, l0=-0.05 - (c.y - face) / (bot - face) * 0.25, cs=5.0)
    damp = front & (c.y >= bot - 4) & (noise(c.x, c.y, 702, 2.5) > 0.42)
    c.rgb[damp] = mix(c.rgb[damp], hx("moss"), 0.55)
    c.paint(front & (c.x == x1 - 1), lit(hx("stone_b"), _full(c, -0.55)), 2.5)
    # pierres à laver : dalles inclinées vers l'eau, sur le rebord avant
    slope = rect(c, x0, face - 4, x1 - x0, 4)
    slab = np.floor((c.x - x0) / 7.5)
    ls = 0.45 - (c.y - (face - 4)) * 0.12 + (hash2(slab, 0, 703) - 0.5) * 0.25 - (((c.x - x0) % 7.5) < 1) * 0.45
    c.paint(slope, lit(mix(hx("stone_c"), hx("stone_a"), hash2(slab, 1, 703) * 0.6), quant(ls, c.x, c.y, 4)), 4.0)
    c.paint(rect(c, x0, face - 1, x1 - x0, 1), lit(hx("stone_b"), _full(c, -0.2)), 3.8)
    # rebord du fond et des côtés
    back = rect(c, x0, rim, x1 - x0, wtop - rim)
    lb = 0.3 - (c.y - rim) * 0.1 + (hash2(c.x // 6, 0, 704) - 0.5) * 0.2 - ((c.x - x0) % 6 == 0) * 0.35
    c.paint(back, lit(hx("stone_c"), quant(lb, c.x, c.y, 4)), 4.5)
    sides = (rect(c, x0, wtop, 3, face - 4 - wtop) | rect(c, x1 - 3, wtop, 3, face - 4 - wtop))
    c.paint(sides, lit(hx("stone_a"), np.where(c.x < 36, 0.3, -0.3)), 4.5)
    # eau : bord intérieur dans l'ombre, reflets, ronds sous le filet
    water = rect(c, x0 + 3, wtop, x1 - x0 - 6, face - 4 - wtop)
    wl = -0.15 - (c.y - wtop) * 0.06
    c.paint(water, lit(mix(hx("water_mid"), hx("water_deep"), (c.y - wtop) / 6), quant(wl, c.x, c.y, 3)), 3.0)
    c.paint(rect(c, x0 + 3, wtop, x1 - x0 - 6, 1), lit(hx("stone_b"), _full(c, -0.55)), 3.1)
    glint = water & (((c.y == wtop + 2) & (hash2(c.x // 3, 0, 710) > 0.72)) | ((c.y == wtop + 4) & (hash2(c.x // 2, 1, 710) > 0.85))) & (c.x > x0 + 12)
    c.paint(glint, hx("water_glint"), 3.0)
    ripple = water & (np.abs(np.hypot(c.x + 0.5 - (x0 + 8), (c.y + 0.5 - wtop - 2.5) * 2) - 2.5) < 0.6)
    c.paint(ripple, lit(hx("water_light"), _full(c, 0.0)), 3.0)
    # linge étendu sur le rebord avant, à droite : un drap plié qui pend sur la face
    lx = x1 - 22
    cloth = rect(c, lx, face - 4, 10, 4) | (rect(c, lx + 1, face, 8, 6) & ~((c.y >= face + 4) & (c.x == lx + 1)))
    lc = 0.35 - (c.y - face + 4) * 0.06 - ((c.x - lx) % 3 == 2) * 0.2
    c.paint(cloth, lit(hx("linen"), quant(lc, c.x, c.y, 3)), 4.2)
    # battoir posé sur la pierre, à gauche du linge
    c.paint(rect(c, lx - 7, face - 3, 5, 2), lit(hx("wood_light"), _full(c, 0.1)), 4.3)
    c.paint(rect(c, lx - 9, face - 2, 2, 1), lit(hx("wood_a"), _full(c, -0.1)), 4.3)
    # poteaux de devant, du sol à l'égout
    for px in (x0 + 1, x1 - 4):
        beam(c, rect(c, px, eave, 3, bot - eave), "y", 705 + px, light=0.1 if px < 36 else -0.2)
        c.paint(rect(c, px - 1, bot - 3, 5, 3), lit(hx("stone_b"), _full(c, -0.1) + (c.x < px) * 0.3), 3.0)  # dé de pierre
    # tuyau de bois : arrive par la gauche, sous l'auvent, verse dans le bassin
    beam(c, rect(c, 0, rim - 6, x0 + 10, 3), "x", 707, light=0.1)
    c.paint(rect(c, x0 + 9, rim - 4, 1, 1), lit(hx("water_deep"), _full(c, -0.4)), 3.0)
    c.paint(rect(c, x0 + 9, rim - 3, 1, wtop - rim + 4), lit(hx("water_light"), _full(c, 0.15)), 4.0)
    c.paint(rect(c, x0 + 9, rim - 2, 1, wtop - rim + 3) & (c.y % 3 == 0), hx("water_glint"), 4.0)
    # toit : pan avant en bardeaux, du faîtage à l'égout, débord sur les côtés
    t = (c.y + 0.5 - ridge) / (eave - ridge)
    half = 31 + t * 5
    roof = (c.y >= ridge) & (c.y < eave) & (np.abs(c.x + 0.5 - 36) <= half)
    row = np.floor((c.y - ridge) / 3)
    off = (row % 2) * 2
    lr = 0.15 - t * 0.2 - ((c.y - ridge) % 3 == 2) * 0.4 + (hash2((c.x + off) // 4, row, 708) - 0.5) * 0.35
    c.paint(roof, ramp_pick(ramp("shingle", 5), quant(lr, c.x, c.y, 4), c.x, c.y, 0.6), 6.0)
    # pierres de lest sur les bardeaux
    for k in range(5):
        sx, sy = 10 + k * 12 + int(hash2(k, 0, 709) * 5), ridge + 5 + int(hash2(k, 1, 709) * 7)
        st = ((c.x + 0.5 - sx) / 2.5) ** 2 + ((c.y + 0.5 - sy) / 1.6) ** 2 <= 1
        c.paint(st & roof, lit(hx("stone_a"), 0.3 - (c.y - sy) * 0.3 - (c.x - sx) * 0.1), 6.5)
    # rives, faîtage et planche d'égout
    rim_m = roof & (np.abs(c.x + 0.5 - 36) > half - 1.5)
    c.paint(rim_m, lit(hx("timber_1"), np.where(c.x < 36, 0.1, -0.3)), 5.5)
    c.paint(rect(c, 5, ridge - 1, 62, 2), lit(hx("timber_2"), _full(c, 0.3) - (c.y == ridge) * 0.3), 6.5)
    c.paint(roof & (c.y == eave - 1), lit(hx("timber_0"), _full(c, -0.45)), 5.0)
    return c


# --- Potager ----------------------------------------------------------------------------------

def _blob(c, cx, cy, rx, ry):
    return ((c.x + 0.5 - cx) / rx) ** 2 + ((c.y + 0.5 - cy) / ry) ** 2 <= 1


@prop("vegetable_patch", pivot=(24, 32), footprint=(-22, -14, 44, 15), solid=False)
def vegetable_patch():
    """Planche de potager de 3 × 2 cases : terre bêchée sombre bordée de planches, trois rangs
    (choux, poireaux, salades) et quelques mauvaises herbes. On marche entre les rangs."""
    c = Canvas(48, 34)
    x0, x1, y0, y1 = 1, 47, 6, 32
    # bordure de planches, à peine surélevée
    border = rect(c, x0, y0, x1 - x0, y1 - y0) & ~rect(c, x0 + 2, y0 + 2, x1 - x0 - 4, y1 - y0 - 4)
    c.paint(border, ramp_pick(ramp("timber", 5), np.where((c.y < y0 + 2) | (c.x < x0 + 2), 0.2, -0.35)
                              + (noise(c.x * 0.3, c.y * 0.3, 720, 1.5) - 0.5) * 0.4, c.x, c.y, 0.6), 1.5)
    soil = rect(c, x0 + 2, y0 + 2, x1 - x0 - 4, y1 - y0 - 4)
    furrow = ((c.y - y0 - 2) % 8 >= 6)
    ls = -0.3 + (noise(c.x, c.y, 721, 2) - 0.5) * 0.5 - furrow * 0.3
    c.paint(soil, lit(mix(hx("dirt_b"), hx("wood_dark"), 0.45), quant(ls, c.x, c.y, 3)), 0.8 - furrow * 0.4)
    clod = soil & (hash2(c.x, c.y, 722) > 0.9)
    c.rgb[clod] = lit(hx("dirt_a"), _full(c, 0.1))[clod]
    # rang 1 : choux (boules de feuilles bleu-vert, nervures claires)
    for k in range(5):
        cx, cy = x0 + 7 + k * 8.5, y0 + 6
        m = _blob(c, cx, cy, 3.6, 2.8)
        l = 0.35 - (c.x + 0.5 - cx) * 0.12 - (c.y + 0.5 - cy) * 0.18
        c.paint(m, lit(mix(hx("spruce_4"), hx("water_shallow"), 0.35), quant(l, c.x, c.y, 4)), 2.5)
        c.paint(m & (np.abs(c.x + 0.5 - cx) < 0.6) & (c.y + 0.5 < cy), lit(hx("water_shallow"), _full(c, 0.45)), 2.7)
        c.paint(_blob(c, cx + 1.5, cy + 2.2, 3.2, 1.0) & soil & ~m, hx("drop_shadow"), alpha=0.35)
    # rang 2 : poireaux (feuilles fines, dressées, pied blanc)
    for k in range(10):
        px = x0 + 5 + k * 4 + int(hash2(k, 0, 723) * 2)
        py = y0 + 15
        stem = rect(c, px, py - 1, 1, 2)
        c.paint(stem, lit(hx("linen"), _full(c, 0.0)), 2.0)
        for dx, h in ((-1, 4), (0, 6), (1, 5)):
            blade = (c.x == px + dx) & (c.y < py - 1) & (c.y >= py - 1 - h + abs(dx))
            c.paint(blade, ramp_pick(ramp("leaf", 6), _full(c, 0.4 - dx * 0.3), c.x, c.y, 0.4), 3.0)
    # rang 3 : salades (rosettes vert tendre)
    for k in range(6):
        cx, cy = x0 + 6 + k * 7.2, y0 + 22
        m = _blob(c, cx, cy, 2.8, 2.1)
        l = 0.6 - (c.x + 0.5 - cx) * 0.15 - (c.y + 0.5 - cy) * 0.2
        c.paint(m, ramp_pick(ramp("leaf", 6), quant(l, c.x, c.y, 3), c.x, c.y, 0.5), 2.0)
        c.paint(m & ((c.x + c.y) % 3 == 0), lit(hx("leaf_5"), _full(c, 0.4)), 2.1)
    # quelques mauvaises herbes et un outil planté au bout
    weed = soil & (hash2(c.x, c.y, 724) > 0.975) & ~furrow
    c.paint(weed, lit(hx("grass_b"), _full(c, 0.1)), 1.5)
    beam(c, rect(c, x1 - 4, 0, 2, y0 + 8), "y", 725, light=0.05)          # manche de bêche
    c.paint(rect(c, x1 - 5, y0 + 8, 4, 4), lit(hx("iron"), np.where(c.x < x1 - 3, 0.25, -0.15)), 2.0)
    return c


# --- Clôture de piquets ------------------------------------------------------------------------

@prop("fence", pivot=(8, 21), footprint=(-8, -3, 16, 4))
def fence():
    """Une case de clôture de jardin : piquets de mélèze fendus, pointus, de hauteurs inégales,
    tenus par deux lisses. Raccordable : des cases côte à côte forment une clôture continue."""
    c = Canvas(16, 24)
    base = 21
    c.paint((c.y >= base - 1) & (c.y < base + 2), hx("drop_shadow"), alpha=0.3)
    # lisses (derrière les piquets), sur toute la largeur
    for ly in (base - 13, base - 6):
        beam(c, rect(c, 0, ly, 16, 2), "x", 730 + ly, light=-0.1)
    # piquets : 4 par case, pointe en biseau, sommets inégaux mais réguliers d'une case à l'autre
    for k, px in enumerate((1, 5, 9, 13)):
        top = base - 17 + int(hash2(k, 0, 731) * 3)
        stake = rect(c, px, top + 1, 3, base - top - 1)
        tip = (c.y == top) & (c.x == px + 1)
        m = stake | tip
        beam(c, m, "y", 732 + k, light=0.0)
        c.paint(rect(c, px, base - 2, 3, 2), lit(hx("timber_0"), _full(c, -0.35)), 3.0)   # pied humide
    return c
