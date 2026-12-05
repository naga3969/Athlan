"""assetgen.props — version 0.2.0

Décors posés au sol. Chaque prop a :
- un pivot (point de contact au sol, sert au tri en profondeur),
- une emprise de collision relative au pivot (ignorée si solid=False : on marche à travers),
- éventuellement une source de lumière (position relative au pivot),
- éventuellement un balancement au vent (sway = amplitude en px au sommet).
"""
import numpy as np

from core import Canvas, hash2, hx, lit, mix, noise, quant, relief

PROPS = {}


def prop(name, pivot, footprint, light=None, solid=True, sway=0.0):
    def deco(fn):
        PROPS[name] = dict(fn=fn, pivot=pivot, footprint=footprint, light=light, solid=solid, sway=sway)
        return fn
    return deco


def _shade(c, mask, base, l, n=4, hgt=None):
    c.paint(mask, lit(base, quant(l, c.x, c.y, n)), hgt)


@prop("barrel", pivot=(9, 23), footprint=(-7, -5, 14, 6))
def barrel():
    c = Canvas(24, 26)
    c.drop_shadow(13, 23, 9, 3.5)
    bx, by = 2, 3
    dx, dy = c.x - bx, c.y - by
    t = (dx + 0.5) / 7 - 1
    body = (dy >= 6) & (dy < 21) & (np.abs(t) <= 1 - 0.08 * ((dy - 13) / 8) ** 2)
    stave = np.floor(dx / 2.8)
    base = mix(hx("wood_a"), hx("wood_b"), hash2(stave, 0, 7))
    base = np.where((dx % 3 == 0)[..., None], mix(base, hx("wood_dark"), 0.5), base)
    hoop = np.isin(dy, [8, 9, 16, 17])
    base = np.where(hoop[..., None], hx("iron"), base)
    l = -t * 0.55 + (1 - t * t) * 0.15 + np.where(hoop, np.where(dy % 2 == 0, 0.35, -0.1), 0) - (dy >= 19) * 0.4
    hgt = np.sqrt(np.clip(1 - t * t, 0, 1)) * 3 + hoop * 0.4
    _shade(c, body, base, l, 4, hgt)
    e = t * t + ((dy - 3) / 3) ** 2
    top = (dy >= 0) & (dy < 6)
    rim = top & (e <= 1) & (e > 0.55)
    lid = top & (e <= 0.55)
    _shade(c, rim, hx("iron"), np.where(dy < 3, 0.3, -0.2), 3, 4.0)
    lid_base = mix(hx("wood_light"), hx("wood_a"), hash2(np.floor(dx / 3), 0, 9))
    _shade(c, lid, lid_base, 0.25 - (dx % 3 == 0) * 0.3, 3, 3.6)
    return c


@prop("crate", pivot=(9, 18), footprint=(-8, -9, 16, 10))
def crate():
    s = 16
    c = Canvas(22, 22)
    c.paint((c.x >= 5) & (c.x < 21) & (c.y >= 16) & (c.y < 21), hx("drop_shadow"), alpha=0.35)
    ox, oy = 1, 3
    dx, dy = c.x - ox, c.y - oy
    inside = (dx >= 0) & (dx < s) & (dy >= 0) & (dy < s)
    frame = inside & ((dx == 0) | (dx == s - 1) | (dy == 0) | (dy == s - 1) | (dy == 5))
    nail = inside & np.isin(dx, [2, s - 3]) & np.isin(dy, [2, 7, s - 3])
    top = dy < 5
    plank = mix(hx("wood_light"), hx("wood_a"), noise(c.x * 0.4, c.y * 2, 120, 2))
    brace = (~top) & (np.abs((dx - 1) - (dy - 6) * ((s - 3) / (s - 7))) < 1.2)
    l = np.where(top, 0.3, -0.05) - ((~top) & ((dy - 6) % 4 == 3)) * 0.4 + brace * 0.25
    _shade(c, inside & ~frame, plank, l, 3, np.where(top, 3.0, 2.0) + brace * 0.4)
    _shade(c, frame, hx("wood_dark"), np.where((dx == 0) | (dy == 0), 0.3, -0.3), 3, 2.6)
    c.paint(nail, hx("iron"), 2.8)
    return c


