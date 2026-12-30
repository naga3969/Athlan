# INBOX — ton fichier de transfert

Version : 0.16.0 — 2026-12-18

Écris ici tout ce que tu veux, quand tu veux, sans mise en forme : idées de mécaniques, remarques de DA, bugs vus en jouant, réponses à mes questions.
À chaque séance, je trie ce qui est sous « À traiter » et je note où c'est parti.
Pour les textes longs sur le monde, utilise plutôt le dossier `notes/` (un fichier par sujet) et signale-le ici.

Exemples : « je veux un système de réputation par village », « les ombres sont trop bleues », « le héros va trop vite », « Q2 : oui, dépôt public ».

## À traiter

J'aimerais que l'on fasse des "grand livre" ce sont des grimoires que le joueur a et qui ce remplie au fur et a mesure qu'il decouvre des élément du monde. par exemple le grande livre d'alchimie recensera tout les composant et les caractéristique des composant que le joueur a découvert. 
on aurras aussi le grand livre de la flaure et de la faune avec tout les ingredients possible et la caracteristique (ou on les trouves, les composant pour l'alchemie avec leur concentration etc.) 
Le grande livre de la faune aquatique pour les pecheurs avec les poissont leur taille ou on les trouves etc. 

il faut donc faire une "fiche de caracteristique" pour tout les element du monde ingredient, composant, poissont (et aussi prevoir la place pour les prochaine idée que ce soit d'element ou de livre) 
chaque caractéristique de ces élément seras decouverte au fur et a mesure par le joueur et noté dans le grand livre. il pourras par la suite le consulté pour avoir les infos et rechercher dedans. il auras aussi un bar de progression de chaque grand livre. 

## Traité

- 2026-12-17 — Bien documenter l'univers, synthétiser le gros document (tout n'est pas à garder ; à retravailler, à étouffer, à inventer) ; faire un sommaire ; prévoir dans la roadmap des séances de rangement et d'invention → `docs/SOMMAIRE.md` (W-8), `ROADMAP.md` § W (« Séances de documentation » : structurer, ranger tous les deux jalons, inventer ; W-9 ingrédients des composants orphelins, W-10 dieux, W-11 rangement), `CLAUDE.md` § 2 et § 3, D-064
- 2026-12-17 — Réponses à Q32 à Q37, tableau des composants (`notes/Alchimie - Tableau des composant.xlsx`) et carte de l'Empire (`notes/CarteEmpire.jpg`), signalés dans `QUESTIONS.md` → `QUESTIONS.md` § Répondues, W-7 (`docs/monde/alchimie.md`, `docs/mecaniques/alchimiste.md`, `regions.md`, `cathare.md`, `croyances.md`, glossaire) ; Q38, Q39
- 2026-12-07 — Une image par pièce dans l'inventaire : fer, bronze, argent, or, or et noir obsidienne → `ROADMAP.md` M3-3b, faite dans la PR claude/m3-pieces-echanges (`DA.md` § Interface « Pièces de l'Empire », `docs/monde/monnaie.md` : piastre en fer, tournoi d'or et d'obsidienne, D-048)
- 2026-12-07 — La touche d'inventaire sur Tab → appliqué en M3-2 (PR claude/m3-inventaire : Tab, et I garde le même effet), `MECANIQUES.md` § L'écran d'inventaire, D-046
- 2026-12-07 — Exemples d'ingrédients et de composants dans le livre alchimique (`notes/alchemie`) → `ROADMAP.md` W-6 (structurer dans `docs/monde/alchimie.md`), `MECANIQUES.md` § Idées (« Alchimie »), C-7a
- 2026-12-07 — Caractéristiques : Constitution, Charisme, Perception, Intelligence, Dextérité, de −50 à +50, qui renforcent les compétences ; jet sur compétence + caractéristique − difficulté (exemple du précipice) → MECANIQUES.md § Idées (« Caractéristiques et jets »), ROADMAP.md C-1, QUESTIONS.md Q19 (la Force de l'exemple n'est pas dans la liste ; lecture du jet)
- 2026-12-07 — Alchimie : ingrédients (plantes du botaniste, parties d'animaux du chasseur), composants à effets selon la concentration ; extraire, concentrer, combiner → MECANIQUES.md § Idées (« Alchimie : composants et concentration »), ROADMAP.md C-7a ; la fiche objets (C-6) garde la place des composants
- 2026-12-07 — Passer C-6 et C-7 avant C-2, C-7 étant un très gros morceau → ROADMAP.md § C (C-2 déplacée après C-7b ; C-6 faite dans la PR claude/m3-decoupage ; C-7 en une fiche par métier)
- 2026-12-07 — Q18 : les noms et le caractère des PNJ viendront dans une seconde partie « vie », on reste comme ça pour l'instant → QUESTIONS.md Q18 (répondue)
- 2026-12-05 — Pêche au flotteur ou au leurre : lancer chargé avec Espace, ferrer, ramener sans casser la ligne en orientant la canne à l'opposé du poisson ; poissons selon technique, eau, heure, temps, région ; espèces et rareté à proposer → MECANIQUES.md § Idées (« Pêche »), ROADMAP.md C-7a (fiche pêcheur) puis M4
- 2026-12-05 — Bâtiments moins carrés : avancées, bâtiments en L vers l'avant, auvents devant, écurie pas forcément vue de face → ROADMAP.md M2-4c, faite dans la PR claude/m2-batiments-relief (DA.md § Bâtiments, DECISIONS.md D-038)
- 2026-12-05 — « Ce ne sont pas de vraies lumières mais 3 dessins différents ? » → réponse dans la PR claude/m2-batiments-relief et ajoutée à DA.md § Lumière (« Comment la lumière est faite ») : ce sont de vraies lumières calculées en temps réel ; les trois captures ne sont que trois heures d'un cycle continu
- 2026-12-05 — Q17 : échelle 1 pour 1, la description du complexe convient, forgeron pas trop loin pour les fers, grande cheminée et cuisine pour le métier de cuisinier → QUESTIONS.md Q17 (répondue), ROADMAP.md M2-4c (cuisine en aile en L), M2-4d (forge), M2-6 (cuisine meublée)
- 2026-12-05 — Agrandir la carte pour avoir un grand lac en limite de carte, avec une cabane de pêcheur (et Q14 : « on va aussi agrandir le lac, de beaucoup ») → ROADMAP.md M2-3b (faite dans la PR claude/m2-grand-lac)
- 2026-12-05 — Agrandir l'auberge pour en faire un complexe ; taille des maisons cohérente avec leur intérieur et le reste → ROADMAP.md M2-4b (avant les intérieurs), proposition dans QUESTIONS.md Q17
- 2026-12-05 — « que tu fasses de plus gros shifts, j'ai l'impression que tu ne fais qu'une tâche de la roadmap par shift » → QUESTIONS.md Q16 (la règle « une séance = une tâche = une PR » vient de CLAUDE.md § 3 ; propositions de séances plus longues)
- 2026-12-05 — « possible que tu push toi-même en auto ? » → QUESTIONS.md Q15 (les règles actuelles l'interdisent ; trois options, à toi de choisir)
- 2026-12-05 — Métiers : un métier = une ou plusieurs compétences avec une mécanique propre (botaniste, pêcheur, cuisinier, alchimiste, forgeron façon KCD2, mineur, tailleur, bijoutier, chasseur, d'autres à trouver) → MECANIQUES.md § Idées (« Métiers : une mécanique propre à chacun »), ROADMAP.md C-7a (précisions) ; l'alchimie attend ton texte (dépose-le dans `notes/`)
- 2026-12-05 — Rendre le village plus organique, maisons moins carrées, différentes hauteurs → fait dans la PR claude/m1-village-organique (ROADMAP.md M1-8b, DA.md § Village organique, DECISIONS.md D-027)
- 2026-12-05 — La roadmap est courte, la revoir avec une vision plus grande → ROADMAP.md refondue en trois phases jusqu'à M13 (DECISIONS.md D-028), dans la même PR
