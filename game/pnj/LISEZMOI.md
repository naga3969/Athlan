# Écrire un emploi du temps de PNJ

Version : 0.1.0 — 2026-12-06

Un fichier par PNJ dans ce dossier (`game/pnj/<nom>.txt`), lu au lancement du jeu (M2-7). Chaque ligne dit **à quelle heure** le PNJ part, **où** il va et **ce qu'il y fait**. Il s'y rend à pied, en contournant bâtiments, eau et meubles, et passe les portes tout seul.

```
# Les lignes qui commencent par # sont des commentaires.
personnage : innkeeper

5 h 30 : auberge 101,27 haut : soigne les chevaux à l'écurie
8 h : auberge_salle 3,3 : sert au comptoir
22 h : auberge_salle 1,3 haut : monte se coucher ~ cache
```

- `personnage : …` : le nom du personnage au manifeste (`innkeeper` pour l'aubergiste). Obligatoire.
- **L'heure** : `6 h`, `5 h 30`, `22 h`. C'est l'heure où il **part** ; il arrive quelques secondes plus tard (il marche un peu plus lentement que le héros).
- **Le lieu** : la carte (nom du fichier sans `.txt`), puis la case `x,y` (le menu de débogage, touche B, affiche la case du héros). La case doit être libre : ni mur, ni meuble, ni eau.
- **Le regard** (facultatif) : `haut`, `bas`, `gauche`, `droite`, une fois arrivé. `bas` par défaut.
- **L'action** : une phrase courte, affichée dans le menu de débogage (plus tard : une petite animation).
- `~ cache` à la fin : une fois arrivé, il disparaît (il monte se coucher à l'étage, qui n'existe pas encore) ; il revient à la ligne suivante.

La dernière ligne dure jusqu'à la première du lendemain. Sur les cartes où passe son emploi du temps, le PNJ n'est plus posé par sa lettre (`N`) : c'est le fichier qui le place.

Quand il change de carte :
- s'il est à l'écran, il marche jusqu'à la porte et la franchit ; s'il n'est pas à l'écran, il **saute** directement à destination ;
- s'il arrive sur la carte où est le héros, il entre par la porte qui vient de sa carte, puis marche.

Pour voir les trajets en jeu : menu de débogage (B), case « Chemins des PNJ » ; l'heure se règle dans le même menu.
