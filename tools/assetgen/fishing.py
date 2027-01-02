"""assetgen.fishing — version 0.2.0

La pêche (M4-6a, M4-6b, docs/mecaniques/peche.md § 3) :

- `fx/rod_side.png`, `fx/rod_down.png`, `fx/rod_up.png` : la canne tenue par le héros, quatre
  images côte à côte (tenue, pliée par le poisson, penchée vers le haut ou la gauche, vers le bas ou la droite). De profil, elle est tournée vers la gauche ; le jeu
  la retourne pour la droite.
- `fx/float.png` : le flotteur de liège, trois images (il flotte, il frémit, il s'enfonce).
- `fx/rings.png` : les ronds dans l'eau, trois images de plus en plus larges et lâches.
- `fx/fish_shadow.png` : l'ombre du poisson qui se défend, cernée de remous ; en colonnes, petit (deux battements de
  queue) puis gros (deux) ; en lignes, tourné vers la droite, puis vers le bas.
- `fx/grasshopper.png` : la sauterelle, posée puis en l'air, tournée vers la gauche.

Les points du manifeste (`offset`, `tip`) sont comptés depuis les pieds du héros ; la ligne est
tracée par le jeu, de la pointe de la canne au flotteur. Pas de normal map : ces dessins d'un
pixel de large n'ont pas de relief.
"""
import numpy as np

from core import BAYER, grid, hx, save_png

# Talon, point de courbure et pointe de la canne, depuis les pieds du héros (voir characters.py :
# la main est à 13 px du sol).
RODS = {
    "side": {"hold": [(4, -10), (-10, -22), (-21, -32)], "bend": [(4, -10), (-15, -28), (-25, -19)],
             "neg": [(4, -10), (-7, -36), (-20, -37)], "pos": [(4, -10), (-19, -17), (-25, -4)]},
    "down": {"hold": [(-5, -17), (-8, -6), (-9, 4)], "bend": [(-5, -17), (-10, -3), (-7, 9)],
             "neg": [(-5, -17), (-17, -10), (-21, 3)], "pos": [(-5, -17), (7, -9), (13, 4)]},
    "up": {"hold": [(6, -9), (8, -24), (9, -37)], "bend": [(6, -9), (7, -30), (13, -32)],
           "neg": [(6, -9), (-5, -31), (-13, -29)], "pos": [(6, -9), (20, -28), (25, -21)]},
}
FRAMES = ["hold", "bend", "neg", "pos"]
MARGIN = 2


def _curve(points):
    """Pixels d'une courbe de Bézier (talon, courbure, pointe), sans doublon, dans l'ordre."""
    (x0, y0), (x1, y1), (x2, y2) = points
    out = []
    for t in np.linspace(0, 1, 160):
        p = (round((1 - t) ** 2 * x0 + 2 * t * (1 - t) * x1 + t * t * x2),
             round((1 - t) ** 2 * y0 + 2 * t * (1 - t) * y1 + t * t * y2))
        if not out or out[-1] != p:
            out.append(p)
    return out


def rods():
    entries = {}
    for name, poses in RODS.items():
        curves = [_curve(poses[k]) for k in FRAMES]
        every = [p for c in curves for p in c]
        x0, y0 = min(p[0] for p in every) - MARGIN, min(p[1] for p in every) - MARGIN
        w = max(p[0] for p in every) - x0 + MARGIN + 1
        h = max(p[1] for p in every) - y0 + MARGIN + 1
        sheet = np.zeros((h, w * len(FRAMES), 4), dtype=np.uint8)
        for f, curve in enumerate(curves):
            n = len(curve)
            # ombre d'abord (dessous et à droite), sur la moitié épaisse ; puis le bois
            for i, (x, y) in enumerate(curve):
                if i < n * 0.55:
                    sheet[y - y0 + 1, f * w + x - x0, :] = [*hx("timber_1").astype(int), 255]
            for i, (x, y) in enumerate(curve):
                col = "leather_dark" if i < 5 else "wood_light" if i < n * 0.7 else "straw_2"
                sheet[y - y0, f * w + x - x0, :] = [*hx(col).astype(int), 255]
        save_png(f"fx/rod_{name}.png", sheet)
        entries[name] = {"texture": f"res://assets/fx/rod_{name}.png", "offset": [x0, y0], "size": [w, h],
                         "tips": [list(poses[k][2]) for k in FRAMES]}
    return entries


FLOAT_LEGEND = {"e": "item_wax_red_light", "E": "item_wax_red", "p": "linen", "q": "item_parchment_shade",
                "k": "outline", "g": "water_glint", "d": "water_deep"}
