# Écrire une fiche de plante

Version : 0.3.1 — 2026-12-30

Les plantes qu'on cueille (M4-1, `docs/mecaniques/botanique.md`). Un fichier `.txt` par région ou par milieu (`geberg.txt`), et dedans une petite fiche par **espèce**. Les tests vérifient chaque fichier : une faute fait échouer `tools/check.sh` avec le nom du fichier et le numéro de la ligne.

## Une fiche

```
== belladone
nom : Belladone
dessin : plant_belladone
fruit : belladone_fruit
fleur : belladone_fleur
racine : belladone_racine
aspect : clochettes pourpres
difficulte : 3
milieu : lisières de forêt humide
herbier : Haute comme un homme. Elle porte en même temps ses clochettes pourpres et ses baies
herbier : noires.
```

| Ligne | Effet |
|---|---|
| `== belladone` | Ouvre la fiche. L'**identifiant** de l'espèce (minuscules sans accent, chiffres, `_`), celui qu'on écrit dans la section `[plantes]` des cartes. |
| `nom : Belladone` | Le nom affiché en tête de la boîte. **Obligatoire.** |
| `dessin : plant_belladone` | Le dessin au sol, sur pied et cueilli : un prop « plant_… » de `tools/assetgen/plants.py`. **Obligatoire.** |
| `fleur : …`, `feuille : …`, `fruit : …`, `tige : …`, `racine : …`, `tout : …` | Une **partie** qu'on cueille et l'**objet** qu'elle donne (identifiant de `game/objets/`). Au moins une. Le choix les propose dans l'ordre de la fiche. `tout` : un champignon qu'on prend entier. |
| `danger : …` | Facultatif. La plante est dangereuse à cueillir (le pied de veuf) : l'invite dit « Cueillir sans gants », en rouge. Le texte dit pourquoi, pour plus tard. |
| `aspect : clochettes pourpres` | Ce qu'on voit de la plante tant qu'on ne la connaît pas (M4-2) : l'invite dit « Cueillir — clochettes pourpres », ce qu'on cueille s'appelle « Fruit inconnu (clochettes pourpres) ». **Obligatoire.** |
| `difficulte : 3` | Difficulté à la reconnaître, de 0 à 9 (fiche § 4) ; 2 si absente. Chance à l'examen : 30 − 10 × difficulté, en pour cent. |
| `rare : 1` | Facultatif (M4-4). La plante est **rare** : elle n'a pas d'invite tant que le héros ne l'a pas **repérée**. Le nombre (0 à 9) est la difficulté à la repérer : chance à chaque essai, 30 − 10 × rareté, en pour cent ; un essai quand le héros passe à moins de 4 cases, puis toutes les demi-heures de jeu s'il reste ou revient. Repérée, elle l'est pour toujours. Un `danger` se cueille sans risque avec des gants (`gants`) dans le sac. |
| `milieu : …` | Où elle pousse, pour sa page au grand livre de la flore. |
| `herbier : …` | Les notes de sa page au grand livre de la flore, à la première personne ; plusieurs lignes `herbier :` se mettent bout à bout. |
| `# …` | Commentaire. |

## Les règles communes (dans `game/scripts/plant_db.gd`)

| Partie | Outil qu'il faut | Repousse |
|---|---|---|
| fleur, feuille | aucun (à la main) | 3 jours |
| fruit | aucun | 5 jours |
| tige | faucille ou couteau | 3 jours |
| racine | houlette | 10 jours (la plante ne meurt pas, Q31 b) |
| tout (champignon) | aucun | 3 jours |

Un jour de jeu dure 24 minutes réelles. La qualité selon l'outil viendra en M4-3.

## Poser une plante sur une carte

Dans la carte, une section `[plantes]` : `x,y : espèce` (voir `game/maps/LEGENDE.md`).

## Ajouter une espèce

1. Ses objets dans `game/objets/ingredients.txt` (un par partie), avec leurs icônes (`tools/assetgen/items.py`).
2. Son dessin sur pied et cueilli dans `tools/assetgen/plants.py`, puis `python3 tools/assetgen/build.py`.
3. Sa fiche ici.
