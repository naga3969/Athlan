# Feuille de route

Version : 0.37.0 — 2026-12-07

Chaque jalon donne une version jouable. Les jalons sont découpés en tâches au moment où on les attaque. Une séance = un lot d'une à trois tâches = une PR (Q16) ; chaque tâche a un critère de fin vérifiable.

**Cap** (VISION, résumé) : un monde ouvert d'un seul tenant, très vaste, où l'on est libre de ce qu'on veut être — artisan, marchand, aventurier, chevalier, seigneur — et où l'on avance surtout en explorant et en se mêlant aux histoires des gens. On y va par cercles qui s'élargissent : **un coin de monde vivant** (l'auberge et Crest-Ogel), puis **une région** (Geberg), puis **l'Empire**. Les jalons lointains ne sont qu'esquissés : ils se précisent quand on s'en approche (refonte du 2026-12-05, demande d'Antoine, D-028).

| Jalon | Résultat | État |
|---|---|---|
| **Phase I — Un coin de monde vivant** (l'auberge de l'Aberu et Crest-Ogel) | | |
| **M0 — Fondations** | Projet Godot, générateur d'assets, tests, CI, version web | terminé |
| **M1 — L'auberge et l'entrée du village** | L'auberge et ses abords agrandis, l'entrée d'un village à l'est, plus réalistes, au pied des montagnes de Geberg | terminé |
| **M2 — Vie** | Le temps qui passe tout seul, interactions avec les objets et les PNJ (porte, puits, coffre), dialogues, intérieur de l'auberge, PNJ qui vivent (allées et venues, horaires) | terminé |
| **M3 — Systèmes** | Inventaire, objets, quêtes (affichage, mini-carte, étapes), sauvegarde | découpé (M3-0), à faire |
| **M4 — Métiers et récolte** | Première boucle d'artisanat : récolter (cueillette, bois, pierre, pêche), transformer (alchimie simple, cuisine), vendre ; outils et premières compétences (C-7) | — |
| **M5 — Le cœur social** | Compétences et origine au départ (C-1), réputation par lieu et par classe sociale (C-2), commerce (C-3) | — |
| **M6 — Combat et routes** | Combat au tour par tour par type d'arme (C-4) ; rencontres sur la route (se battre, payer, convaincre, recruter) | — |
| **Phase II — Une région** (le duché de Geberg) | | |
| **M7 — Crest-Ogel et la première histoire** | Le village complet (place, artisans, chapelle), ses habitants et leurs secrets ; une première grande histoire à plusieurs points d'entrée, avec des choix à conséquences (C-5) | — |
| **M8 — Geberg d'un seul tenant** | Plusieurs zones reliées sans écran de transition (D-003), lacs, alpages, col, panoramas qui récompensent l'exploration ; une ville | — |
| **M9 — Le camp et les compagnons** | Le camp, hub du jeu, qui grandit selon l'importance qu'on lui donne ; compagnons qui y restent (C-8) | — |
| **M10 — Posséder** | Acheter une maison, un atelier, un commerce ; produire et vendre, employés, à la *La Guilde 2* (C-7) | — |
| **Phase III — L'Empire** | | |
| **M11 — Voyager** | Un deuxième duché aux mœurs différentes (W-2), le voyage entre les deux, routes commerciales et leurs dangers | — |
| **M12 — S'élever** | Ascension sociale : chevalier au service d'un seigneur, conseiller d'un duc en campagne, seigneur d'une région | — |
| **M13 — Démo publique** | Son et musique libres (Q9), menus et options, souris et manette, finitions ; une version qu'on peut faire essayer | — |
| **Au-delà** | Les autres duchés, la chaîne d'établissements (mine, fonderie, forge), les grandes histoires de l'Empire, la magie | — |

