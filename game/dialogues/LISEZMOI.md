# Écrire un dialogue

Version : 0.1.0 — 2026-12-05

Un fichier `.txt` par personnage, dans ce dossier (ex. `aubergiste.txt`). Le personnage le joue quand on lui parle si son entrée dans `tools/assetgen/interactions.py` porte `"dialogue": "aubergiste"` (nom du fichier sans `.txt`). Les tests vérifient chaque fichier : une faute de format fait échouer `tools/check.sh` avec le numéro de la ligne.

## Les lignes

| Ligne | Effet |
|---|---|
| `== soupe` | Ouvre un passage nommé `soupe` (lettres sans accent, chiffres, `_`). La conversation commence à `== debut`, sinon au premier passage. |
| `Aubergiste : Assieds-toi près du feu.` | Une réplique : le nom (3 mots au plus), puis ` : `, puis le texte. |
| `(Elle est brûlante.)` | Une description, sans nom (aussi : toute ligne sans ` : `). |
| `* Volontiers. -> soupe` | Une réponse au choix, qui mène au passage `soupe`. Plusieurs `*` à la suite forment une question (2 à 4 réponses). |
| `-> menu` | Va au passage `menu`. `-> fin` termine la conversation. |
| `~ retiens a_mange_soupe` | Retient un fait pour la partie (la sauvegarde viendra en M3). |
| `~ oublie a_mange_soupe` | Efface un fait. |
| `[si a_mange_soupe]` | Condition : la ligne ne compte que si le fait est retenu. Se place devant n'importe quelle ligne, ou dans une réponse. |
| `[si non a_mange_soupe]` | La ligne ne compte que si le fait **n'est pas** retenu. Plusieurs conditions à la suite : toutes doivent tenir. |
| `# …` | Commentaire (ignoré). |

Un passage qui arrive à sa fin sans `->` termine la conversation.

## Exemple

```
== debut
[si a_parle_aubergiste] -> retour
~ retiens a_parle_aubergiste
Aubergiste : Bienvenue à l'Aberu, voyageur !
-> menu

== retour
Aubergiste : Te revoilà !
-> menu

== menu
* Une soupe, volontiers. [si non a_mange_soupe] -> soupe
* Rien, merci. -> fin

== soupe
~ retiens a_mange_soupe
Aubergiste : Assieds-toi, je te l'apporte.
-> menu
```

## Typographie

Écris avec des espaces ordinaires : le jeu met lui-même l'espace insécable avant `: ; ! ?` et dans les guillemets `« »`, pour que la boîte ne coupe jamais la ligne à cet endroit. Les caractères disponibles sont ceux de la police pixel (lettres accentuées françaises, `« » ’ — – …`) ; les crochets `[ ]` sont réservés aux conditions.

## En jeu

E (ou clic) écrit tout le texte d'un coup, puis passe à la suite. Pour répondre : haut / bas (ou Z / S) puis E, ou le chiffre de la réponse (1 à 4), ou un clic sur la réponse. Échap coupe court. Le temps est arrêté pendant la conversation.
