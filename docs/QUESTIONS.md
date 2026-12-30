# Questions ouvertes

Version : 0.38.0 — 2026-12-30

Réponds directement sous la question, ou dans `INBOX.md` en citant son numéro. Une question non répondue ne bloque que ce qui en dépend.

## Ouvertes

### Q50 — La fiche pêcheur (`docs/mecaniques/peche.md`)
J'ai repris ta mécanique telle que tu l'as décrite le 5 décembre et proposé le reste. Cinq points où ton avis change le code de M4-6 :
- **Le leurre qui touche le fond** « casse » : on perd **le leurre seul** (j'ai pris ça : on le rachète au pêcheur), ou **la ligne** aussi (il faut la renouer avec du crin) ?
on perd le leurre
- **Les appâts** : ver (à la houlette), mie de pain, sauterelle, vif. Ça te va, ou tu préfères une pêche au flotteur **sans appât** pour commencer (plus simple, moins de choses à porter) ?
Le joueur a le choix avec les deux et il peux aussi y avoir les leurre qui ne sont pas consomable. 
- **Voir le poisson** : j'ai mis une **ombre** dans l'eau pendant le combat (pour savoir de quel côté orienter la canne), et avant la touche seulement si la compétence est haute. Ou tu veux deviner son côté **à la ligne seule** ?
Tres bien
- **La compétence** élargit les marges (fenêtre de touche, tension, taille des prises) mais ne fait pas le geste : c'est surtout ton adresse qui compte. D'accord, ou tu veux qu'elle pèse plus (par exemple, qu'un débutant décroche souvent) ?
Non le niveau de peche ne doit pas trop jouer pour le coup c'est l'equipement/ l'adresse du joueur qui compte. peux-etre le niveau de pecheur peut etre pour la fabrication de leurre et préparation d'appat. 
- **Les espèces** (§ 4) : vairon, perche, gardon, truite, féra, omble chevalier, lotte (la nuit), brochet, truite de verre, et **le vieux brochet** du grand lac, unique, que racontent les pêcheurs. À garder, à changer, à compléter ?
*Bloque : M4-6 ne commence qu'à la fusion de la fiche ; chaque point est un réglage, aucun ne bloque seul.*
Tres bien pour un debut a completer bien sur quand ont feras d'autre endroit. 

### Q49 — Le grimoire : quand une préparation est-elle « réussie » ?
La fiche dit que le grimoire garde les **préparations réussies**, qu'on refait d'un clic à la table. J'ai choisi (M4-5e) : une préparation est réussie quand on en **use** et qu'on **sent un effet** ; sa recette (tous les gestes depuis les plantes) s'écrit alors au grimoire. Une pâte de belladone appliquée, qui fait voir la nuit, s'écrit ; une teinture trop faible, qui ne fait rien, non. Un poison, qui ne se sent pas, ne s'écrit jamais.
- Ça te va ? Ou toute préparation faite devrait s'écrire (au risque de noyer le grimoire sous les étapes intermédiaires) ? Ou c'est toi qui choisis, en jeu, de noter une recette (« Noter au grimoire » dans le sac) ?
*Bloque : rien (une ligne dans `Body.use`).*
Alors je vais te détailler ca dans l'inbox mais je veux bien un livre d'alchimie avec les composant a quoi il servent leur taux de concentration si il y en a plussieur leur utilisation (potion/ pate / huile). sachant que chacun de c'est element est a decouvrire graduellement meme pour un seul composant. Puis par la suite on auras un livre de recette avec le recette que le joueur veux sauvgarder pour les refaire rapidement si il a les ingredient ou composant dans son inventaire. 

