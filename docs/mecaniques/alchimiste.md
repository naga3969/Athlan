# Alchimie (C-7a, validée par la fusion de la PR #45 ; réponses à Q33 et tableau des composants le 2026-12-17 ; réponse à Q38 le 2026-12-18 ; réponse à Q41 le 2026-12-22 ; réponse à Q46 le 2026-12-24 ; réponses à Q47, Q48, Q49 le 2026-12-30)

Version : 0.10.0 — 2026-12-30

**Les § 2, 3 et 7 ne sont plus d'actualité** : la refonte en trois phases (`alchimie-trois-phases.md`, codée en M4-12a à c) les remplace, avec les effets du § 5 (désormais selon la base). Le reste vaut toujours : ce qu'on manipule (§ 1), connaître (§ 4), la règle des seuils (§ 5), la compétence (§ 6). Les deux fiches seront fondues à la fin de M4-12.

Deuxième fiche de métier de C-7a, après la botanique (`docs/mecaniques/botanique.md`), dont elle reçoit les ingrédients. La fusion de la PR #45 a validé la fiche ; Antoine a répondu à Q33 et donné un tableau de 43 composants (`notes/Alchimie - Tableau des composant.xlsx`, structuré dans `docs/monde/alchimie.md` § Les composants). Ce qui reste *(proposé)* est marqué ; les chiffres sont des réglages de départ, modifiables en une ligne.

**Ce qu'Antoine a dit** :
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

## L'idée en une phrase

L'alchimiste **sépare** puis **assemble** : la racine de belladone donne à la fois la vision dans le noir (Varbulle) et une mort lente (Phillipenne) ; le débutant la pile et obtient les deux ; l'alchimiste confirmé distille la Varbulle, la dose juste, et voit la nuit sans s'empoisonner. On progresse en **connaissant** (chaque composant découvert, chaque effet noté dans le grimoire) et en **maîtrisant** (moins de pertes, des concentrations plus justes, des réactions connues).

## 1. Ce qu'on manipule : composants et concentration

- Une **partie cueillie** (fleur d'aubépine, racine de belladone) contient ses composants à la concentration du grand livre, multipliée par la **qualité** de la cueillette (×0,5 à ×1,5, `botanique.md` § 4) ; une plante flétrie a perdu la moitié de sa qualité.
- Une **préparation** (pâte, teinture, potion) est un objet qui porte une **liste de composants, chacun à sa concentration**, et un **nombre de doses** (1 dose = une fiole, ou une noix de pâte). Exemple : « Teinture · Meloune Ȼ 1,2 · Alcyne Ȼ 0,4 · 2 doses ».
- **Tous les composants présents agissent** (Q33 a), chacun selon sa concentration (§ 5) : un mélange brut fait plusieurs choses à la fois, dont certaines non voulues ; purifier, c'est choisir.
- On arrondit les concentrations au dixième de Ȼ *(proposé)* : les seuils du tableau d'Antoine sont au dixième (Ȼ 2,3, Ȼ 2,4) ; les préparations identiques s'empilent dans le sac.

## 2. Les gestes *(remplacé : `alchimie-trois-phases.md` § 1 et § 2)*

| Geste | Où | Entrée → sortie | Effet sur la concentration | Temps de jeu |
|---|---|---|---|---|
| **Piler** | trousse (mortier) | 1 partie → 1 dose de **pâte** | tous les composants, sans perte | 10 min |
| **Macérer** | trousse (fiole, eau, vin ou huile) | 1 partie → 1 dose de **teinture** | tous les composants, ×0,8 | une nuit (8 h) |
| **Décanter** (extraire, Q33 a) | trousse (fiole) | 1 dose de teinture → 2 préparations : le composant **le plus concentré**, et le reste | le plus concentré ×0,6, mêlé d'un quart des autres *(proposé)* ; le reste garde le sien | une nuit (8 h) |
| **Distiller** (extraire, Q33 a) | atelier (alambic) | 1 dose de teinture → 1 dose du composant **le plus concentré**, seul | ×0,5 à ×0,9 selon la compétence ; le reste part en résidu | 2 h |
| **Mélanger** | trousse | 2 préparations → 1 | moyenne pondérée par les doses, **puis les réactions** (§ 7) | 5 min |
| **Diluer** | trousse | 1 dose + eau → 2 doses | ÷2 | 5 min |
| **Réduire** (concentrer) | atelier (feu) | 2 doses de teinture → 1 | ×2, puis perte de 10 % (5 % pour un bon alchimiste) | 1 h |

- **Décanter ou distiller** (Q33 a) : les deux séparent le composant le plus concentré des autres. *(Proposé :)* décanter se fait partout, sans feu, mais sépare mal ; distiller demande l'atelier et sépare net. Quand deux composants sont à égalité, aucun ne se sépare : il faut d'abord réduire ou diluer autrement (ex. le fruit de belladone, Phillipenne Ȼ 1 et Varbulle Ȼ 1).
- **La trousse** (mortier, pilon, fioles vides) se porte dans le sac à potions : on pile, macère et décante en voyage, au camp, à l'auberge.
- **L'atelier** (table d'alchimiste : feu, alambic, cornue) est un lieu ; on y réduit, distille, analyse. Le premier est **dans la cuisine de l'Aberu**, prêté par l'aubergiste *(proposé)* : contre le mur de devant, à deux cases de la grande cheminée, avec son propre réchaud (la cuisine est trop petite pour le mettre devant le feu, D-074, Q48) ; plus tard on en achète un (C-7b, M10). L'herboriste de Hauss en a un meilleur.
- Le geste se fait par une petite fenêtre « Table d'alchimiste » : on pose les ingrédients ou les fioles à gauche, on choisit le geste, on voit à droite la préparation obtenue (composants **connus** en clair, les autres en « ? »). Le temps passe ensuite d'un coup, comme pour la cueillette.

