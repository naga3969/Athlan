# Écrire un dialogue

Version : 0.5.0 — 2026-12-10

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
| `[si a pomme]`, `[si a 3 pomme]` | Le héros a cet objet (au moins 3) dans son sac ou sur lui. Le nom est l'identifiant de la fiche (`game/objets/*.txt`, ligne `== pomme`). `[si non a pomme]` : il n'en a pas. |
| `[si a 2 deniers]` | Le héros a au moins 2 deniers dans sa bourse, toutes pièces comptées (piastre, denier, liard, ob, tournoi ; au singulier ou au pluriel). |
| `~ donne pain_seigle`, `~ donne 3 piastres` | Le personnage donne au héros un objet (ou plusieurs : `~ donne 2 pomme`) ou des pièces. Une petite notification « + Pain de seigle » s'affiche en haut à gauche. |
| `~ prends 1 denier`, `~ prends chandelle` | Le héros donne au personnage. Tout ou rien : s'il n'en a pas assez, rien ne bouge. Mets donc une condition `[si a …]` sur la réponse qui y mène. |
| `[si lieu auberge 93,29 3]` | Le héros est sur la carte `auberge`, à 3 cases au plus de la case 93,29 (M3-6). |
| `[si quete:pommes:rapporter]` | Faits posés par le jeu : quêtes (`quete:<id>`, `quete:<id>:<etape>`, `quete:<id>:reussie`), vols (`vole:jardinier`), objets ramassés au sol (`ramasse:auberge:93,29`). Voir `game/quetes/LISEZMOI.md`. |
| `~ quete pommes` | Commence la quête `game/quetes/pommes.txt` (sans effet si elle a déjà commencé). |
| `~ permets auberge 75,30 fer_a_cheval 1` | Le personnage permet au héros de prendre **cet objet, ce nombre** (1 si on ne le dit pas) dans le coffre de cette case (M3-8, M3-10, Q28) : pour cet objet, la fenêtre dit « Prendre » au lieu de « Voler », et rien n'est retenu comme vol. Chaque prise use la permission ; un exemplaire de plus, ou un autre objet du coffre, se vole. Deux permissions du même objet s'ajoutent. Fait retenu : `permis:auberge:75,30:fer_a_cheval`. |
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

## Exemple d'échange

```
== menu
* Une soupe, volontiers. [si a 1 denier] -> soupe
* Une soupe, volontiers. [si non a 1 denier] -> pas_de_sous

== soupe
Aubergiste : Un denier, l'assiette.
~ prends 1 denier
-> menu
```

Un objet ou une pièce inconnue est une faute signalée à la ligne, comme le reste.

## Typographie

Écris avec des espaces ordinaires : le jeu met lui-même l'espace insécable avant `: ; ! ?` et dans les guillemets `« »`, pour que la boîte ne coupe jamais la ligne à cet endroit. Les caractères disponibles sont ceux de la police pixel (lettres accentuées françaises, `« » ’ — – …`) ; les crochets `[ ]` sont réservés aux conditions.

## En jeu

E (ou clic) écrit tout le texte d'un coup, puis passe à la suite. Pour répondre : haut / bas (ou Z / S) puis E, ou le chiffre de la réponse (1 à 4), ou un clic sur la réponse. Échap coupe court. Le temps est arrêté pendant la conversation.
