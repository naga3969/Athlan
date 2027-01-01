"""assetgen.build — version 0.18.0

Point d'entrée : régénère tous les assets du jeu, le manifeste et la planche d'aperçu.

    python tools/assetgen/build.py

Sorties :
- game/assets/**.png (+ *_n.png = normal maps)
- game/assets/manifest.json (lu par le jeu)
- docs/apercu_assets.png (planche de relecture)
- docs/apercu_objets.png (icônes d'objets et leurs noms, M3-1)
- docs/apercu_pieces.png (les cinq pièces de l'Empire, M3-3b)
"""
import json
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import ambient  # noqa: E402
import buildings  # noqa: E402
import characters  # noqa: E402
import coins  # noqa: E402
import courtyard  # noqa: E402,F401  (enregistre les props de la cour dans props.PROPS)
import village  # noqa: E402,F401  (enregistre les props de Crest-Ogel dans props.PROPS)
import fishing  # noqa: E402
import interior  # noqa: E402
import items  # noqa: E402
import forge  # noqa: E402,F401  (enregistre la forge du maréchal-ferrant dans props.PROPS)
import furniture  # noqa: E402,F401  (enregistre le mobilier des intérieurs dans props.PROPS, M2-6)
import lake  # noqa: E402,F401  (enregistre le ponton, la barque et le séchoir dans props.PROPS)
import plants  # noqa: E402,F401  (enregistre les plantes à cueillir dans props.PROPS, M4-1)
import props  # noqa: E402
import terrain  # noqa: E402
import trees  # noqa: E402,F401  (enregistre les arbres dans props.PROPS)
import ui  # noqa: E402
from core import OUT, PAL, REPO  # noqa: E402

VERSION = "0.18.0"


def contact_sheet(manifest):
    """Planche d'aperçu : terrains en 2x2 puis props et persos agrandis x3, bâtiments x2."""
    bg = (52, 48, 44, 255)
    tiles = []
    for name in manifest["terrains"]:
        t = Image.open(os.path.join(OUT, "terrains", f"{name}.png")).convert("RGBA")
        if name == "grass":  # l'herbe avec son calque de fleurs, comme en jeu
            d = Image.open(os.path.join(OUT, "terrains", "grass_detail.png")).convert("RGBA")
            t.alpha_composite(d, (0, 0))
        big = Image.new("RGBA", (t.width * 2, t.height * 2))
        for i in range(2):
            for j in range(2):
                big.paste(t, (i * t.width, j * t.height))
        tiles.append(big)
    sprites = []
    for name in manifest["props"]:
        sprites.append(Image.open(os.path.join(OUT, "props", f"{name}.png")).convert("RGBA"))
    for name in manifest["characters"]:
        sprites.append(Image.open(os.path.join(OUT, "characters", f"{name}.png")).convert("RGBA"))
    sprites = [s.resize((s.width * 3, s.height * 3), Image.NEAREST) for s in sprites]
    for name in manifest["buildings"]:  # murs + toit, agrandis x2 (ils sont grands)
        b = Image.open(os.path.join(OUT, "buildings", f"{name}.png")).convert("RGBA")
        b.alpha_composite(Image.open(os.path.join(OUT, "buildings", f"{name}_roof.png")).convert("RGBA"))
        sprites.append(b.resize((b.width * 2, b.height * 2), Image.NEAREST))
    w = max(sum(t.width for t in tiles) + 16 * (len(tiles) + 1), sum(s.width for s in sprites) + 16 * (len(sprites) + 1))
    h = max(t.height for t in tiles) + max(s.height for s in sprites) + 48
    sheet = Image.new("RGBA", (w, h), bg)
    x = 16
    for t in tiles:
        sheet.paste(t, (x, 16))
        x += t.width + 16
    x, y = 16, max(t.height for t in tiles) + 32
    for s in sprites:
        sheet.alpha_composite(s, (x, y))
        x += s.width + 16
    path = os.environ.get("ASSETGEN_SHEET") or os.path.join(REPO, "docs", "apercu_assets.png")
    sheet.save(path, optimize=True)
    return path


def main():
    manifest = {
        "version": VERSION,
        "palette_version": PAL["_version"],
        "cell": PAL["pixel"]["cell"],
        "terrain_texture": PAL["pixel"]["terrain_texture"],
        "terrains": terrain.build(),
        "water": terrain.water_colors(),
        "ground": terrain.detail(),
        "cliff": terrain.cliff(),
        "props": props.build(),
        "characters": characters.build(),
        "buildings": buildings.build(),
        "ambient": ambient.build(),
        "fishing": fishing.build(),
        "ui": ui.build(),
        "interior": interior.build(),
        "items": items.build(),
        "coins": coins.build(),
    }
    with open(os.path.join(OUT, "manifest.json"), "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2, ensure_ascii=False)
        f.write("\n")
    sheet = contact_sheet(manifest)
    n = len(manifest["terrains"]) + len(manifest["props"]) + len(manifest["characters"]) + len(manifest["buildings"])
    print(f"assetgen {VERSION} : {n} assets générés -> {os.path.relpath(OUT, REPO)}")
    print(f"aperçu : {os.path.relpath(sheet, REPO)}")


if __name__ == "__main__":
    np.seterr(all="ignore")
    main()
