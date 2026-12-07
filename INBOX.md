# INBOX — ton fichier de transfert

Version : 0.12.0 — 2026-12-05

Écris ici tout ce que tu veux, quand tu veux, sans mise en forme : idées de mécaniques, remarques de DA, bugs vus en jouant, réponses à mes questions.
À chaque séance, je trie ce qui est sous « À traiter » et je note où c'est parti.
Pour les textes longs sur le monde, utilise plutôt le dossier `notes/` (un fichier par sujet) et signale-le ici.

Exemples : « je veux un système de réputation par village », « les ombres sont trop bleues », « le héros va trop vite », « Q2 : oui, dépôt public ».

## À traiter

- Coté caracteristique on part sur le classique Constitution, Charsime, preception, insteligence, dexterité. peut-etre il y en auras plus je ne suis pas encore sur. elle vont de 50 a -50 elle serve simple de boost au competence. en effet chaque competence seras basse sur un de ces caractéristique lorsque l'on doit savoir si un action est reussi alors on lance le jet sur la competence + la caracteristque - la difficulté. exemple : sauté au dessus d'un précipice (difficulte 2 donc -20) c'est la competence athlete (force) 50 + 10 -20 = le joueur doit faire moins de 40 pour reussir 

- Niveau alchimie il faudras des ingredient (plante venant des botaniste pratie d'animaux venant du chasseur) chaque ingrediant a un ou plusieur composant. c'est compossant on chaqu'un leur prorpe capactié en fonction de la concentration. on pourras donc extrait le compossant qui nous interesse le concentré voir meme le combiné pour avoir un autre composant.

- Aussi dans la road map on va passer C6 et C7 avant C2 sachant que C7 c'est un tres tres gros morceau a voir 

## Traité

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
- 2026-12-05 — Commencer la rédaction des mécaniques de métier avec les objets à récolter → MECANIQUES.md § Idées (« Métiers et ressources »), ROADMAP.md C-7a (prochaine tâche de la piste C) puis M4
- 2026-12-05 — Mettre le menu sur une autre touche, B par exemple, c'est provisoire → fait dans la PR claude/m1-maison-bois (`autoload/inputs.gd`, DECISIONS.md D-022)
- 2026-12-05 — Commencer à agrandir la carte pour voir comment ça rend → ROADMAP.md M1-7 (faite dans cette séance : `game/maps/auberge.txt`, carte par défaut)
- 2026-12-05 — Faire des outils et assets qui facilitent les prochains développements → `tools/carte.sh` (vue d'ensemble d'une carte entière, DECISIONS.md D-019) ; les props de M1-6 suivront
- 2026-12-05 — Menu de débogage pour tester ce qui est mis en place (lumière, etc.) → ROADMAP.md M1-4b (priorité haute, prochaine séance)
- 2026-12-05 — Q11 : toit de face pour les bâtiments importants, pignon sinon ; pierre seulement pour les bâtiments riches, sinon tout en bois → QUESTIONS.md Q11 (répondue), DA.md § Bâtiments, ROADMAP.md M1-5 et M1-5b
- 2026-12-05 — VISION.md modifiée (lue) → MECANIQUES.md § Idées (compétences sans niveaux, origines, alchimie et forge, rencontres sur la route, camp et compagnons, ascension sociale, mort non définitive, histoires croisées, souris), ROADMAP.md C-1, C-5, C-7, C-8 et « Plus tard » (monde d'un seul tenant, son), QUESTIONS.md Q9 (son et musique) et Q10 (cases vides de VISION)
- 2026-12-05 — Q7 : « Aberu » = ancien mot savoyard pour l'abreuvoir → QUESTIONS.md Q7 (répondue), docs/monde/glossaire.md, ROADMAP.md M1-6 (abreuvoir proposé)
- 2026-12-05 — Q8 : pilier 3 écrit par Antoine dans VISION ; les histoires peuvent emmener ailleurs, ou on reste et on monte son commerce (plus tard) → QUESTIONS.md Q8 (répondue), MECANIQUES.md § Validées
