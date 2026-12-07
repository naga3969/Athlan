"""assetgen.coins — version 0.1.0

Pièces de l'Empire (M3-3b, INBOX du 2026-12-07, `docs/monde/monnaie.md`) : une image par pièce,
de la plus petite à la plus grande, chacune dans son métal :

    piastre : fer (percée au centre)     denier : bronze (croix frappée)
    liard   : argent (losange frappé)    ob      : or (anneau frappé)
    tournoi : grosse pièce d'or au cœur d'obsidienne noire

Elles s'affichent à côté du texte (bourse, valeur des objets), à l'échelle 1 : leur taille
grandit avec leur valeur (8 à 13 px) pour qu'on les distingue aussi à la forme. Dessin
calculé (disque, tranche éclairée en haut à gauche, sombre en bas à droite), puis le contour
sombre côté ombre, comme les icônes d'objets (DA § Interface).

Sorties : `game/assets/coins/<pièce>.png` et la planche `docs/apercu_pieces.png`
(sur le fond des panneaux, avec leur nom).
"""
import os

import numpy as np
from PIL import Image

from core import REPO, hx, save_png

# Du plus petit au plus grand, comme `Money.UNITS` à l'envers.
# diamètre, (clair, moyen, sombre), motif frappé au centre.
COINS = {
    "piastre": (8, ("item_steel", "item_iron_mid", "iron"), "trou"),
    "denier": (9, ("item_bronze_light", "item_bronze", "item_bronze_dark"), "croix"),
    "liard": (10, ("item_silver_light", "item_silver", "item_silver_dark"), "losange"),
    "ob": (11, ("item_gold_light", "item_gold", "item_gold_dark"), "anneau"),
    "tournoi": (13, ("item_gold_light", "item_gold", "item_gold_dark"), "obsidienne"),
}


def coin(name):
    """Pièce -> RGBA (diamètre + 1, pour le contour côté ombre)."""
    d, tones, mark = COINS[name]
    light, mid, dark = (np.array(hx(t), dtype=np.float64) for t in tones)
    size = d + 1
    rgb = np.zeros((size, size, 3))
    a = np.zeros((size, size))
    c = (d - 1) / 2.0
    r = d / 2.0
    for y in range(d):
        for x in range(d):
            dx, dy = x - c, y - c
            dist = (dx * dx + dy * dy) ** 0.5
            if dist > r - 0.25:
                continue
            a[y, x] = 1.0
            # Côté de la lumière (haut à gauche) : > 0 éclairé, < 0 à l'ombre.
            side = -(dx + dy) / max(dist, 0.001)
            if dist > r - 1.35:  # tranche relevée
                rgb[y, x] = light if side > 0.35 else (dark if side < -0.35 else mid)
            elif dist > r - 2.35 and side < -0.5:  # le champ creusé prend l'ombre de la tranche… en bas
                rgb[y, x] = mid
            elif dist > r - 2.35 and side > 0.5:  # … et en haut, sous la tranche éclairée
                rgb[y, x] = dark
            else:
                rgb[y, x] = mid
    ci = int(round(c))
    if mark == "trou":
        # Percée carrée au centre : on voit à travers, bord d'ombre en haut à gauche.
        h = [(ci - 1, ci - 1), (ci, ci - 1), (ci - 1, ci), (ci, ci)] if d % 2 == 0 else [(ci, ci)]
        for (x, y) in h:
            a[y, x] = 0.0
        x0, y0 = min(p[0] for p in h), min(p[1] for p in h)
        for (x, y) in h:
            if (x - 1, y) not in h:
                rgb[y, x - 1] = dark
            if (x, y - 1) not in h:
                rgb[y - 1, x] = dark
        for (x, y) in h:
            if (x + 1, y) not in h:
                rgb[y, x + 1] = light
            if (x, y + 1) not in h:
                rgb[y + 1, x] = light
        _ = (x0, y0)
    elif mark == "croix":
        for k in (-1, 0, 1):
            rgb[ci, ci + k] = dark
            rgb[ci + k, ci] = dark
        rgb[ci - 1, ci + 1] = light  # éclat sur le relief
    elif mark == "losange":
        for (x, y) in ((ci, ci - 1), (ci - 1, ci), (ci + 1, ci), (ci, ci + 1)):
            rgb[y, x] = dark
        rgb[ci, ci] = light
        rgb[ci - 1, ci - 1] = light
    elif mark == "anneau":
        for (x, y) in ((ci - 1, ci - 1), (ci, ci - 1), (ci + 1, ci - 1), (ci - 1, ci), (ci + 1, ci),
                       (ci - 1, ci + 1), (ci, ci + 1), (ci + 1, ci + 1)):
            rgb[y, x] = dark
        rgb[ci, ci] = light
        rgb[ci - 2, ci - 2] = light
    elif mark == "obsidienne":
        obs, glint = np.array(hx("item_obsidian")), np.array(hx("item_obsidian_light"))
        for y in range(d):
            for x in range(d):
                dx, dy = x - c, y - c
                dist = (dx * dx + dy * dy) ** 0.5
                if dist <= 3.4:
                    rgb[y, x] = obs
        # Reflet de la pierre polie, en haut à gauche ; liseré d'or sombre autour du cœur.
        for (x, y) in ((ci - 2, ci - 1), (ci - 1, ci - 2), (ci - 1, ci - 1)):
            rgb[y, x] = glint
        rgb[ci - 2, ci - 2] = np.array(hx("item_silver_light"))
        for y in range(d):
            for x in range(d):
                dx, dy = x - c, y - c
                dist = (dx * dx + dy * dy) ** 0.5
                if 3.4 < dist <= 4.4 and -(dx + dy) < 0:
                    rgb[y, x] = dark
    solid = a > 0
    left = np.zeros_like(solid)
    left[:, 1:] = solid[:, :-1]
    up = np.zeros_like(solid)
    up[1:, :] = solid[:-1, :]
    ring = (left | up) & ~solid
    # Pas de contour dans la percée de la piastre : on doit voir à travers.
    if mark == "trou":
        inner = np.zeros_like(ring)
        inner[ci - 2:ci + 2, ci - 2:ci + 2] = True
        ring &= ~inner
    rgb[ring] = hx("outline")
    a[ring] = 1.0
    return np.dstack([np.clip(np.round(rgb), 0, 255), np.round(a * 255)]).astype(np.uint8)


