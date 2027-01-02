# Légende des cartes — version 0.27.0

Cartes : `auberge.txt` (carte par défaut, chargée au lancement : l'auberge de l'Aberu et ses abords, M1-7, l'entrée du village de Crest-Ogel à l'est, M1-8, et le grand lac à l'ouest avec la cabane du pêcheur, M2-3b) `auberge_salle.txt` (intérieur de l'auberge, M2-5 et M2-6 : salle commune meublée et cuisine de l'aile en L) et `bac_a_sable.txt` (carte de test des éléments isolés). Pour en voir une en entier : `tools/carte.sh <image.png> res://maps/<carte>.txt [phase]`.

Une carte est un fichier texte avec deux calques de même taille. Un caractère = une case de 16 × 16 px.
Les lignes qui commencent par `#` sont des commentaires.

## [terrain]

| Car. | Terrain | Texture |
|---|---|---|
| `.` | herbe | `assets/terrains/grass.png` |
| `:` | terre battue | `assets/terrains/dirt.png` |
| `#` | pavés | `assets/terrains/cobble.png` |
| `~` | eau dormante (mare) | `assets/terrains/water.png`, animée par le shader du sol |
| `>` `<` `^` `v` | eau courante, le caractère donne le sens du courant (est, ouest, nord, sud) | idem |
| `=` | ponton (M2-3b) | de l'eau dessous, mais on y marche ; le jeu y pose une planche à plat |
| `%` | falaise (haut plateau rocheux) | `assets/terrains/cliff_face.png` et `cliff_top.png`, assemblées par le shader du sol |

Un chemin de terre (`:`) long dans un sens et large de 2 à 4 cases dans l'autre reçoit des **ornières** dans son sens, tracées par le shader ; pas d'ornières aux croisements ni sur les petites taches. L'herbe (`.`) reçoit des fleurs par plages, sans rien à écrire dans la carte.

**Falaises** (`%`) : chaque colonne de `%` est un morceau de plateau vu en trois-quarts. Le shader dessine la **face de roche** (≈ 46 px, soit 3 cases) en bas de la colonne, le **dessus du plateau** (herbe et dalles) au-dessus, une ombre et des cailloux au pied, un flanc clair à gauche et sombre à droite quand le plateau s'arrête. Une colonne de `%` doit faire **au moins 4 cases** de haut, sauf si elle touche le haut de la carte (elle continue alors au-delà). Un pied en escalier d'une colonne à l'autre fait un ressaut de la paroi. On ne traverse pas une falaise ; des arbres peuvent être posés sur le plateau (calque objets).

**Ponton** (`=`) : se pose dans l'eau, en colonne de deux cases de large qui part de la terre ferme vers le nord (les planches sont posées en travers, d'est en ouest). Les bords libres reçoivent un longeron et des pieux, le bout (rien au nord) une traverse.

L'eau ne se traverse pas à pied (sauf sur un ponton). Ses bords sont déformés comme les autres terrains ; le shader ajoute des hauts-fonds clairs côté eau et une berge mouillée côté terre. Le héros ne peut pas démarrer dans l'eau.

## [objets]

