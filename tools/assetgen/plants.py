"""assetgen.plants — version 0.4.0

Plantes qu'on cueille (M4-1, `docs/mecaniques/botanique.md` § 1) : un dessin **au sol**, à
l'échelle du décor (Q24 : pas l'icône d'inventaire), en deux états qui ont la même toile et le
même pivot :
- **sur pied** (`plant_<espèce>.png`) : ce qu'on peut cueillir se voit (fleurs, fruits, chapeau) ;
- **cueillie** (`plant_<espèce>_open.png`, par le mécanisme des objets qui s'ouvrent) : tiges
  coupées, quelques feuilles, ou le pied d'un champignon.

Les plantes sont petites (une case, un peu plus pour la belladone, 1,5 à 2 m) et ne bloquent pas
le passage (`solid=False`) ; les tiges se balancent un peu au vent. Lumière du haut à gauche,
comme le reste : chaque feuille, fleur ou baie est claire en haut à gauche, sombre en bas à droite.
M4-4 : l'**aubépine** est un petit arbre (≈ 3,5 m, un peu plus de deux personnages), dessiné
comme les feuillus (`trees.py`) : tronc tordu, couronne en touffes, fleurs blanches en bouquets
et premiers fruits rouges ; cueillie, il ne reste que le feuillage. Elle bloque au tronc.
M4-5c : l'**airelle**, petit arbrisseau bas et touffu, feuilles ovales vert sombre et luisantes,
grappes de baies rouges ; cueillie, il ne reste que les feuilles.
Les espèces sont celles du grand livre que la fiche botaniste pose autour de l'Aberu, plus les trois
plantes du paquetage de départ. Dessins *(proposés)*.

M4-3 : le **séchoir à herbes** (`herb_rack`), deux montants et trois perches où l'on pend des
bouquets tête en bas ; vide, ou **chargé** (image « ouverte ») quand des herbes y sèchent.
"""
import numpy as np

from core import Canvas, hash2, hx, lit, mix
from props import prop
from trees import branch, broadleaf, ground_shadow, outline_shadow_side, project, ramp, trunk

W, H = 22, 24
PIVOT = (11, 21)
FOOT = (-6, -3, 12, 4)


def _shadow(c, rx=7.0, ry=2.2):
    m = ((c.x + 0.5 - PIVOT[0] - 1) / rx) ** 2 + ((c.y + 0.5 - PIVOT[1]) / ry) ** 2 < 1
    c.paint(m, hx("drop_shadow"), alpha=0.32)


def _ell(c, cx, cy, rx, ry):
    """Masque d'une ellipse, et la lumière de son volume (−1 bas-droite … +1 haut-gauche)."""
    dx, dy = (c.x + 0.5 - cx) / rx, (c.y + 0.5 - cy) / ry
    m = dx * dx + dy * dy <= 1.0
    return m, np.clip(-(dx + dy) * 0.7, -1, 1)


def _blob(c, cx, cy, rx, ry, base, l0=0.0, hgt=2.0):
    m, l = _ell(c, cx, cy, rx, ry)
    c.paint(m, lit(base, np.round((l + l0) * 2) / 2), hgt + l * 0.5)
    return m


def _line(c, x0, y0, x1, y1, base, l=0.0, hgt=1.5):
    """Tige d'un pixel de large, de (x0, y0) à (x1, y1)."""
    n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
    for i in range(n):
        t = i / max(1, n - 1)
        x, y = int(round(x0 + (x1 - x0) * t)), int(round(y0 + (y1 - y0) * t))
        if 0 <= x < c.w and 0 <= y < c.h:
            c.paint((c.x == x) & (c.y == y), lit(base, np.array(l)), hgt)


def _px(c, x, y, base, l=0.0, hgt=2.0):
    if 0 <= x < c.w and 0 <= y < c.h:
        c.paint((c.x == x) & (c.y == y), lit(base, np.array(l)), hgt)


def _leaf(c, cx, cy, rx, ry, l0=0.0, light="leaf_4", dark="leaf_2"):
    m, l = _ell(c, cx, cy, rx, ry)
    base = mix(hx(dark), hx(light), np.clip(l * 0.5 + 0.5 + l0, 0, 1))
    c.paint(m, lit(base, np.round(l * 2) / 4), 1.6 + l * 0.4)
    return m


