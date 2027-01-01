# Botanique et cueillette *(validée, C-7a)*

Version : 0.6.1 — 2026-12-31

Première fiche de métier de C-7a : celle dont dépendent l'alchimie (les plantes en sont les ingrédients) et une part de la cuisine. Validée par la fusion de la PR #44 (2026-12-11) ; les réponses d'Antoine à Q31 y sont appliquées (2026-12-12). Les chiffres restent des réglages de départ.

**Ce qu'Antoine a demandé** :
- un métier = une ou plusieurs compétences avec une mécanique propre ; **botaniste** : « toutes les plantes, où on les trouve (lieu, climat), la récolte, l'identification de leurs caractéristiques » (INBOX du 2026-12-05) ;
- l'alchimie a besoin d'ingrédients, plantes du botaniste et parties d'animaux du chasseur, chacun fait de composants (INBOX du 2026-12-07) ; les plantes et leurs composants sont dans le grand livre (`notes/alchemie`, structuré dans `docs/monde/alchimie.md`) ;
- une ressource à récolter a **son propre dessin dans le monde**, pas l'icône d'inventaire (Q24) ;
- le sac à herbes allège les plantes (Q20, Q23 ; déjà en jeu).

## L'idée en une phrase

Le botaniste **apprend à voir** : la même lisière n'offre au débutant que « des fleurs bleues », et au botaniste confirmé de la bruyère de Fernouille, de belle qualité, à cueillir au bon moment et avec le bon outil. On progresse en explorant (on trouve des plantes nouvelles, en de nouveaux milieux) et en connaissant (l'herbier se remplit).

## 1. Les plantes dans le monde

- Chaque espèce a un **dessin au sol** à l'échelle du décor (Q24), qui montre ce qu'on peut cueillir : en fleur, en fruit, ou seulement en feuilles. Une plante cueillie change de dessin (tiges coupées) puis repousse.
- **Où elles poussent** : chaque fiche d'ingrédient a un **milieu** (forêt, clairière, lisière humide, pré, bois de conifères dégagé, bord de lac…). Deux façons de les poser *(proposé)* :
  1. **à la main**, sur la carte (une section `[plantes]` comme `[au_sol]`) : les plantes **rares** et celles qui font un lieu (une aubépine seule au bord d'une gorge est une récompense d'exploration, Q5) ;
  2. **par station** : une zone de la carte déclarée d'un milieu (`zone x,y r : lisiere_humide`), où le jeu sème lui-même les plantes **communes** de ce milieu, en nombre et en place tirés d'une graine fixe (la même partie donne le même pré).
  Pour M4, la pose à la main suffit ; les stations viendront avec les grandes cartes (M8), où l'on ne posera pas chaque fleur.
