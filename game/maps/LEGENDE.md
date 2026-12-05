# Légende des cartes — version 0.1.0

Une carte est un fichier texte avec deux calques de même taille. Un caractère = une case de 16 × 16 px.
Les lignes qui commencent par `#` sont des commentaires.

## [terrain]

| Car. | Terrain | Texture |
|---|---|---|
| `.` | herbe | `assets/terrains/grass.png` |
| `:` | terre battue | `assets/terrains/dirt.png` |
| `#` | pavés | `assets/terrains/cobble.png` |

## [objets]

| Car. | Objet | Remarque |
|---|---|---|
| `.` | rien | |
| `@` | départ du héros | un seul par carte |
| `N` | aubergiste (PNJ) | |
| `B` | tonneau | |
| `C` | caisse | |
| `T` | chêne | |
| `P` | sapin | |
| `R` | rocher | |
| `b` | buisson | |
| `L` | lampadaire | s'allume au crépuscule |

Un objet est posé au milieu du bas de sa case : c'est son point de contact au sol, qui règle le tri en profondeur.

Pour ajouter un terrain ou un objet : le générer dans `tools/assetgen`, puis ajouter son caractère dans `game/scripts/map_data.gd` et ici.
