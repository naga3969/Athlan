# Légende des cartes — version 0.4.0

Une carte est un fichier texte avec deux calques de même taille. Un caractère = une case de 16 × 16 px.
Les lignes qui commencent par `#` sont des commentaires.

## [terrain]

| Car. | Terrain | Texture |
|---|---|---|
| `.` | herbe | `assets/terrains/grass.png` |
| `:` | terre battue | `assets/terrains/dirt.png` |
| `#` | pavés | `assets/terrains/cobble.png` |
| `~` | eau dormante (mare) | `assets/terrains/water.png`, animée par le shader du sol |
| `>` `<` `^` `v` | eau courante, le caractère donne le sens du courant (est, ouest, nord, sud) | idem |

Un chemin de terre (`:`) long dans un sens et large de 2 à 4 cases dans l'autre reçoit des **ornières** dans son sens, tracées par le shader ; pas d'ornières aux croisements ni sur les petites taches. L'herbe (`.`) reçoit des fleurs par plages, sans rien à écrire dans la carte.

L'eau ne se traverse pas à pied. Ses bords sont déformés comme les autres terrains ; le shader ajoute des hauts-fonds clairs côté eau et une berge mouillée côté terre. Le héros ne peut pas démarrer dans l'eau.

## [objets]

| Car. | Objet | Remarque |
|---|---|---|
| `.` | rien | |
| `@` | départ du héros | un seul par carte |
| `N` | aubergiste (PNJ) | |
| `B` | tonneau | |
| `C` | caisse | |
| `T` | feuillu (chêne) | environ 3 personnages de haut ; laisser 3 à 4 cases libres autour |
| `P` | épicéa | environ 4 personnages de haut |
| `M` | mélèze | plus clair et plus aéré que l'épicéa |
| `R` | rocher | |
| `b` | buisson | |
| `L` | lampadaire | s'allume au crépuscule |
| `i` | roseaux | à poser sur la terre au bord de l'eau ; on passe à travers ; bougent au vent |
| `o` | galets | à plat sur la berge ; on passe dessus |

Un objet est posé au milieu du bas de sa case : c'est son point de contact au sol, qui règle le tri en profondeur.

Pour ajouter un terrain ou un objet : le générer dans `tools/assetgen`, puis ajouter son caractère dans `game/scripts/map_data.gd` et ici.
