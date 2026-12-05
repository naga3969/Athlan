"""assetgen.characters — version 0.3.0

Personnages de 16 x 32 px (case de 24 x 36), construits membre par membre.

Chaque pose est une liste de pièces (masque, matière, profondeur) posées de l'arrière
vers l'avant. Les membres sont des capsules (segments épais) : une pose de marche
se décrit par quelques points (hanche, genou, pied, épaule, main).
Le modelé suit les règles de DA.md : lumière du haut-gauche, ombres froides,
paliers tramés, contour sombre côté ombre (bas et droite) seulement.

Planche : 5 colonnes (repos, puis 4 temps de marche) x 4 lignes (bas, gauche, droite, haut).
Pivot aux pieds (12, 34).
"""
import numpy as np

import interactions
from core import PAL, box_blur, grid, hx, lit, mix, normal_map, quant, save_png

FRAME = (24, 36)
PIVOT = (12, 34)
DIRECTIONS = ["down", "left", "right", "up"]
# Temps de marche : (amplitude du pas, rebond du corps). Repos, appui, passage, appui opposé, passage.
PHASES = [(0, 0), (1, 0), (0, -1), (-1, 0), (0, -1)]

# Matières : couleur de base (palette) et rondeur (0 = plat, 1 = très bombé).
CHARACTERS = {
    "hero": {
        "head": "hood",
        "body": "cloak",
        "colors": {"skin": "skin", "hair": "hair_brown", "hood": "hood_green", "cloak": "cloak_green",
                   "tunic": "leather", "belt": "leather_dark", "buckle": "brass", "legs": "trousers",
                   "boots": "boots", "eye": "eye", "sleeve": "cloak_green"},
    },
    "innkeeper": {
        "head": "hair",
        "body": "apron",
        "colors": {"skin": "skin", "hair": "hair_grey", "tunic": "vest_red", "shirt": "linen",
                   "apron": "apron", "belt": "leather_dark", "buckle": "brass", "legs": "trousers_dark",
                   "boots": "boots", "eye": "eye", "sleeve": "linen"},
    },
}
ROUND = {"skin": 0.9, "hair": 1.0, "hood": 1.0, "cloak": 0.8, "tunic": 0.8, "shirt": 0.8, "apron": 0.4,
         "belt": 0.3, "buckle": 0.2, "legs": 0.9, "boots": 0.8, "eye": 0.0, "sleeve": 0.9}

W, H = FRAME
X, Y = grid(W, H)


# --- Primitives -------------------------------------------------------------

def capsule(x0, y0, x1, y1, r):
    """Segment épais (membre) entre deux points, rayon r."""
    dx, dy = x1 - x0, y1 - y0
    L2 = dx * dx + dy * dy
    t = np.clip(((X + 0.5 - x0) * dx + (Y + 0.5 - y0) * dy) / L2, 0, 1) if L2 else np.zeros((H, W))
    return np.hypot(X + 0.5 - (x0 + t * dx), Y + 0.5 - (y0 + t * dy)) <= r


def ellipse(cx, cy, rx, ry):
    return ((X + 0.5 - cx) / rx) ** 2 + ((Y + 0.5 - cy) / ry) ** 2 <= 1


def trapeze(y0, y1, cx, w0, w1):
    """Tronc : largeur w0 en haut, w1 en bas, centré sur cx (bornes incluses)."""
    t = np.clip((Y - y0) / max(y1 - y0, 1), 0, 1)
    half = (w0 + (w1 - w0) * t) / 2
    return (Y >= y0) & (Y <= y1) & (np.abs(X + 0.5 - cx) <= half)


def rect(x0, y0, x1, y1):
    return (X >= x0) & (X <= x1) & (Y >= y0) & (Y <= y1)


# --- Poses ------------------------------------------------------------------

def _legs_front(parts, cx, stride, bob, z_back, far_dark):
    """Jambes vues de face (ou de dos) : le pied qui recule remonte et s'assombrit."""
    for side, sgn in (("l", -1), ("r", 1)):
        hx_ = cx + sgn * 1.9
        back = stride * sgn > 0
        foot_y = 33.0 - (2.0 if back else 0) - (1.0 if (not stride and bob and sgn < 0) else 0)
        leg = capsule(hx_, 21 + bob, hx_ + sgn * 0.3, foot_y - 1.5, 1.6)
        boot = capsule(hx_ + sgn * 0.3, foot_y - 3.5, hx_ + sgn * 0.4, foot_y - 0.6, 1.7)
        z = 1 if not back else 0
        parts.append((leg, "legs", z, far_dark if back else 0))
        parts.append((boot, "boots", z, far_dark if back else 0))


