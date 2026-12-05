"""assetgen.trees — version 0.1.0

Arbres et buissons « réalistes » (M1-2, référence d'Antoine : Kingdom Two Crowns),
à l'échelle des personnages de 16 × 32 px : un arbre fait 3 à 4 personnages de haut.

Principe : le feuillage n'est plus un bruit plat mais un empilement de **touffes**
(petites ellipses de 4 à 7 px) posées sur des **volumes** (sphères pour les feuillus,
étages tombants pour les conifères). Chaque touffe prend :
- la lumière de son volume (normale de la sphère ou position sur l'étage, lumière du haut-gauche),
- un petit modelé propre (bord haut-gauche clair, bord bas-droit sombre),
puis une couleur prise dans une **rampe** de la palette, avec tramage de Bayer.
On peint d'abord un noyau sombre (l'intérieur de l'arbre), puis les branches, puis les touffes
du fond vers l'avant : les trous du feuillage laissent voir l'ombre et les branches.
Contour sombre côté ombre seulement ; ombre portée au sol en forme de la couronne, vers le bas-droite.
"""
import numpy as np

from core import BAYER, PAL, Canvas, hash2, hx, mix, noise
from props import prop

LIGHT = np.array([-0.55, -0.75, 0.62])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


def ramp(prefix, n):
    return [hx(f"{prefix}_{i}") for i in range(n)]


def ramp_pick(rmp, l, x, y, spread=0.9):
    """l dans [-1, 1] -> couleur de la rampe, paliers tramés (Bayer 4 × 4)."""
    n = len(rmp)
    v = (np.clip(l, -1, 1) + 1) / 2 * (n - 1) + (BAYER[y & 3, x & 3] - 0.47) * spread
    idx = np.clip(np.round(v), 0, n - 1).astype(int)
    out = np.zeros(idx.shape + (3,))
    for i, col in enumerate(rmp):
        out[idx == i] = col
    return out


def outline_shadow_side(c, mask, strength=0.65):
    """Assombrit les pixels de bord dont le voisin droit ou bas est vide (contour côté ombre)."""
    pad = np.pad(mask, 1)
    edge = mask & (~pad[1:-1, 2:] | ~pad[2:, 1:-1])
    c.rgb[edge] = mix(c.rgb[edge], hx(PAL["shading"]["outline"]), strength)
    return edge


def ground_shadow(c, blobs, alpha=None):
    """Ombre portée au sol : union d'ellipses (x, y, rx, ry) aux bords tramés.
    Les appelants projettent chaque volume vers le bas-droite (lumière du haut-gauche)."""
    alpha = PAL["shading"]["drop_shadow_alpha"] if alpha is None else alpha
    m = np.zeros(c.a.shape, bool)
    jit = (BAYER[c.y & 3, c.x & 3] - 0.5) * 0.35
    for x, y, rx, ry in blobs:
        m |= ((c.x + 0.5 - x) / rx) ** 2 + ((c.y + 0.5 - y) / ry) ** 2 <= 1 + jit
    c.paint(m, hx("drop_shadow"), alpha=alpha)


def project(x, y, r, base, k=0.3, flat=0.42):
    """Projette une masse (x, y, r) posée au-dessus du sol (base) en ellipse d'ombre,
    vers la droite et un peu vers le bas (lumière du haut-gauche)."""
    hgt = base - y
    return (x + hgt * k, base + 1 - hgt * 0.03, r, r * flat)


