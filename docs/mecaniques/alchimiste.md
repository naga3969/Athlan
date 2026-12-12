# Alchimie *(proposé, C-7a, à valider par la fusion de la PR)*

Version : 0.1.0 — 2026-12-12

Deuxième fiche de métier de C-7a, après la botanique (`docs/mecaniques/botanique.md`), dont elle reçoit les ingrédients. Rien n'est codé avant la fusion ; la fusion valide la fiche, sauf les points laissés en question (Q33). Les chiffres sont des réglages de départ, modifiables en une ligne.

**Ce qu'Antoine a dit** :
- il faut des **ingrédients** (plantes du botaniste, parties d'animaux du chasseur) ; chacun contient **un ou plusieurs composants** ; chaque composant a ses **propres effets selon sa concentration** ; on peut **extraire** le composant qui nous intéresse, le **concentrer**, voire en **combiner** deux pour obtenir un autre composant (INBOX du 2026-12-07, `MECANIQUES.md` § Idées) ;
- les exemples du « grand livre des ingrédients » (`notes/alchemie`, structuré dans `docs/monde/alchimie.md`) ;
- le **Ȼ est une concentration**, et un composant peut avoir des effets différents selon elle (Q30) ;
- on **reconnaît** d'abord la plante, **ensuite** on connaît ses composants, et **reconnaître consomme l'ingrédient** (Q31 a) ;
- on peut inventer d'autres ingrédients, composants et effets « à volonté » (Q31 c) : ils restent *(proposés)* jusqu'à la fusion.

## L'idée en une phrase

L'alchimiste **sépare** : la belladone donne à la fois la vision dans le noir et la mort ; le débutant pile le fruit et obtient les deux ; l'alchimiste confirmé isole la Varbulle, la dose juste, et voit la nuit sans s'empoisonner. On progresse en **connaissant** (chaque composant découvert, chaque effet noté dans le grimoire) et en **maîtrisant** (moins de pertes, des concentrations plus justes).

## 1. Ce qu'on manipule : composants et concentration

- Une **partie cueillie** (fleur d'aubépine, racine de belladone) contient ses composants à la concentration du grand livre, multipliée par la **qualité** de la cueillette (×0,5 à ×1,5, `botanique.md` § 4) ; une plante flétrie a perdu la moitié de sa qualité.
- Une **préparation** (pâte, teinture, potion) est un objet qui porte une **liste de composants, chacun à sa concentration**, et un **nombre de doses** (1 dose = une fiole, ou une noix de pâte). Exemple : « Teinture · Meloune Ȼ 1,2 · Arnide Ȼ 0,4 · 2 doses ».
- **Tous les composants présents agissent** *(proposé)*, chacun selon sa concentration (§ 5) : c'est ce qui donne son sens au métier. Un mélange brut fait plusieurs choses à la fois, dont certaines non voulues ; purifier, c'est choisir.
- On arrondit les concentrations au quart de Ȼ pour que les préparations identiques s'empilent dans le sac (règle d'empilement de la fiche inventaire).

## 2. Les gestes

| Geste | Où | Entrée → sortie | Effet sur la concentration | Temps de jeu |
|---|---|---|---|---|
| **Piler** | trousse (mortier) | 1 partie → 1 dose de **pâte** | tous les composants, sans perte | 10 min |
| **Macérer** | trousse (fiole, eau, vin ou huile) | 1 partie → 1 dose de **teinture** | tous les composants, ×0,8 | une nuit (8 h) |
| **Mélanger** | trousse | 2 préparations → 1 | moyenne pondérée par les doses | 5 min |
| **Diluer** | trousse | 1 dose + eau → 2 doses | ÷2 | 5 min |
| **Réduire** (concentrer) | atelier (feu) | 2 doses de teinture → 1 | ×2, puis perte de 10 % (5 % pour un bon alchimiste) | 1 h |
| **Distiller** (extraire) | atelier (alambic) | 1 dose de teinture → 1 dose d'un **seul** composant, choisi | ×0,5 à ×0,9 selon la compétence ; le reste part en résidu | 2 h |
| **Combiner** | atelier (cornue) | deux composants purs → un troisième | selon la combinaison | plus tard (§ 7) |

- **La trousse** (mortier, pilon, fioles vides) se porte dans le sac à potions : on pile et on macère en voyage, au camp, à l'auberge.
- **L'atelier** (table d'alchimiste : feu, alambic, cornue) est un lieu ; on y réduit, distille, analyse. Le premier est **dans la cuisine de l'Aberu**, contre la grande cheminée, prêté par l'aubergiste *(proposé)* ; plus tard on en achète un (C-7b, M10). L'herboriste de Hauss en a un meilleur.
- Le geste se fait par une petite fenêtre « Table d'alchimiste » : on pose les ingrédients ou les fioles à gauche, on choisit le geste, on voit à droite la préparation obtenue (composants **connus** en clair, les autres en « ? »). Le temps passe ensuite d'un coup, comme pour la cueillette.