def _arms_front(parts, cx, stride, bob, z):
    for sgn in (-1, 1):
        sx = cx + sgn * 5.2
        swing = -stride * sgn
        hand_y = 21.5 + bob + swing * 1.0
        arm = capsule(sx, 12.5 + bob, sx + sgn * 0.6, hand_y - 1.6, 1.5)
        hand = ellipse(sx + sgn * 0.6, hand_y, 1.4, 1.3)
        parts.append((arm, "sleeve", z, 0))
        parts.append((hand, "skin", z, 0))


def pose_front(ch, stride, bob, back_view):
    """Vue de face (back_view=False) ou de dos (True)."""
    parts = []
    cx = 12.0
    _legs_front(parts, cx, stride, bob, 0, 0.35)
    body = ch["body"]
    if body == "cloak" and back_view:
        cape = trapeze(10 + bob, 25 + bob, cx, 12, 14) & ~(rect(0, 24 + bob, 23, 40) & (np.abs(X + 0.5 - cx) < 2))
        parts.append((cape, "cloak", 2, 0))
    torso = trapeze(11 + bob, 22 + bob, cx, 10, 10) | trapeze(11 + bob, 13 + bob, cx, 12, 11)
    parts.append((torso, "tunic" if body == "cloak" or back_view else "shirt", 2, 0))
    if body == "apron" and not back_view:
        vest_l = trapeze(11 + bob, 19 + bob, cx - 3.3, 3.6, 3.6)
        vest_r = trapeze(11 + bob, 19 + bob, cx + 3.3, 3.6, 3.6)
        parts.append((vest_l | vest_r, "tunic", 3, 0))
        parts.append((trapeze(17 + bob, 26 + bob, cx, 8, 10), "apron", 4, 0))
    if body == "apron" and back_view:
        parts.append((trapeze(11 + bob, 19 + bob, cx, 10, 10), "tunic", 3, 0))
    parts.append((rect(cx - 5, 19 + bob, cx + 4, 20 + bob) & torso, "belt", 4 if body == "cloak" else 3, 0))
    if not back_view:
        parts.append((rect(cx - 1, 19 + bob, cx, 20 + bob), "buckle", 5, 0))
    if body == "cloak":
        # Tunique qui descend en jupe courte sur les cuisses.
        parts.append((trapeze(21 + bob, 24 + bob, cx, 10, 11), "tunic", 3, 0))
    _arms_front(parts, cx, stride, bob, 5)
    if body == "cloak":
        mantle = ellipse(cx, 12.5 + bob, 6.6, 3.2) & (Y >= 10 + bob)
        parts.append((mantle, "cloak", 6, 0))
    _head_front(parts, ch, cx, bob, back_view)
    return parts


def _head_front(parts, ch, cx, bob, back_view):
    hy = 6.5 + bob
    if ch["head"] == "hood":
        parts.append((ellipse(cx, hy, 4.3, 4.5), "hood", 7, 0))
        if not back_view:
            face = ellipse(cx, hy + 1.2, 2.7, 3.0)
            parts.append((face, "skin", 8, 0))
            parts.append((rect(cx - 2, hy - 1.5, cx + 1, hy - 1.5) & face, "hair", 9, 0))
            parts.append((rect(cx - 2, hy + 0.5, cx - 2, hy + 0.5) | rect(cx + 1, hy + 0.5, cx + 1, hy + 0.5), "eye", 9, 0))
        else:
            parts.append((capsule(cx, hy + 3, cx, hy + 6, 1.2), "hood", 7, 0))
    else:
        parts.append((rect(cx - 1, hy + 3, cx, hy + 5), "skin", 6, 0))
        parts.append((ellipse(cx, hy, 3.6, 4.0), "skin", 7, 0))
        if back_view:
            parts.append((ellipse(cx, hy - 0.5, 3.8, 3.9), "hair", 8, 0))
        else:
            parts.append((ellipse(cx, hy - 2.6, 3.7, 2.0), "hair", 8, 0))
            parts.append((rect(cx - 4, hy - 2, cx - 3, hy + 1) | rect(cx + 3, hy - 2, cx + 3, hy + 1), "hair", 8, 0))
            parts.append((rect(cx - 2, hy + 0.5, cx - 2, hy + 0.5) | rect(cx + 1, hy + 0.5, cx + 1, hy + 0.5), "eye", 9, 0))
            parts.append((rect(cx - 2, hy + 2.5, cx + 1, hy + 2.5), "hair", 9, 0))  # moustache


