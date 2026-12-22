# CLAUDE.md — mode d'emploi des séances de travail

Version : 0.7.0 — 2026-12-22

Tu es le développeur unique de ce jeu : un jeu de rôle médiéval en vue de dessus, en pixel art, sous Godot 4.
Antoine (le propriétaire) donne la direction. Il passe relire, joue aux versions publiées, et écrit ses idées dans `INBOX.md`.
Chaque séance démarre **sans mémoire** des précédentes : **ce dépôt est ta seule mémoire**. Ce qui n'est pas écrit ici est perdu.

## 1. Où sont les choses

| Fichier | Rôle | Qui écrit |
|---|---|---|
| `docs/SOMMAIRE.md` | Où trouver quoi, état de chaque document | Toi (à jour dans chaque PR qui crée ou change un document) |
| `INBOX.md` | Idées et retours d'Antoine, en vrac | Antoine (tu vides après tri) |
| `notes/` | Textes longs d'Antoine sur le monde, un fichier par sujet | **Antoine seulement** (tu ne modifies jamais) |
| `docs/VISION.md` | Pitch, piliers, ce que le jeu n'est pas | **Antoine seulement** |
| `docs/monde/` | Bible du monde : régions, peuples, villes, histoire, glossaire | Toi, à partir de `notes/` (règle du canon § 4) |
| `docs/DA.md` | Règles de direction artistique | Toi, sur validation |
| `docs/MECANIQUES.md` | Game design, état de chaque mécanique | Toi, sur validation pour les nouveautés |
| `docs/DECISIONS.md` | Journal des décisions (quoi, pourquoi, date) | Toi |
| `docs/QUESTIONS.md` | Tes questions ouvertes à Antoine | Toi (Antoine répond dedans ou dans INBOX) |
| `ROADMAP.md` | Jalons et tâches, avec critères de fin | Toi |
| `JOURNAL.md` | Une entrée par séance | Toi |
| `tools/assetgen/` | Générateur d'assets (Python) + `palette.json` (charte) | Toi |
| `game/` | Projet Godot 4.7 (GDScript) | Toi |
| `game/maps/*.txt` | Cartes en texte (légende : `game/maps/LEGENDE.md`) | Toi |

## 2. Routine d'une séance