def _canopy(c, blobs, cx, cy, R, leaf_a, leaf_b, seed):
    hf = np.zeros(c.x.shape)
    for bx, by, br in blobs:
        dd = ((c.x - bx) ** 2 + (c.y - by) ** 2) / (br * br)
        hf = np.maximum(hf, np.where(dd < 1, np.sqrt(np.clip(1 - dd, 0, 1)) * br, 0))
    inside = (hf > 0) & ~((hf < 1.3) & (hash2(c.x, c.y, seed) > 0.5))
    pad = np.pad(hf, 1)
    edge = inside & ((pad[1:-1, 2:] <= 0) | (pad[2:, 1:-1] <= 0))
    l = (relief(hf) * 0.28 - ((c.x - cx) + (c.y - cy)) / R * 0.35
         + (hash2(c.x >> 1, c.y >> 1, seed + 1) - 0.5) * 0.35 + hf / R * 0.2 - edge * 0.6)
    base = mix(hx(leaf_a), hx(leaf_b), noise(c.x, c.y, seed + 2, 6))
    _shade(c, inside, base, l, 5, hf * 0.6)


def _blobs(cx, cy, R, seed):
    out = []
    for i in range(round(R * 1.1)):
        a = hash2(i, 1, seed) * np.pi * 2
        d = np.sqrt(hash2(i, 2, seed)) * R * 0.62
        out.append((cx + np.cos(a) * d, cy + np.sin(a) * d * 0.85, R * (0.28 + hash2(i, 3, seed) * 0.16)))
    out.append((cx, cy, R * 0.55))
    return out


@prop("oak", pivot=(34, 58), footprint=(-4, -4, 8, 5))
def oak():
    cx, cy, R = 34, 30, 24
    c = Canvas(72, 66)
    c.drop_shadow(cx + R * 0.4, cy + R * 0.9, R * 0.95, R * 0.45)
    by = cy + R + 4
    w = 3.5 + np.maximum(0, c.y - (by - 5)) * 0.9
    t = (c.x - cx) / w
    trunk = (np.abs(t) <= 1) & (c.y >= cy) & (c.y <= by)
    gr = noise(c.x * 1.5, c.y * 0.25, 81, 1)
    _shade(c, trunk, mix(hx("bark_a"), hx("bark_b"), gr), -t * 0.6 + (gr - 0.5) * 0.4, 3,
           np.sqrt(np.clip(1 - t * t, 0, 1)) * 3)
    _canopy(c, _blobs(cx, cy, R, 501), cx, cy, R, "leaf_a", "leaf_b", 501)
    return c


@prop("bush", pivot=(12, 18), footprint=(-6, -3, 12, 4))
def bush():
    cx, cy, R = 12, 11, 9
    c = Canvas(26, 22)
    c.drop_shadow(cx + 4, cy + 7, 10, 4)
    _canopy(c, _blobs(cx, cy, R, 777), cx, cy, R, "leaf_a", "leaf_b", 777)
    return c


