#!/usr/bin/env bash
# version 0.3.0
# Captures d'écran du jeu (jour, crépuscule, nuit, aube) sur écran virtuel, rendu OpenGL logiciel.
# Le temps est arrêté pendant une capture : chaque image est prise à l'heure exacte du moment.
# Usage : tools/capture.sh [dossier_sortie] [x,y] [options du jeu…]
#   ex. tools/capture.sh captures/puits 888,472 --face=up --interact   (options : voir main.gd)
# Nécessite : GODOT (chemin du binaire) ou godot dans le PATH, xvfb-run.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
OUT="${1:-captures}"
AT="${2:-}"
shift $(( $# > 2 ? 2 : $# )) || true
mkdir -p "$OUT"
OUT_ABS="$(cd "$OUT" && pwd)"
name=("jour" "crepuscule" "nuit" "aube")
for ph in 0 1 2 3; do
  extra=()
  [ -n "$AT" ] && extra+=("--at=$AT")
  extra+=("$@")
  xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --path game --rendering-driver opengl3 --audio-driver Dummy \
    -- --capture="$OUT_ABS/${name[$ph]}.png" --phase=$ph --frames=30 "${extra[@]}" 2>&1 | grep -E "^capture|ERROR|SCRIPT ERROR" || true
  test -s "$OUT_ABS/${name[$ph]}.png" || { echo "capture manquante : ${name[$ph]}"; exit 1; }
done