Exemple de bout en bout : 4 fruits de belladone (Phillipenne Ȼ 1, Varbulle Ȼ 1) → macérer : 4 doses à Ȼ 0,8 chacune → distiller la Varbulle : 4 doses de Varbulle Ȼ 0,6 (bon alchimiste) → réduire deux fois : 1 dose de Varbulle Ȼ 2,2, sans Phillipenne. Ou, sans atelier : piler un fruit et s'en mettre sur la paupière (Varbulle Ȼ 1 : vision dans le noir, § 5), en avalant un peu de Phillipenne au passage si on s'y prend mal.

## 3. User d'une préparation

- **Boire** (potion, teinture) : chaque composant agit **par la bouche**.
- **Appliquer** (pâte, onguent) : sur soi (une plaie, la paupière) ; les composants agissent **par la peau**, sans passer par le ventre : la pâte de belladone fait voir la nuit sans empoisonner (canon : « réduit en pâte et appliqué sur la paupière »).
- **Enduire** une lame ou une flèche (poisons, plus tard avec le combat, C-4) : agit **par le sang**. Le pied de veuf est « mortel s'il entre en contact avec une coupure » : c'est la même voie.
- **Durée** : une heure de jeu par dose, à concentration moyenne ; plus courte en faible, plus longue en fort *(proposé)*.
- **Toxicité qui s'accumule** *(proposé)* : pour les composants toxiques, chaque prise ajoute **concentration × doses** à une charge qui baisse de 1 par heure de jeu ; au-delà d'un seuil, c'est la mort (rattrapable : la mort n'est pas définitive, VISION § 12). C'est ce qui rend vrai le canon de la belladone : « il en suffit de vingt pour tuer un homme » (20 fruits × Varbulle Ȼ 1 = seuil 20), « assez concentré, quelques gouttes peuvent suffire » (une seule dose réduite à Ȼ 8 en apporte déjà 8 ; deux et demie, c'est la mort).

## 4. Connaître : l'analyse et le grimoire

La connaissance vient par paliers (Q31 a) : d'abord **reconnaître la plante** (botaniste, `botanique.md` § 3), **ensuite** connaître **ses composants** (alchimiste), enfin **leurs effets** à chaque concentration.

