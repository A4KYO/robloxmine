# Le Gouffre – nouvelle boucle centrale

## Pourquoi
Le minage était une attente : rester cliqué, sans choix, sans danger, sans surprise. Le jeu devient une **expédition à risque** : on descend, on se bat, on choisit ses pouvoirs, et on décide quand remonter. L'île et la mine restent la base qui rend plus fort.

## Boucle (5 à 10 minutes)
1. Marcher sur le **portail du Gouffre**, dans la mine. Les joueurs présents à la fin du compte à rebours partent ensemble (solo possible).
2. **Étage** : combat, salle au trésor ou éboulement ; un **boss** tous les 5 étages. Le butin va dans le *pot*, pas dans les pièces.
3. **Choix** : 1 amélioration sur 3, puis **Remonter** (le pot est gagné) ou **Descendre** (étage suivant, plus riche et plus dur). Chaque joueur décide pour lui.
4. **Chute** : on ne garde que 25 % du pot et on perd les reliques trouvées.
5. Pièces → pioche (elle sert d'arme), sac, île. Reliques → bonus permanents.

Dans la mine commune, une **météorite** tombe toutes les 150 s : tout le monde la casse ensemble pour une prime.

Tous les chiffres : `src/ReplicatedStorage/Config/Abyss.luau`.

## Contrat technique
- **Le serveur décide de tout** : position des monstres, dégâts, pot, choix. Le client envoie seulement une direction de coup et ses choix.
- Salles : `Workspace.IleMiniere.Abyss.<runId>`, centre `(2000 + 400 × emplacement, 100, 0)`, sol plat à y = 100, murs et plafond fermés. Attribut joueur `InAbyss` (bool) sur `Player`.
- Monstres : `ReplicatedStorage.AbyssMonsters.<runId>.<id>` = `Configuration` avec attributs `Kind` (clé de Config.Monsters, ou `"coffre"`), `Pos` (Vector3 au sol), `Yaw` (radians, 0 = -Z), `Health`, `MaxHealth`, `Windup` (bool). Positions mises à jour 10 fois/s ; le client crée l'apparence et interpole. Retiré à la mort.
- **Toute attaque est un cercle annoncé** : `AbyssFx("Warn", { pos, radius, start, lands, from? })` (heures serveur ; `from` = projectile en cloche). À `lands`, qui est dans le cercle est touché.
- Autres `AbyssFx` : `"Hit" { id, pos, damage, crit }`, `"Die" { id, pos, kind, boss }`, `"Chain" { points }`, `"Boom" { pos, radius }`, `"Hurt" { amount, blocked }`, `"Floor" { floor, name, goal, boss }`, `"End" { result = "win" | "fall", coins, floor, record, relics }`, `"Relic" { id }`, `"Meteor" { pos, lands }`, `"MeteorEnd" { pos, coins }`.
- Portail : pièce `Workspace.IleMiniere.Portail`, attributs `Countdown` (0 = inactif, sinon secondes restantes) et `Waiting` (nombre de joueurs).
- Météorite : nœud normal du dossier `Crystals` (attributs `Tier` = 1, `Health`, `MaxHealth`, `Alive`, plus `Meteor` = true).
- Sauvegarde : champs ajoutés `Record` (entier) et `Reliques` (liste d'ids), absents = 0 et vide.
