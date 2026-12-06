"""assetgen.interior — version 0.2.0

Intérieurs (M2-5, Q12 : « une carte à part ») : de quoi dessiner une pièce vue en trois-quarts.
- `floor` : plancher de mélèze, planches d'est en ouest à joints décalés, raccordable (64 × 64) ;
- `wall` : mur du fond vu de face, deux cases de haut (enduit à la chaux au-dessus d'une
  sablière, lambris de planches en bas, plinthe), raccordable de gauche à droite (16 × 32) ;
- `sill` : seuil de pierre d'une porte percée dans le mur de devant (16 × 16) ;
- `wall_window` : le mur du fond percé d'une fenêtre à petits carreaux sertis de plomb (M2-6) ;
- couleurs du vide (au-delà des murs) et de l'arête des murs vus d'en haut.

Lumière du haut-gauche, ombres froides, tramage Bayer, comme le reste.
"""
import numpy as np

from buildings import ramp, ramp_pick, rect
from core import PAL, Canvas, hash2, hx, lit, mix, noise, quant

FLOOR = 64
CELL = 16


def floor():
    """Planches de 5 px de large, longues de 16 à 32 px, joints décalés ; clous aux abouts ;
    usure plus claire au milieu des planches, nœuds sombres. Raccordable dans les deux sens."""
    c = Canvas(FLOOR, FLOOR)
    row = np.minimum(c.y // 5, 12)                     # 13 rangs de 5 px (le dernier de 4 px)
    length = 16 + (hash2(row, 0, 900) * 2).astype(int) * 16          # 16 ou 32 px
    shift = (hash2(row, 1, 900) * 4).astype(int) * 8
    u = (c.x + shift) % FLOOR
    plank = (u // length) + row * 13
    v = c.y - np.minimum(c.y // 5, 12) * 5
    edge_top = v == 0
    joint = (u % length) == 0
    base = mix(hx("wood_a"), hx("wood_light"), hash2(plank, 2, 900) * 0.55)
    base = mix(base, hx("wood_b"), hash2(plank, 3, 900) * 0.35)
    grain = noise(c.x * 0.25, c.y * 2.2, 901, 1.5, period=FLOOR // 6) - 0.5
    l = -0.05 + grain * 0.35 + (v == 1) * 0.15 - (v == 4) * 0.12
    l = l - edge_top * 0.65 - joint * 0.55
    knot = (hash2(c.x // 3, c.y // 2, 902) > 0.985) & ~edge_top
    l = l - knot * 0.45
    rgb = lit(base, quant(l, c.x, c.y, 4))
    nail = ((u % length) == 2) & (v == 2)
    rgb = np.where(nail[..., None], lit(hx("iron"), np.full(c.x.shape, -0.1)), rgb)
    c.paint(np.ones(c.x.shape, bool), rgb, 2.0 - edge_top * 1.2 - joint * 0.8)
    return c


def wall():
    """Mur du fond de la salle : enduit de chaux taché, sablière de chêne, lambris de planches
    verticales à hauteur d'appui, plinthe sombre. Deux cases de haut, raccordable en x."""
    c = Canvas(CELL, 2 * CELL)
    beam_y, panel_y, base_y = 6, 15, 29
    # enduit, plus sombre en haut (loin de la lumière des fenêtres)
    pl = 0.05 - (beam_y - c.y) * 0.04 + (noise(c.x, c.y, 910, 3, period=CELL // 3) - 0.5) * 0.3
    stain = noise(c.x * 0.5, c.y, 911, 4, period=CELL // 4 * 2) > 0.7
    c.paint(c.y < panel_y, lit(mix(hx("plaster_a"), hx("plaster_stain"), stain * 0.5), quant(pl, c.x, c.y, 3)), 1.0)
    # sablière (poutre horizontale) entre le haut et le bas de l'enduit
    by = (c.y >= beam_y) & (c.y < beam_y + 3)
    lb = np.where(c.y == beam_y, 0.3, np.where(c.y == beam_y + 2, -0.45, -0.05))
    lb = lb + (noise(c.x * 0.3, c.y * 3, 912, 1.5, period=CELL // 3) - 0.5) * 0.4
    c.paint(by, ramp_pick(ramp("timber", 5), lb, c.x, c.y, 0.5), 3.0)
    # lambris : planches verticales de 4 px, couvre-joint clair, chapeau en haut
    pan = (c.y >= panel_y) & (c.y < base_y)
    lp = -0.15 - ((c.x % 4) == 0) * 0.4 + ((c.x % 4) == 1) * 0.15 + (hash2(c.x // 4, 0, 913) - 0.5) * 0.25
    lp = lp + (noise(c.x * 3, c.y * 0.3, 914, 1.5, period=CELL) - 0.5) * 0.25
    c.paint(pan, ramp_pick(ramp("timber", 5), lp, c.x, c.y, 0.5), 2.0)
    c.paint(c.y == panel_y, lit(hx("wood_light"), np.full(c.x.shape, 0.2)), 2.6)
    c.paint(c.y == panel_y + 1, lit(hx("wood_dark"), np.full(c.x.shape, -0.3)), 2.2)
    # plinthe, puis l'ombre du mur sur le plancher (dernière ligne)
    c.paint((c.y >= base_y) & (c.y < 31), lit(hx("wood_dark"), np.where(c.y == base_y, 0.0, -0.4)), 2.4)
    c.paint(c.y == 31, lit(hx("soot"), np.full(c.x.shape, -0.2)), 0.5)
    return c


def wall_window():
    """Mur du fond percé d'une fenêtre (M2-6) : embrasure profonde dans l'enduit, petits carreaux
    sertis de plomb (le jour du dehors), appui de chêne ; le lambris continue dessous.
    La lumière qui entre est une vraie lumière du jeu (Interior, selon l'heure)."""
    c = wall()
    x0, x1, y0, y1 = 3, 13, 2, 14
    # embrasure : l'épaisseur du mur, plus claire à gauche (lumière du haut-gauche)
    emb = rect(c, x0 - 1, y0 - 1, x1 - x0 + 2, y1 - y0 + 1)
    c.paint(emb, lit(hx("plaster_a"), np.where(c.x < x0, 0.25, np.where(c.x >= x1, -0.45, -0.1))), 0.6)
    # carreaux en losange, plomb sombre
    glass = rect(c, x0 + 1, y0 + 1, x1 - x0 - 2, y1 - y0 - 2)
    u, v = c.x - x0, c.y - y0
    lead = ((u + v) % 4 == 0) | ((u - v) % 4 == 0)
    sky = mix(hx("glass_sky"), hx("plaster_a"), np.clip((c.y - y0) / (y1 - y0), 0, 1) * 0.25)
    c.paint(glass, lit(sky, 0.25 - (c.y - y0) * 0.03 + (hash2(u // 2, v // 2, 925) - 0.5) * 0.1), 0.2)
    c.paint(glass & lead, lit(hx("glass_dark"), np.full(c.x.shape, -0.3)), 0.4)
    # dormant et meneau de bois
    frame = emb & ~glass & rect(c, x0, y0, x1 - x0, y1 - y0)
    c.paint(frame, lit(hx("timber_1"), np.where(c.x == x0, 0.2, -0.25)), 1.2)
    c.paint(rect(c, 7, y0 + 1, 2, y1 - y0 - 2), lit(hx("timber_1"), np.where(c.x == 7, 0.15, -0.3)), 1.4)
    # appui : planche de chêne qui déborde
    c.paint(rect(c, x0 - 2, y1, x1 - x0 + 4, 2), lit(hx("wood_light"), np.where(c.y == y1, 0.3, -0.3)), 2.8)
    return c


def sill():
    """Seuil d'une porte du mur de devant : dalle de pierre usée au milieu, entre deux
    montants de bois ; on y voit le jour (bord du bas plus clair)."""
    c = Canvas(CELL, CELL)
    jamb = (c.x < 2) | (c.x >= CELL - 2)
    slab = ~jamb
    ls = 0.1 + (noise(c.x, c.y, 920, 2) - 0.5) * 0.35 + (c.y > 11) * 0.2 - (c.y < 2) * 0.4
    worn = np.abs(c.x + 0.5 - CELL / 2) < 4
    c.paint(slab, lit(mix(hx("stone_c"), hx("stone_a"), worn * 0.4), quant(ls, c.x, c.y, 4)), 1.5)
    c.paint(jamb, lit(hx("timber_1"), np.where(c.x < 2, 0.25, -0.35) + (c.x % 2 == 0) * 0.1), 4.0)
    return c


def build():
    out = {}
    for name, fn in (("floor", floor), ("wall", wall), ("wall_window", wall_window), ("sill", sill)):
        cv = fn()
        cv.save(f"interior/{name}.png", k=2.0)
        out[name] = {"texture": f"res://assets/interior/{name}.png", "normal": f"res://assets/interior/{name}_n.png",
                     "size": [cv.w, cv.h]}
    out["colors"] = {"void": PAL["colors"]["void"], "rim": PAL["colors"]["timber_1"],
                     "cap": PAL["colors"]["plaster_b"], "glass": PAL["colors"]["glass_sky"]}
    return out
