# Handoff Log

Specialists add detailed notes here and return a summary of 5 bullets or fewer to the PM.
Newest entry at the top.

---

## 2026-12-23 · 3d-artist (décor)
**Fichiers :** `assets/sculta/decor/<modele>.sculta` (27), aperçus `assets/sculta/apercus/`. `python3 build.py <modele>` : 27 ok.
**Triangles :** manoir 13378 · autel 3224 · arche 4140 · lampadaire 1702 · cloture 2392 · tombe 1636 · citrouille 1652 · arbre_prairie 3710 · arbre_foret 2160 · arbre_jungle 3996 · glace 1172 · rocher_savane 1644 · pic_volcan 1602 · colline_a 4384 · colline_b 4382 · fleurs 2038 · herbe 810 · champignons 1910 · buisson 2300 · neige_tas 2058 · igloo 3272 · squelette_cotes 3180 · cactus 2342 · lave_flaque 1932 · rocher_fume 1726 · volcan 9764 · nuage 2600.
**Choix :** formes, dimensions et matières de `assets/blender/decor.py` (mêmes ensembles de matières par modèle). Décalques (visages de citrouille, pois, fissures) découpés dans une coque un peu plus grande. Collines et cône du volcan écrits en coordonnées calculées (les fonctions dépassaient les limites de Sculta) ; aides recopiées dans chaque fichier. Arche 7006 -> 4140 et collines ~6270 -> ~4400 pour passer sous 4 500.
**Reste :** rien vu dans Studio ; `--tout` (GLB + Models.luau) pas lancé.

---

## 2026-12-23 · 3d-artist · modèles des 12 animaux + fantôme
**Fichiers :** `assets/blender/lib.py` (primitives, matières, registre, aperçus ; API dans son docstring), `assets/blender/animaux.py`, `assets/apercus/animaux*.png`.
**Vérifié (script temporaire hors dépôt, bpy 5.3) :** 163 maillages, 419 coques fermées, normales vers l'extérieur, noms uniques, côté L à -X Roblox, hauteurs à moins de 0,5 % de la config, 7 à 14 maillages et moins de 6 000 triangles par modèle (girafe 5 998, la plus juste). Planches posées relues : pas de jour aux articulations.
**Triangles :** souris 5848, lapin 5842, mouton 5846, renard 5842, singe 5846, sanglier 5750, pingouin 5842, ours 5846, girafe 5998, éléphant 5840, aigle 5838, dragon 5846, fantôme 4378.
**Pour l'export :** `lib.reset()`, puis `animaux.build()` + `decor.build()` ; chaque pièce donne déjà `size`, `offset` (repère Roblox), `color`, `material`, et chaque os `pivot`, `parent`.
**Choix :** dragon à cornes de bélier enroulées ; iris orange (matière `dragon_orange`, donc recolorée par les variantes) au lieu de `oeil_blanc`, pour tenir 14 maillages.
**Pas fait :** rien testé dans Studio, pas de FBX (export = PM).

---

## 2026-12-23 · 3d-artist · décor (27 modèles, os `body`)
**Fichiers :** `assets/blender/decor.py` (`build()` sur `lib.py`), aperçus `assets/apercus/decor_{manoir,objets,zones,habillage,sol,fond}.png`. `python3 assets/blender/decor.py [feuille]`.
- Tailles L x P x H / triangles : manoir 69x16x40 /11218 · autel 16x16x0,56 /3264 · arche 64x4x32 /7006 (passage 56, poutre 58x6x1,9 à y=23) · lampadaire 3x3x12 /1454 · cloture 17x2x7 /2862 · tombe 5x4x6 /1596 · citrouille 6x5x5 /1726.
- arbre_prairie 7x6x13 /4254 · arbre_foret 8x8x16 /1996 · arbre_jungle 11x11x17 /4476 · glace 7x5x10 /1304 · rocher_savane 7x6x8 /1582 · pic_volcan 7x6x11 /1080.
- colline_a 45x34x25 /6278 · colline_b 45x34x25 /6256 (falaise vers -X Roblox, comme `World.hillMesh`, bouts identiques) · volcan 149x115x106 avec panache /6838 · nuage 30x10x10 /2600.
- fleurs /2640 · herbe /858 · champignons /2222 · buisson /2168 · neige_tas /2232 · igloo /3014 · squelette_cotes /4460 · cactus /2536 · lave_flaque /2042 · rocher_fume /1742.
- Vérifié : noms uniques, coques fermées et orientées vers l'extérieur, moins de 5 000 triangles par maillage. Matières préfixées `d_` (sauf `sol`, `sol_clair`). Pas encore exporté en FBX ni vu dans Studio.

