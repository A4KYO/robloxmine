--!strict
-- Types partagés entre le serveur et le client.

export type ShotKind = "simple" | "triple" | "guide" | "rebond" | "perce" | "large" | "onde" | "explosif"
export type VariantId = "normal" | "dore" | "geant" | "cristal"
export type UpgradeId = "portee" | "vitesse" | "duree" | "coeur" | "chance"

export type Species = {
	id: string,
	name: string,
	tier: number, -- 1 à 7 ; on peut posséder jusqu'à son rang + 1
	value: number, -- âmes gagnées
	height: number, -- hauteur du modèle, en studs
	radius: number, -- rayon de la sphère de touche
	altitude: number, -- hauteur de vol de l'animal sauvage (0 = au sol)
	wander: number, -- vitesse de l'animal sauvage
	walkSpeed: number, -- vitesse du joueur dans ce corps
	jumpPower: number,
	flaps: boolean, -- peut battre des ailes en l'air
	shot: ShotKind,
	range: number, -- multiplicateur de portée
	cooldown: number, -- secondes entre deux tirs
	power: string, -- phrase courte affichée au joueur
	color: Color3,
	accent: Color3,
}

-- Déplacement en ligne droite entre deux points (heure = workspace:GetServerTimeNow()).
export type Leg = { from: Vector3, to: Vector3, t0: number, t1: number }

export type AnimalState = {
	id: number,
	species: string,
	variant: VariantId,
	leg: Leg,
	frozenUntil: number, -- figé jusqu'à cette heure (0 = libre)
}

export type HerdUpdate = { upsert: { AnimalState }, remove: { number } }

export type ShotInfo = {
	userId: number,
	origin: Vector3,
	directions: { Vector3 }, -- vecteurs unitaires (3 pour "triple")
	kind: ShotKind,
	speed: number,
	range: number,
	radius: number,
	firedAt: number,
}

export type ShotResult = {
	userId: number,
	result: "touche" | "rate" | "echange" | "tropfort" | "devore",
	position: Vector3,
	animalId: number?,
	species: string?,
	variant: VariantId?,
	gain: number?, -- âmes ajoutées à la cagnotte
	chain: number?,
	count: number?, -- "devore" : animaux dévorés
	partnerId: number?, -- échange : UserId de l'autre joueur
}

export type PlayerState = {
	souls: number,
	bestChain: number,
	crowns: number, -- règnes de dragon terminés
	runs: number,
	upgrades: { [UpgradeId]: number },
	album: { [string]: number }, -- clé "espece:variante" -> nombre de possessions
	albumBonus: number, -- multiplicateur d'âmes (1.00 et plus)
	saved: boolean, -- faux si la sauvegarde n'est pas disponible
}

export type RunSummary = {
	chain: number,
	record: boolean,
	souls: number,
	species: { { species: string, variant: VariantId } }, -- dans l'ordre
	newEntries: number,
	reason: "rate" | "temps" | "chute" | "sacre",
}

return nil
