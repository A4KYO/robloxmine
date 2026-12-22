--!strict
-- Profil en mémoire <-> format enregistré. Toute valeur lue est validée.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Economy = require(ReplicatedStorage.Config.Economy)
local Abyss = require(ReplicatedStorage.Config.Abyss)

export type Profile = {
	coins: number,
	rebirths: number,
	pickaxe: number,
	backpack: number,
	bag: { [string]: number },
	buildings: number,
	collector: number,
	streak: number, -- dernier jour de série réclamé (0..7)
	lastDay: number, -- jour UTC de la dernière réclamation
	record: number, -- étage le plus profond d'où il est remonté
	relics: { string },
}

local MAX_COINS = 1e15
local MAX_REBIRTHS = 100

local SaveData = {}

local function number(value: unknown, default: number, min: number, max: number): number
	if type(value) ~= "number" or value ~= value then
		return default
	end
	return math.clamp(value, min, max)
end

local function integer(value: unknown, default: number, min: number, max: number): number
	return math.floor(number(value, default, min, max))
end

function SaveData.default(): Profile
	return {
		coins = 0,
		rebirths = 0,
		pickaxe = 1,
		backpack = 1,
		bag = {},
		buildings = 0,
		collector = 0,
		streak = 0,
		lastDay = 0,
		record = 0,
		relics = {},
	}
end

function SaveData.sanitize(raw: unknown): Profile
	local profile = SaveData.default()
	if type(raw) ~= "table" then
		return profile
	end
	local data = raw :: { [string]: unknown }
	profile.coins = number(data.Pieces, 0, 0, MAX_COINS)
	profile.rebirths = integer(data.Renaissances, 0, 0, MAX_REBIRTHS)
	profile.pickaxe = integer(data.Pioche, 1, 1, #Economy.Pickaxes)
	profile.backpack = integer(data.Sac, 1, 1, #Economy.Backpacks)
	profile.collector = number(data.Collecteur, 0, 0, MAX_COINS)
	profile.streak = integer(data.Serie, 0, 0, #Economy.Daily)
	profile.lastDay = integer(data.DernierJour, 0, 0, 1e7)

	profile.record = integer(data.Record, 0, 0, 10000)
	if type(data.Reliques) == "table" then
		local owned: { [unknown]: boolean } = {}
		for _, id in data.Reliques :: { [unknown]: unknown } do
			owned[id] = true
		end
		for _, relic in Abyss.Relics do
			if owned[relic.id] then
				table.insert(profile.relics, relic.id)
			end
		end
	end

	-- Les bâtiments s'achètent dans l'ordre : on garde le plus long début de liste valide.
	if type(data.Batiments) == "table" then
		local owned: { [unknown]: boolean } = {}
		for _, id in data.Batiments :: { [unknown]: unknown } do
			owned[id] = true
		end
		for index, building in Economy.Buildings do
			if not owned[building.id] then
				break
			end
			profile.buildings = index
		end
	end

	if type(data.Contenu) == "table" then
		local bag = data.Contenu :: { [string]: unknown }
		local room = Economy.Backpacks[profile.backpack].capacity
		for _, crystal in Economy.Crystals do
			local count = math.min(integer(bag[crystal.id], 0, 0, 1e6), room)
			if count > 0 then
				profile.bag[crystal.id] = count
				room -= count
			end
		end
	end
	return profile
end

function SaveData.serialize(profile: Profile): { [string]: any }
	local ids = {}
	for index = 1, profile.buildings do
		table.insert(ids, Economy.Buildings[index].id)
	end
	return {
		Pieces = profile.coins,
		Renaissances = profile.rebirths,
		Pioche = profile.pickaxe,
		Sac = profile.backpack,
		Batiments = ids,
		Serie = profile.streak,
		DernierJour = profile.lastDay,
		Contenu = table.clone(profile.bag),
		Collecteur = profile.collector,
		Record = profile.record,
		Reliques = table.clone(profile.relics),
	}
end

return SaveData