| Car. | Objet | Remarque |
|---|---|---|
| `.` | rien | |
| `@` | départ du héros | un seul par carte |
| `N` | aubergiste (PNJ) | ignoré sur les cartes où passe son emploi du temps (`game/pnj/`, M2-7) : c'est lui qui le place |
| `B` | tonneau | |
| `C` | caisse | |
| `T` | feuillu (chêne) | environ 3 personnages de haut ; laisser 3 à 4 cases libres autour |
| `P` | épicéa | environ 4 personnages de haut |
| `M` | mélèze | plus clair et plus aéré que l'épicéa |
| `R` | rocher | |
| `G` | gros rocher moussu | ≈ 2,5 cases de large ; éboulis au pied d'une falaise ; on bute dessus |
| `b` | buisson | |
| `L` | lampadaire | s'allume au crépuscule |
| `i` | roseaux | à poser sur la terre au bord de l'eau ; on passe à travers ; bougent au vent |
| `o` | galets | à plat sur la berge ; on passe dessus |
| `p` | puits | margelle ronde, treuil et petit toit ; ≈ 2 cases de large |
| `a` | abreuvoir | bassin de pierre de 2 cases, alimenté par un tuyau de bois |
| `f` | bottes de foin | trois bottes empilées |
| `n` | banc | 2 cases de large ; à poser contre un mur, pas devant une porte |
| `e` | enseigne de l'auberge | poteau sur la case, panneau qui déborde à droite |
| `c` | charrette | dételée, brancards au sol à gauche ; ≈ 2 cases de large |
| `m` | muret de pierre sèche | une case de muret ; des `m` côte à côte (d'ouest en est) forment un mur continu |
| `l` | lavoir couvert | bassin de pierre sous un auvent, ≈ 4 cases de large ; laisser de la place devant (on y vient laver) |
| `j` | potager | planche de 3 × 2 cases, rangs de choux, poireaux et salades ; on marche dedans |
| `s` | séchoir à filets | 2 cases de large ; perches aux deux bouts |
| `y` | séchoir à herbes (M4-3) | ≈ 2 cases de large ; E y suspend les plantes fraîches du sac, sèches au bout d'une nuit |
| `q` | barque amarrée | à poser sur l'eau, à droite d'un ponton (l'amarre part vers la gauche) ; ≈ 3 cases de large |
| `x` | coffre de chêne | ≈ 1 case ; s'ouvre (E) sur la fenêtre du coffre ; contenu dans la section `[contenus]` (sinon vide), propriétaire dans `[proprietaires]` |
| `g` | forge du maréchal-ferrant (M2-4d) | forge ouverte sous un toit de bardeaux, ≈ 5 cases de large ; foyer et hotte à gauche (le foyer rougeoie au crépuscule et la nuit, la hotte fume), enclume, soufflet, baquet ; on bute sur toute sa largeur ; s'examine (E) ; ≈ 5 cases de haut avec le toit : rien derrière dans les mêmes colonnes |
| `u` | auvent sur poteaux (M2-4c) | 3 cases de large, à poser sur la case juste devant une façade (devant une porte, un banc) ; on passe dessous |
| `k` | clôture de piquets | une case ; des `k` côte à côte (d'ouest en est) forment une clôture continue |
| `A` | auberge (l'Aberu) | bâtiment de 11 × 6 cases (M2-4b) ; porte sur la 6e case (au milieu) ; ≈ 9 cases de haut avec le toit |
| `D` | aile de l'auberge (madriers) | bâtiment de 6 × 4 cases : dortoir des rouliers (porte sur la 2e case) et remise à charrettes (porte charretière sur les 5e et 6e cases) ; à sa gauche, la façade en retrait d'une case sur celle de l'auberge (M2-4c) |
| `J` | cuisine de l'auberge (M2-4c) | aile de 4 × 4 cases vue par son pignon, pierre et colombages, grande cheminée ; à poser **devant** la façade de l'auberge, contre elle (son fond touche la façade) : elle forme un L qui avance vers la route |
| `H` | maison de pierre et colombages | bâtiment de 4 × 3 cases (maison de notable) |
| `W` | maison de bois (madriers) | bâtiment de 4 × 3 cases (maison modeste) |
| `E` | écurie (madriers) | bâtiment de 3 × 5 cases, vu par son pignon (M2-4c) : porte d'écurie au milieu, trois stalles en profondeur |
| `F` | grange à fenil (madriers) | bâtiment de 6 × 4 cases ; porte charretière sur les 3e et 4e cases, laisser un chemin de terre devant |
| `Q` | chalet de plain-pied (madriers) | bâtiment de 3 × 3 cases, bas, toit végétalisé ; porte sur la 2e case |
| `K` | maison haute (pierre et colombages) | bâtiment de 3 × 3 cases, étroit, pignon très pentu ; porte sur la 2e case ; ≈ 9 cases de haut avec le toit |
| `V` | maison à appentis (madriers) | bâtiment de 6 × 3 cases : maison de 4 cases et appentis bûcher de 2 cases à droite ; porte sur la 3e case |
| `Y` | cabane du pêcheur (madriers) | bâtiment de 5 × 3 cases : logis de plain-pied de 3 cases et appentis de 2 cases à droite ; porte sur la 2e case |
| `U` | longère basse à appentis (madriers) | bâtiment de 6 × 3 cases : appentis de 2 cases à gauche, logis de plain-pied de 4 cases ; porte sur la 6e case |

Un objet est posé au milieu du bas de sa case : c'est son point de contact au sol, qui règle le tri en profondeur.

**Bâtiments** (`A`, `D`, `H`, `W`, `E`, `F`, `Q`, `K`, `V`, `U`, `Y`) : la lettre marque la **case d'ancrage**, au milieu du bas de la façade (pour une largeur paire, la case juste à gauche du milieu). Le bâtiment occupe toutes les cases de son emprise (largeur × profondeur, vers le haut et de part et d'autre de la lettre) : laisser ces cases vides (`.`) dans le calque objets. La carte est refusée si l'emprise sort de la carte, touche l'eau ou une falaise, chevauche un autre bâtiment ou contient un objet ou le départ du héros. La façade (≈ 2 à 4 cases de haut) et le toit dépassent au-dessus de l'emprise : prévoir de la place derrière, et ne pas poser d'objet ni de bâtiment dans les ≈ 6 à 9 cases qui sont derrière, dans les mêmes colonnes (ils seraient cachés). La porte n'est pas toujours sur la case d'ancrage (voir la colonne « Remarque »). Pour ajouter un modèle de bâtiment : une ligne `building(...)` dans `tools/assetgen/buildings.py` (travées de chaque étage), puis sa lettre dans `game/scripts/map_data.gd` et ici.

## [reperes] (facultatif)

Une ligne par point d'intérêt, `Nom : x,y` (colonne, ligne de la case, à partir de 0). Ces repères s'ajoutent au départ et à l'entrée de chaque bâtiment dans la liste « Aller à » du menu de débogage (B), et leurs noms s'écrivent sur la grande carte (M, M3-7) : ce sont des noms que le joueur lit. La carte est refusée si un repère est mal écrit, hors de la carte ou sur une case infranchissable (eau, falaise, bâtiment).

## [contenus] (facultatif)

Une ligne par coffre, `x,y : objet n, objet n` (case du coffre, à partir de 0) : ce que contient le coffre au début de la partie (M3-3). Les objets sont désignés par leur identifiant (`game/objets/*.txt`) ; sans nombre, un seul. Exemple : `104,25 : corde, cuir 2, chandelle`. Sans ligne, le coffre est vide. La carte est refusée si une ligne est mal écrite, ne désigne pas une case de coffre ou nomme un objet inconnu.

## [au_sol] (facultatif, M3-3)

Une ligne par case, `x,y : objet n, objet n` : des objets posés par terre au début de la partie (une pomme tombée, un outil oublié). La case doit être franchissable. On les ramasse avec E.

## [proprietaires] (facultatif, M3-3)

Une ligne par case, `x,y : qui` : le coffre ou les objets au sol de cette case appartiennent à quelqu'un (un mot libre, le rôle du PNJ : `palefrenier`). L'invite passe alors en rouge et dit « Voler » ; chaque prise est retenue (faits `vole:<qui>` et `vole:<carte>:x,y`). La carte est refusée si la case n'a ni coffre ni objet au sol. Un propriétaire peut ensuite **permettre** au héros de se servir dans son coffre, par un dialogue (`~ permets carte x,y`, M3-8) : on y prend alors sans voler.

Les coffres et les objets au sol d'une carte ne sont lus qu'à sa **première visite** dans la partie : ensuite, c'est ce que le joueur en a fait qui compte (D-047).

## [plantes] (facultatif, M4-1)

Une ligne par plante qu'on cueille, `x,y : espèce` (identifiant d'une fiche de `game/plantes/`, voir son `LISEZMOI.md`). La case doit être franchissable, sans objet du calque `[objets]`, sans autre plante, et pas celle du départ. La plante est dessinée sur pied, puis cueillie (tiges coupées) jusqu'à ce que tout ait repoussé ; on passe à travers (sauf l'aubépine, un petit arbre : on bute sur son tronc, M4-4). E Cueillir. Une plante rare (`rare` dans sa fiche) n'a pas d'invite tant qu'on ne l'a pas repérée. La carte est refusée si une ligne est mal écrite, nomme une espèce inconnue ou tombe sur une case prise. Ce qui a été cueilli, et quand, est gardé par la partie (et la sauvegarde), pas par la carte.

## [sauterelles] (facultatif, M4-6b)

Une ligne par endroit, `x,y` : une sauterelle y saute le jour ; E l'attrape (un appât pour la truite), une autre revient le lendemain. La case doit être franchissable, sans objet ni plante ; la choisir dans l'herbe dégagée, pas derrière un arbre.

## [portes] (facultatif, M2-5)

Une ligne par porte, `x,y : carte x,y` : la case de la porte, la carte où elle mène (nom du fichier sans « .txt ») et la case de la **porte d'arrivée** dans cette carte. On arrive sur le **seuil** de la porte d'arrivée (sa case voisine libre : d'abord au sud, puis au nord, à l'ouest, à l'est), tourné à l'opposé de la porte. Chaque porte doit avoir sa porte retour dans l'autre carte (un test le vérifie).

- **Dehors**, une porte est la case de porte d'un bâtiment : sur le rang du bas de son emprise (la façade), dans la colonne de sa travée `d` (porte) ou `D` (porte d'écurie) ; pour l'auberge `A`, c'est la case de la lettre.
- **Dedans**, une porte est une case de mur (`X`) percée dans le mur de devant, au-dessus d'une case de plancher (son seuil).

On franchit une porte avec E (invite « Entrer » ou « Sortir ») ou en marchant dedans depuis son seuil. La carte est refusée si une ligne est mal écrite, si la case n'est ni une porte de bâtiment ni un mur, ou si elle n'a pas de seuil libre.

## Intérieurs (M2-5)

Une carte qui contient du plancher est un **intérieur** (une carte à part, Q12) : pas de shader du sol, pas d'ombres de nuages ni de lucioles ; ce qui est au-delà des murs et autour de la carte est un vide sombre, et une pièce plus petite que l'écran est centrée.

| Car. | Terrain | Remarque |
|---|---|---|
| `_` | plancher | `assets/interior/floor.png` |
| `X` | mur | infranchissable ; les deux cases de `X` juste au-dessus du plancher forment le **mur du fond** vu de face (`assets/interior/wall.png`) ; une porte du mur de devant montre un seuil de pierre ; le reste est du vide, bordé d'un chaperon d'enduit (le dessus du mur, 4 px) contre le plancher (M2-6) |
| `F` | fenêtre (M2-6) | un mur percé d'une fenêtre, infranchissable comme `X`. Au mur du fond (sur l'une de ses deux cases), on voit les carreaux ; au mur de devant, un liseré de verre sur le chaperon. Le jour entre par là : une vraie lumière, forte à midi, dorée au crépuscule, éteinte la nuit |

