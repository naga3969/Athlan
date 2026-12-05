#!/usr/bin/env bash
# version 0.1.0
# Captures d'écran du jeu (jour, crépuscule, nuit) sur écran virtuel, rendu OpenGL logiciel.
# Usage : tools/capture.sh [dossier_sortie] [x,y]
# Nécessite : GODOT (chemin du binaire) ou godot dans le PATH, xvfb-run.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
OUT="${1:-captures}"
AT="${2:-}"
mkdir -p "$OUT"
OUT_ABS="$(cd "$OUT" && pwd)"
for ph in 0 1 2; do
  name=("jour" "crepuscule" "nuit")
  extra=()
  [ -n "$AT" ] && extra+=("--at=$AT")
  xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --path game --rendering-driver opengl3 --audio-driver Dummy \
    -- --capture="$OUT_ABS/${name[$ph]}.png" --phase=$ph --frames=30 "${extra[@]}" 2>&1 | grep -E "^capture|ERROR|SCRIPT ERROR" || true
  test -s "$OUT_ABS/${name[$ph]}.png" || { echo "capture manquante : ${name[$ph]}"; exit 1; }
done