Deux pistes de documentation avancent en parallèle (tâches indépendantes, utiles quand 2 PR attendent déjà une relecture) : **C — Conception** (rédaction des mécaniques) et **W — Monde** (structuration des notes d'Antoine).

## M0 — Fondations

- [x] M0-1 Structure du dépôt et docs de pilotage (CLAUDE.md, INBOX, docs/)
- [x] M0-2 Générateur d'assets : terrains raccordables, 7 props, 2 personnages, normal maps, manifeste, planche d'aperçu
- [x] M0-3 Projet Godot : sol par shader, décors depuis le manifeste, héros, PNJ, profondeur, collisions, jour/nuit, lumières
- [x] M0-4 Tests sans écran (10 tests) et captures automatiques
- [x] M0-5 CI GitHub Actions : vérification, captures, export web vers GitHub Pages
- [x] M0-6 Premier passage de la CI sur GitHub et version web en ligne : https://naga3969.github.io/Athlan/ *(déploiement réussi le 2026-12-05 ; Antoine confirme en y jouant)*

## M1 — L'auberge et l'entrée du village

Cadre (canon, INBOX du 2026-12-05 et `notes/Empire` § Geberg) : près d'un petit village du duché de Geberg, au pied des montagnes Moyard ; nature sauvage et fleurie, cours d'eau très purs ; architecture où pierre et bois se marient, toits végétalisés ; pins et mélèzes.
Ordre pensé pour que chaque tâche serve aux suivantes : d'abord les matières (eau, sols, végétation), puis les bâtiments, puis les cartes qui les assemblent, puis la vie et la passe finale.

- [x] M1-0 Découpage de M1 avec les retours d'Antoine (INBOX du 2026-12-05)
- [x] M1-1 **Eau** : ruisseau et mare animés par shader (reflets, courant), berges, roseaux, galets.
  *Fin : un ruisseau traverse la carte de test, il bouge, il ne se traverse pas à pied, captures jour / crépuscule / nuit.*
  *Fait (PR claude/m1-eau) : ruisseau du nord vers une mare, qui ressort à l'est ; à vérifier par Antoine : fluidité dans la version web.*
  *Reste pour plus tard : un pont ou un gué (le jour où la route doit franchir l'eau, sans doute en M1-7).*
- [x] M1-1b **Personnages plus grands** (réponse d'Antoine à Q3) : héros et aubergiste redessinés en 16 × 32 px, plus détaillés (visage, mains, vêtements en matières), modelé à la lumière du haut-gauche, contour côté ombre seulement ; collisions et lanterne recalées.
  *Fin : planche d'aperçu et captures avant / après ; marche dans les 4 directions ; tests verts ; `DA.md` § Format à jour.*
  *Fait (PR claude/m1-personnages) : 16 × 32, marche en 4 temps, ombre portée ; 3 tests. À vérifier par Antoine en jouant : allure de la marche, lisibilité des visages.*
- [x] M1-2a **Arbres à l'échelle et plus réalistes** (retour d'Antoine « trop naïf », référence Kingdom Two Crowns, Q5 : **les arbres d'abord**) : feuillu, épicéa et nouveau mélèze (`M`) de 3 à 4 personnages de haut, feuillage en touffes posées sur des volumes, branches visibles dans les trous, ombre portée en forme de couronne ; buisson refait de la même façon. Règles « Arbres » proposées dans `DA.md`.
  *Fin : planche d'aperçu et captures avant / après dans la PR ; `check.sh` passe.*
  *Fait (PR claude/m1-arbres) : 3 tests. À vérifier par Antoine : allure des trois arbres, contraste du feuillage la nuit.*
- [x] M1-2b **Sols plus réalistes** : pavés plus petits et usés, terre avec ornières et cailloux, herbe en touffes avec fleurs alpines (mêmes touffes que les arbres, à plat).
  *Fin : planche d'aperçu et captures avant / après dans la PR ; `check.sh` passe.*
  *Fait (PR claude/m1-sols) : pavés de ≈ 6 px usés, quelques-uns manquants ; terre tassée avec cailloux ombrés et paille ; ornières tracées par le shader dans le sens du chemin, bande d'herbe au milieu ; herbe en touffes ; fleurs alpines (blanches, jaunes, gentianes, roses) par plages ; 4 tests. À vérifier par Antoine : densité des fleurs, ornières sur les chemins.*
  *Reste pour plus tard : ornières dans les virages et en diagonale (D-015).*
- [x] M1-3 **Relief de montagne** : falaises et gros rochers en bord de carte (on comprend qu'on est au pied des montagnes), collision.
  *Fin : un bord de falaise sur la carte de test, sans couture visible, captures.*
  *Fait (PR claude/m1-falaises) : lettre `%` dessinée par le shader du sol (face de roche ≈ 46 px, dessus de plateau herbeux, arête, ombre et éboulis au pied, ressauts, flancs) ; gros rocher moussu `G` ; plateau au nord de la carte de test avec une gorge pour le ruisseau et un éperon à l'ouest ; 7 tests. À vérifier par Antoine : hauteur de la face, allure de la gorge, rochers.*
  *Reste pour plus tard : une cascade là où le ruisseau sort de la gorge ; un sentier pour monter sur le plateau (plusieurs niveaux de hauteur, D-017).*
- [x] M1-4 **Bâtiment modulaire pierre et bois** : soubassement de pierre, murs à colombages, fenêtres, porte, assemblés par morceaux (style de Geberg).
  *Fin : façade de l'auberge assemblée sur la carte de test, collision des murs, test.*
  *Fait (PR claude/m1-batiment) : façade décrite par travées (`buildings.py`) ; auberge `A` (7 × 4 cases) et maison `H` (4 × 3) ; rez-de-chaussée en moellons avec chaînes d'angle, étage à colombages, fenêtres à volets et géraniums, porte à hauteur d'homme, seuil ; fenêtres éclairées au crépuscule et la nuit ; emprise réservée et contrôlée sur la carte ; toit provisoire à part ; 7 tests. À vérifier par Antoine : allure de la façade, échelle porte / héros, fenêtres la nuit.*
  *Reste pour plus tard : pignons et murs de côté (bâtiments vus de biais ou en angle) ; une porte qu'on ouvre (M2).*
- [x] M1-4b **Menu de débogage** (demande d'Antoine, INBOX du 2026-12-05, priorité haute) : une touche (F1) ouvre un panneau pour tester ce qui est en place, aussi dans la version web : heure du jour (curseur et boutons jour / crépuscule / nuit), vitesse du temps, passe-muraille, vitesse du héros, téléportation aux points d'intérêt de la carte, affichage des collisions.
  *Fin : panneau utilisable en jeu et dans la version web, test du changement d'heure ; touches notées dans la PR.*
  *Fait (PR claude/m1-menu-debogage) : F1 ou ² ; heure continue (curseur au quart d'heure, boutons des 3 moments), vitesse du temps (0 à 120 min/s), passe-muraille, vitesse du héros (×0,5 à ×4), « Aller à » (départ, bâtiments, repères `[reperes]` de la carte), collisions, position et images/s ; 8 tests. À vérifier par Antoine : F1 dans la version web (sinon ²), lisibilité du panneau.*
  *Reste pour plus tard : une teinte d'aube propre (l'aube reprend celle du crépuscule) ; un cycle du temps qui tourne tout seul en jeu (mécanique à proposer).*
- [x] M1-5 **Toitures** : bardeaux de mélèze et toit végétalisé fleuri ; le toit s'efface quand le héros passe derrière.
  *Fin : effet visible en jeu, test du masquage.*
  *Fait (PR claude/m1-toitures) : deux formes (toit de face, pignon sur la rue) et deux matières (bardeaux lestés de pierres, toit végétalisé fleuri) ; auberge en bardeaux de face, maison en toit végétalisé à pignon ; le toit passe à 25 % quand le héros est derrière ou dedans ; 3 tests. À vérifier par Antoine : allure des deux toits, l'attribution des matières (inversable en une ligne), le fondu en passant derrière l'auberge.*
  *Reste pour plus tard : lucarnes sur le toit de l'auberge ; fumée de cheminée (M1-9).*
- [x] M1-5b **Maison tout en bois** (Q11 : la pierre est réservée aux bâtiments riches) : modèle de maison modeste en madriers, pignon sur la rue ; puis écurie et grange de même facture.
  *Fin : modèle dans le manifeste et la planche d'aperçu, posé sur la grande carte à la place de la dépendance provisoire.*
  *Fait (PR claude/m1-maison-bois) : construction `log` (madriers à angles assemblés, solin de pierre sèche, sablière du plancher) ; maison de bois `W` (pignon en bardeaux) et écurie `E` (5 × 3, porte à deux vantaux, porte de fenil, toit végétalisé) ; l'écurie remplace la maison provisoire à côté de l'auberge ; les deux sont aussi sur le bac à sable ; 4 tests. Et le menu de débogage passe sur B (INBOX). À vérifier par Antoine : allure des madriers et des angles, la porte d'écurie, B dans la version web.*
- [x] M1-5c **Grange** de même facture (madriers, grande porte charretière, fenil), posée près de l'écurie ou réservée pour Crest-Ogel (M1-8).
  *Fin : modèle dans le manifeste et la planche d'aperçu, posé sur une carte.*
  *Fait (PR claude/m1-grange) : grange `F` (6 × 4) en madriers, porte charretière sur deux travées (vantail droit entrouvert), étage de fenil à claire-voie avec deux portes de fenil, toit de bardeaux à pignon ; posée à droite de l'écurie avec un chemin de terre jusqu'à la route, et sur le bac à sable ; 4 tests. À vérifier par Antoine : proportions de la grange à côté de l'écurie, la claire-voie, la porte charretière.*
  *Reste pour plus tard : une charrette devant la porte (M1-6) ; une grange à rampe sur un terrain en pente (D-023).*
- [x] M1-6 **Props de l'auberge** : puits, charrette, bottes de foin, muret de pierre sèche, enseigne de « l'Aberu » (Q6, Q7), bancs ; *(proposé)* un abreuvoir de pierre devant l'auberge, puisque « Aberu » veut dire abreuvoir (Q7).
  *Fin : props dans le manifeste et la planche d'aperçu, posés sur la carte.*
  *Fait (PR claude/m1-props) : puits `p` (margelle, treuil, seau, petit toit), abreuvoir `a` (devant l'écurie, filet d'eau), bottes de foin `f`, banc `n`, enseigne `e` (chope peinte, au bord de la route), charrette `c` (dételée, chargée de foin, près de la grange), muret de pierre sèche `m` (une case, raccordable) le long de la route au sud ; posés sur `auberge.txt` et `bac_a_sable.txt` ; 4 tests. À vérifier par Antoine : lisibilité de l'enseigne, échelle de la charrette, le muret derrière les arbres.*
  *Reste pour plus tard : muret nord-sud et angles (D-024) ; enseigne accrochée à la façade ; une lanterne au puits.*
- [x] M1-7 **Grande carte de l'auberge** : abords agrandis (environ 100 × 50 cases, soit 2 à 3 écrans de large) avec route, cour, écurie, puits, ruisseau et mare ; devient la carte par défaut.
  *Fin : `game/maps/auberge.txt` chargée au lancement, caméra bornée, test de validité de la carte.*
  *Fait (PR claude/m1-grande-carte, avancée à la demande d'Antoine pour voir le rendu) : 100 × 50 cases ; plateau et falaises au nord, torrent dans une gorge qui se jette dans un lac de montagne, auberge et cour pavée, dépendance (maison provisoire en attendant l'écurie de M1-5b), route ouest-est, chemin vers le lac, forêt au sud ; est de la route laissé libre pour M1-8. Outil `tools/carte.sh` (vue d'ensemble). 4 tests (carte valide, d'un seul tenant d'ouest en est, berge et portes atteignables, carte par défaut et caméra bornée). À vérifier par Antoine : la carte entière (`carte_jour.png`), la place laissée au village, la densité de la forêt.*
  *Reste pour plus tard : écurie (M1-5b), puits et props de la cour (M1-6), cascade au débouché de la gorge, pont ou gué.*
- [x] M1-8 **Entrée du village de Crest-Ogel, à l'est** : la route mène à l'est vers 2 ou 3 maisons, un lavoir ou une fontaine, des jardins (le village complet viendra en M7).
  *Fin : on rejoint les premières maisons en marchant vers l'est depuis l'auberge ; captures.*
  *Fait (PR claude/m1-crest-ogel) : sur `auberge.txt`, à l'est de la grange : deux maisons de bois et une maison de notable de part et d'autre de la route, chemins de terre jusqu'aux portes ; lavoir couvert `l` au bord de la route avec son terre-plein et un banc ; deux potagers `j` fermés de clôtures de piquets `k` ; un lampadaire ; repères « Crest-Ogel » dans le menu de débogage (B) ; 4 tests (71 au total). À vérifier par Antoine : l'échelle du lavoir à côté des maisons, la lisibilité des potagers, la distance entre la grange et le village (≈ 10 cases, peut-être trop près).*
  *Reste pour plus tard : clôtures nord-sud et angles (comme le muret, D-024) ; une fontaine sur la place du village (M7) ; le lavoir et les potagers sur le bac à sable.*
- [x] M1-9 **Ambiance vivante** : fumée de cheminée, lucioles la nuit, herbe qui ondule, ombres de nuages.
  *Fin : effets visibles dans les captures, sans chute d'images par seconde dans la version web.*
  *Fait (PR claude/m1-ambiance) : fumée des trois bâtiments à cheminée (auberge, maisons), poussée vers l'est ; lucioles en essaims au bord du lac, la nuit ; rafales dans l'herbe ; ombres de nuages le jour ; bouton « Ambiance » dans le menu de débogage (B) pour tout couper ; 5 tests (76 au total). À vérifier par Antoine : la fluidité dans la version web (avec et sans « Ambiance »), la force des ombres de nuages, la vitesse des rafales, la densité de la fumée.*
  *Reste pour plus tard : feuillage des arbres qui bouge (DA § Arbres) ; papillons ou oiseaux le jour ; une teinte d'aube propre ; fumée plus épaisse le matin et le soir (quand le temps tournera tout seul).*
- [x] M1-8b **Village plus organique** (retour d'Antoine, INBOX du 2026-12-05 : « maisons moins carrées, différentes hauteurs ») : maisons de plain-pied et à étage, appentis accolés qui cassent le rectangle, pentes de toit variées ; Crest-Ogel replacé en ordre lâche (retraits et décalages par rapport à la route).
  *Fin : au moins trois nouvelles silhouettes au manifeste et sur la planche d'aperçu ; plus deux maisons voisines de même hauteur et de même alignement à Crest-Ogel ; captures avant / après.*
  *Fait (PR claude/m1-village-organique) : le générateur sait faire des maisons de plain-pied (`upper=""`), régler la pente du pignon (`pitch`) et accoler un appentis bûcher (`lean_to`, toit à un pan, bois de chauffage empilé). Quatre modèles : chalet de plain-pied `Q`, maison haute en pierre `K`, maison à appentis `V`, longère basse à appentis `U`. Crest-Ogel passe à six maisons sur trois rangs de retrait, reliées par des chemins qui tournent ; 3 tests (79 au total). À vérifier par Antoine : les silhouettes (`silhouettes.png`), l'allure de l'appentis, le village vu en entier (`village_entier.png`).*
  *Reste pour plus tard : bâtiments en angle ou de biais (il faudrait des murs de côté, M1-4) ; balcons et escaliers extérieurs ; terrain en pente.*
- [x] M1-10 **Passe de DA** : relecture des captures contre `DA.md`, corrections.
  *Fin : liste des écarts relevés et corrigés dans la PR.*
  *Fait (PR claude/m1-passe-da) : six écarts relevés (`DA.md` § Passe de DA), trois corrigés : fumée trop fine et trop blanche (bouffées plus grosses, gris moyen), étoiles blanches collées en traits clairs lus comme des os (espacées, blanc cassé), lac qui scintillait de partout (reflets plus rares sur l'eau dormante) ; 1 test ajouté et 1 complété (80 au total). À vérifier par Antoine : la fumée en mouvement, l'herbe vue de près.*
  *Reste pour plus tard : ombre portée des bâtiments plus marquée, trous du mélèze, clairières dans la forêt du sud.*

M1 est terminé (PR #20 fusionnée).

## M2 — Vie

Fiches proposées : `MECANIQUES.md` § « Vie du coin de monde » et `DA.md` § Interface (validées par la fusion de la PR M2-0). Ordre : d'abord l'horloge (les emplois du temps en dépendent), puis l'interaction et les dialogues (la boîte sert aussi aux objets), puis les intérieurs, enfin les PNJ qui circulent entre dehors et dedans. Le temps qui passe vient de M3 (D-030).

- [x] M2-0 Découpage de M2 et fiches de mécaniques proposées.
  *Fin : tâches M2-1 à M2-9 écrites avec leur critère de fin ; fiches « proposées » dans `MECANIQUES.md` et `DA.md` ; questions dans `QUESTIONS.md`.*
  *Fait (PR claude/m2-decoupage) : neuf tâches ; fiches « Vie du coin de monde » (temps, interaction, dialogues, coffres, portes et intérieurs, PNJ qui vivent) et « Interface » ; D-030, D-031 ; Q12 à Q14. À relire par Antoine : les fiches proposées (la fusion les valide), le format des dialogues (D-031).*
- [x] M2-1 **Le temps qui passe** : horloge qui tourne seule (1 min réelle = 1 h de jeu), jours de la semaine, affichage discret du jour et de l'heure, teinte d'aube propre ; le menu de débogage peut toujours l'arrêter ou l'accélérer ; les captures gardent une heure fixe.
  *Fin : test (l'heure avance, le jour change à minuit, l'arrêt marche) ; captures aube / jour / crépuscule / nuit.*
  *Fait (PR claude/m2-temps) : l'horloge tourne seule au lancement ; le jour change à minuit (« Jour 1 » à « Jour 7 », Q13) ; « Jour 3 — 14 h » en haut à droite, hors de la lumière du monde ; aube lilas bleuté, distincte du crépuscule (quatrième moment, touche T et menu) ; menu de débogage : boutons Arrêt / Normal / ×30, jour affiché ; `paused` prêt pour les dialogues ; captures à heure fixe, `aube.png` en plus ; 5 tests (85 au total). D-032. À vérifier par Antoine : le rythme (24 min par journée) en jouant, la teinte de l'aube, la lisibilité de l'horloge.*
  *Reste pour plus tard : police pixel de l'horloge (M2-2) ; dormir, saisons, météo (hors M2).*
- [x] M2-2 **Interagir** : touche E et clic gauche, choix de la cible la plus proche devant le héros, invite « E Verbe » au-dessus ; verbes et textes d'examen déclarés au manifeste ; puits, abreuvoir, enseigne et lavoir examinables (une phrase chacun, dans une boîte simple). Police pixel générée par `assetgen` (`DA.md` § Interface).
  *Fin : test du choix de la cible (devant, la plus proche, rien au-delà d'une case et demie) ; captures de l'invite et d'un texte d'examen, jour et nuit.*
  *Fait (PR claude/m2-interagir) : E ou clic gauche ; cible = emprise au sol la plus proche devant le héros (cône de 60°, 24 px ; au contact, même de côté) ; invite « E Verbe » en cartouche de bois au-dessus de la cible ; boîte de texte en bas (nom en couleur d'accent, texte coupé en lignes, E / clic / Échap pour refermer) ; héros immobile et temps suspendu pendant la lecture ; puits, abreuvoir, lavoir (Examiner), enseigne (Lire) et aubergiste (Parler, une réplique d'accueil) déclarés dans `tools/assetgen/interactions.py` puis au manifeste ; police pixel générée (`ui.py` → `assets/ui/pixel_font.fnt`, 11 px, accents français), aussi pour l'horloge ; `tools/capture.sh` accepte des options (`--face=up --interact`) ; 5 tests (90 au total). D-033. Textes *(proposés)*. À vérifier par Antoine : lisibilité de la police, place de l'invite, ton des textes.*
  *Reste pour plus tard : texte qui s'écrit, choix de réponses, nom en tête pour tous les PNJ (M2-3) ; invite à la manette (M13).*
- [x] M2-3 **Dialogues** : boîte de dialogue (nom, texte qui s'écrit, choix de réponses au clavier et à la souris), fichiers `game/dialogues/*.txt` (D-031), faits retenus pendant la partie ; le temps s'arrête pendant la conversation ; l'aubergiste a un premier dialogue *(répliques proposées, Q14)*.
  *Fin : tests du lecteur de dialogue (embranchement, fait retenu, condition) ; capture d'une conversation avec choix.*
  *Fait (PR claude/m2-dialogues) : lecteur `scripts/dialogue.gd` (passages, répliques, descriptions entre parenthèses, réponses, sauts, `~ retiens` / `~ oublie`, `[si …]` / `[si non …]`, typographie automatique, fautes signalées à la ligne) ; faits de la partie (`scripts/facts.gd`) ; la boîte de M2-2 écrit le texte lettre à lettre et propose les réponses sous la réplique (haut / bas, chiffres 1 à 4, survol et clic, Entrée, Échap) ; `game/dialogues/aubergiste.txt` (accueil, retour, soupe, le nom de l'Aberu, nouvelles des montagnes ; *proposé*, Q14) et `LISEZMOI.md` (le format, pour qu'Antoine écrive les siens) ; `--talk` pour les captures ; 5 tests (95 au total). D-034. À vérifier par Antoine : la vitesse d'écriture, le choix au clavier et à la souris, le ton de l'aubergiste.*
  *Reste pour plus tard : portraits ; variables chiffrées et tests de compétence (C-1, C-5) ; dialogues des habitants (M2-8).*
- [x] M2-3b **Le grand lac et la cabane du pêcheur** (INBOX et Q14, 2026-12-05) : la carte s'agrandit vers l'ouest ; le lac devient un grand lac qui ferme la carte à l'ouest ; sur sa rive sud, une cabane de pêcheur en madriers, un ponton de planches sur lequel on marche, une barque amarrée, un séchoir à filets.
  *Fin : la carte se charge sans erreur, le ponton se parcourt à pied mais pas l'eau autour (test) ; vue d'ensemble de la carte et captures jour / crépuscule / nuit de la cabane.*
  *Fait (PR claude/m2-grand-lac) : carte de 140 × 50 (40 colonnes ajoutées à l'ouest), grand lac jusqu'au bord ouest ; `tools/assetgen/lake.py` (planches de ponton, barque, séchoir à filets), bâtiment `fisher_hut` (`Y`) ; terrain `=` (ponton praticable), décor `flat` ; textes d'examen de la barque et du séchoir *(proposés)* ; 4 tests (99 au total). D-035, `DA.md` § Rive du grand lac. À vérifier par Antoine : la taille et la forme du lac, l'emplacement de la cabane, marcher sur le ponton (repère « Le ponton » du menu B).*
  *Reste pour plus tard : pêcher (M4) ; ponton orienté est-ouest ; intérieur de la cabane (après M2-5).*
- [x] M2-4 **Coffres** : coffre `x` au manifeste (images ouvert et fermé, contenu en texte), qui s'ouvre et dit ce qu'il contient, sans inventaire ; un coffre dans la grange ou l'écurie.
  *Fin : test (fermé, ouvert, reste ouvert) ; captures.*
  *Fait (PR claude/m2-coffres) : coffre de chêne généré (`courtyard.py`, image fermée et ouverte, `opened=` du décorateur `@prop`) ; « Ouvrir » puis « Regarder » ; ouvert pour la partie même si la carte est rechargée (fait `ouvert:<carte>:x,y`) ; section `[contenus]` des cartes pour un texte par coffre ; deux coffres sur `auberge.txt` (devant l'écurie, à la cabane du pêcheur) et un sur le bac à sable ; 4 tests (103 au total). D-036.*
  *Reste pour plus tard : le coffre de l'écurie rentre à l'intérieur quand elle en aura un ; prendre les objets (inventaire, M3) ; son de grincement (M13).*
- [x] M2-4b **L'auberge en complexe, l'échelle des bâtiments** (INBOX, 2026-12-05) : agrandir l'auberge en un ensemble de bâtiments autour de la cour, et fixer une règle d'échelle pour que la taille des maisons dehors corresponde à leur intérieur et aux personnages. Proposition dans Q17 (non bloquante).
  *Fin : règle d'échelle écrite dans `DA.md` ; auberge agrandie sur la carte ; captures. À faire avant M2-5 et M2-6, qui en dépendent.*
  *Fait (PR claude/m2-coffres) : règle « une case dehors = une case dedans » et gabarits dans `DA.md` § Échelle des bâtiments ; auberge `A` passée de 7 × 4 à 11 × 6 cases (salle commune 7 × 6 et cuisine 4 × 6, chambres à l'étage) ; aile `D` (`inn_annex`, 6 × 4 en madriers : dortoir des rouliers et remise à charrettes) alignée à sa gauche ; cour pavée prolongée devant ; bac à sable dégagé ; 3 tests (106 au total). D-037.*
  *Reste pour plus tard : aile en retour et porche côté route (il faut d'abord des murs de côté, voir M1-4) ; autres bâtiments du complexe selon la réponse à Q17.*
- [x] M2-4c **Des bâtiments qui cassent la ligne** (retour d'Antoine, INBOX du 2026-12-05, priorité haute ; Q17) : des façades qui avancent et reculent au lieu d'une seule ligne droite ; une aile en L qui vient vers l'avant (la cuisine de l'auberge, avec sa grande cheminée, Q17) ; l'écurie tournée, vue par son pignon ; des auvents sur poteaux devant les façades.
  *Fin : règles écrites dans `DA.md` § Bâtiments ; le complexe de l'Aberu ne forme plus une ligne droite (aile en L, ressauts, auvent) ; test (nouveaux modèles, L, lignes de façade, auvent devant une porte) ; captures jour / crépuscule / nuit / aube du complexe entier.*
  *Fait (PR claude/m2-batiments-relief) : aile de la cuisine `inn_kitchen` (`J`, 4 × 4, pierre et colombages, vue par son pignon, grande cheminée de 13 × 24 px) posée devant la gauche de l'auberge, son toit rejoint le toit principal : un L ; écurie `stable` tournée (3 × 5, porte dans le pignon) et avancée de deux cases ; aile du dortoir en retrait d'une case ; auvent `awning` (`u`, non solide, sur le calque de lumière 2 pour que les fenêtres derrière ne l'éclairent pas) devant la porte de l'auberge (porche) et devant celle du dortoir ; abreuvoir, tonneaux et aubergiste déplacés ; 4 tests (110 au total). D-038, `DA.md` § Casser la ligne et § Lumière (« Comment la lumière est faite »). À vérifier par Antoine : le L de la cuisine vu en jouant, l'écurie de pignon, les auvents de jour et de nuit (repère « Auberge » du menu B).*
  *Reste pour plus tard : appliquer la règle à Crest-Ogel (auvents, ateliers de pignon) ; vraies ailes en retour vues de biais quand il y aura des murs de côté.*
- [x] M2-4d **La forge du maréchal-ferrant** (Q17 : « le forgeron pas trop loin pour les fers ») : petite forge ouverte sous un grand auvent, près du complexe de l'Aberu, côté route ; enclume, foyer et soufflet, fers pendus. Le forgeron lui-même arrive avec M2-8.
  *Fin : forge générée et posée sur la carte ; captures jour / nuit (le foyer rougeoie la nuit).*
  *Fait (PR claude/m2-forge-portes) : décor `forge` (`g`, `tools/assetgen/forge.py`, 88 × 92 px, 5 cases de large) : foyer de pierre et hotte qui perce le toit et fume, braises, soufflet de cuir, enclume sur sa souche avec un fer encore rouge, baquet de trempe, fers, tenailles et marteau pendus au mur du fond, toit de bardeaux sur poteaux ; lumière du foyer allumée avec les lampes ; posée à l'ouest du complexe, côté route, sur une aire de terre battue (repère « La forge » du menu B) ; palette 0.10.0 (braises, suie, vide) ; les décors peuvent fumer (`chimney`). D-039. À vérifier par Antoine : la forge de jour et de nuit, sa place à l'entrée ouest du complexe.*
  *Reste pour plus tard : le forgeron (M2-8) ; ferrer un cheval, forger (C-7a, M4).*
- [x] M2-5 **Portes et cartes d'intérieur** : entrer par la porte d'un bâtiment (E ou en marchant dessus), fondu au noir, chargement d'une carte d'intérieur, sortie devant le seuil ; lien porte → carte déclaré dans la carte (`[portes]`). Premier intérieur minimal (une pièce vide) pour l'auberge.
  *Fin : test aller-retour (on ressort devant la bonne porte, à la bonne place) ; captures avant / après la porte.* Dépend de Q12 (non bloquante : la proposition s'applique si Antoine ne dit rien d'autre).
  *Fait (PR claude/m2-forge-portes) : section `[portes]` (`x,y : carte x,y`, écrite dans les deux cartes) ; porte = case de la travée `d` / `D` d'un bâtiment dehors, case de mur dedans ; seuil calculé (case libre voisine) ; on franchit avec E (« Entrer », « Sortir », sans boîte) ou en poussant vers la porte depuis le seuil ; fondu au noir de 0,25 s, heure, jour et réglages du menu B gardés ; arrivée sur le seuil, tourné à l'opposé de la porte. Intérieurs : plancher `_` et murs `X` dessinés par `Interior` (plancher de mélèze, mur du fond enduit et lambrissé, seuil de pierre, vide sombre ; `tools/assetgen/interior.py`), pas de nuages ni de lucioles ; pièce centrée à l'écran. Premier intérieur : `auberge_salle.txt`, pièce vide de 11 × 6 cases derrière la porte de l'auberge. Option de capture `--door=x,y`. 5 tests (115 au total). D-040, `LEGENDE.md` § [portes] et § Intérieurs. À vérifier par Antoine : entrer sous le porche de l'auberge (repère « Porte vers auberge_salle » du menu B) en marchant vers la porte ou avec E, ressortir.*
  *Reste pour plus tard (M2-6) : le soleil éclaire encore l'intérieur comme dehors (lumière propre aux intérieurs, fenêtres) ; murs de côté dessinés ; mobilier, cuisine. Portes des autres bâtiments quand ils auront un intérieur.*
- [x] M2-6 **Intérieur de l'auberge** : sols de plancher et murs intérieurs (vue de trois-quarts, mur du fond visible, murs de côté fins), mobilier généré (comptoir, tables, bancs, tonneaux, cheminée allumée, escalier), lumière des fenêtres selon l'heure et de la cheminée la nuit ; la **cuisine** dans l'aile en L, avec une **grande cheminée** où l'on pourra exercer le métier de cuisinier (Q17).
  *Fin : planche d'aperçu du mobilier ; captures jour / nuit de la salle commune ; `DA.md` § Intérieurs proposé.*
  *Fait (PR claude/m2-interieur-auberge, empilée sur claude/m2-forge-portes) : mobilier généré (`tools/assetgen/furniture.py`) : cheminée de la salle `h`, grande cheminée de la cuisine `w` (crémaillère, chaudron, four à pain), comptoir `r`, tables `t` et `v`, bancs `z`, vaisselier `d`, escalier `S` ; fenêtres `F` (carreaux au mur du fond, liseré de verre au mur de devant) ; chaperon d'enduit sur les murs de côté et de devant ; salle meublée et **cuisine 4 × 4** dans la même carte, reliées par un passage, avec sa propre porte sur la cour ; lumière d'intérieur (pas de soleil, ambiance selon l'heure, jour qui entre par les fenêtres, feu qui brûle jour et nuit et vacille) ; 5 tests (120 au total). D-041, `DA.md` § Intérieurs, `LEGENDE.md` § Intérieurs. À vérifier par Antoine : entrer par la porte de l'auberge et par celle de la cuisine, passer de la salle à la cuisine, la salle à midi puis la nuit (menu B).*
  *Reste pour plus tard : l'étage et les chambres ; l'aubergiste derrière son comptoir (M2-7) ; cuisiner (C-7a, M4) ; intérieurs des autres bâtiments.*
- [x] M2-7 **Les PNJ se déplacent** : recherche de chemin sur la grille (bâtiments, eau, objets, héros), emploi du temps par PNJ (`game/pnj/*.txt` : heure → lieu → action), passage des portes, saut direct quand le PNJ est hors de vue ; l'aubergiste suit le sien (écurie le matin, salle commune le jour, chambre la nuit).
  *Fin : tests (chemin trouvé autour d'un bâtiment, arrivée à l'heure, passage d'une porte) ; capture ou GIF d'un trajet ; menu de débogage : afficher le chemin des PNJ.*
  *Fait (PR claude/m2-pnj-deplacement) : emplois du temps `game/pnj/*.txt` et leur `LISEZMOI.md` ; grille de marche A* (`WalkGrid`) ; état des PNJ gardé d'une carte à l'autre (`Townsfolk`) ; marche, portes, saut hors de vue, attente et détour derrière le héros (`TownLife`, `Npc`) ; l'aubergiste suit le sien *(proposé)* : écurie à 5 h 30, puits à 7 h, comptoir à 8 h, soupe en salle à 12 h, comptoir à 14 h, coucher à 22 h ; menu B : « Chemins des PNJ » et où en est chaque PNJ ; `--paths` pour les captures ; 8 tests (128 au total). D-042. À vérifier par Antoine : menu B, temps ×30, suivre l'aubergiste de l'écurie au comptoir (et entrer dans l'auberge pendant qu'il y va).*
  *Reste pour plus tard : petites actions animées sur place (balayer, puiser) ; PNJ qui se gênent entre eux (un seul PNJ pour l'instant) ; trajets à plusieurs portes (carte → carte → carte) ; l'étage pour le coucher.*
- [x] M2-8 **Habitants** : 4 à 5 nouveaux personnages au générateur (variations de vêtements, de silhouettes et de coiffes de Geberg), placés avec leur emploi du temps et quelques répliques : servante et palefrenier à l'auberge, lavandière, jardinier, ancien et forgeron à Crest-Ogel (Q14 : Antoine laisse inventer Crest-Ogel en s'inspirant de la culture de Geberg dans `notes/Empire`, et ajoute un forgeron ; tout reste *proposé*).
  *Fin : planche d'aperçu des personnages ; captures du village habité à trois heures de la journée.*
  *Fait (PR claude/m2-habitants) : six habitants au générateur, avec de nouvelles silhouettes (cheveux longs ou dégarnis, coiffe, fichu, bonnet, chapeau de paille, barbe, robe longue, blouse, tablier de cuir, bâton, épaules larges) : servante, palefrenier, lavandière, jardinier, doyen, forgeron ; 14 couleurs de laine et de cheveux dans la palette ; emplois du temps (`game/pnj/`) et dialogues (`game/dialogues/`) *(proposés)* ; 4 tests (132 au total). D-043, `DA.md` § Personnages. À vérifier par Antoine : menu B, temps ×30, regarder Crest-Ogel de 6 h à 21 h ; parler à chacun.*
  *Reste pour plus tard : noms propres (Q18) ; PNJ qui s'évitent entre eux ; actions animées (laver, biner, battre le fer).*
- [x] M2-9 **Passe de DA de M2** (D-029) : relecture de l'interface et de l'intérieur contre `DA.md`, corrections.
  *Fin : liste des écarts relevés et corrigés dans la PR.*
  *Fait (PR claude/m2-passe-da) : cinq écarts relevés (`DA.md` § Passe de DA de M2), trois corrigés à la source : cartouche de touche blanc pur (texture libérée avant le rendu, gardée désormais), halo lisse du feu et des fenêtres dans le vide autour des intérieurs (fond insensible aux lumières), chaperon du mur de devant brûlé au blanc en plein jour (fenêtres du mur de devant plus douces) ; 2 tests (134 au total). À vérifier par Antoine : la touche « E » de l'invite et de la boîte (enduit, plus blanche), la salle de l'auberge de jour et de nuit.*
  *Reste pour plus tard : PNJ qui se posent sur le héros à la porte (avec les PNJ qui s'évitent) ; chemise de l'aubergiste qui touche le blanc près du feu (mineur).*

## M3 — Systèmes

Fiche proposée : `MECANIQUES.md` § « Inventaire et objets » (C-6, validée par la fusion de la PR M3-0). Ordre : les objets d'abord (tout le reste les manipule), puis le sac et les coffres, les dialogues qui donnent et prennent, la sauvegarde (dès que l'inventaire existe, pour ne pas la refaire), enfin les quêtes, qui ont besoin de tout cela et d'une fiche à elles (C-5a), et la mini-carte qui les montre. Une petite quête de démonstration *(proposée)* fait jouer l'ensemble.

- [x] M3-0 Découpage de M3 et fiche C-6 (inventaire) proposée.
  *Fin : tâches M3-1 à M3-9 écrites avec leur critère de fin ; fiche « proposée » dans `MECANIQUES.md` ; questions dans `QUESTIONS.md`.*
  *Fait (PR claude/m3-decoupage) : neuf tâches ; fiche « Inventaire et objets » (objets en texte, poids plutôt que cases, équipement minimal, écran de liste, coffres à deux colonnes, objets au sol, vol noté, `[si a …]` / `~ donne` / `~ prends` dans les dialogues) ; INBOX triée (caractéristiques, alchimie, ordre de la piste C) ; D-044 ; Q19 à Q21. À relire par Antoine : la fiche (la fusion la valide), Q20 (poids ou cases).*
- [x] M3-1 **Objets** : fiches d'objets en texte (`game/objets/*.txt` : identifiant, nom, catégorie, poids, valeur, description), lecture et erreurs signalées à la ligne (comme les dialogues), icônes 16 × 16 générées par `assetgen` pour une vingtaine d'objets de départ (pain, fromage, chandelle, couverture, corde, faucille, hache, couteau, canne à pêche, lanterne, clé, lettre, quelques plantes et matières) *(liste proposée)* ; `LISEZMOI.md` du format.
  *Fin : test (lecture d'une fiche, ligne fautive refusée, icône présente pour chaque objet) ; planche d'aperçu des icônes.*
  *Fait (PR claude/m3-objets) : 21 objets en sept fichiers (une fiche en bloc par objet, avec un champ `types` pour les sacs spécialisés), `ItemDB` et `Money` (valeurs en piastres), 21 icônes (`tools/assetgen/items.py`), planche `docs/apercu_objets.png` ; 5 tests (139 au total) ; réponses à Q19, Q20, Q21 reportées (`docs/monde/monnaie.md`, fiche inventaire) ; D-045 ; Q22, Q23. Rien ne s'affiche encore en jeu : l'écran d'inventaire est M3-2.*
- [x] M3-2 **Le sac et l'écran d'inventaire** : inventaire du héros (objets empilés, poids porté, charge, bourse en piastres affichée en pièces), **sacs spécialisés** (Q20 : emplacements, contenance, allègement des objets de leur type ; chiffres de Q23), écran **Tab** ou **I** (onglets par catégorie, liste, détail, actions Utiliser / Équiper / Jeter / Examiner), temps arrêté ; marche ralentie si trop chargé ; équipement minimal (main, autre main, tête, corps, pieds).
  *Fin : tests (ajouter, empiler, retirer, poids et surcharge, sac spécialisé qui allège son type et refuse les autres, équiper / ôter) ; captures de l'écran, jour et nuit (l'écran ne doit pas prendre la lumière du monde).*
  *Fait (PR claude/m3-inventaire) : `Inventory` (sac principal, deux sacs spécialisés, équipement, bourse, gardé d'une carte à l'autre) et `InventoryScreen` (onglets, liste, détail, E Manger / Équiper / Ôter, X Jeter) ; champs `emplacement`, `accepte`, `contenance`, `compte` dans les fiches ; sac à herbes et chaperon (icônes) ; paquetage de départ *(proposé)* ; la lanterne n'éclaire que tenue ; glyphe « × » ; 10 tests (149 au total) ; D-046. Jeter fait disparaître l'objet jusqu'à M3-3.*
- [ ] M3-3 **Prendre et poser** *(en cours, claude/m3-prendre-poser)* : `[contenus]` des coffres en listes d'objets ; fenêtre coffre / sac (Prendre, Déposer, Tout prendre) ; objets posés au sol (calque ou section de carte), « Ramasser » ; jeter au sol ; propriétaire et « Voler » (fait retenu, sans conséquence encore).
  *Fin : tests (prendre puis redéposer, objet jeté retrouvé après rechargement de la carte, vol retenu) ; captures de la fenêtre du coffre et d'un objet au sol.*
- [ ] M3-4 **Donner et recevoir en parlant** : `[si a objet]`, `[si a N objet]`, `~ donne`, `~ prends` dans les dialogues (`game/dialogues/LISEZMOI.md`) ; petite notification « + Pain de seigle » ; un échange simple avec la servante ou l'aubergiste *(proposé)*.
  *Fin : tests du lecteur (condition sur l'inventaire, don, prise refusée si on n'a pas l'objet) ; capture d'un échange.*
- [ ] M3-5 **Sauvegarde** : tout l'état de la partie (carte, case, regard, heure, jour, faits, PNJ, inventaire, coffres, objets au sol) dans `user://` (aussi dans la version web) ; menu **Échap** (Reprendre, Sauvegarder, Charger, Quitter) ; un emplacement de sauvegarde plus une sauvegarde automatique au passage des portes ; numéro de version du format, refus propre d'une sauvegarde illisible.
  *Fin : test aller-retour (sauvegarder, changer l'état, recharger : tout est revenu) ; capture du menu.*
- [ ] M3-6 **Quêtes** (après la fiche C-5a) : fichiers `game/quetes/*.txt` (titre, description, étapes déclenchées par des faits ou des objets, réussite), journal des quêtes (touche **J**), notification « Nouvelle quête » / « Étape suivante » ; sauvegardées.
  *Fin : tests (une quête démarre sur un fait, avance d'étape, se termine) ; captures du journal.*
- [ ] M3-7 **Mini-carte** : coin de l'écran, dessinée depuis la carte texte (eau, chemins, bâtiments, arbres en taches), héros au centre, repère de l'étape de quête suivie ; une carte plus grande à la touche **M** *(proposé)*.
  *Fin : test (le repère pointe la bonne case, même sur une autre carte : vers la porte) ; captures dehors et dedans, jour et nuit.*
- [ ] M3-8 **Une première petite quête** *(proposée)* : une histoire courte à l'Aberu ou à Crest-Ogel qui fait jouer l'ensemble (parler, chercher un objet dans un coffre ou au sol, le rapporter, recevoir des pièces), écrite en texte pour qu'Antoine la réécrive.
  *Fin : test qui la joue de bout en bout par le code ; captures des étapes.*
- [ ] M3-9 **Passe de DA de M3** (D-029) : écrans d'inventaire, de coffre, journal, mini-carte relus contre `DA.md`, corrections.
  *Fin : liste des écarts relevés et corrigés dans la PR.*

## C — Conception (docs, proposées à Antoine avant tout code)

Chaque tâche rédige une fiche « proposée » dans `docs/MECANIQUES.md` à partir des idées d'Antoine (section « Idées »), avec les questions qui restent. Rien n'est codé avant validation.

**Ordre** (INBOX du 2026-12-07) : C-6 et C-7 passent avant C-2 ; C-7 est un très gros morceau, découpé en une fiche par métier (C-7a). C-5a passe avant M3-6, qui en dépend.

- [ ] C-1 **Compétences et caractéristiques** du personnage, sans niveaux (VISION § 7), avec le choix d'origine au départ (VISION § 8) ; base commune au combat, au commerce et à la réputation.
  *Précisions d'Antoine (INBOX du 2026-12-07) : Constitution, Charisme, Perception, Intelligence, Dextérité (peut-être d'autres), de −50 à +50, qui renforcent les compétences ; jet sur compétence + caractéristique − difficulté (`MECANIQUES.md` § Idées, « Caractéristiques et jets »). Q19 : la « Force » est la Constitution ; jet de 1 à 100, −10 par point de difficulté, réussi sous le total.*
- [ ] C-3 **Commerce** : prix selon l'objet, la réputation et les caractéristiques.
- [ ] C-4 **Combat** par type d'arme (épée, hache, arc, magie) ; **au tour par tour** (Q4) ; la magie attend la description annoncée par Antoine.
- [ ] C-5 **Histoires et quêtes** : grandes histoires à plusieurs points de départ, secondaires et petites, qui se croisent, choix à conséquences (VISION § 10) ; réception, affichage, repère sur la mini-carte, étapes, réussite.
- [ ] C-5a **Quêtes, la partie M3** : format des fichiers de quête, étapes, déclencheurs (faits, objets, lieux), journal, ce que montre la mini-carte. Avant M3-6. Le reste de C-5 (grandes histoires croisées, conséquences) viendra avant M7.
- [x] C-6 **Inventaire** (préparation de M3) ; la partie « interactions » est rédigée dans `MECANIQUES.md` § « Vie du coin de monde » (M2-0).
  *Fait (PR claude/m3-decoupage) : fiche « Inventaire et objets » proposée dans `MECANIQUES.md` ; Q20, Q21.*
- [ ] C-7a **Métiers et ressources à récolter** (demande d'Antoine, INBOX du 2026-12-05, **prochaine tâche de la piste C**) : liste des métiers (herboriste, alchimiste, bûcheron, mineur, forgeron, chasseur, pêcheur, cuisinier…), les ressources de chaque milieu de Geberg (où, quand, avec quel outil, rareté), ce qu'on en fabrique, et le rôle des compétences dans la qualité. Prépare M4.
  *Fin : fiche « proposée » dans `MECANIQUES.md` (ou `docs/mecaniques/metiers.md` si elle est longue), questions ouvertes dans `QUESTIONS.md`.*
  *Précisions d'Antoine (INBOX du 2026-12-05) : un métier = une ou plusieurs compétences avec une mécanique propre ; botaniste, pêcheur, cuisinier, alchimiste (premier texte d'Antoine reçu le 2026-12-07), forgeron (à la *Kingdom Come: Deliverance II*), mineur, tailleur, bijoutier, chasseur (traque, qualité des animaux), et d'autres à proposer (`MECANIQUES.md` § Idées). Volumineux : sans doute une fiche par métier dans `docs/mecaniques/`, sur plusieurs séances (C-7a botanique et cueillette d'abord, puisque l'alchimie en dépend).*
  *Alchimie (INBOX du 2026-12-07) : ingrédients (plantes du botaniste, parties d'animaux du chasseur) à un ou plusieurs composants, dont les effets dépendent de la concentration ; extraire, concentrer, combiner (`MECANIQUES.md` § Idées). La fiche alchimiste suit la fiche botaniste. Exemples d'ingrédients et de composants : `notes/alchemie` (W-6).*
  *Pêche (INBOX du 2026-12-05) : la mécanique d'Antoine (lancer chargé, flotteur ou leurre, ferrer, fatiguer le poisson en tirant à l'opposé) est notée dans `MECANIQUES.md` § Idées ; la fiche pêcheur proposera les espèces et leur rareté (technique, eau, heure, temps, région).*
- [ ] C-7b **Posséder et produire** (Q2, référence *La Guilde 2*) : atelier, commerce, employés, production, chaîne d'établissements (VISION § 5). Prépare M10.
- [ ] C-2 **Réputation** par lieu et par classe sociale (artisans, commerçants, bandits, soldats, clergé, noblesse). *Après C-6 et C-7 (demande d'Antoine, INBOX du 2026-12-07).*
- [ ] C-8 **Le camp et les compagnons** (VISION § 8 et 9).

## W — Monde (structuration de `notes/`)

`notes/Empire` (≈ 56 Ko) est découpé en fiches dans `docs/monde/`, sans toucher à la note d'origine. Les incohérences d'orthographe relevées deviennent des questions.

- [ ] W-1 **Empire, vue d'ensemble** : organisation, rangs de noblesse, langue, capitale et palais → `regions.md`, `villes/cathare.md`, glossaire.
- [ ] W-2 **Les 14 duchés** : une section par duché dans `regions.md` (géographie, architecture, artisanat, tensions), Geberg est déjà posé (M1-0) ; compléter les 13 autres.
- [ ] W-3 **Croyances** → `peuples.md` (ou une fiche `croyances.md`).
- [ ] W-4 **Histoire de l'empire** → `histoire.md` (chronologie datée).
- [ ] W-5 **Carte d'ensemble** schématique de l'Empire *(proposée, à valider)*.
- [ ] W-6 **Grand livre des ingrédients** (`notes/alchemie`, INBOX du 2026-12-07) → `docs/monde/alchimie.md` : chaque ingrédient (milieu, saison, rareté, usages connus) et ses composants par partie, avec leur quantité en Ȼ ; liste des composants et de leurs effets connus ; graphies au glossaire (« Phillipenne » / « philipenne » / « Phillienne », « Hellebord », « Papouilles » sans composants : questions). Prépare C-7a (fiche alchimiste) et les fiches d'objets d'ingrédients.

## Plus tard (non planifié)

Les anciens « plus tard » ont rejoint des jalons : musique et sons → M13 (Q9, D-016) ; monde d'un seul tenant → M8 (D-003) ; souris et manette → M13 (la souris peut arriver dès M2 avec les interactions).
