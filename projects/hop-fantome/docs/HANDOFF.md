# Handoff Log

Specialists add detailed notes here and return a summary of 5 bullets or fewer to the PM.
Newest entry at the top.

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
