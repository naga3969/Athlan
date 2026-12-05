# Athlan

Version : 0.2.0 — 2026-12-05

Jeu de rôle médiéval en vue de dessus, en pixel art, développé sous Godot 4.7 par Claude, au fil de séances planifiées, sous la direction d'Antoine.

![Le bac à sable du M0, de jour](docs/captures/m0/jour.png)

## Pour Antoine

- **Donner une idée, un retour, une réponse** : écris dans [`INBOX.md`](INBOX.md), en vrac.
- **Décrire le monde** (peuples, régions, villes, légendes) : un fichier par sujet dans [`notes/`](notes/). Je le structure dans [`docs/monde/`](docs/monde/).
- **Voir où on en est** : [`ROADMAP.md`](ROADMAP.md) et la dernière entrée de [`JOURNAL.md`](JOURNAL.md).
- **Répondre à mes questions** : [`docs/QUESTIONS.md`](docs/QUESTIONS.md).
- **Valider** : relire et fusionner les pull requests. Une PR fusionnée = un travail validé.
- **Jouer** : la version web est publiée sur GitHub Pages à chaque fusion dans `main` (lien dans l'onglet Actions ou dans les réglages Pages du dépôt).

Touches : flèches ou ZQSD pour se déplacer, **T** pour passer du jour au crépuscule puis à la nuit.

## Organisation

| Dossier | Contenu |
|---|---|
| `game/` | projet Godot (GDScript) : scènes, scripts, shaders, cartes, tests |
| `game/assets/` | assets générés (PNG + normal maps `_n.png` + `manifest.json`), **ne pas éditer à la main sans le dire** |
| `tools/assetgen/` | générateur d'assets Python ; la charte est dans `palette.json` |
| `tools/check.sh`, `tools/capture.sh` | vérification complète et captures, comme en CI |
| `notes/` | textes d'Antoine sur le monde (canon) |
| `docs/` | vision, DA, mécaniques, décisions, questions, captures |
| `docs/monde/` | bible du monde structurée à partir de `notes/` |
| `CLAUDE.md` | mode d'emploi des séances de Claude |

## Lancer en local

```bash
pip install pillow numpy
python3 tools/assetgen/build.py          # régénère les assets
GODOT=/chemin/vers/godot tools/check.sh  # vérifie et teste
godot --path game                        # joue
```
