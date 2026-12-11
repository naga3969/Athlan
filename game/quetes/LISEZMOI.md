# Écrire une quête

Version : 0.2.1 — 2026-12-10

Un fichier `.txt` par quête, dans ce dossier (ex. `pommes.txt`) ; le nom du fichier est l'identifiant de la quête. Les tests vérifient chaque fichier : une faute de format fait échouer `tools/check.sh` avec le numéro de la ligne. Fiche complète : `docs/MECANIQUES.md` § Quêtes.

**Le principe** : une quête **regarde** le monde, elle ne le mène pas. Elle observe les faits retenus (par les dialogues, les coffres, les objets ramassés), le sac et l'endroit où se tient le héros, et avance quand une condition devient vraie. Ce sont les dialogues qui racontent et qui donnent les récompenses ; la quête tient le carnet du héros.

## L'en-tête (avant la première étape)

| Ligne | Effet |
|---|---|
| `titre : Les pommes du jardinier` | Le nom de la quête dans le journal et les notifications. |
| `genre : petite` | `grande`, `secondaire` ou `petite` : l'importance, qui range le journal. |
| `lieu : L'Aberu` | Où elle se passe : le journal range les quêtes par lieu (Q26). |
| `resume : …` | Une ou deux phrases sous le titre, dans le journal. Plusieurs lignes se mettent bout à bout. |
| `debut : [si …] [si …]` | La quête commence quand **toutes** les conditions de la ligne tiennent. Plusieurs lignes `debut` : **une seule** suffit (plusieurs façons d'entrer dans l'histoire). Sans ligne `debut`, seul un dialogue la commence (`~ quete pommes`). |
| `reussite : …`, `echec : …` | La dernière page du journal quand la quête est réussie ou ratée. |

## Les étapes

| Ligne | Effet |
|---|---|
| `== rapporter` | Une étape nommée (lettres sans accent, chiffres, `_`). La première du fichier est celle où l'on commence. |
| `texte : …` | Ce que le héros écrit dans son journal, **à la première personne** (Q26) : « J'ai ramassé les pommes… ». C'est aussi le texte de la notification. |
| `repere : auberge 93,29` | Repère **précis** sur la mini-carte : une case d'une carte (losange). |
| `repere : zone auberge 132,40 5` | Repère en **zone** : un cercle pâle de 5 cases de rayon autour de la case, sans marquer le centre (Q27). |
| `repere : pnj jardinier` | Le repère suit ce personnage (nom de son fichier dans `game/pnj/`). |
| *(pas de ligne `repere`)* | Pas de repère : si le texte suffit à trouver son chemin, c'est mieux ainsi (Q27). |
| `fin : [si …] -> etape` | Quand les conditions tiennent, on passe à l'étape nommée. Plusieurs lignes `fin` : la première vraie l'emporte (des issues différentes, ou un retour en arrière). `-> reussie` et `-> ratee` terminent la quête. |
| `~ retiens fait`, `~ donne pain_seigle`… | Sous une étape : ce qui se passe en y **entrant** (les lignes `~` des dialogues). Rare : d'ordinaire, c'est le dialogue de celui qui récompense qui donne. |
| `# …` | Commentaire (ignoré). |

Une étape dont la condition de fin est **déjà vraie** quand on y arrive est franchie aussitôt (on avait déjà ramassé les pommes : on passe tout de suite à « rapporter »).

## Les conditions

Celles des dialogues (`game/dialogues/LISEZMOI.md`) : `[si fait]`, `[si non fait]`, `[si a 2 pomme]`, `[si a 1 denier]`, plus :

| Condition | Vraie quand |
|---|---|
| `[si lieu auberge 93,29 3]` | Le héros est sur la carte `auberge`, à 3 cases au plus de la case 93,29 (sans rayon : sur la case même). Marche aussi dans les dialogues. |
| `[si ramasse:auberge:93,29]` | Le héros a ramassé quelque chose posé sur cette case (fait retenu par le jeu). |
| `[si vole:jardinier]` | Le héros a volé quelque chose au jardinier (fait retenu par le jeu, M3-3). |
| `[si quete:pommes]` | La quête `pommes` a commencé. `[si quete:pommes:rapporter]` : elle a atteint l'étape `rapporter` (même si elle l'a dépassée). `[si quete:pommes:reussie]`, `[si quete:pommes:ratee]` : elle est terminée ainsi. |

Les dialogues lisent ces faits pour parler de la quête : `* [si quete:pommes:rapporter] [si non pommes_rendues] J'ai trouvé tes pommes. -> pommes`.

## Exemples

- `pommes.txt` : deux façons de commencer, une étape franchie d'elle-même si l'on a déjà ramassé les pommes, un repère en zone, et la fin posée par le dialogue du jardinier (`~ retiens pommes_rendues`).
- `fer_jument.txt` (M3-8) : pas de ligne `debut`, c'est le palefrenier qui la donne (`~ quete fer_jument`) ; un repère qui suit le forgeron (`repere : pnj forgeron`), même quand il mange à l'auberge ; son dialogue permet d'y prendre un fer, un seul (`~ permets auberge 75,30 fer_a_cheval 1`) ; une étape sans repère (le texte suffit) ; un raccourci si l'on a déjà un fer, un retour au coffre si on le perd en route ; le palefrenier paie la course.