def pose_side(ch, stride, bob):
    """Vue de profil, tournée vers la gauche (la droite est le miroir des pièces)."""
    parts = []
    cx = 12.0
    hip_y = 21.5 + bob
    # Pieds : appui avant / arrière selon le pas ; au passage, une jambe se plie.
    if stride:
        feet = [(cx - 3.5, 33.0, cx - 2.0), (cx + 3.5, 32.3, cx + 1.8)]  # (x pied, y pied, x genou)
    else:
        feet = [(cx - 0.2, 33.0, cx - 0.5), (cx + 1.2, 31.0, cx - 1.3)]
    if stride < 0:
        feet = feet[::-1]
    for i, (fx, fy, kx) in enumerate(feet):
        far = i == 1
        z = 0 if far else 3
        dark = 0.35 if far else 0
        knee_y = hip_y + (fy - hip_y) * 0.5
        hip_x = cx + (0.4 if far else -0.4)
        leg = capsule(hip_x, hip_y, kx, knee_y, 1.6) | capsule(kx, knee_y, fx, fy - 2.2, 1.5)
        boot = capsule(fx, fy - 3.2, fx, fy - 0.6, 1.6) | capsule(fx - 1.6, fy - 0.8, fx + 0.4, fy - 0.8, 0.9)
        parts.append((leg, "legs", z, dark))
        parts.append((boot, "boots", z, dark))
    body = ch["body"]
    swing = 2.2 * stride
    # Bras du fond, derrière le tronc.
    parts.append((capsule(cx + 0.5, 12.5 + bob, cx + 0.5 + swing, 20.5 + bob, 1.4), "sleeve", 1, 0.35))
    if body == "cloak":
        parts.append((trapeze(10 + bob, 25 + bob, cx + 1.2, 8, 10) & (X >= cx - 1), "cloak", 2, 0))
    torso = trapeze(11 + bob, 22 + bob, cx, 7, 7)
    parts.append((torso, "tunic" if body == "cloak" else "shirt", 4, 0))
    if body == "cloak":
        parts.append((trapeze(21 + bob, 24 + bob, cx, 7, 8), "tunic", 4, 0))
    else:
        parts.append((trapeze(11 + bob, 19 + bob, cx + 0.5, 6, 6), "tunic", 5, 0))
        parts.append((trapeze(17 + bob, 26 + bob, cx - 2.6, 3, 4), "apron", 6, 0))
    parts.append((rect(cx - 3.5, 19 + bob, cx + 3, 20 + bob) & torso, "belt", 6, 0))
    # Bras de devant, qui balance à l'opposé de la jambe de devant.
    hand_x, hand_y = cx - 0.3 - swing, 21.0 + bob
    parts.append((capsule(cx - 0.3, 12.5 + bob, hand_x, hand_y - 1.4, 1.5), "sleeve", 7, 0))
    parts.append((ellipse(hand_x, hand_y, 1.3, 1.3), "skin", 7, 0))
    if body == "cloak":
        parts.append((ellipse(cx + 0.5, 12.5 + bob, 4.6, 3.0) & (Y >= 10 + bob), "cloak", 8, 0))
    hy = 6.5 + bob
    if ch["head"] == "hood":
        parts.append((ellipse(cx + 0.6, hy, 4.1, 4.5), "hood", 9, 0))
        face = ellipse(cx - 1.6, hy + 1.2, 2.2, 2.9) & (X <= cx)
        parts.append((face, "skin", 10, 0))
        parts.append((rect(cx - 4, hy + 1, cx - 4, hy + 1), "skin", 10, 0))  # nez
        parts.append((rect(cx - 3, hy + 0.5, cx - 3, hy + 0.5), "eye", 11, 0))
    else:
        parts.append((rect(cx - 0.5, hy + 3, cx + 0.5, hy + 5), "skin", 8, 0))
        parts.append((ellipse(cx - 0.4, hy, 3.4, 4.0), "skin", 9, 0))
        parts.append((rect(cx - 4, hy + 1, cx - 4, hy + 1), "skin", 9, 0))  # nez
        hair = ellipse(cx + 0.4, hy - 0.8, 3.5, 3.6) & ~ellipse(cx - 2.6, hy + 1.4, 2.4, 2.6)
        parts.append((hair, "hair", 10, 0))
        parts.append((rect(cx - 3, hy + 0.5, cx - 3, hy + 0.5), "eye", 11, 0))
        parts.append((rect(cx - 4, hy + 2.5, cx - 2, hy + 2.5), "hair", 11, 0))  # moustache
    return parts


# --- Rendu ------------------------------------------------------------------

