"""assetgen.terrain — version 0.4.1

Textures de sol raccordables (128 x 128) + normal maps.
Les transitions entre terrains sont faites en jeu par le shader du sol,
pas ici : chaque texture doit se répéter sans couture.
Falaises (M1-3) : une face de roche raccordable de gauche à droite et un dessus
de plateau raccordable ; le shader du sol les assemble d'après la carte.
"""
import numpy as np

from core import PAL, grid, hash2, hx, lit, mix, noise, normal_map, quant, relief, save_png, voronoi  # noqa: F401

S = PAL["pixel"]["terrain_texture"]


def _save(name, rgb, hgt, k):
    save_png(f"terrains/{name}.png", np.clip(np.round(rgb), 0, 255).astype(np.uint8))
    save_png(f"terrains/{name}_n.png", normal_map(hgt, k, wrap=True))


def _tuft(rgb, hgt, bx, by, seed, i, size=1.0, lit_bias=0.0):
    """Touffe d'herbe : un éventail de 3 à 6 brins partant d'un même pied.
    Pied sombre (et un pixel d'ombre en bas à droite), pointes claires ;
    les brins penchés vers la lumière (gauche) sont plus clairs."""
    n = 3 + int(hash2(i, 3, seed) * 4)
    lean = (hash2(i, 4, seed) - 0.5) * 0.6
    tone = hash2(i, 5, seed)
    dark, mid, tip = hx("grass_clump"), mix(hx("grass_a"), hx("grass_b"), tone), hx("grass_blade_tip")
    tipped = hash2(i, 7, seed) > 0.55
    sx, sy = (bx + 1) % S, (by + 1) % S
    rgb[sy, sx] = lit(rgb[sy, sx], np.array(-0.35))
    for k in range(n):
        a = (k - (n - 1) / 2) * 0.45 + lean
        ln = max(2, int(round((3 + hash2(i, 10 + k, seed) * 3) * size)))
        for j in range(ln):
            t = j / max(1, ln - 1)
            px = (bx + int(round(np.sin(a) * j * 0.9))) % S
            py = (by - int(round(np.cos(a) * j))) % S
            col = dark + (mid - dark) * min(1.0, t * 1.4)
            if tipped and j == ln - 1:
                col = mid + (tip - mid) * 0.7
            l = -0.25 + t * 0.3 - a * 0.3 + lit_bias
            rgb[py, px] = lit(col, quant(np.array(l), np.array(px), np.array(py), 4))
            hgt[py, px] = max(hgt[py, px], 0.4 + t * 0.6)


def grass():
    """Herbe de montagne : grandes plages de tons (plus sèche, plus drue),
    puis des centaines de touffes posées les unes devant les autres."""
    rgb, hgt = _grass_layers()
    _save("grass", rgb, hgt, 2.5)


