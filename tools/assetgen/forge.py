"""assetgen.forge — version 0.1.0

La forge du maréchal-ferrant (M2-4d, Q17 : « le forgeron pas trop loin pour les fers ») :
une forge ouverte sous un grand toit de bardeaux porté par des poteaux, près du complexe de l'Aberu.

Même convention que props.py : pivot = point de contact au sol, emprise relative au pivot.
Lumière du haut-gauche, ombres froides, ombre portée en bas à droite. Le foyer porte une
lumière (groupe « lamps » du jeu) : il rougeoie au crépuscule et la nuit. La hotte fume.
"""
import numpy as np

from buildings import beam, line_mask, masonry, ramp, ramp_pick, rect
from core import Canvas, hash2, hx, lit, mix, noise, quant
from courtyard import _ellipse, _full, _stones
from props import prop

W, H = 88, 92          # toile
G = 88                 # pied (pivot) : bas du sol de terre battue
EAVE, RIDGE = 30, 4    # égout et faîtage du toit
WALL_FOOT = 58         # pied du mur du fond (le sol de la forge commence dessous)
HEARTH = (6, 34)       # foyer : x de gauche et de droite
HOOD_TOP = 10          # haut du conduit de la hotte (il perce le toit)


@prop("forge", pivot=(44, G), footprint=(-40, -18, 80, 19),
      light={"offset": [-24, -32], "color": "#ff8a3c", "energy": 1.25, "range": 104,
             "glow_offset": [-24, -44], "glow_range": 26},
      chimney=(-24, -(G - HOOD_TOP + 2)))
