"""assetgen.terrain — version 0.2.0

Textures de sol raccordables (128 x 128) + normal maps.
Les transitions entre terrains sont faites en jeu par le shader du sol,
pas ici : chaque texture doit se répéter sans couture.
"""
import numpy as np

from core import PAL, grid, hash2, hx, lit, mix, noise, normal_map, quant, relief, save_png, voronoi  # noqa: F401

S = PAL["pixel"]["terrain_texture"]


def _save(name, rgb, hgt, k):
    save_png(f"terrains/{name}.png", np.clip(np.round(rgb), 0, 255).astype(np.uint8))
    save_png(f"terrains/{name}_n.png", normal_map(hgt, k, wrap=True))


def grass():
    x, y = grid(S, S)
    h = noise(x, y, 1, 32, S // 32) * 0.55 + noise(x, y, 2, 8, S // 8) * 0.3 + noise(x, y, 3, 4, S // 4) * 0.15
    base = mix(hx("grass_a"), hx("grass_b"), noise(x, y, 5, 32, S // 32))
    dry = noise(x, y, 6, 64, S // 64)
    base = mix(base, hx("grass_dry"), np.clip((dry - 0.62) * 2.5, 0, 1))
    l = relief(h, wrap=True) * 3.2 + (noise(x, y, 4, 64, S // 64) - 0.5) * 0.4
    rgb = lit(base, quant(l * 0.8, x, y, 3))
    hgt = h * 2.0
    dark, tip = hx("grass_blade_dark"), hx("grass_blade_tip")
    for i in range(900):
        bx, by = int(hash2(i, 1, 70) * S), int(hash2(i, 2, 70) * S)
        n = 2 + int(hash2(i, 3, 70) * 4)
        lean = hash2(i, 4, 70) - 0.5
        r = hash2(i, 5, 70)
        for k in range(n):
            px, py = (bx + int(round(lean * k * 0.5))) % S, (by - k) % S
            t = k / (n - 1)
            col = dark + (tip - dark) * (t * 0.8 + r * 0.2)
            rgb[py, px] = lit(col, quant(np.array(t * 0.2 - 0.1), np.array(px), np.array(py), 4))
            hgt[py, px] += 0.3 + t * 0.4
    _save("grass", rgb, hgt, 2.5)


def dirt():
    x, y = grid(S, S)
    h = noise(x, y, 14, 16, S // 16) * 0.5 + noise(x, y, 15, 8, S // 8) * 0.15 + hash2(x, y, 13) * 0.04
    d1, d2, cid, _, _ = voronoi(x, y, 8, 16, S // 8)
    peb = (hash2(cid, 0, 17) > 0.72) & (d1 < 2.6)
    h = h + np.where(peb, (1 - d1 / 2.6) * 0.35, 0)
    c1, c2, _, _, _ = voronoi(x, y, 16, 18, S // 16)
    crack = ((c2 - c1) < 0.7) & (noise(x, y, 19, 16, S // 16) > 0.7)
    h = h - crack * 0.15
    base = mix(hx("dirt_a"), hx("dirt_b"), noise(x, y, 20, 16, S // 16))
    base = np.where(peb[..., None], mix(base, hx("dirt_pebble"), 0.6), base)
    base = np.where(crack[..., None], mix(base, hx("bark_b"), 0.2), base)
    rgb = lit(base, quant(np.clip(relief(h, wrap=True) * 2.2, -0.45, 0.5), x, y, 4))
    _save("dirt", rgb, h * 2.0, 3.0)


def cobble():
    x, y = grid(S, S)
    d1, d2, cid, cx, cy = voronoi(x, y, 8, 20, S // 8)
    e = d2 - d1
    mortar = e < 1.25
    hgt = np.where(mortar, -0.4, np.minimum(1, (e - 1.25) / 3) * 0.6 + hash2(cid, 0, 21) * 0.15)
    base = mix(hx("stone_a"), hx("stone_b"), hash2(cid, 1, 20))
    mossy = hash2(cid, 2, 20) > 0.85
    base = np.where(mossy[..., None], mix(base, hx("moss_light"), 0.45), base)
    l = -((x - cx) + (y - cy)) / (8 * 0.55) * 0.45 - (e < 2.2) * 0.15 + (hash2(x, y, 29) - 0.5) * 0.18
    stone_rgb = lit(base, quant(l, x, y, 4))
    mortar_col = np.where((noise(x, y, 25, 16, S // 16) > 0.58)[..., None], hx("moss"), hx("mortar"))
    mortar_rgb = lit(mortar_col, quant(np.full(x.shape, -0.35), x, y, 3))
    rgb = np.where(mortar[..., None], mortar_rgb, stone_rgb)
    _save("cobble", rgb, hgt * 2.5, 2.5)


def water():
    """Eau de montagne : fond sombre et ridules. L'animation (courant, reflets, berges)
    est faite en jeu par le shader du sol ; cette texture n'en donne que la matière."""
    x, y = grid(S, S)
    big = noise(x, y, 40, 32, S // 32)
    rip = noise(x, y, 41, 8, S // 8) * 0.6 + noise(x, y, 42, 4, S // 4) * 0.4
    # ridules allongées horizontalement : une vague = une ligne claire au-dessus d'un creux
    wave = noise(x * 0.5, y * 2.0, 43, 4, S // 8)
    h = rip * 0.5 + wave * 0.5
    base = mix(hx("water_deep"), hx("water_mid"), np.clip(big * 1.3 - 0.15, 0, 1))
    base = mix(base, hx("water_light"), np.clip((wave - 0.68) * 4.0, 0, 1))
    l = relief(h, wrap=True) * 1.6
    rgb = lit(base, quant(np.clip(l, -0.3, 0.3), x, y, 3))
    _save("water", rgb, h * 1.5, 2.0)


TERRAINS = [("grass", grass), ("dirt", dirt), ("cobble", cobble), ("water", water)]

# Teintes de l'eau passées au shader du sol (berges, hauts-fonds, reflets).
WATER_COLORS = ["water_deep", "water_shallow", "water_glint", "bank_wet"]


def build():
    entries = {}
    for i, (name, fn) in enumerate(TERRAINS):
        fn()
        entries[name] = {
            "id": i,
            "albedo": f"res://assets/terrains/{name}.png",
            "normal": f"res://assets/terrains/{name}_n.png",
        }
    return entries


def water_colors():
    return {name: PAL["colors"][name] for name in WATER_COLORS}