def paint_dabs(c, dabs, rmp, seed, solid=None):
    """Peint des touffes : (x, y, rx, ry, l, z). Peintes dans l'ordre de z croissant."""
    solid = np.zeros(c.a.shape, bool) if solid is None else solid
    for i, (x, y, rx, ry, l, z) in enumerate(sorted(dabs, key=lambda d: d[5])):
        x0, x1 = int(max(0, np.floor(x - rx - 1))), int(min(c.w, np.ceil(x + rx + 2)))
        y0, y1 = int(max(0, np.floor(y - ry - 1))), int(min(c.h, np.ceil(y + ry + 2)))
        if x0 >= x1 or y0 >= y1:
            continue
        xx, yy = c.x[y0:y1, x0:x1], c.y[y0:y1, x0:x1]
        dx, dy = (xx - x + 0.5) / rx, (yy - y + 0.5) / ry
        d = dx * dx + dy * dy
        m = d + (hash2(xx, yy, seed + i) - 0.5) * 0.5 <= 1
        if not m.any():
            continue
        local = -(dx * 0.55 + dy * 0.75) * 0.45
        col = ramp_pick(rmp, l + local, xx, yy)
        h = z + np.sqrt(np.clip(1 - d, 0, 1)) * 2
        sub_rgb, sub_a, sub_h = c.rgb[y0:y1, x0:x1], c.a[y0:y1, x0:x1], c.hgt[y0:y1, x0:x1]
        sub_rgb[m] = col[m]
        sub_a[m] = 1.0
        sub_h[m] = h[m]
        solid[y0:y1, x0:x1] |= m
    return solid


def trunk(c, cx, top, base, w_top, w_base, seed, flare=3.0):
    """Tronc effilé avec évasement des racines, écorce en stries verticales."""
    yy = c.y.astype(float)
    t = np.clip((yy - top) / max(1, base - top), 0, 1)
    k = np.clip((yy - (base - 6)) / 6, 0, 1)
    hw = w_top + (w_base - w_top) * t + flare * k ** 2
    bend = (noise(0, yy, seed, 14) - 0.5) * 2.0 * (1 - t)
    u = (c.x - cx - bend + 0.5) / hw
    m = (np.abs(u) <= 1) & (yy >= top) & (yy <= base)
    stria = noise(c.x * 3.0, yy * 0.22, seed + 1, 1.6)
    l = -u * 0.75 + (stria - 0.5) * 0.7 + 0.1 - (yy > base - 2) * 0.3
    col = ramp_pick(ramp("bark", 5), l, c.x, c.y)
    moss = m & (yy > base - 7) & (u < 0.2) & (noise(c.x, yy, seed + 2, 2.5) > 0.55)
    col = np.where(moss[..., None], mix(col, hx("moss"), 0.75), col)
    c.paint(m, col, np.sqrt(np.clip(1 - u * u, 0, 1)) * 3)
    return m


def branch(c, x0, y0, x1, y1, w0, w1, seed):
    """Branche droite légèrement courbée, éclairée sur le dessus."""
    n = int(max(abs(x1 - x0), abs(y1 - y0)) * 2) + 2
    m = np.zeros(c.a.shape, bool)
    up = np.zeros(c.a.shape)
    for i in range(n + 1):
        s = i / n
        bx = x0 + (x1 - x0) * s
        by = y0 + (y1 - y0) * s - np.sin(s * np.pi) * 2.0
        r = w0 + (w1 - w0) * s
        dd = np.hypot(c.x + 0.5 - bx, c.y + 0.5 - by)
        hit = dd <= r
        up = np.where(hit & ~m, np.clip((c.y + 0.5 - by) / max(r, 0.6), -1, 1), up)
        m |= hit
    l = -up * 0.6 - 0.15
    c.paint(m, ramp_pick(ramp("bark", 5), l, c.x, c.y), 2.5)
    return m


# --- Feuillu ------------------------------------------------------------------------------

