"""assetgen.courtyard — version 0.3.0

Props de la cour de l'auberge (M1-6) : puits, abreuvoir, bottes de foin, banc,
enseigne sur poteau, charrette, muret de pierre sèche ; coffre qui s'ouvre (M2-4) ;
auvent sur poteaux devant une façade (M2-4c).

Même convention que props.py : pivot = point de contact au sol, emprise relative au pivot.
Lumière du haut-gauche, ombres froides, ombre portée en bas à droite.
"""
import numpy as np

from buildings import beam, line_mask, ramp, ramp_pick, rect
from core import Canvas, hash2, hx, lit, mix, noise, quant, voronoi
from props import prop


def _full(c, v):
    return np.full(c.x.shape, float(v))


def _stones(c, mask, seed, l0=0.0, cs=4.5, sx=1.0, sy=1.3, hgt0=2.5):
    """Pierres irrégulières (Voronoï aplati) dans un masque, joints sombres, arête haut-gauche claire."""
    d1, d2, cid, px, py = voronoi(c.x * sx, c.y * sy, cs, seed)
    joint = (d2 - d1) < 0.9
    u, v = (c.x * sx - px) / cs, (c.y * sy - py) / cs
    base = np.where((hash2(cid, 1, seed) < 0.4)[..., None], hx("stone_a"),
                    np.where((hash2(cid, 2, seed) < 0.5)[..., None], hx("stone_b"), hx("stone_c")))
    l = l0 - (u + v) * 0.5 + (hash2(cid, 3, seed) - 0.5) * 0.3
    rgb = lit(base, quant(l, c.x, c.y, 4))
    rgb = np.where(joint[..., None], lit(hx("mortar"), _full(c, -0.1)), rgb)
    hgt = np.where(joint, hgt0 - 1, hgt0 + np.sqrt(np.clip(1 - (u * u + v * v), 0, 1)))
    c.paint(mask, rgb, hgt)
    return joint


def _straw(c, mask, seed, l, hgt, along="x"):
    """Paille : brins fins dans le sens `along`, rampe straw_0 à straw_3, quelques brins clairs."""
    if along == "x":
        g = noise(c.x * 0.35, c.y * 2.5, seed, 1.2)
    else:
        g = noise(c.x * 2.5, c.y * 0.35, seed, 1.2)
    ll = l + (g - 0.5) * 0.8 + (hash2(c.x, c.y, seed + 1) > 0.93) * 0.4
    c.paint(mask, ramp_pick(ramp("straw", 4), ll, c.x, c.y, 0.45), hgt)


def _ellipse(c, cx, cy, rx, ry):
    return ((c.x + 0.5 - cx) / rx) ** 2 + ((c.y + 0.5 - cy) / ry) ** 2 <= 1


# --- Puits ------------------------------------------------------------------------------------

