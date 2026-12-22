# Le grand livre des ingrédients

Version : 0.4.0 — 2026-12-22

Les ingrédients de l'alchimie et ce qu'ils contiennent, structurés à partir du « grand livre des ingrédients d'alchimie » d'Antoine. Règle du canon : voir `README.md`. Tout ce qui est écrit ici sans marque vient de la note ; ce que j'en déduis ou ajoute est marqué *(proposé)*.
Sources : `notes/alchemie` (2026-12-07) ; `notes/Alchimie - Tableau des composant.xlsx` (2026-12-17, le tableau des composants) ; réponses d'Antoine à Q29 à Q33 (`QUESTIONS.md`, 2026-12-11 et 2026-12-17).

## Comment lire une fiche

- Un **ingrédient** (plante, champignon, roche, produit animal) se divise en **parties** (fleur, feuille, fruit, racine, sève, tige, plume, miel…), ou se prend **tout entier** (les champignons).
- Chaque partie contient un ou plusieurs **composants**, chacun à une **concentration notée en Ȼ** (ex. « Soladune Ȼ 1 ») (Q30 : « c'est la concentration »).
- Un composant a des **effets différents selon sa concentration** (Q30) : le tableau d'Antoine donne, pour certains, les **seuils** en Ȼ à partir desquels un effet apparaît (§ Les composants). On peut l'extraire, le concentrer, en combiner (`docs/mecaniques/alchimiste.md`).
- Chaque composant a un **élément** (feu, eau, air, terre, lumière, obscurité ou ombre) ; pour l'instant, **cela ne sert à rien** : Antoine a plusieurs pistes mais n'est pas encore décidé (Q38, 2026-12-18). On garde l'élément dans le tableau, sans règle qui en dépende.
- **Milieu** et **saison** disent où et quand on le trouve ; ils serviront à la botanique (`docs/mecaniques/botanique.md`).

## Flore

### Aubépine
Arbre **très fragile et rare**, aux nombreuses propriétés très recherchées, dont sa substance le **Lumel**, qui **permet de se téléporter au pied de l'arbre**.
- **Milieu** : surtout les régions tempérées et montagneuses.
- **Saison** : fleurit à la fin du printemps ; donne des fruits tout l'été.

| Partie | Composants |
|---|---|
| fleur | Soladune Ȼ 1 · Lumel Ȼ 0,25 · Phillipenne Ȼ 0,5 |
| feuille | Soladune Ȼ 0,5 |
| fruit | Phillipenne Ȼ 0,5 · Malerne Ȼ 0,25 |

### Muguet
Plante de la zone tempérée, surtout **au sein des forêts et des clairières**. Outre ses propriétés médicinales, elle est surtout connue parce qu'elle **porte chance**.

| Partie | Composants |
|---|---|
| fleur | Maillilis Ȼ 0,5 · Alcyne Ȼ 0,25 |
| feuille | Alcyne Ȼ 1 |

### Belladone
Plante de **1,5 à 2 m**, des **clairières et des lisières de forêt humide** ; zones tempérées, montagnardes, et quelquefois continentales.
- **Saison** : fleur et fruit cohabitent généralement ; floraison du début du printemps à la fin de l'été ; fruits de la mi-printemps à la mi-automne.
- **Usages connus** : le fruit est **très toxique** (vingt suffisent à tuer un homme ; assez concentré dans une potion, quelques gouttes peuvent suffire). Réduit en pâte et appliqué sur la paupière, il permet de **voir dans le noir**.

| Partie | Composants |
|---|---|
| fruit | Phillipenne Ȼ 1 · Varbulle Ȼ 1 |
| fleur | Phillipenne Ȼ 0,2 |
| racine | Phillipenne Ȼ 0,25 (écrit « Phillienne » dans la note : le même composant, Q29) · Varbulle Ȼ 1 |

### Bruyère de Fernouille
Tiges jusqu'à **30 cm**, très reconnaissable à ses **fleurs bleu très foncé** ; elle couvre généralement de **grandes surfaces de plusieurs mètres carrés**.
- **Milieu** : les plaines, ou les bois de conifères très dégagés.
- **Nom** : Fernouille est un nom propre (Q29).
- **Usages connus** : antiseptique puissant, qui permet aussi une cicatrisation rapide, notamment mise en pâte.

| Partie | Composants |
|---|---|
| tige et feuille | Meloune Ȼ 0,5 |

### Lupin flamboyant
Arbuste jusqu'à **2 m de haut**, aux fleurs qui passent de l'**orangé-jaune à la base au rouge à l'extrémité**. Nom retenu : « lupin » (Q29). C'est bien un **arbuste** (Q32 : le « champi » de la réponse à Q29 était une erreur).

| Partie | Composants |
|---|---|
| fleur | Ignias Ȼ 0,5 |
| sève | Ignias Ȼ 1 · Indurnette Ȼ 0,05 |

### Hellebord
Nom seul, sans description ni composant pour l'instant. Un nom d'Antoine, « potentiellement » inspiré de l'hellébore (Q32) : on garde « Hellebord ».

### Papouilles
Plante aux **grandes feuilles qui forment chacune un petit bassin d'eau**. Elle vit en **symbiose avec une espèce de grenouille dite « jardinier »**, qui prend soin de la plante en échange d'un écosystème. Pas encore de composants.

## Champignons (« fongique »)

### Pied de veuf
Champignon **très rare**, trouvable **tout l'été et l'automne** dans les **forêts tempérées**. Il permet de fabriquer un **poison fort**. La légende dit qu'il **pousse là où du sang a été versé**. Il faut être très précautionneux en le ramassant : son poison est très puissant, **mortel s'il entre en contact avec une coupure**.

| Partie | Composants |
|---|---|
| tout | Epharimine Ȼ 1 |

### Forelle à tête bleue
Champignon (confirmé, Q29). Pousse dans les **clairières, les prés et les lisières de forêt**.

| Partie | Composants |
|---|---|
| tout | Suterne Ȼ 1 |

## Roches

### Grès d'Épard
Nom seul pour l'instant. **Épard est un lieu** (Q29), d'où la majuscule.

## Faune

### Miel rouge
Produit par les **abeilles rouges du nord du continent du Kalifa**. **Cicatrisant très puissant**, il a aussi des **vertus d'antidote** contre nombre de poisons.

| Partie | Composants |
|---|---|
| miel | Meloune Ȼ 1 · Belara Ȼ 1 |

### Plume d'alcyon
L'**alcyon** est un oiseau très rare qui vit sur les côtes et en mer ; il fait son nid sur la mer.

La note lui donnait du **Lumel** (Ȼ 1) ; Antoine a précisé que c'était une erreur : **le Lumel ne se trouve que dans l'aubépine** (Q32). La plume n'a donc pas encore de composant.

## Ingrédients proposés *(proposé)*

Antoine (Q31 c) : « il reste encore beaucoup de choses à inventer ; ce sont des exemples, on peut rajouter des composants et inventer d'autres ingrédients à volonté, avec leurs composants et leurs effets ». Les trois plantes du paquetage de départ (M3-1) restent des plantes **communes** de Geberg et reçoivent ici des composants. Les trois composants qu'ils reçoivent (Arnide, Amérine, Pertuisine) sont inventés et restent *(proposés)* : ils ne sont pas dans le tableau d'Antoine.

### Arnica *(proposé)*
Fleur jaune des **prés d'altitude** ; les anciens en frottent les coups et les foulures (texte de l'objet, M3-1).
- **Saison** : fleurit en été. **Rareté** : commune au-dessus des derniers villages.

