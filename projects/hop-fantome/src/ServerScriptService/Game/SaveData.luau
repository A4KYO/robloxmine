--!strict
-- Forme des données sauvegardées et nettoyage (module pur, accepte n'importe quoi).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local Types = require(ReplicatedStorage.Shared.Types)

local SaveData = {}

export type Profile = {
	souls: number,
	bestChain: number,
	runs: number,
	crowns: number,
	upgrades: { [Types.UpgradeId]: number },
	album: { [string]: number },
}

local MAX_NUMBER = 1e12

local function count(value: unknown, maximum: number): number
	if type(value) ~= "number" or value ~= value then
		return 0
	end
	return math.floor(math.clamp(value, 0, maximum))
end

local function tableOf(value: unknown): { [unknown]: unknown }
	return if type(value) == "table" then value :: { [unknown]: unknown } else {}
end

function SaveData.sanitize(raw: unknown): Profile
	local source = tableOf(raw)
	local storedUpgrades = tableOf(source.upgrades)
	local upgrades: { [Types.UpgradeId]: number } = {}
	for _, upgrade in Balance.Upgrades do
		upgrades[upgrade.id] = count(storedUpgrades[upgrade.id], upgrade.max)
	end
	local album: { [string]: number } = {}
	for key, value in tableOf(source.album) do
		if type(key) == "string" then
			local species, variant = string.match(key, "^(%a+):(%a+)$")
			if species and variant and Animals.ById[species] and Balance.VariantById[variant] then
				local n = count(value, MAX_NUMBER)
				if n > 0 then
					album[key] = n
				end
			end
		end
	end
	return {
		souls = count(source.souls, MAX_NUMBER),
		bestChain = count(source.bestChain, MAX_NUMBER),
		runs = count(source.runs, MAX_NUMBER),
		crowns = count(source.crowns, MAX_NUMBER),
		upgrades = upgrades,
		album = album,
	}
end

-- Copie prête à écrire.
function SaveData.serialize(profile: Profile): { [string]: any }
	return {
		v = 1,
		souls = profile.souls,
		bestChain = profile.bestChain,
		runs = profile.runs,
		crowns = profile.crowns,
		upgrades = table.clone(profile.upgrades),
		album = table.clone(profile.album),
	}
end

return SaveData