Mobilier (M2-6), dans le calque `[objets]` : un meuble de 3 cases est centré sur sa case, un meuble de 2 cases occupe sa case et celle de droite. Les meubles **adossés** (cheminées, vaisselier, escalier) se posent sur le premier rang du plancher : leur image monte devant le mur du fond.

| Car. | Meuble | Remarque |
|---|---|---|
| `h` | cheminée de la salle | adossée, 3 cases ; feu allumé jour et nuit, qui vacille ; s'examine (E) |
| `w` | grande cheminée de la cuisine | adossée, 3 cases ; chaudron sur la crémaillère, four à pain ; feu jour et nuit ; s'examine (E) |
| `r` | comptoir | 3 cases ; tonneau à robinet, chopes, pichet ; s'examine (E) |
| `t` | table sur tréteaux | 2 cases ; écuelles, chope, chandelle |
| `v` | table de travail (cuisine) | 2 cases ; planche, couteau, pain, oignons |
| `z` | banc de la salle | 2 cases, calé sur les tables : un `z` au-dessus et un au-dessous d'un `t`, mêmes colonnes |
| `d` | vaisselier | adossé, 2 cases ; s'examine (E) |
| `S` | escalier vers l'étage | adossé, 2 cases ; s'examine (E) (l'étage viendra plus tard) |
| `O` | table d'alchimiste (M4-5d) | 2 cases ; alambic sur son réchaud (braises allumées jour et nuit), mortier, fioles ; E Travailler ouvre la fenêtre de la table (gestes de la trousse, plus réduire, distiller, analyser). Toutes les minuscules étant prises, c'est une majuscule |

Dans un intérieur, on peut aussi poser les tonneaux `B` et les caisses `C` de dehors. Deux pièces d'une même carte communiquent par un **passage** : une colonne de `_` percée dans le mur du fond de la pièce du bas (ses jambages sont dessinés).

Une pièce : un rang de `X` en haut, puis un second (le mur du fond fait deux cases de haut), le plancher entouré de `X` à gauche, à droite et en bas, et la porte dans le rang du bas. La pièce a la taille du bâtiment dehors (une case dehors = une case dedans, `docs/DA.md` § Échelle des bâtiments).

Pour ajouter un terrain ou un objet : le générer dans `tools/assetgen`, puis ajouter son caractère dans `game/scripts/map_data.gd` et ici.
