# Feuille de route

Version : 0.1.1 — 2026-12-05

Chaque jalon donne une version jouable. Les jalons sont découpés en tâches au moment où on les attaque. Une tâche = une séance = une PR, avec un critère de fin vérifiable.

| Jalon | Résultat | État |
|---|---|---|
| **M0 — Fondations** | Projet Godot, générateur d'assets, tests, CI, version web | en relecture |
| **M1 — Un écran** | L'auberge et ses abords, beaux et jouables | à découper |
| **M2 — Vie** | PNJ, dialogues, interactions (porte, puits, coffre) | — |
| **M3 — Systèmes** | Inventaire, quêtes, sauvegarde | — |
| **M4 — Le cœur** | La mécanique centrale (voir Q2) | — |
| **M5+ — Contenu** | Nouvelles zones avec les systèmes existants | — |

## M0 — Fondations

- [x] M0-1 Structure du dépôt et docs de pilotage (CLAUDE.md, INBOX, docs/)
- [x] M0-2 Générateur d'assets : terrains raccordables, 7 props, 2 personnages, normal maps, manifeste, planche d'aperçu
- [x] M0-3 Projet Godot : sol par shader, décors depuis le manifeste, héros, PNJ, profondeur, collisions, jour/nuit, lumières
- [x] M0-4 Tests sans écran (10 tests) et captures automatiques
- [x] M0-5 CI GitHub Actions : vérification, captures, export web vers GitHub Pages
- [ ] M0-6 Premier passage de la CI sur GitHub et version web en ligne *(critère : lien Pages jouable)*

## M1 — Un écran (proposition de découpage, à affiner au démarrage)

- [ ] M1-0 Découpage de M1 avec les retours d'Antoine (INBOX du 2026-12-05) *(en cours, claude/m1-decoupage)*

- [ ] M1-1 Eau : terrain animé par shader (mare), berges, roseaux
- [ ] M1-2 Bâtiment modulaire : murs à colombages, fondations, porte (assets par morceaux assemblables)
- [ ] M1-3 Toiture : tuiles moussues et chaume, toit masqué quand le héros passe derrière
- [ ] M1-4 Carte de l'auberge et de ses abords (route, cour, écurie, puits, mare)
- [ ] M1-5 Props de l'auberge : puits, charrette, bottes de foin, muret de pierre, enseigne
- [ ] M1-6 Ambiance vivante : fumée de cheminée, lucioles la nuit, herbe qui ondule, ombres de nuages
- [ ] M1-7 Passe de DA : relecture des captures contre `DA.md`, corrections

## Plus tard (non planifié)

- Musique et sons (source à décider : générés ou bibliothèque libre)
- Manette