# 9 × 9, la ligne d'eau passe au rang 6.
FLOATS = [
    ["....k", "....e", "...eeE", "...eEE", "...ppq", "...pqq", "..gggdd", "...ddd", ""],
    ["", ".....k", ".....eE", "....eEE", "....ppq", "...pqq", ".ggggggd", "..ddddd", ""],
    ["", "", "", "", "", "....e", "..gggEd", ".gdddddg", "...ggg"],
]


def floats():
    n = 9
    sheet = np.zeros((n, n * len(FLOATS), 4), dtype=np.uint8)
    for f, rows in enumerate(FLOATS):
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch != ".":
                    sheet[y, f * n + x] = [*hx(FLOAT_LEGEND[ch]).astype(int), 255]
    save_png("fx/float.png", sheet)
    return {"texture": "res://assets/fx/float.png", "frame": n, "frames": len(FLOATS), "pivot": [4, 6]}


def rings():
    w, h, n = 25, 13, 3
    sheet = np.zeros((h, w * n, 4), dtype=np.uint8)
    x, y = grid(w, h)
    for f in range(n):
        rx, ry = 4.5 + f * 3.5, 2.0 + f * 1.9
        d = np.hypot((x - w // 2) / rx, (y - h // 2) / ry)
        ring = np.abs(d - 1) < 0.55 / ry
        ring &= BAYER[y & 3, x & 3] >= f * 0.22  # le rond se défait en s'élargissant
        for c, m in (("water_glint", ring & (x + y < w // 2 + h // 2)), ("water_light", ring & (x + y >= w // 2 + h // 2))):
            sheet[:, f * w:(f + 1) * w][m] = [*hx(c).astype(int), 255]
    save_png("fx/rings.png", sheet)
    return {"texture": "res://assets/fx/rings.png", "frame": [w, h], "frames": n}


# Ombres, tournées vers la droite, 17 × 17 : rangs centrés, de haut en bas.
SHADOWS = [
    ["..#...####", "..##.######.", "...#########", "..##.######.", "..#...####"],
    ["...##.####", "..##.######.", "...#########", ".##..######.", ".....####"],
    ["#.....#####", "##..#########", ".#.###########", "..#############", ".#.###########", "##..#########", "#.....#####"],
    ["..##..#####", ".##.#########", "..############", "..#############", ".#.###########", "#...#########", "......#####"],
]


def shadows():
    n = 17
    sheet = np.zeros((n * 2, n * len(SHADOWS), 4), dtype=np.uint8)
    for f, rows in enumerate(SHADOWS):
        cell = np.zeros((n, n), dtype=bool)
        y0, x0 = (n - len(rows)) // 2, (n - max(len(r) for r in rows)) // 2
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                cell[y0 + y, x0 + x] = ch == "#"
        for r, m in enumerate((cell, cell.T)):  # vers la droite, puis vers le bas
            # remous : l'eau brisée autour du dos, sans quoi l'ombre se perd la nuit
            edge = np.zeros_like(m)
            edge[1:-1, 1:-1] = (m[2:, 1:-1] | m[:-2, 1:-1] | m[1:-1, 2:] | m[1:-1, :-2]) & ~m[1:-1, 1:-1]
            yy, xx = np.indices(edge.shape)
            edge &= (xx + yy * 2) % 5 < 3
            sheet[r * n:(r + 1) * n, f * n:(f + 1) * n][edge] = [*hx("water_glint").astype(int), 255]
            sheet[r * n:(r + 1) * n, f * n:(f + 1) * n][m] = [*hx("outline").astype(int), 255]
    save_png("fx/fish_shadow.png", sheet)  # une ombre : pas de relief
    return {"texture": "res://assets/fx/fish_shadow.png", "frame": n}


# Claire et cernée : verte sur l'herbe, on ne la verrait pas.
HOPPER_LEGEND = {"g": "item_flower_yellow_light", "G": "leaf_5", "v": "outline", "k": "outline"}
HOPPERS = [
    ["", "....vv", "v..gvGv", ".vggGGGv", "gkgGGGGGv", ".v.v..v.v"],
    ["v", ".v.....gG", "..ggGGGGv", ".gkGGGvv", "..v.v..vvv", ".........v"],
]


def grasshopper():
    w, h = 11, 7
    sheet = np.zeros((h, w * 2, 4), dtype=np.uint8)
    for f, rows in enumerate(HOPPERS):
        for y, row in enumerate(rows):
            for x, ch in enumerate(row):
                if ch != ".":
                    sheet[y, f * w + x] = [*hx(HOPPER_LEGEND[ch]).astype(int), 255]
    save_png("fx/grasshopper.png", sheet)
    return {"texture": "res://assets/fx/grasshopper.png", "frames": 2, "pivot": [5, 6]}


def build():
    return {"rods": rods(), "float": floats(), "rings": rings(), "shadow": shadows(), "grasshopper": grasshopper(),
            "line": "#%02x%02x%02x" % tuple(int(v) for v in hx("item_parchment_shade"))}
