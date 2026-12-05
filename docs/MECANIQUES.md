# Mécaniques

Version : 0.4.0 — 2026-12-05

État : **en place** (dans `main`), **validée** (Antoine d'accord, pas encore codée), **proposée** (attend Antoine), **idée** (brute, issue de l'INBOX).

## En place

| Mécanique | Détail | Code | Test |
|---|---|---|---|
| Déplacement | 8 directions, 72 px/s, flèches ou ZQSD/WASD ; marche animée en 4 temps | `scripts/hero.gd`, `scripts/character_sprite.gd` | `test_monde.gd`, `test_personnages.gd` |
| Collisions | emprise au sol de chaque décor (manifeste) | `scripts/prop.gd` | `test_monde.gd` |
| Profondeur | tri par position des pieds (y-sort) | `scripts/main.gd` | `test_monde.gd` |
| Jour / nuit | 3 moments, touche T ; lampes et lanterne du héros | `scripts/day_night.gd` | `test_monde.gd` |
| PNJ | se tourne vers le héros à moins de 56 px | `scripts/npc.gd` | — |
| Cartes | fichiers texte à deux calques | `scripts/map_data.gd` | `test_carte.gd` |
| Eau | mare et ruisseau infranchissables à pied ; roseaux et galets traversables | `scripts/water_body.gd`, `shaders/ground.gdshader` | `test_monde.gd`, `test_carte.gd` |

## Validées

Décisions d'Antoine (réponses aux questions), pas encore codées.

| Mécanique | Décision | Source |
|---|---|---|
| Cœur du jeu | Être libre de ce qu'on veut être. On **explore** le plus souvent : les lieux, les personnages et leurs histoires, grandes ou petites. En s'y mêlant, on combat, on tisse des relations, on commerce (ou les trois). Le combat n'est pas la solution à tout. | Q2 |
| Combat | **Au tour par tour** (permet des mécaniques plus profondes) ; styles selon l'arme (épée, hache, arc, magie). | Q4 |

## Proposées

-

## Idées

Reformulées depuis l'INBOX d'Antoine. Chacune deviendra une fiche « proposée » (tâches C-1 à C-6 de `ROADMAP.md`).

| Idée | Ce qu'Antoine a demandé | Date | Tâche |
|---|---|---|---|
| Interactions | Interagir avec les objets et les PNJ | 2026-12-05 | C-6, puis M2 |
| Inventaire | Avoir un inventaire | 2026-12-05 | C-6, puis M3 |
| Caractéristiques | Préparer un système de caractéristiques du personnage (elles pèsent sur le commerce) | 2026-12-05 | C-1 |
| Combat | Plusieurs styles selon l'arme : épée, hache, arc, magie (une description détaillée de la magie va arriver) ; au tour par tour (Q4) | 2026-12-05 | C-4 (attend la note sur la magie) |
| Commerce | Classique : le prix dépend de l'objet, de la réputation et des caractéristiques | 2026-12-05 | C-3 |
| Réputation | Différente selon le lieu et selon la classe sociale : artisans, commerçants, bandits, soldats, clergé, noblesse | 2026-12-05 | C-2 |
| Quêtes | On reçoit des quêtes ; affichage, repère sur la mini-carte, description, étapes, réussite | 2026-12-05 | C-5, puis M3 |
| Artisanat | Pouvoir devenir artisan plutôt que combattant, avec des mécaniques à la *La Guilde 2* (métier, atelier, production, vente) | 2026-12-05 | C-7 |
| Panoramas | Récompenser l'exploration par des points de vue « waouh » : grands paysages, ou petit coin au bord d'un ruisseau | 2026-12-05 | après M1 (rendu) ; à préciser : simple vue, ou découverte notée ? |
