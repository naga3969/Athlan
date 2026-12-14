#!/usr/bin/env bash
# version 0.3.0
# Vérification complète, identique à la CI : assets à jour, import, tests.
# Usage : tools/check.sh [filtre…]   (GODOT = chemin du binaire Godot, sinon godot dans le PATH)
#   tools/check.sh                              tout, comme la CI
#   tools/check.sh test_inventaire              un seul fichier de test (« inventaire » suffit)
#   tools/check.sh inventaire::test_poids       un seul test
# CHECK_TIMEOUT (secondes, 900 par défaut) arrête des tests figés avec un message clair.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
CHECK_TIMEOUT="${CHECK_TIMEOUT:-900}"

echo "== 1. Assets conformes au générateur"
python3 tools/assetgen/verify.py

echo "== 2. Import Godot"
"$GODOT" --headless --path game --import >/dev/null 2>&1 || true

echo "== 3. Tests"
# Une erreur de shader ou de script ne fait pas échouer un test à elle seule : on la traque dans la sortie.
LOG="$(mktemp)"
trap 'rm -f "$LOG"' EXIT
status=0
timeout --kill-after=10 "$CHECK_TIMEOUT" \
  "$GODOT" --headless --path game --audio-driver Dummy -s res://tests/run_tests.gd -- "$@" 2>&1 | tee "$LOG" \
  || status=$?
if [ "$status" -eq 124 ] || [ "$status" -eq 137 ]; then
  echo "ÉCHEC : tests arrêtés au bout de ${CHECK_TIMEOUT} s (le test qui suit la dernière ligne affichée est figé)"
  exit 1
fi
if grep -qE "SHADER ERROR|SCRIPT ERROR|Shader compilation failed" "$LOG"; then
  echo "ÉCHEC : erreur de shader ou de script pendant les tests (voir ci-dessus)"
  exit 1
fi
exit $status
