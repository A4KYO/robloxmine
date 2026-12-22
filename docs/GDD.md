# Île Minière – Document de conception (GDD)

Statut : **concept approuvé par le Owner, chiffres à valider en jeu** · Date : 2026-12-22 · Auteur : game-designer

> **Mise à jour :** la boucle centrale est maintenant le Gouffre (`docs/GOUFFRE.md`). Ce document décrit la base : île, mine, améliorations.

## 1. Pitch
Sur ton île flottante, tu extrais des cristaux dans une grande mine partagée, tu les vends, et tu construis un îlot de foreuses qui rapporte des Pièces même quand tu es absent. Seul ou entre amis, on se visite et on se stimule.

## 2. Public cible
- Âge : 9–16 ans (joueurs Roblox familiers des jeux « simulateur » et « tycoon »).
- Plateformes : PC, mobile, console. Contrôles simples : cliquer ou maintenir pour miner, marcher sur les boutons.
- Session : 10–30 minutes. Une session sans aucun achat ne doit pas dépasser 3 minutes.
- Joueurs : solo complet ; jusqu'à 6 par serveur (tout le monde partage la mine).

## 3. Boucle centrale (30 secondes)
1. **Miner** : cliquer ou maintenir un cristal dans la mine centrale → le cristal va dans le sac à dos (capacité limitée).
2. **Vendre** : sac plein → plot de vente → Pièces.
3. **Améliorer** : acheter une pioche, un sac ou un bâtiment → revenu plus élevé.
En parallèle (boucle passive) : les foreuses de ton îlot remplissent le collecteur ; tu marches dessus pour récupérer.

## 4. Progression

### 4.1 Monnaie et statistiques (leaderstats)
- **Pièces** : monnaie unique. Sources : vente de cristaux, foreuses, récompense quotidienne. Puits : achats (pioches, sacs, bâtiments) et Renaissance (coût consommé).
- **Renaissances** : compteur.
- Aucune autre monnaie en v1.

### 4.2 Les 5 cristaux (mine centrale)
Un cristal se casse en `ceil(PV / dégâts)` coups. Il réapparaît après `Réapparition` secondes. Le nombre de cristaux est partagé par tout le serveur : plus il y a de joueurs, plus la mine se vide.

| id | Nom | Pioche requise | PV | Valeur (Pièces) | Réapparition (s) | Nombre dans la mine | Coups (pioche requise) | Temps pour casser (s) | Offre max, mine entière (cristaux/s) |
|---|---|---|---|---|---|---|---|---|---|
| `quartz` | Quartz | 1 | 3 | 3 | 6 | 12 | 3 (dégâts 1) | 3,0 | 2,0 |
| `amethyste` | Améthyste | 2 | 10 | 8 | 10 | 12 | 5 (dégâts 2) | 4,5 | 1,2 |
| `saphir` | Saphir | 3 | 30 | 25 | 20 | 10 | 8 (dégâts 4) | 6,4 | 0,5 |
| `emeraude` | Émeraude | 4 | 80 | 90 | 40 | 8 | 10 (dégâts 8) | 7,0 | 0,2 |
| `stellaire` | Cristal stellaire | 6 | 200 | 250 | 60 | 6 | 7 (dégâts 32) | 3,5 | 0,1 |

Notes : la pioche 5 n'ouvre aucun cristal, elle accélère l'Émeraude (5 coups au lieu de 10). Le Cristal stellaire est le seul cristal de la pioche 6.

### 4.3 Pioches (6 paliers)
`Dégâts` = dégâts par coup. `Cadence` = secondes entre deux coups.

| Palier | Nom | Dégâts | Cadence (s) | Prix (Pièces) |
|---|---|---|---|---|
| 1 | Pioche en bois | 1 | 1,0 | 0 (départ) |
| 2 | Pioche en fer | 2 | 0,9 | 120 |
| 3 | Pioche en acier | 4 | 0,8 | 600 |
| 4 | Pioche en titane | 8 | 0,7 | 3 000 |
| 5 | Pioche en obsidienne | 16 | 0,6 | 15 000 |
| 6 | Pioche stellaire | 32 | 0,5 | 60 000 |

