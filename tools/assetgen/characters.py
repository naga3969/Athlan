"""assetgen.characters — version 0.1.0

Personnages décrits en grilles de lettres (une lettre = une teinte de la palette du perso).
Tous les persos partagent la même silhouette : un nouveau PNJ = une nouvelle palette.

Planche : 3 colonnes (repos, pas A, pas B) x 4 lignes (bas, gauche, droite, haut).
Case de 16 x 24, pivot aux pieds (8, 23).
"""
import numpy as np

from core import box_blur, hx, normal_map, save_png

FRAME = (16, 24)
PIVOT = (8, 23)
DIRECTIONS = ["down", "left", "right", "up"]

BODY = [
    "....oooo....", "...oHHHHo...", "..oHHHHHHo..", "..oHhhhhHo..", "..oHsSSsHo..",
    "..oHSKSKHo..", "..oHsSSsHo..", "..ocHHHHco..", ".oCCcTTcCCo.", "oCCCcTTcCCco",
    "oCCCcTTcCCco", "oSCCcLLcCcSo", "osCCcTTcCcso", ".oCCcTTccCo.", ".oCCcTTcdCo.",
    ".odCCccCCdo.", "..oddddddo..", "...oPPoPPo..", "...oPPoPPo..", "...oBBoBBo..",
    "..obBBobBBo.", "..oooo.oooo.",
]

PALETTES = {
    "hero": {"o": "#1d1510", "H": "#45563c", "h": "#2c3826", "S": "#d4a27c", "s": "#b07e5e", "K": "#1d1510",
             "C": "#4f6042", "c": "#3a4832", "d": "#2c3826", "T": "#7a5a3a", "L": "#3b2a1e", "P": "#4a3e30",
             "B": "#2e2219", "b": "#4a3a2c"},
    "innkeeper": {"o": "#1d1510", "H": "#b8ab88", "h": "#8f8466", "S": "#d4a27c", "s": "#b07e5e", "K": "#1d1510",
                  "C": "#7a3a32", "c": "#5e2c26", "d": "#46201c", "T": "#d6cbb0", "L": "#a89e84", "P": "#5e2c26",
                  "B": "#3b2a1e", "b": "#5a4330"},
}


def _rows(direction):
    rows = list(BODY)
    if direction == "up":
        for i in (4, 5, 6):
            rows[i] = "..oHHHHHHo.."
        rows = [r.replace("T", "C") for r in rows]
    elif direction == "left":
        rows[5] = "..oSKSHHHo.."
        rows[4] = rows[6] = "..osSsHHHo.."
    elif direction == "right":
        rows[5] = "..oHHHSKSo.."
        rows[4] = rows[6] = "..oHHHsSso.."
    return rows


def _frame(rows, pal, phase):
    """Rend une case ; phase -1 = repos, 0/1 = jambe gauche/droite levée."""
    fw, fh = FRAME
    rgba = np.zeros((fh, fw, 4), dtype=np.uint8)
    ox, oy = 2, 1
    for r, row in enumerate(rows):
        for col, k in enumerate(row):
            if k == ".":
                continue
            lift = 1 if r >= 16 and phase >= 0 and ((phase == 0 and col < 6) or (phase == 1 and col >= 6)) else 0
            rgba[oy + r - lift, ox + col, :3] = hx(pal[k])
            rgba[oy + r - lift, ox + col, 3] = 255
    return rgba


def build():
    entries = {}
    fw, fh = FRAME
    for name, pal in PALETTES.items():
        sheet = np.zeros((fh * 4, fw * 3, 4), dtype=np.uint8)
        for d, direction in enumerate(DIRECTIONS):
            rows = _rows(direction)
            for f, phase in enumerate((-1, 0, 1)):
                sheet[d * fh:(d + 1) * fh, f * fw:(f + 1) * fw] = _frame(rows, pal, phase)
        alpha = sheet[..., 3] / 255.0
        hgt = box_blur(alpha, 1, 2) * 3.0
        nrm = np.dstack([normal_map(hgt, 2.0), sheet[..., 3]])
        save_png(f"characters/{name}.png", sheet)
        save_png(f"characters/{name}_n.png", nrm)
        entries[name] = {
            "texture": f"res://assets/characters/{name}.png",
            "normal": f"res://assets/characters/{name}_n.png",
            "frame": list(FRAME),
            "pivot": list(PIVOT),
            "directions": DIRECTIONS,
            "frames": 3,
        }
    return entries
