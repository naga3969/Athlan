# L'alchimie (C-7a et C-10, validée par la fusion des PR #45 et #68)

Version : 0.3.0 — 2026-12-31

**La fiche de l'alchimie, la seule à jour** : elle décrit le jeu tel qu'il est (M4-5, M4-12 : tout est codé, conjonction comprise). Elle réunit la refonte en trois phases (§ 1 à § 5) et ce qui valait encore dans la première fiche, `alchimiste.md` (§ 0, § 6 à § 9), qui n'est plus qu'un renvoi. Les chiffres sont des réglages de départ, modifiables en une ligne.

**L'idée en une phrase** : l'alchimiste **sépare** puis **assemble**. La racine de belladone donne à la fois la vision dans le noir (Varbulle) et une mort lente (Phillipenne) ; le débutant la pile et prend les deux ; l'alchimiste isole la Varbulle, la dose juste, et voit la nuit sans danger. On progresse en **connaissant** (composants, effets, unions) et en **maîtrisant** (moins de pertes, des concentrations plus justes).

**Ce qu'Antoine a dit d'abord** (décembre 2026 ; la décantation a disparu depuis avec la refonte) :
- il faut des **ingrédients** (plantes du botaniste, parties d'animaux du chasseur) ; chacun contient **un ou plusieurs composants** ; chaque composant a ses **propres effets selon sa concentration** ; on peut **extraire** le composant qui nous intéresse, le **concentrer**, voire en **combiner** deux pour obtenir un autre composant (INBOX du 2026-12-07, `MECANIQUES.md` § Idées) ;
- le **Ȼ est une concentration** (Q30), et c'est « en fait la quantité » : Ȼ 20 ou Ȼ 0,5, ce n'est pas le même effet (Q33 b) ;
- on **reconnaît** d'abord la plante, **ensuite** on connaît ses composants, et **reconnaître consomme l'ingrédient** (Q31 a) ;
- **tous les composants agissent** : il faut donc travailler les ingrédients, sinon il y a des effets secondaires ; on **extrait** les composants par **décantation** ou **distillation**, qui sépare le composant le plus concentré des autres ; puis on **mélange**, sachant que **certains composants réagissent entre eux pour en former d'autres** ; le but du métier est d'avoir plusieurs actions possibles sur les ingrédients, pour faire une vraie recette à appliquer (Q33 a) ;
- les **poisons s'accumulent** (Q33 b) ;
- les chances d'**apprendre en travaillant** (5 % au moins par geste) lui vont : ce ne sont que des chances d'apprendre, le geste réussit toujours (Q46, 2026-12-24) ;
- le héros est un **pur débutant** en alchimie : il ne connaît aucun composant au départ, « puis il apprend les composants de chaque ingrédient au fur et à mesure qu'il travaille sur les ingrédients » (Q41, 2026-12-22) ;
- **analyser coûte** l'ingrédient ; et certains effets **ne se voient pas** quand on essaie sur soi (Q33 c) ;
- chaque composant a des **seuils** de concentration à partir desquels ses effets apparaissent, et un **élément** (tableau du 2026-12-17) ;
- **le plus haut seuil remplace ceux d'en dessous** ; il faudrait une mécanique pour pouvoir **cumuler**, qu'Antoine n'a pas encore (Q38) ;
- les **éléments ne servent à rien pour l'instant** : Antoine a plusieurs pistes et n'est pas encore décidé (Q38) ;
- une préparation dure **une heure de base**, avec l'**état en cours et le temps restant** affichés ; plus tard, la durée changera grâce à des composants, ou selon **dans quoi on mélange la potion** et **la base de la pâte** (Q47, 2026-12-30) ;
- les chances d'analyser à la table lui vont ; elles dépendront **aussi du niveau d'alchimie** du joueur (Q48, 2026-12-30) ;
- le savoir se rangera dans un **grand livre d'alchimie**, découvert ligne par ligne, et les recettes que **le joueur choisit** de garder dans un **livre de recettes** (Q49, INBOX du 2026-12-30 : `grands-livres.md`, *proposée*) ;
- on peut inventer d'autres ingrédients, composants et effets « à volonté » (Q31 c) : ils restent *(proposés)*.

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

## Pourquoi cette refonte (mon avis d'alors)

C'est mieux que ce qui était en jeu, pour trois raisons :
- **Une seule question par phase** : qu'est-ce que je prends ? qu'est-ce que je garde ? à quoi ça va servir ? Avant, piler décidait déjà qu'on aurait une pâte.
- **La base devient un choix** : la même belladone fait voir la nuit, empoisonne une coupe ou enduit une lame.
- **Le débutant n'est jamais bloqué** : un mortier et un peu de saindoux suffisent pour une première pâte.

Deux points à surveiller :
- **Il manque un geste à ta liste : concentrer.** Beaucoup de seuils dépassent ce que contient une plante crue : l'Alcyne soigne à Ȼ 2,3, et la feuille de muguet en a Ȼ 1. Sans concentrer, ces effets seraient hors d'atteinte. Le geste est donc resté (avant : « Réduire »).
- **Trois effets par composant, c'est beaucoup de cases** (46 × 3). Elles sont toutes au § 4 ; le jeu ne jouera d'abord que celles dont le système existe.

## 0. Ce qu'on manipule

- Une **partie cueillie** (fleur d'aubépine, racine de belladone) contient ses composants à la concentration du grand livre, multipliée par la **qualité** de la cueillette (×0,5 à ×1,5, `botanique.md` § 4) ; une plante flétrie a perdu la moitié de sa qualité.
- Une **préparation** (extrait, pâte, potion, huile) est un objet qui porte une **liste de composants, chacun à sa concentration**, et un **nombre de doses** (1 dose = une fiole, ou une noix de pâte). Exemple : « Potion · Meloune Ȼ 1,2 · Alcyne Ȼ 0,4 », dans l'eau, 2 doses. **Deux préparations égales s'empilent**.
- **Tous les composants présents agissent** (Q33 a), chacun selon sa concentration (§ 7) : un mélange brut fait plusieurs choses à la fois, dont certaines non voulues ; purifier, c'est choisir.
- On arrondit les concentrations au dixième de Ȼ *(proposé)* : les seuils du tableau d'Antoine sont au dixième (Ȼ 2,3, Ȼ 2,4) ; les préparations identiques s'empilent dans le sac.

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
| **Conjoindre** | creuset avec condenseur (établi) | 1 dose qui contient deux composants faits l'un pour l'autre → un troisième (§ 5) | 2 h |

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
- **Plusieurs unions possibles** dans le même extrait : celle qui donne le plus se fait ; on peut recommencer pour l'autre.
- **On découvre une conjonction en l'essayant** : avant, la fenêtre dit seulement qu'on n'a jamais essayé, et on n'en tente qu'une à la fois. Trouvée, elle fait connaître ses trois composants *(proposé)*, s'écrit au grimoire sur leurs trois pages (bientôt au livre d'alchimie, M4-11b), et la fenêtre montre ce qu'elle donnera. Deux composants essayés pour rien ne se retentent pas : on ne perd pas deux heures deux fois *(proposé)*.
- **Avec les plantes d'aujourd'hui**, une seule est à portée : la Belara, avec la bruyère (Meloune) et la feuille de muguet (Alcyne), en concentrant. Les autres attendent leurs ingrédients.
- Les conjonctions s'écrivent dans `game/alchimie/conjonctions.txt`, une par ligne : en ajouter une ne demande aucun code.

| Conjonction | Donne | L'idée |
|---|---|---|
| Meloune + Alcyne | Belara | les deux remèdes font l'antidote, qui ne vient sinon que du miel rouge importé |
| Caldrine + Livé | Valherbe | le chaud et le froid font un souffle |
| Ignias + Acide glanique | Indurnette | l'inflammable et l'acide font l'explosif |
| Maillilis + Débrumel | Areltan | la chance et l'esprit : un peu de tout |
| Rasbau + Baremis | Spesentine | l'ombre et la transparence changent l'apparence |
| Phillipenne + Acide Salemique | Acide Deratique | le piège : deux poisons lents en font un foudroyant |

Le Lumel n'en vient jamais : il ne se trouve que dans l'aubépine (Q32). Les éléments ne jouent aucun rôle tant que tu n'as pas choisi (Q38).

## 6. Connaître : apprendre, analyser, le grimoire

La connaissance vient par paliers (Q31 a) : d'abord **reconnaître la plante** (botaniste, `botanique.md` § 3), **ensuite** connaître **ses composants** (alchimiste), enfin **leurs effets** à chaque seuil.

- **Au départ, rien** : le héros reconnaît l'arnica et le millepertuis de son paquetage (botanique), mais n'en connaît aucun composant (Q41).
- **Apprendre en travaillant** (Q41) : chaque geste (§ 1) fait sur une partie **déjà reconnue** est aussi une petite leçon *(proposé, les chiffres et la forme)* : un jet d'Alchimie + Intelligence − difficulté du composant − 2 ; au moins 5 % (validé, Q46 : ce n'est que la chance d'apprendre, le geste réussit toujours) ; une réussite révèle le composant le plus concentré de cette partie qu'on ignore encore, **sans** sa concentration exacte (« de la Varbulle, beaucoup »). Rien n'est consommé de plus que le geste lui-même. On apprend ainsi les composants des plantes qu'on travaille souvent, au fil des préparations, sans passer par la table.
- **Analyser** (à l'atelier) un ingrédient **déjà reconnu** : jet d'Alchimie + Intelligence + 30 (les instruments de la table) − 10 × difficulté du composant, entre 10 et 95 sur 100 (validé, Q48, D-074 : sans le bonus, presque tout serait à 0 % à 30) ; l'analyse **consomme** l'exemplaire, réussie ou non (Q31 a, Q33 c). Une réussite révèle **un** composant de cette partie (le plus concentré parmi ceux qu'on ignore), avec sa concentration au dixième près. C'est la voie **sûre et précise** ; travailler l'ingrédient est la voie **lente et gratuite**.
- **Un composant connu l'est partout**, mais chaque **source** se gagne (M4-11a) : connaître la Meloune par la bruyère ne dit pas qu'il y en a dans l'arnica ; en travaillant l'arnica, on l'y retrouve à coup sûr, à peu près (« Meloune, un peu ») ; l'analyse donne le chiffre, même pour un composant déjà connu. De même qu'une plante reconnue l'est sur toutes les cartes.
- **Les conjonctions** se découvrent en les essayant (§ 5) : l'union trouvée fait connaître ses trois composants *(proposé)*, et s'écrit sur leurs trois pages.
- **Les effets** d'un composant se découvrent seuil par seuil : en **essayant sur soi**, risqué, et qui ne montre que les effets **visibles** (Q33 c : la Phillipenne ne se sent pas avant des heures, la Suterne n'agit que sur la magie, l'Albina ne rougit qu'au contact d'un poison) ; par un **livre** ; ou par un **maître** (l'herboriste de Hauss, un alchimiste de passage) *(proposé)*. Ce qu'un essai sur soi n'a pas montré reste « ? » dans le grimoire.
- **Le grimoire** est un onglet du carnet (avec le journal et l'herbier, touche J), à la première personne (Q26) : les composants connus, où on les trouve, leurs effets par seuil, les unions trouvées, et les **préparations réussies** qu'on peut refaire d'un clic à la table si on a les ingrédients (« Refaire : pâte de bruyère »). Il n'y a pas de liste de recettes donnée d'avance : c'est le joueur qui les trouve, et une recette est une **suite de gestes** (Q33 a : « je prends l'ingrédient, je fais une distillation… puis je fais mon mélange »), qui finit par sa base.
  - *(En jeu depuis M4-5e, D-077 ; remplacé en M4-11b et M4-11d par le livre d'alchimie et le livre de recettes, Q49)* Une préparation est **réussie** quand on en use et qu'on **sent un effet** : c'est alors que sa recette s'écrit (« Je note la recette dans mon grimoire »). Chaque geste retient d'où vient ce qu'il donne, jusqu'aux plantes cueillies ; une préparation achetée ou trouvée n'a pas de recette.
  - *(Proposé)* **Refaire** à la table : tous les gestes de la recette, dans l'ordre, pour une dose (concentrer en demande deux), avec les plantes du sac (pour chacune, la première pile rangée qui en a assez) ; le temps de tous les gestes passe ; rien n'est pris s'il manque une plante. Avec d'autres plantes (une autre qualité), on obtient la même suite de gestes, pas forcément la même concentration.

## 7. Seuils, corps, poisons

**Les seuils sont propres à chaque composant** (tableau d'Antoine, `docs/monde/alchimie.md` § Les composants) : au-dessous du premier seuil, le composant ne fait rien ; à partir de chaque seuil, l'effet écrit apparaît. Exemples : l'Alcyne ne soigne qu'à partir de Ȼ 2,3 (la feuille de muguet en a Ȼ 1 : il faut concentrer) ; la Belara purge à Ȼ 1,7, mais à Ȼ 2,4 elle plonge dans le coma ; le Débrumel aiguise l'esprit à Ȼ 0,5, rend paranoïaque à Ȼ 0,7. Doser juste, c'est tout le métier.

- **Un seul effet** : quand le tableau ne donne qu'une description, l'effet apparaît à Ȼ 1 (le tableau le dit pour Lumel, Soladune, Maillilis) *(proposé pour les autres)* ; au-delà, il dure plus longtemps ou agit plus fort, sans changer de nature.
- **Les seuils se remplacent** (Antoine, Q38) : c'est l'effet du plus haut seuil atteint qui agit. Quand le tableau répète l'effet du seuil d'avant (Ignias à Ȼ 2,3 « annule encore la fatigue »), c'est qu'il reste. Une mécanique pour **cumuler** les effets de plusieurs seuils viendra peut-être (Antoine ne l'a pas encore) : le code garde les seuils en liste, pour qu'elle puisse s'ajouter sans tout reprendre.
- Les composants inventés (Arnide, Amérine, Pertuisine) gardent leurs effets proposés (§ 4).

**Le corps** : tant qu'il n'y a ni santé ni blessures (C-4) ni magie, M4 ne joue que les effets qui ont déjà un sens en jeu : voir dans le noir (Varbulle, en pâte : la nuit s'éclaircit en gris bleuté) ; dormir (Soladune : on dort 8 heures *(proposé)*) ; la fatigue (Ignias, Virelle, Amérine : le pas est plus léger, ×1,15 *(proposé)*) ; la chance (Maillilis : relancer une fois le prochain jet raté, examiner une plante ou apprendre en travaillant ; elle se garde jusqu'à ce qu'elle serve *(proposé)*) ; la charge toxique (affichée, et la mort lente de la Phillipenne attend C-4). Les autres s'écrivent dans le grimoire et attendent leur système.

**La charge toxique** (Q33 b : « les poisons s'accumulent ») : chaque poison **bu** ajoute sa concentration à une charge qui baisse de Ȼ 1 par heure de jeu *(proposé)* ; par la peau, il n'entre pas *(proposé)*. Au-delà d'un seuil, ce sera la mort (avec C-4 ; rattrapable, VISION § 12) : « vingt suffisent à tuer un homme », dit le canon de la belladone (20 fruits × Phillipenne Ȼ 1). Un poison qui a son propre seuil de mort (Acide Deratique, Ȼ 0,5) suit le sien. Les poisons ne se sentent pas en les prenant (Q33 c).

**L'antidote** : la **Belara** bue fait tomber la charge **de moitié** dès Ȼ 1,7, **toute** dès Ȼ 2,3 *(chiffres proposés, en attendant les niveaux de poison du combat)*.

**Durée et affichage** : une heure de jeu par dose (validé, Q47), multipliée par la durée de la base (§ 3) ; l'état en cours et le temps restant s'écrivent sous la mini-carte (« Yeux de nuit — 48 min »). Quand le tableau donne une durée (Epharimine : 30 minutes ; Phillipenne : deux à trois jours), elle attend le combat, comme l'effet.

## 8. La compétence Alchimie

Elle s'appuie sur une caractéristique (règle de C-1 : jet de 1 à 100 sous compétence + caractéristique − 10 × difficulté) *(proposé)* :
- **analyser** : Alchimie + **Intelligence** (+30 à la table) ; difficulté de 0 (Meloune, la plus commune) à 5 (Lumel, Indurnette) ;
- **distiller** : le rendement (×0,5 à ×0,9) suit Alchimie + Intelligence (30 + compétence + Intelligence, en pour cent : ×0,6 à 30, *proposé*) ;
- **concentrer** : la perte (10 % à 5 %) suit Alchimie + **Dextérité** ; un échec brûle la fiole (pas avant C-1 : en M4, concentrer et distiller réussissent toujours, D-074) ;
- **juger** une préparation inconnue (achetée, trouvée) : Alchimie + **Perception**, sans la consommer, révèle ses composants **déjà connus**.
- On progresse en pratiquant (chaque geste réussi), en analysant, en lisant, auprès d'un maître ; sans niveaux (VISION § 7). Tant que C-1 n'est pas codé, M4 fait comme si la compétence valait 30 et chaque caractéristique 0, comme pour la botanique.

## 9. Hors champ, et en attente

- Vendre ses potions, le prix selon la concentration : commerce (C-3).
- Les poisons en combat, les dégâts et les soins « niv. 1, niv. 2 » : combat (C-4).
- Les parties d'animaux (chasseur), les roches (mineur) : leurs fiches ; leurs composants suivent les mêmes règles.
- La magie (Malerne, Suterne, Lumel, les catalyseurs), que la note d'Antoine sur le monde annonce : à part, quand il la décrira.
- **Les éléments** du tableau et les deux catalyseurs (Lumini, Obscuranti) : Antoine a plusieurs pistes et n'a pas choisi (Q38). Les conjonctions s'en passent.
- **Cumuler** les effets de plusieurs seuils : pas encore de mécanique (Q38).
- **Ce que chaque effet fait vraiment en jeu** : C-11.

## Étapes (M4-12)

1. *(fait)* **M4-12a Les bases** : piler et macérer donnent un extrait ; saindoux, eau, huile de lin et leurs variantes ; mettre en base, 1 à 3 doses ; durée et force ; conversion des sauvegardes.
2. *(fait)* **M4-12b L'effet selon la base** : la table du § 4 dans les fiches de composants ; appliquer une huile sur un objet.
3. *(fait)* **M4-12c Travailler** : distiller en deux, calciner, concentrer, presser ; décanter et diluer disparaissent.
4. *(fait)* **M4-12d La conjonction**.

Le livre d'alchimie (M4-11b) vient **après M4-12b** : ses lignes en dépendent. La barre et la recherche (M4-11c) n'en dépendent pas.