### 4.4 Sacs à dos (6 paliers)
Quand le sac est plein, on ne mine plus : il faut vendre.

| Palier | Nom | Capacité (cristaux) | Prix (Pièces) |
|---|---|---|---|
| 1 | Sac en toile | 10 | 0 (départ) |
| 2 | Sac en cuir | 25 | 150 |
| 3 | Sac de randonnée | 60 | 800 |
| 4 | Sac d'explorateur | 150 | 4 000 |
| 5 | Sac renforcé | 400 | 20 000 |
| 6 | Sac cosmique | 1 000 | 90 000 |

### 4.5 Vente
- Le plot de vente, au centre de la mine, vend **tout** le sac d'un coup.
- Gain = somme(valeur × quantité) × multiplicateur (4.7).

### 4.6 Bâtiments de l'îlot (14, à acheter dans l'ordre)
Chaque joueur reçoit un îlot flottant à la connexion (6 emplacements autour de la mine). Les boutons d'achat se débloquent **dans l'ordre**. `Revenu` = Pièces par seconde avant multiplicateur ; `0` = décor. Le collecteur est gratuit et présent dès le départ ; il stocke au maximum 10 minutes de production (pas d'accumulation sans fin).

| # | id | Nom | Prix (Pièces) | Revenu (/s) | Aspect (pièces de base uniquement) |
|---|---|---|---|---|---|
| 1 | `foreuse_manivelle` | Foreuse à manivelle | 20 | 0,5 | Pilier de bois vertical + cylindre gris au sommet |
| 2 | `chemin_planches` | Chemin de planches | 60 | 0 | Cinq planches beiges plates alignées |
| 3 | `foreuse_vapeur` | Foreuse à vapeur | 150 | 1,5 | Deux blocs gris empilés + cylindre noir |
| 4 | `cabane_mineur` | Cabane du mineur | 300 | 0 | Cube brun + toit en coin (wedge) |
| 5 | `foreuse_electrique` | Foreuse électrique | 600 | 2,5 | Tour fine grise + sphère jaune au sommet |
| 6 | `lampadaire` | Lampadaire | 900 | 0 | Pilier fin noir + sphère jaune |
| 7 | `wagonnet` | Wagonnet | 1 800 | 5 | Boîte marron posée sur deux cylindres (roues) |
| 8 | `cloture_bois` | Clôture de bois | 2 500 | 0 | Rangée de petits piliers + deux barres horizontales |
| 9 | `foreuse_hydraulique` | Foreuse hydraulique | 5 000 | 9 | Bloc bleu + deux bras cylindriques |
| 10 | `fontaine` | Fontaine | 7 000 | 0 | Cylindre large + disque au-dessus |
| 11 | `tour_forage` | Tour de forage | 14 000 | 18 | Pilier haut gris + plateforme + aiguille fine |
| 12 | `pont_suspendu` | Pont suspendu | 25 000 | 0 | Deux piliers + plaque plate + câbles fins |
| 13 | `usine_cristal` | Usine de cristal | 50 000 | 35 | Trois blocs violets + cheminée cylindrique |
| 14 | `phare_mine` | Phare de la mine | 80 000 | 0 | Cylindre blanc + cône rouge au sommet |

Revenu passif maximal (14 bâtiments, avant multiplicateur) : **71,5 Pièces/s**.

### 4.7 Multiplicateur
`Multiplicateur = 1 + 0,5 × Renaissances + Bonus social`
- `Bonus social` = +10 % par autre joueur du serveur qui est ton ami Roblox, **plafonné à +30 %**.
- S'applique à toutes les Pièces gagnées (vente, bâtiments). Ne s'applique pas à la récompense quotidienne.

### 4.8 Renaissance
- Coût : `Coût = 50 000 × 2^R`, où `R` = Renaissances déjà faites.

| Renaissances faites (R) | Coût (Pièces) | Multiplicateur de base après |
|---|---|---|
| 0 → 1 | 50 000 | 1,5 |
| 1 → 2 | 100 000 | 2,0 |
| 2 → 3 | 200 000 | 2,5 |
| 3 → 4 | 400 000 | 3,0 |

- Le coût est **consommé** : le solde doit être ≥ coût, puis tout est remis à zéro avec le reste.
- Remis à zéro : Pièces, pioche (palier 1), sac (palier 1), bâtiments de l'îlot.
- Conservé : Renaissances, multiplicateur, série de récompenses quotidiennes.

### 4.9 Récompense quotidienne (série de 7 jours)
Une récompense par jour calendaire (UTC). Jour manqué → la série repart au jour 1. Après le jour 7, la série reste au jour 7 tant qu'elle n'est pas cassée.

| Jour | Pièces |
|---|---|
| 1 | 200 |
| 2 | 400 |
| 3 | 800 |
| 4 | 1 500 |
| 5 | 3 000 |
| 6 | 6 000 |
| 7 | 15 000 |

## 5. Rétention
- **Court terme** : le prochain achat est affiché au-dessus de son bouton ; le sac plein donne une raison de vendre.
- **Session** : récompense quotidienne et série de 7 jours.
- **Long terme** : Renaissances (chaque cycle va plus vite grâce au multiplicateur), 6 pioches, 6 sacs.
- **Social** : visiter la mine commune, voir les îlots des amis, +10 % par ami présent (max +30 %).
- Solo : aucune tâche sociale obligatoire ; toute la progression est jouable seul.

## 6. Monétisation
**Aucune en version 1.** Pas de Game Pass, pas de produit développeur, pas de cosmétique payant. Toute monétisation future devra rester sans pay-to-win et être validée par le Owner.

## 7. Contenu
- **Carte** : une île-mine centrale (plot de vente, zone des 5 cristaux avec leurs nœuds de spawn) + 6 îles flottantes identiques (un emplacement par joueur, attribué automatiquement à la connexion).
- **Objets** : 5 cristaux, 6 pioches, 6 sacs, 14 bâtiments (section 4).
- **Ennemis / PNJ** : aucun en v1.

## 8. Notes techniques
- **Serveur autoritaire** : le serveur valide chaque coup (cadence, dégâts, distance), la vente, les achats, le collecteur, la Renaissance et la récompense quotidienne.
- **Configuration** : toutes les valeurs de ce document vont dans un module unique (`ReplicatedStorage/Config/Economy`) avec les tables `Crystals`, `Pickaxes`, `Backpacks`, `Buildings`, `Rebirth`, `Daily`, `Social`.
- **DataStore** : clé `IleMiniere_v1_<UserId>` ; champs : `Pieces`, `Renaissances`, `Pioche`, `Sac`, `Batiments` (liste d'ids), `Serie`, `DernierJour`.
- **RemoteEvents** (client → serveur) : `MineHit(cristalId)`, `Vendre()`, `AcheterPioche()`, `AcheterSac()`, `AcheterBatiment()`, `CollecterPlot()`, `Renaissance()`, `RecupererQuotidien()`.
- **Amis** : `Player:IsFriendsWith(userId)` côté serveur, recalculé à l'arrivée d'un joueur puis toutes les 60 secondes.
- **Cristaux** : un nœud par cristal, réapparition après `Réapparition` secondes, entièrement géré côté serveur.

## 9. Équilibrage : simulation arithmétique

### 9.1 Hypothèses
- Joueur solo, mine non partagée. Les autres joueurs réduisent l'offre et ralentissent la progression.
- Le joueur mine le cristal qui rapporte le plus par seconde de frappe, dans la limite de l'offre.
- Aller vendre et revenir = 15 secondes.
- Achats gloutons : le joueur prend l'achat qu'il rembourse le plus vite et économise s'il ne peut pas le payer.
- Décor (revenu 0) : acheté quand le solde atteint 3× son prix.
- Multiplicateur = 1 (première vie, sans amis).
- Calcul fait par un script de contrôle hors projet (non livré).

### 9.2 Résultats (solo, première vie)

| Moment | Achat ou repère | Revenu estimé |
|---|---|---|
| 0:46 | **Premier achat** : Foreuse à manivelle (20) | ≈ 0,4 Pièces/s (minage seul) |
| 2:53 | Pioche en fer (120) | |
| 4:31 – 4:48 | Chemin de planches (60), Foreuse à vapeur (150) | |
| 7:48 – 8:17 | Pioche en acier (600), Sac en cuir (150) | |
| 11:00 | Foreuse électrique (600) | ≈ 5,6 Pièces/s |
| 16:34 – 16:35 | Lampadaire (900), Wagonnet (1 800) | |
| 20:24 – 21:02 | Pioche en titane (3 000), Sac de randonnée (800) | |
| 26:44 – 26:45 | Clôture de bois (2 500), Foreuse hydraulique (5 000) | |
| 30:00 | | ≈ 31 Pièces/s (12 actif + 18,5 passif) |
| 34:50 | Pioche en obsidienne (15 000) | |
| 36:26 | Sac d'explorateur (4 000) | |
| 44:28 – 44:29 | Fontaine (7 000), Tour de forage (14 000) | ≈ 61 Pièces/s à 45 min (25 actif + 36,5 passif) |
| ≈ 58:00 | **Solde ≥ 50 000 : première Renaissance possible** | ≈ 61 Pièces/s |
| 60:44 | Pioche stellaire (60 000), après économie | |
| 64:31 | Sac renforcé (20 000) | |
| 78:10 – 78:11 | Pont suspendu (25 000), Usine de cristal (50 000) | |
| 90:02 | Sac cosmique (90 000) : pioches et sacs complets | |

Phare de la mine (80 000) : au-delà de l'horizon de simulation (2 h) ; c'est un puits de surplus.

### 9.3 Vérifications
- **Premier achat sous 60 s** : oui (≈ 46 s, 20 Pièces).
- **Achat toutes les 1 à 3 min au début** : oui sur les 11 premières minutes (8 achats). Ensuite la cadence tombe à environ une tous les 4 à 6 minutes jusqu'à 45 min. C'est voulu, les achats deviennent plus chers. Le Owner doit savoir que « 1 à 3 min » ne tient que pour le début.
- **Première Renaissance vers 45 à 75 min** : oui (≈ 58 min pour le joueur glouton).
- **Pas de casse de l'économie** : offre mine entière ≈ 2,0 + 1,2 + 0,5 + 0,2 + 0,1 cristal/s, soit au maximum ≈ 4 + 10 + 12,5 + 18 + 25 Pièces/s. Le minage ne dépasse donc pas le passif tardif.
- **Passif dominant après ~30 min** (≈ 36 Pièces/s de passif contre ≈ 25 de minage à 45 min) : voulu. Le minage porte le début, le tycoon porte la suite.

### 9.4 À surveiller en test
- Minage solo trop lent au début : passer le Quartz de 2 à 3 Pièces.
- 6 joueurs vident la mine : augmenter `Nombre` ou réduire `Réapparition` (les chiffres solo ne tiennent plus à 6).
- Renaissance trop lointaine : baisser la base de 50 000 à 30 000 (le coût suit la même formule).

## 10. Feuille de route
| Jalon | Tranche | Statut |
|---|---|---|
| M0 | Design v1 (GDD et tableaux de config) | Terminé (concept approuvé, chiffres à valider en jeu) |
| M1 | Minage, vente, sac, leaderstats | Non commencé |
| M2 | Îlots, 14 bâtiments dans l'ordre, collecteur | Non commencé |
| M3 | Pioches, sacs, achats, équilibrage en test | Non commencé |
| M4 | Renaissance, bonus social, récompense quotidienne | Non commencé |
| M5 | Test à 6 joueurs, sauvegarde, polish visuel | Non commencé |

Détail des tranches : `docs/TASK_BOARD.md`.
