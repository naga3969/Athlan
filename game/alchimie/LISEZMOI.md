# Écrire une fiche de composant

Version : 0.1.0 — 2026-12-19

Les composants de l'alchimie (M4-5a, `docs/mecaniques/alchimiste.md`). Un seul fichier, `composants.txt`, recopié du grand livre (`docs/monde/alchimie.md` § Les composants, lui-même tiré du tableau d'Antoine). Les tests vérifient le fichier : une faute fait échouer `tools/check.sh` avec le numéro de la ligne.

## Une fiche

```
== belara
nom : Belara
élément : air
usage : remède, antidote
analyse : 3
seuil : 1,7 : purge les poisons niv. 1 ingérés depuis peu
seuil : 2,3 : purge les poisons niv. 2 ; baisse toutes les caractéristiques niv. 3
seuil : 2,4 : purge les poisons niv. 2 ; plonge dans le coma
Utilisée en médecine contre certaines maladies et poisons…
```

| Ligne | Effet |
|---|---|
| `== belara` | Ouvre la fiche. L'**identifiant** : minuscules sans accent, chiffres, `_` (« Débrumel » → `debrumel`). C'est lui qu'on écrit dans le champ `composants` des fiches d'objets (`game/objets/LISEZMOI.md`). |
| `nom : Belara` | Le nom affiché (orthographe du glossaire). **Obligatoire.** |
| `élément : air` | `feu`, `eau`, `air`, `terre`, `lumière`, `obscurité`, `ombre` ou `aucun`. **Obligatoire.** Ne sert à rien pour l'instant (Q38). |
| `usage : remède` | Facultatif : le mot du tableau (« sédatif », « poison par ingestion »). |
| `analyse : 3` | Difficulté d'analyse, de 0 à 9 (fiche § 6 : 0 pour la Meloune, 5 pour le Lumel). Sans ce champ : 3. *(Proposé.)* |
| `seuil : 1,7 : effet` | À partir de cette concentration (en Ȼ, **au dixième**), cet effet. Plusieurs lignes, **du plus bas au plus haut** ; le plus haut atteint remplace les autres (Q38). Un composant sans seuil (catalyseur) n'a encore aucun effet. |
| toute autre ligne | La **description**. **Obligatoire.** |
| `# …` | Commentaire. Un seuil à Ȼ 1 que le tableau ne donne pas est marqué `# seuil à Ȼ 1 proposé` ; un composant inventé, `# (proposé)`. |

## Concentrations

Le jeu compte les concentrations en **dixièmes de Ȼ** : le grand livre écrit « Ȼ 0,25 » dans la fiche d'un objet, la qualité de cueillette la multiplie (×0,5 à ×1,5), et le résultat est arrondi au dixième (`scripts/alchemy.gd`). Un composant qui tombe à 0 disparaît de la préparation.
