# L'alchimie en trois phases (C-10, validée par la fusion de la PR #68 ; retours d'Antoine le 2026-12-30)

Version : 0.2.0 — 2026-12-30

Refonte de la fiche `alchimiste.md`, demandée par Antoine (INBOX du 2026-12-30). **Cette fiche décrit le jeu tel qu'il est** pour les gestes, les bases et les effets (M4-12a à M4-12c codées ; reste la conjonction, § 5, M4-12d) ; elle remplace les § 2, 3 et 7 d'`alchimiste.md`, qui garde le reste (connaître, compétence). Les chiffres restent des réglages de départ, modifiables en une ligne.

**Ce qu'Antoine a demandé** :
- un ingrédient a plusieurs composants ; **trois phases** : on **réduit** l'ingrédient (au pilon, « ou autre ? ») en un **extrait** ; on **travaille** l'extrait ; on le **met en base** ;
- **trois bases** : la **graisse** donne une **pâte**, à appliquer **sur la peau** ; le **liquide**, une **potion**, à **boire** ; l'**huile**, une **huile**, à appliquer **sur des objets** ;
- plusieurs sortes de graisse, de liquide et d'huile, avec leur effet, notamment **sur le temps** (« beurre de coco ou graisse de mouton par exemple ») ;
- travailler un extrait demande du **matériel spécial** (un alambic pour distiller) : parfois, on n'a pas le choix et on passe **du pilon à la potion** ;
- **distiller** sépare le composant le plus fort du reste : on se retrouve **avec deux** préparations ; une action **à nommer** **détruit** le plus fort pour ne garder que les plus faibles, et peut se répéter ; **mélanger** réunit deux préparations, leurs composants et leurs effets ; **fusionner**, à nommer aussi, tire de deux composants un troisième, « seulement si c'est possible et prévu par les composants, sinon ne donne rien » ;
- un composant n'a **pas le même effet selon la base** : un poison bu empoisonne, en huile sur une épée il fait des dégâts de poison ; parfois il ne fait **rien** : la Varbulle n'agit **qu'en pâte**, sur les yeux.

**Ce qu'il a précisé en la relisant** (fiche corrigée et INBOX, 2026-12-30) :
- la **force** d'une base multiplie la **concentration**, pas l'effet : c'est bien la règle du § 3 ;
- la **Malerne en pâte** protège en partie des attaques magiques (§ 4) ;
- les **effets des composants** restent tels quels pour l'instant, mais il faudra les **traduire en gameplay** : « cela reste très jeu de rôle, mais difficilement codable » (C-11) ;
- le **matériel** : sur soi, le minimum ; pour tout faire, un **établi d'alchimie**, ou un **campement** où l'on sort tous ses ustensiles, avec un feu (§ 2 bis).

## Ce que j'en pense

C'est mieux que ce qui est en jeu, pour trois raisons :
- **Une seule question par phase** : qu'est-ce que je prends ? qu'est-ce que je garde ? à quoi ça va servir ? Aujourd'hui, piler décide déjà qu'on aura une pâte.
- **La base devient un choix** : la même belladone fait voir la nuit, empoisonne une coupe ou enduit une lame.
- **Le débutant n'est jamais bloqué** : un mortier et un peu de saindoux suffisent pour une première pâte.

