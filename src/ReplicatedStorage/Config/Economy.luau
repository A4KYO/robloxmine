--!strict
-- Source unique des chiffres du jeu (voir docs/GDD.md).

export type Crystal = {
	id: string,
	name: string,
	tier: number,
	health: number,
	value: number,
	respawn: number,
	count: number,
	color: Color3,
}
export type Pickaxe = { name: string, damage: number, cooldown: number, price: number, color: Color3 }
export type Backpack = { name: string, capacity: number, price: number }
export type Building = { id: string, name: string, price: number, income: number }

local Economy = {}

Economy.Crystals = {
	{ id = "quartz", name = "Quartz", tier = 1, health = 3, value = 3, respawn = 6, count = 12, color = Color3.fromRGB(235, 240, 255) },
	{ id = "amethyste", name = "Améthyste", tier = 2, health = 10, value = 8, respawn = 10, count = 12, color = Color3.fromRGB(170, 90, 255) },
	{ id = "saphir", name = "Saphir", tier = 3, health = 30, value = 25, respawn = 20, count = 10, color = Color3.fromRGB(50, 120, 255) },
	{ id = "emeraude", name = "Émeraude", tier = 4, health = 80, value = 90, respawn = 40, count = 8, color = Color3.fromRGB(40, 220, 120) },
	{ id = "stellaire", name = "Cristal stellaire", tier = 6, health = 200, value = 250, respawn = 60, count = 6, color = Color3.fromRGB(255, 200, 60) },
} :: { Crystal }

Economy.Pickaxes = {
	{ name = "Pioche en bois", damage = 1, cooldown = 1.0, price = 0, color = Color3.fromRGB(150, 105, 65) },
	{ name = "Pioche en fer", damage = 2, cooldown = 0.9, price = 120, color = Color3.fromRGB(190, 195, 200) },
	{ name = "Pioche en acier", damage = 4, cooldown = 0.8, price = 600, color = Color3.fromRGB(110, 130, 155) },
	{ name = "Pioche en titane", damage = 8, cooldown = 0.7, price = 3000, color = Color3.fromRGB(90, 220, 230) },
	{ name = "Pioche en obsidienne", damage = 16, cooldown = 0.6, price = 15000, color = Color3.fromRGB(60, 35, 90) },
	{ name = "Pioche stellaire", damage = 32, cooldown = 0.5, price = 60000, color = Color3.fromRGB(255, 200, 60) },
} :: { Pickaxe }

Economy.Backpacks = {
	{ name = "Sac en toile", capacity = 10, price = 0 },
	{ name = "Sac en cuir", capacity = 25, price = 150 },
	{ name = "Sac de randonnée", capacity = 60, price = 800 },
	{ name = "Sac d'explorateur", capacity = 150, price = 4000 },
	{ name = "Sac renforcé", capacity = 400, price = 20000 },
	{ name = "Sac cosmique", capacity = 1000, price = 90000 },
} :: { Backpack }

Economy.Buildings = {
	{ id = "foreuse_manivelle", name = "Foreuse à manivelle", price = 20, income = 0.5 },
	{ id = "chemin_planches", name = "Chemin de planches", price = 60, income = 0 },
	{ id = "foreuse_vapeur", name = "Foreuse à vapeur", price = 150, income = 1.5 },
	{ id = "cabane_mineur", name = "Cabane du mineur", price = 300, income = 0 },
	{ id = "foreuse_electrique", name = "Foreuse électrique", price = 600, income = 2.5 },
	{ id = "lampadaire", name = "Lampadaire", price = 900, income = 0 },
	{ id = "wagonnet", name = "Wagonnet", price = 1800, income = 5 },
	{ id = "cloture_bois", name = "Clôture de bois", price = 2500, income = 0 },
	{ id = "foreuse_hydraulique", name = "Foreuse hydraulique", price = 5000, income = 9 },
	{ id = "fontaine", name = "Fontaine", price = 7000, income = 0 },
	{ id = "tour_forage", name = "Tour de forage", price = 14000, income = 18 },
	{ id = "pont_suspendu", name = "Pont suspendu", price = 25000, income = 0 },
	{ id = "usine_cristal", name = "Usine de cristal", price = 50000, income = 35 },
	{ id = "phare_mine", name = "Phare de la mine", price = 80000, income = 0 },
} :: { Building }

Economy.Rebirth = { baseCost = 50000, costGrowth = 2, bonusPerRebirth = 0.5 }
Economy.Social = { bonusPerFriend = 0.1, maxBonus = 0.3 }
Economy.Daily = { 200, 400, 800, 1500, 3000, 6000, 15000 }
Economy.CollectorMaxSeconds = 600
Economy.MaxPlayers = 6

function Economy.rebirthCost(rebirths: number): number
	return Economy.Rebirth.baseCost * Economy.Rebirth.costGrowth ^ rebirths
end

function Economy.multiplier(rebirths: number, friends: number): number
	return 1
		+ Economy.Rebirth.bonusPerRebirth * rebirths
		+ math.min(Economy.Social.bonusPerFriend * friends, Economy.Social.maxBonus)
end

return Economy