def _stubs(c, xs, top, seed, col="plant_stem_cut"):
    """Tiges coupées net (état cueilli) : bouts clairs, coupés de biais."""
    for i, x in enumerate(xs):
        h = 2 + int(hash2(i, 1, seed) * 3)
        _line(c, x, PIVOT[1] - 1, x, PIVOT[1] - h, hx("plant_stem"), -0.1)
        _px(c, x, PIVOT[1] - h - 1, hx(col), 0.3)


def _finish(c):
    outline_shadow_side(c, c.a >= 1.0, 0.25)
    return c


def _sprig_base(c, seed, n=4, spread=5):
    """Quelques feuilles basses autour du pied (communes aux deux états)."""
    for i in range(n):
        s = -1 if i % 2 == 0 else 1
        x = PIVOT[0] + s * (1 + hash2(i, 2, seed) * spread)
        y = PIVOT[1] - 1 - hash2(i, 3, seed) * 2
        _leaf(c, x, y, 2.6, 1.3, -0.1)


# --- Muguet : deux grandes feuilles en lance, une hampe de clochettes blanches -----------------

def _muguet(cut):
    c = Canvas(W, H)
    _shadow(c)
    cx, base = PIVOT
    for dx, lean in ((-3, -0.25), (2, 0.2), (5, 0.35)):
        m, l = _ell(c, cx + dx + lean * 4, base - 6, 1.8, 6.0)
        if cut:
            m &= c.y >= base - 5
        c.paint(m, lit(mix(hx("leaf_2"), hx("leaf_4"), np.clip(l * 0.5 + 0.5, 0, 1)), l * 0.4), 1.8)
    if cut:
        _stubs(c, [cx - 1, cx + 1], 0, 41)
    else:
        # hampe arquée vers la gauche, clochettes pendantes sous l'arc
        _line(c, cx, base - 1, cx, base - 10, hx("plant_stem"), 0.1)
        _line(c, cx, base - 10, cx - 4, base - 12, hx("plant_stem"), 0.2)
        for bx, by in ((-4, -10), (-2, -9), (0, -8), (-5, -8)):
            x, y = cx + bx, base + by
            _px(c, x, y, hx("plant_white"), 0.35, 2.6)
            _px(c, x + 1, y, hx("plant_white"), -0.2, 2.4)
            _px(c, x, y + 1, hx("plant_white"), 0.0, 2.4)
            _px(c, x + 1, y + 1, hx("plant_white"), -0.45, 2.2)
    return _finish(c)


@prop("plant_muguet", pivot=PIVOT, footprint=FOOT, solid=False, sway=0.6, opened=lambda: _muguet(True))
def muguet():
    return _muguet(False)


# --- Forelle à tête bleue : petit champignon à chapeau bleu, deux ou trois ensemble -----------

def _forelle(cut):
    c = Canvas(W, H)
    _shadow(c, 6, 2)
    cx, base = PIVOT
    caps = ((cx - 3, 4, 3.4), (cx + 2, 6, 3.8), (cx + 5, 3, 2.4))
    for x, h, r in caps:
        _line(c, x, base - 1, x, base - h, hx("mushroom_stem"), 0.2, 1.6)
        _line(c, x + 1, base - 1, x + 1, base - h + 1, hx("mushroom_stem"), -0.4, 1.4)
        if cut:
            _px(c, x, base - h - 1, hx("mushroom_gill"), 0.3)
            _px(c, x + 1, base - h, hx("mushroom_gill"), -0.1)
        else:
            m, l = _ell(c, x + 0.5, base - h - 0.5, r, r * 0.62)
            m &= c.y <= base - h
            col = mix(hx("mushroom_blue"), hx("mushroom_blue_light"), np.clip(l * 0.6 + 0.3, 0, 1))
            c.paint(m, lit(col, l * 0.3), 2.6 + l * 0.4)
            c.paint(m & (c.y == base - h), hx("mushroom_gill"), 2.0)
    for i in range(3):
        _leaf(c, cx - 6 + i * 5, base - 0.5, 1.8, 0.9, -0.2, "grass_blade_tip", "grass_clump")
    return _finish(c)


@prop("plant_forelle", pivot=PIVOT, footprint=FOOT, solid=False, opened=lambda: _forelle(True))
def forelle():
    return _forelle(False)


# --- Bruyère de Fernouille : touffe basse et large, fleurs bleu très foncé ---------------------