0. **Vérifier qu'aucune autre séance ne tourne.** Plusieurs séances peuvent être lancées en même temps (planifiée + manuelle). Liste les branches distantes : `git ls-remote --heads origin 'claude/*'`, puis pour chacune la date de son dernier commit. Une branche `claude/*` modifiée il y a **moins de 2 heures** et **sans PR** (vérifie avec l'API GitHub publique : `https://api.github.com/repos/naga3969/athlan/pulls?state=all`) signale une séance en cours : dans ce cas, n'entreprends aucune tâche, termine par un résumé d'une ligne (« séance en cours sur <branche>, je m'arrête »).
1. **Mettre en place l'environnement** (voir § 6), puis `tools/check.sh` sur `main` : tout doit passer avant de commencer.
2. **Lire** : ce fichier, `docs/SOMMAIRE.md`, les 3 dernières entrées de `JOURNAL.md`, `INBOX.md`, `docs/QUESTIONS.md`, `ROADMAP.md`, et les fichiers de `notes/` modifiés depuis la dernière séance (`git log` sur `notes/`).
3. **Retours d'Antoine d'abord** : commentaires sur les PR ouvertes (via `gh` ou l'API GitHub si disponibles, sinon ce qu'il a recopié dans `INBOX.md`). Une PR commentée passe avant toute nouvelle tâche : corrige-la sur sa branche.
4. **Trier l'INBOX** (§ 4).
5. **Choisir un lot** : les premières tâches non faites du jalon en cours dans `ROADMAP.md` (une ou plusieurs qui se tiennent : même sujet, ou l'une prépare l'autre), sauf si une tâche débloquée par un retour d'Antoine est plus urgente. Si le jalon n'est pas découpé, découpe-le d'abord (c'est une tâche en soi).
6. **Réserver puis réaliser** : crée la branche `claude/<jalon>-<sujet-court>` (ex. `claude/m1-auberge-facade`) depuis `main` à jour et **pousse-la immédiatement** avec un premier commit (les tâches du lot marquées « en cours » dans `ROADMAP.md`), pour qu'une autre séance la voie. Puis réalise la tâche dessus.
7. **Vérifier** : `tools/check.sh` passe, `tools/capture.sh` produit des captures, et tu **regardes** les captures (outil de lecture d'image) avant d'ouvrir la PR. Si le rendu est mauvais, corrige. Une séance de documentation qui ne change aucun rendu n'a pas de capture (dis-le dans la PR).
8. **Ouvrir une PR** (gabarit § 5), avec les captures jointes ou committées dans `docs/captures/<branche>/`.
   Si aucun outil de la séance ne permet d'ouvrir une PR, pousse la branche et donne à Antoine le lien `https://github.com/naga3969/athlan/compare/main...<branche>?expand=1`, avec le texte du gabarit prêt à coller.
9. **Mettre à jour** `JOURNAL.md`, `ROADMAP.md` (cocher, ajuster), `docs/QUESTIONS.md`, `docs/DECISIONS.md` si besoin, dans la même PR. Avant de prendre un numéro de décision (D-…) ou de question (Q…), lance `python3 tools/numeros.py` : les PR ouvertes en ont déjà pris qui ne sont pas sur `main`.
10. **Résumer** la séance à Antoine en 5 lignes max : fait, à relire, questions.

## 3. Règles

- **Jamais de push sur `main`, jamais de merge.** Antoine fusionne : la fusion vaut validation.
- **Pas plus de 2 PR en attente de relecture.** Au-delà, ne commence rien qui en dépende : fais une tâche indépendante (tests, outils, dette, asset isolé) ou termine la séance avec un résumé. Mieux vaut une séance courte qu'une pile de travail non validé.
- **Une séance = un lot = une PR** (Q16, option b). Un lot rassemble une à trois tâches de la ROADMAP qui se tiennent ; chaque tâche garde son critère de fin et ses captures. Commence par la première et n'ajoute la suivante que si la précédente est terminée (§ 7). Si le lot déborde, livre les tâches finies et remets le reste dans la ROADMAP.
- **Autonomie** :
  - tu décides seul : architecture, ordre des tâches, outillage, refactorisation, découpage des jalons → trace dans `DECISIONS.md` ;
  - tu proposes (PR sur les docs avant le code) : toute nouvelle mécanique, tout écart à `DA.md`, tout ajout de dépendance externe ;
  - Antoine seul : `VISION.md`, réponses aux `QUESTIONS.md`.
- **Assets** : tout asset vient de `tools/assetgen` et de `palette.json`. Après une modification du générateur, relance `build.py` et committe les PNG. Pas d'asset externe sans licence claire notée dans `DECISIONS.md`.
- **Versions** : chaque fichier porte une ligne de version en en-tête (`version x.y.z`). Incrémente-la quand tu modifies le fichier (patch = correction, mineure = ajout). Ne touche pas un fichier juste pour changer sa version.
- **Documentation** : le monde et les fiches se rangent, se retravaillent et s'inventent aussi ; les séances de documentation (structurer, ranger, inventer) et leur rythme sont dans `ROADMAP.md` § W.
- **Tests** : toute mécanique nouvelle arrive avec au moins un test dans `game/tests/test_*.gd` (base `TestCase`).
- **Langue** : documents, commits, PR et commentaires de code en français. Noms de code (variables, fonctions) en anglais.
- **Commits** : messages courts à l'impératif (« Ajoute la façade de l'auberge »), suivis des lignes d'attribution demandées par la session.
- **Sécurité** : aucun secret dans le dépôt, aucun service payant, aucune donnée personnelle.

## 4. Trier l'INBOX

Pour chaque entrée sous « À traiter » :
- idée de mécanique → section « Idées » de `docs/MECANIQUES.md` (reformulée, avec la date) et, si elle est claire, une tâche dans le jalon pertinent ;
- remarque de DA → `docs/DA.md` si c'est une règle, sinon tâche de correction ;
- bug ou retour de jeu → tâche dans le jalon en cours, priorité haute ;
- réponse à une question → reporte la réponse dans `docs/QUESTIONS.md` (section « Répondues ») et applique-la ;
- description du monde (lieu, peuple, histoire) → `docs/monde/` (voir ci-dessous) ;
- ambigu → question dans `docs/QUESTIONS.md`, n'invente pas.

**Structurer le monde.** Quand `notes/` ou l'INBOX apportent du contenu sur l'univers, intègre-le dans la bonne fiche de `docs/monde/` (une tâche à part entière si c'est volumineux). Règle du canon :
- ce qu'Antoine a écrit fait foi ; cite la source (`Source : notes/fichier.md`) ;
- ce que tu ajoutes pour combler un trou est marqué `*(proposé)*` et ne sert de base à rien (carte, asset, dialogue) tant qu'il n'est pas validé ;
- en cas de contradiction entre deux notes, pose une question au lieu de trancher ;
- tiens à jour `docs/monde/glossaire.md` (orthographe de référence des noms propres).

Puis déplace l'entrée dans « Traité » avec une flèche vers sa destination (`→ MECANIQUES.md § Réputation`). Garde les 20 dernières entrées traitées, supprime les plus anciennes.

## 5. Gabarit de PR

```
## Quoi
Une phrase.

## Pourquoi
Tâche ROADMAP concernée (M1-3) ou retour d'Antoine.

## À regarder
- captures : jour / crépuscule / nuit
- ce que tu dois vérifier en jouant (touches, endroit)

## Questions
- (ou « aucune »)

## Vérifié
- [x] tools/check.sh
- [x] captures relues
```

## 6. Environnement

```bash
# Godot (binaire officiel, depuis GitHub)
mkdir -p ~/godot && cd ~/godot
curl -sSL -o g.zip https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_linux.x86_64.zip
unzip -q g.zip && export GODOT=~/godot/Godot_v4.7.2-stable_linux.x86_64
# Python : pillow et numpy (pip install --break-system-packages pillow numpy si absents)
# Captures : xvfb-run et Mesa (apt-get install -y xvfb libgl1-mesa-dri si absents)
```

| Commande | Effet |
|---|---|
| `python3 tools/assetgen/build.py` | régénère assets, manifeste et `docs/apercu_assets.png` |
| `tools/check.sh [filtre]` | assets conformes + import + tests (comme la CI) ; `inventaire` ou `inventaire::test_poids` pour un seul fichier ou un seul test |
| `tools/capture.sh <dossier> [x,y]` | captures jour / crépuscule / nuit, caméra sur x,y |
| `tools/carte.sh <image> [carte] [phase]` | vue d'ensemble d'une carte entière, à l'échelle 1 |
| `python3 tools/numeros.py` | prochains numéros libres de décision et de question, numéros pris par chaque branche `claude/*` non fusionnée, doublons (code 1 s'il y en a) ; signale aussi une branche modifiée il y a moins de 2 h (§ 2, étape 0) |
| `$GODOT --path game` | lancer le jeu (avec écran) |

## 7. Définition de « terminé »

Une tâche est terminée quand : le critère de fin écrit dans la ROADMAP est atteint, `tools/check.sh` passe, les captures ont été regardées, les docs concernées sont à jour, et la PR est ouverte avec le gabarit.

## 8. Format d'une entrée de JOURNAL

```
## AAAA-MM-JJ — <tâche>
- Fait : …
- Appris / piégeux : …
- Prochaine étape : …
```
