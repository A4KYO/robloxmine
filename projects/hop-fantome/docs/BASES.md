# Bases des joueurs (demande de mael, 23 décembre 2026)

## Règles
- Chaque joueur reçoit une base à son arrivée (8 emplacements, autour de l'autel). Au-delà de 8 joueurs : il attend qu'une base se libère, sans erreur.
- Les meilleurs animaux déjà possédés (album, `Base.residents`) s'y installent tout seuls, un par socle, un exemplaire de chaque espèce et variante. La base est mise à jour à la fin de chaque série.
- Ils produisent des âmes dans une réserve de 30 minutes maximum, aussi hors ligne. On la vide en marchant sur la dalle dorée de sa base.
- 4 socles au départ, 12 au maximum. Le suivant s'achète sur place (ProximityPrompt, touche F, la touche E sert déjà à tirer).
- Tuile « Ma base » à gauche : aller à sa base, puis revenir à l'autel. Interdit pendant une série.
- Tout le monde voit et visite les bases ; seul le propriétaire collecte et achète. Pas de vol.

## Contrat (chiffres et repères : `Config/Base.luau`)
Sauvegarde : `slots`, `basePot` (nombre, fraction permise), `baseAt` (os.time de la dernière mise à jour de la réserve). Anciennes sauvegardes : 4 socles, réserve 0, `baseAt` = maintenant.

Attributs du Player, écrits par le serveur seul :
- `BaseIndex` : 1 à 8, absent sans base.
- `BaseSlots` : nombre de socles.
- `BaseAnimals` : « dragon:normal,renard:dore », dans l'ordre des socles.
- `BasePot` : âmes entières à collecter (rafraîchi chaque seconde, seulement s'il change).
- `BaseRate` : âmes par minute.

Remotes ajoutés à `Shared/Net` :
- `BuySlot` (RemoteFunction, client -> serveur) : () -> (ok, message). Le prix et la proximité (joueur dans sa base, hors série) sont vérifiés par le serveur.
- `GoBase` (RemoteEvent, client -> serveur) : (toBase: boolean). Refusé pendant une série ou un tir ; une fois par seconde au plus.
- `BaseCollected` (RemoteEvent, serveur -> client) : (amount: number).

Monde : `workspace.Bases`, hors de `Carte` pour que les tirs passent à travers. Un dossier `Base_<index>` par emplacement, avec les pièces nommées `Socle_<slot>`, `Collecte`, et un sous-dossier `Fronton` (poutre et `Pancarte`) que le client efface quand le joueur est dans la base, sinon il bouche la caméra. Construit par le serveur ; les animaux exposés, textes, prompts et cadenas sont faits par le client.