def render(ch, parts, mirror=False):
    """Pièces -> RGBA + hauteur. Le miroir se fait avant le modelé : la lumière reste en haut à gauche."""
    mat = np.full((H, W), "", dtype=object)
    z = np.full((H, W), -1.0)
    dark = np.zeros((H, W))
    for mask, m, depth, dk in parts:
        if mirror:
            mask = mask[:, ::-1]
        mat[mask] = m
        z[mask] = depth
        dark[mask] = dk
    a = mat != ""
    rgb = np.zeros((H, W, 3))
    hgt = np.zeros((H, W))
    l = np.zeros((H, W))
    for m in set(mat[a].tolist()):
        mm = mat == m
        g = box_blur(mm.astype(np.float64), 1, 2)
        pad = np.pad(g, 1, mode="edge")
        # Pente vers le haut-gauche = face éclairée.
        slope = (pad[1:-1, 2:] - pad[1:-1, :-2]) + (pad[2:, 1:-1] - pad[:-2, 1:-1])
        lm = 0.12 + slope * 0.9 * ROUND[m] - (1 - g) * 0.25 * ROUND[m]
        l = np.where(mm, lm, l)
        hgt = np.where(mm, z * 0.35 + g * 2.0 * ROUND[m], hgt)
        rgb[mm] = hx(PAL["colors"][ch["colors"][m]])
    # Ombre de contact : une pièce juste derrière une pièce plus proche s'assombrit.
    zp = np.pad(z, 1, constant_values=-1)
    nearer = np.zeros((H, W), dtype=bool)
    for dy, dx in ((0, 1), (1, 0), (0, -1), (-1, 0)):
        nearer |= zp[1 + dy:H + 1 + dy, 1 + dx:W + 1 + dx] > z + 0.5
    l = l - nearer * 0.3 - dark
    # Bas du corps un peu moins éclairé (occlusion), haut de la tête plus.
    l = l - np.clip((Y - 20) / 14, 0, 1) * 0.15
    # Contour côté ombre : bord droit ou bas du personnage.
    ap = np.pad(a, 1)
    shadow_edge = a & (~ap[1:-1, 2:] | ~ap[2:, 1:-1])
    eye = mat == "eye"
    q = quant(np.clip(l, -1, 1), X, Y, 4)
    out = lit(rgb, np.where(eye, 0, q))
    out = np.where(shadow_edge[..., None], mix(out, hx(PAL["shading"]["outline"]), 0.7), out)
    # Ombre portée au sol, décalée vers le bas-droite (lumière du haut-gauche).
    shadow = ellipse(PIVOT[0] + 1.0, PIVOT[1] - 0.6, 5.5, 1.9) & ~a
    out = np.where(shadow[..., None], hx(PAL["shading"]["drop_shadow"]), out)
    rgba = np.zeros((H, W, 4), dtype=np.uint8)
    rgba[..., :3] = np.clip(np.round(out), 0, 255)
    rgba[..., 3] = np.where(a, 255, np.where(shadow, round(PAL["shading"]["drop_shadow_alpha"] * 255), 0))
    return rgba, np.where(a, hgt, 0)


def frame(name, direction, phase):
    ch = CHARACTERS[name]
    stride, bob = PHASES[phase]
    if direction in ("down", "up"):
        return render(ch, pose_front(ch, stride, bob, direction == "up"))
    return render(ch, pose_side(ch, stride, bob), mirror=direction == "right")


def build():
    entries = {}
    fw, fh = FRAME
    n = len(PHASES)
    for name in CHARACTERS:
        sheet = np.zeros((fh * 4, fw * n, 4), dtype=np.uint8)
        hsheet = np.zeros((fh * 4, fw * n))
        for d, direction in enumerate(DIRECTIONS):
            for f in range(n):
                rgba, hgt = frame(name, direction, f)
                sheet[d * fh:(d + 1) * fh, f * fw:(f + 1) * fw] = rgba
                hsheet[d * fh:(d + 1) * fh, f * fw:(f + 1) * fw] = hgt
        nrm = np.dstack([normal_map(hsheet, 1.2), sheet[..., 3]])
        save_png(f"characters/{name}.png", sheet)
        save_png(f"characters/{name}_n.png", nrm)
        entries[name] = {
            "texture": f"res://assets/characters/{name}.png",
            "normal": f"res://assets/characters/{name}_n.png",
            "frame": list(FRAME),
            "pivot": list(PIVOT),
            "directions": DIRECTIONS,
            "frames": n,
        }
        if name in interactions.CHARACTERS:
            entries[name]["interact"] = dict(interactions.CHARACTERS[name])
    return entries
