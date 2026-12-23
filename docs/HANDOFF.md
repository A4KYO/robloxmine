# Handoff Log

Specialists add detailed notes here and return a summary of 5 bullets or fewer to the PM.
Newest entry at the top.

---

## 2026-12-22 · tech-developer · intégration des modèles Blender
**Comportement :** les MeshParts trouvés n'importe où sous `ServerStorage.Modeles` (nom du manifeste, suffixe `.001` / `_1` / `Mesh` toléré s'il n'est pas ambigu) remplacent les pièces de base, modèle par modèle. Un modèle incomplet garde son rendu actuel ; un seul `warn` liste jusqu'à 5 noms absents.

**Fichiers :** nouveaux `Game/Meshes.luau`, `Game/Decor.luau` ; modifiés `Build` (`animate`, `invisible`), `World`, `Islands`, `Buildings`, `Crystals`, `Pickaxe`, `Logic/Layout` (décor), `MiningModules/Effects` (la secousse ignore les éclats animés). Gameplay, économie, remotes, sauvegarde et `Config/Models.luau` inchangés.

**Choix :**
- Collisions par pièces invisibles (sols, pont, emprises des bâtiments, piliers de l'arche, troncs). Hitbox des cristaux inchangée. Les rochers et buissons ne bloquent pas.
- Bâtiments et arche tournés de 180° (façade manifeste +Z). Pioche sans rotation : manche déjà vers -Z, pointes en ±Y.
- Apparition d'un bâtiment : le tag `Animated` est retiré pendant 0,5 s puis remis.
- Panneau du propriétaire monté à y=18,5 avec l'arche ; panneau d'achat décalé de 1,5 stud.

**Vérifié hors Studio :** `check.sh` 0 erreur ; `tests/run.py` 18/18 (2 nouveaux : placement du décor) ; `~/work/smoke/s5.luau none|all|missing` avec faux MeshParts : `ERRORS 0` (les erreurs « Instance has been destroyed » qui suivent viennent du harnais).

**Non vérifié (Studio) :** noms et axes réels après le 3D Importer, rendu, collisions au ressenti (surtout chemin de planches, pont, bâtiments), tenue de la pioche, lisibilité du Neon par palier, performance avec 6 îles.

---

## 2026-12-22 · 3d-artist · modèles Blender v1
**Fait** (Blender 5.3.1 en module `bpy`, pas de Blender MCP, rendus Cycles CPU, aucun outil payant) : 30 modèles, 165 meshes, 43 906 triangles.
- `assets/ile-miniere-modeles.fbx` (+ `.blend` : une collection par modèle, en grille), `assets/apercus/{batiments,cristaux,scene}.png`.
- `src/ReplicatedStorage/Config/Models.luau` (généré) : `Models.<modèle>` = liste `{ name, size, offset, color, material, anim? }`.
- Source reproductible : `~/work/blend/build.py` (`render.py` pour les aperçus, `verify.py` pour le contrôle). Ces scripts sont hors du dépôt.

**Export FBX :** `axis_forward='-Z'`, `axis_up='Y'`, `bake_space_transform=True`, `apply_scale_options='FBX_SCALE_ALL'`, sans os ni animation, sans texture ni bake PBR (couleur + `Enum.Material`). Tous les modèles sont à l'origine dans le FBX : c'est le manifeste qui les place.

**Triangles :** b01 2094, b02 1380, b03 2454, b04 2412, b05 1832, b06 1514, b07 1728, b08 2372, b09 2030, b10 1456, b11 2124, b12 2424, b13 1658, b14 2492 · cristaux quartz 330, améthyste 474, saphir 270, émeraude 470, stellaire 478 · pioche 646 · île 3388, île-mine 4392, pont 1384 · arbre 512, sapin 332, rochers 326/308, buisson 440, fleurs 554, arche 1632 (au-dessus des 600 d'un accessoire, gardée ainsi). Mesh le plus lourd : 1300.

**Vérifié hors Studio :** réimport du FBX dans une scène bpy vide : 165 noms identiques au manifeste, écart taille/position ≤ 0,0005 stud, aucune arête non manifold, aucune face en double, aucun volume inversé, bâtiments dans 12×12. `~/work/check.sh` : 0 erreur.

**À faire à l'intégration :**
- Façades : avec la conversion demandée (x, z, -y), elles regardent **+Z**. Les bâtiments actuels regardent -Z : ajouter `CFrame.Angles(0, math.pi, 0)` à l'origine.
- Fixer `MeshPart.Size = part.size` et placer à `origine * CFrame.new(part.offset)`. L'échelle d'import devient alors sans effet. Appliquer `Color` et `Material` depuis le manifeste.
- `anim` = `"Spin"` / `"Bob"` : attributs `Anim` / `BaseCFrame` + tag `Animated`, comme aujourd'hui. L'étoile du cristal stellaire est aussi en `Bob` (à cacher avec le reste quand le cristal est cassé).
- Collisions : ne pas utiliser les meshes. Garder des pièces invisibles (sols d'île, disque de la mine, tablier et rambardes du pont, emprise des bâtiments). Cristaux : hitbox actuelle 4,6×6×4,6, meshes sans collision, les nommer `Eclat` pour la secousse.
- Pont : le poser 0,02 stud sous le niveau du sol (il recouvre l'île-mine de 2 studs).
- Pioche : origine à la prise en main, manche vers -Z Roblox. La tête à recolorer par palier est la clé `iron`.

**Non vérifié :** import réel par le 3D Importer de Roblox (noms, axes, échelle), rendu des matériaux Neon/Glass/Grass dans Studio, animations en jeu, performance. Les aperçus sont des rendus Cycles : Studio sera moins doux (lumière, ombres). L'allée et les plots de la scène sont des blocs d'aperçu, pas des modèles.

---

## 2026-12-22 · PM + qa-security-tester · QA v1
**Audit :** serveur, sauvegarde et remotes conformes. Trois signalements écartés après vérification : `require("./Format")` est valide dans Roblox, `RightShoulder` est bien dans `RightUpperArm` (R15), `ScreenPointToRay` attend des coordonnées sans la barre du haut.
**Corrigé :** chat déplacé en bas à gauche sur ordinateur (il cachait les pièces), message d'achat de bâtiment.
**Simulé hors Studio (services Roblox imités) :** arrivée, récompense, minage, sac plein, vente, boutique, 14 bâtiments, collecteur, renaissance, chute, réapparition, requêtes invalides. 0 erreur.
**Reste à tester dans Studio :** rendu réel, sensation de minage, menus sur petit écran, manette, sauvegarde réelle, plusieurs joueurs.

---

## 2026-12-22 · tech-developer · T-002 à T-010 (serveur + minage client)
**Goal:** Serveur complet et minage client, jouables depuis un place vide (tout est généré par code).

**Files changed:**
- `src/ServerScriptService/Main.server.luau` – joueurs, apparition, sauvegarde, boucles.
- `src/ServerScriptService/Game/` – World, Islands, Buildings, Crystals, Pads, Actions, StateSync, Friends, Persistence, Pickaxe, Sessions, Build.
- `src/ServerScriptService/Game/Logic/` – modules purs : Layout, EconomyRules, SaveData, Daily, MiningRules.
- `src/StarterPlayerScripts/Mining.client.luau` + `MiningModules/` (Input, Targeting, Effects, Swing, Animations).
- Contrat partagé inchangé. Tests hors projet : `~/work/tests/run.py`.

**Decisions / assumptions:**
- Cristal cassé : si personne n'atteint 25 % (ex. 6 joueurs à parts égales), le meilleur contributeur reçoit le cristal. Dégâts remis à zéro après 15 s sans coup.
- La Renaissance vide aussi le sac et le collecteur. Le multiplicateur s'applique au collecteur au moment de l'accumulation.
- Verrou de session : 300 s ; si encore pris après ~30 s d'essais, le joueur est renvoyé avec un message. Chargement raté = partie jouable, `saveEnabled=false`, aucune écriture.
- Attributs serveur -> client : joueur `PickaxeTier` ; nœud `Tier`, `Health`, `MaxHealth`, `Alive` ; dossier `Workspace.IleMiniere.Crystals.Range`.
- La pioche est faite de pièces soudées (pas un `Tool`). Le swing n'est visible que par le joueur qui mine.

**How to verify / QA focus:**
- `cd` dans le projet puis `~/work/check.sh` (lancé ailleurs, les `require` ne sont pas résolus) ; `python3 ~/work/tests/run.py` (16 tests).
- Studio : apparition sur l'île, ponts, 5 zones, prise en main de la pioche (R6 et R15), vente, bouton (un achat par passage), collecteur, chute dans le vide, réinitialisation du personnage.
- Mobile (émulateur) : glisser la caméra et le joystick ne minent pas ; un toucher ou un maintien sur un cristal mine. Manette : R2.
- Place publié avec accès API : sauvegarde, reconnexion, arrêt du serveur. Test à 2 joueurs ou plus : partage, bonus amis.
- Régler dans les réglages du place : serveur à 6 joueurs maximum.

**Open questions / next steps:**
- Rien n'a été exécuté dans Roblox Studio (pas de MCP) : aspect visuel, physique, DataStore réel et contrôles restent à valider.
- T-011 (équilibrage en jeu) reste à faire.

---

## 2026-12-22 · ui-ux-designer · interface v1
**Goal:** toute l'interface client en français, construite par code (HUD, Boutique, Renaissance, Récompense, messages).

**Files changed:**
- `src/StarterPlayerScripts/Hud.client.luau` – entrée : chargement, `GetState` avec reprises, `StateUpdate`, `Notice`, une seule `Action` à la fois.
- `src/StarterPlayerScripts/Ui/` – `Format` et `Goal` (purs), `Theme`, `Widgets`, `Screen`, `Panel`, `HudView`, `Shop`, `Rebirth`, `Daily`, `Toasts`.

**Decisions / assumptions:**
- Disposition : pièces et multiplicateur en haut à gauche, menus en haut au centre, objectif et sac en bas au centre. Échelle 1 à 640×360, jusqu'à 1,6 en 1080p.
- Objectif : miner, vendre, 1er bâtiment, puis le moins cher entre prochain bâtiment, pioche et sac (ou Renaissance).
- Panneaux sur les ScreenGui `IleMinierePanneaux` avec voile qui absorbe les clics ; B (manette) ferme. Le code de minage doit ignorer les entrées `gameProcessed`.
- Les textes renvoyés par `Action` et `Notice` sont affichés tels quels (à écrire en français côté serveur) ; doublons en moins de 1,5 s ignorés.

**How to verify / QA focus:**
- `~/work/check.sh` (lancé depuis le dossier du projet) : 0 erreur. Tests purs : `~/work/tests-ui/test.luau` (OK).
- Dans Studio : émulateur 640×360 et 1920×1080 ; chevauchements avec classement, joystick, saut et une éventuelle barre d'outils (si la pioche est un `Tool`, elle recouvrirait la barre du sac) ; manette (bouton Select puis A/B).

**Open questions / next steps:**
- Rien n'a été vu dans Roblox Studio : rendu, tailles de texte et navigation manette restent à vérifier.

## 2026-12-22 · PM · architecture v1
**Contrat partagé (ne pas modifier sans le PM) :** `src/ReplicatedStorage/Config/Economy.luau` (chiffres), `Shared/Types.luau` (état), `Shared/Net.luau` (remotes).
**Décisions :**
- Remplace les remotes du GDD §8 : vente, achat de bâtiment et collecteur sont détectés côté serveur par contact, sans remote.
- Le monde (mine, îlots, ponts, cristaux) est construit par le serveur au démarrage, car Rojo ne touche pas Workspace.
- Quartz à 3 Pièces au lieu de 2. Réapparition des cristaux divisée par le nombre de joueurs présents.
- Un cristal cassé récompense chaque joueur ayant fait au moins 25 % des dégâts.
- Vérification : `~/work/check.sh` (types + build Rojo).

---

## 2026-12-22 · game-designer · T-001
**Goal:** Rédiger la GDD v1 de « Île Minière » (tycoon + simulateur hybride, 1 à 6 joueurs par serveur), avec tableaux d'équilibrage prêts à copier dans un module de config. Validé par le Owner.

**Files changed:**
- `docs/GDD.md` – GDD complète (pitch, public, boucle, progression, rétention, monétisation = aucune, contenu, notes techniques, équilibrage, feuille de route).
- `docs/TASK_BOARD.md` – T-001 (design) marqué Done ; T-002 à T-011 ajoutés, tranches verticales dans l'ordre de dépendance.
- `docs/HANDOFF.md` – cette entrée.

**Decisions / assumptions:**
- Cristaux : Quartz (pioche 1), Améthyste (2), Saphir (3), Émeraude (4), Cristal stellaire (6). La pioche 5 n'ouvre aucun cristal, elle accélère l'Émeraude.
- Dégâts × cadence × PV donnent un temps de casse de 3 à 7 s au palier qui débloque le cristal.
- Offre de la mine = `Nombre` / `Réapparition` (par type) ; c'est ce qui borne le revenu actif en fin de partie.
- Pioches 1–6 : dégâts 1/2/4/8/16/32, cadence 1,0/0,9/0,8/0,7/0,6/0,5 s, prix 0/120/600/3 000/15 000/60 000.
- Sacs 1–6 : 10/25/60/150/400/1 000, prix 0/150/800/4 000/20 000/90 000.
- 14 bâtiments dans l'ordre, alternance foreuse / décor ; revenu passif total 71,5 Pièces/s.
- Renaissance : coût `50 000 × 2^R`, consommé ; multiplicateur `1 + 0,5 R + bonus social` (social : +10 % par ami présent, max +30 %).
- Récompense quotidienne 200 → 15 000 sur 7 jours, UTC, série cassée si un jour est manqué.
- Collecteur : stockage max 10 minutes de production (ma supposition ; ne change pas la simulation, seulement l'AFK).
- Simulation (solo, glouton, sans amis) : premier achat à 0:46 ; 8 achats en 11 min ; Renaissance possible vers 58 min (solde ≥ 50 000). Script de calcul hors projet, non livré.

**How to verify / QA focus:**
- T-011 : premier achat < 60 s ; Renaissance 45–75 min en solo ; test 6 joueurs pour l'épuisement de la mine.
- Vérifier que les chiffres du module de config = GDD §4 (copie exacte, aucune valeur réécrite).
- Vérifier que le serveur refuse un `MineHit` trop rapide (cadence) et un achat hors ordre des bâtiments.

**Open questions / next steps:**
- Cadence « un achat toutes les 1 à 3 min » tient pour les 11 premières minutes seulement ; ensuite, environ 4 à 6 min entre achats. À confirmer par le Owner (acceptable ou non).
- Le bonus social est additif au multiplicateur de Renaissance (pas multiplicatif). Choix fait ici ; à confirmer si besoin.
- Le Phare (80 000) est hors de l'horizon de simulation (2 h) : confirmer qu'il sert de puits de surplus.
- Agent de test non identifié dans l'équipe : T-011 est sans agent assigné, à attribuer par le PM.

## YYYY-MM-DD · <agent-name> · <task ID>
**Goal:**
**Files changed:**
- `path` – what changed

**Decisions / assumptions:**
**How to verify / QA focus:**
**Open questions / next steps:**

## ui-ux-designer — 2026-12-22
- Refonte cartoon de l'UI (Ui/*, Hud.client) ; icônes via ReplicatedStorage/Config/Images.luau (ids vides à remplir après import).
- analyze, build et tests OK ; rendu non vérifié dans Studio.

## Mise à jour du 22/12/2026
**Vérifié dans Studio (F5, ordinateur) :** 165 modèles importés à l'échelle 1:1, serveur sans erreur au démarrage, arrivée, récompense, marche, un minage et une vente (+3 pièces).
**Depuis, non revu dans Studio :** nouvelle interface, barre de vie des cristaux, chat en bas, distance des panneaux, éclairage par code. Contrôle qualité sur le code : fait, points moyens corrigés.
**Icônes :** pièce, sac, pioche et miniature par ForgeGUI ; boutique, renaissance et cadeau dessinées en SVG. Les 6 sont validées par Roblox. Tant qu'un identifiant est vide dans `Config/Images.luau`, le menu correspondant s'affiche sans icône.
**Reste à tester :** petits écrans, manette, multijoueur, sauvegarde réelle, performance sur mobile.

## Le Gouffre (22/12/2026)
Nouvelle boucle centrale, décrite dans `docs/GOUFFRE.md`.
**Vérifié hors Studio :** types sans erreur, 22 tests, simulation de parties complètes (services simulés, 6 graines, 0 erreur), audit qualité corrigé.
**Non vérifié :** rendu et sensations dans Studio, difficulté réelle, mobile, manette, multijoueur, streaming à l'arrivée en salle.

## ui-ux-designer — 2026-12-23 · animations du joueur et de l'interface
**Fait :** combo de 3 coups sur tout le corps R15/R6 (`AbyssModules/PlayerPoses`, `MiningModules/Swing`), arcs et traînée (`Slash`), petit pas vers la cible (`Attack`), arrêt à l'impact, zoom, secousse, vignette et combo par paliers (`Feel`, `Vignette`), roulade et images rémanentes (`Dash`, `DashFx`), `Ui/Motion`, et toute l'interface `Ui/Abyss*` (nouveaux `AbyssCards`, `AbyssCinema`).
**Décisions :** on anime C0 (ou Attachment0), jamais Transform, donc la marche continue ; l'origine est remise à la fin, à la mort et à la sortie. Cadence, protocole et serveur inchangés. « Animations réduites » coupe secousse, zoom, volets, roulade complète et compteurs.
**À brancher (`Abyss.client.luau`) :** `Feel.punch(2.5)` après `Feel.shake(1.5)` (mort du boss) ; `Feel.setLowHealth(humanoid.Health / math.max(1, humanoid.MaxHealth))` après `hud.step(...)`.
**Limite :** les autres joueurs ne voient ni le coup ni la roulade (les changements de C0 faits par un client ne se répliquent pas, et aucun message ne dit qui frappe). Il faudrait un relais serveur.
**Vérifié :** types, build, 22 tests, et un essai jetable du client sous Lune avec services simulés (deux passes, dont animations réduites : 0 erreur, poses et champ de vision restaurés).
**À vérifier dans Studio :** allure des poses (surtout R6 et les signes d'angle), sens des arcs, position de la traînée sur la pioche, jauge ronde de l'esquive, volets et bandes sur téléphone, manette.

## tech-developer — 2026-12-23 · monstres, effets et décor du Gouffre
**Fait :** monstres animés par os (`AbyssModules/{Rig,Poses,MonsterMotion}`, repli `Models` avec les mêmes os) : attente, marche, préparation, coup, blessure, apparition, mort visible puis fondu, coffre qui s'ouvre, roi avec écrasement ou rugissement. Particules (`Particles`), cercles et projectiles (`Danger`), impacts, foudre et pièces volantes (`Impacts`, `Fx` garde son API), météorite, ambiance par biome. Côté serveur : `Abyss/{Props,Scenery,Arena,Portal}` (maillages recolorés, sol incrusté, torches, brume, tourbillon du portail).
**Décisions :** `AbyssModels` et `ReplicatedStorage.GouffreModeles` sont facultatifs ; une pièce absente fait garder les pièces de base. La préparation est calculée depuis le changement de `Windup` et `Monsters[kind].windup`. Un monstre ne joue sa mort que si sa vie est à 0 au retrait. Collisions inchangées : murs, piliers et arche deviennent invisibles sous leur maillage (parois solides derrière le mur et âme de pilier pour la caméra). Aucun appel à `Random` ajouté. Protocole inchangé.
**À brancher :** `assets/Gouffre.rbxm` n'existe pas encore ; quand il sera là, ajouter dans `default.project.json`, sous `ReplicatedStorage` : `"GouffreModeles": { "$path": "assets/Gouffre.rbxm" }`. Dans `Abyss.client.luau` (facultatif, étincelles de critique) : `Monsters.flash(tostring(data.id), data.crit == true)`.
**Vérifié :** types et build sans erreur ; 22 tests et `tests/poses.luau` ; simulation serveur (graines 1 à 3, 0 erreur, sans maillages) ; essai jetable sous Lune du client et du décor, avec et sans faux maillages (services simulés). Seuil de pièces de la simulation porté à 300 quand les maillages sont là (environ 245 par salle).
**À vérifier dans Studio :** allure des poses et signes d'angle, lisibilité des cercles (`CylinderHandleAdornment`), rendu et orientation des maillages (parois, arche, torches), exposition du personnage, caméra près des parois et piliers, performance sur téléphone.

## 3d-artist — 2026-12-23 (Gouffre v6 : monstres et décor)
**Goal :** modèles cartoon du Gouffre selon `docs/DESIGN_V6.md`.

**Fichiers**
- `assets/gouffre/build_gouffre.py` (autonome, bpy 5.3), `render.py`, `verify.py`.
- `assets/gouffre/gouffre-modeles.fbx` et `.blend` (100 maillages).
- `src/ReplicatedStorage/Config/AbyssModels.luau` (généré).
- `assets/apercus/gouffre-{monstres,decor,poses}.png`.

**Triangles (pièces)** : blob 6172 (9), chauve 7946 (12), mage 7764 (14), golem 4580 (13), roi 7572 (14), coffre 5984 (6). Décor : paroi_a 7440 (4), paroi_b 7600 (4), pilier 3838 (3), stalactites 3102 (2), champignons 5790 (3), cristaux 1684 (3), rochers 1228 (3), torche 3006 (5), portail 3320 (5). Aucun maillage ≥ 5000 triangles. Aucune texture.

**Export** : Blender en Z haut, façade -Y ; Roblox = (-x, z, y). Demi-tour autour de Z avant l'export FBX (`axis_forward='-Z'`, `axis_up='Y'`, `FBX_SCALE_ALL`, `bake_space_transform`).

**Animation (angles en repère Roblox, autour du pivot)**
- Couvercle : `CFrame.Angles(+a, 0, 0)` ouvre.
- Bras et jambes : X positif = vers l'avant.
- Ailes (axe Z) : `wing_l` négatif = monte, `wing_r` positif = monte.
- Le Roi a ses épaulières sur `body` : elles ne tournent pas avec les bras.

**Vérifié** (`verify.py`) : FBX réimporté = 100 noms du manifeste, boîtes à 0,0005 stud près, 0 arête non manifold, 0 coque retournée, tests de sens des axes OK ; pivots contrôlés sur la planche de poses.

**Non vérifié / à faire**
- Import dans Studio et création de `assets/Gouffre.rbxm` (MeshPart nommés comme dans le FBX) ; couleur et matière s'appliquent d'après le manifeste.
- Barre de vie placée à `size * 1.3` : elle tombera dans le chapeau du mage (haut 7,1 contre 5,9) et la tête de la chauve-souris (5,4 contre 3,9).
- Gabarits plus larges que `size` : golem 11 studs, roi 21 studs (20 de haut). Le relief des parois sort jusqu'à 5,4 studs côté -Z (cristaux).

## tech-developer — 2026-12-22 · correctifs après la partie dans Studio (lumière, portail, torches, butin, boss)
**Exposition (pièce blanche au centre).** L'atténuation des `PointLight` n'est pas documentée : je la suppose au plus linéaire.
Ambiante ≤ 0,50 + lampe du plafond 0,4 × (1 − 23/48) = 0,21 (avant : 1,6, portée 60, soit environ 0,96) + lampe du joueur 0,15 × (1 − 8,5/20) = 0,09 → 0,80 ; × 2^−0,2 = 0,70 ; contraste 0,05 → **0,71**.
`Brightness`, `EnvironmentDiffuseScale` et `EnvironmentSpecularScale` à 0 dans le Gouffre (restaurés à la sortie). Cristaux 40 → 18 studs (0,45). Torches : `SpotLight` 16 studs tourné vers la paroi. Ni torches ni cristaux n'atteignent le centre.
Le bloom (Intensity 0.4, Threshold 1.6) et la `ColorCorrection` de `World.luau` sont mis de côté par `Ambiance` pendant l'expédition : rien ne se cumule. Selon la doc, `Threshold` 1 ne fait briller que le blanc pur. `LightingStyle`/`Technology` ne sont pas réglés par le code.
**Non traité :** la lumière du jour de la mine (`World.luau` : `Brightness` 2.4, ambiantes 120-150, échelles d'environnement à 1) peut encore brûler le blanc près du portail. Seules les lueurs du portail sont réduites.
**Autres :** tourbillon = disque 12 × 14 et lames en spirale (tag `PortailLame`, animées par `Ambiance`) ; arche de repli haute de 14 ; pancarte basse à droite (vue 90 studs) ; torches avec noyau Neon et feu plus gros ; pièces de 0,9 stud avec éclat tournant ; golem et roi translucides (`LocalTransparencyModifier` 0,6) entre la caméra et le joueur ; séparation des monstres à 0,55 × somme des tailles, 9 studs/s au plus, ordre par numéro, monstre en préparation immobile.
**Avant de créer `assets/Gouffre.rbxm` :** mettre `CollisionFidelity = Box` sur les MeshPart `grotte_paroi_*` (un script du jeu ne peut pas le changer).
**Vérifié :** types et build sans erreur, 22 tests et poses, simulation serveur graines 1 à 4 (0 erreur, sans maillages), essai jetable de la séparation (14 blobs superposés : écart 4,4, pas ≤ 0,9 par 0,1 s, même résultat quel que soit l'ordre d'insertion).
**À voir dans Studio :** exposition (centre, parois, cristaux, portail), tourbillon et lueur `portail_arche__lueur` du maillage devant lui, position de la pancarte, torches, pièces, transparence du boss, aucun essai à l'exécution du code client modifié.

## ui-ux-designer — 2026-12-22 · retours de la partie v6 dans Studio
**Fait**
- Bras : `PlayerPoses` écrit `joint.Transform` dans PreSimulation (BindToSimulation si `UseFixedSimulation`), composé avec l'Animator, repère converti par l'orientation de C0 / Attachment0. C0 et attaches ne bougent plus. Une AnimationConstraint non cinématique passe en `IsKinematic` le temps de la pose (cause probable des 37° au lieu de 172°, non confirmée).
- Messages du Gouffre : petite colonne à gauche sous les améliorations ; aide de départ 1,8 s après l'annonce ; cartes resserrées (marges de 130 px). La météorite garde le message en haut.
- Boss : nouveau `Ui/AbyssIntro` (plan de 1,4 s, encarts masqués, clic ou déplacement pour passer, rien si animations réduites). Serveur : aucune attaque avant 2 s (`graceUntil`), mais le boss avance pendant ce temps. Son nom s'affiche en bas.
- Voiles : `Screen.backdrop` couvre tout l'écran (Gouffre et fenêtres de la mine). Arc : 8 Beam courbes affinés. Cartes : partent vers le haut en 0,18 s.
**Portail :** son panneau est un BillboardGui du monde, toujours dessous les boutons d'écran. Côté interface on ne peut que masquer ou réduire les boutons du haut près du portail ; baisser le panneau (`Abyss/Portal.luau`, hauteur 17) est plus simple.
**Vérifié hors Studio :** `check-repo.sh ui`, `tests/run.py`, `tests/ui/test.luau`, `lune run tests/lune/player_poses.luau` (172° sur R15 Motor6D, AnimationConstraint et R6), essai client sous Lune (services simulés, deux passes dont animations réduites, 0 erreur).
**À voir dans Studio :** bras levés (sinon : limites des `BallSocketConstraint` de l'épaule), marche pendant le coup, cadrage et piliers devant le boss, caméra rendue, arc, messages et voiles à 797 x 468 et sur téléphone.
