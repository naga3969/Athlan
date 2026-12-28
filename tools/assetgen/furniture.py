"""assetgen.furniture — version 0.2.0

Mobilier des intérieurs (M2-6) : la salle commune et la cuisine de l'auberge de l'Aberu.
- `hearth` : cheminée de la salle, adossée au mur du fond (3 cases), feu qui brûle jour et nuit ;
- `kitchen_hearth` : grande cheminée de la cuisine (3 cases), crémaillère et chaudron (Q17 :
  « une grande cheminée et une cuisine pour pouvoir exercer le métier de cuisinier ») ;
- `counter` : comptoir de planches (3 cases), chopes et pichet ;
- `table` et `kitchen_table` : table sur tréteaux (2 cases), couverts ou victuailles ;
- `dresser` : vaisselier adossé au mur du fond (2 cases), écuelles, pichets et bouteilles ;
- `stairs` : escalier droit qui monte vers les chambres, le long du mur du fond (2 cases) ;
- `inn_bench` : le banc de la cour (courtyard.py), calé sur les tables (2 cases) ;
- `alchemy_table` : table d'alchimiste de la cuisine (2 cases, M4-5d) : alambic de cuivre sur son
  réchaud de braises, fiole qui recueille le distillat, mortier et pilon, fioles de couleur.

Même convention que props.py : pivot = point de contact au sol (tri en profondeur), emprise
relative au pivot. Un meuble de 3 cases est centré sur sa case ; un meuble de 2 cases occupe
sa case et celle de droite (pivot à 8 px du bord gauche). Un meuble « adossé » se pose sur le premier rang du plancher : son image
monte devant le mur du fond, qui fait deux cases de haut (DA.md § Intérieurs).
Lumière du haut-gauche, ombres froides, tramage Bayer, comme le reste. Les feux portent une
lumière « always » (allumée jour et nuit) et « flicker » (elle vacille), voir game/scripts/prop.gd.
"""
import numpy as np

from buildings import beam, line_mask, masonry, ramp, ramp_pick, rect
from core import Canvas, hash2, hx, lit, mix, noise, quant
from courtyard import _ellipse, _full, bench
from props import prop

WALL_H = 47        # hauteur d'un meuble adossé : du pied (premier rang du plancher) au haut du mur
FIRE = {"color": "#ff9446", "energy": 1.2, "range": 124, "always": True, "flicker": 0.12}


# --- Cheminées --------------------------------------------------------------------------------

def _fire(c, cx, base, w, seed):
    """Bûches croisées et flammes en langues, du rouge sombre au jaune pâle (rampe « ember »)."""
    for k, (dx0, dx1) in enumerate(((-w * 0.45, w * 0.3), (-w * 0.3, w * 0.45))):
        log = line_mask(c, cx + dx0, base - 1 - k * 2, cx + dx1, base - 3 + k * 2, 2.2)
        lb = 0.1 - k * 0.3 + (noise(c.x * 2, c.y * 0.5, seed + k, 1.5) - 0.5) * 0.4
        c.paint(log, ramp_pick(ramp("bark", 5), lb, c.x, c.y, 0.6), 3.5 + k * 0.2)
    # lit de braises sous les bûches
    bed = _ellipse(c, cx, base, w * 0.55, 1.8)
    c.paint(bed, ramp_pick(ramp("ember", 4), (hash2(c.x, c.y, seed + 5) - 0.3) * 1.6, c.x, c.y, 0.8), 3.0)
    # langues de flamme : triangles étroits de hauteurs variées
    heat = np.zeros(c.x.shape)
    for k in range(5):
        fx = cx + (k - 2) * w * 0.2 + (hash2(k, 0, seed + 7) - 0.5) * 2
        fh = 7 + hash2(k, 1, seed + 7) * 7 - abs(k - 2) * 1.5
        t = np.clip((base - 2 - c.y - 0.5) / fh, 0, 1)               # 0 au pied, 1 à la pointe
        half = (1 - t) * (2.6 - abs(k - 2) * 0.3)
        tongue = (c.y + 0.5 <= base - 1) & (c.y + 0.5 >= base - 2 - fh) & (np.abs(c.x + 0.5 - fx) <= half)
        heat = np.maximum(heat, np.where(tongue, 1 - t * 0.85 - np.abs(c.x + 0.5 - fx) / 4, 0))
    flame = heat > 0
    c.paint(flame, ramp_pick(ramp("ember", 4), np.clip(heat * 2.4 - 0.9, -1, 1), c.x, c.y, 0.7), 3.2)


