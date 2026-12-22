# Task Board

| ID | Task | Agent | Status | Notes |
|---|---|---|---|---|
| T-001 | Design v1 : GDD + tableaux d'équilibrage (`docs/GDD.md`) | game-designer | Done | Concept approuvé par le Owner, chiffres à valider en jeu |
| T-002 | Module de config `ReplicatedStorage/Config/Economy` (tables exactes du GDD §4 et §9) | tech-developer | QA | Source unique des chiffres, aucun nombre en dur ailleurs |
| T-003 | Données joueur : DataStore `IleMiniere_v1_<UserId>`, leaderstats Pièces et Renaissances | tech-developer | QA | Dépend de T-002 |
| T-004 | Mine : nœuds de cristaux (spawn, réapparition, verrou par pioche), `MineHit` validé côté serveur | tech-developer | QA | Dépend de T-003 ; sac plein bloque le minage |
| T-005 | Sac à dos et plot de vente (`Vendre`, multiplicateur appliqué) | tech-developer | QA | Dépend de T-004 |
| T-006 | Boutique pioches et sacs (6 paliers chacun, prix du GDD §4.3–4.4) | tech-developer | QA | Dépend de T-005 |
| T-007 | Îlots : attribution des 6 emplacements, 14 bâtiments achetés dans l'ordre, collecteur (cap 10 min) | tech-developer | QA | Dépend de T-003 ; aspect des bâtiments en pièces de base (GDD §4.6) |
| T-008 | Renaissance : coût `50 000 × 2^R`, reset, multiplicateur `1 + 0,5 R` | tech-developer | QA | Dépend de T-006 et T-007 |
| T-009 | Bonus social : `Player:IsFriendsWith`, +10 % par ami, plafond +30 %, recalcul à la connexion puis toutes les 60 s | tech-developer | QA | Dépend de T-008 |
| T-010 | Récompense quotidienne et série de 7 jours (GDD §4.9) | tech-developer | QA | Dépend de T-003 |
| T-011 | Test d'équilibrage : rejouer la simulation GDD §9 en partie réelle, solo puis 6 joueurs | à assigner (PM) | Todo | Dépend de T-008 ; vérifier premier achat < 60 s et Renaissance 45–75 min |

Status: `Todo` -> `In Progress` -> `QA` -> `Done` (or `Blocked`)

## Blocked / Needs Owner Approval
- (none)