@prop("pine", pivot=(18, 64), footprint=(-3, -3, 6, 4))
def pine():
    cx, by, h, w = 18, 64, 60, 32
    c = Canvas(48, 70)
    c.drop_shadow(cx + w * 0.3, by - 1, w * 0.55, 5)
    trunk = (c.x >= cx - 2) & (c.x < cx + 3) & (c.y >= by - 6) & (c.y <= by)
    _shade(c, trunk, hx("wood_dark"), np.where(c.x < cx, 0.2, -0.3), 3, 2.0)
    top = by - h
    t = (c.y - top) / (h - 4)
    tier = np.floor(t * 5)
    v = t * 5 - tier
    hw = w / 2 * (0.18 + 0.82 * t) * (0.55 + 0.45 * v) * (0.88 + 0.24 * hash2(c.y >> 1, tier, cx))
    dx = c.x - cx
    body = (c.y >= top) & (c.y < by - 4) & (np.abs(dx) <= hw)
    hws = np.maximum(hw, 1)
    l = (-dx / hws * 0.5 + (v - 0.5) * 0.4 + np.where((c.x + c.y * 2) % 5 == 0, 0.25, -0.05)
         + (hash2(c.x, c.y, cx) - 0.5) * 0.2 - ((dx > hw - 1.5) | (v > 0.92)) * 0.5)
    base = mix(hx("pine_a"), hx("pine_b"), hash2(c.x >> 1, c.y >> 1, cx + 1))
    hgt = np.sqrt(np.clip(1 - (dx / hws) ** 2, 0, 1)) * 4 + (1 - v) * 1.5
    _shade(c, body, base, l, 4, hgt)
    return c


@prop("rock", pivot=(8, 10), footprint=(-6, -3, 12, 4))
def rock():
    c = Canvas(18, 13)
    cx, cy, r = 8, 7, 6.5
    c.drop_shadow(cx + 2, cy + 2, r, r * 0.5)
    dx, dy = (c.x - cx) / r, (c.y - cy + r * 0.15) / (r * 0.6)
    d = dx * dx + dy * dy
    m = d <= 1
    base = mix(hx("rock_a"), hx("rock_b"), hash2(c.x >> 2, c.y >> 2, 150))
    _shade(c, m, base, -(dx + dy) * 0.45 + (hash2(c.x, c.y, 151) - 0.5) * 0.25, 3,
           np.sqrt(np.clip(1 - d, 0, 1)) * 3)
    return c


@prop("lamp_post", pivot=(8, 41), footprint=(-3, -3, 6, 4),
      light={"offset": [0, -10], "color": "#ffb45a", "energy": 1.1, "range": 120,
             "glow_offset": [0, -33], "glow_range": 22})
def lamp_post():
    c = Canvas(18, 45)
    c.paint((((c.x - 12) / 6) ** 2 + ((c.y - 41) / 2.5) ** 2) < 1, hx("drop_shadow"), alpha=0.35)
    post = (c.x >= 7) & (c.x < 10) & (c.y >= 12) & (c.y <= 41)
    gr = noise(c.x * 2, c.y * 0.3, 160, 1.5)
    _shade(c, post, mix(hx("wood_a"), hx("wood_dark"), gr), np.where(c.x == 7, 0.35, np.where(c.x == 9, -0.35, 0)), 3, 2.0)
    base = (c.x >= 5) & (c.x < 12) & (c.y >= 38) & (c.y <= 42)
    _shade(c, base, hx("stone_b"), np.where(c.y == 38, 0.3, -0.2) + (hash2(c.x, c.y, 161) - 0.5) * 0.3, 3, 1.5)
    arm = (c.y == 12) & (c.x >= 4) & (c.x < 13)
    c.paint(arm, hx("iron"), 2.5)
    lx, ly = 3, 2
    dx, dy = c.x - lx, c.y - ly
    box = (dx >= 0) & (dx < 11) & (dy >= 0) & (dy < 10)
    cap = box & (dy < 2) & (dx >= dy * 0) & (dx > 0) & (dx < 10)
    bars = box & (dy >= 2) & ((dx == 0) | (dx == 10) | (dx == 5) | (dy == 9))
    glass = box & (dy >= 2) & ~bars
    _shade(c, cap, hx("iron"), np.where(dy == 0, 0.35, -0.1), 3, 3.0)
    _shade(c, bars, hx("iron"), np.where(dx == 0, 0.3, -0.2), 3, 2.6)
    glow = 1 - np.hypot(dx - 5, dy - 5.5) / 6
    c.paint(glass, mix(hx("lantern_glass_off"), hx("lantern_glass"), np.clip(glow, 0, 1) * 0.8), 2.0)
    return c


