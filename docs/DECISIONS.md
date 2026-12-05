# Journal des décisions

Version : 0.12.0 — 2026-12-05

Une décision par entrée : ce qui a été décidé, pourquoi, et ce qui la remettrait en cause. Les plus récentes en haut.

## D-021 — Toitures : deux formes, deux matières, toit effacé par rectangle (2026-12-05)
Le toit reste une image à part (D-018), dessinée sous deux **formes** suivant Q11 : `front` (toit de face, faîtage parallèle à la façade, pour les bâtiments importants) et `gable` (pignon sur la rue : deux pans vus de dessus et le pignon en planches devant), et deux **matières** : `shingle` (bardeaux de mélèze grisés, lestés de pierres sur des perches, à la savoyarde) et `sod` (toit végétalisé fleuri, retenu par des rondins). Chaque pan reçoit des coordonnées propres (le long de l'égout, vers le faîtage) : une matière se peint de la même façon sur les deux formes, ce qui servira à l'écurie et à la grange (M1-5b). Attribution : l'auberge en bardeaux de face, la maison en toit végétalisé à pignon ; c'est un choix de variété, à revoir si Antoine préfère l'inverse (une ligne dans le catalogue). Le **pignon fait partie du toit** (image du toit), pas des murs : sinon il cacherait encore le héros quand le toit s'efface.
Effacement : le manifeste donne le rectangle opaque du toit (`roof_rect`) ; le toit passe à 25 % d'opacité (fondu de 0,2 s) quand la silhouette du héros touche ce rectangle en étant derrière la façade, ou quand ses pieds sont dans l'emprise (passe-muraille). Plus simple et plus prévisible qu'une zone de détection physique ; seul le héros est suivi (les PNJ derrière un toit restent cachés). À revoir si l'on veut voir l'intérieur des bâtiments (il faudra alors effacer aussi les murs).

## D-020 — Menu de débogage et heure continue (2026-12-05)
Le menu de débogage (`scripts/debug_menu.gd`, M1-4b) s'ouvre par **F1** ou par la touche sous Échap (**²** en AZERTY, au cas où un navigateur garderait F1 pour lui) ; il est présent dans le jeu comme dans la version web, comme Antoine l'a demandé. Ses commandes ne prennent pas le focus clavier, pour que flèches et ZQSD restent au héros. Pour qu'un curseur d'heure ait un sens, l'heure du jour devient **continue** (`DayNight.set_hour`, 0 à 24 h) : les trois moments historiques sont des heures repères (jour 12 h, crépuscule 19 h 30, nuit 0 h) qui redonnent exactement les teintes d'avant, et entre deux repères les teintes sont interpolées ; l'aube (6 h 30) reprend provisoirement les teintes du crépuscule (une teinte d'aube propre serait un ajout de DA, à proposer). Le temps reste **arrêté par défaut** : un cycle qui tourne tout seul en jeu serait une nouvelle mécanique, à proposer. Points de téléportation : départ, devant chaque bâtiment, et une section facultative `[reperes]` de la carte (« Nom : x,y »), contrôlée au chargement. Option de capture `--hour=` pour photographier une heure précise. À revoir si le menu doit disparaître des versions publiées (une case à cocher d'export suffirait).

## D-019 — Grande carte de l'auberge et vue d'ensemble des cartes (2026-12-05)
`game/maps/auberge.txt` (100 × 50 cases, 2,5 écrans de large) devient la carte par défaut ; `bac_a_sable.txt` reste la carte de test des éléments isolés. Le ruisseau ne traverse pas la carte : il descend d'une gorge et finit dans un **lac sans exutoire visible**, pour que la carte reste d'un seul tenant tant qu'il n'y a ni pont ni gué. La première version a été tracée par un petit script (arbres semés avec un espacement minimal, forêt plus dense vers le sud), puis la carte est le texte lui-même : on la retouche à la main, le script n'est pas gardé. L'est de la route (≈ 15 colonnes) est laissé libre pour l'entrée de Crest-Ogel (M1-8). Pour relire une carte d'un coup d'œil, `tools/carte.sh` assemble des vues successives en une image à l'échelle 1 (option `--overview` de la capture, avec `--map` pour choisir la carte). Limite connue : la nuit, une lumière dont le point est hors de la vue en cours n'est pas dessinée, d'où de légères coupures de halo aux raccords des vues (sans effet en jeu). À revoir si les cartes dépassent ~200 × 200 cases (D-003).

## D-017 — Falaises dessinées par le shader du sol, par colonne (2026-12-05)
Une falaise est une lettre de terrain (`%`) : chaque case de `%` est du haut plateau, infranchissable (rectangles de collision fusionnés par ligne, comme l'eau). Le shader du sol la dessine colonne par colonne : la **face de roche** (texture raccordable de gauche à droite, 128 × 64, alignée sur le pied) occupe le bas de chaque colonne de `%` sur ≈ 46 px, le **dessus du plateau** (herbe et dalles) le reste. Le pied est relevé de 0 à 3 px et la hauteur de face varie de ± 6 px par un bruit, pour casser la ligne droite ; un pied en escalier d'une colonne à l'autre donne un ressaut de la paroi (arête claire, ombre à côté). Pourquoi pas des tuiles de falaise (autotile) : il en faudrait des dizaines (coins, bouts, ressauts), alors qu'ici une seule face et un seul dessus suffisent, et une falaise se trace d'un coup dans la carte en texte (D-003, D-004). La face étant peinte sur le sol, le héros qui s'approche passe naturellement devant la paroi, sans tri en profondeur. Limites : les flancs est et ouest sont stylisés (bande claire ou sombre de 3 à 4 px), une falaise doit faire au moins 4 cases de haut (vérifié au chargement de la carte), et on ne peut pas passer derrière une falaise ni monter dessus. À revoir si l'on veut plusieurs niveaux de hauteur praticables (escaliers, sentiers en lacets) ou une cascade dans la gorge.

## D-016 — Son et musique libres de droits (2026-12-05)
Réponse d'Antoine à Q9 : pas la priorité pour l'instant, mais le son et la musique viendront de bibliothèques libres de droits (ambiances naturelles et bruitages CC0, musique libre créditée). Chaque fichier sera noté avec sa licence dans ce journal au moment de son ajout. Le jalon « Son » reste dans « Plus tard ».

## D-015 — Ornières et fleurs tracées par le shader du sol (2026-12-05)
Une texture raccordable ne connaît pas le sens du chemin : des ornières peintes dedans iraient de travers sur un chemin vertical. Le shader du sol les trace donc lui-même : il reconnaît un chemin de terre à sa forme sur la carte (long dans un sens, 2 à 4 cases de large dans l'autre) et y creuse deux sillons espacés d'environ 14 px, avec une bande d'herbe au milieu ; rien aux croisements ni sur les petites taches de terre. Les fleurs sont un calque à part (`grass_detail.png`, 96 × 96) posé sur l'herbe par grandes plages : comme 96 ne divise pas 128, herbe et fleurs ne se répètent ensemble que tous les 384 px, ce qui cache le carrelage. Aucune nouvelle lettre de carte. À revoir si l'on veut des chemins en diagonale ou des ornières sur les pavés (il faudra alors un calque de chemins dans le fichier de carte).

## D-014 — Arbres en touffes sur des volumes, module à part (2026-12-05)
Les arbres et buissons quittent `props.py` pour `tools/assetgen/trees.py`. Le feuillage est rendu comme un empilement de petites ellipses (« touffes ») posées sur des volumes simples (sphères pour un feuillu, étages pour un conifère), éclairées par la normale du volume puis colorées par une rampe de la palette. C'est ce qui donne des grappes de feuilles lisibles, à la manière des jeux de référence, là où le bruit de valeur donnait une boule uniforme. Les clés du manifeste `oak`, `pine` et `bush` sont gardées pour ne pas toucher aux cartes ; `P` désigne désormais un épicéa et `M` un mélèze. Les anciennes couleurs `leaf_a`, `leaf_b`, `pine_a`, `pine_b` sont retirées de la palette (plus utilisées). À revoir si le rendu des touffes devient trop lent (un arbre se génère en moins d'une seconde aujourd'hui).

## D-018 — Bâtiments assemblés par travées dans le générateur (2026-12-05)
Un bâtiment est décrit en une ligne (`tools/assetgen/buildings.py`) : emprise en cases et suite de travées par étage (`w` mur, `f` fenêtre, `d` porte). Le générateur assemble les morceaux (maçonnerie, chaînes d'angle, pan de bois, fenêtres, porte, seuil) en **une image de murs** et **une image de toit** séparée ; le jeu en fait un seul nœud (`scripts/building.gd`) avec une collision sur toute l'emprise. Plutôt qu'un assemblage de tuiles dans Godot : un seul sprite trie correctement en profondeur avec le héros, et un nouveau bâtiment se crée sans toucher au jeu. Le toit à part servira à l'effacer quand le héros passe derrière (M1-5). Limite : on ne voit que la façade sud (pas de pignon ni de mur de côté) ; un bâtiment en angle ou tourné demandera une autre vue des modules.
La carte réserve les cases de l'emprise (`MapData.is_occupied`) et refuse un bâtiment hors carte, sur l'eau, sur une falaise, chevauchant un autre bâtiment ou un objet.
Fenêtres éclairées : deux lumières par fenêtre du rez-de-chaussée (lueur serrée sur la vitre, débord large sur le sol), une à l'étage, dans le groupe `lamps`. Une vitre « allumée » par un calque non éclairé n'est pas possible simplement : le `CanvasModulate` de la nuit l'assombrirait aussi.

## D-013 — Personnages construits par membres, en 16 × 32 (2026-12-05)
Après la réponse d'Antoine à Q3, les personnages passent de 12 × 22 à 16 × 32 px (case de 24 × 36). Plutôt que des grilles de lettres dessinées à la main (ingérables à cette taille et pour 4 temps de marche), le générateur pose des pièces (capsules, ellipses, trapèzes) aux points d'une pose, puis les modèle comme les décors. La vue de droite est le miroir des pièces de la vue de gauche, fait avant le modelé pour que la lumière reste en haut à gauche. Le nombre d'images de marche est lu dans le manifeste (`frames`). À revoir si on veut des personnages retouchés à la main : on pourrait alors partir des PNG générés.

## D-013 — L'eau dessinée par le shader du sol (2026-12-05)
L'eau est un terrain comme les autres (`~` dormante, `>` `<` `^` `v` courante dans le sens indiqué), dessinée et animée par le shader du sol : même bord déformé que les autres terrains, sans tuiles de berge à dessiner. Le courant passe par une petite « flow map » (1 pixel = 1 case, filtrée pour tourner en douceur dans les coudes). L'eau bloque le héros par des rectangles de collision fusionnés par ligne (`scripts/water_body.gd`). Limite connue : le bord dessiné ondule de quelques pixels autour du bord de collision. À revoir si on veut des reflets d'objets (il faudrait un second rendu) ou des ponts (le pont devra retirer la collision de ses cases).
`tools/check.sh` échoue désormais sur une erreur de shader ou de script dans la sortie des tests : une erreur de shader ne faisait échouer aucun test, je l'ai constaté pendant cette tâche.

## D-012 — `notes/Empire` découpé dans `docs/monde/`, pas dans `notes/` (2026-12-05)
Antoine propose que je retravaille ou découpe son document sur l'Empire. Je laisse `notes/Empire` intact (source du canon, § 4 de CLAUDE.md) et je le découpe en fiches dans `docs/monde/` (tâches W-1 à W-5), chaque fiche renvoyant au paragraphe d'origine. Même lisibilité pour moi, sans risque de perdre ou de déformer son texte.

## D-011 — Découpage de M1 et pistes de documentation parallèles (2026-12-05)
M1 devient « L'auberge et l'entrée du village » : carte agrandie, début du village à l'est, passe de réalisme, cadre de Geberg (retours d'Antoine). Ordre : matières (eau, sols, végétation, relief) → bâtiments → cartes → vie → passe de DA, pour que les cartes assemblent des assets déjà au niveau. Les mécaniques (piste C) et la bible du monde (piste W) sont des tâches de documentation indépendantes : elles occupent les séances quand 2 PR attendent déjà une relecture. Le paragraphe sur le monde dicté par Antoine est recopié dans `VISION.md` à sa demande explicite (la fusion de la PR vaut validation).

## D-010 — Verrou entre séances simultanées (2026-12-05)
Rien n'empêche deux séances de tourner en même temps (une planifiée, une lancée à la main). Pour éviter qu'elles fassent la même tâche : chaque séance pousse sa branche dès le début, et une séance qui trouve une branche `claude/*` récente (< 2 h) sans PR s'arrête. Verrou simple, sans serveur.

## D-009 — Notes d'Antoine et bible du monde (2026-12-05)
Les textes longs d'Antoine sur l'univers vont dans `notes/` (un fichier par sujet, jamais modifiés par Claude). Claude les structure dans `docs/monde/`. Ce qu'Antoine écrit fait foi ; ce que Claude ajoute est marqué « proposé » tant qu'il n'est pas validé. `VISION.md` reste une page courte.

## D-008 — Version dans l'en-tête de chaque fichier (2026-12-04)
Chaque fichier (docs, scripts, générateur) porte une ligne `version x.y.z`, incrémentée quand il change. Les noms de fichiers ne sont pas versionnés : c'est Git qui garde l'historique, et un nom stable évite de casser les références.

## D-007 — Tests maison sans dépendance (2026-12-04)
`game/tests/run_tests.gd` lance les méthodes `test_*` des scripts `test_*.gd` (base `TestCase`), en mode sans écran. Pas de GdUnit pour l'instant : zéro dépendance à installer en séance ou en CI. À revoir si les tests deviennent nombreux.

## D-006 — Rendu Compatibilité, 640 × 360 (2026-12-04)
Le moteur de rendu « Compatibility » (OpenGL) est le seul exportable vers le web et il gère les lumières 2D avec normal maps. Résolution interne 640 × 360, agrandie en entier.

## D-005 — Lumières 2D réelles + normal maps (2026-12-04)
Chaque asset a une normal map calculée depuis le champ de hauteur qui sert déjà à le peindre. Le soleil (lumière directionnelle) et les lanternes (lumières ponctuelles) révèlent le relief. L'ambiance de chaque moment est une teinte globale (`CanvasModulate`).

## D-004 — Sol par shader et carte d'identifiants (2026-12-04)
Le sol est un seul rectangle : une texture raccordable par terrain et une petite image où 1 pixel = 1 case. Le shader déforme les frontières avec du bruit. Évite les dizaines de tuiles de transition d'un autotile classique. À revoir si on veut des transitions dessinées à la main.

## D-003 — Cartes en texte (2026-12-04)
Les cartes sont des fichiers texte (`game/maps/*.txt`) : un caractère = une case, un calque terrain et un calque objets. Lisibles et modifiables en diff par Claude comme par un humain. À revoir quand les cartes dépasseront ~100 × 100 cases ou demanderont plusieurs niveaux de hauteur (passage possible à Tiled).

## D-002 — Assets générés par code, PNG versionnés (2026-12-04)
Les assets viennent de `tools/assetgen` (Python, déterministe). Les PNG sont committés : on peut les voir dans les PR et les retoucher à la main si besoin. `tools/assetgen/verify.py` vérifie pixel à pixel que dépôt et générateur concordent.

## D-001 — Godot 4.7 et GDScript (2026-12-04)
Godot 4.7.2, scripts en GDScript plutôt qu'en C# : l'export web (version jouable dans le navigateur) n'est pas disponible pour les projets C# sous Godot 4, et GDScript ne demande aucune installation .NET dans les séances de travail.
