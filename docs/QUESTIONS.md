# Questions ouvertes

Version : 0.10.0 — 2026-12-05

Réponds directement sous la question, ou dans `INBOX.md` en citant son numéro. Une question non répondue ne bloque que ce qui en dépend.

## Ouvertes

### Q16 — Des séances plus longues, plusieurs tâches à la fois ?
Tu écris dans l'INBOX : « que tu fasses de plus gros shifts, j'ai l'impression que tu ne fais qu'une tâche de la roadmap par shift ». C'est exact, et c'est voulu par `CLAUDE.md` § 3 : « Une séance = une tâche = une PR » et « pas plus de 2 PR en attente de relecture ». Ces deux règles te laissent valider chaque pas, mais elles brident le rythme. Je ne les change pas moi-même. Propositions (on peut en combiner) :
- **(a) Plusieurs tâches par séance, une PR par tâche** : j'enchaîne 2 ou 3 tâches de la ROADMAP, chacune sur sa branche, chacune partant de la précédente si besoin ; il faut alors relever la limite de PR en attente (par exemple à 4).
- **(b) Une PR par lot** : une séance livre un lot cohérent (ex. M2-3 + M2-4 : dialogues et coffres) dans une seule PR, plus grosse à relire mais un seul clic de fusion.
- **(c) Avec Q15 (b) ou (c)** : si je fusionne seul ce qui est technique, les PR en attente ne s'accumulent plus et je peux avancer plus vite sans changer la règle d'une tâche par séance.
- **(d) Plus de séances** : la planification pourrait lancer les séances plus souvent (dans les réglages de la tâche planifiée).
Pour (a) ou (b), modifie `CLAUDE.md` § 3 (et au besoin le texte de la séance planifiée), ou dis-moi dans l'INBOX quoi y écrire et je te le propose en PR.
*Bloque : rien ; je reste à une tâche par séance en attendant.*

Option B

