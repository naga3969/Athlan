# Écrire une fiche d'objet

Version : 0.7.1 — 2027-01-02

Un fichier `.txt` par **catégorie** (le nom du fichier est la catégorie), et dans chaque fichier une petite fiche par objet. Les tests vérifient chaque fichier : une faute de format fait échouer `tools/check.sh` avec le nom du fichier et le numéro de la ligne.

## Les catégories (un fichier chacune)

| Fichier | Onglet de l'inventaire | Exemples |
|---|---|---|
| `outils.txt` | Outils | faucille, hache, canne à pêche, lanterne |
| `armes.txt` | Armes | (plus tard) |
| `vetements.txt` | Vêtements | chaperon |
| `nourriture.txt` | Nourriture | pain, fromage, truite |
| `ingredients.txt` | Ingrédients | plantes, parties d'animaux, bases de l'alchimie |
| `preparations.txt` | Préparations | extrait, pâte, potion, huile (M4-12) |
| `matieres.txt` | Matières | bois, cuir, laine, minerai |
| `objets.txt` | Objets | chandelle, corde, clé, sac à herbes |
| `quete.txt` | Quête | ne se jette pas, ne se vend pas |

Un fichier absent est une catégorie vide. Un fichier d'un autre nom est refusé.

## Une fiche

```
== pain_seigle
nom : Pain de seigle
poids : 0,5
valeur : 5 piastres
types : aliment
Une miche dense et brune, cuite au four banal.
Elle tient au corps toute une journée de marche.
```

| Ligne | Effet |
|---|---|
| `== pain_seigle` | Ouvre la fiche. L'**identifiant** : minuscules sans accent, chiffres, `_`. Il doit être unique dans tout le dossier (c'est lui qu'on écrit dans les coffres, les dialogues et les quêtes). |
| `nom : Pain de seigle` | Le nom affiché. **Obligatoire.** |
| `poids : 0,5` | En kilos : `2`, `0,5`, `0,05` (virgule ou point, trois chiffres après au plus, `kg` facultatif). **Obligatoire.** |
| `valeur : 1 liard 4 deniers` | Valeur de base en pièces de l'Empire : `piastre`, `denier`, `liard`, `ob`, `tournoi` (au singulier ou au pluriel), une ou plusieurs ; `aucune` pour un objet sans valeur. **Obligatoire.** |
| `types : plante, poisson` | Facultatif. Étiquettes de type (minuscules sans accent), séparées par des virgules ou des espaces. Les **sacs spécialisés** s'en servent (Q20) : le sac à herbes allège ce qui porte `plante`. |
| `emplacement : main` | Facultatif (M3-2). Où l'objet s'équipe : `main`, `autre_main`, `tete`, `corps`, `pieds`, ou `sac` (un sac spécialisé, porté à la ceinture ou en bandoulière). Sans ce champ, l'objet ne s'équipe pas. Une lumière (`types : lumiere`) tenue dans l'autre main éclaire la nuit. |
| `accepte : plante` | Pour un sac seulement (`emplacement : sac`), **obligatoire** : le type d'objet qu'il prend (un seul). |
| `contenance : 3` | Pour un sac seulement, **obligatoire** : ce qu'il contient au plus, en kg de poids réel. |
| `composants : varbulle 1 · phillipenne 0,25` | Facultatif (M4-5a). Les composants de l'objet et leur concentration en Ȼ, recopiés du grand livre (`docs/monde/alchimie.md`), séparés par `·` ou `;`. L'identifiant est celui de `game/alchimie/composants.txt` ; un composant inconnu fait échouer les tests. La qualité de cueillette multiplie ces concentrations. |
| `base : pate · durée 2 · force 0,8` | Facultatif (M4-12a). L'objet est une **base** d'alchimie : ce qu'il donne (`pate`, `potion` ou `huile`), ce qu'il fait à la durée (×2) et à la concentration (×0,8). |
| `compte : 1/2` | Pour un sac seulement, **obligatoire** : la part du poids de son contenu qui compte dans la charge (Q23 : `1/2` pour un sac ordinaire, `1/3` pour un beau sac). |
| toute autre ligne | La **description**, celle qu'on lit en examinant l'objet. **Obligatoire.** Plusieurs lignes se mettent bout à bout. |
| `# …` | Commentaire (ignoré). |

Les champs viennent avant la description. La première ligne de description ne doit pas commencer par « un mot : » (elle serait prise pour un champ inconnu).

Types en usage : `plante`, `champignon` (M4-1 : un champignon porte aussi `plante`, pour aller dans le sac à herbes), `poisson`, `minerai`, `bois`, `outil`, `lumiere`, `sac`, `vetement`, `alchimie` (M4-5b : la trousse d'alchimiste ; E Ouvrir dans le sac ouvre sa fenêtre), `appat` (M4-6a : E Monter dans le sac le met à l'hameçon ; un `poisson` peut l'être aussi, comme le vairon, M4-6b). On peut en inventer : un type ne fait rien tant qu'aucun sac ou métier ne le regarde.

## La monnaie

16 piastres = 1 denier ; 8 deniers = 1 liard ; 16 liards = 1 ob ; 8 obs = 1 tournoi (`docs/monde/monnaie.md`). Repères : un repas ≈ 1 denier, deux ou trois nuits à l'auberge ≈ 1 liard. Le jeu compte en piastres et affiche les plus grandes pièces possibles.

## L'icône

Chaque objet a une icône de 16 × 16, dessinée dans `tools/assetgen/items.py` (grille de lettres, une lettre par couleur de la palette) sous le même identifiant. Un test vérifie que chaque fiche a son icône : un nouvel objet demande donc aussi son dessin (`python3 tools/assetgen/build.py`, puis la planche `docs/apercu_objets.png`).

## Exemple de sac

```
== sac_herbes
nom : Sac à herbes
poids : 0,3
valeur : 4 deniers
types : sac
emplacement : sac
accepte : plante
contenance : 3
compte : 1/2
Une petite besace de toile cirée…
```

Un objet du type accepté va tout seul dans le sac tant qu'il reste de la place, sinon dans le sac principal ; un objet d'un autre type n'y entre pas.

## Les préparations

Un extrait, une pâte, une potion, une huile n'ont pas de composants dans leur fiche : chaque exemplaire porte les siens dans sa **clé de pile**, en dixièmes de Ȼ, du plus concentré au moins concentré, après sa base : `pate#saindoux:varbulle=9+phillipenne=2` (Varbulle Ȼ 0,9, Phillipenne Ȼ 0,2, dans du saindoux) ; un extrait n'a pas de base : `extrait#varbulle=9`. C'est cette clé qu'on écrit dans un coffre ou un `--give` de capture. Deux préparations égales s'empilent ; un exemplaire = une dose.

## Pas encore lu

L'usure viendra avec les métiers (C-7, M4) : de nouveaux champs s'ajouteront à la fiche. La qualité et la fraîcheur sont dans la clé de pile (M4-3).
