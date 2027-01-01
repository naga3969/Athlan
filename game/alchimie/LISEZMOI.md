# Écrire une fiche de composant, une conjonction

Version : 0.3.0 — 2026-12-31

Les composants de l'alchimie (M4-5a, `docs/mecaniques/alchimie-trois-phases.md`). Un fichier, `composants.txt`, recopié du grand livre (`docs/monde/alchimie.md` § Les composants, lui-même tiré du tableau d'Antoine). Les tests vérifient le fichier : une faute fait échouer `tools/check.sh` avec le numéro de la ligne.

## Une fiche

```
== belara
nom : Belara
élément : air
usage : remède, antidote
analyse : 3
potion : 1,7 : purge les poisons niv. 1 ingérés depuis peu
potion : 2,3 : purge les poisons niv. 2 ; baisse toutes les caractéristiques niv. 3
potion : 2,4 : purge les poisons niv. 2 ; plonge dans le coma
pâte : 1,7 : tire le poison d'une plaie
huile : 1,7 : lave une lame de son poison
Utilisée en médecine contre certaines maladies et poisons…
```

| Ligne | Effet |
|---|---|
| `== belara` | Ouvre la fiche. L'**identifiant** : minuscules sans accent, chiffres, `_` (« Débrumel » → `debrumel`). C'est lui qu'on écrit dans le champ `composants` des fiches d'objets (`game/objets/LISEZMOI.md`). |
| `nom : Belara` | Le nom affiché (orthographe du glossaire). **Obligatoire.** |
| `élément : air` | `feu`, `eau`, `air`, `terre`, `lumière`, `obscurité`, `ombre` ou `aucun`. **Obligatoire.** Ne sert à rien pour l'instant (Q38). |
| `usage : remède` | Facultatif : le mot du tableau (« sédatif », « poison par ingestion »). |
| `analyse : 3` | Difficulté d'analyse, de 0 à 9 (fiche § 8 : 0 pour la Meloune, 5 pour le Lumel). Sans ce champ : 3. *(Proposé.)* |
| `potion : 1,7 : effet` | L'effet **bu**, à partir de cette concentration (en Ȼ, **au dixième**) ; `pâte :` sur la peau, `huile :` sur un objet (M4-12b, `alchimie-trois-phases.md` § 4). Plusieurs lignes par base, **du plus bas au plus haut** ; le plus haut atteint remplace les autres (Q38). **Les trois bases sont obligatoires** : `pâte : rien` quand il n'y fait rien, `en attente` quand Antoine n'a pas encore décidé (les catalyseurs). |
| toute autre ligne | La **description**. **Obligatoire.** |
| `# …` | Commentaire. Un composant inventé est marqué `# (proposé)`. |

## Une conjonction

Dans `conjonctions.txt` (M4-12d, fiche § 5), une par ligne : deux composants, celui qu'ils donnent, et pourquoi.

```
meloune + alcyne = belara : les deux remèdes font l'antidote
```

Trois identifiants différents, qui existent dans `composants.txt` ; une paire ne s'écrit qu'une fois, dans un sens ou dans l'autre. L'ordre compte à égalité : la première de la liste se fait.

## Concentrations

Le jeu compte les concentrations en **dixièmes de Ȼ** : le grand livre écrit « Ȼ 0,25 » dans la fiche d'un objet, la qualité de cueillette la multiplie (×0,5 à ×1,5), et le résultat est arrondi au dixième (`scripts/alchemy.gd`). Un composant qui tombe à 0 disparaît de la préparation.