- **Repousse** (en jours de jeu, une journée = 24 min réelles) *(chiffres proposés)* : fleurs et feuilles en 3 jours ; fruits en 5 ; sève : on peut saigner la même plante une fois par lune ; racine : la plante **repousse aussi**, plus lentement (10 jours) : arracher la racine ne la tue pas (Q31 b : « non »). La repousse est sauvegardée (comme les objets au sol).
- **Saisons** : chaque fiche dit quand fleurir et fructifier (aubépine : fleurs à la fin du printemps, fruits l'été). Le jeu n'a pas encore de saisons (calendrier lunaire à venir, Q13) : **en attendant, c'est toujours la fin du printemps** *(proposé)*, assez tard pour que fleurs et premiers fruits cohabitent. Les fiches gardent déjà leurs saisons pour le jour où l'année tournera.

## 2. Cueillir

- Devant une plante : **E Cueillir**. Si plusieurs parties sont mûres, un petit choix : « Fleurs · Feuilles · Fruits · Racine » (comme les réponses d'un dialogue). Le temps passe pendant la cueillette (quelques minutes de jeu) et le héros s'accroupit.
- **L'outil compte** *(proposé)* ; il sert depuis le sac, comme prévu par la fiche inventaire :
  | Partie | Sans outil | Avec l'outil |
  |---|---|---|
  | fleur, feuille | à la main, qualité −20 | **faucille** ou **couteau** |
  | fruit | à la main | à la main |
  | tige (bruyère) | impossible | **faucille** |
  | sève | impossible | **couteau** et une **fiole** vide (la sève est un liquide) |
  | racine | impossible | **houlette** (petite bêche de botaniste, objet nouveau) |
  | champignon (tout) | à la main | **couteau** (coupé au pied plutôt qu'arraché : il repousse) |
- **Plantes dangereuses** : le pied de veuf est « mortel s'il entre en contact avec une coupure » (canon). Le cueillir sans **gants** est un risque ; tant qu'il n'y a ni blessures ni santé (C-4), l'invite prévient seulement en rouge (« Cueillir sans gants »). La belladone se cueille sans danger, c'est son fruit qu'on ne mange pas.
- Ce qu'on récolte est un **objet** ordinaire (fiche dans `game/objets/ingredients.txt`, étiquette `plante` ou `champignon`) : « Fleur d'aubépine », « Racine de belladone ». Un objet par **partie**, parce que les composants diffèrent d'une partie à l'autre (`docs/monde/alchimie.md`). Il va tout seul dans le sac à herbes s'il y a de la place.

## 3. Reconnaître : l'herbier

- Une plante **jamais identifiée** se montre sous une description : l'invite dit « E Cueillir — fleur bleu sombre », l'objet récolté s'appelle « Fleur inconnue (bleu sombre) » et ne vaut presque rien chez un marchand (Q31 a : « oui pour la première »).
- **On connaît une espèce une fois pour toutes** (Q31 a : « au global ») : reconnue une fois, elle porte son nom partout, sur toutes les cartes, et tous les exemplaires « inconnus » déjà dans le sac prennent leur nom. La connaissance vient **par paliers** : d'abord on **reconnaît** la plante (botaniste), **ensuite** on connaît ses **composants** (alchimiste, `docs/mecaniques/alchimie-trois-phases.md` § 6).
- **Reconnaître consomme l'ingrédient** (Q31 a) : on examine un exemplaire cueilli (on le froisse, le coupe, le goûte) ; réussie ou non, la tentative l'use. On ne peut donc pas identifier sur pied, ni sans l'avoir cueillie.
- On l'**identifie** de quatre façons : un **jet de Botanique** sur un exemplaire cueilli, qu'il use (compétence + Intelligence − difficulté de la plante, règle de C-1 ; « Examiner » dans le sac) ; un **livre** (herbier imprimé, flore de Geberg) ; un **PNJ** qui l'enseigne (l'herboriste de Hauss, une vieille de Crest-Ogel) ; ou à force d'en cueillir (la difficulté baisse d'un point toutes les cinq cueillettes).
- *(Depuis M4-11a, l'herbier est le **grand livre de la flore et de la faune**, touche L : `grands-livres.md`, qui note aussi les composants de chaque partie.)* Ce qu'on sait s'écrit dans **l'herbier**, un onglet du carnet (à côté du journal des quêtes, touche J) : dessin, nom, milieu, saison, parties utiles, usages connus. Comme le carnet des quêtes, il est **à la première personne** (Q26) : « Trouvée au bord du lac, sous les aulnes. Le fruit est un poison : vingt suffisent à tuer un homme, m'a dit la servante. »
- L'herbier note les **usages** (cicatrisant, poison), pas les **composants** : connaître la Meloune et la mesurer en Ȼ, c'est le travail de l'alchimiste (fiche suivante de C-7a). Le botaniste sait *où* et *comment* ; l'alchimiste sait *ce qu'il y a dedans*.
- C'est la récompense de l'exploration (pilier 2) : une page nouvelle pour chaque plante trouvée, un compte « 9 plantes sur 14 de Geberg » *(proposé)*.
- **En jeu (M4-2)** *(proposé, D-061)* : chaque espèce a un **aspect** court (« clochettes blanches ») qui sert d'invite et de nom provisoire ; « à force d'en cueillir » : quand la difficulté, qui baisse d'un point toutes les cinq cueillettes, passe sous −2, on reconnaît la plante en la cueillant ; l'**arnica** et le **millepertuis** du paquetage sont connus dès le départ.

## 4. La compétence Botanique

Elle s'appuie sur une caractéristique (règle de C-1 : jet de 1 à 100 sous compétence + caractéristique − 10 × difficulté). Proposé :
- **identifier** : Botanique + **Intelligence** ; difficulté de 0 (muguet) à 5 (pied de veuf) ;
- **repérer** les plantes rares : Botanique + **Perception** ; une plante rare n'a pas d'invite tant qu'on ne l'a pas repérée (on peut passer devant une aubépine sans la voir) ;
- **la qualité** de ce qu'on cueille (1 à 100, prévue par la fiche inventaire) : Botanique + **Dextérité**, plus l'outil, moins si la plante est flétrie. La qualité **multiplie la concentration** (Ȼ, Q30) des composants de ×0,5 (qualité 1) à ×1,5 (qualité 100) : un bon botaniste donne de meilleures potions à l'alchimiste, même s'il ne sait rien de l'alchimie.
- On progresse en pratiquant (cueillir, identifier) et en apprenant (livres, maîtres), sans niveaux (VISION § 7) ; le détail vient avec C-1.
- Tant que C-1 n'est pas codé, M4 fait comme si la compétence valait 30 et chaque caractéristique 0.
- **En jeu (M4-4)** *(proposé, D-063)* : une fiche d'espèce rare porte sa **rareté** (difficulté à la repérer : aubépine 1, pied de veuf 2), d'où une chance de 20 % ou 10 % par essai. Un essai quand le héros passe à moins de **quatre cases**, puis toutes les **demi-heures de jeu** (30 s réelles) tant qu'il reste ou revient ; la plante reste **dessinée**, c'est l'invite qui manque. Repérée, elle l'est pour toujours (sauvegardé) ; une annonce « Trouvaille » le dit. Les **gants de cuir** dans le sac rendent sûre la cueillette du pied de veuf (l'invite n'est plus rouge) ; il y en a dans le coffre du palefrenier.

## 5. Fraîcheur et séchage

- Une plante fraîche **flétrit** en quelques jours de jeu (fleurs 2, feuilles 3, fruits 4, racines 10) *(proposé)* ; flétrie, sa qualité tombe de moitié. Le sac à herbes double ce temps.
- On peut la **faire sécher** (séchoir à herbes, à l'Aberu ou chez soi, une nuit) : elle ne bouge plus, perd un peu (qualité −10) mais se garde indéfiniment. Les champignons se sèchent aussi ; la sève ne se sèche pas, elle reste en fiole.
- Deux objets de qualité ou de fraîcheur différentes ne s'empilent pas (fiche inventaire) : pour garder la liste lisible, on arrondit la qualité aux **cinq paliers** (médiocre, ordinaire, bonne, belle, parfaite).
- **En jeu (M4-3)** *(proposé, D-062)* :
  - qualité d'une cueillette = Botanique 30 + Dextérité 0 + outil + **un jet de 1 à 40**, arrondie au palier (1-20 médiocre, 21-40 ordinaire, 41-60 bonne, 61-80 belle, 81-100 parfaite ; on garde 15, 35, 55, 75 ou 95). Avec un couteau ou une faucille, une fleur ou une feuille sort ordinaire à belle (bonne en moyenne) ; à la main, médiocre à bonne. Faucille et couteau se valent pour l'instant ;
  - fraîcheur par partie : fleur 2 jours, feuille 3, fruit 4, racine 10, et *(proposés)* tige 3, champignon 2 ; le temps se compte par pas de 12 h de jeu, deux fois plus lentement dans le sac à herbes ; flétrie, la qualité est divisée par deux ;
  - le **séchoir à herbes** est dans la cour de l'Aberu, à l'ouest des tonneaux de la cuisine ; **E** y suspend d'un coup toutes les plantes fraîches ou flétries du sac ; au bout d'une nuit (12 h de jeu), **E** les décroche, sèches ; un séchoir chargé n'en prend pas d'autres avant qu'on l'ait vidé ;
  - l'arnica et le millepertuis du paquetage de départ sont **sèches et ordinaires** ;
  - une plante posée dans un coffre ou par terre ne vieillit pas (simplification) ; la valeur d'une plante ne dépend pas encore de sa qualité (avec la vente, M4-9).

## 6. Les plantes de départ, autour de l'Aberu

Ce que le grand livre permet de poser près de l'auberge (Geberg, climat tempéré et montagnard, lac, forêt de conifères) ; tout l'emplacement est *(proposé)* :
| Plante | Où, sur la carte actuelle | Rareté |
|---|---|---|
| Muguet | sous-bois et clairières de la forêt du sud | commune |
| Forelle à tête bleue | prés autour de l'auberge, lisières | commune |
| Bruyère de Fernouille | dessus du plateau, entre les épicéas clairsemés (« bois de conifères très dégagés ») | commune, en grandes plaques |
| Belladone | lisière humide, rive du lac près de la cabane du pêcheur | peu commune |
| Pied de veuf | un seul, dans la forêt du sud, là où une histoire dira que le sang a coulé | très rare |
| Aubépine | un seul arbre, au-dessus de la gorge du torrent | très rare (« très fragile ») |

Pas autour de l'Aberu : le **miel rouge** et la **plume d'alcyon** viennent de loin (le continent du Kalifa, les côtes) : on les **achète** ; le **lupin flamboyant**, les **papouilles**, l'**hellebord** attendent leur milieu (Q29) ; le **grès d'Épard** est une roche, pour le mineur.
Les trois plantes du paquetage de départ (arnica, gentiane, millepertuis, M3-1) restent des plantes communes de Geberg (Q31 c) ; leurs composants sont proposés dans `docs/monde/alchimie.md` § Ingrédients proposés. On en posera aussi autour de l'Aberu : arnica et gentiane sur le plateau, millepertuis au bord de la route *(proposé)*.

## 7. Hors champ pour cette fiche

- Ce qu'il y a dans les plantes et ce qu'on en fait : fiche **alchimiste** (suivante de C-7a), puis **cuisinier**.
- Cultiver (un potager, des semis) : avec posséder (C-7b, M10).
- Les parties d'animaux : fiche **chasseur**. Les roches : fiche **mineur**.
- Vendre ses plantes : commerce (C-3).

## Ce que M4 en tirerait (pour le découpage, M4-0)

Dans l'ordre : dessins au sol des six plantes de l'Aberu (fleurie, cueillie, en fruit) ; fiches d'objets par partie (14 objets environ) et icônes ; section `[plantes]`, E Cueillir, choix de la partie, outil, repousse sauvegardée ; plante inconnue et herbier dans le carnet ; qualité et fraîcheur ; séchoir. Chaque étape a son test.
