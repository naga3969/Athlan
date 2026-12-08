# Questions ouvertes

Version : 0.20.0 — 2026-12-08

Réponds directement sous la question, ou dans `INBOX.md` en citant son numéro. Une question non répondue ne bloque que ce qui en dépend.

## Ouvertes

### Q27 — Les repères de quête : précis, ou une zone ?
La fiche des quêtes (C-5a, `MECANIQUES.md` § Quêtes) met un **losange sur la case exacte** de l'étape en cours (« Ramasser les pommes » : le losange est sur les pommes). C'est pratique, mais ça peut tuer l'exploration (pilier « libre de qui tu es », VISION : on explore le plus souvent). Trois choix : (a) toujours précis ; (b) **précis pour les petites quêtes, une zone** (un cercle pâle de quelques cases) pour les secondaires et les grandes, et parfois rien du tout (« cherche du côté du lac ») ; (c) une option du joueur (repères précis / zones / aucun). Je pencherais pour (b), écrit dans chaque fichier de quête (`repere : zone auberge 90,28 6`).
*Bloque : rien pour M3-6 (le précis est déjà là) ; la zone serait un petit ajout.*

je pense qu'il faut prevoir le systeme de repere et de zone mais ne pas l'utilisé sytematiquement si le description est retrouvable dans les quete alors le joueur pourrais ce retrouver sans repere.

### Q26 — Le journal des quêtes : quelle voix, et peut-on abandonner ?
(1) Les étapes du journal sont-elles écrites **à l'infinitif, neutres** (« Rapporter les pommes au jardinier ») — c'est ce que propose la fiche — ou **à la première personne**, comme le carnet du héros (« J'ai promis au jardinier de lui rapporter ses pommes ») ? La seconde a plus d'ambiance mais demande plus d'écriture par étape. (2) Peut-on **abandonner** une quête depuis le journal ? Je proposerais non : une quête qu'on ne fait pas reste « en cours » sans gêner, et c'est le monde (un fait, une autre quête) qui peut la clore en « ratée ».
*Bloque : l'écriture des textes de M3-6 et M3-8 (je pars de l'infinitif en attendant).*

pour moi rien ne sert d'abandonnée un qeute en revanche il faut les trié par lieu et importance pour pouvoir cahcer celle que on ne veux pas voir pour le moment. je veux bien a la premiere personne comme si le heros notais dans un journal intime 

### Q25 — Au lancement : reprendre la partie ou en commencer une ?
La sauvegarde est en place (M3-5) : Échap → Sauvegarder / Charger, plus une sauvegarde automatique à chaque porte. Mais le jeu démarre toujours sur une **nouvelle partie** ; pour reprendre, il faut faire Échap → Charger. Trois choix : (a) on garde ainsi pour l'instant (c'est pratique pour tester) ; (b) un petit **écran titre** au lancement : « Continuer » (la sauvegarde la plus récente), « Nouvelle partie », « Quitter » — je le ferais sobre, sur une vue du village au crépuscule ; (c) reprendre directement la dernière sauvegarde, sans écran. Je pencherais pour (b), en tâche à part dans M3 ou en M13 (finitions).
*Bloque : rien.*

B plus tard


### Q10 — Cases vides de VISION
§ 14 « Durée de jeu visée », § 15 « Inspirations » et § 16 « À quoi on saura que c'est réussi » sont vides. Rien ne presse, mais deux inspirations sont déjà connues : *Kingdom Two Crowns* (le rendu des arbres et de la lumière) et *La Guilde 2* (l'artisanat et le commerce). Tu peux les recopier dans § 15 avec ce que tu en prends, et y ajouter les autres.
*Bloque : rien.*

Réponse partielle (2026-12-07) : « oui je rajouterais au fur et à mesure, hésite pas à remonter si c'est bloquant ou si tu as un manque de vision ». Je garde la question ouverte comme pense-bête.

## Répondues

### Q24 — Les objets posés par terre : assez petits ?
Réponse (dans QUESTIONS.md, 2026-12-07) : « effectivement A pour tout objet posé par terre ou jeté ; en revanche, lorsque ce sera un élément à ramasser type plante ou carcasse à dépecer, il faudrait un dessin ».
→ Les objets posés ou jetés gardent leur icône à pleine taille (`DA.md` § Interface « Objets au sol », plus marqué *proposé*). Les ressources à récolter (plantes, champignons, carcasses à dépecer) auront leur propre dessin dans le monde : noté dans `DA.md` et dans `ROADMAP.md` M4 (récolte), avec les fiches de métier (C-7a).

### Q23 — Les sacs spécialisés : combien à la fois, et combien ils allègent ?
Réponse (dans QUESTIONS.md, 2026-12-07) : « ça me va » : deux sacs spécialisés (ceinture, bandoulière), un sac ordinaire compte la moitié du poids de son contenu, un beau sac un tiers ; un objet d'un autre type n'y entre pas.
→ Appliqué en M3-2 (PR claude/m3-inventaire) : `MECANIQUES.md` § « Ce qu'on porte », champs `accepte`, `contenance`, `compte` des fiches (`game/objets/LISEZMOI.md`), D-046.