def broadleaf(c, clumps, seed, rmp, core_shrink=0.82, dab=(2.3, 3.4), density=0.85,
              holes=0.0, light_bias=0.0):
    """Couronne de feuillu : chaque masse (cx, cy, r, ombre) est couverte de touffes."""
    core = np.zeros(c.a.shape, bool)
    for cx, cy, r, _ in clumps:
        core |= np.hypot(c.x + 0.5 - cx, (c.y + 0.5 - cy) * 1.08) <= r * core_shrink
    c.paint(core, ramp_pick(rmp, np.full(c.a.shape, -0.95), c.x, c.y, 0.6), 4.0)
    dabs = []
    rng_i = 0
    for k, (cx, cy, r, shade) in enumerate(clumps):
        n = int(np.pi * r * r / (dab[0] * dab[1]) * density * 1.6)
        for j in range(n):
            rng_i += 1
            a = hash2(rng_i, 1, seed) * np.pi * 2
            d = np.sqrt(hash2(rng_i, 2, seed)) * r
            px, py = cx + np.cos(a) * d, cy + np.sin(a) * d * 0.92
            if holes and noise(px, py, seed + 7, 5) < holes and d < r * 0.8:
                continue  # trou dans le feuillage : on voit le noyau et les branches
            nx, ny = (px - cx) / r, (py - cy) / r
            nz = np.sqrt(max(0.0, 1 - nx * nx - ny * ny))
            l = float(np.dot([nx, ny, nz], LIGHT)) * 1.35 - 0.15 + shade + light_bias
            l += (hash2(rng_i, 3, seed) - 0.5) * 0.25
            l -= max(0.0, ny) * 0.25  # dessous de la masse dans l'ombre
            rx = dab[0] + hash2(rng_i, 4, seed) * (dab[1] - dab[0])
            ry = rx * (0.7 + hash2(rng_i, 5, seed) * 0.2)
            z = cy + nz * r * 0.9 + k * 0.01
            dabs.append((px, py, rx, ry, l, z))
    return paint_dabs(c, dabs, rmp, seed) | core


@prop("oak", pivot=(40, 112), footprint=(-5, -4, 10, 5))
def oak():
    """Feuillu de montagne (chêne / hêtre) : tronc visible, couronne en 7 masses."""
    c = Canvas(112, 124)
    cx, base = 40, 112
    clumps = [  # (x, y, rayon, décalage de lumière) — du fond vers l'avant
        (36, 32, 17, 0.10), (58, 36, 15, -0.05), (21, 50, 15, -0.05),
        (45, 50, 20, 0.0), (66, 58, 14, -0.20), (27, 70, 14, -0.25), (50, 74, 15, -0.30),
        (38, 84, 10, -0.40),
    ]
    ground_shadow(c, [project(x, y, r, base) for x, y, r, _ in clumps] + [(cx + 8, base - 1, 10, 3)])
    trunk(c, cx, 46, base, 3.0, 4.6, 811, flare=4.5)
    branch(c, cx - 1, 80, 20, 56, 2.2, 0.8, 812)
    branch(c, cx + 1, 76, 66, 52, 2.2, 0.8, 813)
    branch(c, cx, 62, 44, 34, 1.8, 0.8, 814)
    broadleaf(c, clumps, 821, ramp("leaf", 6), holes=0.17)
    outline_shadow_side(c, c.a >= 1.0)
    return c


@prop("bush", pivot=(14, 24), footprint=(-7, -3, 14, 4))
def bush():
    """Buisson de noisetier : trois masses basses, mêmes touffes que les feuillus."""
    c = Canvas(34, 28)
    clumps = [(10, 14, 7, 0.05), (21, 12, 8, 0.05), (15, 18, 7, -0.15)]
    ground_shadow(c, [(x + 4, y + 6, r * 1.1, r * 0.55) for x, y, r, _ in clumps])
    broadleaf(c, clumps, 777, ramp("leaf", 6), dab=(1.8, 2.6))
    outline_shadow_side(c, c.a >= 1.0)
    return c


# --- Conifères ----------------------------------------------------------------------------

