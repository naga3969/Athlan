# Direction artistique

Version : 0.2.0 — 2026-12-05

Règles appliquées par `tools/assetgen` et le jeu. La charte chiffrée (couleurs, paramètres) est dans `tools/assetgen/palette.json` : **un asset ne peut pas utiliser une couleur absente de la palette**.

## Format

- Rendu interne **640 × 360**, agrandi en nombres entiers (×2 en 1280 × 720), filtrage au plus proche.
- **Une case = 16 × 16 px.** Personnages : 12 × 22 px dans une case de 16 × 24.
- Vue de dessus « trois-quarts » : on voit le dessus des objets et un peu leur face avant.

## Lumière

- **Une seule direction de lumière peinte : du haut-gauche.** Toutes les ombres portées tombent en bas à droite.
- **Ombres froides, lumières chaudes** : l'ombre tire vers le violet-bleu (`shadow_tint`), la lumière vers le jaune pâle (`light_tint`). On ne fonce jamais en ajoutant du noir.
- Éclairage peint en **paliers tramés** (trame de Bayer 4 × 4), 3 à 5 paliers par matière.
- Chaque asset a une **normal map** : les lumières du jeu (soleil, lanternes) révèlent le relief en temps réel.
- Contour sombre **uniquement côté ombre** (bas et droite) pour les volumes organiques ; pas de contour noir uniforme.

## Couleurs et matières

- Palette **terreuse et désaturée** : verts olive, bruns, gris chauds. Couleurs vives réservées aux points d'intérêt (lanternes, fleurs, enseignes).
- Les pierres sont **irrégulières** (cellules de Voronoï), jamais en grille.
- Les frontières entre sols sont **déformées** (shader du sol), jamais droites.
- Des **imperfections partout** : mousse, taches, usure, objets pas parfaitement alignés.

## Eau *(proposé en M1-1, à valider par la fusion de la PR)*

- Eau de montagne **claire et froide** : bleu-vert sombre au milieu (`water_deep`), vert d'eau sur les hauts-fonds (`water_shallow`), jamais de bleu vif.
- Les bords suivent la même déformation que les autres sols. **Deux paliers** de chaque côté : hauts-fonds clairs côté eau, **berge mouillée** sombre côté terre (`bank_wet`).
- **Reflets en tirets horizontaux** de 3 × 1 px (`water_glint`), rares sur l'eau dormante, plus nombreux et emportés par le courant sur l'eau courante.
- L'eau bouge toujours un peu, même dormante ; le mouvement se fait par pixels entiers (pas de glissement flou).
- Les bords de l'eau s'habillent de **roseaux** (qui bougent au vent, par pixels entiers) et de **galets**.

## À éviter

- Dégradés lisses dans les assets, flou, lueur artificielle autour des objets.
- Saturation élevée, noir pur (#000), blanc pur (#fff).
- Formes parfaitement géométriques pour des objets naturels.

## Ambiances

| Moment | Ambiance | Soleil | Lampes |
|---|---|---|---|
| Jour | neutre légèrement chaud | doré, faible | éteintes |
| Crépuscule | mauve | orangé, rasant | allumées |
| Nuit | bleu nuit profond | lune bleutée très faible | allumées + lanterne du héros |