def build():
    out = {}
    for name in COINS:
        save_png(f"coins/{name}.png", coin(name))
        out[name] = f"res://assets/coins/{name}.png"
    preview(os.environ.get("ASSETGEN_COINS_SHEET") or os.path.join(REPO, "docs", "apercu_pieces.png"))
    return out


def preview(path, scale=4):
    """Planche de relecture : les cinq pièces à l'échelle 1 et grossies, sur le fond des panneaux."""
    import ui
    gl = ui.glyphs()
    cw, ch = 64, 44
    w, h = len(COINS) * cw + 8, ch + 8
    img = np.zeros((h, w, 4), dtype=np.uint8)
    img[..., :3] = hx("wood_dark")
    img[..., 3] = 255
    text = hx("linen")

    def paste(arr, x0, y0):
        al = arr[..., 3:].astype(np.float64) / 255.0
        hh, ww = arr.shape[:2]
        region = img[y0:y0 + hh, x0:x0 + ww, :3].astype(np.float64)
        img[y0:y0 + hh, x0:x0 + ww, :3] = np.round(region * (1 - al) + arr[..., :3] * al).astype(np.uint8)

    for i, name in enumerate(COINS):
        ox = 4 + i * cw
        c = coin(name)
        big = np.repeat(np.repeat(c, 2, axis=0), 2, axis=1)
        paste(c, ox + 6, 4 + 14 - c.shape[0] // 2)
        paste(big, ox + 22, 4 + 14 - big.shape[0] // 2)
        label = name
        tw = sum(gl[k].shape[1] + ui.SPACING for k in label if k in gl)
        tx, ty = ox + max(0, (cw - tw) // 2), 4 + 32
        for k in label:
            g = gl.get(k)
            if g is None:
                continue
            gh, gw = g.shape
            ys, xs = np.nonzero(g)
            for yy, xx in zip(ys, xs):
                if tx + xx < w and ty + yy < h:
                    img[ty + yy, tx + xx, :3] = text
            tx += gw + ui.SPACING
    out = Image.fromarray(img).resize((w * scale, h * scale), Image.NEAREST)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out.save(path, optimize=True)
    return path
