# Mécaniques

Version : 0.7.0 — 2026-12-05

État : **en place** (dans `main`), **validée** (Antoine d'accord, pas encore codée), **proposée** (attend Antoine), **idée** (brute, issue de l'INBOX).

## En place

| Mécanique | Détail | Code | Test |
|---|---|---|---|
| Déplacement | 8 directions, 72 px/s, flèches ou ZQSD/WASD ; marche animée en 4 temps | `scripts/hero.gd`, `scripts/character_sprite.gd` | `test_monde.gd`, `test_personnages.gd` |
| Collisions | emprise au sol de chaque décor (manifeste) | `scripts/prop.gd` | `test_monde.gd` |
| Profondeur | tri par position des pieds (y-sort) | `scripts/main.gd` | `test_monde.gd` |
| Jour / nuit | heure continue (0 à 24 h, temps arrêté par défaut), 3 moments repères, touche T ; lampes (18 h 30 – 7 h) et lanterne du héros (20 h 30 – 6 h) | `scripts/day_night.gd` | `test_monde.gd`, `test_debogage.gd` |
| Menu de débogage | B (provisoire, demande d'Antoine) : heure et vitesse du temps, passe-muraille, vitesse du héros, téléportation, collisions (outil de test, pas une mécanique de jeu) | `scripts/debug_menu.gd` | `test_debogage.gd` |
| PNJ | se tourne vers le héros à moins de 56 px | `scripts/npc.gd` | — |
| Cartes | fichiers texte à deux calques | `scripts/map_data.gd` | `test_carte.gd` |
| Eau | mare et ruisseau infranchissables à pied ; roseaux et galets traversables | `scripts/water_body.gd`, `shaders/ground.gdshader` | `test_monde.gd`, `test_carte.gd` |

## Validées

Décisions d'Antoine (réponses aux questions), pas encore codées.

| Mécanique | Décision | Source |
|---|---|---|
| Cœur du jeu | Être libre de ce qu'on veut être. On **explore** le plus souvent : les lieux, les personnages et leurs histoires, grandes ou petites. En s'y mêlant, on combat, on tisse des relations, on commerce (ou les trois). Le combat n'est pas la solution à tout. | Q2 |
| Combat | **Au tour par tour** (permet des mécaniques plus profondes) ; styles selon l'arme (épée, hache, arc, magie). | Q4 |
| Libre de qui l'on est | Pilier 3 de VISION : répondre aux problèmes de bien des façons ; de l'influence par ses exploits, sa richesse, sa connaissance ou sa force. Les histoires peuvent emmener ailleurs, ou l'on reste et l'on monte son commerce (à développer plus tard). | Q8, VISION § 3 |
| Pas de niveaux | La progression passe par des **compétences** qui s'apprennent puis s'améliorent ; pas de niveau de personnage. | VISION § 7 |
| Mort | On peut mourir, mais la mort n'est pas définitive. | VISION § 12 |

## Proposées

-

## Idées

Reformulées depuis l'INBOX d'Antoine. Chacune deviendra une fiche « proposée » (tâches C-1 à C-8 de `ROADMAP.md`).

| Idée | Ce qu'Antoine a demandé | Date | Tâche |
|---|---|---|---|
| Interactions | Interagir avec les objets et les PNJ | 2026-12-05 | C-6, puis M2 |
| Inventaire | Avoir un inventaire | 2026-12-05 | C-6, puis M3 |
| Caractéristiques | Préparer un système de caractéristiques du personnage (elles pèsent sur le commerce) | 2026-12-05 | C-1 |
| Combat | Plusieurs styles selon l'arme : épée, hache, arc, magie (une description détaillée de la magie va arriver) ; au tour par tour (Q4) | 2026-12-05 | C-4 (attend la note sur la magie) |
| Commerce | Classique : le prix dépend de l'objet, de la réputation et des caractéristiques | 2026-12-05 | C-3 |
| Réputation | Différente selon le lieu et selon la classe sociale : artisans, commerçants, bandits, soldats, clergé, noblesse | 2026-12-05 | C-2 |
| Quêtes | On reçoit des quêtes ; affichage, repère sur la mini-carte, description, étapes, réussite | 2026-12-05 | C-5, puis M3 |
| Artisanat | Pouvoir devenir artisan plutôt que combattant, avec des mécaniques à la *La Guilde 2* (métier, atelier, production, vente) | 2026-12-05 | C-7a, C-7b, puis M4 et M10 |
| Compétences | Nombreuses (forgeron, botanique, combat à une main, éloquence, vol, discrétion…) ; elles décident de ce qu'on peut faire et de la qualité de ce qu'on fait. Avec la réputation et les possessions, elles forment la progression | 2026-12-05 (VISION § 7) | C-1 |
| Origines | Au départ, un choix limité de passés qui donnent les premières compétences | 2026-12-05 (VISION § 8) | C-1 |
| Récolte et fabrication | Cueillir des fleurs, faire de l'alchimie et des potions ; forger une épée ; chasser et récolter pour fabriquer. À terme : artisan de renom appelé par les rois, ou chaîne d'établissements (mine, fonderie, forge) et routes commerciales | 2026-12-05 (VISION § 5) | C-7a, C-7b |
| Métiers et ressources | Commencer à rédiger les mécaniques de métier, avec les différents objets à récolter | 2026-12-05 (INBOX) | C-7a (prochaine de la piste C), puis M4 |
| Rencontres sur la route | Des bandits surgissent : on se bat, on paie, on les convainc, voire on les recrute ; les routes ont leurs dangers et leurs découvertes | 2026-12-05 (VISION § 5) | C-4, C-2 |
| Ascension sociale | Devenir chevalier et recevoir des missions de son seigneur, conseiller d'un duc en campagne, seigneur d'une région | 2026-12-05 (VISION § 5) | C-2, puis M12 |
| Le camp et les compagnons | Le hub du jeu est « le camp », qui prend l'importance que le joueur lui donne ; le joueur voyage surtout seul, ses compagnons restent au camp, chez lui ou dans ses commerces | 2026-12-05 (VISION § 8 et 9) | C-8 |
| Histoires | Plusieurs grandes histoires qu'on peut commencer à des endroits différents, des histoires secondaires et des petites ; elles se croisent ; les choix ont des conséquences. Sans doute l'élément principal | 2026-12-05 (VISION § 10) | C-5 |
| Souris | Commandes au clavier et à la souris (aujourd'hui : clavier seul) | 2026-12-05 (VISION § 14) | M2 (interactions) |
| Panoramas | Récompenser l'exploration par des points de vue « waouh » : grands paysages, ou petit coin au bord d'un ruisseau | 2026-12-05 | après M1 (rendu) ; à préciser : simple vue, ou découverte notée ? |
