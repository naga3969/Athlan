# Journal des séances

Version : 0.16.0 — 2026-12-05

Les entrées les plus récentes en haut. Format : voir CLAUDE.md § 8.

## 2026-12-05 — M1-8 Entrée de Crest-Ogel (séance planifiée)
- Fait : aucune séance en cours, aucune PR ouverte ni commentée, INBOX vide, pas de nouvelle note. Nouveau module `tools/assetgen/village.py` : lavoir couvert `l`, potager `j` (non bloquant), clôture de piquets `k` (raccordable). Entrée du village posée à l'est de `auberge.txt` : trois maisons (2 `W`, 1 `H`), chemins, lavoir et terre-plein, deux potagers clos, lampadaire, repères. 4 tests (71 au total) ; le test « l'écurie remplace la dépendance » de M1-5b ne refuse plus toute maison `H`, seulement près de l'auberge. D-025, § « Village » dans `DA.md`.
- Appris / piégeux : le shader trace des ornières sur toute tache de terre longue de 4 cases et large de 2 à 4 : un terre-plein doit être carré (5 × 5) ou plus large que 4 cases dans les deux sens. Les grands arbres (mélèze) débordent de 2 à 3 cases au-dessus de leur case : les écarter des terre-pleins et des potagers. `tools/capture.sh` prend `x,y` en **pixels**, pas en cases.
- Prochaine étape : M1-9 (ambiance vivante : fumée de cheminée, lucioles, herbe qui ondule, ombres de nuages).