Exemple de bout en bout : 4 racines de belladone (Varbulle Ȼ 1, Phillipenne Ȼ 0,25) → macérer : 4 doses (Varbulle Ȼ 0,8, Phillipenne Ȼ 0,2) → distiller : 4 doses de Varbulle Ȼ 0,6 (bon alchimiste), sans Phillipenne → réduire : 2 doses de Varbulle Ȼ 1,1. Ou, sans atelier : piler une racine et s'en mettre sur la paupière (la Varbulle fait voir la nuit), avec un peu de Phillipenne qui passe si on s'y prend mal.

## 3. User d'une préparation *(remplacé : `alchimie-trois-phases.md` § 3 ; la charge toxique et le temps restant valent toujours)*

- **Boire** (potion, teinture) : chaque composant agit **par la bouche**.
- **Appliquer** (pâte, onguent) : sur soi (une plaie, la paupière) ; les composants agissent **par la peau**, sans passer par le ventre : la pâte de belladone fait voir la nuit sans empoisonner (canon : « réduit en pâte et appliqué sur la paupière »).
- **Enduire** une lame ou une flèche (poisons, plus tard avec le combat, C-4) : agit **par le sang**. L'Epharimine du pied de veuf tue « par ingestion ou au contact du sang » : c'est la même voie.
- **Codé en M4-5c** (D-073) : E Boire (teinture, extrait) ou E Appliquer (pâte) dans le sac, une dose ; **par la peau, les poisons n'entrent pas** *(proposé)* ; ce qu'on ressent s'annonce (le texte du seuil, sans nommer le composant) ; la charge et les effets en cours s'écrivent sous la mini-carte.
- **Durée** : une heure de jeu par dose (validé, Q47 ; une minute réelle), sauf quand le tableau en donne une (Virelle : une heure ; Epharimine : arrêt du cœur au bout de 30 minutes ; Phillipenne : mort deux à trois jours après, premiers signes au bout de 4 à 6 heures).
- **Le temps restant** s'affiche sous la mini-carte, à côté de l'effet (« Yeux de nuit — 48 min »), à la minute de jeu (Q47 ; codé en M4-5f).
- **La base change la durée** *(idée d'Antoine, Q47 ; à concevoir : C-10)* : ce dans quoi on mélange la potion (eau, vin, huile) ou la base de la pâte peut **rallonger** l'effet ou le **concentrer** ; certains composants aussi. Le code garde la durée de base en un seul endroit (`Body.DOSE_HOURS`).
- **Les poisons s'accumulent** (Q33 b) : pour un composant toxique, chaque prise ajoute **concentration × doses** à une charge qui baisse de 1 par heure de jeu *(proposé)* ; au-delà d'un seuil, c'est la mort (rattrapable : la mort n'est pas définitive, VISION § 12). La Belara purge une partie de la charge (« les poisons de niv. 1 ingérés depuis peu »). C'est ce qui rend vrai le canon de la belladone : « vingt suffisent à tuer un homme » (20 fruits × Phillipenne Ȼ 1 = seuil 20) ; « assez concentré, quelques gouttes peuvent suffire ». Quand un poison a un seuil de mort propre (Acide Deratique : Ȼ 0,5), c'est lui qui compte.

