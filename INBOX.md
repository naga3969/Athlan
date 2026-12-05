# INBOX — ton fichier de transfert

Version : 0.11.0 — 2026-12-05

Écris ici tout ce que tu veux, quand tu veux, sans mise en forme : idées de mécaniques, remarques de DA, bugs vus en jouant, réponses à mes questions.
À chaque séance, je trie ce qui est sous « À traiter » et je note où c'est parti.
Pour les textes longs sur le monde, utilise plutôt le dossier `notes/` (un fichier par sujet) et signale-le ici.

Exemples : « je veux un système de réputation par village », « les ombres sont trop bleues », « le héros va trop vite », « Q2 : oui, dépôt public ».

## À traiter

pour la peche : lorsque l'on est pret d'un point d'eau et que notre canne a peche est equipé. on peux pecher plusieur type de peche : peche au floteur ou peche au leurre. Quoi qu'il arrive il faut faire un lancer en chargant avec espace plus c'est charger plus on va loin puis si on a au floteur on appuie sur espace pour remonter quand le flotteur s'enfonce. quand c'est au leur il faut ramenne doucement la ligne avce espace (plus le coup appuie sur espace sont rapprocher plus on ramene vite la ligne) attention si on laisse tomber la ligne au fons cela casse le leurre, jusque a ce qu'il y est un ressitance signe que un poisson mordd. on fois que un poisson mord il faut ferrer le poisson en appuiant au moins 3 fois assez rapiddement sur espace. puis il faut ramener les poissons plus ou moins rapdiement avec des appuie sur espace sans casse la ligne on peux orienté la canne a droite ou a gauche avec les direction fleche ou zqsd. il faut toujours aller dans le sens inversse du poisson et le laisser ce fatiguer sans qu'il y ai trop de tensoin dans la ligne. Le floteur ou au leurre ne rapprote pas le meme possoin tout comme rivier lace nuit jour pluis soleil ou meme les region (je te laisse ameliorer et proposer des type de poisson avec des rareté).

sur le designe des batiments il faut que tu apprenne a faire des batiment plus mon carré avec des avancement pour pas que la ville soit juste une ligne droit ou de batiment en L verre l'avant ou des auvent devant typiquement l'equrie peut ne pas etre vu de face.

aussi j'ai l'impression que ce ne sont pas des vrais lumiere mais 3 different disgne avec un lumiere different c'est bien normal comme moyen de faire ? 

## Traité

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
- 2026-12-05 — Q2 : liberté de rôle, l'exploration au centre, artisanat façon La Guilde 2 → QUESTIONS.md Q2 (répondue), MECANIQUES.md § Validées et idée « Artisanat », ROADMAP.md C-7, QUESTIONS.md Q8 (pilier 3 de VISION)
- 2026-12-05 — Q3 : personnages plus grands → ROADMAP.md M1-1b (fait : 16 × 32), DA.md § Format
- 2026-12-05 — Q4 : combat au tour par tour → MECANIQUES.md § Validées, ROADMAP.md C-4
- 2026-12-05 — Q5 : Kingdom Two Crowns, arbres naïfs, effet « waouh », panoramas, ambiances variées → DA.md § Intentions, MECANIQUES.md idée « Panoramas », ROADMAP.md M1-2