def forge():
    """Forge ouverte de maréchal-ferrant : mur du fond en planches où pendent fers, tenailles et
    marteaux ; foyer de pierre surmonté d'une hotte qui perce le toit, braises rougeoyantes ;
    grand soufflet de cuir à sa droite ; enclume sur sa souche au milieu ; baquet de trempe ;
    toit de bardeaux à deux pans (faîtage parallèle à la façade) sur quatre poteaux."""
    c = Canvas(W, H)
    c.drop_shadow(48, G - 1, 42, 4)
    # sol de terre battue noirci par la suie et les battitures, sous l'abri
    floor = rect(c, 3, WALL_FOOT, W - 6, G - WALL_FOOT - 1)
    lf = -0.35 + (noise(c.x, c.y, 800, 2.5) - 0.5) * 0.45 - (c.y - WALL_FOOT) * -0.012
    c.paint(floor, lit(mix(hx("dirt_b"), hx("soot"), 0.45), quant(lf, c.x, c.y, 3)), 0.5)
    scale = floor & (hash2(c.x, c.y, 801) > 0.93)
    c.paint(scale, lit(hx("iron"), _full(c, -0.3)), 0.6)
    # mur du fond en planches verticales, dans l'ombre du toit
    x0, x1 = 4, W - 4
    wall = rect(c, x0, EAVE, x1 - x0, WALL_FOOT - EAVE)
    plank = np.floor((c.x - x0) / 5)
    lw = -0.6 + (hash2(plank, 0, 802) - 0.5) * 0.25 - ((c.x - x0) % 5 == 0) * 0.3 + (c.y - EAVE) * 0.012
    lw = lw + (noise(c.x * 2, c.y * 0.3, 803, 1.5) - 0.5) * 0.3
    c.paint(wall, ramp_pick(ramp("timber", 5), lw, c.x, c.y, 0.5), 1.0)
    # suie sur les planches au-dessus et à droite du foyer
    soot = wall & (c.x < HEARTH[1] + 10) & (noise(c.x, c.y, 804, 3) > 0.35 + (c.x - HEARTH[0]) * 0.01)
    c.rgb[soot] = mix(c.rgb[soot], hx("soot"), 0.55)
    # lisse où pendent les outils
    beam(c, rect(c, 40, EAVE + 5, 44, 2), "x", 805, light=-0.3)
    # fers à cheval pendus (U renversés) et outils
    for k, hx0 in enumerate((44, 51, 58)):
        cx, cy = hx0 + 2.5, EAVE + 11
        r = np.hypot((c.x + 0.5 - cx) / 2.6, (c.y + 0.5 - cy) / 3.2)
        shoe = (r <= 1.0) & (r >= 0.45) & (c.y + 0.5 >= cy - 1.5)
        c.paint(shoe, lit(hx("iron"), np.where(c.x + 0.5 < cx, 0.35, -0.25)), 2.0)
        c.paint(rect(c, int(cx), EAVE + 7, 1, 2), lit(hx("iron"), _full(c, -0.4)), 1.8)       # clou
    # tenailles (deux branches croisées) et marteau
    c.paint(line_mask(c, 67, EAVE + 7, 64, EAVE + 21, 1.2), lit(hx("iron"), _full(c, 0.1)), 2.0)
    c.paint(line_mask(c, 67, EAVE + 7, 70, EAVE + 21, 1.2), lit(hx("iron"), _full(c, -0.3)), 2.0)
    beam(c, rect(c, 75, EAVE + 8, 2, 13), "y", 806, light=0.1)                                  # manche
    c.paint(rect(c, 73, EAVE + 7, 6, 3), lit(hx("iron"), np.where(c.y == EAVE + 7, 0.3, -0.2)), 2.4)
    # poteaux du fond
    for px in (x0 + 1, x1 - 4):
        beam(c, rect(c, px, EAVE, 3, WALL_FOOT - EAVE), "y", 807 + px, light=-0.4)

    # --- foyer de pierre et hotte -----------------------------------------------------------
    hx0, hx1 = HEARTH
    table = 42                                       # dessus du foyer (braises), à hauteur de hanche
    foot = 68                                        # pied du foyer, un peu devant le mur
    c.drop_shadow((hx0 + hx1) / 2 + 4, foot, 16, 2.5)
    front = rect(c, hx0, table + 5, hx1 - hx0, foot - table - 5)
    masonry(c, hx0, table + 5, hx1 - hx0, foot - table - 5, 810)
    c.paint(front & (c.x >= hx1 - 2), lit(hx("stone_b"), _full(c, -0.55)), 2.5)
    # bouche du cendrier, en bas de la face
    c.paint(rect(c, hx0 + 10, foot - 9, 8, 5), lit(hx("soot"), _full(c, -0.3)), 1.0)
    c.paint(rect(c, hx0 + 11, foot - 6, 6, 2) & (hash2(c.x, 0, 811) > 0.4), lit(hx("ember_1"), _full(c, 0.0)), 1.2)
    # dessus : dalle de rebord et lit de braises
    c.paint(rect(c, hx0, table, hx1 - hx0, 5), lit(hx("stone_c"), np.where(c.y == table, 0.35, 0.0)), 3.5)
    bed = _ellipse(c, (hx0 + hx1) / 2, table + 2.5, 8.5, 2.4)
    heat = 1 - np.hypot((c.x + 0.5 - (hx0 + hx1) / 2) / 8.5, (c.y + 0.5 - table - 2.5) / 2.4)
    heat = heat + (hash2(c.x, c.y, 812) - 0.5) * 0.5
    c.paint(bed, ramp_pick(ramp("ember", 4), np.clip(heat * 2.2 - 0.6, -1, 1), c.x, c.y, 0.8), 3.0)
    coal = bed & (hash2(c.x // 2, c.y, 813) > 0.72)
    c.paint(coal, lit(hx("soot"), _full(c, 0.1)), 3.2)
    # hotte de pierre enduite, en pyramide, puis conduit qui monte à travers le toit
    t = np.clip((c.y + 0.5 - (table - 18)) / 18, 0, 1)          # 0 en haut, 1 au bord de la hotte
    half_hood = 4 + t * 11
    hood = (c.y >= table - 18) & (c.y < table - 2) & (np.abs(c.x + 0.5 - (hx0 + hx1) / 2) <= half_hood)
    lh = 0.15 - (c.x + 0.5 - (hx0 + hx1) / 2) / 12 * 0.5 + (noise(c.x, c.y, 814, 2) - 0.5) * 0.3
    c.paint(hood, lit(mix(hx("plaster_b"), hx("soot"), 0.35 + t * 0.3), quant(lh, c.x, c.y, 4)), 4.5)
    c.paint(rect(c, hx0 + 1, table - 3, hx1 - hx0 - 2, 2), lit(hx("timber_1"), np.where(c.y == table - 3, 0.2, -0.3)), 4.6)
    flue = rect(c, (hx0 + hx1) // 2 - 4, HOOD_TOP, 9, table - 18 - HOOD_TOP + 1)
    masonry(c, (hx0 + hx1) // 2 - 4, HOOD_TOP, 9, table - 18 - HOOD_TOP + 1, 815)
    c.paint(flue & (c.x >= (hx0 + hx1) // 2 + 3), lit(hx("stone_b"), _full(c, -0.5)), 3.0)

    # --- soufflet de cuir, accroché à droite du foyer ------------------------------------------
    bx0, by = hx1 + 1, 46
    tt = np.clip((c.x + 0.5 - bx0) / 15, 0, 1)                  # 0 à la buse, 1 au bout large
    bel = (c.x >= bx0) & (c.x < bx0 + 15) & (np.abs(c.y + 0.5 - by) <= 1 + tt * 4.5)
    pleat = ((c.x - bx0) % 4 == 3)
    lb = 0.15 - (c.y + 0.5 - by) * 0.12 - pleat * 0.35
    c.paint(bel, lit(hx("leather_dark"), quant(lb, c.x, c.y, 3)), 3.0)
    c.paint(rect(c, bx0 + 13, by - 6, 3, 13), lit(hx("wood_a"), _full(c, 0.0) + (c.x == bx0 + 13) * 0.3), 3.4)
    c.paint(rect(c, bx0 - 2, by - 1, 3, 2), lit(hx("iron"), _full(c, 0.1)), 3.2)                # buse
    beam(c, line_mask(c, bx0 + 14, by - 6, bx0 + 20, EAVE + 1, 1.6), "d", 816, light=-0.1)  # perche

    # --- enclume sur sa souche, au milieu ------------------------------------------------------
    ax = 54
    stump = rect(c, ax - 5, G - 15, 11, 10)
    ls = -0.1 - (c.x + 0.5 - ax) / 6 * 0.5 + (noise(c.x * 3, c.y * 0.4, 817, 1.5) - 0.5) * 0.4
    c.paint(stump, ramp_pick(ramp("bark", 5), ls, c.x, c.y, 0.6), 3.0)
    c.paint(rect(c, ax - 5, G - 15, 11, 2), lit(hx("wood_light"), np.where(c.y == G - 15, 0.3, 0.0)), 3.5)
    c.drop_shadow(ax + 3, G - 5, 8, 2)
    top = G - 22
    body = (rect(c, ax - 6, top, 13, 3) | rect(c, ax - 2, top + 3, 5, 3) | rect(c, ax - 4, top + 6, 9, 2))
    horn = (c.y >= top) & (c.y < top + 2 + (c.x > ax - 10)) & (c.x >= ax - 11) & (c.x < ax - 6)
    la = np.where(c.y == top, 0.45, -0.15) - (c.x + 0.5 - ax) * 0.03
    c.paint(body | horn, lit(hx("iron"), quant(la, c.x, c.y, 3)), 5.0)
    c.paint(rect(c, ax + 6, top, 1, 3), lit(hx("iron"), _full(c, -0.5)), 4.8)
    # un fer posé sur la table de l'enclume, encore rouge
    c.paint(rect(c, ax - 1, top - 1, 4, 1), lit(hx("ember_2"), _full(c, 0.0)), 5.2)

    # --- baquet de trempe -----------------------------------------------------------------------
    tx, tw = 66, 14
    tub = rect(c, tx, G - 14, tw, 10)
    stave = np.floor((c.x - tx) / 3)
    lt = 0.2 - (c.x + 0.5 - tx) / tw * 0.6 + (hash2(stave, 0, 818) - 0.5) * 0.2 - ((c.x - tx) % 3 == 0) * 0.25
    c.paint(tub, lit(mix(hx("wood_a"), hx("wood_dark"), 0.3), quant(lt, c.x, c.y, 3)), 3.0)
    c.paint(tub & ((c.y == G - 12) | (c.y == G - 7)), lit(hx("iron"), _full(c, -0.1)), 3.2)
    c.paint(rect(c, tx + 1, G - 16, tw - 2, 2), lit(hx("water_deep"), _full(c, -0.2)), 3.0)
    c.paint(rect(c, tx, G - 17, tw, 1), lit(hx("wood_a"), _full(c, 0.25)), 3.3)
    c.drop_shadow(tx + tw / 2 + 3, G - 4, 8, 2)

    # --- poteaux de devant, du sol à l'égout --------------------------------------------------
    for px in (1, W - 5):
        beam(c, rect(c, px, EAVE, 4, G - 2 - EAVE), "y", 820 + px, light=0.1 if px < 40 else -0.25)
        c.paint(rect(c, px - 1, G - 4, 6, 4), lit(hx("stone_b"), _full(c, -0.1) + (c.x < px) * 0.3), 3.0)

    # --- toit de bardeaux, du faîtage à l'égout, débord sur les côtés ----------------------------
    t = (c.y + 0.5 - RIDGE) / (EAVE - RIDGE)
    half = 41 + t * 3
    roof = (c.y >= RIDGE) & (c.y < EAVE) & (np.abs(c.x + 0.5 - W / 2) <= half)
    roof = roof & ~flue
    row = np.floor((c.y - RIDGE) / 3)
    off = (row % 2) * 2
    lr = 0.15 - t * 0.2 - ((c.y - RIDGE) % 3 == 2) * 0.4 + (hash2((c.x + off) // 4, row, 830) - 0.5) * 0.35
    c.paint(roof, ramp_pick(ramp("shingle", 5), quant(lr, c.x, c.y, 4), c.x, c.y, 0.6), 6.0)
    sootr = roof & (c.x > (hx0 + hx1) // 2 + 4) & (c.x < (hx0 + hx1) // 2 + 16) & (noise(c.x, c.y, 831, 3) > 0.5)
    c.rgb[sootr] = mix(c.rgb[sootr], hx("soot"), 0.35)
    moss = roof & (t > 0.65) & (noise(c.x, c.y, 832, 3.0) > 0.64)
    c.rgb[moss] = mix(c.rgb[moss], hx("moss"), 0.45)
    for k in range(5):
        sx, sy = 36 + k * 11 + int(hash2(k, 0, 833) * 4), RIDGE + 6 + int(hash2(k, 1, 833) * 9)
        st = ((c.x + 0.5 - sx) / 2.5) ** 2 + ((c.y + 0.5 - sy) / 1.6) ** 2 <= 1
        c.paint(st & roof, lit(hx("stone_a"), 0.3 - (c.y - sy) * 0.3 - (c.x - sx) * 0.1), 6.5)
    rim = roof & (np.abs(c.x + 0.5 - W / 2) > half - 1.5)
    c.paint(rim, lit(hx("timber_1"), np.where(c.x < W / 2, 0.1, -0.3)), 5.5)
    c.paint(rect(c, 2, RIDGE - 1, W - 4, 2) & ~flue, lit(hx("timber_2"), _full(c, 0.3) - (c.y == RIDGE) * 0.3), 6.5)
    beam(c, rect(c, 0, EAVE, W, 2), "x", 834, light=0.05)
    for k in range(10):
        rx = 5 + k * 8
        c.paint(rect(c, rx, EAVE + 2, 3, 2), lit(hx("wood_light"), np.where(c.y == EAVE + 2, 0.1, -0.3)), 4.0)
    # le conduit passe devant le faîtage : solin de pierre au pied, chapeau en haut
    c.paint(rect(c, (hx0 + hx1) // 2 - 5, HOOD_TOP - 2, 11, 2), lit(hx("stone_c"), np.where(c.y == HOOD_TOP - 2, 0.3, -0.1)), 4.0)
    return c