@prop("well", pivot=(19, 47), footprint=(-14, -9, 28, 10))
def well():
    """Puits de pierre : margelle ronde en moellons, eau sombre au fond, deux poteaux de mélèze,
    treuil à manivelle, corde et seau, petit toit de bardeaux à deux pans."""
    c = Canvas(40, 50)
    cx, top, rx, ry, hw = 19.5, 31, 14, 6, 12      # centre, haut de la margelle, rayons, hauteur du mur
    c.drop_shadow(cx + 4, top + hw + 3, rx + 2, ry)
    # mur de la margelle : cylindre vu de trois-quarts
    dx = (c.x + 0.5 - cx) / rx
    inside_x = np.abs(dx) <= 1
    yo = np.sqrt(np.clip(1 - dx * dx, 0, 1)) * ry
    wall = inside_x & (c.y >= top + yo - 0.5) & (c.y < top + yo + hw)
    _stones(c, wall, 610, l0=0.05 - (c.y - top) / hw * 0.25)
    # cylindre : le côté droit tourne le dos à la lumière
    shade = wall & (dx > 0.15)
    c.rgb[shade] = lit(c.rgb[shade], np.clip(dx[shade] * 0.55, 0, 1) * -1)
    lite = wall & (dx < -0.4)
    c.rgb[lite] = lit(c.rgb[lite], np.clip(-dx[lite] - 0.4, 0, 1) * 0.5)
    # pied humide
    damp = wall & (c.y >= top + yo + hw - 3) & (noise(c.x, c.y, 611, 2.5) > 0.45)
    c.rgb[damp] = mix(c.rgb[damp], hx("moss"), 0.5)
    # margelle : anneau de pierres de taille, eau au fond
    ring = _ellipse(c, cx, top, rx, ry)
    hole = _ellipse(c, cx, top + 0.5, rx - 3, ry - 2)
    ang = np.arctan2((c.y + 0.5 - top) / ry, (c.x + 0.5 - cx) / rx)
    blk = np.floor((ang + np.pi) / (2 * np.pi) * 11)
    seam = np.abs(((ang + np.pi) / (2 * np.pi) * 11) - np.round((ang + np.pi) / (2 * np.pi) * 11)) < 0.07
    lr = 0.3 - ((c.y - top) / ry) * 0.25 - ((c.x - cx) / rx) * 0.2 + (hash2(blk, 0, 612) - 0.5) * 0.25 - seam * 0.5
    c.paint(ring & ~hole, lit(mix(hx("stone_c"), hx("stone_a"), hash2(blk, 1, 612) * 0.7), quant(lr, c.x, c.y, 4)), 5.0)
    # fond : pierre dans l'ombre en haut, eau noire et un reflet de ciel
    inner_wall = hole & (c.y < top - 0.5)
    c.paint(hole, lit(hx("water_deep"), _full(c, -0.75)), 0.5)
    c.paint(inner_wall, lit(hx("stone_b"), _full(c, -0.6)), 1.0)
    glint = hole & (c.y == top + 1) & (c.x >= cx - 4) & (c.x < cx - 1)
    c.paint(glint, lit(hx("water_light"), _full(c, -0.2)), 0.6)
    # poteaux de mélèze posés sur la margelle
    px0, px1, pt = int(cx - rx + 2), int(cx + rx - 4), 9
    for px in (px0, px1):
        beam(c, rect(c, px, pt, 3, top - pt + 1), "y", 613 + px, light=0.1 if px == px0 else -0.25)
    # treuil : rondin entre les poteaux, corde enroulée, manivelle à droite
    ty = 15
    drum = rect(c, px0 + 3, ty, px1 - px0 - 3, 4)
    beam(c, drum, "x", 615, light=0.05)
    rope = drum & ((c.x - px0) % 2 == 0) & (c.x > cx - 4) & (c.x < cx + 4)
    c.paint(rope, lit(hx("reed_dry"), _full(c, -0.05)), 4.4)
    c.paint(rect(c, px1 + 3, ty + 1, 2, 1) | rect(c, px1 + 4, ty + 1, 1, 4), lit(hx("iron"), _full(c, 0.1)), 4.5)
    # corde qui descend vers le seau, accroché au-dessus du trou
    c.paint(rect(c, int(cx), ty + 4, 1, 6), lit(hx("reed_dry"), _full(c, -0.15)), 4.0)
    bx, by = int(cx) - 3, ty + 10
    bucket = rect(c, bx, by, 7, 6) & ~(rect(c, bx, by + 5, 1, 1) | rect(c, bx + 6, by + 5, 1, 1))
    lb = 0.2 - (c.x - bx) / 7 * 0.6
    c.paint(bucket, lit(mix(hx("wood_a"), hx("wood_b"), hash2(c.x // 2, 0, 616)), quant(lb, c.x, c.y, 3)), 3.5)
    c.paint(bucket & np.isin(c.y - by, [1, 4]), lit(hx("iron"), _full(c, 0.0)), 3.8)
    c.paint(rect(c, bx + 1, by - 2, 5, 1) | rect(c, bx, by - 1, 1, 1) | rect(c, bx + 6, by - 1, 1, 1),
            lit(hx("iron"), _full(c, 0.15)), 3.8)
    # petit toit à deux pans, bardeaux, vu de face (pignon vers nous)
    ridge_x, rt, rb, half = cx - 0.5, 1, 11, 17
    ry_ = c.y + 0.5 - rt
    edge = (ry_ / (rb - rt)) * half + 2
    roof = (c.y >= rt) & (c.y < rb) & (np.abs(c.x + 0.5 - ridge_x) <= edge)
    left = c.x + 0.5 < ridge_x
    row = np.floor((c.y - rt) / 3)
    sh_l = np.where(left, 0.2, -0.35) - ((c.y - rt) % 3 == 2) * 0.35 + (hash2(c.x // 3, row, 617) - 0.5) * 0.3
    c.paint(roof, ramp_pick(ramp("shingle", 5), quant(sh_l, c.x, c.y, 4), c.x, c.y, 0.6), 6.0 - np.abs(c.x - ridge_x) * 0.1)
    # rives (planches) et faîtage
    rim = roof & (np.abs(c.x + 0.5 - ridge_x) > edge - 1.5)
    c.paint(rim, lit(hx("timber_1"), _full(c, -0.2)), 5.0)
    c.paint(roof & (np.abs(c.x + 0.5 - ridge_x) < 1), lit(hx("timber_2"), _full(c, 0.25)), 6.5)
    # ombre du toit sur le treuil
    under = rect(c, px0, rb, px1 - px0 + 3, 2) & (c.a > 0) & ~roof
    c.rgb[under] = lit(c.rgb[under], _full(c, -0.45)[under])
    return c


# --- Abreuvoir --------------------------------------------------------------------------------

@prop("trough", pivot=(19, 26), footprint=(-17, -9, 34, 10))
def trough():
    """Abreuvoir taillé dans un bloc de pierre, plein d'eau, alimenté par un tuyau de bois
    (un tronc creusé) sur un poteau, à gauche ; un filet d'eau tombe dans le bassin."""
    c = Canvas(40, 30)
    x0, x1, top, mid, bot = 4, 37, 10, 16, 25      # bords gauche / droit, haut du dessus, arête, pied
    c.drop_shadow(23, bot + 1, 17, 3.5)
    # face avant
    face = rect(c, x0, mid, x1 - x0, bot - mid)
    lf = -0.05 - (c.y - mid) / (bot - mid) * 0.25 + (hash2(c.x // 4, c.y // 3, 620) - 0.5) * 0.15
    stone = mix(hx("stone_c"), hx("stone_a"), noise(c.x, c.y, 621, 3) * 0.7)
    c.paint(face, lit(stone, quant(lf, c.x, c.y, 4)), 3.0)
    c.paint(face & (c.x == x1 - 1), lit(stone, _full(c, -0.5)), 2.5)
    c.paint(face & (c.x == x0), lit(stone, _full(c, 0.35)), 3.0)
    # mousse et salissure au pied, trace d'eau qui a débordé
    damp = face & ((c.y >= bot - 3) & (noise(c.x, c.y, 622, 2.5) > 0.4))
    c.rgb[damp] = mix(c.rgb[damp], hx("moss"), 0.55)
    drip = face & (np.abs(c.x - 26) < 2) & (c.y > mid + 1)
    c.rgb[drip] = lit(c.rgb[drip], _full(c, -0.25)[drip])
    # dessus : rebord de pierre et eau
    topm = rect(c, x0, top, x1 - x0, mid - top)
    lt = 0.35 - (c.y - top) * 0.04 + (hash2(c.x // 3, 0, 623) - 0.5) * 0.15
    c.paint(topm, lit(stone, quant(lt, c.x, c.y, 4)), 4.5)
    water = rect(c, x0 + 2, top + 2, x1 - x0 - 4, mid - top - 3)
    wl = -0.1 - (c.y - top - 2) * 0.12
    c.paint(water, lit(mix(hx("water_mid"), hx("water_deep"), (c.y - top - 2) / 3), quant(wl, c.x, c.y, 3)), 3.5)
    c.paint(rect(c, x0 + 2, top + 2, x1 - x0 - 4, 1), lit(hx("stone_b"), _full(c, -0.5)), 3.6)  # bord intérieur dans l'ombre
    glint = water & (c.y == top + 3) & ((c.x - 9) % 9 < 3) & (c.x > x0 + 6)
    c.paint(glint, hx("water_glint"), 3.5)
    # ronds dans l'eau, sous le filet
    ripple = water & (np.abs(np.hypot(c.x + 0.5 - 10, (c.y + 0.5 - top - 3.5) * 2) - 2.5) < 0.6)
    c.paint(ripple, lit(hx("water_light"), _full(c, 0.0)), 3.5)
    # poteau et tuyau de bois (tronc creusé), filet d'eau
    beam(c, rect(c, x0 - 3, 1, 3, top + 6), "y", 624, light=0.1)
    beam(c, rect(c, x0 - 3, 3, 10, 3), "x", 625, light=0.15)
    c.paint(rect(c, x0 + 6, 4, 1, 1), lit(hx("water_deep"), _full(c, -0.4)), 3.0)
    c.paint(rect(c, x0 + 6, 6, 1, top - 3), lit(hx("water_light"), _full(c, 0.15)), 4.0)
    c.paint(rect(c, x0 + 6, 7, 1, top - 4) & ((c.y % 3) == 0), hx("water_glint"), 4.0)
    return c


# --- Bottes de foin ---------------------------------------------------------------------------

def _bundle(c, x0, y0, w, h, seed):
    """Botte de foin couchée : cylindre de paille vu de côté, lien de corde au milieu, brins qui dépassent."""
    t = (c.y + 0.5 - y0) / h * 2 - 1                 # -1 en haut, 1 en bas
    ends = np.abs((c.x + 0.5 - x0) / w * 2 - 1)
    m = rect(c, x0, y0, w, h) & ~((ends > 0.86) & (np.abs(t) > 0.6))
    l = 0.3 - t * 0.55 - (t > 0.55) * 0.3 - ((c.x - x0) / w) * 0.2
    hgt = np.sqrt(np.clip(1 - t * t, 0, 1)) * h / 2 + 1
    _straw(c, m, seed, l, hgt, "x")
    band = m & (np.abs(c.x + 0.5 - (x0 + w / 2)) < 1)
    c.paint(band, lit(hx("straw_0"), _full(c, 0.2) - (t > 0.2) * 0.4), hgt + 0.4)
    # brins qui dépassent aux bouts
    for k in range(6):
        sy = y0 + 1 + int(hash2(k, 0, seed + 2) * (h - 2))
        for side, sx in ((-1, x0 - 1), (1, x0 + w)):
            if hash2(k, side, seed + 3) < 0.5:
                c.paint((c.x == sx) & (c.y == sy), lit(hx("straw_2"), _full(c, 0.1 if side < 0 else -0.3)), 1.5)
    return m


@prop("hay", pivot=(16, 24), footprint=(-14, -7, 28, 8))
def hay():
    """Trois bottes de foin : deux couchées au sol, une par-dessus, et de la paille éparse au pied."""
    c = Canvas(33, 27)
    c.drop_shadow(19, 23, 15, 3.5)
    # paille éparse au sol
    loose = (noise(c.x, c.y, 630, 2) > 0.55) & (c.y >= 22) & (c.y < 26) & (np.abs(c.x - 16) < 15)
    _straw(c, loose, 631, _full(c, -0.1), 0.5)
    _bundle(c, 2, 13, 15, 10, 632)
    _bundle(c, 16, 14, 15, 10, 633)
    _bundle(c, 9, 4, 15, 10, 634)
    return c


# --- Banc -------------------------------------------------------------------------------------

@prop("bench", pivot=(16, 21), footprint=(-14, -5, 28, 5))
def bench():
    """Banc de bois : une planche épaisse sur deux pieds écartés, usée au milieu là où l'on s'assoit."""
    c = Canvas(32, 24)
    c.paint(rect(c, 5, 19, 26, 3), hx("drop_shadow"), alpha=0.33)
    for lx in (5, 24):                              # pieds (planches en trapèze)
        leg = rect(c, lx, 13, 3, 8)
        beam(c, leg, "y", 640 + lx, light=-0.2 if lx > 10 else 0.0)
        c.paint(rect(c, lx - 1, 19, 5, 2) & ~rect(c, lx, 19, 3, 2), lit(hx("timber_1"), _full(c, -0.3)), 2.0)
    seat = rect(c, 2, 8, 28, 4)                     # dessus de la planche
    edge = rect(c, 2, 12, 28, 2)                    # chant de la planche
    worn = np.exp(-((c.x - 16) / 8.0) ** 2) * 0.25
    c.paint(seat, ramp_pick(ramp("timber", 5), 0.35 + worn + (noise(c.x * 0.3, c.y * 3, 642, 1.5) - 0.5) * 0.6 - (c.y == 11) * 0.2,
                            c.x, c.y, 0.7), 4.0)
    c.paint(edge, ramp_pick(ramp("timber", 5), -0.35 + (noise(c.x * 0.3, c.y * 3, 643, 1.5) - 0.5) * 0.4, c.x, c.y, 0.6), 3.0)
    c.paint(rect(c, 29, 8, 1, 6), lit(hx("timber_0"), _full(c, -0.2)), 3.0)
    # traverse sous l'assise, entre les pieds
    beam(c, rect(c, 8, 16, 16, 2), "x", 644, light=-0.35)
    return c


# --- Auvent (M2-4c) ---------------------------------------------------------------------------

@prop("awning", pivot=(24, 56), footprint=(-22, -4, 44, 5), solid=False, shelter=True)
def awning():
    """Auvent de bardeaux sur deux poteaux, à poser sur la case juste devant une façade (porte,
    banc) : le pan s'accroche au mur sous l'étage et descend vers la cour ; on passe dessous.
    Il casse la ligne droite des façades (retour d'Antoine, M2-4c)."""
    c = Canvas(58, 60)
    g = 56                                           # pied des poteaux (pivot)
    top, eave = g - 16 - 33, g - 26                  # accroche au mur (une case derrière) et égout
    x0, x1 = 0, 50                                   # débord du pan de chaque côté des poteaux
    # ombre du pan sur le mur derrière (sous l'égout) et au sol, décalée vers la droite
    c.paint(rect(c, x0 + 2, eave + 2, x1 - x0 - 2, 9) & (c.y < eave + 8 + (hash2(c.x, 0, 650) > 0.5)),
            hx("drop_shadow"), alpha=0.5)
    gs = rect(c, x0 + 7, g - 5, x1 - x0, 6) & (c.x - x0 - 7 > (g - c.y) * 0.6)
    c.paint(gs, hx("drop_shadow"), alpha=0.28)
    # poteaux de mélèze sur leur dé de pierre, avec une jambe de force sous l'égout
    for k, px in enumerate((x0 + 3, x1 - 6)):
        beam(c, rect(c, px, eave, 3, g - eave), "y", 651 + k, light=0.1 if k == 0 else -0.2)
        c.paint(rect(c, px - 1, g - 2, 5, 3), lit(hx("stone_b"), _full(c, -0.1) + (c.x < px) * 0.3), 3.0)
        sgn = 1 if k == 0 else -1
        bx = px + 1 + sgn * 2
        beam(c, line_mask(c, bx, eave + 9, bx + 7 * sgn, eave + 2, 1.8), "d", 653 + k, light=-0.1)
        c.paint(rect(c, px + 4 * sgn - (1 if sgn < 0 else 0), g - 2, 7, 2) & (c.x > px + 3), hx("drop_shadow"), alpha=0.3)
    # pan de bardeaux, du mur à l'égout, rangs de 3 px décalés
    t = (c.y + 0.5 - top) / (eave - top)
    plane = (c.y >= top) & (c.y < eave) & (c.x >= x0) & (c.x < x1)
    row = np.floor((c.y - top) / 3)
    off = (row % 2) * 2
    lr = 0.55 - t * 0.2 - ((c.y - top) % 3 == 2) * 0.45 + (hash2((c.x + off) // 4, row, 655) - 0.5) * 0.35
    c.paint(plane, ramp_pick(ramp("shingle", 5), quant(lr, c.x, c.y, 4), c.x, c.y, 0.6), 6.0 - t * 2)
    moss = plane & (t > 0.7) & (noise(c.x, c.y, 656, 3.0) > 0.62)
    c.rgb[moss] = mix(c.rgb[moss], hx("moss"), 0.45)
    # deux pierres de lest
    for k in range(2):
        sx, sy = 12 + k * 24 + int(hash2(k, 0, 657) * 4), top + 9 + int(hash2(k, 1, 657) * 6)
        st = ((c.x + 0.5 - sx) / 2.5) ** 2 + ((c.y + 0.5 - sy) / 1.6) ** 2 <= 1
        c.paint(st & plane, lit(hx("stone_a"), 0.3 - (c.y - sy) * 0.3 - (c.x - sx) * 0.1), 6.5)
    # rives (gauche au soleil, droite à l'ombre), solin contre le mur, planche d'égout
    c.paint(plane & (c.x < x0 + 2), lit(hx("timber_1"), _full(c, 0.15)), 5.5)
    c.paint(plane & (c.x >= x1 - 2), lit(hx("timber_1"), _full(c, -0.35)), 5.5)
    c.paint(rect(c, x0, top, x1 - x0, 2), lit(hx("timber_2"), _full(c, -0.25)), 5.0)
    beam(c, rect(c, x0, eave, x1 - x0, 2), "x", 658, light=0.05)
    # abouts des chevrons sous l'égout : c'est ce qui fait lire un toit qui avance
    for k in range(6):
        rx = x0 + 4 + k * 8
        c.paint(rect(c, rx, eave + 2, 3, 2), lit(hx("wood_light"), np.where(c.y == eave + 2, 0.1, -0.3)), 4.0)
    return c


# --- Enseigne ---------------------------------------------------------------------------------

@prop("inn_sign", pivot=(6, 47), footprint=(-3, -3, 6, 4))
def inn_sign():
    """Enseigne de l'Aberu sur un poteau : potence de bois et de fer, panneau suspendu par deux
    chaînettes, peint d'une chope mousseuse (à défaut de lettres lisibles)."""
    c = Canvas(34, 50)
    c.paint(_ellipse(c, 10, 47.5, 7, 2.2), hx("drop_shadow"), alpha=0.33)
    beam(c, rect(c, 5, 4, 3, 44), "y", 650, light=0.05)            # poteau
    beam(c, rect(c, 4, 4, 28, 3), "x", 651, light=0.2)            # potence
    brace = (np.abs((c.x - 8) - (c.y - 7) * 1.2) < 1.0) & (c.x >= 8) & (c.y >= 7) & (c.y < 15)
    beam(c, brace, "d", 652, light=-0.1)
    c.paint(rect(c, 30, 3, 2, 1), lit(hx("iron"), _full(c, 0.2)), 4.0)
    # chaînettes
    for chx in (14, 28):
        c.paint(rect(c, chx, 7, 1, 4) & (c.y % 2 == 1), lit(hx("iron"), _full(c, 0.1)), 4.0)
        c.paint(rect(c, chx, 7, 1, 4) & (c.y % 2 == 0), lit(hx("iron"), _full(c, -0.3)), 4.0)
    # panneau : cadre de bois, fond peint
    bx, by, bw, bh = 11, 11, 21, 15
    frame = rect(c, bx, by, bw, bh)
    inner = rect(c, bx + 2, by + 2, bw - 4, bh - 4)
    lfr = np.where((c.x == bx) | (c.y == by), 0.4, np.where((c.x == bx + bw - 1) | (c.y == by + bh - 1), -0.45, 0.0))
    c.paint(frame, ramp_pick(ramp("timber", 5), lfr, c.x, c.y, 0.5), 4.0)
    weather = noise(c.x, c.y, 653, 2) * 0.35
    c.paint(inner, lit(mix(hx("sign_paint"), hx("wood_b"), weather), quant(0.05 - (c.y - by) * 0.02, c.x, c.y, 3)), 3.5)
    # motif : une chope d'étain pleine de bière mousseuse (lisible de loin, à défaut de lettres)
    ix, iy = bx + 2, by + 2
    mx0, mw = ix + 5, 7
    mug = rect(c, mx0, iy + 3, mw, 8)
    lm = 0.35 - (c.x - mx0) / mw * 0.8
    c.paint(mug, lit(hx("stone_c"), quant(lm, c.x, c.y, 3)), 3.7)
    c.paint(mug & np.isin(c.y - iy, [4, 9]), lit(hx("stone_b"), _full(c, -0.2)), 3.7)
    handle = (rect(c, mx0 + mw, iy + 4, 3, 1) | rect(c, mx0 + mw + 2, iy + 4, 1, 5) | rect(c, mx0 + mw, iy + 8, 3, 1))
    c.paint(handle, lit(hx("stone_b"), _full(c, -0.15)), 3.7)
    foam = rect(c, mx0 - 1, iy + 1, mw + 2, 2) | rect(c, mx0 + 1, iy, 3, 1) | rect(c, mx0 - 1, iy + 3, 2, 2)
    c.paint(foam, lit(hx("linen"), _full(c, 0.35) - (c.y == iy + 2) * 0.25), 3.8)
    # usure : éclats de peinture
    chip = inner & (hash2(c.x, c.y, 654) > 0.93)
    c.rgb[chip] = mix(c.rgb[chip], hx("wood_light"), 0.6)
    return c


# --- Charrette --------------------------------------------------------------------------------

@prop("cart", pivot=(30, 37), footprint=(-15, -7, 32, 8))
def cart():
    """Charrette à deux roues vue de trois-quarts : caisse de planches à ridelles, chargée de foin,
    grande roue à rayons, brancards posés au sol à gauche (dételée)."""
    c = Canvas(52, 40)
    c.drop_shadow(32, 36, 19, 3.5)
    # brancards, de la caisse jusqu'au sol, à gauche
    for k, (y0, y1) in enumerate(((22, 34), (19, 31))):
        sh = (np.abs((c.y + 0.5) - (y0 + (c.x + 0.5 - 18) / (1 - 18) * (y1 - y0))) < 1.0) & (c.x >= 1) & (c.x < 18)
        beam(c, sh, "x", 660 + k, light=0.0 if k else -0.15)
    c.paint(rect(c, 0, 33, 3, 2), lit(hx("wood_dark"), _full(c, -0.2)), 2.0)
    # caisse : ridelle du fond (vue par-dessus), foin, ridelle de devant
    bx0, bx1 = 15, 49
    back = rect(c, bx0 + 3, 10, bx1 - bx0 - 3, 3)
    beam(c, back, "x", 662, light=-0.1)
    hay = rect(c, bx0 + 1, 7, bx1 - bx0 - 2, 10) & ~((c.y < 9) & ((c.x < bx0 + 4) | (c.x > bx1 - 5)))
    hump = 7 + np.abs(c.x - 32) / 9 + noise(c.x, 0 * c.y, 663, 2) * 2
    hay &= c.y >= hump
    _straw(c, hay, 664, 0.35 - (c.y - 7) * 0.07, 5.0 - (c.y - 7) * 0.2, "x")
    front = rect(c, bx0, 16, bx1 - bx0, 9)
    board = np.floor((c.y - 16) / 3)
    lfront = -0.05 + (hash2(board, 0, 665) - 0.5) * 0.25 - ((c.y - 16) % 3 == 2) * 0.4
    c.paint(front, ramp_pick(ramp("timber", 5), lfront + (noise(c.x * 0.3, c.y * 3, 666, 1.5) - 0.5) * 0.5, c.x, c.y, 0.6), 3.5)
    for px in (bx0, bx0 + 11, bx0 + 22, bx1 - 2):                   # montants
        beam(c, rect(c, px, 13, 2, 12), "y", 667 + px, light=0.15 if px == bx0 else -0.05)
    c.paint(rect(c, bx0, 25, bx1 - bx0, 1), lit(hx("timber_0"), _full(c, -0.4)), 2.5)   # dessous de caisse
    # roue à rayons, devant la caisse
    wx, wy, r = 31.5, 27.5, 9
    d = np.hypot(c.x + 0.5 - wx, (c.y + 0.5 - wy) * 1.05)
    rim = (d <= r) & (d > r - 2.2)
    hub = d <= 2.2
    ang = np.arctan2(c.y + 0.5 - wy, c.x + 0.5 - wx)
    spoke = (d < r - 2) & (d > 2) & (np.abs(((ang / (2 * np.pi) * 8) + 0.5) % 1 - 0.5) < 0.14 * (3 / np.maximum(d, 1)) + 0.04)
    up = -(c.x + 0.5 - wx) - (c.y + 0.5 - wy)
    c.paint(spoke, ramp_pick(ramp("timber", 5), up / r * 0.4 - 0.05, c.x, c.y, 0.5), 4.0)
    c.paint(rim, ramp_pick(ramp("timber", 5), up / r * 0.6 - 0.1, c.x, c.y, 0.5), 4.5)
    tire = (d <= r) & (d > r - 0.9)
    c.paint(tire, lit(hx("iron"), up / r * 0.35), 4.6)
    c.paint(hub, lit(hx("iron"), np.clip(up / 2.2, -1, 1) * 0.35), 5.0)
    return c


# --- Muret de pierre sèche ---------------------------------------------------------------------

def _row_joints(r, seed):
    """Joints d'un rang de pierres, sur un tour de 16 px (le muret se raccorde d'une case à l'autre)."""
    x = hash2(r, 0, seed) * 16
    out = []
    k = 0
    while True:
        out.append(int(x) % 16)
        x += 4 + hash2(r, k + 1, seed) * 5
        k += 1
        if x >= hash2(r, 0, seed) * 16 + 14:
            break
    return sorted(set(out))


@prop("dry_wall", pivot=(8, 17), footprint=(-8, -5, 16, 6))
def dry_wall():
    """Une case de muret de pierre sèche (pierres plates sans mortier, chaperon de dalles moussues).
    Raccordable : plusieurs cases côte à côte forment un muret continu."""
    c = Canvas(16, 20)
    top, cap, bot = 5, 9, 17                         # haut du chaperon, arête, pied
    c.paint((c.y >= bot - 1) & (c.y < bot + 2) & (c.x >= 0), hx("drop_shadow"), alpha=0.34)
    rows = [(9, 12), (12, 14), (14, 17)]
    for r, (y0, y1) in enumerate(rows):
        joints = _row_joints(r, 680)
        sid = np.zeros(c.x.shape, dtype=np.int64)
        for j in joints:
            sid += (c.x >= j)
        sid = sid % len(joints)
        m = (c.y >= y0) & (c.y < y1)
        jl = np.isin(c.x, joints)
        base = np.where((hash2(sid, r, 681) < 0.45)[..., None], hx("stone_a"),
                        np.where((hash2(sid, r, 682) < 0.5)[..., None], hx("stone_b"), hx("stone_c")))
        l = 0.05 - r * 0.12 + (c.y == y0) * 0.3 - (c.y == y1 - 1) * 0.35 + (hash2(sid, r, 683) - 0.5) * 0.3
        rgb = lit(base, quant(l, c.x, c.y, 4))
        rgb = np.where((jl | (c.y == y1 - 1) & (hash2(c.x, r, 684) < 0.3))[..., None], lit(hx("mortar"), _full(c, -0.2)), rgb)
        c.paint(m, rgb, np.where(jl, 1.5, 3.0 - r * 0.3))
    # chaperon : dalles posées à plat, dessus clair, chant sombre, mousse
    capm = (c.y >= top) & (c.y < cap)
    slab = np.floor(((c.x + 3) % 16) / 5.4)
    lc = 0.4 - (c.y - top) * 0.08 + (hash2(slab, 0, 685) - 0.5) * 0.25 - (((c.x + 3) % 16) % 5.4 < 1) * 0.4
    c.paint(capm, lit(mix(hx("stone_c"), hx("stone_a"), hash2(slab, 1, 685)), quant(lc, c.x, c.y, 4)), 4.5)
    c.paint(c.y == cap, lit(hx("stone_b"), _full(c, -0.45)), 3.5)
    moss = capm & (noise(c.x % 16, c.y, 686, 2.5) > 0.6)
    c.rgb[moss] = lit(mix(hx("moss"), hx("moss_light"), 0.5), _full(c, 0.15))[moss]
    tuft = (c.y == top - 1) & (hash2(c.x, 0, 687) > 0.8)
    c.paint(tuft, lit(hx("grass_b"), _full(c, 0.1)), 5.0)
    return c


# --- Coffre (M2-4) ----------------------------------------------------------------------------

_CX0, _CW = 3, 18                                 # bord gauche et largeur du coffre


def _chest_planks(c, mask, y0, l0, seed, hgt):
    """Planches de chêne horizontales, joint sombre tous les 3 rangs, arête haute claire."""
    grain = noise(c.x * 0.3, c.y * 2.5, seed, 1.5)
    seam = ((c.y - y0) % 3 == 2)
    base = mix(hx("wood_a"), hx("wood_b"), hash2(np.floor((c.y - y0) / 3), 0, seed))
    l = l0 + (grain - 0.5) * 0.5 - seam * 0.35 - (c.x - _CX0) / _CW * 0.25
    c.paint(mask, lit(base, quant(l, c.x, c.y, 4)), hgt)


def _chest_bands(c, y0, y1, l0, hgt):
    """Deux ferrures verticales, clous clairs."""
    for bx in (_CX0 + 3, _CX0 + _CW - 5):
        m = rect(c, bx, y0, 2, y1 - y0)
        l = l0 + (c.x == bx) * 0.3 - (c.x == bx + 1) * 0.15
        c.paint(m, lit(hx("iron"), quant(l, c.x, c.y, 3)), hgt)
        c.paint(m & (c.x == bx) & ((c.y - y0) % 3 == 1), lit(hx("iron"), _full(c, l0 + 0.6)), hgt + 0.3)


def _chest_body(c):
    """Ombre et caisse du coffre (face avant), communes aux deux états."""
    c.drop_shadow(_CX0 + _CW / 2 + 2, 20.5, _CW / 2 + 2, 2.6)
    body = rect(c, _CX0, 13, _CW, 8)
    _chest_planks(c, body, 13, -0.1, 701, 2.5)
    c.paint(body & (c.y == 20), lit(hx("wood_dark"), _full(c, -0.3)), 2.0)      # pied dans l'ombre
    c.paint(body & ((c.x == _CX0) | (c.x == _CX0 + _CW - 1)), lit(hx("wood_dark"), _full(c, -0.1)), 2.6)
    _chest_bands(c, 13, 21, -0.05, 2.9)


def _chest_lock(c, y0):
    """Moraillon de laiton au milieu, trou de serrure sombre."""
    lx = _CX0 + _CW // 2 - 2
    plate = rect(c, lx, y0, 4, 4)
    c.paint(plate, lit(hx("brass"), quant(0.25 - (c.x - lx) * 0.15 - (c.y - y0) * 0.1, c.x, c.y, 3)), 3.2)
    c.paint(rect(c, lx + 1, y0 + 2, 2, 1), lit(hx("wood_dark"), _full(c, -0.7)), 2.8)


def chest_open():
    """Coffre ouvert : couvercle rabattu en arrière (face intérieure, plus sombre), intérieur creux,
    un ballot de linge dedans. Le contenu exact est dit par le texte (carte ou manifeste)."""
    c = Canvas(24, 24)
    _chest_body(c)
    # couvercle relevé : face intérieure vue de biais, raccourcie
    lid = rect(c, _CX0, 1, _CW, 8)
    _chest_planks(c, lid, 1, -0.4, 702, 3.5)
    c.paint(lid & (c.y <= 2), lit(hx("wood_light"), _full(c, 0.15)), 3.8)       # chant du couvercle
    c.paint(lid & ((c.x == _CX0) | (c.x == _CX0 + _CW - 1)), lit(hx("wood_dark"), _full(c, -0.2)), 3.4)
    _chest_bands(c, 1, 9, -0.35, 3.6)
    # ouverture : bords de la caisse clairs, intérieur dans l'ombre
    rim = rect(c, _CX0, 9, _CW, 4)
    inner = rect(c, _CX0 + 1, 10, _CW - 2, 3)
    c.paint(rim, lit(hx("wood_light"), quant(0.3 - (c.x - _CX0) / _CW * 0.3, c.x, c.y, 3)), 3.0)
    c.paint(inner, lit(hx("wood_dark"), _full(c, -0.6)), 1.0)
    c.paint(inner & (c.y == 10), lit(hx("wood_dark"), _full(c, -0.85)), 0.8)    # ombre du bord arrière
    # ballot de linge plié
    bundle = rect(c, _CX0 + 3, 10, 7, 3) & ~rect(c, _CX0 + 3, 10, 1, 1)
    lb = 0.15 - (c.x - _CX0 - 3) * 0.06 - (c.y == 12) * 0.3 + ((c.x - _CX0) % 3 == 0) * -0.15
    c.paint(bundle, lit(hx("linen"), quant(lb, c.x, c.y, 3)), 1.8)
    # trois chandelles debout
    for k in range(3):
        cx = _CX0 + 12 + k * 2
        c.paint(rect(c, cx, 10, 1, 3), lit(hx("linen"), _full(c, 0.35 - k * 0.15)), 2.0)
    _chest_lock(c, 13)
    return c


@prop("chest", pivot=(12, 21), footprint=(-9, -6, 18, 7), opened=chest_open)
def chest():
    """Coffre de chêne fermé (M2-4) : couvercle plat vu de trois-quarts, deux ferrures, moraillon
    de laiton. S'ouvre en jeu (image `chest_open`) et reste ouvert."""
    c = Canvas(24, 24)
    _chest_body(c)
    top = rect(c, _CX0, 5, _CW, 5)
    _chest_planks(c, top, 5, 0.45, 703, 3.5)
    c.paint(top & (c.y == 5), lit(hx("wood_light"), _full(c, 0.2)), 3.8)
    band = rect(c, _CX0, 10, _CW, 3)
    _chest_planks(c, band, 10, 0.05, 704, 3.2)
    c.paint(band & (c.y == 12), lit(hx("wood_dark"), _full(c, -0.5)), 2.6)    # fente sous le couvercle
    for m in (top, band):
        c.paint(m & ((c.x == _CX0) | (c.x == _CX0 + _CW - 1)), lit(hx("wood_dark"), _full(c, -0.05)), 3.4)
    _chest_bands(c, 5, 13, 0.1, 3.7)
    _chest_lock(c, 11)
    return c
