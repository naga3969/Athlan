"""assetgen.ambient — version 0.1.1

Effets d'ambiance (M1-9) : fumée de cheminée, lucioles, ombres de nuages.

- `fx/smoke.png` : planche de 4 bouffées de fumée de plus en plus grosses et lâches (16 × 16 chacune),
  jouées l'une après l'autre au fil de la vie d'une particule ; lumière du haut-gauche, bord tramé.
- `fx/firefly.png` : une luciole en croix (3 × 3), cœur clair et bras plus verts.
- `fx/clouds.png` : carte de densité de nuages raccordable (128 × 128) ; seul l'alpha sert, le jeu
  la projette au sol en ombre froide tramée (shaders/cloud_shadows.gdshader).

Pas de normal map : ces effets ne reçoivent pas le relief des lumières.
"""
import numpy as np

from core import BAYER, grid, hx, noise, save_png

SMOKE_FRAME = 16
SMOKE_FRAMES = 4
CLOUD_SIZE = 128


def _rgba(rgb, a):
    return np.dstack([np.clip(np.round(rgb), 0, 255), np.round(np.clip(a, 0, 1) * 255)]).astype(np.uint8)


def smoke():
    """Bouffées de fumée : 2 à 4 boules qui se chevauchent, rayon croissant d'une image à l'autre ;
    les dernières se défont (trous tramés) avant de disparaître."""
    w, h = SMOKE_FRAME * SMOKE_FRAMES, SMOKE_FRAME
    x, y = grid(w, h)
    rgb = np.zeros((h, w, 3))
    a = np.zeros((h, w))
    ramp = [hx("smoke_0"), hx("smoke_1"), hx("smoke_2")]
    for f in range(SMOKE_FRAMES):
        lx, ly = x - f * SMOKE_FRAME, y
        inside = (lx >= 0) & (lx < SMOKE_FRAME)
        # passe de DA (M1-10) : de 3 à 7,5 px de rayon, la bouffée grossit nettement en montant
        r = 3.0 + f * 1.5
        c0 = SMOKE_FRAME / 2
        blobs = [(c0, c0 + 0.5, r), (c0 - r * 0.45, c0 + 1.0, r * 0.7), (c0 + r * 0.5, c0 - 0.4, r * 0.75)][:2 + (f > 0)]
        dens = np.zeros((h, w))
        lite = np.full((h, w), -1.0)
        for bx, by, br in blobs:
            d = np.hypot(lx + 0.5 - bx, ly + 0.5 - by) / br
            dens = np.maximum(dens, 1 - d)
            # dessus gauche de chaque boule au soleil, bas droit dans l'ombre
            l = -((lx + 0.5 - bx) + (ly + 0.5 - by)) / (br * 1.4)
            lite = np.where(d < 1, np.maximum(lite, l), lite)
        dith = BAYER[y & 3, x & 3]
        # bord tramé, et la fumée se troue en vieillissant
        holes = noise(lx, ly, 900 + f, 2.0) * f * 0.16
        keep = inside & (dens > 0) & (dens + (dith - 0.5) * 0.35 - holes > 0.1)
        # le ton moyen domine : le plus clair ne garde que le haut-gauche de chaque boule
        # (sinon la fumée paraît blanche sur l'herbe sombre, passe de DA M1-10)
        lj = lite + (dith - 0.47) * 0.3
        idx = np.where(lj > 0.45, 2, np.where(lj > -0.4, 1, 0))
        for i, col in enumerate(ramp):
            m = keep & (idx == i)
            rgb[m] = col
        a[keep] = 1.0
    save_png("fx/smoke.png", _rgba(rgb, a))
    return {"texture": "res://assets/fx/smoke.png", "frame": SMOKE_FRAME, "frames": SMOKE_FRAMES}


def firefly():
    """Luciole : un pixel clair au centre, quatre bras verts ; pas de halo flou (DA)."""
    rgb = np.zeros((3, 3, 3))
    a = np.zeros((3, 3))
    for (px, py) in ((1, 0), (0, 1), (2, 1), (1, 2)):
        rgb[py, px] = hx("firefly_glow")
        a[py, px] = 1.0
    rgb[1, 1] = hx("firefly_core")
    a[1, 1] = 1.0
    save_png("fx/firefly.png", _rgba(rgb, a))
    return {"texture": "res://assets/fx/firefly.png"}


def clouds():
    """Densité de nuages raccordable : bruit sur trois octaves, contrasté en masses détachées
    (des trouées de ciel clair entre les nuages)."""
    x, y = grid(CLOUD_SIZE, CLOUD_SIZE)
    d = (noise(x, y, 1300, 32.0, period=4) * 0.6 + noise(x, y, 1301, 16.0, period=8) * 0.28
         + noise(x, y, 1302, 8.0, period=16) * 0.12)
    d = np.clip((d - 0.42) / 0.3, 0, 1)
    rgb = np.broadcast_to(hx("shadow_tint"), (CLOUD_SIZE, CLOUD_SIZE, 3))
    save_png("fx/clouds.png", _rgba(rgb, d))
    return {"texture": "res://assets/fx/clouds.png", "size": CLOUD_SIZE}


def build():
    return {
        "smoke": smoke(),
        "firefly": firefly(),
        "clouds": clouds(),
        "colors": {k: "#%02x%02x%02x" % tuple(int(v) for v in hx(k))
                   for k in ("shadow_tint", "firefly_core", "firefly_glow")},
    }
