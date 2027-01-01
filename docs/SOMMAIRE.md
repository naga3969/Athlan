# Sommaire de la documentation

Version : 0.9.0 — 2027-01-01

Où trouver quoi, sans tout relire (demande d'Antoine, INBOX du 2026-12-17). À lire en début de séance, juste après `CLAUDE.md` ; à tenir à jour dans la même PR qu'un document créé, renommé ou qui change d'état. Les états : **canon** (Antoine l'a écrit ou validé), **validé** (fusionné), *proposé* (attend Antoine), **à faire**.

## 1. Par question

| Je cherche… | Je lis… |
|---|---|
| ce qu'est le jeu, ce qu'il n'est pas | `docs/VISION.md` (Antoine seul) |
| ce qu'Antoine vient de dire | `INBOX.md` § À traiter, puis `docs/QUESTIONS.md` (réponses sous les questions ouvertes) |
| ce qu'il reste à faire, dans quel ordre | `ROADMAP.md` (jalon en cours, pistes C, W, O) |
| ce qui a été fait aux séances d'avant, et les pièges | `JOURNAL.md` (3 dernières entrées) |
| pourquoi une chose est comme elle est | `docs/DECISIONS.md` (D-001 à D-087, les plus récentes en haut) |
| comment une mécanique marche, et si elle est codée | `docs/MECANIQUES.md` (en place, validées, proposées, idées) ; fiches longues dans `docs/mecaniques/` |
| à quoi doit ressembler une chose | `docs/DA.md` (format, lumière, couleurs, chaque famille d'assets, interface, à éviter) ; couleurs : `tools/assetgen/palette.json` |
| un lieu, un peuple, un dieu, une date de l'univers | `docs/monde/` (§ 3 ci-dessous) ; l'orthographe d'un nom : `docs/monde/glossaire.md` |
| un poisson, la pêche | `docs/mecaniques/peche.md` |
| ce que le héros sait, les grands livres | `docs/mecaniques/grands-livres.md` |
| les gestes de l'alchimie, les bases, l'effet selon la base | `docs/mecaniques/alchimie-trois-phases.md` |
| une plante, un composant, un effet d'alchimie | `docs/monde/alchimie.md` (le grand livre) ; les règles : `docs/mecaniques/botanique.md`, `docs/mecaniques/alchimiste.md` |
| comment écrire une carte, un dialogue, une quête, un objet, une plante, un composant, un PNJ | `game/maps/LEGENDE.md`, `game/dialogues/LISEZMOI.md`, `game/quetes/LISEZMOI.md`, `game/objets/LISEZMOI.md`, `game/plantes/LISEZMOI.md`, `game/alchimie/LISEZMOI.md`, `game/pnj/LISEZMOI.md` |
| comment lancer, tester, capturer | `CLAUDE.md` § 6 |

## 2. Pilotage

| Fichier | Contenu | Qui écrit |
|---|---|---|
| `CLAUDE.md` | mode d'emploi des séances : routine, règles, gabarit de PR, environnement | Claude |
| `INBOX.md` | idées et retours d'Antoine ; « Traité » garde les 20 dernières entrées et leur destination | Antoine (Claude trie) |
| `ROADMAP.md` | jalons M0 à M13 en trois phases ; pistes **C** (conception), **W** (monde), **O** (outillage) ; « Plus tard » | Claude |
| `JOURNAL.md` | une entrée par séance : fait, appris / piégeux, prochaine étape | Claude |
| `docs/QUESTIONS.md` | questions ouvertes (ce qu'elles bloquent), puis répondues (réponse citée → où elle est appliquée) | Claude ; Antoine répond |
| `docs/DECISIONS.md` | une décision par entrée : quoi, pourquoi, ce qui la remettrait en cause | Claude |

## 3. Le monde (`docs/monde/`, à partir de `notes/`)

Règle du canon : `docs/monde/README.md`. Les notes d'Antoine (`notes/`) ne sont jamais modifiées.

| Fichier | Contenu | État | Source |
|---|---|---|---|
| `regions.md` | l'Empire : territoire (mers, relief, fleuves, côtes, le sud), voisins (dont Nebour), les 14 provinces et leur ville, le territoire de Cathare, organisation, rangs de noblesse ; **Geberg** en détail | canon (écarts tranchés, Q39, Q40, Q44, Q45) | `notes/Empire`, description et carte (Q35, Q39) |
| `duches.md` | les 13 autres duchés : situation, ville, architecture, artisanat, climat, société, tensions, entrée dans l'Empire | canon (structuré, rien d'inventé ; écarts tranchés, Q44) | `notes/Empire` § 1 à 14, Q39 |
| `villes/cathare.md` | la capitale : deux villes, quartiers, trois îles, trois sœurs, le palais (inspiration seulement) | canon | `notes/Empire` |
| `croyances.md` | cinq régions de croyance ; l'Ancien, le Protecteur, Suma, Catiar | canon, **incomplet** (Antoine annonce la suite, W-10) | `notes/Empire`, Q37 |
| `histoire.md` | calendrier (an 0 = traité de la Sambre), les cinq empereurs, la Confédération des trois et le secret des trois sœurs, chronologie de −24 à 108, l'entrée de chaque province, ce qui en reste au temps du jeu | canon ; points ouverts en Q42 | `notes/Empire` § Histoire et sections des duchés |
| `peuples.md` | cultures, apparence, langues | **à faire** (vide) | — |
| `monnaie.md` | piastre, denier, liard, ob, tournoi | canon | Q21, Q22 |
| `alchimie.md` | le grand livre : ingrédients (flore, champignons, roches et minéraux, faune), leurs composants en Ȼ ; les **43 composants** (élément, usage, seuils, effets) ; où on les trouve, chacun ayant au moins un ingrédient ; la règle pour inventer un ingrédient | canon, dont les 33 ingrédients inventés en W-9 (validés, Q43 ; Antoine les retouchera au fil de sa relecture, Q45) ; 3 composants et 3 plantes encore *proposés* ; Épard à situer ; éléments sans usage pour l'instant (Q38) | `notes/alchemie`, tableau des composants, W-9 et Q43 |
| `glossaire.md` | orthographe de référence (≈ 125 noms) | canon, graphies provisoires signalées | toutes |
| Carte d'ensemble | dessin d'Antoine au crayon | canon | `notes/CarteEmpire.jpg` |

**Ce qui reste dans `notes/Empire` sans être structuré** : plus rien (duchés : W-2 ; histoire : W-4) ; les écarts sont en questions (Q42, Q44).

**Rangement** : la bible a été relue d'un bout à l'autre le 2026-12-26 (W-11, D-075) : vocabulaire (« province » = « duché ») et groupes dans `docs/monde/README.md` § Vocabulaire ; renvois vers `histoire.md` depuis `regions.md`, `villes/cathare.md` et `croyances.md` ; glossaire relu (graphies, ordre alphabétique). Prochain rangement : après M5, ou au plus tard dix séances après celle-ci.

## 4. Les mécaniques

| Fichier | Contenu | État |
|---|---|---|
| `docs/MECANIQUES.md` | tableau de tout ce qui est **en place** (avec code et test), les fiches **validées** et **proposées** courtes, les **idées** d'Antoine | à jour à chaque PR |
| `docs/mecaniques/botanique.md` | plantes au sol, cueillir, reconnaître et herbier, compétence Botanique, fraîcheur et séchage, plantes de l'Aberu | validée, codée en M4-1 à M4-4 |
| `docs/mecaniques/alchimiste.md` | composants et concentration, charge toxique, analyse et grimoire, règle des seuils, compétence (ses gestes et ses réactions sont remplacés par la fiche des trois phases) | validée (Q33, Q38 : le plus haut seuil remplace ; Q41 : pur débutant, qui apprend les composants en travaillant, chiffres *proposés*) ; éléments et réactions **en attente** d'Antoine ; M4-5a à M4-5f codées (composants et préparations ; la trousse, ses cinq gestes, apprendre en travaillant ; boire et appliquer, effets, charge toxique ; la table d'alchimiste : réduire, distiller, analyser ; le grimoire ; le temps restant) |
| `docs/mecaniques/peche.md` | pêche au flotteur et au leurre : lancer chargé, touche, ferrer, ramener sans casser, appâts, équipement, poissons de Geberg (eau, heure, rareté), compétence Pêche (fabriquer), le pêcheur de la cabane | validée (Q50) ; le flotteur est codé (M4-6a), la suite en M4-6b à e ; fiches d'espèces : `game/peche/` |
| `docs/mecaniques/grands-livres.md` | ce que le héros apprend, ligne par ligne : fiches de caractéristiques des composants, des ingrédients et des poissons ; livre de recettes ; barre, recherche, écran | validée (Q51) ; livres de la flore (M4-11a) et de la faune aquatique (M4-11e) codés, la suite en M4-11b à d |
| `docs/mecaniques/alchimie-trois-phases.md` | refonte demandée par Antoine : réduire l'ingrédient, travailler l'extrait, mettre en base ; graisses, liquides, huiles ; effet de chaque composant selon la base ; conjonctions | validée (Q52) ; M4-12a à c codées, reste la conjonction (M4-12d) ; à fondre alors avec `alchimiste.md` |

Fiches de métier **à faire** (C-7a) : bûcheron, mineur, cuisinier, chasseur, forgeron… Fiches de conception **à faire** : C-1 compétences, C-2 réputation, C-3 commerce, C-4 combat, C-7b posséder et produire, C-8 camp et compagnons.

## 5. Le jeu (`game/`) et les outils

- `game/maps/` : cartes en texte et leur légende ; `game/dialogues/`, `game/quetes/`, `game/objets/`, `game/plantes/`, `game/alchimie/` (composants), `game/pnj/` : contenus en texte, chacun avec son `LISEZMOI.md`.
- `game/scripts/`, `game/autoload/` : le code ; `game/tests/test_*.gd` : les tests.
- `tools/assetgen/` : le générateur d'assets et `palette.json` ; `tools/check.sh`, `tools/capture.sh`, `tools/carte.sh`, `tools/numeros.py` (CLAUDE.md § 6).
- `docs/captures/<branche>/` : les captures jointes aux PR ; `docs/apercu_*.png` : planches des assets.
