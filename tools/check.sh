#!/usr/bin/env bash
# version 0.1.0
# Vérification complète, identique à la CI : assets à jour, import, tests.
# Usage : tools/check.sh   (GODOT = chemin du binaire Godot, sinon godot dans le PATH)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"

echo "== 1. Assets conformes au générateur"
python3 tools/assetgen/verify.py

echo "== 2. Import Godot"
"$GODOT" --headless --path game --import >/dev/null 2>&1 || true

echo "== 3. Tests"
"$GODOT" --headless --path game --audio-driver Dummy -s res://tests/run_tests.gd