## 4. Connaître : l'analyse et le grimoire

La connaissance vient par paliers (Q31 a) : d'abord **reconnaître la plante** (botaniste, `botanique.md` § 3), **ensuite** connaître **ses composants** (alchimiste), enfin **leurs effets** à chaque seuil.

- **Au départ, rien** : le héros reconnaît l'arnica et le millepertuis de son paquetage (botanique), mais n'en connaît aucun composant (Q41).
- **Apprendre en travaillant** (Q41) : chaque geste (§ 2) fait sur une partie **déjà reconnue** est aussi une petite leçon *(proposé, les chiffres et la forme)* : un jet d'Alchimie + Intelligence − difficulté du composant − 2 ; au moins 5 % (validé, Q46 : ce n'est que la chance d'apprendre, le geste réussit toujours) ; une réussite révèle le composant le plus concentré de cette partie qu'on ignore encore, **sans** sa concentration exacte (« de la Varbulle, beaucoup »). Rien n'est consommé de plus que le geste lui-même. On apprend ainsi les composants des plantes qu'on travaille souvent, au fil des préparations, sans passer par la table.
- **Analyser** (à l'atelier) un ingrédient **déjà reconnu** : jet d'Alchimie + Intelligence + 30 (les instruments de la table) − 10 × difficulté du composant, entre 10 et 95 sur 100 (validé, Q48, D-074 : sans le bonus, presque tout serait à 0 % à 30) ; l'analyse **consomme** l'exemplaire, réussie ou non (Q31 a, Q33 c). Une réussite révèle **un** composant de cette partie (le plus concentré parmi ceux qu'on ignore), avec sa concentration au dixième près. C'est la voie **sûre et précise** ; travailler l'ingrédient est la voie **lente et gratuite**.
- **Un composant connu l'est partout**, mais chaque **source** se gagne (M4-11a) : connaître la Meloune par la bruyère ne dit pas qu'il y en a dans l'arnica ; en travaillant l'arnica, on l'y retrouve à coup sûr, à peu près (« Meloune, un peu ») ; l'analyse donne le chiffre, même pour un composant déjà connu. De même qu'une plante reconnue l'est sur toutes les cartes.
- **Les effets** d'un composant se découvrent seuil par seuil : en **essayant sur soi**, risqué, et qui ne montre que les effets **visibles** (Q33 c : la Phillipenne ne se sent pas avant des heures, la Suterne n'agit que sur la magie, l'Albina ne rougit qu'au contact d'un poison) ; par un **livre** ; ou par un **maître** (l'herboriste de Hauss, un alchimiste de passage) *(proposé)*. Ce qu'un essai sur soi n'a pas montré reste « ? » dans le grimoire.
- **Le grimoire** est un onglet du carnet (avec le journal et l'herbier, touche J), à la première personne (Q26) : les composants connus, où on les trouve, leurs effets par seuil, les réactions découvertes, et les **préparations réussies** qu'on peut refaire d'un clic à la table si on a les ingrédients (« Refaire : pâte de bruyère »). Il n'y a pas de liste de recettes donnée d'avance : c'est le joueur qui les trouve, et une recette est une **suite de gestes** (Q33 a : « je prends l'ingrédient, je fais une distillation… puis je fais mon mélange »).
  - *(En jeu depuis M4-5e, D-077 ; remplacé en M4-11 si la fiche des grands livres est fusionnée, Q49)* Une préparation est **réussie** quand on en use et qu'on **sent un effet** : c'est alors que sa recette s'écrit (« Je note la recette dans mon grimoire »). Chaque geste retient d'où vient ce qu'il donne, jusqu'aux plantes cueillies ; une préparation achetée ou trouvée n'a pas de recette.
  - *(Proposé)* **Refaire** à la table : tous les gestes de la recette, dans l'ordre, pour une dose (réduire en demande deux), avec les plantes du sac (pour chacune, la première pile rangée qui en a assez) ; le temps de tous les gestes passe ; rien n'est pris s'il manque une plante. Avec d'autres plantes (une autre qualité), on obtient la même suite de gestes, pas forcément la même concentration.

## 5. Effets selon la concentration

**Les seuils sont propres à chaque composant** (tableau d'Antoine, `docs/monde/alchimie.md` § Les composants) : au-dessous du premier seuil, le composant ne fait rien ; à partir de chaque seuil, l'effet écrit apparaît. Exemples : l'Alcyne ne soigne qu'à partir de Ȼ 2,3 (la feuille de muguet en a Ȼ 1 : il faut réduire) ; la Belara purge à Ȼ 1,7, mais à Ȼ 2,4 elle plonge dans le coma ; le Débrumel aiguise l'esprit à Ȼ 0,5, rend paranoïaque à Ȼ 0,7. Doser juste, c'est tout le métier.

- **Un seul effet** : quand le tableau ne donne qu'une description, l'effet apparaît à Ȼ 1 (le tableau le dit pour Lumel, Soladune, Maillilis) *(proposé pour les autres)* ; au-delà, il dure plus longtemps ou agit plus fort, sans changer de nature.
- **Les seuils se remplacent** (Antoine, Q38) : c'est l'effet du plus haut seuil atteint qui agit. Quand le tableau répète l'effet du seuil d'avant (Ignias à Ȼ 2,3 « annule encore la fatigue »), c'est qu'il reste. Une mécanique pour **cumuler** les effets de plusieurs seuils viendra peut-être (Antoine ne l'a pas encore) : le code garde les seuils en liste, pour qu'elle puisse s'ajouter sans tout reprendre.
- **Les composants inventés** (Arnide, Amérine, Pertuisine) gardent leurs effets proposés de la première version de la fiche : Arnide (appliquée : calme coups et foulures dès Ȼ 0,5 ; bue à Ȼ 1 : maux de ventre) ; Amérine (Ȼ 1 : tonique, moins de fatigue) ; Pertuisine (Ȼ 0,5 : apaise l'esprit, nuit réparatrice).
- **Les effets proposés pour les composants du grand livre** dans la première version (Phillipenne qui calme, Soladune qui réchauffe, Malerne qui fortifie le cœur, Lumel qui luit…) sont **retirés** : le tableau d'Antoine les remplace.

**Le corps** : tant qu'il n'y a ni santé ni blessures (C-4) ni magie, M4 ne joue que les effets qui ont déjà un sens en jeu : voir dans le noir (Varbulle : la nuit s'éclaircit en gris bleuté) ; dormir (Soladune : on dort 8 heures *(proposé)*) ; la fatigue (Ignias, Virelle, Amérine : le pas est plus léger, ×1,15 *(proposé)*) ; la chance (Maillilis : relancer une fois le prochain jet raté, examiner une plante ou apprendre en travaillant ; elle se garde jusqu'à ce qu'elle serve *(proposé)*) ; la charge toxique (affichée, et la mort lente de la Phillipenne attend C-4). Les autres s'écrivent dans le grimoire et attendent leur système.

## 6. La compétence Alchimie

Elle s'appuie sur une caractéristique (règle de C-1 : jet de 1 à 100 sous compétence + caractéristique − 10 × difficulté) *(proposé)* :
- **analyser** : Alchimie + **Intelligence** (+30 à la table) ; difficulté de 0 (Meloune, la plus commune) à 5 (Lumel, Indurnette) ;
- **distiller** : le rendement (×0,5 à ×0,9) suit Alchimie + Intelligence (30 + compétence + Intelligence, en pour cent : ×0,6 à 30, *proposé*) ;
- **réduire** : la perte (10 % à 5 %) suit Alchimie + **Dextérité** ; un échec brûle la fiole (pas avant C-1 : en M4, réduire et distiller réussissent toujours, D-074) ;
- **juger** une préparation inconnue (achetée, trouvée) : Alchimie + **Perception**, sans la consommer, révèle ses composants **déjà connus**.
- On progresse en pratiquant (chaque geste réussi), en analysant, en lisant, auprès d'un maître ; sans niveaux (VISION § 7). Tant que C-1 n'est pas codé, M4 fait comme si la compétence valait 30 et chaque caractéristique 0, comme pour la botanique.

## 7. Réactions et combinaisons *(remplacé : `alchimie-trois-phases.md` § 5)*

Antoine (Q33 a) : « certains composants réagissent entre eux pour former d'autres composants ». C'est ce qui fait d'une recette une vraie suite de gestes.
- *(Proposé)* Une **réaction** se produit au **mélange** quand deux composants précis s'y trouvent chacun au-dessus d'une concentration donnée : ils disparaissent (en tout ou en partie) et un troisième apparaît. Une réaction peut être voulue (un composant qu'aucune plante ne donne) ou un piège (un mélange brut qui tourne au poison).
- Les **éléments** du tableau (feu, eau, air, terre, lumière, obscurité, ombre) et les deux **catalyseurs** (Lumini, Obscuranti) : **en attente**. J'avais proposé qu'ils donnent la clé des réactions ; Antoine a plusieurs pistes et n'a pas encore choisi (Q38, 2026-12-18). Rien n'en dépend avant les réactions.
- Les réactions se découvrent (essai, livre, maître) et s'écrivent dans le grimoire. Antoine écrira les siennes s'il le souhaite ; une table `reactions` les recevra.
- Pas en M4-5 : il faut d'abord la distillation et assez de composants extraits pour que les réactions aient de l'intérêt (M4 les réserve à une tâche à part, après les premières préparations).

## 8. Hors champ pour cette fiche

- Vendre ses potions, le prix selon la concentration : commerce (C-3).
- Les poisons en combat, les dégâts et les soins « niv. 1, niv. 2 » : combat (C-4).
- Les parties d'animaux (chasseur), les roches (mineur) : leurs fiches ; leurs composants suivent les mêmes règles.
- La magie (Malerne, Suterne, Lumel, les catalyseurs), que la note d'Antoine sur le monde annonce : à part, quand il la décrira.

## Ce que M4 en tirerait (pour le découpage de M4-5)

Dans l'ordre : préparations comme objets à composants (fiche d'objet + concentrations sauvegardées) ; trousse (piler, macérer, décanter, mélanger, diluer) ; table d'alchimiste de l'Aberu (réduire, distiller, analyser) ; boire et appliquer, avec les seuils du tableau et les effets qui ont déjà un sens en jeu (Varbulle, Soladune, Maillilis, la fatigue, la charge toxique) ; les autres s'écrivent au grimoire ; grimoire dans le carnet. Les réactions suivent. Chaque étape a son test.

**Découpage retenu** (`ROADMAP.md` M4-5a à M4-5e, D-065) : composants et préparations ; la trousse ; **user** une préparation (avancé avant la table, pour qu'on puisse jouer la boucle cueillir → piler → appliquer dès la troisième étape) ; la table d'alchimiste ; le grimoire. Les réactions attendent Q38.