def _hearth(kitchen):
    W = 48
    c = Canvas(W, WALL_H)
    seed = 1200 + kitchen * 50
    open_x0, open_x1 = (8, 40) if kitchen else (11, 37)     # bouche du foyer
    lintel = 21 if kitchen else 23                          # dessous du manteau
    hood_top = 1
    # ombre portée du foyer sur le plancher
    c.drop_shadow(27, WALL_H - 1, 24, 2.5)
    # hotte : pierre pour la salle, enduit sur colombage pour la cuisine ; plus étroite en haut
    t = np.clip((c.y + 0.5 - hood_top) / (lintel - hood_top), 0, 1)
    half = 15 + t * (7 if kitchen else 5)
    hood = (c.y >= hood_top) & (c.y < lintel) & (np.abs(c.x + 0.5 - W / 2) <= half)
    if kitchen:
        lh = 0.1 - (c.x + 0.5 - W / 2) / 22 * 0.45 + (noise(c.x, c.y, seed, 2.5) - 0.5) * 0.3
        sooty = 0.25 + (1 - t) * 0.1 + (noise(c.x, c.y, seed + 1, 3) > 0.55) * 0.2
        c.paint(hood, lit(mix(hx("plaster_a"), hx("soot"), sooty), quant(lh, c.x, c.y, 4)), 3.0)
        for bx in (W / 2 - half.max() + 3, W / 2 - 1, W / 2 + 11):   # poteaux du colombage
            m = hood & (np.abs(c.x + 0.5 - bx) < 1.3)
            c.paint(m, ramp_pick(ramp("timber", 5), -0.2 + (c.x < W / 2) * 0.2, c.x, c.y, 0.5), 3.2)
    else:
        masonry(c, 0, hood_top, W, lintel - hood_top, seed)
        c.a[~hood & (c.y < lintel)] = 0
        c.paint(hood & (c.x + 0.5 > W / 2 + half - 3), lit(hx("stone_b"), _full(c, -0.5)), 2.5)
    # ombre de la hotte sur le mur, à droite
    c.paint((c.y >= hood_top + 2) & (c.y < lintel) & (c.x + 0.5 > W / 2 + half) & (c.x + 0.5 <= W / 2 + half + 2),
            hx("drop_shadow"), alpha=0.35)
    # manteau : poutre de chêne, objets posés dessus
    mantel = rect(c, 3, lintel, W - 6, 3)
    beam(c, mantel, "x", seed + 2, light=0.1)
    # jambages de pierre
    for x0 in (5, open_x1):
        w = open_x0 - 5 if x0 == 5 else W - 5 - open_x1
        masonry(c, x0, lintel + 3, w, WALL_H - 4 - lintel - 3, seed + 3 + x0)
        if x0 > W / 2:
            c.paint(rect(c, x0 + w - 2, lintel + 3, 2, WALL_H - 7 - lintel), lit(hx("stone_b"), _full(c, -0.55)), 2.0)
    # bouche : fond de suie, plus clair au milieu (reflet du feu sur la plaque de fonte)
    mouth = rect(c, open_x0, lintel + 3, open_x1 - open_x0, WALL_H - 4 - lintel - 3)
    glow = np.exp(-((c.x + 0.5 - W / 2) / 9) ** 2 - ((c.y - (WALL_H - 8)) / 9) ** 2)
    c.paint(mouth, lit(mix(hx("soot"), hx("ember_0"), glow * 0.55), quant(-0.35 + glow * 0.3, c.x, c.y, 3)), 0.5)
    # plaque de cheminée (fonte) au fond
    plate = rect(c, W // 2 - 6, lintel + 6, 12, 9) & ~rect(c, W // 2 - 6, lintel + 6, 2, 2) & ~rect(c, W // 2 + 4, lintel + 6, 2, 2)
    c.paint(plate, lit(mix(hx("iron"), hx("soot"), 0.5), _full(c, -0.25) + (c.y == lintel + 6) * 0.2), 0.8)
    # âtre : dalle de pierre qui avance sur le plancher
    c.paint(rect(c, 2, WALL_H - 4, W - 4, 4), lit(hx("stone_c"), np.where(c.y == WALL_H - 4, 0.35, -0.05 - (c.y - WALL_H + 4) * 0.12)), 1.2)
    c.paint(rect(c, 2, WALL_H - 4, W - 4, 4) & (hash2(c.x // 6, 0, seed + 4) > 0.6) & (c.x % 6 == 0), lit(hx("mortar"), _full(c, -0.2)), 1.0)
    # chenets et feu
    for ax in (W // 2 - 8, W // 2 + 7):
        c.paint(rect(c, ax, WALL_H - 10, 2, 6), lit(hx("iron"), np.where(c.x == ax, 0.2, -0.3)), 3.0)
        c.paint(rect(c, ax - 1, WALL_H - 11, 4, 1), lit(hx("brass"), _full(c, 0.2)), 3.2)
    _fire(c, W / 2, WALL_H - 6, 14 if kitchen else 11, seed + 10)
    if kitchen:
        # crémaillère et chaudron pendu au-dessus du feu
        c.paint(rect(c, W // 2 - 1, lintel + 3, 2, 9) & ((c.y % 3) != 0), lit(hx("iron"), _full(c, -0.1)), 2.0)
        pot = _ellipse(c, W / 2, WALL_H - 17, 7.5, 5.5) & (c.y > WALL_H - 21)
        lp = 0.45 - (c.x + 0.5 - W / 2) / 7 * 0.6 - (c.y - (WALL_H - 17)) * 0.06
        c.paint(pot, lit(mix(hx("iron"), hx("stone_c"), 0.25), quant(lp, c.x, c.y, 3)), 4.0)
        c.paint(pot & (c.y > WALL_H - 14), lit(mix(hx("iron"), hx("ember_1"), 0.35), _full(c, 0.1)), 4.0)  # reflet du feu
        c.paint(rect(c, W // 2 - 7, WALL_H - 22, 14, 2), lit(hx("iron"), np.where(c.y == WALL_H - 22, 0.35, -0.2)), 4.2)
        # louche et poêle pendues au manteau, côté gauche
        c.paint(line_mask(c, 9, lintel + 3, 9, lintel + 12, 1.0), lit(hx("iron"), _full(c, 0.1)), 3.0)
        c.paint(_ellipse(c, 9, lintel + 13, 2.2, 1.6), lit(hx("iron"), _full(c, -0.1)), 3.0)
        c.paint(_ellipse(c, W - 10, lintel + 10, 3.5, 3.5), lit(mix(hx("iron"), hx("soot"), 0.3), _full(c, -0.2)), 3.0)
        c.paint(line_mask(c, W - 10, lintel + 3, W - 10, lintel + 7, 1.0), lit(hx("iron"), _full(c, 0.0)), 3.0)
        # four à pain : petite gueule voûtée dans le jambage droit
        oven = _ellipse(c, open_x1 + 3.5, WALL_H - 12, 2.5, 3) | rect(c, open_x1 + 1, WALL_H - 12, 5, 4)
        c.paint(oven, lit(hx("soot"), _full(c, -0.3)), 0.6)
    else:
        # sur le manteau : un pichet et deux écuelles
        c.paint(rect(c, 9, lintel - 5, 4, 5) | rect(c, 13, lintel - 4, 1, 2), lit(hx("plaster_b"), _full(c, 0.15) - (c.x > 11) * 0.4), 3.6)
        for bx in (31, 37):
            c.paint(_ellipse(c, bx, lintel - 1, 3, 1.6) & (c.y < lintel), lit(hx("wood_a"), _full(c, 0.1) - (c.x > bx) * 0.3), 3.6)
    return c


@prop("hearth", pivot=(24, WALL_H - 1), footprint=(-22, -6, 44, 7),
      light=dict(FIRE, offset=[0, -9], glow_offset=[0, -6], glow_range=34))
def hearth():
    """Cheminée de la salle commune : hotte de pierre, manteau de chêne, feu sur chenets."""
    return _hearth(False)


@prop("kitchen_hearth", pivot=(24, WALL_H - 1), footprint=(-22, -6, 44, 7),
      light=dict(FIRE, offset=[0, -9], glow_offset=[0, -6], glow_range=38, energy=1.3))
def kitchen_hearth():
    """Grande cheminée de la cuisine : hotte enduite sur colombage, crémaillère et chaudron, louche et poêle pendues, gueule du four à pain dans le jambage."""
    return _hearth(True)


# --- Comptoir, tables, vaisselier -----------------------------------------------------------

def _mug(c, x, y, seed):
    """Chope de bois cerclée (4 × 5 px), anse à droite."""
    body = rect(c, x, y, 4, 5)
    c.paint(body, lit(hx("wood_a"), np.where(c.x == x, 0.3, -0.15) + (c.y == y + 2) * -0.3), 5.0)
    c.paint(rect(c, x + 4, y + 1, 1, 3) & ~rect(c, x + 4, y + 2, 1, 1), lit(hx("wood_dark"), _full(c, -0.2)), 5.0)
    c.paint(rect(c, x, y, 4, 1), lit(hx("linen"), _full(c, 0.2)), 5.2)    # mousse


def _plank_top(c, mask, seed, l0=0.25):
    """Dessus de planches vu de trois-quarts : planches dans la longueur, joints sombres."""
    l = l0 + (noise(c.x * 0.25, c.y * 3, seed, 1.5) - 0.5) * 0.5 - ((c.y % 3) == 0) * 0.3
    c.paint(mask, ramp_pick(ramp("timber", 5), l + 0.3, c.x, c.y, 0.6), 4.0)


@prop("counter", pivot=(24, 29), footprint=(-23, -11, 46, 12))
def counter():
    """Comptoir de l'aubergiste : dessus épais usé, façade de planches verticales, plinthe ;
    chopes, pichet et un petit tonneau à robinet posé au bout."""
    c = Canvas(48, 31)
    c.paint(rect(c, 4, 27, 44, 3), hx("drop_shadow"), alpha=0.35)
    top = rect(c, 1, 12, 46, 5)
    _plank_top(c, top, 1300)
    c.paint(rect(c, 1, 12, 46, 1), lit(hx("wood_light"), _full(c, 0.3)), 4.2)
    front = rect(c, 2, 17, 44, 11)
    lf = -0.2 - ((c.x - 2) % 6 == 0) * 0.35 + ((c.x - 2) % 6 == 1) * 0.15 + (hash2((c.x - 2) // 6, 0, 1301) - 0.5) * 0.25
    lf = lf + (noise(c.x * 3, c.y * 0.3, 1302, 1.5) - 0.5) * 0.25 - (c.y == 17) * 0.35
    c.paint(front, ramp_pick(ramp("timber", 5), lf, c.x, c.y, 0.5), 3.0)
    c.paint(rect(c, 2, 26, 44, 2), lit(hx("wood_dark"), _full(c, -0.35)), 2.6)            # plinthe
    c.paint(rect(c, 45, 13, 2, 15), lit(hx("timber_0"), _full(c, -0.3)), 3.0)               # chant droit
    # petit tonneau à robinet couché au bout gauche du comptoir
    keg = _ellipse(c, 8, 8, 6, 4.5) & (c.y < 13)
    lk = 0.2 - (c.y - 8) * 0.12 - np.isin(c.x, [4, 12]) * 0.35
    c.paint(keg, lit(mix(hx("wood_a"), hx("wood_b"), 0.4), quant(lk, c.x, c.y, 3)), 5.0)
    c.paint(keg & np.isin(c.x, [5, 11]), lit(hx("iron"), _full(c, -0.1)), 5.1)
    c.paint(rect(c, 13, 9, 2, 1) | rect(c, 14, 10, 1, 2), lit(hx("brass"), _full(c, 0.2)), 5.2)   # robinet
    # chopes et pichet de grès
    for k, mx in enumerate((20, 26, 38)):
        _mug(c, mx, 9 + (k == 1), 1303 + k)
    c.paint(rect(c, 31, 6, 5, 7) | rect(c, 32, 5, 3, 1), lit(hx("plaster_b"), np.where(c.x < 33, 0.15, -0.35)), 5.0)
    c.paint(rect(c, 36, 8, 1, 3), lit(hx("plaster_b"), _full(c, -0.4)), 5.0)
    return c


def _table(items):
    c = Canvas(32, 26)
    c.paint(rect(c, 5, 21, 27, 4), hx("drop_shadow"), alpha=0.33)
    # tréteaux en X sous le plateau
    for lx in (6, 24):
        c.paint(line_mask(c, lx - 2, 15, lx + 2, 23, 1.3) | line_mask(c, lx + 2, 15, lx - 2, 23, 1.3),
                ramp_pick(ramp("timber", 5), _full(c, -0.45 + (lx < 16) * 0.2), c.x, c.y, 0.5), 2.0)
    beam(c, rect(c, 6, 19, 19, 2), "x", 1310, light=-0.45)
    top = rect(c, 1, 7, 30, 7)
    _plank_top(c, top, 1311 + len(items))
    c.paint(rect(c, 1, 7, 30, 1), lit(hx("wood_light"), _full(c, 0.25)), 4.2)
    c.paint(rect(c, 1, 14, 30, 2), ramp_pick(ramp("timber", 5), _full(c, -0.4), c.x, c.y, 0.5), 3.4)    # chant
    c.paint(rect(c, 30, 8, 1, 8), lit(hx("timber_0"), _full(c, -0.3)), 3.4)
    for it in items:
        it(c)
    return c


def _bowl(c, x, y):
    c.paint(_ellipse(c, x, y, 3.5, 1.8), lit(hx("wood_a"), np.where(c.y < y, 0.25, -0.2)), 5.0)
    c.paint(_ellipse(c, x, y - 0.5, 2.2, 0.9), lit(mix(hx("dirt_a"), hx("ember_0"), 0.3), _full(c, 0.1)), 5.1)   # soupe


def _candle(c, x, y):
    c.paint(rect(c, x - 1, y + 3, 4, 1), lit(hx("brass"), _full(c, 0.1)), 5.0)
    c.paint(rect(c, x, y, 2, 3), lit(hx("linen"), np.where(c.x == x, 0.2, -0.2)), 5.2)
    c.paint(rect(c, x, y - 1, 1, 1), lit(hx("soot"), _full(c, 0.0)), 5.3)


def _bread(c, x, y):
    loaf = _ellipse(c, x, y, 4.5, 2.5)
    c.paint(loaf, lit(mix(hx("straw_2"), hx("wood_a"), 0.45), np.where(c.y < y, 0.3, -0.25) - (np.abs(c.x - x) < 0.6) * 0.2), 5.0)


def _board(c, x, y):
    c.paint(rect(c, x, y, 9, 3), lit(hx("wood_light"), np.where(c.y == y, 0.2, -0.1)), 4.6)
    c.paint(rect(c, x + 2, y + 1, 6, 1), lit(hx("iron"), _full(c, 0.3)), 4.8)                    # couteau
    c.paint(rect(c, x + 8, y + 1, 2, 1), lit(hx("wood_dark"), _full(c, 0.0)), 4.8)


def _onions(c, x, y):
    for k in range(3):
        c.paint(_ellipse(c, x + k * 2.5, y + (k % 2), 1.4, 1.2), lit(mix(hx("straw_1"), hx("ember_1"), 0.3), _full(c, 0.1) - (k == 2) * 0.2), 5.0)


@prop("table", pivot=(8, 23), footprint=(-6, -10, 28, 11))
def table():
    """Table de la salle sur tréteaux : deux écuelles de soupe, une chope, une chandelle."""
    return _table([lambda c: _bowl(c, 8, 10), lambda c: _bowl(c, 22, 11), lambda c: _mug(c, 13, 7, 1320),
                   lambda c: _candle(c, 17, 6)])


@prop("kitchen_table", pivot=(8, 23), footprint=(-6, -10, 28, 11))
def kitchen_table():
    """Table de travail de la cuisine : planche à découper et couteau, pain, oignons."""
    return _table([lambda c: _board(c, 4, 9), lambda c: _bread(c, 20, 10), lambda c: _onions(c, 14, 8)])


@prop("dresser", pivot=(8, WALL_H - 1), footprint=(-6, -6, 28, 7))
def dresser():
    """Vaisselier adossé au mur : bas fermé de deux portes, trois étagères d'écuelles dressées,
    de pichets et de bouteilles."""
    c = Canvas(32, WALL_H)
    c.drop_shadow(18, WALL_H - 2, 15, 2.5)
    x0, x1, top = 2, 30, 9
    # montants et fond
    back = rect(c, x0, top, x1 - x0, WALL_H - 2 - top)
    c.paint(back, ramp_pick(ramp("timber", 5), -0.55 + (noise(c.x * 3, c.y * 0.3, 1330, 1.5) - 0.5) * 0.3, c.x, c.y, 0.5), 1.5)
    for sx in (x0, x1 - 2):
        beam(c, rect(c, sx, top - 2, 2, WALL_H - top), "y", 1331 + sx, light=0.15 if sx == x0 else -0.35)
    beam(c, rect(c, x0 - 1, top - 3, x1 - x0 + 2, 2), "x", 1333, light=0.2)                  # corniche
    shelves = (top + 9, top + 18)
    for sy in shelves:
        beam(c, rect(c, x0, sy, x1 - x0, 2), "x", 1334 + sy, light=0.15)
    # bas fermé : deux portes à panneaux
    low = rect(c, x0, top + 20, x1 - x0, WALL_H - 2 - top - 20)
    ld = -0.05 - np.isin(c.x, [x0 + 1, 15, 16, x1 - 2]) * 0.4 - np.isin(c.y, [top + 21, WALL_H - 3]) * 0.3
    c.paint(low, ramp_pick(ramp("timber", 5), ld + (c.x < 16) * 0.1, c.x, c.y, 0.5), 2.5)
    c.paint(rect(c, 13, top + 26, 1, 2) | rect(c, 18, top + 26, 1, 2), lit(hx("iron"), _full(c, 0.2)), 2.7)
    # écuelles dressées sur l'étagère du haut, pichets et bouteilles en dessous
    for k in range(4):
        px = x0 + 4 + k * 6
        plate = _ellipse(c, px + 1.5, shelves[0] - 3.5, 2.6, 3.3)
        c.paint(plate, lit(mix(hx("plaster_b"), hx("wood_a"), (k % 2) * 0.6), _full(c, 0.15) - (c.x > px + 1) * 0.3), 3.0)
    for k, (bx, col) in enumerate(((x0 + 3, "glass_dark"), (x0 + 8, "plaster_b"), (x0 + 14, "glass_dark"), (x0 + 19, "brass"))):
        h = 7 if col == "glass_dark" else 5
        body = rect(c, bx, shelves[1] - h, 3 + (col != "glass_dark"), h)
        neck = rect(c, bx + 1, shelves[1] - h - 2, 1, 2) if col == "glass_dark" else rect(c, bx, shelves[1] - h - 1, 4, 1)
        c.paint(body | neck, lit(hx(col), np.where(c.x == bx, 0.35, -0.2)), 3.0)
    return c


# --- Escalier -------------------------------------------------------------------------------

@prop("stairs", pivot=(8, WALL_H - 1), footprint=(-6, -14, 28, 15))
def stairs():
    """Escalier droit de meunier qui monte vers les chambres : marches de chêne vues de face,
    de plus en plus hautes à l'écran, limons de part et d'autre, rampe à gauche, trémie sombre
    en haut (le plancher de l'étage)."""
    c = Canvas(32, WALL_H)
    c.drop_shadow(18, WALL_H - 2, 15, 2.5)
    x0, x1 = 4, 28
    n, step = 8, 5
    # trémie : l'ouverture dans le plafond, où l'escalier disparaît
    c.paint(rect(c, x0 - 1, 0, x1 - x0 + 2, 6), lit(hx("void"), _full(c, 0.0)), 0.3)
    c.paint(rect(c, x0 - 2, 5, x1 - x0 + 4, 2), ramp_pick(ramp("timber", 5), _full(c, 0.1), c.x, c.y, 0.5), 2.0)
    for i in range(n):
        y_tread = WALL_H - 4 - (i + 1) * step + 1
        tread = rect(c, x0, y_tread, x1 - x0, 2)
        riser = rect(c, x0, y_tread + 2, x1 - x0, step - 2)
        worn = np.exp(-((c.x + 0.5 - 16) / 5) ** 2) * 0.25
        c.paint(tread, ramp_pick(ramp("timber", 5), 0.6 + worn - i * 0.04 + (noise(c.x * 0.3, c.y * 3, 1340 + i, 1.5) - 0.5) * 0.4, c.x, c.y, 0.5), 2.0 + i * 0.4)
        c.paint(riser, ramp_pick(ramp("timber", 5), -0.7 - i * 0.03 + (noise(c.x * 0.3, c.y * 3, 1350 + i, 1.5) - 0.5) * 0.3, c.x, c.y, 0.5), 1.8 + i * 0.4)
    # limons (planches de côté), du sol à la trémie
    for sx in (x0 - 3, x1):
        beam(c, rect(c, sx, 6, 3, WALL_H - 7), "y", 1360 + sx, light=0.15 if sx < 16 else -0.4)
    # rampe : poteau de départ et main courante qui file vers le haut
    beam(c, rect(c, 0, WALL_H - 20, 3, 19), "y", 1370, light=0.25)
    c.paint(rect(c, 0, WALL_H - 21, 3, 1), lit(hx("wood_light"), _full(c, 0.3)), 4.0)
    beam(c, line_mask(c, 1.5, WALL_H - 20, 1.5, 7, 1.6), "y", 1371, light=0.1)
    return c


# --- Table d'alchimiste (M4-5d) ---------------------------------------------------------------

ALCH_H = 38        # plus haute qu'une table : l'alambic dépasse du plateau
ALCH_LIGHT = {"color": "#ff9446", "energy": 0.45, "range": 44, "always": True, "flicker": 0.18,
              "offset": [15, -14]}


@prop("alchemy_table", pivot=(8, ALCH_H - 3), footprint=(-6, -10, 28, 11), light=ALCH_LIGHT)
def alchemy_table():
    """Table d'alchimiste prêtée par l'aubergiste, dans sa cuisine : plateau de
    planches tachées, réchaud de fer et ses braises, alambic de cuivre (cucurbite, chapiteau, bec
    qui descend vers une fiole de verre), mortier de pierre et son pilon, deux fioles de couleur."""
    c = Canvas(32, ALCH_H)
    dy = ALCH_H - 26          # même table que celle de la cuisine, descendue de dy
    c.paint(rect(c, 5, 21 + dy, 27, 4), hx("drop_shadow"), alpha=0.33)
    for lx in (6, 24):
        c.paint(line_mask(c, lx - 2, 15 + dy, lx + 2, 23 + dy, 1.3) | line_mask(c, lx + 2, 15 + dy, lx - 2, 23 + dy, 1.3),
                ramp_pick(ramp("timber", 5), _full(c, -0.45 + (lx < 16) * 0.2), c.x, c.y, 0.5), 2.0)
    beam(c, rect(c, 6, 19 + dy, 19, 2), "x", 1410, light=-0.45)
    top = rect(c, 1, 7 + dy, 30, 7)
    _plank_top(c, top, 1411)
    # taches et brûlures sur le plateau
    stain = top & (noise(c.x * 0.7, c.y * 0.9, 1412, 2.0) > 0.68)
    c.paint(stain, lit(mix(hx("wood_dark"), hx("soot"), 0.4), _full(c, -0.1)), 4.1)
    c.paint(rect(c, 1, 7 + dy, 30, 1), lit(hx("wood_light"), _full(c, 0.25)), 4.2)
    c.paint(rect(c, 1, 14 + dy, 30, 2), ramp_pick(ramp("timber", 5), _full(c, -0.4), c.x, c.y, 0.5), 3.4)
    c.paint(rect(c, 30, 8 + dy, 1, 8), lit(hx("timber_0"), _full(c, -0.3)), 3.4)
    ty = 12 + dy              # là où les objets posent sur le plateau
    # réchaud de fer, braises qui rougeoient par la grille
    c.paint(rect(c, 18, ty - 5, 11, 5), lit(hx("iron"), np.where(c.x < 20, 0.25, -0.15) - (c.y == ty - 1) * 0.2), 5.0)
    grill = rect(c, 19, ty - 4, 9, 2) & (c.x % 2 == 0)
    c.paint(grill, ramp_pick(ramp("ember", 4), (hash2(c.x, c.y, 1413) - 0.2) * 1.4, c.x, c.y, 0.8), 5.2)
    # cucurbite de cuivre sur le réchaud, chapiteau au-dessus
    cx = 23.5
    pot = _ellipse(c, cx, ty - 9, 4.6, 4.2)
    lp = 0.5 - (c.x + 0.5 - cx) / 4.6 * 0.7 - (c.y - (ty - 9)) * 0.08
    c.paint(pot, lit(hx("item_bronze"), quant(lp, c.x, c.y, 4)), 6.0)
    c.paint(rect(c, int(cx) - 1, ty - 15, 3, 3), lit(hx("item_bronze_dark"), np.where(c.x < cx, 0.1, -0.3)), 6.0)   # col
    cap = _ellipse(c, cx, ty - 17, 3.4, 2.6)
    c.paint(cap, lit(hx("item_bronze"), quant(0.4 - (c.x + 0.5 - cx) / 3.4 * 0.7, c.x, c.y, 3)), 6.4)
    c.paint(rect(c, int(cx) - 2, ty - 19, 2, 1), lit(hx("item_brass_light"), _full(c, 0.4)), 6.6)          # reflet
    # bec du chapiteau qui descend vers la fiole de recette, à gauche
    beak = line_mask(c, cx - 3, ty - 17, 13.5, ty - 9, 1.0)
    c.paint(beak, lit(hx("item_bronze_dark"), _full(c, 0.15)), 6.2)
    flask = _ellipse(c, 12.5, ty - 3, 3.0, 2.8) | rect(c, 12, ty - 9, 2, 5)
    c.paint(flask, lit(hx("glass_sky"), np.where(c.x < 12, 0.35, -0.15)), 5.5)
    c.paint(_ellipse(c, 12.5, ty - 2.2, 2.4, 1.6) & (c.y >= ty - 3), lit(hx("plant_heather"), _full(c, 0.1)), 5.6)  # distillat
    # mortier de pierre et pilon, à gauche
    mort = _ellipse(c, 5.5, ty - 2, 3.6, 2.6) & (c.y >= ty - 3)
    c.paint(mort, lit(hx("stone_b"), np.where(c.x < 5, 0.3, -0.25)), 5.2)
    c.paint(rect(c, 2, ty - 4, 8, 1), lit(hx("stone_a"), _full(c, 0.3)), 5.3)
    c.paint(line_mask(c, 6, ty - 4, 8.5, ty - 9, 1.0), lit(hx("wood_light"), _full(c, 0.1)), 5.6)
    # deux petites fioles bouchées
    for k, (fx, col) in enumerate(((16, "moss"), (29, "plant_bell_purple"))):
        body = rect(c, fx - 1, ty - 4, 2 + (k == 0), 4)
        c.paint(body, lit(hx(col), np.where(c.x == fx - 1, 0.35, -0.15)), 5.4)
        c.paint(rect(c, fx - 1, ty - 6, 1 + (k == 0), 2), lit(hx("glass_sky"), _full(c, 0.2)), 5.4)
        c.paint(rect(c, fx - 1, ty - 7, 1 + (k == 0), 1), lit(hx("wood_a"), _full(c, 0.0)), 5.5)
    return c


# Banc de la salle : le banc de la cour, calé sur la grille comme les tables (sa case et celle de droite).
prop("inn_bench", pivot=(8, 21), footprint=(-6, -5, 28, 5))(bench)
