"""assetgen.lake — version 0.1.0

Rive du grand lac (M2-3b) : ponton de planches, barque amarrée, séchoir à filets.
La cabane du pêcheur est un bâtiment (`fisher_hut` dans buildings.py).

Même convention que props.py : pivot = point de contact au sol, emprise relative au pivot.
Lumière du haut-gauche, ombres froides, ombre portée en bas à droite.

**Ponton** : une case de ponton se pose dans le calque terrain (`=`, voir LEGENDE.md) ; le jeu
y met une planche à plat (`flat`, dessinée sous les personnages) choisie selon ses voisins :
`jetty_<bords>_<variante>`, où `bords` additionne 1 (rien à l'ouest : longeron et poteau à
l'ouest), 2 (rien à l'est) et 4 (rien au nord : bout du ponton, traverse et poteaux d'angle).
Deux variantes de planches (lignes paires et impaires) évitent la répétition.
"""
import numpy as np

from buildings import beam, ramp, ramp_pick, rect
from core import Canvas, hash2, hx, lit, mix, noise, quant
from courtyard import _full
from props import prop

JETTY_WEST, JETTY_EAST, JETTY_END = 1, 2, 4


# --- Ponton ------------------------------------------------------------------------------------

def _post(c, x0, top, bot, seed):
    """Pieu de mélèze qui dépasse du tablier : fût arrondi, tête claire usée."""
    shaft = rect(c, x0, top + 1, 3, bot - top - 1)
    l = np.where(c.x == x0, 0.3, np.where(c.x == x0 + 1, -0.05, -0.45)) + (hash2(c.x, c.y, seed) - 0.5) * 0.2
    c.paint(shaft, ramp_pick(ramp("timber", 5), l, c.x, c.y, 0.4), 6.0)
    c.paint(rect(c, x0, top, 3, 1), lit(hx("timber_4"), _full(c, 0.2)), 7.0)


def _jetty_tile(edges, variant):
    c = Canvas(19, 16)
    west, east, end = bool(edges & JETTY_WEST), bool(edges & JETTY_EAST), bool(edges & JETTY_END)
    seed = 7900 + variant * 31
    y0 = 2 if end else 0                              # le bout du ponton s'arrête un peu avant la case
    # ombre du tablier sur l'eau, à droite (côté opposé à la lumière)
    if east:
        c.paint(rect(c, 16, y0 + 2, 3, 16 - y0 - 2), hx("drop_shadow"), alpha=0.42)
    # planches posées en travers (4 px : 3 de bois, 1 de jour entre deux planches)
    deck = rect(c, 0, y0, 16, 16 - y0)
    row = np.floor((c.y - y0 + variant * 2) / 4)
    gap = ((c.y - y0 + variant * 2) % 4) == 3
    # bouts de planches inégaux sur les bords libres
    ragged = hash2(row, 7, seed) * 2
    deck &= ~((c.x < np.floor(ragged)) & west) & ~((c.x > 15 - np.floor(hash2(row, 8, seed) * 2)) & east)
    base_l = (hash2(row, 0, seed) - 0.5) * 0.5 + (noise(c.x * 0.3, c.y * 3, seed + 1, 1.5) - 0.5) * 0.45
    l = 0.12 + base_l - (((c.y - y0 + variant * 2) % 4) == 2) * 0.25   # bas de planche dans l'ombre
    plank = ramp_pick(ramp("timber", 5), l, c.x, c.y, 0.55)
    plank = mix(plank, hx("wood_light"), (hash2(row, 2, seed) > 0.75) * 0.25)   # planche plus neuve
    c.paint(deck & ~gap, plank, 3.0)
    c.paint(deck & gap, lit(mix(hx("timber_0"), hx("water_deep"), 0.4), _full(c, -0.2)), 1.0)   # jour entre les planches
    # clous sur les longerons (dessous du tablier, à 3 px des bords)
    nail = deck & ~gap & (((c.y - y0 + variant * 2) % 4) == 1) & np.isin(c.x, (3, 12))
    c.paint(nail, lit(hx("iron"), _full(c, 0.1)), 3.2)
    # longerons visibles sur les bords libres, pieux d'amarrage
    if west:
        beam(c, rect(c, 0, y0, 2, 16 - y0) & deck, "y", seed + 3, light=0.1)
        _post(c, 0, 3 + variant * 5, 9 + variant * 5, seed + 4)
    if east:
        beam(c, rect(c, 14, y0, 2, 16 - y0) & deck, "y", seed + 5, light=-0.25)
        _post(c, 13, 3 + variant * 5, 9 + variant * 5, seed + 6)
    if end:
        beam(c, rect(c, 0, y0, 16, 2), "x", seed + 7, light=0.15)          # traverse du bout
        c.paint(rect(c, 0, y0 - 1, 16, 1), lit(hx("water_light"), _full(c, 0.1)), 1.0)   # clapot
        _post(c, 1, 0, 6, seed + 8)
        _post(c, 12, 0, 6, seed + 9)
    return c


