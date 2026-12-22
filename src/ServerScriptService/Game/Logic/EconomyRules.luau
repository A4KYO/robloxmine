--!strict
-- Règles d'argent : modifient un profil, sans aucun service Roblox.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Economy = require(ReplicatedStorage.Config.Economy)

type Profile = {
	coins: number,
	rebirths: number,
	pickaxe: number,
	backpack: number,
	bag: { [string]: number },
	buildings: number,
	collector: number,
	relics: { string },
}

local Rules = {}

function Rules.format(amount: number): string
	local text = string.format("%.0f", math.floor(amount))
	local count = 0
	repeat
		text, count = string.gsub(text, "^(%d+)(%d%d%d)", "%1 %2")
	until count == 0
	return text
end

-- Relique lanterne : +10 % sur les ventes et le collecteur.
local function lantern(profile: Profile): number
	return if table.find(profile.relics, "lanterne") then 1.1 else 1
end

function Rules.bagCount(profile: Profile): number
	local total = 0
	for _, count in profile.bag do
		total += count
	end
	return total
end

function Rules.capacity(profile: Profile): number
	return Economy.Backpacks[profile.backpack].capacity
end

function Rules.income(profile: Profile, friends: number): number
	local total = 0
	for index = 1, profile.buildings do
		total += Economy.Buildings[index].income
	end
	return total * Economy.multiplier(profile.rebirths, friends)
end

-- Ne réduit jamais un montant déjà acquis (ex. un ami qui part).
function Rules.accumulate(profile: Profile, friends: number, seconds: number)
	local rate = Rules.income(profile, friends)
	local cap = rate * Economy.CollectorMaxSeconds
	profile.collector = math.max(profile.collector, math.min(profile.collector + rate * seconds, cap))
end

function Rules.sell(profile: Profile, friends: number): number
	local base = 0
	for _, crystal in Economy.Crystals do
		base += crystal.value * (profile.bag[crystal.id] or 0)
	end
	local gain = base * Economy.multiplier(profile.rebirths, friends) * lantern(profile)
	profile.coins += gain
	table.clear(profile.bag)
	return gain
end

function Rules.collect(profile: Profile): number
	local amount = math.floor(profile.collector)
	profile.collector -= amount
	local gain = math.floor(amount * lantern(profile) + 1e-6)
	profile.coins += gain
	return gain
end

local function missing(profile: Profile, price: number): string
	return "Il te manque " .. Rules.format(math.ceil(price - profile.coins)) .. " Pièces."
end

function Rules.buyBuilding(profile: Profile): (boolean, string)
	local building = Economy.Buildings[profile.buildings + 1]
	if not building then
		return false, "Tous les bâtiments sont déjà construits !"
	end
	if profile.coins < building.price then
		return false, missing(profile, building.price)
	end
	profile.coins -= building.price
	profile.buildings += 1
	return true, "Nouveau sur ton île : " .. building.name .. " !"
end

function Rules.buyPickaxe(profile: Profile): (boolean, string)
	local pickaxe = Economy.Pickaxes[profile.pickaxe + 1]
	if not pickaxe then
		return false, "Tu as déjà la meilleure pioche !"
	end
	if profile.coins < pickaxe.price then
		return false, missing(profile, pickaxe.price)
	end
	profile.coins -= pickaxe.price
	profile.pickaxe += 1
	return true, pickaxe.name .. " achetée !"
end

function Rules.buyBackpack(profile: Profile): (boolean, string)
	local backpack = Economy.Backpacks[profile.backpack + 1]
	if not backpack then
		return false, "Tu as déjà le meilleur sac !"
	end
	if profile.coins < backpack.price then
		return false, missing(profile, backpack.price)
	end
	profile.coins -= backpack.price
	profile.backpack += 1
	return true, backpack.name .. " acheté !"
end

function Rules.rebirth(profile: Profile): (boolean, string)
	local cost = Economy.rebirthCost(profile.rebirths)
	if profile.coins < cost then
		return false, missing(profile, cost)
	end
	profile.rebirths += 1
	profile.coins = 0
	profile.pickaxe = 1
	profile.backpack = 1
	profile.buildings = 0
	profile.collector = 0
	table.clear(profile.bag)
	return true, "Renaissance réussie ! Tes gains sont maintenant multipliés."
end

return Rules
