# Mécaniques

Version : 0.1.0 — 2026-12-04

État : **en place** (dans `main`), **validée** (Antoine d'accord, pas encore codée), **proposée** (attend Antoine), **idée** (brute, issue de l'INBOX).

## En place

| Mécanique | Détail | Code | Test |
|---|---|---|---|
| Déplacement | 8 directions, 72 px/s, flèches ou ZQSD/WASD | `scripts/hero.gd` | `test_monde.gd` |
| Collisions | emprise au sol de chaque décor (manifeste) | `scripts/prop.gd` | `test_monde.gd` |
| Profondeur | tri par position des pieds (y-sort) | `scripts/main.gd` | `test_monde.gd` |
| Jour / nuit | 3 moments, touche T ; lampes et lanterne du héros | `scripts/day_night.gd` | `test_monde.gd` |
| PNJ | se tourne vers le héros à moins de 56 px | `scripts/npc.gd` | — |
| Cartes | fichiers texte à deux calques | `scripts/map_data.gd` | `test_carte.gd` |

## Validées

-

## Proposées

-

## Idées

-