def _bruyere(cut):
    c = Canvas(W, H)
    _shadow(c, 9, 2.4)
    cx, base = PIVOT
    for i in range(18):
        x = cx - 8 + hash2(i, 1, 77) * 16
        top = base - (3 if cut else 5 + hash2(i, 2, 77) * 5)
        lean = (x - cx) * 0.12
        _line(c, x, base - 1, x + lean, top, hx("leaf_2" if i % 3 else "plant_stem"), -0.1, 1.4)
        if cut:
            _px(c, int(round(x + lean)), int(top) - 1, hx("plant_stem_cut"), 0.2)
        else:
            for k in range(3):
                yy = int(top) + k
                xx = int(round(x + lean - (k % 2)))
                col = hx("plant_heather_light") if (k == 0 and hash2(i, 3, 77) > 0.4) else hx("plant_heather")
                _px(c, xx, yy, col, 0.25 - k * 0.2, 2.2)
                _px(c, xx + 1, yy, hx("plant_heather"), -0.35, 2.0)
    return _finish(c)


@prop("plant_bruyere", pivot=PIVOT, footprint=FOOT, solid=False, sway=0.4, opened=lambda: _bruyere(True))
def bruyere():
    return _bruyere(False)


# --- Airelle : arbrisseau bas et touffu, petites feuilles luisantes, baies rouges (M4-5c) ------

def _airelle(cut):
    c = Canvas(W, H)
    _shadow(c, 8, 2.3)
    cx, base = PIVOT
    for i in range(7):
        x = cx - 6 + hash2(i, 1, 91) * 12
        _line(c, x, base - 1, x + (x - cx) * 0.15, base - 4 - hash2(i, 2, 91) * 3, hx("plant_stem"), -0.15, 1.3)
    for i in range(26):
        a = hash2(i, 3, 91)
        x = cx - 7 + a * 14
        y = base - 2 - hash2(i, 4, 91) * (6 - abs(x - cx) * 0.35)
        _leaf(c, x, y, 1.7, 1.2, 0.05 - hash2(i, 5, 91) * 0.2, light="leaf_3", dark="leaf_1")
    if not cut:
        bunches = [(-4, -5), (1, -7), (4, -4), (-1, -3), (6, -6), (-6, -3)]
        for j, (dx, dy) in enumerate(bunches):
            for k, (ox, oy) in enumerate([(0, 0), (1, 0), (0, 1), (1, 1)][: 3 + (j % 2)]):
                x, y = cx + dx + ox, base + dy + oy
                lt = k == 0
                _px(c, x, y, hx("plant_haw_light" if lt else "plant_haw"), 0.2 if lt else -0.15, 2.3)
    return _finish(c)


@prop("plant_airelle", pivot=PIVOT, footprint=FOOT, solid=False, sway=0.3, opened=lambda: _airelle(True))
def airelle():
    return _airelle(False)


# --- Belladone : haute (1,5 à 2 m), feuilles larges, clochettes pourpres et baies noires -------

BW, BH = 26, 40
BPIV = (13, 37)


def _belladone(cut):
    c = Canvas(BW, BH)
    m = ((c.x + 0.5 - BPIV[0] - 2) / 9) ** 2 + ((c.y + 0.5 - BPIV[1]) / 2.6) ** 2 < 1
    c.paint(m, hx("drop_shadow"), alpha=0.34)
    cx, base = BPIV
    top = base - (18 if cut else 30)
    _line(c, cx, base - 1, cx - 1, top, hx("plant_stem"), 0.05, 2.0)
    _line(c, cx - 1, base - 12, cx - 6, top + 4, hx("plant_stem"), 0.1, 1.8)
    _line(c, cx, base - 14, cx + 6, top + 6, hx("plant_stem"), -0.15, 1.8)
    leaves = [(-5, -6), (5, -7), (-6, -13), (6, -15), (-3, -20), (4, -22), (-6, -25), (1, -28), (6, -27)]
    for i, (dx, dy) in enumerate(leaves):
        if cut and dy < -17:
            continue
        _leaf(c, cx + dx, base + dy, 3.4, 2.0, -0.05 * i, "leaf_4", "leaf_1")
    if cut:
        for x, y in ((cx - 1, top - 1), (cx - 6, top + 3), (cx + 6, top + 5)):
            _px(c, x, y, hx("plant_stem_cut"), 0.3)
    else:
        for i, (dx, dy) in enumerate(((-4, -23), (3, -25), (-7, -17), (7, -19), (0, -31))):
            x, y = cx + dx, base + dy
            _blob(c, x + 0.5, y + 0.5, 1.2, 1.6, hx("plant_bell_purple"), 0.1, 2.6)
            _px(c, x, y - 1, hx("plant_bell_purple_light"), 0.2, 2.8)
        for i, (dx, dy) in enumerate(((-2, -16), (4, -11), (-5, -9), (2, -20), (7, -13), (-8, -21))):
            x, y = cx + dx, base + dy
            _blob(c, x + 0.5, y + 0.5, 1.3, 1.3, hx("plant_berry"), 0.0, 2.8)
            _px(c, x, y, hx("plant_berry_shine"), 0.2, 3.0)
    return _finish(c)