@prop("reeds", pivot=(10, 25), footprint=(-8, -3, 16, 4), solid=False, sway=1.5)
def reeds():
    """Touffe de roseaux et de massettes, posée au bord de l'eau."""
    c = Canvas(22, 28)
    c.paint((((c.x - 12) / 9) ** 2 + ((c.y - 25) / 2.5) ** 2) < 1, hx("drop_shadow"), alpha=0.3)
    for i in range(14):
        bx = 3 + hash2(i, 1, 300) * 15
        top = 3 + hash2(i, 2, 300) * 13
        lean = (hash2(i, 3, 300) - 0.5) * 0.35 + (bx - 10) * 0.03
        dry = hash2(i, 4, 300) > 0.75
        for yy in range(int(top), 26):
            k = (25 - yy)
            xx = int(round(bx + lean * k))
            if 0 <= xx < c.w:
                t = (yy - top) / max(1, 25 - top)
                col = hx("reed_dry") if dry else mix(hx("reed_b"), hx("reed_a"), t)
                l = 0.25 - t * 0.5 + (0.15 if xx < bx else 0)
                c.paint((c.x == xx) & (c.y == yy), lit(col, quant(np.array(l), np.array(xx), np.array(yy), 3)), 1.5 + (1 - t))
        if hash2(i, 5, 300) > 0.6:  # massette : épi brun en haut de tige
            xx = int(round(bx + lean * (25 - top)))
            for yy in range(int(top), int(top) + 4):
                for dx in (0, 1):
                    if 0 <= xx + dx < c.w:
                        l = 0.2 if dx == 0 and yy == int(top) else (-0.3 if dx == 1 else 0)
                        c.paint((c.x == xx + dx) & (c.y == yy), lit(hx("reed_head"), np.array(l)), 2.5)
    return c


@prop("pebbles", pivot=(10, 11), footprint=(-8, -7, 16, 8), solid=False)
def pebbles():
    """Galets ronds de rivière, à plat sur la berge, un peu espacés."""
    c = Canvas(22, 14)
    stones = []
    for gy in range(3):
        for gx in range(4):
            i = gy * 4 + gx
            if hash2(i, 0, 322) < 0.25:
                continue
            rx = 1.4 + hash2(i, 3, 322) * 1.3
            cx = 3 + gx * 5 + (gy % 2) * 2 + (hash2(i, 1, 322) - 0.5) * 2
            cy = 3 + gy * 3.5 + (hash2(i, 2, 322) - 0.5) * 1.5
            stones.append((min(cx, 19 - rx), cy, rx, rx * 0.72, i))
    for cx, cy, rx, ry, i in stones:
        sh = (((c.x - cx - 0.9) / rx) ** 2 + ((c.y - cy - 0.9) / ry) ** 2) < 1
        c.paint(sh, hx("drop_shadow"), alpha=0.4)
    for cx, cy, rx, ry, i in stones:
        dx, dy = (c.x - cx) / rx, (c.y - cy) / ry
        d = dx * dx + dy * dy
        m = d <= 1.05
        base = [hx("pebble_a"), hx("pebble_b"), hx("pebble_c")][int(hash2(i, 4, 322) * 3)]
        l = -(dx + dy) * 0.45 - ((d > 0.6) & (dx + dy > 0.4)) * 0.35
        c.paint(m, lit(base, quant(l, c.x, c.y, 3)), np.sqrt(np.clip(1 - d, 0, 1)) * 1.5)
    return c


def build():
    entries = {}
    for name, p in PROPS.items():
        c = p["fn"]()
        c.save(f"props/{name}.png", k=2.0)
        entries[name] = {
            "texture": f"res://assets/props/{name}.png",
            "normal": f"res://assets/props/{name}_n.png",
            "size": [c.w, c.h],
            "pivot": list(p["pivot"]),
            "footprint": list(p["footprint"]),
            "light": p["light"],
            "solid": p["solid"],
            "sway": p["sway"],
        }
    return entries