Deux points à surveiller :
- **Il manque un geste à ta liste : concentrer.** Beaucoup de seuils dépassent ce que contient une plante crue : l'Alcyne soigne à Ȼ 2,3, et la feuille de muguet en a Ȼ 1. Sans concentrer, ces effets seraient hors d'atteinte. Je propose de garder ce geste, qui existe déjà (aujourd'hui « Réduire »).
- **Trois effets par composant, c'est beaucoup de cases** (46 × 3). Je les propose toutes au § 4 ; le jeu ne jouera d'abord que celles dont le système existe.

## 1. Réduire l'ingrédient → un extrait

Un **extrait** porte les composants de la plante et ne sert pas tel quel. Trois façons :

| Geste | Sur quoi | Ce qu'il donne | Temps | Pourquoi l'ajouter |
|---|---|---|---|---|
| **Piler** (mortier) | tout | 1 dose, tous les composants, sans perte | 10 min | le geste de base : tout passe, le bon et le mauvais |
| **Macérer** (chaudron, sur un feu : à l'établi) | plantes, champignons | 1 dose ×0,8 ; les **traces** (Ȼ 0,25 et moins au grand livre) restent dans la plante | une nuit | un premier tri sans alambic : la racine de belladone y laisse sa Phillipenne. On paie en temps et en force |
| **Presser** (linge) | fruits, baies, sèves | 2 doses ×0,6 | 10 min | la quantité plutôt que la force : utile quand la plante est déjà bien au-dessus du seuil |

## 2. Travailler l'extrait

| Geste | Matériel | Entrée → sortie | Temps |
|---|---|---|---|
| **Mélanger** | trousse | 1 dose de chacun → 2 doses, à la moyenne (règle actuelle) | 5 min |
| **Distiller** | alambic (établi) | 1 dose → **deux extraits** : le plus fort seul, ×0,5 à ×0,9 selon la compétence (×0,6 au début) ; le reste ×0,7 | 2 h |
| **Calciner** | creuset, sur un feu (établi) | 1 dose → 1 dose **sans son composant le plus fort**, détruit ; les autres intacts ; se répète | 30 min |
| **Concentrer** | chaudron, sur un feu (établi) | 2 doses → 1, ×2 moins 10 % (l'actuel « Réduire ») | 1 h |
| **Conjoindre** *(M4-12d)* | creuset avec condenseur (établi) | 1 dose qui contient deux composants faits l'un pour l'autre → un troisième (§ 5) | 2 h |

- **Calciner** est le nom que je propose pour ton action sans nom : c'est la première opération des alchimistes, réduire par le feu. **Conjoindre** (la *conjonction*) est leur mot pour unir deux corps en un troisième ; « coaguler » irait aussi.
- **Distiller ou calciner ?** Distiller garde les deux moitiés, mais chacune perd de sa force, et il faut un alambic. Calciner perd le plus fort pour de bon et garde le reste intact, quatre fois plus vite.
- **À égalité** (le fruit de belladone, Varbulle Ȼ 1 et Phillipenne Ȼ 1), distiller ne sépare rien, comme aujourd'hui ; calciner détruirait les deux.
- **Deux gestes disparaissent** : **décanter**, qui faisait la même chose que distiller en moins bien ; **diluer**, que la mise en base remplace (§ 3).

## 2 bis. Où, et avec quoi

D'après la liste d'Antoine (INBOX du 2026-12-30) :

| Ustensile | Geste | Sur soi (trousse) | Établi, ou campement *(plus tard)* |
|---|---|---|---|
| pilon et mortier | piler | oui | oui |
| linge | presser | oui | oui |
| fioles et pots | mélanger, mettre en base | oui | oui |
| chaudron et feu | macérer, concentrer | — | oui |
| alambic | distiller | — | oui |
| creuset | calciner | — | oui |
| creuset avec condenseur | conjoindre | — | oui |

- **Le minimum sur soi** mène d'une plante à une préparation, sans purifier : assez pour voir la nuit, pas assez pour un remède.
- **« Tu en vois d'autres ? »** *(proposé, Q53)* : les **fioles et pots** (ajoutés au tableau : il faut bien contenir), et une **balance**, qu'on achèterait plus tard : elle dirait la concentration exacte de ce qu'on tient au lieu de « beaucoup » ou « un peu ». Pas de filtre : le linge le fait.
- **Un établi** : aujourd'hui, celui de la cuisine de l'Aberu, complet et prêté. Acheter ses ustensiles un à un, et les sortir au campement ou les poser au camp, viendra avec eux (C-8, M9).

## 3. Mettre en base

Avec la trousse, 5 minutes : une dose d'extrait et une dose de base donnent la préparation. On choisit combien on en tire : **1, 2 ou 3 doses**, la concentration divisée d'autant.

**La règle : ce qui dure plus longtemps agit moins fort.** Aucune base n'est la meilleure. La force multiplie la concentration, et peut donc faire passer un seuil, ou l'éviter. La durée multiplie l'heure de base (Q47).

| Base | Donne | Durée | Force | Où la trouver |
|---|---|---|---|---|
| **Saindoux** | pâte | ×1 | ×1 | la servante, dans la cuisine de l'Aberu (4 piastres les deux) ; trois au départ |
| **Graisse de mouton** (Antoine) | pâte | ×2 | ×0,8 | le coffre du palefrenier ; plus tard, bergers et boucher |
| **Beurre de coco** (Antoine) | pâte | ×0,5 | ×1,3 | importé, cher : pas encore en jeu (M4-9) |
| **Eau** | potion | ×1 | ×1 | au puits et à l'abreuvoir, gratuite (on y refait le plein, jusqu'à six fioles) ; trois au départ |
| **Vin** | potion | ×2 | ×0,8 | la servante (6 piastres les deux) |
| **Eau-de-vie** | potion | ×0,5 | ×1,3 | la servante (1 denier les deux) |
| **Huile de lin** | huile | ×1 | ×1 | le forgeron (8 piastres les deux) |
| **Huile de poix** | huile | ×2 | ×0,8 | le coffre du pêcheur (pour sa barque) ; plus tard, bûcherons |
| **Huile de noix** | huile | ×0,5 | ×1,3 | moulins des vallées : pas encore en jeu |

- **Une huile** s'enduit sur **l'objet qu'on tient en main** ; elle y reste le temps de sa base, une autre la remplace *(proposé)*. Elle s'affiche (sac, mini-carte), mais n'a pas encore d'effet au combat.
- Une base n'a **pas de composant** : elle ne change que la durée et la force. D'autres viendront avec les régions.
- La durée d'une **huile sur une arme** se comptera peut-être en coups plutôt qu'en heures : à voir avec le combat (C-4).
- Une **pâte** s'applique là où il faut sans qu'on choisisse l'endroit : la Varbulle sur les paupières, la Meloune sur la plaie.

**Exemples**
- *Voir la nuit, sans rien savoir* : piler une racine de belladone, la lier au saindoux. Varbulle Ȼ 1 : on voit une heure. Avec de la graisse de mouton, Ȼ 0,8 : rien, il faut une plus belle racine.
- *Alléger le pas sans atelier* : de très belles baies d'airelle (Virelle Ȼ 0,8) pilées, dans l'eau-de-vie : Ȼ 1, une demi-heure.
- *Soigner un mal interne* : des feuilles de muguet (Alcyne Ȼ 1) pilées, concentrées une fois (Ȼ 1,8), dans l'eau-de-vie : Ȼ 2,3, le seuil juste.
- *Une lame empoisonnée* : des baies de belladone pilées, dans l'huile de lin.

## 4. L'effet de chaque composant selon la base

Sans marque : l'effet de ton tableau, ou de ton message, mis dans la base qui lui convient. Avec une **étoile** : inventé, à corriger. « — » : ne fait rien. Un nombre est un seuil en Ȼ ; sans nombre, l'effet vient à Ȼ 1.

| Composant | Potion (bue) | Pâte (peau) | Huile (objet) |
|---|---|---|---|
| Acide Deratique | 0,5 : mort | 0,5 : brûle la peau * | 3,7 : dissout les métaux |
| Acide glanique | 1 : goût acidulé ; 3,5 : dégâts niv. 1 | — | 3,5 : détache |
| Acide Salemique | 1 : dégâts niv. 2 | 1 : dissout les tissus ; 2,4 : dégâts niv. 1, rend aveugle | 1 : la lame brûle la plaie * |
| Albina | — | — | rougit au contact d'un poison (gobelet, lame) |
| Alcyne | 2,3 : soigne les maux internes niv. 1 ; 3,1 : niv. 2 | 2,3 : calme les muscles * | — |
| Amérine * | tonique, moins de fatigue * | — | — |
| Archistite | goût sucré : cache celui d'un poison * | — | — |
| Areltan | améliore un peu toutes les caractéristiques | — | — |
| Arnide * | maux de ventre * | 0,5 : calme coups et foulures * | — |
| Aurisalt | — | le corps n'a plus d'odeur : utile à la chasse * | l'objet n'a plus d'odeur |
| Baremis | — | rend la peau un peu translucide | rend l'objet un peu translucide |
| Belara | 1,7 : purge les poisons niv. 1 ; 2,3 : niv. 2, mais affaiblit ; 2,4 : coma | 1,7 : tire le poison d'une plaie * | 1,7 : lave une lame de son poison * |
| Caeli | on retombe sans bruit * | — | l'objet ne pèse presque plus |
| Caldrine | réchauffe aussitôt le corps | réchauffe les mains gelées * | garde un objet chaud * |
| Cholome | donne la fièvre * | brûle un peu, à l'air * | l'objet chauffe à l'air |
| Cladone | — | nettoie une plaie | nettoie et stérilise une surface |
| Débrumel | 0,5 : mémoire et réflexion ; 0,7 : paranoïa ; 1 : hallucinations | — | — |
| Elaman | purifie l'eau où on le verse | — | — |
| Epharimine | arrêt du cœur en 30 minutes | seulement sur une plaie : comme bue | la lame tue par le sang |
| Féruline | maux de ventre * | durcit la peau, comme un cuir * | durcit l'argile, le tissu |
| Ignias | 1,4 : annule la fatigue | — | 2,3 : l'objet prend feu à la première étincelle |
| Indurnette | blesse * | brûle * | explose au choc |
| Libron | rend sourd | — | — |
| Livé | fait tomber la fièvre * | apaise une brûlure * | l'objet refroidit à l'air |
| Lumel | téléporte au pied de l'arbre | — | renvoie l'objet au pied de l'arbre * |
| Lumini | attend tes idées sur les éléments (Q38) | idem | idem |
| Maillilis | relance un prochain jet raté | — | — |
| Malerne | bloque la magie de qui la boit | protège en partie des attaques magiques | l'arme coupe la magie * |
| Meloune | — | soigne les plaies, évite l'infection | — |
| Obscuranti | attend tes idées sur les éléments (Q38) | idem | idem |
| Pertuisine * | 0,5 : nuit réparatrice * | apaise la peau * | — |
| Phillipenne | mort en deux à trois jours | — | dégâts de poison |
| Potensia | force et constitution | — | — |
| Rasbau | — | assombrit la peau : on se cache mieux la nuit * | teint en sombre étoffe et cuir |
| Sermocepte | 1,1 : charisme niv. 1 ; 1,2 : ivre | — | — |
| Silliane | calme, aide à se concentrer | — | — |
| Soladune | fait dormir | — | la blessure engourdit * |
| Spesentine | — | change l'apparence du visage * | change l'apparence de l'objet |
| Suterne | augmente la magie | — | s'éclaire au contact de la magie |
| Tacitine | insensible à la douleur | insensible à cet endroit seulement * | la blessure ne se sent pas * |
| Valherbe | — | — | au contact de l'eau, un souffle |
| Varbulle | — | voir dans le noir, sur les yeux | — |
| Virelle | réduit la fatigue des muscles | — | — |
| Virganilon | — | 0,3 : fait pousser le poil | 2,7 : fait pousser les plantes niv. 1 ; 4,7 : niv. 2 (sur un outil, au pied) |
| Viscidite | — | mains qui collent : grimper * | surface collante : piège |
| Yenouki | filtre d'amour | — | — |

- **Ce qui a changé en jeu** : la Varbulle **bue** ne fait plus voir la nuit.
- **Le premier lot jouable** : Varbulle (pâte) ; Soladune, Maillilis, Ignias, Virelle, Amérine (potion) ; la charge toxique. Les huiles se fabriquent et s'appliquent, mais attendent le combat (C-4) pour blesser.

## 5. La conjonction

- Elle se fait sur **un** extrait qui contient déjà les deux composants : on les mélange d'abord.
- Les deux doivent être à **Ȼ 0,5** au moins. Ils disparaissent à parts égales et le nouveau apparaît à la même quantité : Ȼ 1 et Ȼ 0,6 donnent Ȼ 0,6 du nouveau, et il reste Ȼ 0,4 du premier.
- Rien de prévu entre eux : **il ne se passe rien**, l'extrait reste tel quel, seul le temps est perdu.
- On découvre une conjonction en l'essayant ; elle s'écrit au grand livre d'alchimie, sur les pages des trois composants.

| Conjonction *(proposée)* | Donne | L'idée |
|---|---|---|
| Meloune + Alcyne | Belara | les deux remèdes font l'antidote, qui ne vient sinon que du miel rouge importé |
| Caldrine + Livé | Valherbe | le chaud et le froid font un souffle |
| Ignias + Acide glanique | Indurnette | l'inflammable et l'acide font l'explosif |
| Maillilis + Débrumel | Areltan | la chance et l'esprit : un peu de tout |
| Rasbau + Baremis | Spesentine | l'ombre et la transparence changent l'apparence |
| Phillipenne + Acide Salemique | Acide Deratique | le piège : deux poisons lents en font un foudroyant |

Le Lumel n'en vient jamais : il ne se trouve que dans l'aubépine (Q32). Les éléments ne jouent aucun rôle tant que tu n'as pas choisi (Q38).

## 6. Ce qui change pour le reste

- **La trousse** : mortier, linge, fioles. **La table** de l'Aberu a tout le reste (§ 2 bis).
- **Les grands livres** : les lignes « potion », « pâte », « huile » d'un composant sont celles du § 4, une ligne « — » comprise : savoir que ça ne fait rien s'apprend aussi. Les bases auront leur page au livre d'alchimie.
- **Les recettes** : une recette reste une suite de gestes, et finit par sa base.
- **Les parties commencées** : une pâte devient une pâte au saindoux, une teinture une potion à l'eau ; un extrait reste un extrait. Rien ne se perd.
- **Pour le code** : la fiche d'un composant a ses seuils par base (`potion 1,4 : …`, `pate 1 : …`, `huile 2,3 : …`) ; une base est un objet avec sa durée et sa force ; la clé d'une préparation porte sa base.

## Ce que M4 en tirerait (M4-12)

1. *(fait)* **M4-12a Les bases** : piler et macérer donnent un extrait ; saindoux, eau, huile de lin et leurs variantes ; mettre en base, 1 à 3 doses ; durée et force ; conversion des sauvegardes.
2. *(fait)* **M4-12b L'effet selon la base** : la table du § 4 dans les fiches de composants ; appliquer une huile sur un objet.
3. *(fait)* **M4-12c Travailler** : distiller en deux, calciner, concentrer, presser ; décanter et diluer disparaissent.
4. **M4-12d La conjonction**.

Le livre d'alchimie (M4-11b) vient **après M4-12b** : ses lignes en dépendent. La barre et la recherche (M4-11c) n'en dépendent pas.
