# Direction artistique

Version : 0.42.0 — 2027-01-02

Règles appliquées par `tools/assetgen` et le jeu. La charte chiffrée (couleurs, paramètres) est dans `tools/assetgen/palette.json` : **un asset ne peut pas utiliser une couleur absente de la palette**.

## Format

- Rendu interne **640 × 360**, agrandi en nombres entiers (×2 en 1280 × 720), filtrage au plus proche.
- **Une case = 16 × 16 px.** Personnages : **16 × 32 px** dans une case de 24 × 36, pieds au pivot (12, 34) (réponse d'Antoine à Q3).
- Vue de dessus « trois-quarts » : on voit le dessus des objets et un peu leur face avant.

## Intentions (Antoine, réponse à Q5)

- Référence de réalisme : **Kingdom Two Crowns**. Ce qui paraissait naïf : **les arbres**.
- L'exploration est au cœur du jeu : la DA doit la **récompenser par des effets « waouh »** dans certaines zones (peut-être des panoramas), qu'il s'agisse de grands paysages ou d'un petit coin au bord d'un ruisseau.
- La DA doit permettre des **paysages et des ambiances variés** : la lumière en est l'outil principal.
- Cadre de départ : Geberg, région montagneuse aux nombreux lacs, façon Alpes.

## Lumière

- **Une seule direction de lumière peinte : du haut-gauche.** Toutes les ombres portées tombent en bas à droite.
- **Ombres froides, lumières chaudes** : l'ombre tire vers le violet-bleu (`shadow_tint`), la lumière vers le jaune pâle (`light_tint`). On ne fonce jamais en ajoutant du noir.
- Éclairage peint en **paliers tramés** (trame de Bayer 4 × 4), 3 à 5 paliers par matière.
- Chaque asset a une **normal map** : les lumières du jeu (soleil, lanternes) révèlent le relief en temps réel.
- **Comment la lumière est faite** (question d'Antoine, INBOX du 2026-12-05 : « de vraies lumières, ou trois dessins différents ? ») : un seul dessin par objet, et de **vraies lumières calculées en temps réel** par Godot (D-005) : une **teinte d'ambiance** pour tout l'écran (`CanvasModulate`), un **soleil** directionnel venu du haut-gauche, et des **lumières ponctuelles** (fenêtres, lampadaires, lanterne du héros) qui s'allument au crépuscule ; les normal maps leur font accrocher le relief. Les heures sont continues : les captures « jour / crépuscule / nuit / aube » ne sont que quatre instants d'un même cycle. Ce qui reste peint : les ombres portées (au sol, sous les toits) et la vitre chaude d'une fenêtre éclairée ; les lumières ne projettent pas d'ombre.
- Contour sombre **uniquement côté ombre** (bas et droite) pour les volumes organiques ; pas de contour noir uniforme.

## Couleurs et matières

- Palette **terreuse et désaturée** : verts olive, bruns, gris chauds. Couleurs vives réservées aux points d'intérêt (lanternes, fleurs, enseignes, braises du feu : `ember_*`, D-039).
- Les pierres sont **irrégulières** (cellules de Voronoï), jamais en grille.
- Les frontières entre sols sont **déformées** (shader du sol), jamais droites.
- Des **imperfections partout** : mousse, taches, usure, objets pas parfaitement alignés.

## Eau *(proposé en M1-1, à valider par la fusion de la PR)*

- Eau de montagne **claire et froide** : bleu-vert sombre au milieu (`water_deep`), vert d'eau sur les hauts-fonds (`water_shallow`), jamais de bleu vif.
- Les bords suivent la même déformation que les autres sols. **Deux paliers** de chaque côté : hauts-fonds clairs côté eau, **berge mouillée** sombre côté terre (`bank_wet`).
- **Reflets en tirets horizontaux** de 3 × 1 px (`water_glint`), rares sur l'eau dormante (une poignée par écran de lac, pas un semis), plus nombreux et emportés par le courant sur l'eau courante.
- L'eau bouge toujours un peu, même dormante ; le mouvement se fait par pixels entiers (pas de glissement flou).
- Les bords de l'eau s'habillent de **roseaux** (qui bougent au vent, par pixels entiers) et de **galets**.

## Personnages *(M1-1b, à valider par la fusion de la PR)*

- Construits **membre par membre** (tête, tronc, bras, jambes, bottes) : une pose de marche se décrit par quelques points, un nouveau PNJ par ses matières (couleurs) et deux choix de silhouette (coiffure ou capuche, cape ou tablier).
- Proportions d'adulte : tête d'environ 8 px sur 32, épaules d'environ 12 px.
- **Modelé** par la même lumière que les décors : chaque matière bombée s'éclaire en haut à gauche ; 4 paliers tramés ; une pièce cachée derrière une autre s'assombrit à leur contact.
- **Contour sombre en bas et à droite seulement** ; ombre portée ovale sous les pieds, décalée vers le bas-droite.
- Le membre le plus éloigné (jambe ou bras du fond) est plus sombre.
- Marche en **4 temps** (appui, passage, appui opposé, passage), 10 images par seconde ; le corps monte d'1 px au passage.
- Visage lisible : yeux d'1 px, nez d'1 px de profil ; un détail distinctif par PNJ (moustache de l'aubergiste, capuche du héros).
- *(proposé en M2-8, à valider par la fusion de la PR)* **Habitants de Geberg** : laines teintes sourdes (bleu-vert des potiers, garance, ocre, mousse, ardoise), lin écru pour les coiffes et les tabliers, cuir pour le forgeron. Chaque habitant se reconnaît de loin par **sa tête** (coiffe, fichu, bonnet, chapeau de paille, crâne dégarni et barbe blanche, barbe noire) et **sa silhouette** (robe longue, blouse courte, épaules larges, bâton). Les choix possibles sont listés en tête de `tools/assetgen/characters.py` ; un nouveau PNJ se fait en les combinant.

## Arbres et végétation *(proposé en M1-2a, à valider par la fusion de la PR)*

- **Échelle** : un arbre fait **3 à 4 personnages de haut** (feuillu ≈ 100 px, épicéa ≈ 120 px, mélèze ≈ 110 px) ; on ne bute que sur le tronc.
- Essences de Geberg : **épicéa** sombre et bleuté, **mélèze** plus clair et plus aéré (tronc visible entre les étages), **feuillus** dans les fonds de vallée.
- Le feuillage est fait de **touffes** de 4 à 7 px, jamais d'un bruit plat. Chaque touffe prend la lumière de son volume (masses rondes du feuillu, étages tombants des conifères) et a son propre petit modelé (bord haut-gauche clair).
- Couleurs en **rampes de 6 tons** dans la palette (`leaf_*`, `spruce_*`, `larch_*`, `bark_*`) : du sombre froid au clair jaune, avec tramage.
- Un **noyau sombre** sous le feuillage : les trous laissent voir l'ombre intérieure et des **branches**. Les étages d'un conifère recouvrent le haut de l'étage du dessous.
- **Ombre portée** en forme de la couronne, projetée vers la droite, posée au pied de l'arbre, bords tramés.
- Les arbres ne se balancent pas (le balancement par sommets déformerait aussi le tronc) ; l'animation du feuillage viendra avec l'ambiance vivante (M1-9).

### Plantes à cueillir *(proposé en M4-1, à valider par la fusion de la PR)*

- Une plante qu'on cueille a **son dessin au sol** (Q24), distinct des fleurs semées par le shader de l'herbe : une touffe d'environ **une case** (22 × 24 px), sauf la belladone, haute de 1,5 à 2 m (≈ 2 cases et demie). On passe à travers ; les tiges se balancent un peu au vent.
- Ce qu'on peut cueillir **se voit** : clochettes blanches du muguet, chapeaux bleus de la forelle, fleurs bleu-noir de la bruyère, clochettes pourpres et baies noires de la belladone, capitules jaune-orangé de l'arnica, trompettes bleues de la gentiane, bouquets jaunes du millepertuis, chapeau brun-noir du pied de veuf. La couleur de la fleur est la **tache vive** (la palette réserve les couleurs vives aux points d'intérêt).
- **Cueillie** : même toile, tiges coupées net (un pixel clair `plant_stem_cut` au bout), quelques feuilles basses ; le pied seul pour un champignon. Elle garde ce dessin jusqu'à ce que **tout** ait repoussé.
- Lumière du haut à gauche sur chaque feuille, fleur ou baie ; contour d'ombre léger (25 %), pour ne pas noyer les fleurs d'un pixel. Couleurs `plant_*`, `mushroom_*`, `item_root*` ajoutées à la palette (0.15.0).
- **Aubépine** *(proposé en M4-4)* : un petit **arbre** (60 × 66 px, un peu plus de deux personnages), dessiné comme les feuillus (`trees.py` : tronc tordu, couronne en touffes trouées) ; **en fleur**, des bouquets blancs de 2 × 2 px (`plant_white`, ombrés de `plant_white_shade`) surtout du côté éclairé, et quelques premiers fruits rouges (`plant_haw`) plus bas, dans l'ombre ; **cueillie**, le feuillage seul. On bute sur son tronc. Couleurs `plant_white_shade`, `plant_haw`, `plant_haw_light` ajoutées (palette 0.16.0). Relu en jeu : les fleurs blanches la signalent de loin, de jour comme de nuit, au pied de la falaise grise : c'est voulu, la trouver est une récompense ; c'est l'invite, pas le dessin, qui attend qu'on la repère.
- **Airelle** *(proposé en M4-5c)* : arbrisseau bas et touffu (une case), petites feuilles ovales vert sombre et luisantes, grappes de baies rouges (`plant_haw`, comme les cenelles) ; cueillie, les feuilles seules. Icône : quatre baies rondes sous deux feuilles.
- Relu en jeu : les fleurs se lisent dans le pré ; le muguet se perd un peu dans le sous-bois chargé de la forêt (c'est presque voulu : on le cherche) ; à revoir à la passe de DA de M4.
- **Séchoir à herbes** (M4-3) *(proposé)* : deux montants de mélèze et deux perches (30 × 34 px, ≈ 2 cases de large, un peu moins haut que le héros) ; vide, des bouts de ficelle attendent ; **chargé**, trois bouquets par perche, tête en bas, liés de ficelle de paille, qui s'évasent vers des fleurs jaunes, bleues, blanches, de bruyère ou du feuillage, un peu passés (mêlés de 15 % de `straw_2`).
- **Dans le sac**, le palier et la fraîcheur d'une plante s'écrivent en sourdine après son nom (« bonne », « belle, sèche », « ordinaire, flétrie ») ; s'il n'y a pas la place, le palier seul.

## Sols *(proposé en M1-2b, à valider par la fusion de la PR)*

- **Herbe** : grandes plages de tons (plus sèche, plus drue) sous des centaines de **touffes** en éventail (3 à 6 brins), pied sombre, pointe claire sur une touffe sur deux ; les brins penchés vers la gauche prennent plus la lumière.
- **Fleurs alpines** (`flower_*`) en **bouquets** d'une même espèce, par plages : prairie fleurie ici, herbe nue là. Un pixel par fleur (deux pour la gentiane, une petite étoile pour les blanches), tige sombre dessous, ombre d'un pixel en bas à droite. Ce sont les seules couleurs vives du sol. Deux étoiles blanches ne se touchent jamais : collées, elles font un trait clair qui se lit comme une brindille ou un os ; et le blanc des fleurs reste un blanc cassé, pour ne pas toucher au blanc pur sous le soleil.
- **Pavés** : petits (≈ 6 px), arrondis et usés, poli clair d'un pixel au sommet de certains, contour sombre en bas à droite ; joints de terre et de mousse ; quelques pavés manquants laissent un creux de terre.
- **Terre battue** : plages tassées plus claires, creux plus sombres, cailloux de 1 à 3 px avec leur ombre, brins de paille.
- **Ornières** (`dirt_rut`, `dirt_ridge`) dans le sens du chemin : deux sillons d'environ 14 px d'écart, paroi haute (ou gauche) à l'ombre, paroi basse (ou droite) au soleil, interrompus par endroits ; une bande d'herbe clairsemée entre les roues.

## Relief *(proposé en M1-3, à valider par la fusion de la PR)*

- On est **au pied des montagnes** : des falaises calcaires ferment la carte au nord, un plateau herbeux au-dessus, avec ses arbres.
- **Face de roche** d'environ **3 cases (≈ 46 px, un peu moins de 1,5 personnage)**, jamais d'une hauteur parfaitement constante : **hautes colonnes** séparées par des diaclases interrompues, **strates** presque horizontales qui font de petites corniches (dessus au soleil, dessous dans l'ombre), coulures sombres, **lichen** pâle (`lichen`) et touffes d'herbe sur les corniches, **éboulis** au pied.
- Rampe de **6 tons** de roche (`cliff_0` à `cliff_5`), gris chauds ; le haut de la face est plus éclairé que le pied.
- **Arête** claire au bord du plateau, touffes d'herbe qui débordent sur le haut de la face ; **ombre et cailloux au pied** ; flanc gauche clair, flanc droit sombre et ombre portée à sa droite (lumière du haut-gauche).
- Le pied de falaise n'est **jamais droit** : relevé de quelques pixels par endroits, en escalier d'une colonne à l'autre (ressauts).
- **Gros rochers** moussus (`G`) tombés au pied : masses soudées à facettes, chapeau de mousse, même rampe que la falaise.

## Bâtiments *(proposé en M1-4, à valider par la fusion de la PR)*

- Style de Geberg : **la pierre en bas, le bois en haut**. Rez-de-chaussée en **moellons irréguliers** hourdés à la chaux (`mortar_lime`), pied humide et moussu, **chaînes d'angle** en grosses pierres taillées ; étage en **colombages** de mélèze bruni (rampe `timber_0` à `timber_4`) sur un **enduit à la chaux** ocre clair (`plaster_a`, `plaster_b`), sali sous les bois.
- Une façade se compose **par travées d'une case** (16 px) : au rez-de-chaussée mur plein, fenêtre ou porte ; à l'étage pan de bois (croix de Saint-André ou décharge) ou fenêtre. Poteau à chaque travée, sablières en haut et en bas.
- **Échelle** : rez-de-chaussée de 38 px, étage de 30 px ; **porte à hauteur d'homme** (31 px pour des personnages de 32).
- **Fenêtres** à petits carreaux (meneau en croix), dans une embrasure sombre ; le jour, vitre sombre avec un **reflet de ciel** en biais (`glass_sky`). Au rez-de-chaussée, appui de pierre et linteau de bois ; à l'étage, **volets ouverts** et **jardinière de géraniums** (`geranium`, couleur vive de point d'intérêt).
- **Fenêtres éclairées** à la tombée du jour : vitre chaude (`window_dim`, `window_lit`) qui brille, lumière qui déborde sur le mur et le sol devant le rez-de-chaussée. Pas toutes : une maison vivante a des pièces sombres.
- **Porte** de planches verticales sur deux traverses, pentures de fer et anneau, jambages de pierre, **seuil** qui avance sur le sol.
- Le débord du toit jette une **ombre** sur le haut de l'étage ; le bâtiment jette une **ombre portée** au sol, à sa droite ; une **bande de terre et de gravier** au pied du mur (l'herbe n'y pousse pas).
- Le toit est une image à part, qui **s'efface** (25 % d'opacité) quand le héros passe derrière ou dedans.
- **Orientation des toits** (Antoine, Q11) : les **bâtiments importants** (auberge, maison de notable) montrent leur **toit de face** (faîtage parallèle à la façade) ; les autres montrent leur **pignon**.
- **Toitures** *(proposé en M1-5, à valider par la fusion de la PR)* :
  - **bardeaux de mélèze** grisés par le temps : rangs de 4 px, bardeaux de 4 à 5 px de large, about clair et dessous du rang dans l'ombre, rares bardeaux neufs plus bruns, lichen, mousse près de l'égout ; **lestés de pierres rondes** posées sur deux perches en travers du toit ;
  - **toit végétalisé** : herbe drue en touffes, plus sèche vers le faîtage, fleurs alpines par plages (mêmes couleurs que les prés), brins qui dépassent de la silhouette, rondins de rive à l'égout ;
  - **pignon** (toit à pignon sur la rue) : planches verticales sombres sous les rives, ombre du débord en haut, lucarne d'aération à lames, **croix de faîtage** (les deux planches de rive qui se croisent au sommet) ;
  - pan au soleil (gauche) plus clair que le pan à l'ombre (droite), le faîtage marque la limite ; cheminée de pierre avec dalle de couverture et ombre portée sur le toit.
- **La pierre est un signe de richesse** (Antoine, Q11) : soubassement de pierre pour les bâtiments assez riches seulement ; les maisons modestes, granges et écuries sont **tout en bois** (madriers ou planches, du sol au toit).
- **Maisons de madriers** *(proposé en M1-5b, à valider par la fusion de la PR)* :
  - **madriers** de mélèze bruni (même rampe `timber` que les colombages) de 5 px (4 px de face, 1 px de joint) ; arête haute au soleil, dessous dans l'ombre, fil du bois, fentes de séchage ; joints calfeutrés de mousse, presque noirs ; sur les murs de plus de 3 cases, des aboutages décalés d'un rang à l'autre ;
  - **angles assemblés à mi-bois** : un rang sur deux, le madrier de façade dépasse de 3 px ; l'autre rang montre l'**about** du madrier de côté (bois de bout clair, cernes, fente) : c'est ce qui fait lire « maison de bois » de loin ;
  - **solin de pierre sèche** de 7 px sous les madriers (grosses pierres plates, sans mortier, moussues) ;
  - deux étages séparés par la **sablière du plancher**, en saillie ; fenêtres à appui et linteau de bois au rez-de-chaussée, volets et géraniums à l'étage ; porte à poteaux de bois ;
  - **écurie** : porte à deux vantaux superposés (celui du haut ouvert sur la pénombre et le foin du râtelier), **porte de fenil** à l'étage avec sa poutre de levage et du foin qui dépasse ; aucune fenêtre éclairée la nuit.
  - **grange** *(proposé en M1-5c)* : plus grande (6 × 4 cases), **porte charretière** de deux cases de large et de 35 px de haut (une charrette de foin y passe) sous un linteau massif, vantail droit entrouvert sur la pénombre ; étage de fenil en **planches à claire-voie** (jours sombres où l'on devine le foin) et deux portes de fenil ; toit de bardeaux à pignon ; un **chemin de terre** mène à la porte ; aucune fenêtre éclairée la nuit.

## Échelle des bâtiments *(proposé en M2-4b, à valider par la fusion de la PR)*

- **Une case dehors = une case dedans.** Le sol d'un intérieur (M2-5) a la taille de l'emprise du bâtiment (largeur × profondeur en cases) ; le mur du fond se dessine en plus, sur deux rangs, au-dessus (non praticable), et les murs de côté sont fins, pris sur le bord. Un étage a la même emprise que le rez-de-chaussée.
- Repères, à l'échelle des personnages (2 cases de haut, porte de 31 px) : **une pièce se meuble à partir de 4 × 3 cases** (un lit, un coffre, une table et de quoi passer) ; une **salle commune** demande **7 × 6 cases** (comptoir, cheminée, quatre tables, deux cases de passage) ; une cuisine 4 × 4 (avec sa grande cheminée). **Échelle 1 pour 1 confirmée par Antoine** (Q17).
- Gabarits : chalet et cabane 3 × 3 (une pièce) ; maison modeste 4 × 3 (une pièce et un coin) ; maison de notable 4 × 3 avec étage ; longère et maison à appentis 6 × 3 (logis et bûcher) ; écurie 5 × 3 (trois stalles) ; grange 6 × 4 ; **auberge 11 × 6** avec étage (salle commune 7 × 6 et réserve, escalier et office 4 × 6 en bas, chambres en haut) ; **cuisine de l'auberge 4 × 4** en aile (M2-4c) ; **aile de l'auberge 6 × 4** (dortoir des rouliers 4 × 4, remise 2 × 4 pour une charrette).
- Un bâtiment qui doit abriter plus grandit sur la carte : on n'agrandit pas l'intérieur au-delà de la façade (la convention « plus grand dedans que dehors » est abandonnée, D-037).
- **L'auberge en complexe** : corps principal en pierre et colombages ; aile du dortoir et de la remise en madriers à sa gauche, **en retrait d'une case** (toit de face en bardeaux, auvent devant la porte du dortoir) ; **cuisine en L** qui avance vers la route devant la gauche du corps ; **porche** (auvent) devant la porte de l'auberge ; écurie tournée et avancée, puis la grange, à droite ; une seule cour pavée court devant le tout.

## Intérieurs *(proposé en M2-6, à valider par la fusion de la PR)*

- **Vue** : la même trois-quarts que dehors. Le mur du fond se voit de face sur deux cases de haut (enduit à la chaux au-dessus d'une sablière, lambris de planches à hauteur d'appui) ; les murs de côté et de devant se voient d'en haut : un **chaperon d'enduit** de 4 px bordé d'une arête de bois, le reste est du vide sombre. Pas de plafond : on regarde la pièce comme une maquette sans toit.
- **Mobilier** : bois de mélèze et de chêne bruni (rampe `timber`), pierre des moellons pour les cheminées, grès et bois pour la vaisselle ; quelques objets posés (chopes, écuelles, pain) pour dire à quoi sert le meuble, jamais plus de trois ou quatre par meuble. Les meubles adossés montent devant le mur du fond ; aucun ne dépasse le haut du mur.
- **Lumière** : pas de soleil sous un toit. L'ambiance va d'un brun chaud et sourd le jour à une nuit presque noire. Le jour entre par les **fenêtres**, comme une vraie lumière posée devant chacune, qui prend la couleur du soleil (blanche à midi, dorée au crépuscule) et s'éteint la nuit. Le **feu** des cheminées brûle jour et nuit et vacille ; c'est lui qui tient la pièce la nuit. Couleurs vives réservées au feu, comme dehors.
- **Échelle** : une case dehors = une case dedans (§ Échelle des bâtiments) ; deux pièces voisines dehors le sont aussi dedans (la cuisine de l'aile en L sous la gauche de la salle, reliées par un passage).

## Props de la cour *(proposé en M1-6, à valider par la fusion de la PR)*

- Mêmes matières que les bâtiments : pierre en moellons gris chauds, bois de mélèze bruni (rampe `timber`), bardeaux grisés, fer sombre ; la paille et le foin ont leur rampe (`straw_0` à `straw_3`), brins dans le sens de la botte, quelques brins clairs.
- **Puits** : margelle ronde en moellons (cylindre éclairé à gauche, pied moussu), anneau de pierres de taille, eau noire avec un reflet ; deux poteaux, treuil, corde et seau, petit toit de bardeaux.
- **Abreuvoir** : un bloc de pierre creusé, eau qui reflète le ciel, filet d'eau tombant d'un tronc creusé sur un poteau, ronds dans l'eau, trace humide sur la face.
- **Enseigne** : sur poteau à potence, panneau suspendu par deux chaînettes, fond rouge sombre écaillé (`sign_paint`), motif clair et simple (une chope) plutôt que des lettres illisibles.
- **Muret de pierre sèche** : bas (≈ 12 px), trois rangs de pierres plates sans mortier, chaperon de dalles moussues ; il se raccorde case à case.
- **Coffre** *(M2-4)* : chêne en planches horizontales, deux ferrures verticales cloutées, moraillon de laiton ; couvercle plat vu de trois-quarts. Ouvert, le couvercle se rabat en arrière (face intérieure plus sombre) et laisse voir un intérieur dans l'ombre avec un ballot de linge : l'image reste générique, c'est le texte qui dit le contenu.
- Chaque prop pose une ombre portée en bas à droite et reste à l'échelle des personnages (banc à hauteur de genou, roue de charrette à hauteur de hanche).

## Village *(proposé en M1-8, à valider par la fusion de la PR)*

- Les maisons modestes sont en madriers, la maison de notable en pierre et colombages (Q11) ; chacune a son chemin de terre jusqu'à la route, un potager ou quelques tonneaux.
- **Lavoir couvert** : grand bassin de pierre, dalles à laver inclinées vers l'eau sur le devant, auvent de bardeaux lestés de pierres sur quatre poteaux de mélèze, mur de planches dans l'ombre au fond, tuyau de bois qui verse l'eau ; un drap et un battoir posés sur la pierre racontent l'usage.
- **Potager** : terre bêchée plus sombre que les chemins, bordée de planches, en rangs lisibles de loin (choux bleu-vert, poireaux dressés au pied blanc, salades vert tendre).
- **Clôture** : piquets de mélèze fendus et pointus, de hauteurs légèrement inégales, sur deux lisses ; elle se raccorde case à case.

### Village organique *(proposé en M1-8b, retour d'Antoine « moins carré, différentes hauteurs », à valider par la fusion de la PR)*

- **Pas deux maisons voisines pareilles** : on alterne les hauteurs (plain-pied, un étage), les largeurs (3 à 6 cases) et les pentes de pignon (de 0,55 pour une longère basse à 1,45 pour une maison haute et étroite).
- **Casser le rectangle** : un appentis bûcher accolé au pignon (toit à un seul pan qui descend vers l'extérieur, poteaux, bois de chauffage empilé) ; plus tard balcons, escaliers extérieurs.

### Casser la ligne *(proposé en M2-4c, retour d'Antoine « des avancées, des L vers l'avant, des auvents ; l'écurie pas forcément vue de face », à valider par la fusion de la PR)*

- **Pas de façades en rang d'oignons** : dans un ensemble de bâtiments (le complexe de l'Aberu, une rue), les façades sont sur **trois lignes au moins** ; un ressaut d'une case suffit à faire lire deux volumes.
- **L vers l'avant** : une aile vue par son pignon (plus profonde que large), posée **devant** la façade du corps principal, son fond contre elle ; son toit fuit vers l'arrière et rejoint le toit principal. On n'éclaire pas les fenêtres qu'elle cache. Exemple : la **cuisine de l'Aberu** (4 × 4, pierre et colombages comme le corps, **grande cheminée** de pierre sur le côté, Q17).
- **Tourner les bâtiments utilitaires** : l'écurie, une grange, un atelier peuvent montrer leur **pignon** à la cour plutôt que leur long côté ; la porte est alors dans le pignon.
- **Auvent** sur poteaux devant une porte ou un banc : pan de bardeaux lestés accroché sous l'étage (≈ 33 px), qui descend vers la cour jusqu'à l'égout (≈ 26 px, sous la tête d'un personnage debout : on passe dessous), deux poteaux de mélèze sur dés de pierre avec jambes de force, **abouts de chevrons** clairs sous l'égout et **ombre** franche sur le mur, qui font lire l'avancée ; la nuit, il reste sombre (les fenêtres derrière lui ne l'éclairent pas) et la lumière déborde sur le sol dessous.
- **Ordre lâche** : les maisons ne s'alignent pas sur la route ; trois rangs de retrait au moins, des maisons au fond reliées par des chemins qui tournent ; ne jamais poser un bâtiment à moins de 9 cases devant un autre dans les mêmes colonnes (la façade et le toit du premier cacheraient le second).
- Les toits restent ceux de Q11 : bardeaux ou végétalisé ; la pierre seulement pour les maisons riches (la maison haute est une maison de notable).

## Ambiance vivante *(proposé en M1-9, à valider par la fusion de la PR)*

- **Le vent souffle vers l'est**, pour tout ce qui bouge : fumée, herbe, ombres de nuages.
- **Fumée de cheminée** : bouffées gris chaud (`smoke_0` à `smoke_2`), éclairées du haut-gauche, qui grossissent nettement en montant (de 6 à 15 px de large) et se trouent ; le gris moyen domine, le ton clair n'est que sur le haut-gauche de chaque boule (sinon la fumée paraît blanche sur l'herbe) ; une bouffée reste pleine jusqu'aux deux tiers de sa montée, puis s'efface par une **trame**, jamais par un fondu lisse. Seuls les bâtiments habités ont une cheminée qui fume (pas l'écurie ni la grange).
- **Herbe** : des rafales passent en bandes irrégulières ; les touffes se couchent d'1 à 2 px et montrent le revers plus clair des brins. Pas d'ondulation continue de toute la prairie.
- **Ombres de nuages** : grandes masses d'ombre froide (`shadow_tint`), bord tramé en deux paliers, seulement le jour (plus faibles au crépuscule) ; elles passent sur tout, sol, toits et personnages.
- **Lucioles** : la nuit seulement, en petits essaims au bord de l'eau ; une croix de 3 px (`firefly_core`, `firefly_glow`) qui garde sa couleur sous la teinte de nuit, clignote en paliers (éteinte, faible, vive) ; pas de halo.

## Passe de DA (M1-10)

Relecture des captures de toute la carte de l'auberge (jour, crépuscule, nuit) contre les règles ci-dessus, le 2026-12-05.

| Écart | Règle | Suite |
|---|---|---|
| La fumée n'était qu'un fil de points presque blancs | Ambiance vivante (bouffées qui grossissent, gris chaud) | **corrigé** : bouffées de 16 px, gris moyen dominant, opacité tenue plus longtemps |
| Des étoiles blanches collées faisaient des traits clairs de 6 à 10 px dans l'herbe, lus comme des os | Sols (fleurs en points), À éviter (blanc pur) | **corrigé** : étoiles espacées, `flower_white` un peu plus sombre ; test |
| Le lac scintillait de partout | Eau (reflets rares sur l'eau dormante) | **corrigé** : seuil des reflets relevé sur l'eau dormante |
| L'ombre portée des bâtiments (10 px) se voit à peine à côté de celle des arbres | Bâtiments (ombre portée à droite) | relevé, à reprendre avec les murs de côté (bâtiments de biais) |
| Les trous du mélèze laissent voir les fleurs du sol au travers du feuillage | Arbres (noyau sombre sous le feuillage) | relevé, mineur |
| La forêt du sud est d'une densité égale partout, sans clairière | Intentions (paysages variés, petits coins qui récompensent l'exploration) | relevé, à traiter avec les panoramas (M8) ou un sous-bois |

## Passe de DA de M2 (M2-9)

Relecture, le 2026-12-07, de l'interface (invite, boîte de texte et de dialogue, horloge), de l'intérieur de l'auberge et des habitants, en captures aux quatre moments, contre les règles ci-dessus. Corrections à la source (D-029).

| Écart | Règle | Suite |
|---|---|---|
| Le cartouche de touche (« E » de l'invite et de la boîte) sortait **blanc pur**, sans bord ni flanc, depuis M2-2 : sa texture, chargée à chaque dessin sans être gardée, était libérée avant le rendu | Interface (cartouche d'enduit `plaster_a`), À éviter (blanc pur) | **corrigé** : texture gardée par `UiStyle` ; test |
| Un **halo lisse** brun débordait des murs de l'intérieur dans le vide, autour du feu et des fenêtres | À éviter (dégradés lisses, lueur autour des objets), Intérieurs (le reste est du vide sombre) | **corrigé** : le vide est un fond à part que les lumières ne touchent pas ; test |
| En plein jour, le chaperon du mur de devant, sous les fenêtres, **brûlait au blanc pur** | À éviter (blanc pur), Intérieurs | **corrigé** : les fenêtres du mur de devant éclairent à 55 % de celles du mur du fond, et ce chaperon est un peu plus sourd ; test |
| La chemise de lin de l'aubergiste touche le blanc pur sur quelques pixels quand il passe entre le feu et une fenêtre | À éviter (blanc pur) | relevé, mineur (à reprendre si les lumières d'intérieur se multiplient) |
| Un PNJ qui entre par la porte au moment où le héros arrive se pose sur lui : l'invite « E Parler » recouvre alors la tête du héros | Interface (l'invite ne masque pas les visages) | relevé, à traiter avec les PNJ qui s'évitent (reste de M2-7 et M2-8) |
| Horloge, planche de la boîte, réponses, couleurs des habitants, lumière du feu la nuit | Interface, Personnages, Intérieurs | conformes |

## Passe de DA de M3 (M3-9)

Relecture, le 2026-12-09, des écrans de M3 (sac et onglet Équipé, coffre, journal des quêtes, mini-carte dehors et dedans, grande carte, menu Échap, annonces), en captures de jour, au crépuscule et de nuit (l'aube aussi, non gardée), contre les règles ci-dessus (`docs/captures/claude-m3-passe-da/`, « avant_… » et « apres_… »). Corrections à la source (D-029).

| Écart | Règle | Suite |
|---|---|---|
| Sur la grande carte, les **noms des repères** en sourdine, posés à même la carte, ne se lisaient plus sur les pavés, un toit ou le ponton (« Bord du lac », « Rive ouest du grand lac », « Le ponton ») | Interface (lisible, discrète), Grande carte | **corrigé** : chaque nom est posé sur une **étiquette** `shadow` à 72 %, un pixel de marge autour du texte, qui laisse deviner la carte ; les étiquettes ne se chevauchent pas ; test |
| Une **annonce** (« Nouvelle quête — … ») restée à l'écran quand on ouvre le sac, le coffre, le journal, la carte ou la pause passait sous le voile **et sous la planche**, à moitié lisible, et finissait de s'écouler sans être vue | Interface (discrète : le monde, ici l'écran, reste le spectacle), Annonce de quête | **corrigé** : tant qu'un écran plein est ouvert, la pile des annonces se cache et ses minuteries s'arrêtent ; elle reprend à la fermeture ; test |
| Le titre de la fenêtre du coffre est « Coffre » pour tous les coffres, alors que la règle dit « nom du coffre » | Fenêtre du coffre | relevé, mineur : les coffres n'ont pas encore de nom propre (« Coffre du palefrenier ») ; à reprendre quand la carte pourra en donner un |
| Le cartouche « X » de « Jeter » est d'un pixel plus large que celui de « E » | Cartouche d'une lettre large (M3-7) | conforme : une lettre de 5 px élargit le cartouche, lettre centrée avec un pixel de marge de chaque côté |
| Bourse et pièces, onglets, lignes de 18 px, détail, journal (lieux en capitales sourdes, carnet), mini-carte (dehors et dedans), repère en zone, menu Échap, notifications d'échange ; aucun blanc ni noir pur dans les captures ; identiques de jour et de nuit | Interface | conformes |

## Rive du grand lac *(proposé en M2-3b, à valider par la fusion de la PR)*
- Le grand lac ferme la carte à l'ouest : rive irrégulière (bruit sur deux échelles), falaises qui tombent dans l'eau au nord, roseaux et galets par endroits sur la rive sud, pas d'arbres au ras de l'eau (2 cases au moins).
- **Ponton** : planches de mélèze grisé posées en travers, jour sombre entre deux planches, clous sur les longerons, pieux qui dépassent sur les bords libres, traverse et deux pieux au bout ; ombre portée sur l'eau à droite. Posé à plat, toujours sous les personnages. Deux cases de large, pour qu'on y passe et qu'une barque s'y amarre.
- **Barque** : coque goudronnée sombre, plat-bord clair, intérieur dans l'ombre, liseré clair à la ligne de flottaison ; l'amarre part de la proue vers un pieu.
- **Cabane du pêcheur** : madriers, plain-pied, pignon de bardeaux, appentis à droite ; tonneaux et caisses devant, séchoir à filets de chanvre (mailles en losange à travers lesquelles on voit le sol) entre la cabane et le ponton.

## Interface *(proposé en M2-0, à valider par la fusion de la PR)*

Le jeu n'a encore que le menu de débogage, qui n'est pas une interface de jeu. Pour M2 (invite d'interaction, boîte de dialogue, heure) :
- **Discrète** : le monde reste le spectacle. Rien d'affiché en permanence hors l'heure (petite, en haut à droite) ; l'invite et la boîte de dialogue n'apparaissent qu'au besoin.
- **Matières du monde** : la boîte de dialogue est un **parchemin** ou une **planche** sombre, bord d'un pixel plus clair, coins coupés ; pas de cadre doré ni de dégradé. Couleurs prises dans la palette (bois sombre, parchemin, encre), texte clair sur fond sombre.
- **Police pixel** générée par `tools/assetgen` (comme tout asset), à la taille du jeu (640 × 360) : majuscules de 7 px environ, accents français complets (é è ê à ç œ « »), un pixel d'ombre sous chaque lettre. Le nom du PNJ en couleur d'accent, le texte en clair.
- **Invite** : un petit cartouche au-dessus de la cible, avec la touche et le verbe (« E Parler »), qui ne masque pas le visage du PNJ.
- **Même rendu jour et nuit** : l'interface est hors de la lumière du monde (calque à part, non assombri par la nuit).
- **Appliqué en M2-2** (`tools/assetgen/ui.py`, D-033) : police de 11 px de haut (majuscule 7 px, minuscule 5 px, jambage 2 px, interligne 1 px), lettres en lin (`linen`) avec ombre `timber_0`, nom en `lantern_glass` ; planche `wood_dark` veinée de `timber_1`, bord `wood_light` éclairé en `timber_4` en haut à gauche, coins coupés ; touche sur cartouche d'enduit (`plaster_a`). Boîte de 400 px de large en bas de l'écran, invite de 17 px de haut posée 2 px au-dessus de l'objet. Typographie française : espace insécable avant « : ; ! ? » et dans les guillemets.
- **Appliqué en M2-3** (D-034) : la même planche sert aux dialogues. Le texte s'écrit lettre à lettre ; les réponses s'alignent sous la réplique, en retrait de 10 px, après un écart de 4 px ; la réponse retenue en lin (`text`) précédée d'une marque triangulaire de 3 × 5 px en `lantern_glass` avec son ombre, les autres en sourdine (`dim`). Une description (sans nom en tête) s'écrit comme une réplique, sans nom. Pas de portrait (hors champ de M2).
- **Icônes d'objets** (M3-1, D-045) : 16 × 16, dessin tenu dans 15 × 15, **contour sombre (`outline`) seulement en bas et à droite**, comme les volumes du monde ; lumière du haut à gauche déjà peinte dans le dessin ; outils et armes en diagonale, manche en bas à gauche ; pas de normal map (l'interface n'est pas éclairée). Couleurs `item_*` ajoutées à la palette (0.12.0). Elles sont relues sur le fond des panneaux (`wood_dark`), là où elles s'afficheront : `docs/apercu_objets.png`.
- **Pièces de l'Empire** (M3-3b, demande d'Antoine, INBOX du 2026-12-07) : une image par pièce, dans son métal — **piastre** de fer percée au centre, **denier** de bronze frappé d'une croix, **liard** d'argent frappé d'un losange, **ob** d'or frappé d'un anneau, **tournoi** : grosse pièce d'or au cœur d'obsidienne noire polie. Taille croissante avec la valeur (8, 9, 10, 11 et 13 px), pour les distinguer aussi à la forme ; dessinées pour l'échelle 1, posées à côté du texte (« 1 ◎ 3 ◎ 6 ◎ » : le nombre puis la pièce), jamais réduites. Tranche claire en haut à gauche, sombre en bas à droite, contour `outline` côté ombre comme les icônes. Couleurs `item_bronze_*`, `item_silver_*`, `item_gold_*`, `item_obsidian*` ajoutées à la palette (0.14.0). Planche : `docs/apercu_pieces.png`. *(proposé)*
- **Notification d'échange** (M3-4, D-048) : petites planches empilées en haut à gauche (6 px du bord, 20 px par ligne), « + » et nom en accent pour ce qu'on reçoit, « – » et texte clair pour ce qu'on donne ; l'icône 16 × 16 de l'objet, ou les pièces dessinées ; 3 s puis disparaît. Au-dessus de la boîte de dialogue, hors de la lumière du monde.
- **Fenêtre du coffre** (M3-3, D-047) : même planche de 500 × 292 px et même voile que l'écran d'inventaire ; titre (nom du coffre) en accent, « Appartient à : … » en rouge à droite si le coffre est à quelqu'un ; deux colonnes de 237 px séparées d'un filet, « Dans le coffre » et « Sac », l'en-tête de la colonne active en accent souligné d'un pixel ; lignes de 18 px (icône, nom, « × n » en sourdine). En pied : actions sur cartouches de touche (E Prendre ou Déposer, R Tout prendre), puis poids porté ou dernier message, et « Tab Fermer ».
- **Rouge « danger »** (M3-3, couleur `ui_danger` #d9694f ajoutée à la palette 0.13.0) : seulement pour ce qui appartient à quelqu'un (invite « Voler », actions de vol, propriétaire). Plus clair que les rouges des objets pour se lire sur le bois sombre. *(proposé)*
- **Objets au sol** (M3-3, D-047) : l'icône de l'objet à sa taille (16 × 16), posée à plat (sous les personnages, comme les planches du ponton), sur une ombre elliptique de 12 × 4 px (`shadow` à 45 %) ; plusieurs piles d'une case s'écartent de quelques pixels. Pleine taille pour rester lisible, même si une pomme y paraît grosse à côté du héros : **confirmé par Antoine** pour tout objet posé ou jeté (Q24). Les **ressources à récolter** (plantes, champignons, carcasses à dépecer) auront en revanche leur propre dessin dans le monde, à l'échelle du décor (M4, avec les fiches de métier C-7a).
- **Menu Échap** (M3-5, D-049) : planche de 236 px de large au centre, même voile que l'inventaire ; titre « Pause » en accent ; lignes de 18 px, la ligne choisie en accent sur un léger fond d'ombre, marquée du triangle des réponses ; à droite, en sourdine, le moment de la partie sauvegardée (« Jour 3 — 14 h 20 », ou « aucune ») ; « Charger » sans sauvegarde en sourdine. En pied : dernier message (en rouge « danger » si c'est un refus ; un message trop long passe sur une petite planche sous le menu) et « Échap Reprendre » sur cartouche. Hors de la lumière du monde. *(proposé)*
- **Mini-carte** (M3-7, D-050) : planche de l'interface de 96 × 64 px en haut à droite, 6 px du bord, sous l'horloge ; dedans, la carte **dessinée** depuis la carte texte, un pixel par case dehors (trois dans un intérieur), à l'échelle 1, pixels nets. Des encres **sourdes** de la palette (herbe `grass_clump`, chemins `dirt_a`, pavés `stone_a`, eau `water_mid` et rive `water_light`, ponton `wood_light`, plateau `cliff_1` et face de roche `cliff_3`, arbres en taches de 3 × 3 `spruce_1` au cœur `spruce_0`) ; les **bâtiments** sont la tache la plus claire (`plaster_b`), leurs portes un pixel sombre (`timber_0`) ; dedans, plancher `timber_3`, murs `timber_1` (seulement ceux qui bordent une pièce), meubles `timber_2`, portes claires (`plaster_a`) ; hors de la carte, le vide (`void`). Le **héros** est une flèche de lin (`linen`) de 5 × 3 px tournée comme lui, le **repère** un losange de 5 × 5 en accent (`lantern_glass`), tous deux bordés d'un pixel `timber_0` : ce sont les deux seules taches vives. Repère hors du cadre : une petite pointe d'accent au bord, tournée vers lui. Couleurs dans le manifeste (`ui.minimap`, `tools/assetgen/ui.py`). Hors de la lumière du monde. *(proposé)*
- **Grande carte** (M3-7, touche M *(proposé)*) : la grande planche des écrans (500 × 292 px) et le même voile que l'inventaire ; titre « Carte » en accent ; la carte entière, agrandie d'un nombre entier de fois (3 pour la carte de l'auberge), bordée d'un pixel d'ombre ; les **noms des repères** de la carte (section `[reperes]`) en sourdine, sur une étiquette d'ombre (`shadow` à 72 %, passe de DA de M3), à droite d'un point clair (à gauche s'il n'y a pas la place ; un nom qui en chevaucherait un autre n'est pas écrit) ; en pied, le losange et le texte du repère suivi, et « M Fermer » sur cartouche. *(proposé)*
- **Journal des quêtes** (M3-6, D-052, touche J) : la grande planche des écrans (500 × 292 px) et le même voile que l'inventaire ; titre « Journal » en accent ; onglets « En cours », « Masquées », « Terminées » (avec leur nombre) ; à gauche la liste, rangée sous des **titres de lieu en capitales sourdes** soulignés d'un trait d'ombre (Q26), le losange du repère devant la quête suivie ; à droite le titre en accent, « genre — lieu — suivie » en sourdine, le résumé, puis **le carnet du héros** : les pages passées en sourdine, la page en cours en clair, la conclusion en accent ; si tout ne tient pas, on garde les dernières pages (« … »). Actions en bas : E Suivre, H Masquer / Montrer. *(proposé)*
- **Grands livres** (M4-11a, touche L) : même planche, même voile et mêmes colonnes que le carnet ; un onglet par livre ; à gauche les pages sous leur chapitre en capitales sourdes, une page aperçue en sourdine avec un « ? » ; à droite le dessin à l'échelle 2 dans son cadre, le titre en accent, les faits en sourdine, puis une ligne par partie (en sourdine tant qu'on ne l'a pas prise) et les notes du héros.
- **Pêche** (M4-6a, `tools/assetgen/fishing.py`) *(proposé)* : la canne, la ligne et le flotteur sont dans le monde, donc assombris par la nuit ; canne d'un pixel, talon de cuir, scion de paille, pliée quand le poisson tire ; ligne de crin d'un pixel qui pend à l'attente et se tend à la touche ; flotteur de liège rouge et blanc de 5 px de large, la seule tache vive sur l'eau ; ronds tramés qui se défont. Dans l'interface : l'invite sur cartouche « Espace », et la **jauge du lancer**, petite planche de 58 × 11 px au-dessus du héros, remplie en accent, son sommet marqué d'un trait de lin.
- **Le combat** (M4-6b) *(proposé)* : le poisson est une **ombre** dans l'eau, petite ou grosse, cernée de quelques pixels d'eau brisée pour se lire aussi la nuit ; sa queue bat moins vite quand il fatigue, des ronds marquent ses ruades. La canne a deux poses de plus, penchée d'un côté ou de l'autre ; la ligne pend quand elle est molle, se tend avec la jauge. La **jauge de tension** reprend la planche du lancer : verte (`good`), accent, puis rouge, un trait rouge au seuil ; elle passe sous les pieds du héros quand il regarde vers le haut, pour ne pas cacher le poisson. **Sauterelle** : claire et cernée de sombre, sinon elle se perd dans l'herbe.
- **Annonce de quête** (M3-6) : la même planche que les notifications d'échange, dans la même pile en haut à gauche, 5 s : « Nouvelle quête — », « Étape suivante — », « Quête réussie — » en accent (« Quête ratée — » en sourdine) suivi du titre en clair, puis le texte de l'étape en sourdine sur deux lignes au plus (300 px). Tant qu'un écran plein est ouvert (sac, coffre, journal, grande carte, pause), la pile attend, cachée, et reprend à la fermeture (passe de DA de M3). *(proposé)*
- **État du corps** *(proposé en M4-5c, D-073)* : sous la mini-carte, à droite, une petite planche de l'interface qui n'apparaît que quand quelque chose agit ; une ligne par effet en accent, avec le temps qu'il lui reste (« Yeux de nuit — 48 min », « Pas léger — 1 h » ; Q47, M4-5f), ou sans durée quand il n'en a pas (« Chance », « Charge toxique Ȼ 2,5 »). Sans planche, le texte ne se lisait pas sur la roche claire. **Ce qu'on ressent** en buvant ou en appliquant s'annonce comme une quête (« Je bois — Teinture », puis le texte, trois lignes au plus).
- **Vision de nuit** (Varbulle, M4-5c) *(proposé)* : la teinte de la nuit tire vers un gris bleuté (`NIGHT_SIGHT`, d'autant plus qu'il fait noir, 75 % au cœur de la nuit) : on voit le pré et les falaises, sans que ce soit le jour ; les lampes restent plus chaudes que tout.
- **Repère en zone** (M3-6, Q27) : un disque pâle (accent à 22 %) cerclé d'un pixel d'accent (85 %), sans centre marqué, sur la mini-carte et la grande carte ; la zone dit « par ici », pas « là ». Hors du cadre : la même pointe que le repère précis. *(proposé)*
- **Cartouche d'une lettre large** (M3-7) : une lettre plus large que la face du cartouche (« M ») l'élargit, comme un mot.
- **Écran d'inventaire** (M3-2, D-046) : une seule planche de 500 × 292 px au centre, sur un voile uni sombre (`shadow` à 55 %) qui laisse deviner le monde ; titre « Sac » en accent, bourse à droite (« Bourse » en sourdine puis les pièces dessinées, M3-3b ; au survol, une bulle écrit le montant en toutes lettres) ; onglets en sourdine, l'onglet courant en accent souligné d'un pixel ; filets d'un pixel en `shadow` pour séparer liste, détail et pied. Lignes de 18 px : icône 16 × 16, nom (accent pour la ligne choisie, marquée du même triangle que les réponses), « × n » et poids en sourdine alignés à droite. Détail : icône agrandie deux fois (32 × 32, pixels nets), nom en accent, catégorie et chiffres en sourdine, description en clair. Actions et « Fermer » sur cartouches de touche ; un mot de plusieurs lettres (« Tab ») allonge le cartouche par le milieu. Hors de la lumière du monde : identique de jour et de nuit.

## À éviter

- Dégradés lisses dans les assets, flou, lueur artificielle autour des objets.
- Saturation élevée, noir pur (#000), blanc pur (#fff).
- Formes parfaitement géométriques pour des objets naturels.

## Ambiances

| Moment | Ambiance | Soleil | Lampes |
|---|---|---|---|
| Aube (6 h 30) | lilas bleuté, pâle, plus froid que le crépuscule | pêche, faible | allumées jusqu'à 7 h |
| Jour | neutre légèrement chaud | doré, faible | éteintes |
| Crépuscule | mauve | orangé, rasant | allumées |
| Nuit | bleu nuit profond | lune bleutée très faible | allumées + lanterne du héros |
