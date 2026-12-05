#!/usr/bin/env bash
# version 0.2.0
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
# Une erreur de shader ou de script ne fait pas échouer un test à elle seule : on la traque dans la sortie.
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
status=0
"$GODOT" --headless --path game --audio-driver Dummy -s res://tests/run_tests.gd 2>&1 | tee "$LOG" || status=$?
if grep -qE "SHADER ERROR|SCRIPT ERROR|Shader compilation failed" "$LOG"; then
  echo "ÉCHEC : erreur de shader ou de script pendant les tests (voir ci-dessus)"
  exit 1
fi
exit $status
