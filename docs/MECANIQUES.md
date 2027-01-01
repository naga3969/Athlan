# Mécaniques

Version : 0.42.0 — 2027-01-01

État : **en place** (dans `main`), **validée** (Antoine d'accord, pas encore codée), **proposée** (attend Antoine), **idée** (brute, issue de l'INBOX).

## En place

| Mécanique | Détail | Code | Test |
|---|---|---|---|
| Déplacement | 8 directions, 72 px/s, flèches ou ZQSD/WASD ; marche animée en 4 temps | `scripts/hero.gd`, `scripts/character_sprite.gd` | `test_monde.gd`, `test_personnages.gd` |
| Collisions | emprise au sol de chaque décor (manifeste) | `scripts/prop.gd` | `test_monde.gd` |
| Profondeur | tri par position des pieds (y-sort) | `scripts/main.gd` | `test_monde.gd` |
| Jour / nuit | heure continue (0 à 24 h), 4 moments repères (aube, jour, crépuscule, nuit), touche T ; lampes (18 h 30 – 7 h) et lanterne du héros (20 h 30 – 6 h) | `scripts/day_night.gd` | `test_monde.gd`, `test_debogage.gd`, `test_temps.gd` |
| Le temps qui passe | l'horloge tourne seule : 1 min réelle = 1 h de jeu ; le jour change à minuit (semaine de 7 jours numérotés, Q13) ; « Jour 3 — 14 h » en haut à droite ; suspendu par `paused` (dialogues), arrêté ou accéléré par le menu de débogage, arrêté pendant les captures | `scripts/day_night.gd`, `scripts/clock_hud.gd` | `test_temps.gd` |
| Interagir | E ou clic gauche ; cible = objet ou PNJ le plus proche devant le héros (≤ 24 px, cône de 60°) ; invite « E Verbe » au-dessus ; boîte de texte (E, clic ou Échap pour refermer), héros immobile et temps suspendu pendant la lecture ; verbes et textes dans `tools/assetgen/interactions.py` → manifeste | `scripts/interaction.gd`, `scripts/interact_prompt.gd`, `scripts/text_box.gd`, `scripts/ui_style.gd` | `test_interaction.gd` |
| Dialogues | E sur un PNJ qui a un fichier `game/dialogues/<nom>.txt` : répliques qui s'écrivent, descriptions, 2 à 4 réponses (haut / bas, chiffres, souris), passages, conditions `[si fait]`, faits retenus pour la partie (`~ retiens`) ; le temps s'arrête, le PNJ regarde le héros ; format dans `game/dialogues/LISEZMOI.md` (D-034). Premier dialogue : l'aubergiste *(répliques proposées, Q14)* | `scripts/dialogue.gd`, `scripts/facts.gd`, `scripts/text_box.gd`, `scripts/interaction.gd` | `test_dialogues.gd` |
| Coffres | E ou clic : le coffre s'ouvre (image ouverte) ; il reste ouvert pour la partie, même si la carte est rechargée (fait `ouvert:<carte>:x,y`) ; verbe « Ouvrir » puis « Fouiller » (D-036). M3-3 : c'est un contenant ; E ouvre la **fenêtre du coffre** (coffre / sac : E Prendre ou Déposer un exemplaire, R Tout prendre ; héros figé, temps arrêté) ; contenu de départ en liste d'objets dans la section `[contenus]` de la carte, sinon vide (D-047) | `scripts/prop.gd`, `scripts/container_screen.gd`, `scripts/world_items.gd`, `scripts/map_data.gd` | `test_coffres.gd`, `test_prendre_poser.gd` |
| Objets au sol | des piles posées sur une case (section `[au_sol]` de la carte, ou jetées depuis l'inventaire aux pieds du héros) ; E « Ramasser » prend toute la pile, sauf au-delà d'une fois et demie la charge ; elles restent où on les a laissées d'une carte à l'autre (D-047) | `scripts/ground_item.gd`, `scripts/world_items.gd`, `scripts/main.gd` | `test_prendre_poser.gd` |
| Ce qui appartient à quelqu'un | section `[proprietaires]` de la carte (`x,y : qui`), pour un coffre ou des objets au sol : invite en rouge, « Voler » au lieu de « Prendre » ou « Ramasser » ; chaque prise retient les faits `vole:<qui>` et `vole:<carte>:x,y`, sans autre conséquence en M3 (la réputation viendra avec C-2). **Permission** (M3-8, limitée en M3-10 selon Q28) : un dialogue `~ permets carte x,y objet [N]` laisse le héros prendre **cet objet, ce nombre** dans un coffre sans voler ; la permission se consomme à chaque prise, le reste du coffre se vole toujours (verbe, message et mention « permis » ligne par ligne dans la fenêtre ; fait `permis:<carte>:x,y:<objet>` ; sauvegardée) | `scripts/world_items.gd`, `scripts/container_screen.gd`, `scripts/ground_item.gd`, `scripts/interact_prompt.gd` | `test_prendre_poser.gd` |
| Donner et recevoir en parlant | dans les dialogues : conditions `[si a objet]`, `[si a 3 objet]`, `[si a 2 deniers]` (sac, équipement et bourse), actions `~ donne` (le PNJ donne au héros) et `~ prends` (le héros donne, tout ou rien : rien ne bouge s'il n'a pas de quoi) ; notification « + Pain de seigle » / « – 1 denier » en haut à gauche, 3 s, aussi quand on ramasse au sol ; la soupe de l'aubergiste coûte un denier, la servante échange une chandelle contre un pain *(proposé)* (D-048) | `scripts/dialogue.gd`, `scripts/exchange_notice.gd`, `scripts/inventory.gd` | `test_echanges.gd` |
| Portes et intérieurs | E sur une porte (« Entrer », « Sortir ») ou pousser vers elle depuis son seuil : fondu au noir, carte d'intérieur à part (Q12), arrivée sur le seuil de la porte d'arrivée, tourné à l'opposé ; l'heure et le jour sont gardés ; liens dans la section `[portes]` des cartes, dans les deux sens (D-040). Premier intérieur : la salle de l'auberge, une pièce vide de 11 × 6 cases (M2-5) | `scripts/door.gd`, `scripts/interior.gd`, `scripts/main.gd`, `scripts/map_data.gd` | `test_portes.gd` |
| Inventaire | sac principal au poids (charge de 30 kg ; au-delà, marche ralentie de 0,8 à 0,45 ; au-delà de 45 kg, plus rien à ramasser), objets empilés ; deux sacs spécialisés (ceinture, bandoulière) qui prennent un type, ont une contenance et ne comptent qu'une part de leur contenu (Q20, Q23) ; équipement (main, autre main, tête, corps, pieds) ; bourse en piastres, **dessinée en pièces** (piastre de fer, denier de bronze, liard d'argent, ob d'or, tournoi d'or et d'obsidienne ; nom des pièces au survol de la souris), comme la valeur des objets (M3-3b) ; la lanterne n'éclaire que tenue dans l'autre main ; paquetage de départ *(proposé)* ; écran **Tab** ou **I** (onglets par catégorie et « Équipé », liste, détail, E Manger / Équiper / Ôter, X Jeter), temps arrêté (D-046). Jeter pose l'objet au sol, aux pieds du héros (M3-3) | `scripts/inventory.gd`, `scripts/inventory_screen.gd`, `scripts/item_db.gd` | `test_inventaire.gd` |
| Sauvegarde | menu **Échap** (Reprendre, Sauvegarder, Charger, Charger l'auto, Quitter ; pas de « Quitter » sur le web) ; temps arrêté ; un emplacement du joueur et une **sauvegarde automatique à chaque porte franchie** ; le moment sauvegardé (« Jour 3 — 14 h 20 ») à droite de chaque ligne ; tout l'état de partie (carte, case et regard du héros, jour et heure, faits, PNJ, inventaire, coffres, objets au sol) dans un fichier JSON lisible de `user://` (stockage du navigateur sur le web) ; numéro de format ; une sauvegarde illisible, d'un format plus récent ou dont la carte n'existe plus est refusée avec un message, sans rien changer ; un objet disparu des fiches est laissé de côté ; « Quitter » sans avoir sauvegardé demande de confirmer. Les réglages du menu de débogage ne sont pas sauvegardés. Au lancement, toujours une nouvelle partie (Q25) (D-049) | `scripts/save_game.gd`, `scripts/pause_menu.gd`, `scripts/main.gd` | `test_sauvegarde.gd` |
| Mini-carte | en haut à droite sous l'horloge, sur la planche de l'interface : la carte dessinée depuis la carte texte (un pixel par case dehors, trois dedans ; herbe, chemins, pavés, eau et rive, ponton, falaises, bâtiments, portes, arbres en taches ; plancher, murs, meubles) ; héros au milieu en flèche selon son regard (la vue s'arrête aux bords de la carte, comme la caméra) ; **repère suivi** en losange, pointe au bord s'il est hors du cadre, et sur une autre carte la porte qui s'en rapproche (plus court chemin en portes) ; **grande carte** à la touche **M** *(proposé)* (carte entière, noms des repères de la carte, repère suivi en pied ; temps arrêté ; M ou Échap ferme). Le repère est posé par la quête suivie (M3-6) ; une **zone** (Q27) se dessine en disque pâle cerclé (D-050) | `scripts/mini_map.gd`, `scripts/waypoint.gd` | `test_mini_carte.gd` |
| Quêtes | fichiers `game/quetes/*.txt` (format : `game/quetes/LISEZMOI.md`) : titre, genre, **lieu**, résumé, lignes `debut` (une suffit), étapes `==` avec leur **texte à la première personne** (le carnet du héros, Q26), repère **précis**, **zone** ou **PNJ**, ou aucun (Q27), lignes `fin : [si …] -> etape` (plusieurs issues, retour en arrière, `-> reussie` / `-> ratee`), actions à l'entrée d'une étape ; la quête **regarde** les faits, le sac et le lieu (quatre fois par seconde de jeu, pas quand le temps est arrêté) et saute une étape déjà remplie ; faits `quete:<id>`, `quete:<id>:<etape>`, `quete:<id>:reussie` / `ratee` ; dans les dialogues, `~ quete id` et `[si lieu carte x,y r]` ; ramasser au sol retient `ramasse:<carte>:x,y`. **Annonces** en haut à gauche, 5 s (« Nouvelle quête », « Étape suivante », « Quête réussie » / « ratée », avec la page de l'étape). **Journal** touche **J** : onglets En cours / Masquées / Terminées, rangé par lieu puis par importance, le carnet page par page ; E **Suivre** (une seule suivie, la dernière commencée d'office), H **Masquer** / Montrer (pas d'abandon, Q26) ; temps arrêté. Repère de la quête suivie sur la mini-carte. Sauvegardées (D-052). Quête de démonstration : les pommes du jardinier *(proposée)* ; première petite quête : « Le fer de la jument » (M3-8, *proposée*) : le palefrenier la donne, le repère suit le forgeron, son coffre, un denier | `scripts/quest.gd`, `scripts/quests.gd`, `scripts/quest_journal.gd`, `scripts/exchange_notice.gd`, `scripts/dialogue.gd` | `test_quetes.gd` |
| Menu de débogage | B (provisoire, demande d'Antoine) : heure et vitesse du temps, passe-muraille, vitesse du héros, téléportation, collisions (outil de test, pas une mécanique de jeu) | `scripts/debug_menu.gd` | `test_debogage.gd` |
| PNJ | se tourne vers le héros à moins de 56 px | `scripts/npc.gd` | `test_interaction.gd` |
| Les PNJ se déplacent | emploi du temps par PNJ (`game/pnj/*.txt` : heure → carte et case → regard → action, `~ cache` pour disparaître) ; chemin A* sur la grille (bâtiments, eau, falaises, murs, meubles solides ; pas de coin coupé) ; marche à 40 px/s ; passage des portes dans les deux sens ; saut direct hors de vue ; le héros barre la route → attente 0,8 s puis détour, abandon au bout de 3 s s'il est planté sur l'arrivée ; arrêt pendant un dialogue ; menu de débogage : chemins et état des PNJ. Premier emploi du temps : l'aubergiste *(proposé, Q14)* (D-042) | `scripts/schedule.gd`, `scripts/walk_grid.gd`, `scripts/townsfolk.gd`, `scripts/town_life.gd`, `scripts/npc.gd` | `test_pnj.gd` |
| Cartes | fichiers texte à deux calques | `scripts/map_data.gd` | `test_carte.gd` |
| Eau | mare et ruisseau infranchissables à pied ; roseaux et galets traversables | `scripts/water_body.gd`, `shaders/ground.gdshader` | `test_monde.gd`, `test_carte.gd` |
| Alchimie : composants et préparations | 46 fiches de composants (`game/alchimie/composants.txt` : nom, élément, usage, difficulté d'analyse, seuils en Ȼ **pour chaque base** ; format dans son `LISEZMOI.md`), tirées du tableau d'Antoine ; champ `composants` des fiches d'objets (les parties cueillies, concentrations du grand livre) ; concentration d'une partie = grand livre × qualité (×0,5 à ×1,5), au dixième de Ȼ ; **préparations** (extrait, pâte, potion, huile, onglet Préparations) à base et composants dans la clé de pile (`pate#saindoux:varbulle=9+phillipenne=2`), qui s'empilent quand elles sont égales ; dans le sac, composants **connus** en clair, les autres en « ? », rien pour une plante pas encore reconnue ; savoir alchimique global (aucun composant connu au départ : le héros est un pur débutant, Q41 ; fait `composant:<id>`), sauvegardé ; option de capture `--know-comp` (D-066). Les gestes, user, la table et le grimoire : M4-5b à M4-5e | `scripts/alchemy.gd`, `scripts/alchemy_db.gd`, `scripts/item_db.gd`, `scripts/item_state.gd`, `scripts/inventory_screen.gd` | `test_preparations.gd` |
| Alchimie : la trousse, les trois phases | **trousse d'alchimiste** (mortier, linge, fioles ; outil, au départ dans le sac *(proposé)*) ; dans le sac, **E Ouvrir** ouvre sa fenêtre (ingrédients et préparations à gauche, geste au milieu, ce qu'il donne à droite, composants inconnus en « ? » ; héros figé, temps du monde arrêté) ; sur soi, le minimum : **piler** (partie → 1 extrait, sans perte, 10 min), **presser** (fruit → 2 extraits ×0,6, 10 min), **mélanger** (deux extraits → deux doses à la moyenne, 5 min), **mettre en base** (extrait + base → 1 à 3 doses de pâte, de potion ou d'huile, 5 min) ; neuf **bases** (saindoux, graisse de mouton, beurre de coco ; eau, vin, eau-de-vie ; huiles de lin, de poix, de noix) dont la **force** multiplie la concentration et la **durée** l'heure de base ; eau au puits et à l'abreuvoir (**E Puiser**, jusqu'à six fioles), saindoux, vin et eau-de-vie chez la servante, huile de lin chez le forgeron ; arrondi au dixième, la moitié vers le bas ; E une dose, R toute la pile ; le temps passe d'un coup ; **apprendre en travaillant** (Q41, Q46) ; anciennes sauvegardes converties (D-084, D-085) | `scripts/alchemy_kit.gd`, `scripts/alchemy_screen.gd`, `scripts/save_game.gd` (`upgrade`), `scripts/prop.gd` (`fill`), `objets/ingredients.txt` | `test_trousse.gd`, `test_bases.gd` |
| Alchimie : user d'une préparation | dans le sac, **E Boire** (potion), **E Appliquer** (pâte) ou **E Enduire** (huile, sur l'objet en main), une dose ; un extrait ne sert pas tel quel ; **l'effet dépend de la base** (la Varbulle bue ne fait rien, D-085) ; le sac se ferme, ce qu'on ressent s'annonce (texte du seuil, trois lignes) ; pour chaque composant, le plus haut seuil atteint (Q38), rien en dessous ; par la peau, les poisons n'entrent pas *(proposé)* ; une heure par dose (validé, Q47), multipliée par la durée de la base ; **Varbulle** : la nuit s'éclaircit ; **Soladune** : on dort 8 h ; **Ignias, Virelle, Amérine** : pas léger (×1,15) ; **Maillilis** : une relance du prochain jet raté (examiner, apprendre en travaillant) ; **charge toxique** : poisons bus, Ȼ 1 de moins par heure, sans effet avant C-4 ; **Belara** bue : la charge tombe de moitié (Ȼ 1,7) ou toute (Ȼ 2,3) *(proposé)* ; état du corps sous la mini-carte, avec le **temps restant** de chaque effet (« Yeux de nuit — 48 min », M4-5f) ; effets ressentis gardés pour le grimoire ; sauvegardé ; l'**airelle** (Virelle) dans le pré de la gorge (D-073, D-080) | `scripts/body.gd`, `scripts/inventory_screen.gd`, `scripts/day_night.gd`, `scripts/clock_hud.gd` | `test_user_preparation.gd` |
| Alchimie : la table d'alchimiste | **table d'alchimiste** dans la cuisine de l'Aberu, contre le mur de devant (lettre `O`), prêtée par l'aubergiste *(proposé)* ; **E Travailler** ouvre la fenêtre de la trousse titrée « Table d'alchimiste », sans besoin de la trousse, avec les gestes qui demandent un feu, un alambic ou un creuset : **macérer** (partie → extrait ×0,8 sans les traces, une nuit), **distiller** (extrait → deux extraits : le plus fort seul ×0,6 à 30, le reste ×0,7 ; rien à égalité ; 2 h), **calciner** (extrait → le même sans son plus fort, 30 min), **concentrer** (deux extraits → un, ×2 puis 10 % de perte à 30, 1 h), **conjoindre** (deux composants du même extrait, à Ȼ 0,5 au moins, en donnent un troisième, 2 h ; six conjonctions dans `alchimie/conjonctions.txt` ; rien de prévu : seul le temps est perdu ; inconnue tant qu'on n'a pas essayé, D-086), **analyser** (partie déjà reconnue → l'exemplaire est usé, jet sous 30 + 30 − 10 × difficulté, entre 10 et 95 sur 100 ; une réussite fait connaître le plus concentré des composants qu'on ignore, avec sa concentration ; 1 h ; rien d'usé s'il n'y a rien à apprendre) ; braises du réchaud allumées jour et nuit (D-074, D-085) | `scripts/alchemy_kit.gd`, `scripts/alchemy_screen.gd`, `scripts/alchemy_db.gd`, `scripts/interaction.gd`, `maps/auberge_salle.txt` | `test_table_alchimiste.gd`, `test_conjonction.gd` |
| Alchimie : le grimoire | chaque geste note la **recette** de ce qu'il donne (l'arbre des gestes depuis les plantes cueillies) ; une préparation dont on use et dont on **sent un effet** est réussie *(en attendant le livre de recettes, où le joueur choisira, Q49)* : sa recette s'écrit au grimoire ; onglet **Grimoire** du carnet (J) : composants connus (élément, usage, comment je l'ai appris, où je le trouve, unions trouvées, effets par seuil, « ? » pour ceux pas encore sentis), préparations réussies (gestes dans l'ordre, ce qu'elles font) ; à la table, ligne **Refaire** : E refait tous les gestes d'un coup avec les plantes du sac (la première pile qui en a assez), rien n'est pris s'il en manque ; sauvegardé ; option de capture `--brew` (D-077) | `scripts/alchemy.gd`, `scripts/alchemy_kit.gd`, `scripts/alchemy_screen.gd`, `scripts/quest_journal.gd`, `scripts/body.gd` | `test_grimoire.gd` |
| Grands livres : la flore | touche **L** (`BooksScreen`), temps arrêté ; livre **Flore et faune**, une page par plante, rangée par chapitre : **aperçue** (« Clochettes pourpres ? ») dès que la plante a été devant soi, **ouverte** quand on la reconnaît ; lignes : nom, milieu, notes, lieux de cueillette (repère de carte le plus proche), parties prises et leur outil, **composants par partie** ; un composant connu se lit **à peu près** en travaillant la partie (« Varbulle, beaucoup »), **exactement** à l'analyse (« Varbulle Ȼ 1 ») ; le sac, la table et le grimoire suivent la même règle ; « 5 pages ouvertes sur 10 » ; l'herbier a quitté le carnet ; sauvegarde (une partie d'avant garde plantes, parties et sources, à peu près) ; un livre se déclare (`Book`) | `scripts/book.gd`, `books.gd`, `flora_book.gd`, `books_screen.gd` | `test_livres.gd` |
| Pêche au flotteur | canne **en main**, au bord de l'eau et tourné vers elle : **Espace** maintenu charge le lancer (1,2 s, puis la jauge redescend ; 2 à 8 cases) ; le flotteur attend, **frémit** (ferrer là fait fuir), puis **s'enfonce** 0,8 s : trois appuis en une seconde ferrent ; E ou Échap ramène ; au torrent, le courant l'emporte ; **appât** monté dans le sac (E Monter), perdu à chaque touche, ou hameçon nu (trois fois plus long) ; **vers** à la houlette sur la rive (E, six au plus) ; l'espèce dépend de l'eau (lac ou torrent), du fond (distance à la rive), de l'heure, de l'appât et des pontons et roseaux ; vairon, perche, gardon ; prises et plus belles prises sauvegardées ; page au livre **Faune aquatique** (L) | `scripts/fishing.gd`, `scripts/fishing_rod.gd`, `scripts/fish_db.gd`, `scripts/aqua_book.gd`, `game/peche/` | `test_peche.gd` |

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

### Métiers (C-7a) : une fiche par métier, dans `docs/mecaniques/`

Les fiches de métier sont longues : chacune a son fichier (D-056).

| Métier | Fiche | État |
|---|---|---|
| Botaniste (cueillette, herbier) | `docs/mecaniques/botanique.md` | **validée** (PR #44 fusionnée le 2026-12-11) ; **en place** : plantes au sol, cueillir, outil, repousse (M4-1) ; reconnaître (M4-2 ; l'herbier est devenu un grand livre, M4-11a) ; qualité, fraîcheur et séchoir à herbes (M4-3) ; plantes rares (M4-4) |
| Alchimiste (trois phases, concentration, grimoire) | `docs/mecaniques/alchimie-trois-phases.md` | **validée** (fusion de la PR #45 ; réponses à Q33 et seuils du tableau des composants le 2026-12-17 ; Q38 le 2026-12-18 : le plus haut seuil remplace, les éléments attendent) ; M4-5 et M4-12 codées ; la première fiche (`alchimiste.md`) y est fondue ; ingrédients et composants : `docs/monde/alchimie.md` |
| Pêcheur (lancer, flotteur et leurre, ferrer, ramener, poissons de Geberg) | `docs/mecaniques/peche.md` | **validée** (PR #66 fusionnée le 2026-12-30 ; Q50 : l'équipement et l'adresse d'abord, la compétence sert à fabriquer) ; flotteur codé (M4-6a), la suite en M4-6b à e |
| Cuisinier, chasseur, forgeron, mineur, bûcheron… | — | à rédiger (C-7a) |

### Vie du coin de monde (M2) *(proposé en M2-0, à valider par la fusion de la PR)*

Cinq mécaniques qui font de l'auberge et de Crest-Ogel un lieu habité. Chacune donne une tâche de M2 (`ROADMAP.md`) ; rien n'est codé avant la fusion. Les valeurs chiffrées sont des réglages de départ, modifiables en une ligne.

#### Le temps qui passe (M2-1) — **en place** (voir le tableau « En place »)
- L'horloge tourne seule en jeu : **1 minute réelle = 1 heure de jeu**, une journée dure 24 minutes. Elle s'arrête pendant un dialogue et quand le menu de débogage est ouvert sur « temps arrêté ».
- **Jours de la semaine** : 7 jours, numérotés tant que le calendrier n'a pas de noms (Q13). Le jour et l'heure s'affichent discrètement en haut à droite (ex. « Jour 3 — 14 h »).
- **Aube propre** : une teinte d'aube distincte du crépuscule (reste de M1-4b).
- Hors champ pour M2 : dormir, les saisons, la météo.

#### Interagir (M2-2) — **en place** (voir le tableau « En place »)
- Une seule touche d'action : **E** (même place sur AZERTY et QWERTY), et le **clic gauche** sur la cible (VISION § 14 : clavier et souris).
- La cible est l'objet ou le PNJ **le plus proche devant le héros**, à moins d'une case et demie. Une **invite** apparaît au-dessus d'elle : un verbe court (« Parler », « Ouvrir », « Examiner », « Lire »).
- Premières cibles : PNJ (parler), porte (entrer, M2-5), puits et abreuvoir (examiner : une phrase), enseigne (lire), coffre (ouvrir, M2-4).
- Le comportement de chaque objet est déclaré au manifeste (verbe, texte d'examen) : un nouvel objet devient interactif sans toucher au code.

#### Dialogues (M2-3) — **en place** (voir le tableau « En place »)
- Une **boîte de dialogue** en bas de l'écran : nom du PNJ, texte qui s'écrit vite (E ou clic pour tout afficher, puis pour continuer), **choix de réponses** (2 à 4, au clavier ou à la souris).
- Les dialogues s'écrivent dans des **fichiers texte** (`game/dialogues/*.txt`), lisibles en diff, un par PNJ (format en D-031). Ils peuvent **retenir** un fait (« a déjà parlé à l'aubergiste ») et en tenir compte : c'est la graine des histoires de C-5.
- Le PNJ se tourne vers le héros et s'arrête de marcher tant que la conversation dure.
- Hors champ pour M2 : portraits, compétences dans les choix (C-1), réputation (C-2).

#### Coffres et objets (M2-4) — **en place** (voir le tableau « En place »)
- Un coffre s'ouvre (image ouverte / fermée) et dit ce qu'il contient. **Sans inventaire** en M2 : on lit « Une couverture de laine et trois chandelles », on ne prend rien encore (l'inventaire est M3).
- Un coffre ouvert le reste pour la partie, même quand la carte est rechargée (la sauvegarde arrive en M3).
- Chaque coffre peut avoir son propre contenu, écrit dans la carte (section `[contenus]`, voir `game/maps/LEGENDE.md`).

#### Portes et intérieurs (M2-5, M2-6)
- On entre par la **porte** (E ou en marchant dessus). L'intérieur est **une carte à part**, au même format texte, avec un court **fondu au noir** ; on ressort par la porte, devant le seuil (Q12).
- L'intérieur de l'auberge : salle commune (comptoir, tables, bancs, cheminée allumée), cuisine, escalier vers les chambres (l'étage viendra plus tard).
- Les fenêtres, la cheminée et les lampes éclairent l'intérieur selon l'heure.
- Pourquoi pas sur place, toit enlevé : Antoine a choisi une carte à part (Q12). L'intérieur a la taille de la façade (une case dehors = une case dedans, `DA.md` § Échelle des bâtiments) : l'auberge a été agrandie à 11 × 6 cases pour tenir sa salle commune (M2-4b).

#### Les PNJ vivent (M2-7, M2-8) — M2-7 **en place** (voir le tableau « En place »), M2-8 à venir
- Chaque PNJ suit un **emploi du temps** : des lieux par tranche horaire (« 6 h : écurie ; 8 h : salle commune ; 22 h : chambre »), écrit dans un fichier texte par PNJ.
- Il s'y rend **à pied**, par un chemin calculé sur la grille (il contourne bâtiments, eau et objets), passe les portes, et fait une petite action sur place (balayer, puiser de l'eau, s'asseoir).
- S'il est hors de vue, il peut sauter directement à destination (le monde reste cohérent sans calculer chaque pas).
- Le héros bloque un PNJ ? Le PNJ attend, puis contourne.
- Habitants de départ *(proposés, Q14)* : l'aubergiste, une servante, un palefrenier à l'écurie, et deux ou trois habitants de Crest-Ogel (lavandière au lavoir, jardinier aux potagers, un vieux sur le banc).

### Inventaire et objets (C-6, prépare M3)

Ce qu'Antoine a demandé : « avoir un inventaire » (INBOX du 2026-12-05) ; un sac global au poids et des sacs spécialisés (Q20) ; la monnaie de l'Empire (Q21, `docs/monde/monnaie.md`). La fiche a été validée par la fusion de la PR M3-0 ; ce qui a changé depuis est marqué *(proposé le 2026-12-07)*. Questions : Q22 (graphies de la monnaie), Q23 (chiffres des sacs spécialisés).

#### Les objets
- Chaque objet a une fiche : **identifiant** (`pain_seigle`), **nom** (« Pain de seigle »), **catégorie**, **poids** (en kg, au dixième), **valeur de base** (en piastres, la plus petite pièce, Q21 ; affichée dans les plus grandes pièces possibles : « 1 liard 4 deniers »), **étiquettes** de type (`plante`, `poisson`, `potion`… : c'est ce que regardent les sacs spécialisés), **description** (une ou deux phrases, ce qu'on lit en l'examinant), **icône** 16 × 16 générée par `assetgen` (comme tous les assets).
- Catégories : *outils* (faucille, hache, pioche, canne à pêche, couteau), *armes*, *vêtements*, *nourriture*, *ingrédients* (plantes, parties d'animaux), *matières* (bois, pierre, minerai, cuir, laine), *objets* (clé, lettre, babiole), *quête* (ne se jette pas, ne se vend pas).
- Les fiches sont écrites en **texte** (`game/objets/*.txt`, un fichier par catégorie, un petit bloc par objet, format dans `game/objets/LISEZMOI.md`), comme les dialogues et les emplois du temps : lisibles en diff, et Antoine peut en ajouter sans toucher au code.
- **Préparé pour plus tard, pas codé en M3** : la **qualité** (de 1 à 100, fixée par la compétence de celui qui récolte ou fabrique, C-1, C-7) ; les **composants** et leur **concentration** pour les ingrédients (alchimie, C-7) ; la **fraîcheur** (une plante, un poisson se gâtent) ; l'**usure** des outils et des armes. Le format des fiches laisse la place à ces colonnes.

#### Ce qu'on porte : un sac au poids et des sacs spécialisés
- **Le sac principal** n'a pas de cases : on porte tant qu'on n'est pas **trop chargé**. Une charge de base (≈ 30 kg proposés), modifiée plus tard par la Constitution (C-1). Au-delà : on marche plus lentement ; au-delà d'une fois et demie : on ne peut plus rien ramasser.
- **Les sacs spécialisés** (Q20, réponse d'Antoine) : un sac à herbes, un sac à potions, un casier à poissons… qu'on **gagne** (trouvés, achetés, fabriqués, offerts) et qu'on **équipe selon ses besoins** du moment. Ils sont aussi au poids, mais ils **allègent** les objets de leur type : un botaniste porte bien plus de plantes qu'un voyageur. Le choix des sacs devient un petit choix de préparation avant une sortie.
- Chiffres confirmés par Antoine (Q23, « ça me va ») et appliqués en M3-2 :
  - on porte **deux** sacs spécialisés au départ (ceinture et bandoulière) ; d'autres emplacements plus tard (cheval, compétences) ;
  - chaque sac a une **contenance** en kg et un **type** (l'étiquette d'objet qu'il accepte) ; un sac ordinaire compte **la moitié** du poids de ce qu'il contient, un beau sac (cuir épais, travail d'artisan) **un tiers** ; le sac lui-même pèse son poids ;
  - un objet d'un autre type n'y entre pas ; un objet du bon type y va tout seul tant qu'il reste de la place, sinon dans le sac principal ;
  - plus tard, certains sacs gardent aussi leur contenu frais plus longtemps (le casier à poissons, avec la fraîcheur de C-7).
- Pourquoi pas une grille à la *Diablo* : trop contraignante (Antoine) ; pourquoi pas le poids seul : trop libre, tout finit dans un sac fourre-tout (Antoine). Le poids pousse aussi à revenir vendre ou déposer (le camp, sa maison, ses commerces : C-8, M10).
- Les objets pareils s'**empilent** (« Pain de seigle × 3 »). Deux objets de qualité ou de fraîcheur différentes ne s'empilent pas (en place depuis M4-3 pour les plantes cueillies : « Fleurs de muguet  bonne », « … belle, sèche », D-062) ; plus tard, de concentration différente non plus.
- Les **pièces** vont dans la bourse, à part : affichées en haut de l'écran d'inventaire, sans poids. Monnaie de l'Empire : piastre, denier, liard, ob, tournoi (`docs/monde/monnaie.md`).

#### Équipement (le minimum pour M3)
- Emplacements : **main** (arme ou outil tenu), **autre main** (bouclier, lanterne, torche), **tête**, **corps**, **pieds**. Le reste (ceinture, bagues, sac plus grand) viendra avec le combat et les métiers.
- Les outils de récolte servent **depuis le sac** (avoir une faucille suffit pour couper), sauf ceux qui ont une mécanique à eux, qu'on tient en main : la canne à pêche (pêche au flotteur ou au leurre).
- En M3, l'équipement ne change pas encore l'image du héros ; seuls la lanterne et l'outil en main seront dessinés (avec M4).

#### L'écran d'inventaire
- **Tab** (demande d'Antoine, INBOX du 2026-12-07) ou **I** l'ouvre et le ferme (Échap ferme aussi). Le temps s'arrête, comme pendant un dialogue.
- À gauche, la **liste** des objets, rangés par catégorie (onglets en haut, flèches ou clic) : icône, nom, quantité, poids. À droite, l'objet choisi : grande icône, description, poids, valeur, et ses **actions** : *Manger* (seul « Utiliser » de M3), *Équiper* / *Ôter*, *Jeter*. La description est toujours affichée à droite : pas d'action *Examiner* à part (D-046). Un onglet **Équipé** liste les emplacements et les sacs portés. En bas : poids porté / charge, et la bourse.
- Une liste plutôt qu'une grille d'icônes : avec des centaines d'ingrédients plus tard, on lit mieux des noms ; et la police pixel tient. Même habillage que la boîte de dialogue (`DA.md` § Interface).

#### Prendre, poser, donner — **en place** (M3-3, M3-4, voir le tableau « En place »)
- **Coffres** : les coffres de M2 deviennent de vrais contenants. Le texte de `[contenus]` devient une liste d'objets (`x,y : pain_seigle 2, chandelle 3`). Ouvrir un coffre ouvre une fenêtre à deux colonnes (coffre / sac) : *Prendre*, *Déposer*, *Tout prendre*.
- **Au sol** : un objet posé sur la carte se ramasse avec E (« Ramasser »). Un objet jeté reste par terre, là où on l'a jeté, et y est encore à la sauvegarde (M3-5).
- **Ce qui appartient à quelqu'un** : un coffre ou un objet peut avoir un propriétaire ; l'invite dit alors « Voler » (en rouge). En M3, ça ne fait que retenir un fait (`vole:…`) ; les conséquences arrivent avec la réputation (C-2).
- **Permission** (M3-8 ; Q28, option b, M3-10) : un propriétaire peut permettre au héros de prendre **un objet nommé, en un nombre dit**, dans son coffre (`~ permets carte x,y objet [N]` dans son dialogue). Tant qu'il reste un objet permis, l'invite n'est pas rouge ; dans la fenêtre, l'objet permis se « Prend », tout le reste se « Vole ». Chaque prise use la permission : un exemplaire de plus est un vol. Un coffre s'ouvre toujours, sauf s'il est fermé à clé (à venir : Idées, « Serrures et crochetage »).
- **Dialogues** : deux mots de plus pour les fichiers de `game/dialogues/` : la condition `[si a pain_seigle]` (ou `[si a 3 truite]`) et les actions `~ donne pain_seigle` (le PNJ donne au héros) et `~ prends 5 pieces` (le héros donne au PNJ). C'est ce dont les premières quêtes ont besoin.

#### Hors champ pour M3
- Acheter et vendre (C-3, M5) ; qualité, composants, fraîcheur, usure (C-7, M4) ; cheval et chariot comme contenants (plus tard) ; poids des pièces.

### Quêtes (C-5a, prépare M3-6) *(validée par la fusion de la PR #39 ; codée en M3-6, voir « En place »)*

**Réponses d'Antoine (2026-12-08)**, appliquées en M3-6 : Q26 — étapes **à la première personne**, « comme si le héros notait dans un journal intime » ; pas d'abandon, mais le journal **trié par lieu et importance** pour **masquer** ce qu'on ne veut pas voir pour l'instant (ligne `lieu : …` ajoutée à l'en-tête, onglet « Masquées »). Q27 — prévoir repère précis et **zone**, sans s'en servir systématiquement : « si la description est retrouvable dans la quête, le joueur pourra se retrouver sans repère ».

Ce qu'Antoine a demandé : « on reçoit des quêtes ; affichage, repère sur la mini-carte, description, étapes, réussite » (INBOX du 2026-12-05) ; et, pour plus tard, « plusieurs grandes histoires qu'on peut commencer à des endroits différents, des histoires secondaires et des petites, qui s'entrecroisent, avec des choix qui ont des conséquences » (VISION § 10). Cette fiche ne couvre que la partie M3 ; le reste de C-5 (histoires croisées, conséquences, réputation) viendra avant M7, mais le format lui laisse la place.

#### L'idée : une quête **regarde** le monde, elle ne le mène pas
- Tout ce qui arrive en jeu laisse déjà des **faits** (`a_parle_aubergiste`, `vole:palefrenier`, `ouvert:auberge:104,25`) et des objets dans le sac. Les dialogues en posent (`~ retiens`), en lisent (`[si …]`), donnent et prennent des objets (M3-4).
- Une quête est un **fichier texte qui observe** ces faits, le sac et l'endroit où l'on se tient. Elle ne fait rien parler, ne pose rien sur la carte : quand une condition devient vraie, elle **avance**. C'est le dialogue (ou le coffre, ou le lieu) qui raconte ; la quête tient le carnet.
- Conséquences : (1) on peut **commencer une quête de plusieurs façons** (plusieurs lignes `debut`, VISION § 10 : « commencer à des endroits différents ») ; (2) on peut **sauter une étape** si sa condition de fin est déjà vraie (on avait déjà la pomme : l'étape « trouver une pomme » passe d'elle-même) ; (3) la même quête marche quel que soit l'ordre où l'on fait les choses ; (4) les quêtes **posent à leur tour des faits** (`quete:pommes`, `quete:pommes:rapporter`, `quete:pommes:reussie`), que les dialogues lisent : « Merci pour mes pommes ! ».

#### Le fichier : `game/quetes/<identifiant>.txt`
Comme les dialogues et les objets : du texte, lisible en diff, qu'Antoine peut écrire sans toucher au code ; une faute de format fait échouer `tools/check.sh` avec le numéro de la ligne. Un fichier par quête (le nom du fichier est son identifiant).

```
titre : Les pommes du jardinier
genre : petite
resume : Le jardinier de l'Aberu a laissé tomber deux pommes dans la cour.
debut : [si jardinier_pommes]
debut : [si a 2 pomme] [si lieu auberge 90,28 4]

== chercher
texte : Ramasser les deux pommes tombées dans la cour.
repere : auberge 93,29
fin : [si a 2 pomme] -> rapporter

== rapporter
texte : Rapporter les pommes au jardinier.
repere : pnj jardinier
fin : [si pommes_rendues] -> reussie
fin : [si non a 2 pomme] -> chercher
```

| Ligne | Effet |
|---|---|
| `titre : …` | Le nom de la quête dans le journal et les notifications. |
| `genre : grande`, `secondaire`, `petite` | Range la quête dans le journal (VISION § 10). Une *grande* histoire est faite de plusieurs quêtes qui se suivent par leurs faits (`debut : [si quete:x:reussie]`). |
| `resume : …` | Une ou deux phrases sous le titre, dans le journal. |
| `debut : [si …]` | La quête commence quand toutes les conditions de la ligne tiennent. Plusieurs lignes `debut` : **n'importe laquelle** suffit (plusieurs portes d'entrée). Sans ligne `debut`, la quête ne commence que par un dialogue (`~ quete pommes`). |
| `== chercher` | Une étape. La première du fichier est celle où l'on commence. |
| `texte : …` | Ce que le journal dit de l'étape (et la notification « Étape suivante »). |
| `repere : auberge 93,29` | Le repère sur la mini-carte : une case d'une carte. `repere : pnj jardinier` : là où se trouve ce PNJ à ce moment (il bouge avec son emploi du temps). Sans ligne `repere`, pas de repère (une étape « à chercher » sans aide). |
| `fin : [si …] -> etape` | Quand les conditions tiennent, on passe à l'étape nommée. Plusieurs lignes `fin` : **des issues différentes** (la première vraie l'emporte), ou un retour en arrière (on a mangé une pomme en chemin : il faut en retrouver une). `-> reussie` et `-> ratee` terminent la quête. |
| `~ retiens fait`, `~ donne …` | Sous `== etape` : ce qui se passe en y **entrant** (rare ; les récompenses viennent d'ordinaire du dialogue de celui qui les donne). |

**Conditions** : exactement celles des dialogues (`[si fait]`, `[si non fait]`, `[si a 2 pomme]`, `[si a 1 denier]`), plus une nouvelle, **`[si lieu carte x,y r]`** : le héros est sur cette carte, à moins de `r` cases de la case. Le dialogue pourra s'en servir aussi.

**Faits posés par une quête** : `quete:<id>` (commencée), `quete:<id>:<etape>` (l'étape atteinte, gardés tous), `quete:<id>:reussie` ou `quete:<id>:ratee`. Dans un dialogue : `~ quete pommes` la commence (même sans `debut`), `[si quete:pommes:rapporter]` la lit.

**Quand c'est vérifié** : quatre fois par seconde de jeu et à chaque fin de conversation, de coffre, de passage de porte (pas de signal à brancher dans chaque système : la quête regarde, elle n'écoute pas). Le temps arrêté (écrans, dialogues) arrête aussi les quêtes.

#### Ce que voit le joueur
- **Notification** en haut à gauche, comme les échanges (M3-4) mais plus longue (5 s) : « Nouvelle quête — Les pommes du jardinier », « Étape suivante — Rapporter les pommes au jardinier », « Quête réussie » (en accent) ou « Quête ratée » (en sourdine).
- **Journal** à la touche **J** (même place en AZERTY et en QWERTY) : la grande planche des écrans (500 × 292, comme l'inventaire), temps arrêté. Onglets **En cours** / **Terminées** ; à gauche la liste (titre, genre en sourdine, losange devant la quête suivie) ; à droite le titre, le résumé, puis les étapes franchies en sourdine et l'étape en cours en clair. E **Suivre** (une seule quête suivie à la fois ; la dernière commencée est suivie d'office si aucune ne l'est).
- **Mini-carte** (M3-7, en place) : le repère de l'étape en cours de la quête suivie, en losange d'accent ; une pointe au bord du cadre s'il est hors de vue ; sur une autre carte, la **porte** par laquelle on s'en rapproche. La grande carte (M) le montre aussi, avec le texte de l'étape en pied.
- **Sauvegarde** : l'état de chaque quête (étape, commencée, terminée) et la quête suivie ; les faits suivent déjà.

#### Hors champ pour M3
- Les conséquences au-delà des faits (réputation C-2, prix C-3) ; les quêtes à **délai** (avant le jour 5), qui attendront le calendrier lunaire ; les quêtes données par un **panneau d'affichage** ; les récompenses chiffrées (pas d'expérience ni de niveaux : VISION § 7, ce sont les compétences qui progressent, C-1) ; abandonner une quête à la main (non, Q26 : on la masque).

Questions : Q26 (voix du journal, abandon), Q27 (repères précis ou zones).

### Les grands livres (C-9)

Fiche : `docs/mecaniques/grands-livres.md`, **validée** (2026-12-30, Q51) ; le livre de la flore est en place (M4-11a). Chaque élément du monde a une fiche de caractéristiques, découverte ligne par ligne et notée dans un livre : alchimie, flore et faune, faune aquatique, recettes ; barre de progression, recherche. L'herbier et le grimoire du carnet y déménagent.

## Idées

Reformulées depuis l'INBOX d'Antoine. Chacune deviendra une fiche « proposée » (tâches C-1 à C-8 de `ROADMAP.md`).

| Idée | Ce qu'Antoine a demandé | Date | Tâche |
|---|---|---|---|
| Interactions | Interagir avec les objets et les PNJ | 2026-12-05 | fiche proposée « Vie du coin de monde » (M2) |
| Inventaire | Avoir un inventaire ; un sac global au poids et des sacs spécialisés qui allègent les objets de leur type (Q20) | 2026-12-05, 2026-12-07 | C-6 (fiche ci-dessus, « Inventaire et objets »), puis M3 |
| Caractéristiques | Préparer un système de caractéristiques du personnage (elles pèsent sur le commerce) | 2026-12-05 | C-1 |
| Caractéristiques et jets | Caractéristiques « classiques » : **Constitution, Charisme, Perception, Intelligence, Dextérité** (peut-être d'autres). Elles vont de **−50 à +50** et ne servent qu'à **renforcer les compétences** : chaque compétence repose sur une caractéristique. Pour savoir si une action réussit, on lance un jet sur *compétence + caractéristique − difficulté*. Exemple d'Antoine : sauter un précipice, difficulté 2 (soit −20), compétence « athlète » (Force) à 50, caractéristique à +10 : 50 + 10 − 20 = 40, il faut faire moins de 40 pour réussir. Confirmé (Q19) : jet de 1 à 100, chaque point de difficulté vaut −10, réussite si le dé est sous le total ; la « Force » de l'exemple est la **Constitution** | 2026-12-07 (INBOX, Q19) | C-1 |
| Combat | Plusieurs styles selon l'arme : épée, hache, arc, magie (une description détaillée de la magie va arriver) ; au tour par tour (Q4) | 2026-12-05 | C-4 (attend la note sur la magie) |
| Commerce | Classique : le prix dépend de l'objet, de la réputation et des caractéristiques | 2026-12-05 | C-3 |
| Réputation | Différente selon le lieu et selon la classe sociale : artisans, commerçants, bandits, soldats, clergé, noblesse | 2026-12-05 | C-2 |
| Quêtes | On reçoit des quêtes ; affichage, repère sur la mini-carte, description, étapes, réussite | 2026-12-05 | C-5a (fiche ci-dessus, « Quêtes »), puis M3-6 ; le reste en C-5 |
| Artisanat | Pouvoir devenir artisan plutôt que combattant, avec des mécaniques à la *La Guilde 2* (métier, atelier, production, vente) | 2026-12-05 | C-7a, C-7b, puis M4 et M10 |
| Compétences | Nombreuses (forgeron, botanique, combat à une main, éloquence, vol, discrétion…) ; elles décident de ce qu'on peut faire et de la qualité de ce qu'on fait. Avec la réputation et les possessions, elles forment la progression | 2026-12-05 (VISION § 7) | C-1 |
| Origines | Au départ, un choix limité de passés qui donnent les premières compétences | 2026-12-05 (VISION § 8) | C-1 |
| Récolte et fabrication | Cueillir des fleurs, faire de l'alchimie et des potions ; forger une épée ; chasser et récolter pour fabriquer. À terme : artisan de renom appelé par les rois, ou chaîne d'établissements (mine, fonderie, forge) et routes commerciales | 2026-12-05 (VISION § 5) | C-7a, C-7b |
| Métiers : une mécanique propre à chacun | Chaque métier = une ou plusieurs compétences, avec une mécanique spécifique. **Botaniste** : toutes les plantes, où on les trouve (lieu, climat), la récolte, l'identification de leurs caractéristiques. **Pêcheur** : poissons selon le lieu, l'heure, le temps qu'il fait, l'appât. **Cuisinier** : recettes selon les aliments, plats qui donnent des bonus. **Alchimiste** : mécanique déjà pensée par Antoine, qu'il fournira, liée à la botanique. **Forgeron** : mécanique de forge inspirée de *Kingdom Come: Deliverance II*. **Chasseur** : traque, qualité des animaux. Aussi **mineur**, **tailleur**, **bijoutier** ; et en trouver d'autres | 2026-12-05 (INBOX) | C-7a, puis M4 ; l'alchimie attend le texte d'Antoine |
| Alchimie : composants et concentration | Il faut des **ingrédients** : plantes (venant du botaniste), parties d'animaux (venant du chasseur). Chaque ingrédient contient **un ou plusieurs composants** ; chaque composant a ses **propres effets selon sa concentration**. On peut **extraire** le composant qui nous intéresse, le **concentrer**, voire en **combiner** deux pour obtenir un autre composant. Exemples d'Antoine dans `notes/alchemie` (« grand livre des ingrédients », structuré dans `docs/monde/alchimie.md`, W-6) : chaque plante, champignon ou produit animal donne, par partie (fleur, feuille, fruit, racine, sève…), des composants nommés avec une quantité notée en Ȼ (ex. aubépine, fleur : Soladune Ȼ 1, Lumel Ȼ 0,25) | 2026-12-07 (INBOX, notes/alchemie) | C-7a : fiche alchimiste proposée (`docs/mecaniques/alchimiste.md`), puis M4 ; le Ȼ est une concentration (Q30) |
| Métiers et ressources | Commencer à rédiger les mécaniques de métier, avec les différents objets à récolter | 2026-12-05 (INBOX) | C-7a : fiche botaniste proposée (`docs/mecaniques/botanique.md`), les autres suivent ; puis M4 |
| Pêche : lancer, ferrer, fatiguer le poisson | Près de l'eau, canne équipée, deux pêches : **au flotteur** et **au leurre**. Toujours un **lancer chargé** (Espace maintenu : plus on charge, plus on va loin). Au flotteur : Espace quand le flotteur s'enfonce. Au leurre : on ramène par appuis sur Espace (plus ils sont rapprochés, plus on ramène vite) ; si le leurre touche le fond, il casse ; une résistance signale une touche. Puis **ferrer** (au moins 3 appuis rapides), et **ramener** par appuis sans casser la ligne, en orientant la canne à gauche ou à droite (flèches ou ZQSD) **à l'opposé du poisson** pour le fatiguer sans trop de tension. Les poissons diffèrent selon la technique, rivière ou lac, jour ou nuit, pluie ou soleil, la région ; Antoine me laisse proposer les espèces et leur rareté | 2026-12-05 (INBOX) | C-7a : fiche pêcheur proposée (`docs/mecaniques/peche.md`, dix espèces *proposées*), puis M4-6 |
| Grands livres | Des **grimoires que le joueur a** et qui se remplissent au fil des découvertes : **alchimie** (composants), **flore et faune** (ingrédients, où on les trouve, composants et concentrations), **faune aquatique** (poissons, taille, lieux) ; une fiche de caractéristiques pour **tout** élément du monde, chaque caractéristique découverte petit à petit ; consulter, **rechercher**, une **barre de progression** par livre ; prévoir d'autres livres. Par la suite, un **livre de recettes** que le joueur choisit de garder (Q49) | 2026-12-30 | C-9 (fiche ci-dessus, « Les grands livres »), puis M4-11 |
| Durée d'une préparation selon sa base | Le temps d'effet peut être **rallongé ou concentré** par des composants, par ce dans quoi on mélange la potion, ou par la base de la pâte | 2026-12-30 (réponse à Q47) | C-10, codée en M4-12a |
| Les effets de l'alchimie en gameplay | Les effets des composants restent tels quels pour l'instant, mais « cela reste très jeu de rôle, difficilement codable » : il faudra dire, pour chacun, ce qu'il fait vraiment dans le jeu | 2026-12-30 (INBOX) | C-11 |
| Le campement et le camp | **Le campement** : quand on s'arrête en route, on sort ses ustensiles d'alchimie, avec un feu, et on y fait tout ce que permet un établi. **Le camp** : à terme, un lieu à soi, sa « maison », qui ne change pas tout le temps, qu'on **agrandit et améliore** avec des objets ou des personnes, et qu'on peut **déplacer, à un certain coût** (références : *Red Dead Redemption 2*, *Baldur's Gate*, en plus modeste) ; on peut y avoir un set d'alchimie, si on l'a acheté | 2026-12-30 (INBOX) | C-8, puis M9 |
| Calendrier lunaire | « Ce sera plus un calendrier lunaire » : les mois suivent les lunes (noms des lunes et des jours à proposer) | 2026-12-05 (Q13) | M3 ou plus tard (l'horloge de M2-1 affiche « Jour N » en attendant) |
| Rencontres sur la route | Des bandits surgissent : on se bat, on paie, on les convainc, voire on les recrute ; les routes ont leurs dangers et leurs découvertes | 2026-12-05 (VISION § 5) | C-4, C-2 |
| Ascension sociale | Devenir chevalier et recevoir des missions de son seigneur, conseiller d'un duc en campagne, seigneur d'une région | 2026-12-05 (VISION § 5) | C-2, puis M12 |
| Le camp et les compagnons | Le hub du jeu est « le camp », qui prend l'importance que le joueur lui donne ; le joueur voyage surtout seul, ses compagnons restent au camp, chez lui ou dans ses commerces | 2026-12-05 (VISION § 8 et 9) | C-8 |
| Histoires | Plusieurs grandes histoires qu'on peut commencer à des endroits différents, des histoires secondaires et des petites ; elles se croisent ; les choix ont des conséquences. Sans doute l'élément principal | 2026-12-05 (VISION § 10) | C-5 |
| Souris | Commandes au clavier et à la souris (aujourd'hui : clavier seul) | 2026-12-05 (VISION § 14) | clic pour interagir et pour les choix de dialogue (M2-2, M2-3) ; déplacement à la souris plus tard |
| Serrures et crochetage | Les coffres sont accessibles, **sauf s'ils sont fermés à clé** ; un **mini-jeu de crochetage** viendra plus tard (avec la clé du propriétaire, on ouvre sans crocheter) | 2026-12-09 (réponse à Q28) | C-1 (compétence, Dextérité), avec C-2 (le vol a des conséquences) ; `ROADMAP.md` § Plus tard |
| Panoramas | Récompenser l'exploration par des points de vue « waouh » : grands paysages, ou petit coin au bord d'un ruisseau | 2026-12-05 | après M1 (rendu) ; à préciser : simple vue, ou découverte notée ? |