def _register_jetty():
    for edges in range(8):
        for variant in (0, 1):
            fn = (lambda e, v: lambda: _jetty_tile(e, v))(edges, variant)
            fn.__doc__ = "Une case de ponton à plat (bords %d, variante %d)." % (edges, variant)
            prop(f"jetty_{edges}_{variant}", pivot=(8, 15), footprint=(-8, -16, 16, 16), solid=False, flat=True)(fn)


_register_jetty()


# --- Barque ------------------------------------------------------------------------------------

@prop("boat", pivot=(24, 19), footprint=(-20, -8, 40, 8), solid=False)
def boat():
    """Barque à fond plat amarrée, vue de trois-quarts : bordé goudronné, plat-bord clair,
    deux bancs, une paire d'avirons couchés dedans ; l'amarre part de la proue, à gauche,
    vers le pieu du ponton. Un liseré clair marque la ligne de flottaison."""
    c = Canvas(48, 22)
    cx, cy, half, beam_w = 25.0, 10.0, 20.0, 6.5
    dx = (c.x + 0.5 - cx) / half
    w = beam_w * np.clip(1 - np.abs(dx) ** 2.2, 0, 1) ** 0.55       # demi-largeur vue de dessus
    dy = c.y + 0.5 - cy
    inside = (np.abs(dx) < 1) & (np.abs(dy) < w)
    side_h = 4.0 * np.clip(1 - np.abs(dx) ** 3, 0, 1)                # flanc visible sous le plat-bord
    side = (np.abs(dx) < 1) & (dy >= w) & (dy < w + side_h) & ~inside
    # reflet sombre et ronds dans l'eau autour de la coque
    ring = (np.abs(dx) < 1.12) & (dy > -w - 1) & (dy < w + side_h + 2.5) & ~inside & ~side
    c.paint(ring & (c.y >= cy), lit(hx("water_deep"), _full(c, -0.3)), alpha=0.45)
    wl = (np.abs(dx) < 1.04) & (np.abs(dy - (w + side_h + 0.5)) < 0.6) & (c.y > cy + 2)
    c.paint(wl & ~side, lit(hx("water_light"), _full(c, 0.2)), 1.0)
    # flanc : virures de bordé goudronnées
    strake = np.floor((dy - w) / 1.6)
    ls = -0.2 - (dy - w) * 0.08 + (hash2(strake, 0, 801) - 0.5) * 0.2 - dx * 0.15
    c.paint(side, lit(mix(hx("wood_dark"), hx("timber_1"), 0.5), quant(ls, c.x, c.y, 3)), 2.0)
    # intérieur : fond de planches dans l'ombre, membrures
    inner = inside & (np.abs(dy) < w - 1.3)
    li = -0.35 + dy / beam_w * 0.25 + (noise(c.x * 0.3, c.y * 2, 802, 1.5) - 0.5) * 0.3
    rib = inner & ((c.x % 5) == 0)
    c.paint(inner, ramp_pick(ramp("timber", 5), li, c.x, c.y, 0.5), 1.5)
    c.paint(rib, ramp_pick(ramp("timber", 5), li - 0.3, c.x, c.y, 0.3), 1.8)
    # plat-bord : liseré clair, plus sombre côté droit
    rim = inside & ~inner
    lr = 0.35 - dx * 0.35 + np.where(dy > 0, 0.1, -0.1)
    c.paint(rim, ramp_pick(ramp("timber", 5), lr, c.x, c.y, 0.4), 3.5)
    # bancs en travers
    for bx in (cx - 7, cx + 6):
        bench = inner & (np.abs(c.x + 0.5 - bx) < 1.6)
        beam(c, bench, "y", 803 + int(bx), light=0.2)
    # avirons couchés le long de la coque
    loom = inner & (np.abs(c.y + 0.5 - (cy - 1.5)) < 0.7) & (c.x > cx - 13) & (c.x < cx + 12)
    c.paint(loom, lit(hx("wood_light"), _full(c, 0.2)), 2.5)
    blade = inner & (np.abs(c.y + 0.5 - (cy - 1.5)) < 1.6) & (c.x >= cx + 9) & (c.x < cx + 14)
    c.paint(blade, lit(hx("wood_light"), _full(c, 0.05)), 2.5)
    # amarre : de la proue (gauche) vers le bord gauche de l'image, en léger mou
    t = np.clip((c.x + 0.5) / 6.0, 0, 1)
    rope = (c.x < 6) & (np.abs(c.y + 0.5 - (cy - 1 + np.sin(t * np.pi) * 1.5)) < 0.6)
    c.paint(rope, lit(hx("straw_1"), _full(c, -0.05)), 3.0)
    return c


