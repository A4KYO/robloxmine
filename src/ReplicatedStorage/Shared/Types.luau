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
	saveEnabled: boolean, -- false si la sauvegarde est indisponible (jeu non publié, panne)
}

export type NoticeKind = "success" | "info" | "error"
export type ActionName = "BuyPickaxe" | "BuyBackpack" | "Rebirth" | "ClaimDaily"

return {}