@prop("plant_belladone", pivot=BPIV, footprint=(-7, -3, 14, 4), solid=False, sway=1.0,
      opened=lambda: _belladone(True))
def belladone():
    return _belladone(False)


# --- Pied de veuf : un seul champignon, chapeau brun-noir en cloche, pied pâle et haut ---------

def _pied_de_veuf(cut):
    c = Canvas(W, H)
    _shadow(c, 5, 1.8)
    cx, base = PIVOT
    _line(c, cx, base - 1, cx, base - (3 if cut else 9), hx("mushroom_stem"), 0.25, 1.8)
    _line(c, cx + 1, base - 1, cx + 1, base - (2 if cut else 8), hx("mushroom_stem"), -0.4, 1.6)
    if cut:
        _px(c, cx, base - 4, hx("mushroom_gill"), 0.2)
        _px(c, cx + 1, base - 3, hx("mushroom_gill"), -0.2)
    else:
        m, l = _ell(c, cx + 0.5, base - 11, 3.8, 3.6)
        m &= c.y <= base - 9
        col = mix(hx("mushroom_widow"), hx("mushroom_widow_light"), np.clip(l * 0.6 + 0.2, 0, 1))
        c.paint(m, lit(col, l * 0.3), 3.0 + l * 0.5)
        c.paint(m & (c.y == base - 9), hx("mushroom_gill"), 2.2)
        _px(c, cx - 1, base - 13, hx("mushroom_widow_light"), 0.4, 3.4)
    for i in range(2):
        _leaf(c, cx - 4 + i * 8, base - 0.5, 2.0, 0.9, -0.2, "leaf_3", "leaf_1")
    return _finish(c)


@prop("plant_pied_de_veuf", pivot=PIVOT, footprint=FOOT, solid=False, opened=lambda: _pied_de_veuf(True))
def pied_de_veuf():
    return _pied_de_veuf(False)


# --- Arnica : capitules jaune-orangé sur tiges droites, rosette de feuilles ------------------

def _arnica(cut):
    c = Canvas(W, H)
    _shadow(c)
    cx, base = PIVOT
    _sprig_base(c, 51)
    heads = ((cx - 3, 10), (cx + 2, 13), (cx + 5, 8))
    if cut:
        _stubs(c, [x for x, _ in heads], 0, 52)
    else:
        for x, h in heads:
            _line(c, x, base - 2, x, base - h + 1, hx("plant_stem"), 0.1)
            m = _blob(c, x + 0.5, base - h + 0.5, 2.2, 1.6, hx("flower_yellow"), 0.15, 2.4)
            _px(c, x, base - h, hx("plant_orange"), 0.0, 2.6)
            _px(c, x - 1, base - h - 1, hx("item_flower_yellow_light"), 0.2, 2.6)
    return _finish(c)


@prop("plant_arnica", pivot=PIVOT, footprint=FOOT, solid=False, sway=0.6, opened=lambda: _arnica(True))
def arnica():
    return _arnica(False)


# --- Gentiane : trompettes bleu profond, dressées, feuilles opposées -------------------------