- **Analyser** (à l'atelier) un ingrédient **déjà reconnu** : jet d'Alchimie + Intelligence − difficulté du composant ; l'analyse **consomme** l'exemplaire, réussie ou non (Q31 a). Une réussite révèle **un** composant de cette partie (le plus concentré parmi ceux qu'on ignore), avec sa concentration à un quart de Ȼ près.
- **Un composant connu l'est partout** : découvrir la Meloune dans la bruyère la fait apparaître en clair dans le miel rouge. De même qu'une plante reconnue l'est sur toutes les cartes.
- **Les effets** d'un composant se découvrent **palier par palier** (faible, moyen, fort, § 5) : en essayant sur soi (risqué : c'est ainsi qu'on découvre un poison), par un **livre**, ou par un **maître** (l'herboriste de Hauss, un alchimiste de passage) *(proposé)*.
- **Le grimoire** est un onglet du carnet (avec le journal et l'herbier, touche J), à la première personne (Q26) : les composants connus, où on les trouve, leurs effets par palier, et les **préparations réussies**, qu'on peut refaire d'un clic à la table si on a les ingrédients (« Refaire : pâte de bruyère »). Il n'y a pas de liste de recettes donnée d'avance : c'est le joueur qui les trouve.

## 5. Effets selon la concentration

Paliers *(proposé)* : **trace** (sous Ȼ 0,25) — aucun effet ; **faible** (Ȼ 0,25 à 1) ; **moyen** (Ȼ 1 à 2) ; **fort** (Ȼ 2 et plus). Une concentration de Ȼ 4 et plus ajoute aux effets « forts » ceux d'un excès (en général une brûlure, une fièvre ou un malaise).

Ce qui vient d'Antoine est en **gras** ; tout le reste est *(proposé)*, et sert de point de départ pour les quatre premières potions de M4.

| Composant | Faible | Moyen | Fort |
|---|---|---|---|
| **Meloune** | antiseptique : une plaie ne s'infecte pas | **cicatrisation rapide**, en pâte surtout (bruyère de Fernouille, miel rouge) | referme une plaie grave, mais donne la fièvre |
| **Belara** | apaise un empoisonnement léger | **antidote contre nombre de poisons** (miel rouge) : vide la charge toxique de moitié | vide la charge toxique ; insensible aux poisons pendant une heure |
| **Varbulle** | appliquée sur la paupière : **voir dans le noir** (belladone) ; bue : toxique | appliquée : vision nocturne nette, mais le jour éblouit ; bue : toxique | appliquée : aveugle pour une heure ; bue : **poison** (charge, seuil 20) |
| **Epharimine** | engourdit : apaise la douleur | paralyse pour quelques minutes (par le sang) | **poison fort**, mortel par une coupure (pied de veuf) ; charge, seuil 5 |
| **Phillipenne** | calme, ôte la peur | sommeil profond | le cœur ralentit jusqu'à s'arrêter (charge, seuil 15) |
| **Lumel** | l'objet enduit luit faiblement dans le noir | — | **se téléporter au pied de l'arbre** (Lumel d'aubépine) ; celui de la plume ne ramène ni à l'aubépine ni au nid (Q30) : son effet fort est la Q32 |
| **Soladune** | réchauffe | protège du froid une nuit en montagne | fièvre |
| **Malerne** | fortifie le cœur : moins de fatigue | efface la fatigue d'une journée de marche | le cœur s'emballe |
| **Maillilis** | petite chance (le muguet **porte chance**) | chance nette aux jets d'une heure | malchance quand l'effet retombe |
| **Alcyne** | souffle plus long | souffle d'altitude : on ne s'essouffle pas au col | toux, vertiges |
| **Ignias** | chaleur douce | huile qui brûle longtemps (lanterne, torche) | s'enflamme à l'air : feu qu'on lance |
| **Indurnette** | durcit le cuir (soin des bottes, des sacs) | la peau durcit : coups moins graves | raidit jusqu'à la paralysie ; Ȼ 0,05 dans la sève : il faut beaucoup réduire |
| **Suterne** | rêves vifs | visions : on voit ce qui est caché (traces, plantes rares) | délire |
| **Arnide** (arnica) | appliquée : calme coups et foulures | appliquée : efface une foulure ; bue : maux de ventre | brûle la peau |
| **Amérine** (gentiane) | ouvre l'appétit | tonique : forces revenues | nausée |
| **Pertuisine** (millepertuis) | apaise l'esprit | chasse les mauvais rêves : nuit réparatrice | la peau brûle au soleil |

**Le corps** : tant qu'il n'y a ni santé ni blessures (C-4), M4 ne joue que les effets qui ont déjà un sens en jeu : voir dans le noir (la nuit existe), la fatigue (vitesse de marche), la charge toxique (affichée, sans conséquence avant C-4), la chance (affichée, avant C-1). Les autres sont écrits dans le grimoire et attendent leur système.

## 6. La compétence Alchimie

Elle s'appuie sur une caractéristique (règle de C-1 : jet de 1 à 100 sous compétence + caractéristique − 10 × difficulté) *(proposé)* :
- **analyser** : Alchimie + **Intelligence** ; difficulté de 0 (Meloune, la plus commune) à 5 (Lumel, Indurnette) ;
- **distiller** : le rendement (×0,5 à ×0,9) suit Alchimie + Intelligence ;
- **réduire** : la perte (10 % à 5 %) suit Alchimie + **Dextérité** ; un échec brûle la fiole ;
- **juger** une préparation inconnue (achetée, trouvée) : Alchimie + **Perception**, sans la consommer, révèle ses composants **déjà connus**.
- On progresse en pratiquant (chaque geste réussi), en analysant, en lisant, auprès d'un maître ; sans niveaux (VISION § 7). Tant que C-1 n'est pas codé, M4 fait comme si la compétence valait 30 et chaque caractéristique 0, comme pour la botanique.

## 7. Combiner (plus tard)

Antoine : on peut « en combiner deux pour obtenir un autre composant ». Proposé : à la cornue, deux composants **purs** (distillés), chacun au-dessus d'une concentration donnée, se changent en un troisième qu'on ne trouve dans aucune plante, ou presque. Les combinaisons sont rares, se découvrent (essai, livre, maître) et s'écrivent dans le grimoire. Exemple *(proposé)* : Soladune moyen + Ignias moyen → **Brasine** (un feu qui ne brûle pas : réchauffe tout un camp). Pas en M4 : il faut d'abord la distillation et assez de composants pour que les combinaisons aient de l'intérêt. Antoine écrira les siennes dans `notes/alchemie` s'il le souhaite ; une table `combinaisons` les recevra.

## 8. Hors champ pour cette fiche

- Vendre ses potions, le prix selon la concentration : commerce (C-3).
- Les poisons en combat et les soins des blessures : combat (C-4).
- Les parties d'animaux (chasseur), les roches (mineur) : leurs fiches ; leurs composants suivent les mêmes règles.
- La magie, que la note d'Antoine sur le monde annonce : à part, quand il la décrira ; le Lumel est peut-être à la frontière.

## Ce que M4 en tirerait (pour le découpage, M4-0)

Dans l'ordre : préparations comme objets à composants (fiche d'objet + concentrations sauvegardées) ; trousse (piler, macérer, mélanger, diluer) ; table d'alchimiste de l'Aberu (réduire, analyser) ; boire et appliquer, avec les effets de quatre composants qui ont déjà un sens en jeu (Varbulle : voir la nuit ; Amérine : moins de fatigue ; Maillilis : chance affichée ; Phillipenne : charge toxique) ; les autres s'écrivent au grimoire ; grimoire dans le carnet. La distillation suit, puis la combinaison. Chaque étape a son test.
