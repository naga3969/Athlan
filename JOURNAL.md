# Journal des séances

Version : 0.2.0 — 2026-12-05

Les entrées les plus récentes en haut. Format : voir CLAUDE.md § 8.

## 2026-12-05 — Dossiers notes/ et docs/monde/ (en conversation)
- Fait : M0 fusionné (PR #1). Ajout de `notes/` (textes d'Antoine sur le monde) et de `docs/monde/` (bible structurée), règle du canon dans CLAUDE.md § 4.
- Appris / piégeux : dépôt public, donc les PR et leurs commentaires se lisent par l'API GitHub sans authentification ; l'ouverture d'une PR reste à faire par Antoine via le lien de comparaison.
- Prochaine étape : M0-6 (vérifier la version web sur Pages), puis découpage de M1.

## 2026-12-04 — M0 Fondations (séance de lancement, menée en conversation)
- Fait : structure du dépôt et docs ; générateur d'assets (3 terrains raccordables, 7 props, 2 personnages, normal maps, manifeste, planche d'aperçu) ; projet Godot 4.7.2 en GDScript avec sol par shader, décors depuis le manifeste, héros, aubergiste, tri en profondeur, collisions, jour/crépuscule/nuit avec soleil et lanternes ; 10 tests sans écran ; captures sur écran virtuel ; CI GitHub Actions avec export web.
- Appris / piégeux :
  - Godot 4.7.2 tourne sans écran dans l'environnement de séance ; les captures demandent `xvfb-run` et `--rendering-driver opengl3`.
  - Les touches sont déclarées en position physique : WASD en QWERTY = ZQSD en AZERTY, sans configuration.
  - `verify.py` compare les PNG pixel à pixel (et non octet à octet) pour ne pas dépendre de la version de Pillow.
  - Un `await Callable(obj, "méthode").call()` attend bien la fin d'une méthode qui contient des `await`.
- Prochaine étape : M0-6 (premier passage CI et version web), puis découpage de M1.