def _gentiane(cut):
    c = Canvas(W, H)
    _shadow(c)
    cx, base = PIVOT
    _sprig_base(c, 61, 4, 4)
    flowers = ((cx - 3, 8), (cx + 1, 10), (cx + 4, 7))
    if cut:
        _stubs(c, [x for x, _ in flowers], 0, 62)
    else:
        for x, h in flowers:
            _line(c, x, base - 2, x, base - h + 3, hx("plant_stem"), 0.1)
            for k in range(4):  # trompette : s'évase vers le haut
                y = base - h + 3 - k
                w = 1 if k < 2 else 2
                for dx in range(-w + 1, w + 1):
                    l = 0.35 if dx <= 0 and k >= 2 else (-0.3 if dx > 0 else 0.0)
                    col = "item_gentian_light" if (k == 3 and dx <= 0) else ("item_gentian_dark" if k == 0 else "flower_blue")
                    _px(c, x + dx, y, hx(col), l, 2.4)
    return _finish(c)


@prop("plant_gentiane", pivot=PIVOT, footprint=FOOT, solid=False, sway=0.5, opened=lambda: _gentiane(True))
def gentiane():
    return _gentiane(False)


# --- Millepertuis : tiges ramifiées, bouquets plats de petites fleurs jaunes -----------------

def _millepertuis(cut):
    c = Canvas(W, H)
    _shadow(c)
    cx, base = PIVOT
    stems = ((cx - 4, 12, -1), (cx, 14, 0), (cx + 4, 11, 1))
    if cut:
        _sprig_base(c, 71, 3, 4)
        _stubs(c, [x for x, _, _ in stems], 0, 72)
    else:
        for x, h, s in stems:
            _line(c, x, base - 1, x + s, base - h + 2, hx("plant_stem"), 0.05)
            for k in range(2):
                _px(c, x + (1 if k % 2 else -1), base - 3 - k * 3, hx("leaf_3"), 0.0, 1.6)
            for k, (fx, fy) in enumerate(((-2, 0), (0, -1), (2, 0), (-1, 1), (1, 1), (0, 0))):
                xx, yy = x + s + fx, base - h + fy
                _px(c, xx, yy, hx("item_flower_yellow_light" if fy < 1 and fx <= 0 else "flower_yellow"),
                    0.2 if fx <= 0 else -0.2, 2.4)
    return _finish(c)


@prop("plant_millepertuis", pivot=PIVOT, footprint=FOOT, solid=False, sway=0.6, opened=lambda: _millepertuis(True))
def millepertuis():
    return _millepertuis(False)


# --- Aubépine (M4-4) : petit arbre tordu, fleurs blanches en bouquets, premiers fruits rouges ----

AW, AH = 60, 66
APIV = (27, 60)


def _aubepine(cut):
    c = Canvas(AW, AH)
    cx, base = APIV
    clumps = [  # (x, y, rayon, décalage de lumière), du fond vers l'avant
        (24, 18, 10, 0.10), (38, 21, 9, -0.05), (14, 28, 9, -0.05),
        (29, 29, 12, 0.0), (43, 33, 8, -0.20), (19, 38, 8, -0.25), (33, 40, 8, -0.30),
    ]
    ground_shadow(c, [project(x, y, r, base) for x, y, r, _ in clumps] + [(cx + 5, base - 1, 7, 2.2)])
    trunk(c, cx, 30, base, 1.8, 2.8, 931, flare=2.5)
    branch(c, cx - 1, 46, 14, 33, 1.5, 0.6, 932)
    branch(c, cx + 1, 43, 42, 30, 1.5, 0.6, 933)
    branch(c, cx, 36, 22, 20, 1.2, 0.6, 934)
    solid = broadleaf(c, clumps, 941, ramp("leaf", 6), dab=(1.9, 2.8), holes=0.22)
    # Fleurs et fruits, posés sur les touffes : bouquets blancs surtout du côté éclairé (haut-gauche),
    # fruits rouges plus bas et dans l'ombre. Cueillie : seulement le feuillage.
    if not cut:
        i = 0
        for k, (x0, y0, r, _) in enumerate(clumps):
            for j in range(int(r * 1.6)):
                i += 1
                a = hash2(i, 1, 951) * np.pi * 2
                d = np.sqrt(hash2(i, 2, 951)) * r * 0.95
                x, y = int(round(x0 + np.cos(a) * d)), int(round(y0 + np.sin(a) * d * 0.9))
                if not (0 <= x < AW - 1 and 0 <= y < AH - 1) or not solid[y, x]:
                    continue
                lit_side = (x - x0) + (y - y0) < 0
                if hash2(i, 3, 951) < (0.75 if lit_side else 0.45):
                    _px(c, x, y, hx("plant_white"), 0.25, 5.0)
                    _px(c, x + 1, y, hx("plant_white"), -0.1, 4.8)
                    _px(c, x, y + 1, hx("plant_white_shade"), 0.0, 4.6)
                    if hash2(i, 4, 951) < 0.5:
                        _px(c, x + 1, y + 1, hx("plant_white_shade"), -0.3, 4.4)
                elif hash2(i, 5, 951) < 0.55 and y > y0:
                    _px(c, x, y, hx("plant_haw_light"), 0.1, 4.8)
                    _px(c, x + 1, y, hx("plant_haw"), -0.2, 4.6)
    return _finish(c)