def conifer(c, cx, top, bottom, half_w, tiers, seed, rmp, dab=(2.6, 3.6), droop=4.0,
            fill=1.0, jag=0.25, core_alpha=True):
    """Étages de branches tombantes ; on peint du bas vers le haut (l'étage du dessus recouvre
    la base de celui du dessous, comme vu un peu d'en haut)."""
    H = bottom - top
    core = np.zeros(c.a.shape, bool)
    t = np.clip((c.y - top) / H, 0, 1)
    core = (np.abs(c.x + 0.5 - cx) <= half_w * t * 0.62) & (c.y >= top + 4) & (c.y <= bottom - 3)
    if core_alpha:
        c.paint(core, ramp_pick(rmp, np.full(c.a.shape, -0.95), c.x, c.y, 0.6), 4.0)
    dabs = []
    rng = 0
    for k in range(tiers):
        f0 = (k / tiers) ** 0.92
        f1 = ((k + 1) / tiers) ** 0.92
        ty = top + H * f0                     # haut de l'étage
        by = top + H * f1 + droop * 0.6       # bas (jupe tombante)
        w = half_w * (0.12 + 0.88 * f1) * (0.88 + hash2(k, 0, seed) * 0.24)
        nb = int((w * 2 + 4) * (by - ty) / (dab[0] * dab[1]) * 0.75 * fill) + 3
        for j in range(nb):
            rng += 1
            s = hash2(rng, 1, seed) * 2 - 1           # -1 (gauche) .. 1 (droite)
            v = hash2(rng, 2, seed)                   # 0 (haut de l'étage) .. 1 (jupe)
            reach = w * (0.25 + 0.75 * v) * (1 - jag + jag * hash2(rng, 6, seed) * 2)
            px = cx + s * reach
            py = ty + (by - ty) * v + droop * abs(s) ** 2 * 0.8
            l = (-s * 0.55 + (0.5 - v) * 0.7 + 0.15 - (1 - k / tiers) * 0.0
                 + (hash2(rng, 3, seed) - 0.5) * 0.3)
            l -= 0.35 * (v > 0.82)                    # dessous de la jupe
            rx = dab[0] + hash2(rng, 4, seed) * (dab[1] - dab[0])
            ry = rx * 0.62
            z = k * 10 + v * 5 + (1 - abs(s)) * 3
            dabs.append((px, py, rx, ry, l, z))
    # ombre de l'étage du dessus : les touffes du haut d'un étage s'assombrissent
    paint_dabs(c, dabs, rmp, seed)
    return core


def cone_shadow(cx, top, base, half_w, n=10):
    """Ombre d'un conifère : une file d'ellipses qui s'amincit vers la pointe."""
    out = []
    for i in range(n):
        f = i / (n - 1)                       # 0 = pied, 1 = pointe
        r = half_w * (1 - f) * 0.9 + 1.5
        out.append(project(cx, base - (base - top) * f * 0.85, r, base, k=0.3, flat=0.5)[:3] + (r * 0.45,))
    return out


@prop("pine", pivot=(28, 122), footprint=(-4, -3, 8, 4))
def pine():
    """Épicéa des montagnes de Geberg : haut, sombre, étages serrés et tombants."""
    c = Canvas(68, 134)
    cx, top, base = 28, 4, 122
    ground_shadow(c, cone_shadow(cx, top, base, 25))
    trunk(c, cx, base - 18, base, 2.2, 3.0, 911, flare=2.5)
    conifer(c, cx, top, base - 10, 25, 11, 921, ramp("spruce", 6), droop=4.5)
    outline_shadow_side(c, c.a >= 1.0)
    return c


@prop("larch", pivot=(26, 114), footprint=(-4, -3, 8, 4))
def larch():
    """Mélèze : plus clair et plus aéré, tronc visible entre des étages espacés et tombants."""
    c = Canvas(64, 126)
    cx, top, base = 26, 6, 114
    ground_shadow(c, cone_shadow(cx, top, base, 21), alpha=PAL["shading"]["drop_shadow_alpha"] * 0.8)
    trunk(c, cx, top + 10, base, 1.2, 3.0, 951, flare=2.5)
    rmp = ramp("larch", 6)
    # branches maîtresses visibles : elles partent du tronc et retombent
    for k in range(7):
        y = top + 18 + k * 12.5
        w = 6 + k * 2.4
        for s in (-1, 1):
            if hash2(k, s, 952) < 0.3:
                continue
            branch(c, cx, y, cx + s * w, y + 3 + k * 0.4, 1.0, 0.5, 953 + k)
    conifer(c, cx, top, base - 12, 21, 8, 961, rmp, dab=(2.0, 3.0), droop=5.0, fill=0.62,
            jag=0.35, core_alpha=False)
    outline_shadow_side(c, c.a >= 1.0)
    return c