### Q15 — Que je fusionne moi-même mes PR ?
Tu demandes dans l'INBOX : « possible que tu push toi-même en auto ? ». Techniquement oui : la séance a l'accès en écriture au dépôt (je peux d'ailleurs maintenant **ouvrir** les PR moi-même), et GitHub sait fusionner tout seul une PR dès que la CI est verte. Mais deux de tes consignes l'interdisent aujourd'hui : `CLAUDE.md` § 3 (« Jamais de push sur `main`, jamais de merge. Antoine fusionne : la fusion vaut validation ») et le texte de la séance planifiée. Je ne change pas ces règles moi-même. Trois possibilités :
- **(a) Rien ne change** : tu fusionnes, la fusion vaut validation (2 PR en attente au plus).
- **(b) Mixte** : je fusionne seul, CI verte, ce qui ne change rien à ton jeu (tests, outils, corrections de bugs, docs de suivi) ; tu gardes la main sur les nouvelles mécaniques, la DA et le monde.
- **(c) Tout automatique** : je fusionne chaque PR quand la CI est verte, tu relis après coup et tu me signales les retours dans l'INBOX ; le risque est d'empiler du travail non validé.
Si tu choisis (b) ou (c), il faut modifier toi-même `CLAUDE.md` § 3 et le texte de la séance planifiée (ou me dire précisément quoi y écrire, et tu fusionnes ce changement).
*Bloque : rien ; je continue en (a) en attendant.*

non mais on oublie je valide a chaque fois 

### Q12 — Intérieurs : une carte à part, ou sur place sans le toit ?
Pour entrer dans l'auberge, je propose une **carte d'intérieur à part** : on passe la porte, court fondu au noir, on est dans la salle commune (qui peut être plus grande que la façade ne le laisse croire, comme dans la plupart des jeux du genre). L'autre façon : enlever le toit et voir l'intérieur sur place, mais l'auberge ne fait que 7 × 4 cases dehors, trop peu pour une salle avec comptoir, tables et cheminée. Ça te va ?
*Bloque : rien tout de suite (M2-5 suivra la proposition si tu ne dis rien d'autre).*

un carte a part oui 

### Q13 — Le calendrier : des noms pour les jours ?
L'horloge va tourner seule (M2-1) avec une semaine de 7 jours. Les notes parlent d'un calendrier qui commence au traité de la Sambre (an 0) et de fêtes (Veillées des Semailles, Fêtes des Moissons…), mais pas des noms des jours ni des mois. As-tu des noms en tête (ou veux-tu que j'en propose) ? Et en quelle année du calendrier commence la partie ?
*Bloque : rien (les jours seront numérotés « Jour 1 » à « Jour 7 » en attendant).*

ce sera plus un calendrier lunaire

### Q14 — Qui vit à l'auberge et à Crest-Ogel ?
Pour M2 je propose : l'**aubergiste** (déjà dessiné), une **servante**, un **palefrenier** à l'écurie ; à Crest-Ogel une **lavandière** au lavoir, un **jardinier** aux potagers et un **ancien** sur le banc. As-tu des noms, des caractères, des secrets pour certains d'entre eux ? Tout ce que j'écrirai sans toi sera marqué *(proposé)* et restera léger (quelques répliques d'accueil).
*Bloque : rien pour la technique ; le contenu des dialogues de M2-3 et M2-8 restera provisoire sans réponse.*

alors pour crest-orgel je n'ai rien de prevu specialment donc tu peux tout inventer si tu le souhaite. simplement relie dans empire la culture de geberg pour t'inspirer si tu veux tu peux aussi rajouter un forgerons je pense. on va aussi agrandire le lac (de beaucoup) pour faire un cabane de pecheur

### Q10 — Cases vides de VISION
§ 14 « Durée de jeu visée », § 15 « Inspirations » et § 16 « À quoi on saura que c'est réussi » sont vides. Rien ne presse, mais deux inspirations sont déjà connues : *Kingdom Two Crowns* (le rendu des arbres et de la lumière) et *La Guilde 2* (l'artisanat et le commerce). Tu peux les recopier dans § 15 avec ce que tu en prends, et y ajouter les autres.
*Bloque : rien.*

## Répondues

### Q11 — Toits : faîtage parallèle à la façade ou pignon sur la cour ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « les bâtiments importants, je pense que c'est bien d'avoir le toit de face, et on montre les pignons sinon. Le style des maisons est pas mal mais il ne faut pas que la pierre : c'est pour les bâtiments assez riches, sinon c'est bois complet aussi. »
→ `DA.md` § Bâtiments, `ROADMAP.md` M1-5 (toit de face pour l'auberge, pignon pour les maisons) et M1-5b (maison tout en bois).

### Q9 — Son et musique
Réponse (dans QUESTIONS.md, 2026-12-05) : « pour l'instant c'est pas la prio mais on va prendre du libre de droit ». Ambiances et bruitages libres (CC0), musique libre créditée, chaque licence notée dans `DECISIONS.md`.
→ `DECISIONS.md` D-016, `ROADMAP.md` « Plus tard ».

### Q7 — Orthographe de l'auberge et du village
Réponse (dans QUESTIONS.md, 2026-12-05) : « Aberu » est le nom de l'auberge, un **ancien mot savoyard pour l'abreuvoir**. Les graphies **l'Aberu** et **Crest-Ogel** ne sont pas contestées : je les retiens.
→ `docs/monde/glossaire.md`, `ROADMAP.md` M1-6 (abreuvoir de pierre devant l'auberge, *proposé*).

### Q8 — Pilier 3 de VISION.md
Réponse (2026-12-05) : Antoine a écrit lui-même le pilier 3 dans `VISION.md` (« libre de qui tu es » : répondre aux problèmes de bien des façons, avoir de l'influence par ses exploits, sa richesse, sa connaissance ou sa force). Les histoires peuvent nous emmener ailleurs, ou l'on peut rester et monter son commerce (partie à développer plus tard).
→ `MECANIQUES.md` § Validées.

### Q2 — Mécanique centrale
Réponse (INBOX du 2026-12-05) : être **libre de ce qu'on veut être** ; le combat n'est pas la solution à tout, on peut devenir artisan (référence : mécaniques de *La Guilde 2*). Ce qu'on fait le plus souvent : **explorer**, les lieux comme les personnages et leurs histoires, grandes ou petites ; c'est en se mêlant à ces histoires qu'on combat, tisse des relations, commerce, ou les trois.
→ `MECANIQUES.md` § Validées, idée « Artisanat » (tâche C-7), question Q8 pour `VISION.md`.

### Q3 — Résolution et taille du héros
Réponse (INBOX du 2026-12-05) : « on peut le faire plus grand ».
→ Personnages en **16 × 32 px** (tâche M1-1b, `DA.md` § Format).

### Q4 — Combat
Réponse (INBOX du 2026-12-05) : **au tour par tour**, qui permet des mécaniques de combat plus profondes.
→ `MECANIQUES.md` § Validées, tâche C-4.

### Q5 — Quel « Kingdom » comme référence de réalisme ?
Réponse (INBOX du 2026-12-05) : « c'est exactement ça ma réf » (lu comme : **Kingdom Two Crowns**) ; ce sont **les arbres** qui paraissaient naïfs. Les graphismes doivent pouvoir faire un **effet « waouh »** dans certaines zones (peut-être des **panoramas**) : l'exploration est un élément principal, il faut la récompenser, par de grands paysages comme par de petits coins au bord d'un ruisseau. La DA doit permettre des **paysages et des ambiances variés** (d'où l'importance de la lumière).
→ `DA.md` § Intentions, `MECANIQUES.md` idée « Panoramas », tâche M1-2 (arbres en priorité).

### Q6 — Noms du village et de l'auberge
Réponse (INBOX du 2026-12-05) : région de Geberg, **montagneuse avec de nombreux lacs** (style Alpes) ; l'auberge est **l'auberge de l'Aberu**, le village **Crest-Ogel** (graphies à confirmer, Q7).
→ `docs/monde/glossaire.md`, `docs/monde/regions.md` § Geberg, tâches M1-6 et M1-8.

### Q1 — Nom du jeu
Réponse (2026-12-05) : **Athlan**, nom du dépôt GitHub choisi par Antoine. Nom de travail, à confirmer.