## 2026-12-23 · tech-developer · intégration des maillages
**Goal:** utiliser les maillages `HopModeles` quand ils existent, avec repli sur les formes simples (dossier ou pièce absente).
**Files changed:**
- `ReplicatedStorage/Config/Models.luau` (table vide, à écraser par `export.py`), `ReplicatedStorage/Shared/MeshModels.luau`
- `Play/AnimalModel` (rig depuis le manifeste, écrasement de tout le corps, clignement), `Play/Rig` (élan des pattes, hochement, ressort oreilles/queue/trompe), `Play/GhostModel` + `Play/Bodies` (maillage `fantome` pour les tirs et les joueurs humains)
- `Game/World` (collisions inchangées mais invisibles si le maillage est posé), `Game/Decor`, `Game/Logic/Dressing`, `tests/run.luau`

**À ajouter à `default.project.json` une fois `assets/HopModeles.rbxm` créé (pas fait) :**
```json
"ReplicatedStorage": {
  "$path": "src/ReplicatedStorage",
  "HopModeles": { "$path": "assets/HopModeles.rbxm" }
},
```
Les MeshPart doivent garder leurs noms `modele__os__matiere` (n'importe quelle profondeur). Le code applique le demi-tour d'import de Studio (comme dans Le Gouffre).

**Decisions / assumptions (lues dans `decor.py` à cette date) :**
- Obstacles dessinés pour r = 3, s = 1 : échelle (r/3, s, r/3). Collines 44 x 24 x 34, falaise côté -X (demi-tour à gauche).
- Manoir, autel, arche, lampadaire, clôture (17 de large), tombe, citrouille : taille naturelle.
- Budget Decor : 1500 MeshPart ; au-delà, les formes simples restent visibles.

**How to verify (Studio, rien n'a été joué) :**
- `check.sh` : 0 erreur, 13/13. Essai hors Studio (lune, faux objets Roblox) avec le manifeste tiré de `animaux.py`/`decor.py` : rigs et décor construits, 947 MeshPart côté Decor.
- Sens des maillages (façades, falaises), pattes et ailes articulées, pas de fente à l'écrasement, clignement.
- Nom des zones lisible sur les deux faces de l'arche ; visibilité du pseudo des joueurs fantômes.
- Collisions invisibles cohérentes avec le décor ; 60 img/s sur téléphone avec ~65 animaux.

---

## 2026-12-23 · tech-developer · jeu client (« game feel »)
**Goal:** tout le ressenti côté client de Hop Fantôme (animaux, tirs, caméra, sons).
**Files changed:**
- `src/StarterPlayerScripts/Play.client.luau` – point d'entrée, lance `Play/Main`
- `Play/Specs`, `AnimalModel`, `Rig` – 12 animaux en pièces (12 à 22), variantes, animation procédurale
- `Play/HerdView` (pool, LOD 250/450, BulkMoveTo), `Bodies`, `Targets`, `Aim`, `Ghosts`, `GhostModel`, `Effects`, `Camera`, `Flight`, `Moon`, `Sounds`, `Me`

**Decisions / assumptions:**
- Le dossier `Play` et le LocalScript `Play` ont le même nom : le point d'entrée cherche le dossier par classe (ne pas écrire `script.Parent.Play`).
- Recharge humaine 0,5 s (comme le serveur). Bouton tactile maintenu = tir répété à la recharge.
- Fichiers ajoutés hors liste : Me, Main, Specs, Targets, GhostModel.

**How to verify / QA focus:** `check.sh` : aucune erreur de type, build OK. Rien n'a été joué dans Studio.
- Silhouettes et sens des 12 animaux (museau vers l'avant), membres articulés, ailes.
- Visée et tir : souris, tap, R2, bouton tactile ; toucher un animal qui marche ; cadenas rouge.
- Vol de caméra à la possession, zoom par taille (girafe), FOV, secousses éléphant.
- Masquage du personnage (respawn, accessoires, départ d'un joueur), à deux joueurs.
- Sons : vérifier que chaque `rbxasset://sounds/...` s'entend (un fichier absent reste muet).
- 60 img/s sur téléphone avec ~65 animaux.

---

## 2026-12-23 · tech-developer · Serveur complet
**Goal:** Tout le serveur de Hop Fantôme et les tests des modules purs.
**Files changed:**
- `src/ServerScriptService/Main.server.luau` – câblage seul.
- `src/ServerScriptService/Game/{World,Herd,Moon,Shots,Runs,Bodies,Economy,Sessions,Profiles,SaveData,Persistence}.luau` – `Profiles` = arrivée/départ, autosave 120 s, BindToClose.
- `src/ServerScriptService/Game/Logic/{Gain,Chain,Wander,Layout,Aim,Flight}.luau` – décisions pures.
- `tests/run.luau` – 10 tests (lune), dont Monte-Carlo de progression des rangs (96 à 100 %).

**Decisions / assumptions (non fixées par le contrat):**
- Chance : multiplicateur = (1 + 0,15 x niveau moyen) x MOON_LUCK pendant la lune.
- Tir en humain : recharge 0,5 s (comme le client).
- Tir refusé par le serveur : `ShotEnd` "rate" envoyé au seul tireur (aucun cœur perdu). Tir en vol annulé si la série change : "rate" à tous.
- Échange : réservé à deux joueurs en série, sans condition de rang, ne remplit pas l'album. Gain = SWAP_GAIN x maillon, sans autre bonus.
- Murs invisibles dans `workspace.Limites` (pas dans `Carte`) : Roblox ignore CanQuery=false sur une pièce solide.
- Jeu bloqué (tirs refusés) tant que la sauvegarde n'est pas chargée (jusqu'à ~35 s si verrou tenu ailleurs).

**How to verify / QA focus (rien testé en Studio):**
- Téléportation à la possession (R15 et R6, animaux géants, aigle/dragon en altitude), retour à l'autel.
- Contrôle anti-bond : aucun rappel intempestif avec sauts, vol du dragon, latence.
- Échange à 2 joueurs, expiration avec fantôme en vol, mort/reset/départ en série (cagnotte versée).
- Sauvegarde publiée (API DataStore activée) et non publiée (saved=false).

---

## 2026-12-23 · ui-ux-designer · Interface (HUD, panneaux, tactile)
**Goal:** Interface complète de Hop Fantôme, mobile d'abord.
**Files changed:**
- `src/StarterPlayerScripts/Ui.client.luau` – assemblage et liaisons (State, attributs, Signals, remotes).
- `src/StarterPlayerScripts/Ui/*.luau` – HUD de série et hors série, visée, échelle des rangs, bouton de tir, popups, bilan, panneaux Améliorations et Album, messages, pleine lune, guide.

**Decisions / assumptions:**
- Le script `Ui` et le dossier `Ui` portent le même nom : le script cherche l'enfant de classe `Folder` et charge les modules sans type (l'analyseur ne suit pas ce chemin). Même piège pour `Play.client.luau` / `Play/`.
- `ShotResult` ne nomme pas le partenaire d'un échange : le client prend le joueur en série le plus proche de l'impact (sinon « Échange de corps ! »). L'autre joueur ne reçoit aucun popup, seul un `Net.Notice` serveur peut le prévenir. Proposition : ajouter `partnerId` à `ShotResult`.
- `Signals.FireButton` : `true` à l'appui, `false` au relâcher (aussi si le bouton est masqué).
- Une carte de bilan se ferme après 4 s, au toucher, ou au tir suivant (après 0,8 s).

**How to verify / QA focus:**
- Aucun test en Studio (indisponible) ; analyse des types sans erreur dans l'interface.
- Téléphone paysage (~667×375) : chevauchements, bouton de tir contre bouton de saut, échelle compacte.
- Barre de temps sous 3 s, achats (attente, refus), album, échange à 2 joueurs.

---

## 2026-12-23 · game-designer · T-001
**Goal:** Remplir le document de design (GDD) de Hop Fantôme : cible 8-14 ans, boucle, progression, rétention, roadmap M1/M2.
**Files changed:**
- `docs/GDD.md` – sections 1 à 9 remplies en français ; section 5 explique pourquoi chaque tir diffère (tableau espèce -> question posée).
- `docs/HANDOFF.md` – cette entrée.

**Decisions / assumptions:**
- Aucune monétisation en v1.
- Chiffres lus dans `Balance.luau`, `Animals.luau`, `Zones.luau` ; aucun fichier de config ni `CONTRAT.md` modifié.
- Coût total de toutes les améliorations : environ 73 000 âmes (calculé à partir des formules de `Balance.luau`).

**Réglages proposés (non appliqués, à valider en playtest) :**
- `coeur` : croissance 6 -> 3 (coûts 150 / 450 / 1 350 au lieu de 150 / 900 / 5 400).
- `duree` : croissance 1,75 -> 1,5 (dernier niveau ~2 300 au lieu de ~9 200).
- `chance` : croissance 1,9 -> 1,6 (dernier niveau ~3 200 au lieu de ~10 700).
- Total estimé après ces trois changements : ~40 000 âmes.

**How to verify / QA focus:**
- Mesurer les âmes gagnées par session de 10 minutes avec des joueurs de 8 à 14 ans, puis ajuster les coûts.
- Vérifier que le texte « Chance » correspond à un effet réel : `Formulas` dans `Balance.luau` n'utilise pas encore la chance pour les variantes.

**Open questions / next steps:**
- La clé DataStore n'est pas définie dans `CONTRAT.md`.
- Valeurs de gain par session à confirmer avant de figer les coûts.

## 3d-artist (2026-12-23) : animaux et fantôme en Sculta
- Fichiers : `assets/sculta/animaux/<modele>.sculta` (13). Mêmes noms de pièces, os et pivots que l'ancienne version Blender ; aperçus dans `assets/sculta/apercus/`. `build.py <modele>` : 13 « ok ». `--tout` non lancé (GLB et Models.luau à régénérer).
- Triangles (maillages) : souris 5760 (12), lapin 5446 (14), mouton 5898 (11), renard 5746 (14), singe 5918 (14), sanglier 5712 (14), pingouin 5676 (12), ours 5450 (11), girafe 5992 (13), elephant 5984 (13), aigle 5902 (14), dragon 5912 (14), fantome 4136 (7).
- Renard : sous le budget, bout de queue blanc net (roux coupé), sourcils posés sur le crâne, pattes au sol.
- Dragon redessiné (création originale) : branchies en massue et cornes courtes orange, ventre et bosses roses, ailes en pétales, queue enroulée. Palette de `matieres.json` inchangée.
- Chaque fichier contient les mêmes aides yeux et pattes (modifier partout si besoin).
- Défauts restants : presque tous les animaux sont à moins de 600 triangles du plafond ; facettes visibles sur la laine, les orteils et les petites pièces ; taches de la girafe en plaques légèrement en relief. Recouvrement des articulations vérifié sur les coordonnées et les vues fixes, pas en rotation.

## ui-ux-designer (2026-12-23) : icônes 3D et habillage brillant
- `Ui/Icon3D.luau` (+ `Ui/Framing.luau`, pur et testé) : vignettes 3D tirées des maillages du jeu, emoji de repli si un maillage manque. Animaux cadrés tête et épaules, silhouettes pour l'inconnu et le verrouillé. L'album ne les construit qu'à sa première ouverture (`Window.onFirstOpen`).
- Style : `Widgets.gloss` (dégradé et reflet), boutons à lèvre qui s'enfoncent, contours colorés.
- Carte des âmes déplacée en haut à gauche (sous la barre Roblox) ; l'échelle des rangs descend à y = 114 et fait 60 px de large sur téléphone (42 avant).
- Les modèles `icone_*` ne sont pas encore dans `Models.luau` : emojis en attendant.
- À vérifier dans Studio : cadrage et lisibilité des têtes à 20 px, éclairage des vignettes, sens de la façade, chevauchements sur 844×390, fluidité de l'ouverture de l'album sur téléphone.

## 3d-artist (icônes) — 2026-12-23
- 13 icônes d'interface dans `assets/sculta/icones/icone_*.sculta` (os `body`, matières `icone_*`, façade -Y, environ 2 x 2 x 0,6 studs, base à z = 0).
- `build.py` sur les 13 : toutes « ok », chacune sous 1 200 triangles (maximum : cadenas, 1 188). Aperçus dans `assets/sculta/apercus/`.
- Flèche, cœur, étoile, éclair et trèfle sont des `loft` à coordonnées écrites en dur (bords ronds calculés hors Sculta) : `bevel` était écrasé sur ces contours.
- À faire : `--tout` non lancé (GLB et `Models.luau` à régénérer) ; rendu en ViewportFrame non vérifié dans Roblox.

## tech-developer (2026-12-23) : correctifs QA performance et mise en page
- Album : vignettes 3D construites par lots de 4 par image, seulement pour les têtes d'espèce et les cases trouvées ; « ? » en texte sinon ; marques de variante en texte.
- Échelle des rangs : emojis partout, têtes 3D pour le rang actuel et le suivant (mises en cache), cadenas en emoji. Améliorations : icônes créées à la première ouverture.
- Popups : icône sous le texte. Messages : à droite (y = 190) pendant une série. Texte de pouvoir : 290 x 36, deux lignes.
- Décor : sans maillage `volcan`, dalle et paroi au fond (le mur invisible retenait déjà les joueurs ; seul le visuel manquait).
- À vérifier dans Studio (non testé) : ouverture de l'album sur téléphone, chevauchements à 844x390 et 667x375, lisibilité du pouvoir du dragon.

## ui-ux-designer (2026-12-23) : interface façon « simulateur » (capture du propriétaire)
- Style : Montserrat Heavy, contours noirs épais, bordures presque noires, dégradés vifs, picots sur les grands boutons (`Theme`, `Widgets.gradient/tint/studs`).
- À gauche : tuiles « Améliorer » et « Album » (cachées en série). En bas à gauche : âmes, record, couronnes sans panneau (au-dessus du joystick en tactile).
- En bas au centre : bouton doré « SAUTE ! » sur toutes les plateformes (nouveau : clic maintenu ou touche E ; tactile : maintenu comme avant, mais plus à côté du saut) et barre des 7 rangs, qui remplace l'échelle de gauche.
- Panneaux et bilan : bandeau coloré, croix rouge, cartes en dégradé. Messages et popups : texte contouré sans boîte.
- Mises en page calculées (pas vues) pour 844x390, 1366x768, 1920x1080. `check.sh` : types=0, tests=0, build=0.
- À vérifier dans Studio : rendu de Montserrat et des contours (petits textes), débordement des icônes 3D des tuiles, confort du bouton « SAUTE ! » au pouce, joystick et saut sur vrai téléphone, touche E.

## tech-developer (2026-12-23) : maillages peints, sol à plots, contours, plein jour
- Matières : `lueur`/`eclat` jamais recolorées ; seuls les yeux (tête, corps du fantôme) clignent. `sol` teinté par zone.
- Doré / cristal : teinte multipliée sur les couleurs de sommet, SmoothPlastic + reflet (+ petite lumière dorée).
- Sol : dalles `dalle` 3 colonnes (320 studs de large, collines comprises), 2 rangées par zone, 1 au manoir ; lisières et chemin seulement si `dalle` manque. Couleurs de zone vives, manoir violet.
- `Play/Outline.luau` : contour sombre sur mon corps, mon fantôme et 8 proies possédables proches (< 160 studs).
- Lumière : 14 h, ColorCorrection `HopJour`, Bloom `HopEclat`, atmosphère bleue légère. Contour noir sur les noms d'arche et pseudos.
- Hitbox inchangées. Girafe : vignette cadrée sur le haut de la tête.
- `check.sh` : types=0, tests=0, build=0. Rien vu dans Studio. À vérifier : couleurs de sommet importées, rendu doré/cristal, scintillement du sol, contours (fantôme translucide), bloom sur les yeux, fluidité sur téléphone (~39 dalles à plots).

## 23 décembre 2026 : tests de la v2 dans Studio
- Import vérifié : 197 maillages, couleurs par sommet conservées, aucune rotation à l'import (`MeshModels.IMPORT = identity`).
- Tir maintenu : ne part que sur une proie possible, assez proche et dégagée ; 0,35 s d'attente à l'arrivée dans un corps.
- Tactile : caméra « Classic » imposée par `StarterPlayer.DevTouchCameraMovementMode` dans `default.project.json`, interdit depuis un LocalScript (la « suiveuse » se retournait vers le manoir).
- Non testé : vrai téléphone, plusieurs joueurs, sauvegarde.

## tech-developer (2026-12-23) : bases des joueurs, côté serveur
- `Game/Bases.luau` (attribution, réserve, collecte, `BuySlot`, `GoBase`, attributs), `Game/BaseWorld.luau` (décor), `Game/Logic/Plot.luau` (calculs purs), `SaveData` (`slots`, `basePot`, `baseAt`), trois remotes dans `Net`, `FLOOR_TOP` et `PEDESTAL_TOP` dans `Config/Base`. Branché dans `Main`, `Profiles`, `Runs.finish`, `World.build`.
- Choix : un joueur sans base produit quand même (il collecte dès qu'il en reçoit une) ; en restant sur la dalle, une collecte toutes les 2 s ; `GoBase` pose le joueur 4 studs devant l'entrée ; prix et collecte refusés pendant le retour à l'autel.
- Repères : `Socle_*` et `Collecte` sont des cylindres (hauteur = Size.X) ; la face Front de `Pancarte` regarde l'allée centrale.
- Budget : 78 pièces par base sans maillage ; 64 MeshPart pour les 8 bases, 398 sur 1500 au total, posés en dernier.
- Vérifié hors Studio : tests, simulation avec 10 faux joueurs (hors ligne, collecte, achat, départ, file d'attente) et aperçu du décor en formes simples.
- À vérifier dans Studio : marches et collisions, contrôle anti-bond après `GoBase`, citrouilles et lanternes sur les poteaux, éclat de la dalle (bloom), lisibilité de la pancarte depuis l'autel, plusieurs joueurs, vraie sauvegarde, fluidité sur téléphone.