| Partie | Composants |
|---|---|
| fleur | Arnide Ȼ 1 · Meloune Ȼ 0,25 |

### Gentiane *(proposé)*
Petites trompettes d'un **bleu profond**, au-dessus des derniers mélèzes (texte de l'objet, M3-1).
- **Saison** : fleurit à la fin du printemps. **Rareté** : peu commune ; la racine, longue, est le trésor des herboristes.

| Partie | Composants |
|---|---|
| fleur | Soladune Ȼ 0,25 |
| racine | Amérine Ȼ 1 |

### Millepertuis *(proposé)*
Grappes de fleurs jaunes aux feuilles piquées de points clairs (texte de l'objet, M3-1) ; **bords de chemins, friches, prés secs**.
- **Saison** : fleurit au cœur de l'été. **Rareté** : commune.

| Partie | Composants |
|---|---|
| fleur | Pertuisine Ȼ 0,5 · Meloune Ȼ 0,25 |
| feuille | Pertuisine Ȼ 0,25 |

## Les composants

Source : `notes/Alchimie - Tableau des composant.xlsx` (2026-12-17), « un début à travailler, à compléter et à adapter » (Antoine, Q32). L'orthographe est corrigée (accents, accords), les noms sont mis avec une majuscule ; « poisson » dans le tableau se lit « poison » (Belara, Albina). Les **seuils** sont ceux du tableau : à partir de cette concentration, l'effet apparaît, et **le plus haut seuil atteint remplace ceux d'en dessous** (Antoine, Q38) ; une mécanique pour cumuler les effets viendra peut-être plus tard. « Niv. » est le niveau d'un mal ou d'un soin (dégâts niv. 1, poison niv. 2) : son échelle attend le combat (C-4).

### Composants à seuils

| Composant | Élément | Usage | Description | Seuils |
|---|---|---|---|---|
| Acide Deratique | feu | dissolution | Substance dangereuse, qui provoque de graves dégâts sur les tissus ; concentrée, elle peut dissoudre presque tous les matériaux. | Ȼ 0,5 : mort à l'ingestion, odeur très forte · Ȼ 3,7 : dissout les métaux |
| Acide glanique | eau | dissolution | Substance inoffensive au goût acidulé. | Ȼ 1 : on en sent le goût · Ȼ 3,5 : détachant efficace ; dégâts à l'ingestion niv. 1 |
| Acide Salemique | air | dissolution | Peut provoquer des brûlures quand il est concentré. | Ȼ 1 : dégâts à l'ingestion niv. 2 ; dissout les tissus · Ȼ 2,4 : dégâts au toucher niv. 1 ; rend aveugle |
| Alcyne | lumière | remède des maux internes | Très utile en médecine : soigne de nombreux maux internes (estomac, muscles, tête) ; c'est aussi un fortifiant. | Ȼ 2,3 : soigne les douleurs internes (coups, hématomes…) niv. 1 · Ȼ 3,1 : niv. 2 |
| Belara | air | remède, antidote | Utilisée en médecine contre certaines maladies et poisons ; elle sollicite toutes les défenses du corps et fatigue, selon sa concentration. | Ȼ 1,7 : purge les poisons niv. 1 ingérés depuis peu · Ȼ 2,3 : purge les poisons niv. 2 ; baisse toutes les caractéristiques niv. 3 · Ȼ 2,4 : purge les poisons niv. 2 ; plonge dans le coma |
| Débrumel | feu | amélioration | Augmente la concentration, donc l'intelligence et la sagesse. | Ȼ 0,5 : mémoire et réflexion niv. 1 · Ȼ 0,7 : rend paranoïaque · Ȼ 1 : hallucinations |
| Ignias | feu | flamboiement, excitant | Inflammable ; c'est aussi un très fort excitant. | Ȼ 1,4 : annule les effets de la fatigue · Ȼ 2,3 : inflammable ; annule les effets de la fatigue |
| Sermocepte | — | amélioration | Surtout une drogue ; bien dosée, elle développe l'inspiration et l'éloquence : charisme et toute capacité de création. | Ȼ 1,1 : charisme niv. 1 · Ȼ 1,2 : rend ivre |
| Virganilon | terre | engrais | Fait croître vite les plantes, mais les fait vieillir avant l'heure mêlée à des éléments magiques. | Ȼ 0,3 : fait pousser la pilosité · Ȼ 2,7 : fait pousser les plantes niv. 1 · Ȼ 4,7 : niv. 2 |

### Composants à un seul effet (« à Ȼ 1 » quand le tableau le dit)

| Composant | Élément | Usage | Effet |
|---|---|---|---|
| Albina | lumière | détection des poisons | se colore en rouge au contact des poisons |
| Archistite | feu | — | ajoute un goût sucré |
| Areltan | — | amélioration | améliore un peu toutes les caractéristiques |
| Aurisalt | air | — | neutralise toutes les odeurs |
| Baremis | eau | dissimulation | rend la peau ou les objets légèrement translucides, ce qui aide à passer inaperçu |
| Caeli | air | légèreté | rend les choses très légères |
| Caldrine | feu | réchauffement | réchauffe aussitôt le corps ou un liquide ; utile contre le froid |
| Cholome | air | — | augmente la température au contact de l'air |
| Cladone | eau | nettoyage | nettoie et stérilise toute surface ou plaie, même sans eau claire |
| Elaman | lumière | purification | purifie l'eau de toute impureté |
| Epharimine | — | poison par contact interne | poison par ingestion ou au contact du sang : arrêt du cœur au bout de 30 minutes |
| Féruline | terre | solidification | durcit les matières molles (argile, tissu) |
| Indurnette | feu | explosion | instable et explosive ; sa cendre a des effets énergisants (« Indurenette » dans le tableau ; Antoine retient Indurnette, Q38) |
| Libron | terre | altération des sens | rend sourd |
| Livé | eau | changement de température | baisse la température au contact de l'air |
| Lumel | air | — | à Ȼ 1, **téléporte là où la substance a été créée** ; ne se trouve que dans l'aubépine (Q32) |
| Lumini | lumière | catalyseur de lumière | — |
| Maillilis | — | — | donne de la chance : à Ȼ 1, **permet de relancer un prochain jet** |
| Malerne | — | altération magique | bloque la magie en l'absorbant |
| Meloune | — | remède cicatrisant | soigne les plaies ouvertes, évite les infections, cicatrise |
| Obscuranti | obs. | catalyseur d'obs. | — |
| Phillipenne | obs. | poison par ingestion | mort par apoplexie deux à trois jours après l'ingestion ; premiers symptômes au bout de 4 à 6 heures (« philipenne » dans le tableau ; « Phillipenne » retenu, Q29) |
| Potensia | — | amélioration | augmente la concentration, donc la force et la constitution |
| Rasbau | ombre | pigmentation | pigmente en sombre les membranes et les tissus |
| Silliane | air | apaisement | calme les émotions fortes et aide à se concentrer ; augmente la dextérité et la sagesse |
| Soladune | eau | sédatif | sédatif puissant : à Ȼ 1, fait dormir |
| Spesentine | — | altération de l'apparence | change l'apparence des objets, voire des êtres vivants |
| Suterne | terre | altération magique | devient lumineuse au contact de la magie ; augmente la magie de qui l'ingère |
| Tacitine | terre | — | rend insensible à la douleur |
| Valherbe | eau | — | au contact de l'eau, crée une déflagration d'air, un souffle |
| Varbulle | — | vision nocturne | permet aux yeux de voir dans le noir ; leur donne une brillance |
| Virelle | air | allègement | réduit la fatigue des muscles pendant une heure |
| Viscidite | terre | piégeage | rend les surfaces collantes |
| Yenouki | air | — | filtre d'amour |

### Où on les trouve

Treize des quarante-trois composants du tableau ont déjà un ingrédient (les fiches plus haut) : Alcyne, Belara, Epharimine, Ignias, Indurnette, Lumel, Maillilis, Malerne, Meloune, Phillipenne, Soladune, Suterne, Varbulle. Les **trente autres n'avaient pas d'ingrédient** : la séance d'invention W-9 leur en propose au moins un chacun (trente-trois ingrédients, dont trente de Geberg), dans une fiche à part, **`ingredients-proposes.md`**, tout entière *(proposée)* ; ce qu'Antoine en valide passera ici (Q43).

| Composant | Où on le trouve |
|---|---|
| Alcyne | muguet (fleur Ȼ 0,25, feuille Ȼ 1) |
| Belara | miel rouge (Ȼ 1) |
| Epharimine | pied de veuf (tout, Ȼ 1) |
| Ignias | lupin flamboyant (fleur Ȼ 0,5, sève Ȼ 1) |
| Indurnette | lupin flamboyant (sève Ȼ 0,05) |
| Lumel | aubépine (fleur Ȼ 0,25) |
| Maillilis | muguet (fleur Ȼ 0,5) |
| Malerne | aubépine (fruit Ȼ 0,25) |
| Meloune | bruyère de Fernouille (Ȼ 0,5), miel rouge (Ȼ 1) |
| Phillipenne | aubépine (fleur, fruit Ȼ 0,5), belladone (fruit Ȼ 1, fleur Ȼ 0,2, racine Ȼ 0,25) |
| Soladune | aubépine (fleur Ȼ 1, feuille Ȼ 0,5) |
| Suterne | forelle à tête bleue (tout, Ȼ 1) |
| Varbulle | belladone (fruit Ȼ 1, racine Ȼ 1) |
| Amérine, Arnide, Pertuisine *(proposés)* | gentiane, arnica, millepertuis (§ Ingrédients proposés) |
| les trente autres *(proposés, W-9)* | `ingredients-proposes.md` § Les trente composants et leurs sources |

**Ce que le tableau change aux ingrédients** : la belladone tue par sa **Phillipenne** (mort lente, deux à trois jours) et fait voir la nuit par sa **Varbulle** ; l'aubépine, à cause de sa Phillipenne, est elle aussi un peu toxique ; le muguet ne soigne qu'une fois son Alcyne concentrée (seuil Ȼ 2,3, la feuille en a Ȼ 1). Les effets que j'avais déduits (fiche du 2026-12-11) sont remplacés par ceux du tableau.

## Ce qui reste à savoir (questions à Antoine)

- **En attente d'Antoine** (Q38, 2026-12-18) : le rôle des éléments (et donc si « obs. » et « ombre » sont la même chose) et des catalyseurs (Lumini, Obscuranti) ; une mécanique qui permettrait de cumuler les effets de plusieurs seuils. Rien n'en dépend avant les réactions.
- Le **continent du Kalifa** est hors de l'Empire : le miel rouge et la plume d'alcyon (oiseau des côtes) sont des ingrédients **importés** à Geberg, qu'on achète plutôt qu'on ne récolte.