### Q22 — La monnaie : graphies et métaux
Réponse (dans QUESTIONS.md, 2026-12-07) : « ob en or, des obs, et tournois une grosse pièce avec plusieurs métaux, notamment de l'or ». Graphie « liard » retenue (pas d'objection).
→ `docs/monde/monnaie.md`, `docs/monde/glossaire.md`. Le métal de la piastre n'est pas précisé : je le laisse en blanc, rien n'en dépend avant qu'on dessine les pièces.
Complément (INBOX du 2026-12-07) : piastre en **fer**, tournoi en **or et obsidienne noire** → pièces dessinées en M3-3b.

### Q21 — La monnaie de l'Empire
Réponse (dans QUESTIONS.md, 2026-12-07) : 16 piastres = 1 denier (pièce de bronze) ; 8 deniers = 1 liard (pièce d'argent) ; 16 liards = 1 ob ; 8 obs = 1 tournoi. Ordres de grandeur : 1 piastre ≈ 40 centimes, 1 denier ≈ un repas (6 €), 1 liard ≈ deux ou trois nuits à l'auberge (50 €), 1 ob ≈ un salaire de paysan (800 €), 1 tournoi ≈ un attelage (deux chevaux, carriole et sangles). Il y a aussi des monnaies étrangères.
→ `docs/monde/monnaie.md`, `docs/monde/glossaire.md`, valeurs des objets en piastres (`game/objets/LISEZMOI.md`, D-045). Graphies et métaux : Q22.

### Q20 — Inventaire : au poids ou en cases ?
Réponse (dans QUESTIONS.md, 2026-12-07) : la grille est trop contraignante, le poids seul trop libre et fourre-tout ; un **sac global au poids**, plus des **sacs spécialisés** qu'on gagne et qu'on équipe selon ses besoins (sac à herbes, sac à potions, casier à poissons) ; eux aussi au poids, mais ils **réduisent le poids** des objets du bon type.
→ `MECANIQUES.md` § Inventaire et objets (« Ce qu'on porte »), `ROADMAP.md` M3-2, étiquettes de type dans les fiches d'objets (M3-1, D-045). Chiffres proposés : Q23.

### Q19 — Caractéristiques : et la Force ?
Réponse (dans QUESTIONS.md, 2026-12-07) : « oui c'est bien ça pour le calcul ; je me suis trompé : pour moi force = constitution ».
→ `MECANIQUES.md` § Idées (« Caractéristiques et jets ») et `ROADMAP.md` C-1 : cinq caractéristiques, l'athlétisme repose sur la Constitution ; jet de 1 à 100, chaque point de difficulté vaut −10, réussite si le dé est sous le total.

### Q18 — Des noms pour les habitants ?
Réponse (dans QUESTIONS.md, 2026-12-07) : « ce sera à mettre dans une seconde partie "vie", où ce sera plus avancé ; pour les PNJ on construira leur caractère et leur histoire ; pour l'instant on reste comme ça, c'est bon ».
→ Les six habitants gardent leur rôle pour nom, leurs répliques, couleurs et horaires restent tels quels. Noms, caractères et histoires des PNJ : plus tard, avec les histoires (C-5, M7).

### Q17 — L'auberge en complexe : quelle taille, quels bâtiments ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « oui, on peut essayer d'être à l'échelle 1 pour 1. Pour le complexe, ta description est bien ; le forgeron pas trop loin pour les fers ; une grande cheminée et une cuisine pour pouvoir exercer le métier de cuisinier. »
→ `DA.md` § Échelle des bâtiments (règle 1 pour 1 confirmée) ; la cuisine devient l'aile en L de l'auberge, avec sa grande cheminée (PR claude/m2-batiments-relief, M2-4c) ; `ROADMAP.md` M2-4d (forge de maréchal-ferrant près du complexe) et M2-6 (cuisine meublée pour le métier de cuisinier, C-7a).

### Q16 — Des séances plus longues, plusieurs tâches à la fois ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « Option B » : une séance livre un lot cohérent de tâches dans une seule PR.
→ `CLAUDE.md` § 2 et § 3 modifiés dans la PR claude/m2-grand-lac (s'applique après sa fusion). À faire par Antoine : le texte de la séance planifiée dit encore « UNE seule tâche » ; le remplacer par « un lot cohérent de tâches (CLAUDE.md § 3) ».

### Q15 — Que je fusionne moi-même mes PR ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « non mais on oublie, je valide à chaque fois ». Option (a) : rien ne change, Antoine fusionne.

### Q14 — Qui vit à l'auberge et à Crest-Ogel ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « pour Crest-Ogel je n'ai rien de prévu spécialement, donc tu peux tout inventer si tu le souhaites ; relis dans Empire la culture de Geberg pour t'inspirer ; tu peux aussi rajouter un forgeron. On va aussi agrandir le lac (de beaucoup) pour faire une cabane de pêcheur. »
→ `ROADMAP.md` M2-8 (forgeron ajouté, habitants inventés et marqués *proposé*), M2-3b (grand lac et cabane du pêcheur, PR claude/m2-grand-lac).

### Q13 — Le calendrier : des noms pour les jours ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « ce sera plus un calendrier lunaire ».
→ `MECANIQUES.md` § Idées (« Calendrier lunaire »). Les noms des lunes et des jours restent à trouver : je les proposerai le moment venu, marqués *(proposé)*. En attendant, l'horloge garde « Jour N ».

### Q12 — Intérieurs : une carte à part, ou sur place sans le toit ?
Réponse (dans QUESTIONS.md, 2026-12-05) : « une carte à part, oui ».
→ `ROADMAP.md` M2-5 (cartes d'intérieur à part, fondu au noir).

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
