# Contrat technique (à lire avant de coder)

**Hop Fantôme !** Tu es un fantôme. Tu le tires sur un animal, tu deviens cet animal, et tu tires encore depuis son corps avec un tir différent. Souris -> dragon. Rater, ou rester trop longtemps dans un corps, termine la série.

Textes visibles et commentaires en français. `--!strict` partout. Modules courts à responsabilité unique. Pas d'asset externe ni d'identifiant inventé (sons compris : seulement `rbxasset://sounds/...` livrés avec Roblox). Tout est construit par code.

## Déjà écrit (ne pas modifier sans le signaler)
`src/ReplicatedStorage/Shared/{Types,Net,Motion}.luau`, `src/ReplicatedStorage/Config/{Animals,Zones,Balance}.luau`. Lire ces fichiers : signatures des remotes dans `Net`, formules dans `Balance`.

## Règles
- Joueur au manoir (humain, rang 0) : tirs illimités, aucun malus. La première touche commence la série.
- On possède un animal de rang <= rang actuel + 1. Sinon résultat `tropfort` : le fantôme rebondit, compté comme un tir raté.
- Tir raté en série : consomme un cœur (`coeur`), sinon fin (`rate`). Le triple tir n'est raté que si les 3 ratent ; première touche seulement. En humain, rien.
- Temps écoulé dans un corps : fin (`temps`), sans utiliser de cœur. Un fantôme en vol au moment où le temps expire est résolu d'abord. Mort ou chute : fin (`chute`).
- Gain = valeur x variante x chainMultiplier x (REPEAT_FACTOR si l'espèce est déjà dans la série) x albumBonus x (2 si tir fait depuis un dragon), arrondi, minimum 1. Mis en cagnotte et versé à la fin de la série, toujours en entier.
- Échange : toucher un autre joueur en série échange corps et positions ; les deux repartent avec un temps plein, le tireur gagne un maillon et SWAP_GAIN x maillon. Une seule fois par paire et par série du tireur ; ensuite le fantôme traverse ce joueur. Un joueur humain est traversé.
- "rebond" : un rebond sur le décor. "perce" : ignore le décor. "onde" : à l'arrivée d'une possession tirée depuis un éléphant, ou en entrant dans un éléphant, fige les animaux proches. "guide" : tourne vers la cible possédable la plus proche de l'axe.
- Fin de série : retour à l'autel après RESTART_DELAY, humain.
- Pleine lune : toutes les MOON_EVERY s, `workspace` attribut `PleineLune` (bool) et `PleineLuneChange` (heure serveur du prochain changement). À son début, au moins 3 animaux présents deviennent rares.

## Serveur -> client par attributs du Player
`Body` (id d'espèce ou ""), `Variant`, `Chain` (nombre), `BodyEndsAt` (heure serveur, 0 si humain), `BodyTime` (durée totale), `Hearts` (restants), `Pot` (cagnotte), `InRun` (bool).

## Corps du joueur
Le personnage Roblox reste le corps physique. Le serveur règle WalkSpeed, JumpPower (UseJumpPower = true) et téléporte. Chaque client cache le personnage des joueurs possédant un animal et y accroche un modèle local (attributs ci-dessus) : pas de modèle créé par le serveur.

## Animaux sauvages
Le serveur ne crée aucune instance : il garde des données (`AnimalState`) et envoie les changements par `Net.Herd`, regroupés toutes les 0,15 s au plus. Le client les dessine avec `Motion.position(leg, workspace:GetServerTimeNow())`. Le décor bâti par le serveur est dans `workspace.Carte`, à sol plat Y = 0.

## Tir
Le client affiche tout de suite son fantôme et envoie `Fire`. Le serveur valide (types, NaN, vecteur unitaire, recharge, écart d'origine, firedAt borné à MAX_REWIND, un tir en vol à la fois), simule depuis firedAt avec `Motion`, puis envoie `ShotEnd`.

## Répartition des fichiers
- Serveur : `src/ServerScriptService/Main.server.luau` et `Game/*.luau`
- Jeu client : `src/StarterPlayerScripts/Play.client.luau` et `Play/*.luau`
- Interface : `src/StarterPlayerScripts/Ui.client.luau` et `Ui/*.luau`
- Un seul lien client -> interface : `src/StarterPlayerScripts/Shared/Signals.luau` (BindableEvents : `AimTarget(species: string?, possessable: boolean)`, `Fired(cooldown: number)`, `FireButton(down: boolean)` émis par l'interface tactile).
