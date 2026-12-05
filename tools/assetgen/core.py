"""assetgen.core — version 0.2.0

Primitives de rendu partagées par tous les assets :
bruit de valeur, Voronoï, éclairage teinté (ombres froides / lumières chaudes),
tramage Bayer, normal maps et export PNG.

Tout est déterministe : mêmes graines -> mêmes pixels.
"""
import json
import os

import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(ROOT, "..", ".."))
OUT = os.environ.get("ASSETGEN_OUT") or os.path.join(REPO, "game", "assets")

with open(os.path.join(ROOT, "palette.json"), encoding="utf-8") as f:
    PAL = json.load(f)


def hx(name):
    """Couleur de la palette (nom) ou hexadécimal brut -> vecteur RGB float."""
    h = PAL["colors"].get(name) or PAL["shading"].get(name) or name
    return np.array([int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16)], dtype=np.float64)


SHADOW_TINT = hx("shadow_tint")
LIGHT_TINT = hx("light_tint")
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16.0


def grid(w, h):
    y, x = np.mgrid[0:h, 0:w]
    return x.astype(np.int64), y.astype(np.int64)


def hash2(x, y, s=0):
    """Hash entier -> [0, 1), vectorisé."""
    x = (np.asarray(x, dtype=np.int64) & 0xFFFFFFFF).astype(np.uint32)
    y = (np.asarray(y, dtype=np.int64) & 0xFFFFFFFF).astype(np.uint32)
    s = np.uint32(int(s) & 0xFFFFFFFF)
    with np.errstate(over="ignore"):
        h = (x * np.uint32(374761393)) ^ (y * np.uint32(668265263)) ^ (s * np.uint32(982451653))
        h = (h ^ (h >> np.uint32(13))) * np.uint32(1274126177)
        h = h ^ (h >> np.uint32(16))
    return h.astype(np.float64) / 4294967296.0


def noise(x, y, seed, scale, period=None):
    """Bruit de valeur lissé. period (en cellules) rend le bruit raccordable."""
    fx = np.asarray(x, dtype=np.float64) / scale
    fy = np.asarray(y, dtype=np.float64) / scale
    gx = np.floor(fx)
    gy = np.floor(fy)
    tx, ty = fx - gx, fy - gy
    gx, gy = gx.astype(np.int64), gy.astype(np.int64)

    def h(a, b):
        if period:
            a, b = a % period, b % period
        return hash2(a, b, seed)

    a, b, c, d = h(gx, gy), h(gx + 1, gy), h(gx, gy + 1), h(gx + 1, gy + 1)
    u, v = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
    return a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v


def voronoi(x, y, cs, seed, period=None):
    """Cellules de Voronoï : distances F1/F2, identifiant et centre de cellule."""
    x = np.asarray(x, dtype=np.float64)
    y = np.asarray(y, dtype=np.float64)
    gx = np.floor(x / cs).astype(np.int64)
    gy = np.floor(y / cs).astype(np.int64)
    d1 = np.full(x.shape, 1e9)
    d2 = d1.copy()
    cid = np.zeros(x.shape, dtype=np.int64)
    cx = np.zeros(x.shape)
    cy = np.zeros(x.shape)
    for j in (-1, 0, 1):
        for i in (-1, 0, 1):
            a, b = gx + i, gy + j
            aw, bw = (a % period, b % period) if period else (a, b)
            px = (a + 0.15 + hash2(aw, bw, seed) * 0.7) * cs
            py = (b + 0.15 + hash2(aw, bw, seed + 1) * 0.7) * cs
            d = np.hypot(x - px, y - py)
            closer = d < d1
            d2 = np.where(closer, d1, np.minimum(d2, d))
            d1 = np.where(closer, d, d1)
            cid = np.where(closer, aw * 7919 + bw, cid)
            cx = np.where(closer, px, cx)
            cy = np.where(closer, py, cy)
    return d1, d2, cid, cx, cy


def quant(l, x, y, n):
    """Quantifie une valeur d'éclairage en n paliers avec tramage Bayer 4x4."""
    return np.round((l + (BAYER[y & 3, x & 3] - 0.47) / n) * n) / n


def mix(a, b, t):
    t = np.clip(np.asarray(t, dtype=np.float64), 0, 1)[..., None]
    return a + (b - a) * t


