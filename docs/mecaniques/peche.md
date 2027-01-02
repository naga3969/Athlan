# Pêche (C-7a, validée par la fusion de la PR #66 ; réponse à Q50 le 2026-12-30)

Version : 0.4.0 — 2027-01-02

Troisième fiche de métier de C-7a, après la botanique et l'alchimie. Elle reprend la mécanique décrite par Antoine (INBOX du 2026-12-05) et propose ce qu'il m'a laissé inventer : les espèces, leur rareté, les réglages. La fusion de la PR #66 l'a validée et débloque M4-6 ; les réponses d'Antoine à Q50 y sont appliquées. Tout ce qui n'est pas cité d'Antoine est *(proposé)* ; les chiffres sont des réglages de départ, modifiables en une ligne.

**Ce qu'Antoine a demandé** (INBOX du 2026-12-05, `MECANIQUES.md` § Idées « Pêche ») :
- près de l'eau, canne équipée, **deux pêches** : **au flotteur** et **au leurre** ;
- toujours un **lancer chargé** : Espace maintenu, plus on charge, plus on va loin ;
- au flotteur : **Espace quand le flotteur s'enfonce** ;
- au leurre : on **ramène par appuis sur Espace**, plus ils sont rapprochés, plus on ramène vite ; **si le leurre touche le fond, il casse** ; une **résistance** signale une touche ;
- puis **ferrer** (au moins **3 appuis rapides**) et **ramener** par appuis **sans casser la ligne**, en orientant la canne à gauche ou à droite (flèches ou ZQSD) **à l'opposé du poisson** pour le fatiguer sans trop de tension ;
- les poissons diffèrent selon la **technique**, **rivière ou lac**, **jour ou nuit**, **pluie ou soleil**, la **région** ; **pêcheur** : « poissons selon le lieu, l'heure, le temps qu'il fait, l'appât ».

**Ce qu'Antoine a tranché** (Q50, 2026-12-30) :
- le leurre qui touche le fond : **on perd le leurre**, pas la ligne ;
- au flotteur, le joueur **a le choix** : avec ou sans appât ; les **leurres ne se consomment pas** ;
- l'**ombre** du poisson pendant le combat : oui ;
- le niveau de pêche **ne doit pas trop jouer** : c'est **l'équipement et l'adresse du joueur** qui comptent ; la compétence peut servir à **fabriquer des leurres et préparer des appâts** ;
- les espèces : très bien pour un début, à compléter avec les autres lieux.

Ce qui existe déjà en jeu : la **canne à pêche** (objet tenu en main, « une ligne de crin et un flotteur de liège peint »), la **truite** (nourriture, « à manger dans la journée »), le **grand lac** à l'ouest de l'Aberu avec son **ponton**, sa **barque** et la **cabane du pêcheur** (dont le coffre contient trois truites), le **torrent** qui descend de la gorge au nord, le **casier à poissons** prévu par la fiche inventaire (Q20). Au grand livre : la **truite de verre** des torrents (écailles : Baremis Ȼ 0,5, `docs/monde/alchimie.md`), à pêcher en M4-6.

**En jeu** (M4-6a, D-087) : la canne de noisetier, le lancer, le flotteur, le ferrage en trois appuis (celui de la touche compris) ; vairon, perche et gardon ; l'hameçon nu et le ver, cherché à la houlette sur la rive (six au plus). 