### Q48 — La table d'alchimiste : la chance d'analyser
L'analyse (M4-5d) **use** l'exemplaire, réussie ou non. Avec la règle de la fiche (Alchimie 30 − 10 × difficulté), presque tous les composants (difficulté 3) auraient **0 %** de chance : j'ai ajouté **+30 pour les instruments** de la table, entre 10 et 95 : **60 sur 100** pour la Meloune, **30** pour la Varbulle et la plupart des autres, **10** pour le Lumel et l'Indurnette. Réduire et distiller, eux, **réussissent toujours** (pas de fiole brûlée pour l'instant).
- Ça te va ? Ou une analyse plus sûre (par exemple 80 pour la plupart, puisqu'elle coûte l'ingrédient) ?
- J'ai mis la table **contre le mur de devant**, à la place de la caisse, et non contre la cheminée comme le disait la fiche : la cuisine fait 4 × 4 cases, et devant la cheminée elle aurait pris la place de la servante. D'accord ?
*Bloque : rien (deux nombres dans `AlchemyKit`, une lettre dans la carte).*
oui tres bien apres cela va aussi dependre du niveau d'alchimie du joueur. 

### Q47 — Combien de temps dure une préparation ?
La fiche dit **une heure de jeu par dose** (et le tableau, pour la Virelle : « pendant une heure »). Codé ainsi en M4-5c. Mais une heure de jeu passe en **une minute** réelle : la pâte de belladone fait voir la nuit une minute, la Virelle allège le pas une minute.
- On garde (c'est voulu : il faut doser et reprendre) ? Ou on compte plus long, par exemple **une heure par Ȼ** (une pâte de Varbulle Ȼ 1,5 : une heure et demie), ou **toute la nuit** pour la Varbulle ?
*Bloque : rien (un nombre dans `Body`).*
De base on met une heure (avec un affichage de l'etat en cours et du temps restant) il y auras de modification du temps de la potion grace a des composant (ou notament j'avais pensé que le temps pouvais être rallongé ou concentré en fonction dans quoi on melange la potion ou quelle est la basse de notre pate) 

### Q42 — L'histoire de l'Empire : six points
En structurant ta chronologie (`docs/monde/histoire.md`, W-4) :
- **L'année du jeu** : le cinquième empereur règne depuis l'an 108, à 9 ans. En quelle année commence le jeu (peu après, l'empereur encore enfant ; ou des années plus tard) ?
- **Les noms** des cinq empereurs (et de leur dynastie) : en as-tu ? Je les appelle « le premier empereur »… en attendant.
- **La régence de 108** : « régence par sa mère et ses sœurs » : la mère de l'enfant et **ses sœurs à elle** ? ou la mère et les sœurs du défunt (la grand-mère et les tantes) ?
- **Karane** : la chronologie la fait entrer dans le « grand traité de la Sambre » après le soulèvement de 43-45 ; sa section dit « traité de la Sambre-Lys », qui n'existe qu'en 58. Entrée vers 45, ou après 58 ?
- **La capitale** : « construction du palais et des trois sœurs, 1 an » : commencée **en l'an 1**, ou faite **en un an** ?
- **Le traité de la Lys** : le fleuve est « le Lys » (masculin) dans ta description ; le traité, « de la Lys » dans la note. Je garde les deux ; à corriger ?
*Bloque : rien tant qu'on n'écrit ni dialogue ni quête qui date les choses (M7).*

### Q10 — Cases vides de VISION
§ 14 « Durée de jeu visée », § 15 « Inspirations » et § 16 « À quoi on saura que c'est réussi » sont vides. Rien ne presse, mais deux inspirations sont déjà connues : *Kingdom Two Crowns* (le rendu des arbres et de la lumière) et *La Guilde 2* (l'artisanat et le commerce). Tu peux les recopier dans § 15 avec ce que tu en prends, et y ajouter les autres.
*Bloque : rien.*

Réponse partielle (2026-12-07) : « oui je rajouterais au fur et à mesure, hésite pas à remonter si c'est bloquant ou si tu as un manque de vision ». Je garde la question ouverte comme pense-bête.

## Répondues

### Q46 — Apprendre en travaillant : la chance est trop basse
Réponse (dans QUESTIONS.md, 2026-12-24) : « c'est les pourcentages de réussite ou d'apprentissage ? Cela me paraît bien pour l'apprentissage mais bas pour de la réussite, ça fait beaucoup de perte de composant, non ? »
→ Ce sont les chances d'**apprendre** : un geste de la trousse réussit toujours, sans perte ; une leçon ratée ne coûte rien. Formule et plancher de 5 % gardés, validés : `docs/mecaniques/alchimiste.md` 0.5.0 § 4, `game/scripts/alchemy_kit.gd` (commentaire), D-073.

### Q45 — Le sud d'Aren, et ma lecture de « au détail »
Réponse (dans QUESTIONS.md, 2026-12-24) : « le nord de la péninsule est à l'Empire, c'est là où est Haudon ; en revanche le nord [lu : le sud] n'est pas à l'Empire, ainsi que l'île au bout de la péninsule. La presqu'île commence au sud des monts de Talem » ; « je ne les ai pas encore relus mais laisse-les dans le grand livre, j'apporterai les modifications au fur et à mesure ».
→ `docs/monde/regions.md` 0.8.0 (§ Les côtes : la presqu'île en crochet hors de l'Empire, l'île au bout de la péninsule ; § Au sud ; écarts tranchés, avec ma lecture de « nord ») ; glossaire 0.16.1 (baie de Haudon, Haudon) ; `alchimie.md` 0.5.1 (les ingrédients de W-9 restent, Antoine les retouchera). D-073.

### Q44 — Les duchés : trois points de géographie
Réponse (dans QUESTIONS.md, 2026-12-22) : la ria de Lyra et le golfe de Solten : « oui, c'est le nom de la baie ou de la ria » ; le massif du Ventèr et les collines de Harris : « oui, c'est le nom du massif » ; le cœur politique : « non, c'est plus complexe que cela : Corante est bien la capitale, le centre du pouvoir impérial, administratif et politique, alors qu'Atyre est le centre culturel et artistique ; elle peut former une sorte de contre-pouvoir complexe face à Corante ».
→ `docs/monde/regions.md` 0.7.0 (golfe de Solten dit aussi ria de Lyra ; collines de Harris, ou massif du Ventèr ; tableau et écarts tranchés : Corante et Atyre), `duches.md` 0.2.0 (Ulten, Laxe, Atyre, Corante), `histoire.md` 0.2.1 (Atyre), glossaire 0.16.0 (ria de Lyra, Ventèr, Corante, Atyre). « La capitale » : la ville capitale reste Cathare, hors duché (Q39) ; Corante est le siège du pouvoir.

### Q43 — Les ingrédients inventés pour les trente composants orphelins
Réponse (dans QUESTIONS.md, 2026-12-22) : « je le valide au détail » ; les composants donnés à l'hellebord, aux papouilles, au grès d'Épard, à la plume d'alcyon : « oui, je te les valide au détail » ; la grenouille jardinier : « oui » ; Épard : « je sais pas encore ».
→ les trente-trois ingrédients de W-9 sont **validés** et rangés dans `docs/monde/alchimie.md` 0.5.0 (flore, champignons, roches et minéraux, faune ; tableau des trente composants § Où on les trouve ; la règle suivie pour inventer, § Comment lire une fiche) ; `ingredients-proposes.md` retiré ; glossaire (sources des composants, étoile d'argent, grenouille jardinier, kalfé, truite de verre sans *(proposé)*). Épard reste à situer (`alchimie.md` § Ce qui reste à savoir). Ma lecture de « au détail » → Q45.

### Q41 — Le héros connaît-il déjà des composants ?
Réponse (dans QUESTIONS.md, 2026-12-22) : « pur débutant, puis il apprend les composants de chaque ingrédient au fur et à mesure qu'il travaille sur les ingrédients ».
→ `docs/mecaniques/alchimiste.md` 0.4.0 (§ Ce qu'Antoine a dit ; § 4 : aucun composant au départ, **apprendre en travaillant** : chaque geste sur une partie reconnue peut révéler un composant, *(proposé)* pour les chiffres) ; `game/scripts/alchemy.gd` (commentaire) ; `ROADMAP.md` M4-5b (critère de fin).

### Q40 — La Tambre et les montagnes du sud
Réponse (dans QUESTIONS.md, 2026-12-22) : « la Tambre est un territoire des cités-États, il est hors de l'Empire » ; les monts de Talem et le massif du Sud : « oui, ce sont les mêmes ; ce qu'il y a au sud des monts de Talem est hors de l'Empire, ce sont les territoires des cités-États ».
→ `docs/monde/regions.md` 0.7.0 (§ Le relief, § Au sud, voisins, tableau d'Aren, écarts tranchés), `histoire.md` 0.2.1 (les mercenaires de la Tambre, an 92), glossaire (Tambre, monts de Talem, massif du Sud, cités-États). Le sud de la péninsule et Haudon → Q45.

### Q39 — La description de l'Empire et la note : cinq écarts
Réponse (dans QUESTIONS.md, 2026-12-18) : Cathare : « historiquement la petite région appartenait à Corante ; à la fondation de la capitale, la ville et un petit territoire alentour sont devenus un territoire administratif indépendant de tout duché (mais toujours rattaché à l'Empire bien sûr) » ; Garle : « tu lis mal la carte : Garle est bien la capitale de Corante, elle se trouve sur le littoral de la mer Esquissien, près de la frontière d'Aren, mais bien dans Corante » ; graphies : « Lambrie / Haudon / Mondrache » ; la carte : « c'est Nebour : une ville d'une petite royauté coincée entre la mer et les montagnes ; elle possède la fameuse tour de Nebour, et les vallées et le col permettent un passage vers les autres contrées ; le pays est petit mais, par sa zone stratégique, il est important, et sous menace de l'Empire » ; « Ragte est une ville de l'Empire, du duché d'Aren, la dernière avant de rentrer en Tambre (territoire au sud) ; c'est une ville fluviale relativement tranquille » ; « les monts de Talem sont les montagnes au sud d'Aren ; de l'autre côté se trouvent les cités-États (un regroupement de cités et leur territoire) ».
→ `docs/monde/regions.md` 0.6.0 (§ Territoire : au sud, Nebour, Ragte ; § Les quatorze provinces : Garle capitale de Corante, Cathare hors duché, Haudon, Mondrache), `docs/monde/villes/cathare.md` 0.2.1, glossaire 0.12.0 (Nebour, cités-États, Tambre ; Melbour retiré). La Tambre et les deux chaînes du sud → Q40.

### Q38 — Le tableau des composants : éléments, catalyseurs, seuils
Réponse (dans QUESTIONS.md, 2026-12-18) : les éléments : « pour l'instant cela ne sert à rien ; j'avais plusieurs pistes mais je ne suis pas encore sûr de moi » ; les seuils : « le plus haut seuil remplace ceux d'en dessous, mais il faudrait une mécanique pour pouvoir cumuler ; je n'ai pas encore cette mécanique » ; « Indurnette ».
→ `docs/monde/alchimie.md` 0.3.1 et `docs/mecaniques/alchimiste.md` 0.3.0 (le plus haut seuil remplace ; l'élément reste au tableau sans règle ; les réactions par les éléments et les catalyseurs sont en attente, hors de M4-5) ; glossaire (Indurnette). En suspens, sans question nouvelle : le rôle des éléments, « obs. » et « ombre », la mécanique de cumul.

### Q37 — Croyances : les dieux
Réponse (dans QUESTIONS.md, 2026-12-17) : « non, on ne connaît pas le nom du dieu protecteur. Effectivement le domaine de l'Ancien a été fermé (le domaine est une dimension propre à chaque dieu). À Crest-Ogel, on est plus proche du dieu Suma, dieu des monts, ainsi que Catiar (il faut que je te donne plus d'infos sur les dieux). »
→ `docs/monde/croyances.md` § Les dieux nommés (le Protecteur sans nom, le domaine fermé de l'Ancien, Suma, Catiar) ; la chapelle de Crest-Ogel (M7) sera dédiée à Suma ; glossaire ; les informations à venir → `ROADMAP.md` W-10.

### Q36 — Cathare : les îles et le texte du palais
Réponse (dans QUESTIONS.md, 2026-12-17) : « sur les trois îles, par ordre décroissant, il y a la forteresse, les ambassades et l'académie ; les quartiers marchands sont bien sur la rive côté Cathare » ; le texte du palais : « la description est pas mal fausse, il ne faut pas trop la prendre en compte » ; « la Griffe pourpre ».
→ `docs/monde/villes/cathare.md` (îles, quartiers marchands sur la rive ouest ; le palais n'est qu'une inspiration, dates et noms écartés) ; glossaire.

### Q35 — L'Empire : frontières, hiérarchie et graphies
Réponse (dans QUESTIONS.md, 2026-12-17) : une **description complète** de l'Empire (mers sur trois côtés, relief, fleuves, côtes, quatorze provinces en trois groupes avec leur ville) et une **carte** (`notes/CarteEmpire.jpg`) ; hiérarchie : « très bien ; les bannerets dépendent, ils peuvent être sous des seigneurs, comtes et ducs » ; graphies : « non, regarde la description ».
→ `docs/monde/regions.md` § Territoire et § Les quatorze provinces (la description fait foi : Tyrol, Barabante, mer Esquissien, Mondrach, Lambrie, Arenteral, Valmon, Jordu, Hauden, Karnic) ; le comte au-dessus du seigneur, le banneret sous un seigneur, un comte ou un duc ; glossaire ; les écarts avec la note → Q39 ; la carte sert de carte d'ensemble (`docs/monde/README.md`, W-5).

### Q34 — Cueillette : deux choix faits en M4-1
Réponse (dans QUESTIONS.md, 2026-12-17) : (a) « oui, un jour on va agrandir la carte mais pas pour l'instant ; pour le moment il faudrait juste que les plantes soient accessibles à la cueillette pour tester les mécaniques » ; (b) « non, c'est dans le sac à herbes ».
→ (a) rien à changer : la bruyère, l'arnica et la gentiane poussent dans le pré au débouché de la gorge, où l'on peut les cueillir ; le sentier du plateau attend l'agrandissement de la carte (M8). (b) les champignons restent dans le sac à herbes.

### Q33 — Alchimie : trois choix de la fiche
Réponse (dans QUESTIONS.md, 2026-12-17) : (a) « tous les composants agissent ; il faut donc faire attention à travailler les ingrédients, sinon il y a des effets secondaires. Il faut extraire les composants des ingrédients via une décantation ou une distillation, ce qui sépare le composant le plus concentré des autres ; […] certains composants réagissent entre eux pour former d'autres composants » ; (b) « oui, la concentration = en fait la quantité : si j'ai 20 de concentration ou 0,5, je n'ai pas le même effet » ; (c) « oui ; l'analyser coûte le composant aussi ; après, il y a des effets qui ne sont pas visibles quand on essaie sur soi ».
→ `docs/mecaniques/alchimiste.md` 0.2.0 : tous les composants agissent ; décanter et distiller séparent le plus concentré ; réactions au mélange (§ 7) ; charge toxique ; l'essai sur soi ne montre que les effets visibles.

### Q32 — Le grand livre : trois restes de Q29 et Q30
Réponse (dans QUESTIONS.md, 2026-12-17) : le lupin flamboyant : « c'est bien un arbuste » ; le Lumel : « c'est une erreur de ma part, le Lumel se trouve que dans l'aubépine » (et un **tableau des composants et de leurs effets**, « un début à travailler, à compléter et à adapter ») ; l'hellebord : « c'est potentiellement un nom dont je me suis inspiré ».
→ `docs/monde/alchimie.md` 0.3.0 : lupin arbuste ; plume d'alcyon sans composant ; « Hellebord » gardé ; le tableau (43 composants, éléments, seuils) structuré § Les composants ; glossaire.

### Q31 — Botanique : trois choix de la fiche
(a) plante jamais identifiée sous une description, ou toutes nommées dès le début ; (b) une racine arrachée tue la plante ; (c) garder l'arnica, la gentiane et le millepertuis (sans composants) ou les remplacer.
Réponse (dans QUESTIONS.md, 2026-12-11) : « (a) oui pour la première, mais en revanche c'est au global : une fois que l'on connaît la plante, on la reconnaît, puis après on connaît ses composants, etc. Le coup de la reconnaissance consomme l'ingrédient. (b) non. (c) Il reste encore beaucoup de choses à inventer, donc ce sont des exemples : on peut rajouter des composants et inventer d'autres ingrédients à volonté, avec leurs composants et leurs effets. »
→ (a) une espèce reconnue l'est partout et pour toujours ; la connaissance vient par paliers (la plante, puis ses composants, puis leurs effets) ; chaque tentative d'identification ou d'analyse use un exemplaire cueilli (`botanique.md` § 3, `alchimiste.md` § 4). (b) une racine arrachée repousse en 10 jours (`botanique.md` § 1). (c) les trois plantes restent, avec des composants proposés (Arnide, Amérine, Pertuisine : `docs/monde/alchimie.md` § Ingrédients proposés). D-057.

### Q30 — Le Ȼ : que mesure-t-il ?
Réponse (dans QUESTIONS.md, 2026-12-11) : « c'est la concentration ; les composants peuvent avoir des effets différents en fonction de la concentration. Non, le Lumel est le composant présent dans la plume d'alcyon (l'oiseau). »
→ Le Ȼ est la **concentration** d'un composant dans une partie ; la qualité de la cueillette la multiplie (×0,5 à ×1,5) ; une préparation garde ses composants à leur concentration, que les gestes de l'alchimiste font monter ou descendre ; chaque composant a des effets par palier (faible, moyen, fort) : `docs/mecaniques/alchimiste.md`. Le Lumel de la plume ne ramène ni à une aubépine ni au nid ; ce qu'il fait, alors : Q32.

### Q29 — Le grand livre : quelques graphies
Réponse (dans QUESTIONS.md, 2026-12-11) : Phillipenne : « c'est un seul composant, le bon nom est Phillipenne » ; lupin flamboyant : « lupin, et c'est un champi » ; grès d'Épard : « oui, c'est un lieu » ; forelle à tête bleue : « champi » ; bruyère de Fernouille : « nom propre ».
→ Appliqué dans `docs/monde/alchimie.md` et le glossaire. Restent l'hellebord (pas de réponse) et le lupin, dont la note fait un arbuste : Q32.

### Q28 — Quand un propriétaire permet de se servir : tout le coffre, ou seulement ce qu'il a dit ?
Dans « Le fer de la jument » (M3-8), le forgeron dit « prends un fer dans mon coffre ». Je l'avais fait au plus simple (tout le coffre, toute la partie) et proposé (a) garder, (b) seulement l'objet nommé et le nombre dit, (c) comme (b) et la permission tombe à la fin de la quête.
Réponse (dans QUESTIONS.md, 2026-12-09) : « on met sur B les coffres sont accessibles sauf si fermés à clé (on fera un mini jeu de crochetage plus tard) ».
→ Lu comme : **option (b)** ; un coffre s'ouvre toujours (prendre ce qui n'est pas permis reste un vol), sauf s'il est **fermé à clé**. Appliqué en M3-10 (PR claude/m3-permission-objet) : `~ permets carte x,y objet [N]`, la permission se consomme, le reste se vole ; D-055. Les coffres fermés à clé et le crochetage sont notés dans `MECANIQUES.md` § Idées (« Serrures et crochetage ») et dans `ROADMAP.md` § Plus tard.

### Q27 — Les repères de quête : précis, ou une zone ?
Réponse (dans QUESTIONS.md, 2026-12-08) : « je pense qu'il faut prévoir le système de repère et de zone mais ne pas l'utiliser systématiquement : si la description est retrouvable dans la quête, alors le joueur pourra se retrouver sans repère ».
→ M3-6 : trois repères au choix de l'auteur, étape par étape — précis (`repere : auberge 93,29`), **zone** (`repere : zone auberge 132,40 5`, disque pâle sur la mini-carte), PNJ (`repere : pnj jardinier`) — ou aucun. La quête des pommes n'en met pas à la première étape (les pommes sont sous les yeux), une zone à la seconde (`game/quetes/LISEZMOI.md`, `DA.md` « Repère en zone », D-052).

### Q26 — Le journal des quêtes : quelle voix, et peut-on abandonner ?
Réponse (dans QUESTIONS.md, 2026-12-08) : « rien ne sert d'abandonner une quête ; en revanche il faut les trier par lieu et importance pour pouvoir cacher celles qu'on ne veut pas voir pour le moment. Je veux bien à la première personne, comme si le héros notait dans un journal intime ».
→ M3-6 : textes d'étape à la première personne (chaque étape garde sa page dans le journal) ; pas d'abandon ; ligne `lieu : …` dans chaque quête, journal rangé par lieu puis par importance, onglet « Masquées » (touche H pour masquer ou remontrer) ; une quête masquée n'est plus suivie (D-052).

### Q25 — Au lancement : reprendre la partie ou en commencer une ?
Réponse (dans QUESTIONS.md, 2026-12-08) : « B, plus tard ».
→ Un écran titre sobre (« Continuer », « Nouvelle partie », « Quitter ») : tâche ajoutée à M13 (finitions) dans `ROADMAP.md`. D'ici là, le jeu démarre sur une nouvelle partie.

### Q24 — Les objets posés par terre : assez petits ?
Réponse (dans QUESTIONS.md, 2026-12-07) : « effectivement A pour tout objet posé par terre ou jeté ; en revanche, lorsque ce sera un élément à ramasser type plante ou carcasse à dépecer, il faudrait un dessin ».
→ Les objets posés ou jetés gardent leur icône à pleine taille (`DA.md` § Interface « Objets au sol », plus marqué *proposé*). Les ressources à récolter (plantes, champignons, carcasses à dépecer) auront leur propre dessin dans le monde : noté dans `DA.md` et dans `ROADMAP.md` M4 (récolte), avec les fiches de métier (C-7a).

### Q23 — Les sacs spécialisés : combien à la fois, et combien ils allègent ?
Réponse (dans QUESTIONS.md, 2026-12-07) : « ça me va » : deux sacs spécialisés (ceinture, bandoulière), un sac ordinaire compte la moitié du poids de son contenu, un beau sac un tiers ; un objet d'un autre type n'y entre pas.
→ Appliqué en M3-2 (PR claude/m3-inventaire) : `MECANIQUES.md` § « Ce qu'on porte », champs `accepte`, `contenance`, `compte` des fiches (`game/objets/LISEZMOI.md`), D-046.

### Q22 — La monnaie : graphies et métaux
Réponse (dans QUESTIONS.md, 2026-12-07) : « ob en or, des obs, et tournois une grosse pièce avec plusieurs métaux, notamment de l'or ». Graphie « liard » retenue (pas d'objection).
→ `docs/monde/monnaie.md`, `docs/monde/glossaire.md`. Le métal de la piastre n'est pas précisé : je le laisse en blanc, rien n'en dépend avant qu'on dessine les pièces.
Complément (INBOX du 2026-12-07) : piastre en **fer**, tournoi en **or et obsidienne noire** → pièces dessinées en M3-3b.

### Q21 — La monnaie de l'Empire
Réponse (dans QUESTIONS.md, 2026-12-07) : 16 piastres = 1 denier (pièce de bronze) ; 8 deniers = 1 liard (pièce d'argent) ; 16 liards = 1 ob ; 8 obs = 1 tournoi. Ordres de grandeur : 1 piastre ≈ 40 centimes, 1 denier ≈ un repas (6 €), 1 liard ≈ deux ou trois nuits à l'auberge (50 €), 1 ob ≈ un salaire de paysan (800 €), 1 tournoi ≈ un attelage (deux chevaux, carriole et sangles). Il y a aussi des monnaies étrangères.
→ `docs/monde/monnaie.md`, `docs/monde/glossaire.md`, valeurs des objets en piastres (`game/objets/LISEZMOI.md`, D-045). Graphies et métaux : Q22.

### Q20 — Inventaire : au poids ou en cases ?
Réponse (dans QUESTIONS.md, 2026-12-07) : la grille est trop contraignante, le poids seul trop libre et fourre-tout ; un **sac global au poids**, plus des **sacs spécialisés** qu'on gagne et qu'on équipe selon ses besoins (sac à herbes, sac à potions, casier à poissons) ; eux aussi au poids, mais ils **réduisent le poids** des objets du bon type.
→ `MECANIQUES.md` § Inventaire et objets (« Ce qu'on porte »), `ROADMAP.md` M3-2, étiquettes de type dans les fiches d'objets (M3-1, D-045). Chiffres proposés : Q23.

### Q19 — Caractéristiques : et la Force ?
Réponse (dans QUESTIONS.md, 2026-12-07) : « oui c'est bien ça pour le calcul ; je me suis trompé : pour moi force = constitution ».
→ `MECANIQUES.md` § Idées (« Caractéristiques et jets ») et `ROADMAP.md` C-1 : cinq caractéristiques, l'athlétisme repose sur la Constitution ; jet de 1 à 100, chaque point de difficulté vaut −10, réussite si le dé est sous le total.

### Q18 — Des noms pour les habitants ?
Réponse (dans QUESTIONS.md, 2026-12-07) : « ce sera à mettre dans une seconde partie "vie", où ce sera plus avancé ; pour les PNJ on construira leur caractère et leur histoire ; pour l'instant on reste comme ça, c'est bon ».
→ Les six habitants gardent leur rôle pour nom, leurs répliques, couleurs et horaires restent tels quels. Noms, caractères et histoires des PNJ : plus tard, avec les histoires (C-5, M7).

### Q17 — L'auberge en complexe : quelle taille, quels bâtiments ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « oui, on peut essayer d'être à l'échelle 1 pour 1. Pour le complexe, ta description est bien ; le forgeron pas trop loin pour les fers ; une grande cheminée et une cuisine pour pouvoir exercer le métier de cuisinier. »
→ `DA.md` § Échelle des bâtiments (règle 1 pour 1 confirmée) ; la cuisine devient l'aile en L de l'auberge, avec sa grande cheminée (PR claude/m2-batiments-relief, M2-4c) ; `ROADMAP.md` M2-4d (forge de maréchal-ferrant près du complexe) et M2-6 (cuisine meublée pour le métier de cuisinier, C-7a).

### Q16 — Des séances plus longues, plusieurs tâches à la fois ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « Option B » : une séance livre un lot cohérent de tâches dans une seule PR.
→ `CLAUDE.md` § 2 et § 3 modifiés dans la PR claude/m2-grand-lac (s'applique après sa fusion). À faire par Antoine : le texte de la séance planifiée dit encore « UNE seule tâche » ; le remplacer par « un lot cohérent de tâches (CLAUDE.md § 3) ».

### Q15 — Que je fusionne moi-même mes PR ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « non mais on oublie, je valide à chaque fois ». Option (a) : rien ne change, Antoine fusionne.

### Q14 — Qui vit à l'auberge et à Crest-Ogel ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « pour Crest-Ogel je n'ai rien de prévu spécialement, donc tu peux tout inventer si tu le souhaites ; relis dans Empire la culture de Geberg pour t'inspirer ; tu peux aussi rajouter un forgeron. On va aussi agrandir le lac (de beaucoup) pour faire une cabane de pêcheur. »
→ `ROADMAP.md` M2-8 (forgeron ajouté, habitants inventés et marqués *proposé*), M2-3b (grand lac et cabane du pêcheur, PR claude/m2-grand-lac).

### Q13 — Le calendrier : des noms pour les jours ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « ce sera plus un calendrier lunaire ».
→ `MECANIQUES.md` § Idées (« Calendrier lunaire »). Les noms des lunes et des jours restent à trouver : je les proposerai le moment venu, marqués *(proposé)*. En attendant, l'horloge garde « Jour N ».

### Q12 — Intérieurs : une carte à part, ou sur place sans le toit ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « une carte à part, oui ».
→ `ROADMAP.md` M2-5 (cartes d'intérieur à part, fondu au noir).

### Q11 — Toits : faîtage parallèle à la façade ou pignon sur la cour ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « les bâtiments importants, je pense que c'est bien d'avoir le toit de face, et on montre les pignons sinon. Le style des maisons est pas mal mais il ne faut pas que la pierre : c'est pour les bâtiments assez riches, sinon c'est bois complet aussi. »
→ `DA.md` § Bâtiments, `ROADMAP.md` M1-5 (toit de face pour l'auberge, pignon pour les maisons) et M1-5b (maison tout en bois).

### Q9 — Son et musique
Réponse (dans QUESTIONS.md, 2026-12-05) : « pour l'instant c'est pas la prio mais on va prendre du libre de droit ». Ambiances et bruitages libres (CC0), musique libre créditée, chaque licence notée dans `DECISIONS.md`.
→ `DECISIONS.md` D-016, `ROADMAP.md` « Plus tard ».

### Q7 — Orthographe de l'auberge et du village
Réponse (dans QUESTIONS.md, 2026-12-05) : « Aberu » est le nom de l'auberge, un **ancien mot savoyard pour l'abreuvoir**. Les graphies **l'Aberu** et **Crest-Ogel** ne sont pas contestées : je les retiens.
→ `docs/monde/glossaire.md`, `ROADMAP.md` M1-6 (abreuvoir de pierre devant l'auberge, *proposé*).

### Q8 — Pilier 3 de VISION.md
Réponse (2026-12-05) : Antoine a écrit lui-même le pilier 3 dans `VISION.md` (« libre de qui tu es » : répondre aux problèmes de bien des façons, avoir de l'influence par ses exploits, sa richesse, sa connaissance ou sa force). Les histoires peuvent nous emmener ailleurs, ou l'on peut rester et monter son commerce (partie à développer plus tard).
→ `MECANIQUES.md` § Validées.

### Q2 — Mécanique centrale
Réponse (INBOX du 2026-12-05) : être **libre de ce qu'on veut être** ; le combat n'est pas la solution à tout, on peut devenir artisan (référence : mécaniques de *La Guilde 2*). Ce qu'on fait le plus souvent : **explorer**, les lieux comme les personnages et leurs histoires, grandes ou petites ; c'est en se mêlant à ces histoires qu'on combat, tisse des relations, commerce, ou les trois.
→ `MECANIQUES.md` § Validées, idée « Artisanat » (tâche C-7), question Q8 pour `VISION.md`.

### Q3 — Résolution et taille du héros
Réponse (INBOX du 2026-12-05) : « on peut le faire plus grand ».
→ Personnages en **16 × 32 px** (tâche M1-1b, `DA.md` § Format).

### Q4 — Combat
Réponse (INBOX du 2026-12-05) : **au tour par tour**, qui permet des mécaniques de combat plus profondes.
→ `MECANIQUES.md` § Validées, tâche C-4.

### Q5 — Quel « Kingdom » comme référence de réalisme ?
Réponse (INBOX du 2026-12-05) : « c'est exactement ça ma réf » (lu comme : **Kingdom Two Crowns**) ; ce sont **les arbres** qui paraissaient naïfs. Les graphismes doivent pouvoir faire un **effet « waouh »** dans certaines zones (peut-être des **panoramas**) : l'exploration est un élément principal, il faut la récompenser, par de grands paysages comme par de petits coins au bord d'un ruisseau. La DA doit permettre des **paysages et des ambiances variés** (d'où l'importance de la lumière).
→ `DA.md` § Intentions, `MECANIQUES.md` idée « Panoramas », tâche M1-2 (arbres en priorité).

### Q6 — Noms du village et de l'auberge
Réponse (INBOX du 2026-12-05) : région de Geberg, **montagneuse avec de nombreux lacs** (style Alpes) ; l'auberge est **l'auberge de l'Aberu**, le village **Crest-Ogel** (graphies à confirmer, Q7).
→ `docs/monde/glossaire.md`, `docs/monde/regions.md` § Geberg, tâches M1-6 et M1-8.

### Q1 — Nom du jeu
Réponse (2026-12-05) : **Athlan**, nom du dépôt GitHub choisi par Antoine. Nom de travail, à confirmer.
