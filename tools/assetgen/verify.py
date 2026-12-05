"""assetgen.verify — version 0.1.0

Vérifie que les assets versionnés correspondent exactement au générateur
(comparaison pixel à pixel, insensible à la compression PNG).
Code de sortie 1 si un asset est absent, en trop ou différent.

    python tools/assetgen/verify.py
"""
import json
import os
import subprocess
import sys
import tempfile

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
ASSETS = os.path.join(REPO, "game", "assets")


def pngs(root):
    out = {}
    for d, _, files in os.walk(root):
        for f in files:
            if f.endswith(".png"):
                out[os.path.relpath(os.path.join(d, f), root)] = os.path.join(d, f)
    return out


def main():
    with tempfile.TemporaryDirectory() as tmp:
        env = dict(os.environ, ASSETGEN_OUT=tmp, ASSETGEN_SHEET=os.path.join(tmp, "apercu.png"))
        subprocess.run([sys.executable, os.path.join(HERE, "build.py")], env=env, check=True, stdout=subprocess.DEVNULL)
        fresh, kept = pngs(tmp), pngs(ASSETS)
        fresh.pop("apercu.png", None)
        problems = [f"absent du dépôt : {k}" for k in sorted(set(fresh) - set(kept))]
        problems += [f"en trop dans le dépôt : {k}" for k in sorted(set(kept) - set(fresh))]
        for k in sorted(set(fresh) & set(kept)):
            a, b = np.asarray(Image.open(fresh[k])), np.asarray(Image.open(kept[k]))
            if a.shape != b.shape or not np.array_equal(a, b):
                problems.append(f"différent : {k}")
        with open(os.path.join(tmp, "manifest.json"), encoding="utf-8") as f1, \
                open(os.path.join(ASSETS, "manifest.json"), encoding="utf-8") as f2:
            if json.load(f1) != json.load(f2):
                problems.append("différent : manifest.json")
    if problems:
        print("Assets désynchronisés du générateur :")
        for p in problems:
            print("  - " + p)
        print("-> lancer python tools/assetgen/build.py et committer le résultat.")
        sys.exit(1)
    print(f"assets conformes au générateur ({len(kept)} images)")


if __name__ == "__main__":
    main()