**En jeu** (M4-6b, D-088) : le combat (§ 3.5), la ligne qui casse et se renoue, la truite et la lotte, la mie, la sauterelle et le vairon vif. Ce qui s'est précisé en le codant *(proposé)* :
- la canne penche **en travers de la ligne** : face au lac à gauche ou à droite de l'écran, **haut et bas** la penchent comme on le voit ; gauche et droite marchent aussi, comptées depuis le héros ;
- un poisson ramené au bord **avant d'être fatigué** (moins de 30 % d'endurance) y reste et se débat : sinon un lancer de deux cases se gagnerait en trois appuis ;
- **ferrer** : un quatrième appui dès 700 g, un cinquième dès 2 kg, avec un quart de seconde de plus chacun ;
- **renouer** : Espace au bord de l'eau ; une mèche de crin au départ, d'autres au coffre du palefrenier et à celui du pêcheur, ou 3 piastres chez le palefrenier ; le flotteur de liège n'est pas compté ;
- **R Émietter** un pain dans le sac ; six endroits à **sauterelles** dans les prés, une par jour chacun ;
- la truite ne mord dans le lac qu'à moins de cinq cases d'un torrent qui s'y jette.

Le reste suit, de M4-6c à M4-6e.

## L'idée en une phrase

La pêche est un **geste d'adresse** court et lisible (lancer, attendre ou ramener, ferrer, fatiguer), dont **le choix** fait la richesse : quelle eau, quelle heure, flotteur ou leurre, quel appât. Le débutant prend des perches au ponton à midi ; le pêcheur qui connaît le lac sait qu'à l'aube, au leurre, le long de la rive nord, on lève l'omble.

## 1. Où pêcher