## 2026-12-05 — M1-6 Props de l'auberge (séance planifiée)
- Fait : aucune séance en cours, aucune PR ouverte ni commentée, INBOX vide, pas de nouvelle note. Nouveau module `tools/assetgen/courtyard.py` : puits, abreuvoir, bottes de foin, banc, enseigne, charrette, muret de pierre sèche (raccordable case à case). Couleurs `straw_0` à `straw_3` et `sign_paint`. Posés dans la cour de l'auberge, devant l'écurie et la grange, et le long de la route au sud ; ligne de démonstration sur le bac à sable. 4 tests (67 au total). D-024, § « Props de la cour » dans `DA.md`.
- Appris / piégeux : une erreur d'analyse GDScript dans un fichier de test fait **tourner le lanceur sans fin** (pas d'échec, `check.sh` reste bloqué) : en cas de blocage, lancer les tests à la main avec `timeout` et lire la sortie. `filter()` rend un `Array` non typé : `var x := ....filter(...)` ne se compile pas, écrire `var x: Array = ...`. Sur le bac à sable, les emprises des bâtiments montent de 3 à 4 cases au-dessus de leur lettre : les props posés juste au-dessus sont refusés.
- Prochaine étape : M1-8 (entrée du village de Crest-Ogel, à l'est).

## 2026-12-05 — M1-5c Grange (séance planifiée)
- Fait : aucune séance en cours, aucune PR ouverte ni commentée, INBOX vide, pas de nouvelle note. Grange `barn` (lettre `F`, 6 × 4) dans `buildings.py` : nouvelles travées `C` (porte charretière, deux cases ou plus fusionnées en une porte de 35 px de haut) et `s` (bardage à claire-voie sur les madriers). Posée à droite de l'écurie sur `auberge.txt`, avec un chemin de terre vers la route, et sur `bac_a_sable.txt`. 4 tests (63 au total). D-023, règle « grange » dans `DA.md`.
- Appris / piégeux : les nombres du manifeste JSON reviennent en `float` dans Godot : `[6.0, 4.0] != [6, 4]` avec `check_eq`, comparer des `Vector2i`. `terrain_at` rend un identifiant (terre battue = 1), pas un nom. Pour une capture qui montre un bâtiment haut en entier, placer le héros (`--at`, en pixels) à 2 ou 3 cases sous sa façade, pas plus bas.
- Prochaine étape : M1-6 (props de l'auberge : puits, charrette, bottes de foin, muret, enseigne, abreuvoir).

## 2026-12-05 — M1-5b Maison tout en bois (séance planifiée)
- Fait : aucune séance en cours, aucune PR ouverte ni commentée. INBOX : menu de débogage sur B (fait, F1 et ² retirés). Construction `log` dans `buildings.py` : madriers de 5 px, angles assemblés à mi-bois (abouts et bois de bout), solin de pierre sèche, sablière du plancher, fenêtres et porte à bois apparents ; travées `D` (porte d'écurie à deux vantaux) et `h` (porte de fenil). Modèles `log_house` (`W`) et `stable` (`E`, 5 × 3) ; l'écurie remplace la maison provisoire sur la grande carte. Manifeste : `construction`. 4 tests (59 au total). D-022, règles « Maisons de madriers » dans `DA.md`.
- Appris / piégeux : compter les rangs de madriers depuis le bas du mur, sinon le joint du bas tombe au hasard sur le solin. Deux fenêtres côte à côte à l'étage se marchent dessus (volets de 3 px de chaque côté) : laisser une travée pleine entre elles. Un vantail ouvert vu par la tranche, collé au jambage, se lit comme un défaut : vantail ouvert vers l'intérieur, invisible.
- Prochaine étape : M1-5c (grange) ou M1-6 (props de l'auberge).

## 2026-12-05 — M1-5 Toitures (séance planifiée)
- Fait : aucune séance en cours, aucune PR ouverte ni commentée, INBOX vide. Toits refaits dans `buildings.py` : formes `front` et `gable`, matières `shingle` (bardeaux de mélèze lestés de pierres) et `sod` (toit végétalisé fleuri), peintes en coordonnées de pan. Auberge : bardeaux de face ; maison : toit végétalisé à pignon (planches, lucarne d'aération, croix de faîtage). Manifeste : `roof_kind`, `roof_material`, `roof_rect`. `Building.roof_hides()` et fondu du toit à 25 % quand le héros est derrière ou dans l'emprise. 3 tests (55 au total). D-021, règles « Toitures » dans `DA.md`.
- Appris / piégeux : le pignon doit être dans l'image du toit, sinon il cache encore le héros quand le toit s'efface. Un héros dans l'emprise (passe-muraille) est caché par les murs, pas par le toit : test du rectangle d'emprise à part. Sur un pan de pignon, les rangs de bardeaux sont verticaux à l'écran (ils suivent l'égout, qui fuit vers l'arrière). Des pierres de lestage de la couleur des bardeaux disparaissent : pierre claire et ombre portée en bas à droite.
- Prochaine étape : M1-5b (maison tout en bois, puis écurie et grange), qui réutilisera les deux formes de toit.

## 2026-12-05 — M1-4b Menu de débogage (séance planifiée)
- Fait : aucune séance en cours, aucune PR ouverte ni commentée, INBOX vide. Menu `scripts/debug_menu.gd` (F1 ou ²) : heure (curseur, boutons jour / crépuscule / nuit), vitesse du temps, passe-muraille, vitesse du héros, « Aller à » (départ, bâtiments, repères), collisions, position et images/s. `DayNight` passe à une heure continue interpolée entre repères, les 3 moments redonnent exactement les teintes d'avant. Section `[reperes]` dans les cartes (5 repères sur `auberge.txt`). Options de capture `--hour`, `--debug`, `--collisions`. 8 tests (52 au total). D-020.
- Appris / piégeux : quand un script ne compile pas (ici une inférence de type `:=` sur une expression `Variant`), les tests qui en dépendent s'affichent quand même « OK » : seul le filet de `check.sh` (recherche de `SCRIPT ERROR`) le voit. Les formes de collision ne se redessinent pas quand on change `debug_collisions_hint` en cours de jeu : appeler `queue_redraw()` sur chaque `CollisionShape2D`. À 640 × 360, les cases à cocher par défaut sont énormes : boutons à bascule à la place, police de 8.
- Prochaine étape : M1-5 (toitures).

## 2026-12-05 — M1-7 Grande carte de l'auberge (séance planifiée)
- Fait : aucune séance en cours, aucune PR ouverte. INBOX triée : Antoine demande d'agrandir la carte tout de suite pour voir le rendu (M1-7 avancée avant M1-5), des outils pour faciliter la suite, un menu de débogage (nouvelle tâche M1-4b, priorité haute) ; Q11 répondue (toit de face pour les bâtiments importants, pignon sinon ; pierre réservée aux bâtiments riches) → `DA.md`, M1-5 et nouvelle M1-5b (maison tout en bois). Carte `game/maps/auberge.txt` (100 × 50) devenue la carte par défaut : plateau et falaises, torrent et lac sans exutoire, auberge, cour, dépendance, route ouest-est, chemin du lac, forêt au sud, est laissé libre pour Crest-Ogel. `main.gd` : options `--map` et `--overview` ; outil `tools/carte.sh`. 4 tests (44 au total). D-019.
- Appris / piégeux : un cours d'eau qui traverse la carte la coupe en deux tant qu'il n'y a ni pont ni gué : d'où le lac sans exutoire. La vue d'ensemble assemble des vues de 640 × 360 : la nuit, une lumière hors de la vue courante n'est pas dessinée (halo coupé aux raccords, sans effet en jeu). Les arbres sont hauts : un arbre dont la case est hors d'une zone réservée peut quand même la recouvrir à l'écran (compter ≈ 4 cases au-dessus du pied).
- Prochaine étape : M1-4b (menu de débogage), puis M1-5 (toitures).

## 2026-12-05 — M1-4 Bâtiment modulaire pierre et bois (séance planifiée)
- Fait : aucune séance en cours, aucune PR ouverte ni commentée, INBOX vide. Nouveau module `tools/assetgen/buildings.py` : un bâtiment = emprise en cases + travées par étage (`w`, `f`, `d`), assemblé à partir de morceaux (maçonnerie de moellons, chaînes d'angle, pan de bois, enduit, fenêtres à volets et jardinière, porte, seuil, bande de gravier), murs et toit (provisoire) en deux images. Auberge `A` (7 × 4) et maison `H` (4 × 3) sur la carte de test. `scripts/building.gd` (collision sur l'emprise, fenêtres éclairées dans le groupe `lamps`), contrôle de l'emprise dans `MapData`. 19 couleurs ajoutées à la palette (0.7.0). 7 tests (40 au total). Règles « Bâtiments » dans `DA.md`, D-018, question Q11 (orientation des toits).
- Appris / piégeux : une vitre peinte sombre ne s'allume pas avec une lumière douce (lumière × couleur sombre = sombre) : il faut une lueur serrée et forte (énergie 3, rayon 16 px) en plus de la lumière qui déborde sur le sol. Un calque « non éclairé » n'échappe pas au `CanvasModulate` de la nuit. Le rez-de-chaussée doit faire plus que la taille d'un personnage (porte de 31 px pour 32) : à 34 px de haut, le héros dépassait du linteau. `--at` de la capture peut placer le héros dans une collision : le viser devant la façade.
- Prochaine étape : M1-5 (toitures : bardeaux et toit végétalisé, toit qui s'efface quand le héros passe derrière).

## 2026-12-05 — M1-3 Relief de montagne (séance planifiée)
- Fait : INBOX vide, aucune PR ouverte ni commentée. Falaises : lettre `%` dans la carte, collision fusionnée par ligne (`cliff_body.gd`, qui réutilise `WaterBody.add_rows`), dessin par colonne dans `ground.gdshader` (face de roche, dessus de plateau, arête, touffes qui débordent, ressauts, flancs, ombre et cailloux au pied) ; textures `cliff_face.png` (128 × 64, raccordable de gauche à droite) et `cliff_top.png` dans `terrain.py` ; gros rocher moussu `G` dans `props.py` ; 7 couleurs de roche dans la palette (0.6.0). La carte de test gagne 6 lignes au nord : plateau, gorge du ruisseau, éperon à l'ouest. Une falaise trop basse (< 4 cases) est signalée au chargement. 7 tests (33 au total). Règles « Relief » dans `DA.md`, D-017.
- Appris / piégeux : `relief()` de `core.py` est **positif quand la pente descend vers le haut-gauche** : pour éclairer un volume par le haut-gauche, il faut l'inverser (`-relief(hgt)`), sinon le rocher s'éclaire par en dessous. Une face raccordable seulement en largeur demande une normal map raccordable seulement en largeur (`normal_map(..., wrap="x")`). Peindre la face sur le sol (et non dans un sprite) évite tout problème de tri en profondeur au pied de la falaise.
- Prochaine étape : M1-4 (bâtiment modulaire pierre et bois : façade de l'auberge).

## 2026-12-05 — M1-2b Sols plus réalistes (séance planifiée)
- Fait : INBOX vide ; Q9 répondue par Antoine dans QUESTIONS.md (son libre de droits, pas prioritaire) → D-016. Sols refaits dans `tools/assetgen/terrain.py` : herbe en touffes, calque de fleurs alpines `grass_detail.png` (96 × 96), pavés de ≈ 6 px usés, terre avec cailloux ombrés et paille. Ornières et bande d'herbe centrale tracées par `ground.gdshader` dans le sens du chemin (D-015). 7 couleurs ajoutées à la palette (0.5.0). 4 tests (26 au total).
- Appris / piégeux : un Voronoï raccordable n'exige pas une taille de cellule entière : `cs = 128 / 22` avec une période de 22 cellules se répète parfaitement. Une ornière ne peut pas vivre dans une texture raccordable (elle ignore le sens du chemin) : on la déduit de la forme du chemin sur la carte, dans le shader. Pour le normal map d'un sillon : paroi haute tournée vers le sud, donc y négatif en convention OpenGL.
- Prochaine étape : M1-3 (relief de montagne : falaises et gros rochers en bord de carte).

## 2026-12-05 — M1-2a Arbres à l'échelle et plus réalistes (séance planifiée)
- Fait : INBOX triée (VISION relue : idées reportées dans MECANIQUES, tâches C-1, C-5, C-7, nouvelle C-8 ; Q7 et Q8 répondues ; questions Q9 son et musique, Q10 cases vides de VISION). M1-2 découpée en M1-2a (arbres) et M1-2b (sols). Arbres refaits dans `tools/assetgen/trees.py` : feuillu, épicéa, mélèze (nouveau, `M`), buisson ; feuillage en touffes sur des volumes, rampes de 6 tons dans la palette, branches visibles, ombre portée projetée. Carte de test réarrangée. 3 tests (22 au total).
- Appris / piégeux : une ombre portée faite en écrasant la silhouette donne une bande plate et géométrique ; mieux vaut projeter chaque volume en ellipse et les unir. Prévoir de la place sous le pivot dans la toile, sinon l'ombre est coupée net. Le balancement « sway » déplace les sommets du sprite : inutilisable pour un arbre (le tronc se tordrait).
- Prochaine étape : M1-2b (sols : pavés, terre, herbe en touffes et fleurs alpines).

## 2026-12-05 — M1-1b Personnages plus grands (séance planifiée)
- Fait : INBOX triée (réponses d'Antoine à Q2 à Q6 : liberté de rôle et exploration au centre, héros plus grand, combat au tour par tour, Kingdom Two Crowns et effet « waouh », l'Aberu et Crest-Ogel). Tâche M1-1b insérée avant M1-2 (l'échelle des arbres dépend de celle des personnages) et réalisée : héros et aubergiste en 16 × 32, construits par membres, marche en 4 temps, ombre portée ; collisions et lanterne recalées ; 3 tests (19 au total). Règles « Personnages » et « Intentions » dans `DA.md`. Questions Q7 (graphies) et Q8 (pilier 3 de VISION).
- Appris / piégeux : miroir gauche → droite à faire sur les pièces avant le modelé, sinon la lumière passe à droite. Pour tester la taille d'un sprite, ne compter que les pixels opaques (l'ombre portée est semi-transparente). Les tonneaux et caisses restent à l'échelle de l'ancien héros mais passent bien ; les arbres, eux, devront grandir en M1-2.
- Prochaine étape : M1-2 (passe de réalisme : arbres d'abord, à l'échelle des nouveaux personnages).

## 2026-12-05 — M1-1 Eau (séance planifiée)
- Fait : terrain eau (`~` dormante, `>` `<` `^` `v` courante) dessiné et animé par le shader du sol : courant par flow map, ridules, reflets en tirets, hauts-fonds et berge mouillée. Collision de l'eau fusionnée par ligne (`water_body.gd`). Nouveaux décors : roseaux (balancés au vent, traversables) et galets. Ruisseau et mare sur la carte de test. 6 tests de plus (16 au total). Règles « Eau » proposées dans `DA.md`. `check.sh` échoue maintenant sur une erreur de shader.
- Appris / piégeux : une erreur de compilation de shader n'empêche pas les tests de passer (le moteur sans écran la signale mais continue) → d'où le contrôle ajouté dans `check.sh`. `return` est interdit dans `fragment()` d'un shader canvas_item : passer par des fonctions. Pour vérifier qu'une animation tourne, comparer deux captures prises à des `--frames` différents (l'eau change, l'herbe non).
- Prochaine étape : M1-2 (passe de réalisme sur les sols et la végétation), idéalement après la réponse d'Antoine à Q3 (taille du héros) et Q5 (quel Kingdom).

## 2026-12-05 — M1-0 Découpage de M1 et tri de l'INBOX (séance planifiée)
- Fait : M0-6 constaté (CI verte, version web déployée sur https://naga3969.github.io/Athlan/). INBOX triée (9 entrées). M1 redécoupé en 10 tâches avec critères de fin, d'après les retours d'Antoine (carte agrandie, village à l'est, plus de réalisme, cadre de Geberg). Pistes de documentation C (mécaniques) et W (monde) créées. Idées de mécaniques reformulées dans MECANIQUES.md, fiche Geberg dans docs/monde/regions.md, paragraphe « Le monde » dans VISION.md à la demande d'Antoine. Questions Q5 (quel Kingdom) et Q6 (noms du village et de l'auberge).
- Appris / piégeux : l'API `repos/.../pages` est refusée par le proxy de la séance ; l'adresse de la version web se lit dans les statuts de déploiement (`repos/.../deployments/<id>/statuses`). `notes/Empire` mélange plusieurs graphies (Sempitique / sepitique, Tyrole / tyrl, Molen / molan, Barabanthe / barabante) : à poser en questions pendant W-1 et W-2.
- Prochaine étape : M1-1 (eau : ruisseau et mare animés).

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
