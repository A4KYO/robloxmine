--!strict

-- État envoyé par le serveur au client. Affichage uniquement : le serveur ne relit jamais ces valeurs.
export type PlayerState = {
	coins: number,
	rebirths: number,
	pickaxe: number, -- palier 1..6
	backpack: number, -- palier 1..6
	bag: { [string]: number }, -- id de cristal -> quantité
	bagCount: number,
	bagCapacity: number,
	buildings: number, -- nombre de bâtiments achetés (0..14, dans l'ordre)
	incomePerSecond: number, -- multiplicateur compris
	collector: number, -- pièces en attente dans le collecteur
	multiplier: number,
	friends: number,
	rebirthCost: number,
	dailyStreak: number, -- jour (1..7) de la prochaine récompense
	dailyAvailable: boolean,
	depthRecord: number, -- étage le plus profond d'où le joueur est remonté
	relics: { string }, -- ids de Config.Abyss.Relics
	saveEnabled: boolean, -- false si la sauvegarde est indisponible (jeu non publié, panne)
}

-- Expédition en cours, envoyée à chaque joueur concerné (nil = pas d'expédition).
export type AbyssState = {
	runId: string,
	floor: number,
	room: string, -- id de Config.Abyss.Rooms, ou "boss"
	phase: "play" | "choice",
	endsAt: number, -- heure serveur (Workspace:GetServerTimeNow), 0 = pas de limite
	center: Vector3,
	biome: number,
	party: number,
	remaining: number, -- monstres (combat, boss) ou coffres restants
	pot: number, -- butin transporté, multiplicateurs non compris
	nextValue: number, -- valeur de l'étage suivant
	perks: { [string]: number },
	offers: { string }, -- vide si l'amélioration est déjà choisie
	relics: { string }, -- reliques trouvées, pas encore rapportées
	choice: string, -- "", "Descend" ou "Leave"
}

export type NoticeKind = "success" | "info" | "error"
export type ActionName = "BuyPickaxe" | "BuyBackpack" | "Rebirth" | "ClaimDaily" | "GoAbyss"

return {}