# --- Séchoir à filets --------------------------------------------------------------------------

@prop("net_rack", pivot=(18, 31), footprint=(-17, -3, 35, 4))
def net_rack():
    """Séchoir à filets : deux perches fichées en terre et une traverse, un filet de chanvre qui
    pend en festons, flotteurs d'écorce en haut, pierres percées pour lester le bas."""
    c = Canvas(38, 34)
    base = 31
    c.drop_shadow(21, base, 16, 2.5)
    x0, x1, bar = 3, 32, 6
    # filet : pend de la traverse, bas en festons ; mailles en losange (on voit à travers)
    sag = bar + 18 + 3.0 * np.sin((c.x - x0) / (x1 - x0) * np.pi) - 2.0 * np.abs(np.sin((c.x - x0) / 9.5 * np.pi))
    net = (c.x > x0 + 2) & (c.x < x1) & (c.y > bar + 1) & (c.y < sag)
    mesh = net & ((((c.x + c.y) % 4) == 0) | (((c.x - c.y) % 4) == 0))
    lm = 0.2 - (c.y - bar) * 0.03 + (noise(c.x, c.y, 811, 3) - 0.5) * 0.4
    c.paint(mesh, lit(mix(hx("straw_1"), hx("linen"), 0.35), quant(lm, c.x, c.y, 3)), 2.0)
    hem = (c.x > x0 + 2) & (c.x < x1) & (np.abs(c.y + 0.5 - sag) < 0.8)
    c.paint(hem, lit(hx("straw_1"), _full(c, -0.1)), 2.2)
    # pierres de lest le long du bas, flotteurs le long du haut
    for k, sx in enumerate(range(x0 + 5, x1 - 1, 6)):
        sy = int(bar + 18 + 3.0 * np.sin((sx - x0) / (x1 - x0) * np.pi) - 2.0 * abs(np.sin((sx - x0) / 9.5 * np.pi)))
        st = rect(c, sx - 1, sy - 1, 3, 2)
        c.paint(st, lit(hx("stone_b"), np.where(c.x < sx, 0.25, -0.2)), 3.0)
    for k, fx in enumerate(range(x0 + 4, x1 - 1, 5)):
        fl = rect(c, fx, bar + 2, 3, 2)
        c.paint(fl, lit(hx("bark_a"), np.where(c.y == bar + 2, 0.3, -0.1)), 3.5)
    # perches et traverse
    for px in (x0, x1):
        beam(c, rect(c, px, bar - 3, 3, base - bar + 3), "y", 812 + px, light=0.1 if px == x0 else -0.15)
        c.paint(rect(c, px, base - 2, 3, 2), lit(hx("timber_0"), _full(c, -0.3)), 3.0)   # pied humide
    beam(c, rect(c, x0 - 1, bar, x1 - x0 + 5, 2), "x", 815, light=0.15)
    return c
