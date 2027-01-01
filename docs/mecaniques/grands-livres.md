# Les grands livres (C-9, validée par la fusion de la PR #67 et les réponses à Q51 le 2026-12-30)

Version : 0.2.1 — 2026-12-31

Une façon unique de découvrir le monde et de s'en souvenir : tout élément du monde (plante, composant, poisson…) a une **fiche de caractéristiques**, qui se remplit ligne par ligne dans un **grand livre**. Antoine l'a validée (« en phase avec ce que tu as fait pour les grands livres », INBOX ; Q51 : touche **L**, des livres qui ne sont **pas des objets** et ne se perdent pas, le chiffre exact à l'**analyse** seulement). Les chiffres restent des réglages de départ. **En jeu** : le livre de la flore et de la faune (M4-11a), celui de la faune aquatique (M4-11e).

**Ce qu'Antoine a demandé** (INBOX du 2026-12-30, réponse à Q49) :
- des **« grands livres »** : des grimoires **que le joueur a**, et qui se remplissent au fur et à mesure qu'il découvre des éléments du monde ;
- le **grand livre d'alchimie** : tous les composants découverts et leurs caractéristiques : à quoi ils servent, leurs taux de concentration s'il y en a plusieurs, leur utilisation (**potion, pâte, huile**) ;
- le **grand livre de la flore et de la faune** : tous les ingrédients et leurs caractéristiques : où on les trouve, leurs composants avec leur concentration, etc. ;
- le **grand livre de la faune aquatique**, pour les pêcheurs : les poissons, leur taille, où on les trouve, etc. ;
- une **fiche de caractéristiques pour tout élément du monde**, en prévoyant la place pour d'autres éléments et d'autres livres ;
- **chaque caractéristique se découvre petit à petit**, « même pour un seul composant », et se note dans le livre ;
- on **consulte** le livre et on **recherche** dedans ;
- chaque livre a sa **barre de progression** ;
- « par la suite », un **livre de recettes** : les recettes **que le joueur veut sauvegarder**, pour les refaire vite s'il a les ingrédients ou les composants dans son inventaire.

Ce que les livres absorbent : l'**herbier** (M4-2, fait en M4-11a) et le **grimoire** (M4-5e), deux onglets du carnet (J). Rien de ce que le joueur y a appris ne se perd.

## L'idée en une phrase

Un livre n'est pas une encyclopédie qu'on débloque : c'est **ce que le héros sait**, écrit de sa main, avec ses trous. Une ligne « ? » dit qu'il y a quelque chose à apprendre, et donne envie d'y retourner.

## 1. Livre, page, ligne

- Un **livre** regroupe des **pages** ; une page = **un élément** du monde ; une page a des **lignes**, une par caractéristique.
- Une page a trois états :
  | État | Ce qu'on voit | Quand |
  |---|---|---|
  | **ignorée** | rien dans la liste ; elle compte seulement dans la barre | jamais rencontrée |
  | **aperçue** | le titre provisoire (« clochettes pourpres »), son dessin, le reste en « ? » | rencontrée, pas reconnue |
  | **ouverte** | le vrai nom, les lignes apprises en clair, les autres en « ? » | reconnue |
- Une **ligne** est **inconnue** (« Racine : ? ») ou **sue**. Quelques-unes ont un état de plus, **à peu près** : « de la Varbulle, beaucoup » avant « Varbulle Ȼ 1 ».
- **Ce qui est su l'est pour toujours et partout** (règle déjà posée, Q31 a).
- Chaque ligne sue garde **comment on l'a apprise** (« en l'analysant à la table », « m'a dit la servante »), comme le grimoire aujourd'hui.

## 2. Les fiches de caractéristiques

### Le grand livre d'alchimie (une page par composant)
| Ligne | Exemple (Varbulle) | On l'apprend |
|---|---|---|
| Nom | Varbulle | en travaillant une plante reconnue, à l'analyse (déjà en jeu) |
| Usage | vision nocturne | au **premier effet senti**, par un livre ou un maître |
| Élément | aucun | à l'**analyse** ; ne sert à rien pour l'instant (Q38) |
| Un seuil par ligne | Ȼ 1 : voir dans le noir | en le **sentant** sur soi (déjà en jeu) ; par un livre ou un maître pour ce qui ne se sent pas (Q33 c) |
| Un usage par ligne : **potion**, **pâte**, **huile** | pâte : agit ; potion : agit ; huile : ? | en l'essayant de cette façon |
| Où je le trouve | racine de belladone Ȼ 1 | se remplit tout seul depuis le livre de la flore et de la faune |

- Ces trois lignes viennent de la refonte de l'alchimie (`alchimie-trois-phases.md` § 4, en jeu). Une ligne de plus par **conjonction** trouvée, sur les pages de ses trois composants (§ 5, déjà au grimoire).

### Le grand livre de la flore et de la faune (une page par ingrédient)
| Ligne | Exemple (belladone) | On l'apprend |
|---|---|---|
| Nom et dessin | Belladone | en la reconnaissant (déjà en jeu) |
| Milieu | lisières de forêt humide | en la reconnaissant |
| Lieux | la gorge de l'Aberu | en la cueillant là : un lieu de plus à chaque nouvel endroit |
| Saison | du printemps à l'automne | par un livre ou un habitant ; hors barre tant que le jeu n'a pas de saisons |
| Ce qu'on en prend, et l'outil | baies, fleur, racine (houlette) | en prenant chaque partie |
| Composants, **une ligne par partie et par composant** | racine : Varbulle Ȼ 1 | *à peu près* en travaillant cette partie, si le composant est connu ; *exactement* à l'analyse |
| Notes du héros | « Haute comme un homme… » | en la reconnaissant |

- Les **champignons**, les **roches** et les **produits d'animaux** y ont aussi leurs pages : c'est le livre de *tout ce qui sert d'ingrédient*. Ses chapitres : Flore, Champignons, Roches, Faune (ceux de `docs/monde/alchimie.md`).
- **Un changement** (en jeu depuis M4-11a) : le grimoire montrait d'un coup toutes les sources d'un composant connu, avec leur concentration exacte. Ici, chaque source se gagne, partie par partie : c'est le « graduellement » d'Antoine. Le sac suit la même règle.

### Le grand livre de la faune aquatique (une page par poisson)
| Ligne | Exemple (perche) | On l'apprend |
|---|---|---|
| Nom et dessin | Perche | à la première prise |
| Eau | lac, près des roseaux | à la première prise |
| Heure | le jour | après trois prises, ou par le pêcheur |
| Technique et appât | flotteur au ver | en la prenant ainsi : une ligne par façon qui marche |
| Taille | de 0,1 à 0,6 kg | après trois prises |
| **Ma plus belle** | 0,42 kg, au ponton | se met à jour ; hors barre |
| Combat | tire peu | à la première prise |
| Ce qu'on en tire | rien, ou écailles : Baremis Ȼ 0,5 | en l'écaillant, puis à l'analyse |

- Un poisson **vu ou raconté** par le pêcheur, jamais pris, ouvre une page *aperçue* : c'est ainsi qu'on apprend l'existence du vieux brochet (`peche.md` § 7).
- La **truite de verre**, qui est aussi un ingrédient, n'a qu'**une page**, ici ; le livre d'alchimie y renvoie.

### Le livre de recettes *(par la suite)*
- C'est le joueur qui **choisit** ce qu'il garde (Antoine, Q49) : après avoir fait une préparation, « Garder la recette », dans le sac ou à la table. Il peut lui donner un **nom** et l'effacer.
- Une page dit les gestes dans l'ordre, ce que la recette donne, et **ce qu'il me manque** d'après l'inventaire. **Refaire** reste à la table (déjà en jeu), et gagne le départ depuis une préparation déjà dans le sac.
- **Pas de barre** : le livre n'a pas de fin, puisque les recettes sont celles du joueur.
- En attendant qu'il existe, l'écriture automatique de M4-5e reste (une préparation dont on sent un effet s'écrit).

### Et après
Tout nouvel élément arrive avec sa liste de lignes, et tout nouveau livre est une liste de pages : on n'écrit pas d'écran neuf. Candidats *(proposés)*, chacun avec sa fiche de métier : **bestiaire** (chasseur), **minéraux et métaux** (mineur, forgeron), **cuisine** (plats et bonus), **lieux et panoramas** (l'exploration, pilier 2), **peuples et croyances**.

## 3. Comment on apprend

| Façon | Ce qu'elle donne |
|---|---|
| **Faire** : cueillir, travailler, pêcher, essayer sur soi | la ligne du geste qu'on vient de faire |
| **Analyser** à la table | la concentration exacte et l'élément |
| **Lire** un livre imprimé (objet, acheté ou trouvé) | plusieurs lignes d'un coup, sur quelques pages |
| **Écouter** : maître, pêcheur, habitant | une ligne à la fois, par un dialogue |

- Une ligne apprise s'**annonce** discrètement, comme un échange : « Grand livre — Belladone : la racine contient de la Varbulle ». Plusieurs lignes d'un coup tiennent en une annonce.
- Un livre imprimé peut **se tromper** *(idée, plus tard)* : la ligne se corrige quand on vérifie soi-même.

## 4. La barre de progression

- Chaque livre a la sienne : **lignes sues sur lignes à savoir**, en pour cent, avec le compte des pages (« 7 pages sur 10 »). Une ligne *à peu près* vaut une demi-ligne.
- Elle ne compte que **ce qu'on peut apprendre dans le jeu tel qu'il est**. Aujourd'hui, le jeu connaît 46 composants, mais 13 seulement se trouvent dans une plante qu'on peut cueillir : une barre sur 46 resterait bloquée sous 30 %. Le total grandit donc avec le monde, et une barre pleine peut redescendre quand une mise à jour ajoute des plantes.
- Elle **ne dit pas** le nom de ce qui manque.
- **Pas de récompense chiffrée** : savoir est la récompense. Un livre bien rempli pourra intéresser un maître ou un acheteur (C-2, C-3).

## 5. L'écran

```
┌ Grands livres ─────────────────────────────────────────────────────┐
│ Alchimie   Flore et faune   Faune aquatique   Recettes             │
│ ▓▓▓▓▓▓▓░░░░░░░░░░░░  38 %            7 pages sur 10    F Chercher  │
│ FLORE                    │ [dessin]  Belladone                     │
│   Airelle                │           Milieu : lisières humides     │
│ ▸ Belladone              │           Vue : la gorge de l'Aberu     │
│   clochettes blanches ?  │ Baies : ?                               │
│ CHAMPIGNONS              │ Fleur : ?                               │
│   Forelle à tête bleue   │ Racine : Varbulle, beaucoup · ?         │
│                          │ « Haute comme un homme… »               │
└──────────────────────────┴──────────────────────────── L Fermer ───┘
```

- **Touche L** (« livres »), libre et à la même place en AZERTY et en QWERTY. Le **carnet (J)** ne garde que les quêtes : ses cinq onglets tiennent déjà juste, et d'autres livres viendront.
- Même planche et mêmes gestes que le carnet (`DA.md` § Interface) : gauche et droite changent de livre, haut et bas de page.
- **Chercher** (F, ou Entrée) : on tape quelques lettres et la liste se réduit aux pages qui les contiennent, **dans tous les livres** à la fois, sans tenir compte des accents ni des majuscules. La recherche porte sur **ce qu'on sait** : « varbulle » trouve la belladone seulement si l'on sait que la belladone en contient. Échap efface.
- **Suivre un renvoi** : E sur un nom en accent ouvre sa page (de la racine de belladone à la Varbulle, et retour).
- Les livres sont **toujours avec soi** : ils ne pèsent rien et ne se perdent pas.

## 6. Pour le code

- Un livre se **déclare** : son titre, d'où viennent ses pages (`PlantDB`, `AlchemyDB`, bientôt les poissons) et la liste de ses lignes. Un même écran (`BooksScreen`) dessine tous les livres.
- Une ligne a un **identifiant** stable (`flore/belladone/racine/varbulle`), qui sert à la sauvegarde, aux dialogues (`~ apprends flore/…`) et aux conditions de quête.
- Le savoir déjà tenu par `Botany` et `Alchemy` **reste là où il est** : le livre le lit. Seules les lignes nouvelles s'ajoutent à la sauvegarde. Une ancienne sauvegarde garde ses plantes, ses composants, ses effets et ses recettes ; les sources déjà affichées par le grimoire reviennent *à peu près*.
- Un test vérifie que **toute ligne comptée peut s'apprendre** (sinon la barre ment).

## 7. Hors champ pour cette fiche

- La **durée** d'une préparation selon sa base, et l'**huile** : `alchimie-trois-phases.md`.
- La vente ou le vol d'un livre, les livres faux : commerce (C-3), réputation (C-2).

## Ce que M4 en tirerait (M4-11)

Dans l'ordre, chaque étape avec son test et ses captures :
1. **M4-11a Le cadre et la flore** : livres, pages, lignes, sauvegarde ; l'écran (L) avec le livre de la flore et de la faune ; l'herbier y déménage ; composants par partie, à peu près puis exacts.
2. **M4-11b L'alchimie** : le livre d'alchimie remplace la partie « composants » du grimoire ; usage par potion ou pâte ; renvois d'un livre à l'autre.
3. **M4-11c Barre et recherche** : la barre de chaque livre, la recherche, l'annonce des lignes apprises.
4. **M4-11d Le livre de recettes** : garder, nommer, effacer, ce qu'il me manque.

Le livre de la **faune aquatique** vient avec les premiers poissons (M4-6a) : faire M4-11a avant la pêche évite d'écrire deux fois son écran.