- On pêche **depuis la terre** : une rive, un ponton, une pierre au bord du torrent. La **barque** (pêcher au large) viendra plus tard (§ 8).
- Deux **eaux** comptent pour les espèces, lues dans la carte, sans rien ajouter : **dormante** (`~` : lac, mare) et **courante** (`>` `<` `^` `v` : torrent, rivière). Le lavoir de Crest-Ogel n'est pas une eau de pêche (on y lave).
- La **profondeur** compte pour le leurre et pour certaines espèces : elle se **calcule** par la distance au bord (une case d'eau qui touche la rive est un haut-fond, 1 ; puis 2, 3… jusqu'à 5, le fond du lac), sans nouveau signe dans la carte. Le torrent est toujours peu profond (1 ou 2).
- Des **coins** à poissons *(plus tard)* : une section `[peche]` de la carte pourrait marquer un coin plus riche (le débouché du torrent dans le lac, l'ombre des roseaux). Pas pour M4-6 : les espèces se tirent sur toute l'eau du même type.

## 2. Le matériel

- **La canne** se tient **en main** (comme prévu par la fiche inventaire : c'est l'outil qui a sa mécanique). Canne en main, au bord de l'eau, regard vers l'eau : l'invite dit « Espace Lancer ». La canne porte **un bout de ligne** à la fois :
  - **le flotteur** (liège, fourni avec la canne, ne se perd que si la ligne casse), **avec ou sans appât** (Q50) : à l'hameçon nu, ça mord aussi, mais trois fois moins souvent, et surtout du petit poisson *(proposé)* ;
  - **le leurre** (une cuillère de cuivre, objet `leurre`) : pas d'appât, et il **ressert** autant qu'on veut (Q50) ; il **se perd** seulement s'il touche le fond (Antoine) ou si la ligne casse.
  On change de bout dans le sac : E **Monter** sur un leurre ou sur un appât (l'appât remonte le flotteur). La canne de départ est montée au flotteur, sans appât : on peut pêcher tout de suite.
- **Les appâts** (un par lancer réussi ; un appât **mordu sans être ferré est perdu**, un lancer sans touche le garde) :
  | Appât | D'où il vient | Ce qu'il attire |
  |---|---|---|
  | **ver de terre** | retourner la terre humide avec la **houlette** (E Creuser au bord de l'eau ou au potager), 1 à 3 vers | presque tout au flotteur |
  | **mie de pain** | un **pain de seigle** donne 6 mies (E Émietter dans le sac) | les poissons blancs du lac (gardon, féra) |
  | **sauterelle** | à la main dans les prés, le jour (une invite parmi les fleurs, comme une plante) | la truite, en surface |
  | **vif** (un petit poisson vivant) | un **vairon** pris au flotteur | les carnassiers (brochet, lotte, omble) |
  Les appâts sont des objets (étiquette `appat`) ; le ver et la sauterelle se gâtent en un jour, la mie ne se gâte pas *(simplification)*.
- **La ligne** : quand elle casse, on perd le bout (flotteur et appât, ou leurre) et on la renoue en une minute de jeu, si l'on a du **crin** (une mèche de crin fait cinq nœuds ; le pêcheur et le palefrenier en ont). Sans crin, la canne ne lance plus.
- **C'est l'équipement qui fait les marges** (Q50), pas la compétence *(proposé, les chiffres)* :
  | Pièce | Ordinaire | Meilleure | Ce qu'elle change |
  |---|---|---|---|
  | **canne** | noisetier (au départ) | frêne, puis canne d'artisan | portée du lancer (8, 10, 12 cases) et tension supportée |
  | **ligne** | crin simple | crin tressé | la zone rouge recule d'un quart ; il en faut une pour un brochet |
  | **flotteur** | liège | plume | la touche se lit mieux : 0,8 s, puis 1 s |
  | **leurre** | cuillère de cuivre | cuillère d'argent, mouche | les espèces attirées |
- Le **casier à poissons** (sac spécialisé, Q20) allège les poissons et double leur fraîcheur.

## 3. Le geste

Tout se joue à **Espace** et aux **flèches gauche/droite** (ou Q et D en AZERTY, A et D en QWERTY). Pendant la pêche, le héros **ne marche pas** ; **Échap** ou **E** ramène la ligne et rend la main (sauf poisson ferré : il faut le ramener ou casser). Le temps de jeu continue.

### 3.1 Le lancer (les deux pêches)
- **Espace maintenu** : une jauge se remplit en **1,2 s** et redescend si l'on tient trop (va-et-vient : le bon lancer se lâche au sommet). Relâcher lance **devant le héros**, de **2 à 8 cases** selon la jauge.
- Le flotteur ou le leurre **tombe sur la ligne de visée** : s'il tombe à terre (dans l'herbe, sur un ponton), on le ramène sans rien et sans rien perdre ; dans les arbres ou les roseaux *(plus tard)*, on peut s'accrocher.
- On voit le point de chute (un rond dans l'eau). Le bruit et les ronds font fuir les poissons **2 secondes**.

### 3.2 Au flotteur : attendre
- Le flotteur dérive doucement (au torrent, il descend le courant, et on relance plus souvent).
- **Fausses touches** : le flotteur **frémit** (un poisson goûte). Ferrer sur un frémissement fait fuir le poisson et coûte l'appât.
- **La touche** : le flotteur **s'enfonce** (Antoine) ; il reste sous l'eau **0,8 s** (fenêtre de base). Le premier Espace dans la fenêtre ouvre le **ferrage**.
- Attente moyenne avant une touche : **10 à 40 secondes réelles** selon l'eau, l'heure et l'appât (§ 4) ; rien au bout d'une minute et demie : le poisson n'est pas là, essayer ailleurs ou autre chose.

### 3.3 Au leurre : ramener
- Une fois le leurre à l'eau, il **coule** tant qu'on ne ramène pas (une case de profondeur toutes les **1,5 s**). Chaque appui sur **Espace** le ramène d'un bout et le **remonte** ; **plus les appuis sont rapprochés, plus il va vite** (Antoine) et plus il nage haut.
- Une petite **jauge de profondeur** à côté de la ligne montre où nage le leurre par rapport au fond (calculé, § 1). S'il **touche le fond**, il **s'accroche et casse** (Antoine) : on perd **le leurre seul** (Q50) ; la ligne reste.
- **La touche** : une **résistance** (Antoine) : la canne plie d'un coup, la ligne se tend, la manette vibre si l'on en a une. Fenêtre **0,6 s**.
- Les poissons de fond (lotte, omble) se prennent au leurre **qui frôle le fond** : c'est le risque à prendre.

### 3.4 Ferrer
- **Au moins 3 appuis rapides** sur Espace (Antoine), **dans la seconde** qui suit la touche. Raté : le poisson se décroche (l'appât est perdu).
- Un **gros** poisson demande **un appui de plus** par palier de taille (§ 5) : 3 pour une perche, 4 pour une belle truite, 5 pour un brochet.

### 3.5 Ramener sans casser
- Le poisson ferré **tire** à gauche ou à droite, en changeant de côté de temps en temps (toutes les **1 à 4 s** selon l'espèce). On le voit : une **ombre** dans l'eau au bout de la ligne, et la ligne qui part de son côté.
- On **oriente la canne** avec gauche/droite : **à l'opposé du poisson** (Antoine), il se **fatigue vite** ; du même côté, il se fatigue à peine ; canne droite, entre les deux.
- **Espace** ramène la ligne d'un bout, mais **monte la tension** ; ne rien faire laisse la tension **retomber**, et le poisson regagne un peu de ligne.
- Une **jauge de tension** (verte, jaune, rouge) : un poisson **qui rue** (au changement de côté, ou quand il n'est pas fatigué) la fait bondir ; au rouge plus d'une demi-seconde, **la ligne casse** (Antoine : « sans casser la ligne »).
- Le poisson a une **endurance** ; fatigué, il ne tire presque plus et se ramène facilement. Ligne ramenée jusqu'au bord : **pris**, annonce « Une truite (belle) », l'objet va dans le sac (ou le casier).
- Durée visée d'un combat : **5 s** pour une perche, **15 à 25 s** pour un brochet.

## 4. Les poissons de Geberg

Geberg : lacs froids et clairs, torrents purs (`docs/monde/regions.md`). Les espèces sont des poissons **vrais** des lacs alpins, plus la **truite de verre** du grand livre ; une seule est inventée, le **vieux brochet** (un poisson qu'on ne prend qu'une fois). Tout le tableau est *(proposé)*, sauf la truite de verre (canon, Q43).

| Espèce | Eau | Technique et appât | Quand | Rareté | Taille (kg) | Combat | Valeur (frais, ordinaire) |
|---|---|---|---|---|---|---|---|
| **Vairon** | torrent, bords du lac | flotteur, ver ou mie | jour | très commun | 0,02 | nul (pris au ferrage) | 1 piastre ; surtout un **vif** |
| **Perche** | lac, près des pontons et des roseaux | flotteur (ver), leurre | jour | commune | 0,1 – 0,6 | faible | 4 piastres |
| **Gardon** | lac | flotteur (mie, ver) | jour | commun | 0,1 – 0,4 | faible | 3 piastres |
| **Truite** (fario) | torrent ; débouché du torrent dans le lac | flotteur (ver, sauterelle), leurre | aube, crépuscule ; jour par temps couvert | commune au torrent | 0,2 – 1,5 | vif, change souvent de côté | 8 piastres (déjà en jeu) |
| **Féra** | lac, au large (5 cases et plus) | flotteur (mie, ver) | matin | peu commune | 0,3 – 1 | moyen | 10 piastres |
| **Omble chevalier** | lac, profond (fond 4 et 5) | leurre près du fond, vif | aube, crépuscule | peu commune | 0,5 – 2 | moyen, plonge | 1 denier |
| **Lotte** | lac, au fond | flotteur (ver, vif) | **nuit** seulement | peu commune | 0,5 – 2 | lourd, lent | 14 piastres |
| **Brochet** | lac, roseaux | leurre, vif | jour, crépuscule | rare | 1 – 6 | fort, longues rues | 1 denier 8 piastres |
| **Truite de verre** | torrent, eaux les plus pures (le haut de la gorge) | leurre seulement, petit et vif | toute l'année, mieux au printemps (canon) ; jour | **rare** (canon) | 0,1 – 0,3 | très vif | 1 liard ; **écailles** : Baremis Ȼ 0,5 (canon) |
| **Le vieux brochet** *(inventé)* | grand lac, roseaux de la rive ouest | leurre ou vif | crépuscule | **unique** | 12 | très fort : il casse une ligne ordinaire | 2 liards, et une histoire : les pêcheurs le racontent depuis vingt ans |

- **Rareté** et **chance** : à chaque touche, le jeu tire l'espèce parmi celles qui conviennent à l'eau, à l'heure, à la technique et à l'appât, avec des poids : très commun 40, commun 25, peu commun 10, rare 3. Un mauvais appât ne rend pas une espèce impossible, il la rend dix fois plus rare (on peut prendre une truite à la mie, par chance).
- **Le temps qu'il fait** (« pluie ou soleil », Antoine) : le jeu **n'a pas encore de météo** (MECANIQUES.md, M2 : « hors champ ») ; la colonne « Quand » garde la place : par **temps couvert ou de pluie**, la truite et le brochet mordent aussi en plein jour, et les touches viennent plus vite. Codé avec la météo, pas avant.
- **Les saisons** : comme pour les plantes, le jeu est toujours à la fin du printemps (`botanique.md` § 1) ; la truite de verre y est donc « au mieux ».
- **La région** : ces espèces sont celles de Geberg. Les autres duchés auront les leurs (les côtes d'Ulten, `duches.md` : pêche en mer), avec la fiche de la région.
- **Le vieux brochet** : une seule touche possible par soirée, et seulement avec une **ligne de crin tressé** *(sinon, une rue au bout de la ligne et elle casse : on sait qu'il est là)*. Pris, il ne revient pas (sauvegardé) ; il peut ouvrir une petite quête chez le pêcheur.
- **Composants** : les poissons sont des ingrédients d'**eau** (`alchimie.md`, règle pour inventer) ; seule la truite de verre en a au grand livre. Je n'en invente pas ici : à faire dans une séance d'invention (piste W) si l'alchimie en a besoin.

## 5. La compétence Pêche

Même règle que les autres (C-1 : jet de 1 à 100 sous compétence + caractéristique − 10 × difficulté ; en attendant C-1, Pêche vaut **30** et les caractéristiques 0, comme pour la botanique). Antoine (Q50) : le niveau de pêche ne doit pas trop jouer ; ce sont **l'équipement et l'adresse du joueur** qui comptent. La compétence ne change donc **ni la fenêtre de touche, ni la tension, ni la taille des prises** : un débutant habile et bien équipé pêche comme un maître. Elle sert à **préparer** *(proposé, le détail)* :
- **Fabriquer des leurres** (Pêche + **Dextérité**) : une cuillère dans un bout de cuivre, une mouche avec du crin et une plume ; la compétence ouvre les modèles plus difficiles et décide de la qualité, donc de l'attrait.
- **Préparer des appâts** (Pêche + **Intelligence**) : une pâte de mie et de miel, un ver gardé frais plus longtemps, un appât fait pour une espèce.
- **Monter une ligne** : tresser le crin.
- **La taille** d'une prise se tire dans la fourchette de l'espèce, sans la compétence ; un meilleur leurre la pousse un peu. La **qualité** d'un poisson (cinq paliers, comme les plantes) se lit sur sa taille : un brochet de 5 kg est « beau ».
- **L'ombre** du poisson se voit **pendant le combat**, pour tout le monde ; avant la touche, on ne voit rien : on lit l'eau *(proposé : je la réservais à une haute compétence, qui ne joue plus)*.
- **Apprendre** : en fabriquant, et auprès du **pêcheur** de la cabane (§ 7). Ce qu'on sait des poissons s'écrit au **grand livre de la faune aquatique** (`grands-livres.md` § 2, *proposé*).

## 6. Le poisson pris

- C'est un **objet** ordinaire (fiche dans `game/objets/nourriture.txt`, étiquette `poisson`), une fiche par espèce, avec sa **taille** comme qualité (paliers) et son **poids** réel (deux truites de tailles différentes ne s'empilent pas, comme les plantes de qualités différentes).
- **Fraîcheur** : un poisson frais se gâte en **1 jour de jeu** (« à manger dans la journée », la fiche de la truite), deux dans le **casier à poissons**. Gâté, il ne se mange plus sans risque et ne vaut plus rien *(le risque attend la santé, C-4)*.
- **Le garder** : le **fumer** (au fumoir de la cabane du pêcheur, une nuit, comme le séchoir à herbes) ou le **saler** (avec du sel blond, `alchimie.md`) : il se garde alors indéfiniment. Fumoir et salaison viennent avec la fiche **cuisinier** ; M4-6 n'a que le poisson frais.
- **Le préparer** : écailler, vider, lever les filets : fiche **cuisinier**. Les **écailles** de la truite de verre se prennent au couteau dans le sac (E Écailler), comme une partie d'ingrédient.

## 7. Le pêcheur de la cabane

La cabane du pêcheur existe (bâtiment, coffre « pêcheur »), pas encore son habitant. *(proposé)* Un PNJ, **le pêcheur**, avec son emploi du temps (au ponton à l'aube, à la cabane le jour, au fumoir le soir) :
- il **vend** des leurres, du crin, des vers, un casier à poissons ;
- il **achète** le poisson frais (en attendant le commerce, C-3, et la vente de M4-9) ;
- il **enseigne** : une leçon par jour contre quelques piastres (une chance d'apprendre, comme la leçon de l'alchimiste) ; et il **raconte** ce qui mord, où et quand, une ligne de dialogue par espèce (« L'omble ? Au fond, à l'aube, et il faut sentir la pierre au bout du leurre. ») : c'est ainsi qu'on apprend la colonne « Quand » sans lire de tableau ;
- il connaît le **vieux brochet**.
Son nom et son caractère attendent la partie « vie » (Q18) : « le pêcheur » en attendant.

## 8. Hors champ pour cette fiche

- **La barque** (pêcher au large, traverser) et la **pêche au filet** ou à la **nasse** (écrevisses) : plus tard, avec les grandes cartes (M8).
- **La météo** et **les saisons** : la fiche garde leur place (§ 4) ; codées avec elles.
- **Cuisiner, fumer, saler** : fiche **cuisinier** (M4-8).
- **Vendre** : M4-9, puis le commerce (C-3).
- La pêche **en mer** (Ulten, les côtes) : avec les régions concernées.
- Les **Gardiens des Eaux** (`regions.md` § Geberg) veillent sur les lacs et sources sacrés : pêcher dans une source sacrée pourrait être **interdit** (réputation, C-2). Une idée à garder, pas pour M4.

## Ce que M4 en tirerait (pour le découpage de M4-6)

Dans l'ordre, chaque étape avec son test :
1. **M4-6a Lancer et flotteur** : canne en main, invite au bord de l'eau, jauge du lancer, point de chute, flotteur qui dérive, frémissements et touche, ferrage à 3 appuis ; espèces simples (vairon, perche, gardon) ; hameçon nu ou ver de terre à la houlette ; capture d'une prise.
2. **M4-6b Ramener** : tension, côté du poisson, orientation de la canne, endurance, ligne qui casse, crin ; truite et lotte (la nuit).
3. **M4-6c Le leurre** : profondeur calculée, leurre qui coule et casse au fond, cadence des appuis ; omble, brochet, truite de verre (écailles).
4. **M4-6d Le pêcheur** : PNJ, meilleures cannes et lignes, fabriquer leurres et appâts, emploi du temps, dialogue (leçons, conseils, vente des leurres et du crin, achat du poisson) ; le vieux brochet.
Dessins : canne en main (lancer, ramener), flotteur, leurre, ronds dans l'eau, ombre du poisson, jauges ; icônes de neuf poissons, du leurre, des appâts et du crin ; le pêcheur.
