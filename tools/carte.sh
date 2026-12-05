#!/usr/bin/env bash
# version 0.1.1
# Vue d'ensemble d'une carte entière à l'échelle 1 (plusieurs écrans assemblés), pour la relire d'un coup d'œil.
# Usage : tools/carte.sh [image_sortie] [carte] [phase]
#   carte : chemin Godot (défaut : res://maps/auberge.txt) ; phase : 0 jour, 1 crépuscule, 2 nuit, 3 aube (défaut 0)
# Nécessite : GODOT (chemin du binaire) ou godot dans le PATH, xvfb-run.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
OUT="${1:-captures/carte.png}"
MAP="${2:-res://maps/auberge.txt}"
PHASE="${3:-0}"
mkdir -p "$(dirname "$OUT")"
OUT_ABS="$(cd "$(dirname "$OUT")" && pwd)/$(basename "$OUT")"
xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --path game --rendering-driver opengl3 --audio-driver Dummy \
  -- --capture="$OUT_ABS" --map="$MAP" --phase="$PHASE" --overview --frames=6 2>&1 | grep -E "^capture|ERROR|SCRIPT ERROR" || true
test -s "$OUT_ABS" || { echo "vue d'ensemble manquante : $OUT"; exit 1; }