@prop("plant_aubepine", pivot=APIV, footprint=(-4, -3, 8, 4), sway=0.3, opened=lambda: _aubepine(True))
def aubepine():
    return _aubepine(False)


# --- Séchoir à herbes (M4-3) ------------------------------------------------------------------

RACK_W, RACK_H = 30, 34
RACK_PIVOT = (15, 31)
RACK_BARS = (7, 18)              # hauteur des deux perches
RACK_X0, RACK_X1 = 3, 25         # montants


def _bunch(c, x, top, ln, kind, seed):
    """Un bouquet pendu tête en bas : lié en haut (ficelle), il s'évase vers les fleurs."""
    flower = [("item_flower_yellow_light", "flower_yellow"), ("flower_blue", "item_gentian_dark"),
              ("flower_white", "plant_white"), ("leaf_3", "leaf_1"), ("plant_heather_light", "plant_heather")][kind]
    _px(c, x, top, hx("straw_1"), 0.2, 3.2)
    _px(c, x, top + 1, hx("straw_2"), -0.1, 3.2)
    for j in range(2, ln):
        half = min(2, (j - 1) // 2)
        for dx in range(-half, half + 1):
            l = 0.25 if dx < 0 else (-0.25 if dx > 0 else 0.0)
            is_head = j >= ln - 2
            col = hx(flower[0] if dx <= 0 else flower[1]) if is_head else \
                mix(hx("leaf_2"), hx("plant_stem"), hash2(x + dx, j, seed))
            if is_head and hash2(x + dx, j, seed + 3) > 0.75:
                col = hx("leaf_2")
            _px(c, x + dx, top + j, mix(col, hx("straw_2"), 0.15), l, 2.8 - abs(dx) * 0.3)


def _herb_rack(loaded):
    """Séchoir à herbes : deux montants de mélèze plantés en terre et deux perches ; chargé, des
    bouquets liés de ficelle pendent tête en bas (fleurs jaunes, bleues, blanches, bruyère,
    feuillage), un peu passés de couleur."""
    from buildings import beam, rect
    c = Canvas(RACK_W, RACK_H)
    base = RACK_PIVOT[1]
    m = ((c.x + 0.5 - 17) / 13) ** 2 + ((c.y + 0.5 - base) / 2.4) ** 2 < 1
    c.paint(m, hx("drop_shadow"), alpha=0.32)
    for x in (RACK_X0, RACK_X1):
        beam(c, rect(c, x, 4, 3, base - 4), "y", 9310 + x, light=0.1 if x == RACK_X0 else -0.15)
        c.paint(rect(c, x, base - 2, 3, 2), lit(hx("timber_0"), np.full(c.x.shape, -0.3)), 3.0)
    for i, bar in enumerate(RACK_BARS):
        beam(c, rect(c, RACK_X0 - 1, bar, RACK_X1 - RACK_X0 + 5, 2), "x", 9320 + i, light=0.15)
    xs = (RACK_X0 + 6, RACK_X0 + 11, RACK_X0 + 16)
    for b, bar in enumerate(RACK_BARS):
        for k, x in enumerate(xs):
            if loaded:
                kind = int(hash2(k, b, 9301) * 5)
                _bunch(c, x + (b * 2 - 1), bar + 2, 7 + int(hash2(k, b, 9302) * 2), kind, 9303 + k + b * 7)
            else:  # ficelles qui attendent les bouquets
                _px(c, x + (b * 2 - 1), bar + 2, hx("straw_1"), 0.1, 3.0)
    return c


@prop("herb_rack", pivot=RACK_PIVOT, footprint=(-13, -3, 27, 4), opened=lambda: _herb_rack(True))
def herb_rack():
    return _herb_rack(False)