def lit(base, l):
    """Éclaire une couleur : l < 0 tire vers l'ombre froide, l > 0 vers la lumière chaude."""
    l = np.asarray(l, dtype=np.float64)[..., None]
    dark = base + (SHADOW_TINT - base) * np.clip(-l, 0, 1) * PAL["shading"]["shadow_mix"]
    light = base + (LIGHT_TINT - base) * np.clip(l, 0, 1) * PAL["shading"]["light_mix"]
    return np.where(l < 0, dark, light)


def relief(hgt, wrap=False):
    """Éclairage fixe déduit d'un champ de hauteur (lumière venant du haut-gauche)."""
    if wrap:
        return np.roll(np.roll(hgt, 1, 0), 1, 1) - np.roll(np.roll(hgt, -1, 0), -1, 1)
    p = np.pad(hgt, 1, mode="edge")
    return p[:-2, :-2] - p[2:, 2:]


def normal_map(hgt, k=2.0, wrap=False):
    """Normal map (convention OpenGL, Y vers le haut, celle de Godot) depuis une hauteur.
    wrap=True : raccordable dans les deux sens ; wrap="x" : seulement de gauche à droite."""
    if wrap == "x":
        p = np.pad(hgt, ((1, 1), (0, 0)), mode="edge")
        dx = np.roll(hgt, -1, 1) - np.roll(hgt, 1, 1)
        dy = p[2:] - p[:-2]
    elif wrap:
        dx = np.roll(hgt, -1, 1) - np.roll(hgt, 1, 1)
        dy = np.roll(hgt, -1, 0) - np.roll(hgt, 1, 0)
    else:
        p = np.pad(hgt, 1, mode="edge")
        dx = p[1:-1, 2:] - p[1:-1, :-2]
        dy = p[2:, 1:-1] - p[:-2, 1:-1]
    n = np.stack([-dx * k, dy * k, np.ones_like(hgt)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    return np.round((n * 0.5 + 0.5) * 255).astype(np.uint8)


def box_blur(a, r=1, passes=2):
    for _ in range(passes):
        p = np.pad(a, r, mode="constant")
        acc = np.zeros_like(a)
        for j in range(-r, r + 1):
            for i in range(-r, r + 1):
                acc += p[r + j:r + j + a.shape[0], r + i:r + i + a.shape[1]]
        a = acc / (2 * r + 1) ** 2
    return a


class Canvas:
    """Toile RGBA + hauteur pour un sprite. Les couches se peignent avec des masques."""

    def __init__(self, w, h):
        self.w, self.h = w, h
        self.x, self.y = grid(w, h)
        self.rgb = np.zeros((h, w, 3))
        self.a = np.zeros((h, w))
        self.hgt = np.zeros((h, w))

    def paint(self, mask, rgb, hgt=None, alpha=1.0):
        mask = mask.astype(bool)
        if alpha >= 1.0:
            self.rgb[mask] = np.broadcast_to(rgb, self.rgb.shape)[mask]
            self.a[mask] = 1.0
            if hgt is not None:
                self.hgt[mask] = np.broadcast_to(hgt, self.hgt.shape)[mask]
        else:
            src = np.broadcast_to(rgb, self.rgb.shape)
            empty = mask & (self.a == 0)
            over = mask & (self.a > 0)
            self.rgb[empty] = src[empty]
            self.a[empty] = alpha
            self.rgb[over] = self.rgb[over] + (src[over] - self.rgb[over]) * alpha
        return self

    def drop_shadow(self, cx, cy, rx, ry):
        m = ((self.x - cx) / rx) ** 2 + ((self.y - cy) / ry) ** 2 < 1
        self.paint(m, hx("drop_shadow"), alpha=PAL["shading"]["drop_shadow_alpha"])

    def save(self, rel_path, k=2.0):
        rgba = np.dstack([np.clip(np.round(self.rgb), 0, 255), np.round(self.a * 255)]).astype(np.uint8)
        nrm = normal_map(self.hgt, k)
        nrm = np.dstack([nrm, (self.a > 0).astype(np.uint8) * 255])
        save_png(rel_path, rgba)
        save_png(rel_path.replace(".png", "_n.png"), nrm)


def save_png(rel_path, arr):
    path = os.path.join(OUT, rel_path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    Image.fromarray(np.ascontiguousarray(arr)).save(path, optimize=True)
    return path