def _grass_layers():
    """Couleur et hauteur de l'herbe (partagées avec le dessus des falaises)."""
    x, y = grid(S, S)
    h = noise(x, y, 1, 32, S // 32) * 0.55 + noise(x, y, 2, 8, S // 8) * 0.3 + noise(x, y, 3, 4, S // 4) * 0.15
    base = mix(hx("grass_a"), hx("grass_b"), noise(x, y, 5, 32, S // 32))
    dry = noise(x, y, 6, 64, S // 64)
    base = mix(base, hx("grass_dry"), np.clip((dry - 0.62) * 2.5, 0, 1))
    base = mix(base, hx("grass_clump"), np.clip((noise(x, y, 7, 16, S // 16) - 0.6) * 2.0, 0, 0.6))
    l = relief(h, wrap=True) * 3.2 + (noise(x, y, 4, 64, S // 64) - 0.5) * 0.4 - 0.22
    rgb = lit(base, quant(l * 0.8, x, y, 3))
    hgt = h * 2.0
    # brins isolés au fond, puis touffes triées de haut en bas (celles du bas passent devant)
    dark, tip = hx("grass_blade_dark"), hx("grass_blade_tip")
    for i in range(350):
        bx, by = int(hash2(i, 1, 70) * S), int(hash2(i, 2, 70) * S)
        n = 2 + int(hash2(i, 3, 70) * 3)
        for k in range(n):
            px, py = bx % S, (by - k) % S
            t = k / max(1, n - 1)
            rgb[py, px] = lit(dark + (tip - dark) * t * 0.5, np.array(t * 0.15 - 0.25))
    tufts = sorted(range(300), key=lambda i: hash2(i, 2, 71))
    for i in tufts:
        bx, by = int(hash2(i, 1, 71) * S), int(hash2(i, 2, 71) * S)
        _tuft(rgb, hgt, bx, by, 71, i, 0.9 + hash2(i, 6, 71) * 0.6)
    return rgb, hgt


FLOWERS = [  # (couleur, forme) : 1 = un pixel, 2 = deux pixels superposés (gentiane), 3 = étoile blanche
    ("flower_white", 3), ("flower_yellow", 1), ("flower_blue", 2), ("flower_pink", 1), ("flower_yellow", 1),
]
DETAIL = 96  # taille du calque de détails : différente de 128 pour casser la répétition


def grass_detail():
    """Calque posé sur l'herbe par le shader : fleurs alpines en bouquets et
    grandes touffes. Sa taille (96) n'est pas celle de l'herbe (128) : les deux
    motifs ne se répètent ensemble que tous les 384 px."""
    D = DETAIL
    rgb = np.zeros((D, D, 3))
    a = np.zeros((D, D))
    hgt = np.zeros((D, D))

    def put(px, py, col, l, hh):
        px, py = px % D, py % D
        rgb[py, px] = lit(col, np.array(l))
        a[py, px] = 1.0
        hgt[py, px] = max(hgt[py, px], hh)

    def shade(px, py):
        px, py = px % D, py % D
        if a[py, px] == 0:
            rgb[py, px] = hx("drop_shadow")
            a[py, px] = PAL["shading"]["drop_shadow_alpha"]

    stem = hx("grass_blade_dark")
    stars = []  # centres des étoiles blanches déjà posées

    def star_free(fx, fy):
        """Deux étoiles qui se touchent font un trait clair qui se lit comme une brindille ou
        un os : on les garde à 3 px l'une de l'autre au moins (passe de DA M1-10)."""
        for sx, sy in stars:
            dx = min(abs(fx - sx), D - abs(fx - sx))
            dy = min(abs(fy - sy), D - abs(fy - sy))
            if dx < 4 and dy < 3:
                return False
        return True

    # bouquets : plusieurs fleurs d'une même espèce, serrées
    for c in range(9):
        cx, cy = hash2(c, 1, 80) * D, hash2(c, 2, 80) * D
        col_name, shape = FLOWERS[int(hash2(c, 3, 80) * len(FLOWERS))]
        col = hx(col_name)
        for f in range(4 + int(hash2(c, 4, 80) * 6)):
            r = hash2(c * 31 + f, 5, 80) * 5.5
            ang = hash2(c * 31 + f, 6, 80) * 6.283
            fx, fy = int(cx + np.cos(ang) * r * 1.3), int(cy + np.sin(ang) * r * 0.8)
            if shape == 3:
                if not star_free(fx, fy):
                    continue
                stars.append((fx, fy))
            shade(fx + 1, fy + 2)
            put(fx, fy + 1, stem, -0.2, 0.5)
            if shape == 1:
                put(fx, fy, col, 0.1, 1.0)
            elif shape == 2:
                put(fx, fy, col, 0.15, 1.0)
                put(fx, fy + 1, col, -0.25, 0.9)
                put(fx, fy + 2, stem, -0.2, 0.4)
            else:
                put(fx, fy, hx("flower_heart"), 0.0, 1.0)
                put(fx - 1, fy, col, 0.15, 0.9)
                put(fx + 1, fy, col, -0.15, 0.9)
                put(fx, fy - 1, col, 0.2, 0.9)
    # fleurs isolées
    for f in range(14):
        fx, fy = int(hash2(f, 1, 81) * D), int(hash2(f, 2, 81) * D)
        col_name, _ = FLOWERS[int(hash2(f, 3, 81) * len(FLOWERS))]
        shade(fx + 1, fy + 2)
        put(fx, fy + 1, stem, -0.2, 0.5)
        put(fx, fy, hx(col_name), 0.05, 1.0)
    rgba = np.dstack([np.clip(np.round(rgb), 0, 255), np.round(a * 255)]).astype(np.uint8)
    save_png("terrains/grass_detail.png", rgba)
    nrm = normal_map(hgt * 2.0, 2.0, wrap=True)
    save_png("terrains/grass_detail_n.png", np.dstack([nrm, (a > 0).astype(np.uint8) * 255]))


def dirt():
    """Terre battue : plages tassées plus claires, creux plus sombres, cailloux
    éclairés en haut à gauche avec leur ombre, brins de paille. Les ornières
    sont tracées par le shader du sol, dans le sens du chemin."""
    x, y = grid(S, S)
    h = noise(x, y, 14, 16, S // 16) * 0.5 + noise(x, y, 15, 8, S // 8) * 0.15 + hash2(x, y, 13) * 0.04
    packed = noise(x, y, 21, 32, S // 32)
    base = mix(hx("dirt_a"), hx("dirt_b"), noise(x, y, 20, 16, S // 16))
    base = mix(base, hx("dirt_ridge"), np.clip((packed - 0.6) * 2.2, 0, 0.55))
    base = mix(base, hx("dirt_rut"), np.clip((0.35 - packed) * 2.2, 0, 0.45))
    c1, c2, _, _, _ = voronoi(x, y, 16, 18, S // 16)
    crack = ((c2 - c1) < 0.6) & (noise(x, y, 19, 16, S // 16) > 0.74)
    h = h - crack * 0.12
    base = np.where(crack[..., None], mix(base, hx("dirt_rut"), 0.5), base)
    rgb = lit(base, quant(np.clip(relief(h, wrap=True) * 2.2, -0.4, 0.4), x, y, 4))
    hgt = h * 2.0
    # cailloux : petites cellules arrondies, bord haut-gauche clair, ombre en bas à droite
    d1, _, cid, cx, cy = voronoi(x, y, 128 / 20, 16, 20)
    rad = 0.7 + hash2(cid, 1, 17) * 1.1
    peb = (hash2(cid, 0, 17) > 0.8) & (d1 < rad)
    sh = np.roll(np.roll(peb, 1, 0), 1, 1) & ~peb
    rgb = np.where(sh[..., None], lit(rgb, np.full(x.shape, -0.45)), rgb)
    pcol = mix(hx("pebble_b"), hx("pebble_c"), hash2(cid, 2, 17))
    pcol = mix(pcol, hx("dirt_pebble"), 0.55)
    pl = -((x - cx) + (y - cy)) / (rad + 0.5) * 0.35 - 0.1
    rgb = np.where(peb[..., None], lit(pcol, quant(pl, x, y, 3)), rgb)
    hgt = hgt + np.where(peb, (1 - d1 / rad) * 0.8, 0)
    # brins de paille et d'herbe sèche
    straw = hx("grass_dry")
    for i in range(40):
        bx, by = int(hash2(i, 1, 90) * S), int(hash2(i, 2, 90) * S)
        dx = 1 if hash2(i, 3, 90) > 0.5 else -1
        for k in range(2 + int(hash2(i, 4, 90) * 3)):
            px, py = (bx + k * dx) % S, (by + (k // 2) * (1 if hash2(i, 5, 90) > 0.5 else 0)) % S
            rgb[py, px] = lit(straw, np.array(0.05 - k * 0.05))
    _save("dirt", rgb, hgt, 3.0)


def cobble():
    """Pavés de rivière usés : petits (≈ 6 px), arrondis, polis au sommet,
    joints de terre et de mousse ; quelques pavés manquent (creux de terre)."""
    x, y = grid(S, S)
    n = 22
    d1, d2, cid, cx, cy = voronoi(x, y, S / n, 20, n)
    e = d2 - d1
    chip = (noise(x, y, 26, 4, S // 4) - 0.5) * 0.5
    mortar = e < 1.25 + chip
    missing = hash2(cid, 3, 20) > 0.95
    dome = np.sqrt(np.clip((e - 1.25) / 2.4, 0, 1))
    hgt = np.where(mortar, -0.4, dome * 0.6 + hash2(cid, 0, 21) * 0.12)
    t = hash2(cid, 1, 20)
    base = np.where((t < 0.45)[..., None], mix(hx("stone_b"), hx("stone_a"), t / 0.45),
                    mix(hx("stone_a"), hx("stone_c"), (t - 0.45) / 0.55))
    mossy = hash2(cid, 2, 20) > 0.86
    base = np.where(mossy[..., None], mix(base, hx("moss_light"), 0.4), base)
    rx, ry = (x - cx), (y - cy)
    side = (rx + ry) / (S / n * 0.5)
    rim = e < 2.1
    l = -side * 0.3 - 0.12 - np.where(rim & (side > 0.1), 0.4, 0) + np.where(rim & (side < -0.4), 0.15, 0)
    l = l + (hash2(x, y, 29) - 0.5) * 0.12 + (hash2(cid, 5, 20) - 0.5) * 0.25
    polish = (hash2(cid, 4, 20) > 0.6) & (np.abs(rx + 0.8) + np.abs(ry + 0.8) < 0.8) & ~rim
    l = np.where(polish, 0.45, l)
    stone_rgb = lit(base, quant(l, x, y, 4))
    green = noise(x, y, 25, 16, S // 16) > 0.55
    mortar_col = np.where(green[..., None], hx("moss"), mix(hx("mortar"), hx("dirt_b"), 0.35))
    mortar_rgb = lit(mortar_col, quant(np.full(x.shape, -0.3), x, y, 3))
    hole_col = mix(hx("dirt_b"), hx("dirt_rut"), noise(x, y, 27, 4, S // 4))
    hole_rgb = lit(hole_col, quant(np.clip(-side * 0.2 - 0.15, -0.5, 0.2), x, y, 3))
    rgb = np.where(mortar[..., None], mortar_rgb, stone_rgb)
    rgb = np.where((missing & ~mortar)[..., None], hole_rgb, rgb)
    hgt = np.where(missing & ~mortar, -0.3, hgt)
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
# Teintes des ornières tracées par le shader sur la terre battue.
GROUND_COLORS = ["dirt_rut", "dirt_ridge"]


def build():
    entries = {}
    for i, (name, fn) in enumerate(TERRAINS):
        fn()
        entries[name] = {
            "id": i,
            "albedo": f"res://assets/terrains/{name}.png",
            "normal": f"res://assets/terrains/{name}_n.png",
        }
    grass_detail()
    return entries


def detail():
    """Calque de fleurs posé sur l'herbe (voir grass_detail)."""
    return {
        "albedo": "res://assets/terrains/grass_detail.png",
        "normal": "res://assets/terrains/grass_detail_n.png",
        "size": DETAIL,
        "colors": {name: PAL["colors"][name] for name in GROUND_COLORS},
    }


def water_colors():
    return {name: PAL["colors"][name] for name in WATER_COLORS}


# --- Falaises (M1-3) -------------------------------------------------------------

FACE_W, FACE_H = 128, 64  # face de roche : raccordable de gauche à droite seulement
CLIFF_RAMP = ["cliff_0", "cliff_1", "cliff_2", "cliff_3", "cliff_4", "cliff_5"]


def _ramp(t):
    """Rampe de 6 tons de la roche, t dans [0, 1] (0 = creux froid, 1 = arête au soleil)."""
    cols = np.array([hx(n) for n in CLIFF_RAMP])
    t = np.clip(np.asarray(t, dtype=np.float64), 0, 1) * (len(cols) - 1)
    i = np.clip(np.floor(t).astype(int), 0, len(cols) - 2)
    f = (t - i)[..., None]
    return cols[i] + (cols[i + 1] - cols[i]) * f


def cliff_face():
    """Face de falaise calcaire vue de face (le bas = le pied de la falaise).
    Gros blocs verticaux séparés par des diaclases, strates horizontales qui font
    de petites corniches (dessus clair, dessous dans l'ombre), coulures sombres,
    lichen et touffes d'herbe sur les corniches, éboulis au pied.
    Le haut est plus éclairé que le pied (le pied reçoit moins de ciel)."""
    W, H = FACE_W, FACE_H
    x, y = grid(W, H)
    # blocs : Voronoï étiré verticalement (hautes colonnes), diaclases interrompues par endroits
    cs = W / 6
    d1, d2, cid, cx, cy = voronoi(x, y * 0.4, cs, 400, 6)
    e = d2 - d1
    joint = (e < 0.9 + (noise(x, y, 401, 4, W // 4) - 0.5) * 0.8) & (noise(x, y, 408, 8, W // 8) > 0.3)
    dome = np.sqrt(np.clip(e / 6.0, 0, 1))
    # grands volumes : contreforts et creux de la paroi, à l'échelle de plusieurs blocs
    macro = noise(x, y * 0.3, 409, 24, W // 24) * 2.2 + noise(x, y, 411, 12, W // 12) * 0.6
    # strates : lignes presque horizontales, d'écart irrégulier, visibles par endroits
    sy = y + (noise(x, y * 0, 402, 16, W // 16) - 0.5) * 7 + np.floor(hash2(cid, 3, 400) * 4)
    band = np.mod(sy, 14.0)
    seen = noise(x, y, 412, 16, W // 16) > 0.42
    ledge_top = (band < 1.0) & seen               # dessus de corniche : au soleil
    ledge_under = (band >= 1.0) & (band < 2.2) & seen  # dessous : ombre
    hgt = macro + dome * 0.9 + noise(x, y, 403, 6, W // 6) * 0.35 + hash2(x, y, 404) * 0.08
    hgt = hgt - np.where(joint, 0.9, 0) + np.where(ledge_top, 0.4, 0) - np.where(ledge_under, 0.3, 0)
    # éclairage peint : relief, modelé des blocs (bord gauche clair, droit sombre), haut plus clair
    side = (x - cx) / (cs * 0.5)
    l = -relief(hgt) * 1.4 - side * 0.12 + (0.45 - y / H) * 0.5 + (hash2(cid, 1, 400) - 0.5) * 0.18
    l = l + np.where(ledge_top, 0.3, 0) - np.where(ledge_under, 0.4, 0) - np.where(joint, 0.55, 0)
    t = quant(np.clip(0.52 + l * 0.42, 0, 1), x, y, 5)
    rgb = _ramp(t)
    # blocs plus chauds (oxydes) et coulures sombres verticales
    warm = hash2(cid, 2, 400) > 0.75
    rgb = np.where(warm[..., None], mix(rgb, hx("stone_c"), 0.3), rgb)
    streak = (noise(x, y * 0.08, 405, 3, W // 3) > 0.72) & (noise(x, y, 406, 16, W // 16) > 0.45)
    rgb = np.where(streak[..., None], mix(rgb, hx("cliff_1"), 0.35), rgb)
    # lichen pâle par plaques sur les parties éclairées
    lich = (noise(x, y, 407, 6, W // 6) > 0.7) & (l > 0.0) & ~joint
    rgb = np.where(lich[..., None], mix(rgb, hx("lichen"), 0.55), rgb)
    # touffes d'herbe et mousse accrochées aux corniches
    for i in range(46):
        bx = int(hash2(i, 1, 410) * W)
        by = int(hash2(i, 2, 410) * (H - 12)) + 2
        # se poser sur la corniche la plus proche au-dessus
        while by > 0 and not ledge_top[by, bx]:
            by -= 1
        if by <= 0:
            continue
        n = 2 + int(hash2(i, 3, 410) * 4)
        for k in range(n):
            px = (bx + k - n // 2) % W
            ln = 1 + int(hash2(i, 10 + k, 410) * 3)
            for j in range(ln):
                py = by - j
                if py < 0:
                    break
                col = mix(hx("grass_clump"), hx("grass_b"), j / max(1, ln - 1))
                rgb[py, px] = lit(col, np.array(0.1 - 0.15 * (k - n / 2) / n - 0.15 * (j == 0)))
                hgt[py, px] = hgt[py, px] + 0.3
        # pied de touffe : ombre sur la roche dessous
        for k in range(n):
            px = (bx + k - n // 2 + 1) % W
            if by + 1 < H:
                rgb[by + 1, px] = lit(rgb[by + 1, px], np.array(-0.3))
    # éboulis au pied : cailloux arrondis empilés contre la paroi
    d1b, _, cidb, cxb, cyb = voronoi(x, y, W / 32, 420, 32)
    rad = 1.2 + hash2(cidb, 1, 420) * 1.6
    foot = (H - 1 - y) + (noise(x, y * 0, 421, 8, W // 8) - 0.5) * 6
    peb = (d1b < rad) & (foot < 7) & (hash2(cidb, 0, 420) > 0.25)
    shp = np.roll(np.roll(peb, 1, 0), 1, 1) & ~peb & (foot < 8)
    rgb = np.where(shp[..., None], lit(rgb, np.full(x.shape, -0.5)), rgb)
    pl = -((x - cxb) + (y - cyb)) / (rad + 0.5) * 0.35
    pcol = _ramp(np.clip(0.55 + hash2(cidb, 2, 420) * 0.3 + pl * 0.5, 0, 1))
    pcol = np.where((hash2(cidb, 3, 420) > 0.7)[..., None], mix(pcol, hx("pebble_c"), 0.5), pcol)
    rgb = np.where(peb[..., None], lit(pcol, quant(pl, x, y, 3)), rgb)
    hgt = hgt + np.where(peb, (1 - d1b / rad) * 0.9 + 0.4, 0)
    # sombre tout en bas (contact avec le sol)
    rgb[H - 1] = lit(rgb[H - 1], np.full(W, -0.25))
    save_png("terrains/cliff_face.png", np.clip(np.round(rgb), 0, 255).astype(np.uint8))
    save_png("terrains/cliff_face_n.png", normal_map(hgt * 1.5, 2.5, wrap="x"))


def cliff_top():
    """Dessus d'un plateau rocheux : herbe de montagne percée de dalles de roche
    (lisses, fissurées, bord haut-gauche clair) et de cailloutis."""
    x, y = grid(S, S)
    rgb, hgt = _grass_layers()
    cs = S / 5
    d1, d2, cid, cx, cy = voronoi(x, y, cs, 430, 5)
    e = d2 - d1
    slab_zone = noise(x, y, 431, 32, S // 32) * 0.7 + noise(x, y, 435, 8, S // 8) * 0.3 + (hash2(cid, 0, 430) - 0.5) * 0.2
    edge = (e < 1.0 + (noise(x, y, 432, 4, S // 4) - 0.5) * 1.5) & (noise(x, y, 436, 8, S // 8) > 0.35)
    slab = (slab_zone > 0.69) & ~edge
    rx, ry = x - cx, y - cy
    sl = -(rx + ry) / cs * 0.3 + (hash2(cid, 1, 430) - 0.5) * 0.2
    outer = slab & ~(np.roll(slab, 1, 0) & np.roll(slab, -1, 0) & np.roll(slab, 1, 1) & np.roll(slab, -1, 1))
    rim = outer | (slab & (e < 2.0))
    sl = sl + np.where(rim & (rx + ry < 0), 0.3, 0) - np.where(rim & (rx + ry > 0), 0.35, 0)
    crack = slab & (noise(x * 1.0, y * 1.0, 433, 3, S // 3) > 0.84)
    sl = sl - crack * 0.5
    t = quant(np.clip(0.42 + sl, 0, 1), x, y, 4)
    srgb = _ramp(t)
    srgb = np.where((noise(x, y, 434, 5, S // 5) > 0.68)[..., None], mix(srgb, hx("lichen"), 0.5), srgb)
    # ombre portée des dalles sur l'herbe (en bas à droite)
    sh = np.roll(np.roll(slab, 1, 0), 1, 1) & ~slab
    rgb = np.where(sh[..., None], lit(rgb, np.full(x.shape, -0.4)), rgb)
    rgb = np.where(slab[..., None], srgb, rgb)
    hgt = np.where(slab, 1.6 + np.sqrt(np.clip(e / 4, 0, 1)) * 0.5 - crack * 0.6, hgt)
    _save("cliff_top", rgb, hgt, 2.5)


# Teintes passées au shader pour assembler la falaise (arête, pied, touffes qui débordent).
CLIFF_COLORS = ["cliff_0", "cliff_1", "cliff_3", "cliff_5", "grass_clump", "grass_b"]


def cliff():
    """Face et dessus de falaise + paramètres pour le shader du sol."""
    cliff_face()
    cliff_top()
    return {
        "face": "res://assets/terrains/cliff_face.png",
        "face_normal": "res://assets/terrains/cliff_face_n.png",
        "face_size": [FACE_W, FACE_H],
        "face_height": 46,
        "top": "res://assets/terrains/cliff_top.png",
        "top_normal": "res://assets/terrains/cliff_top_n.png",
        "colors": {name: PAL["colors"][name] for name in CLIFF_COLORS},
    }
