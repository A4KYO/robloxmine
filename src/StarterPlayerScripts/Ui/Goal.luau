--!strict
-- Choix de l'objectif affiché au joueur, à partir de l'état seul. Module pur.

local Format = require("./Format")

export type State = {
	coins: number,
	rebirths: number,
	pickaxe: number,
	backpack: number,
	bag: { [string]: number },
	bagCount: number,
	bagCapacity: number,
	buildings: number,
	collector: number,
	multiplier: number,
	rebirthCost: number,
	depthRecord: number?, -- étage le plus profond réussi au Gouffre
}

export type Item = { name: string, price: number }

export type Catalog = {
	buildings: { Item },
	pickaxes: { Item },
	backpacks: { Item },
	crystalValues: { [string]: number },
}

export type Kind = "full" | "mine" | "sell" | "collect" | "build" | "shop" | "rebirth" | "abyss"
export type Goal = { kind: Kind, text: string }

local Goal = {}

local function make(kind: Kind, text: string): Goal
	return { kind = kind, text = text }
end

local function bagValue(state: State, catalog: Catalog): number
	local total = 0
	for id, quantity in state.bag do
		total += (catalog.crystalValues[id] or 0) * quantity
	end
	return math.floor(total * state.multiplier)
end

-- Le moins cher parmi le prochain bâtiment, la prochaine pioche et le prochain sac.
local function nextPurchase(state: State, catalog: Catalog): (Item?, boolean)
	local best = catalog.buildings[state.buildings + 1]
	local isBuilding = best ~= nil
	for _, candidate in { catalog.pickaxes[state.pickaxe + 1], catalog.backpacks[state.backpack + 1] } do
		if best == nil or candidate.price < best.price then
			best = candidate
			isBuilding = false
		end
	end
	return best, isBuilding
end

function Goal.select(state: State, catalog: Catalog): Goal
	if state.bagCount >= state.bagCapacity then
		return make("full", "Sac plein : va vendre au point de vente !")
	end

	local record = state.depthRecord
	if record == 0 then
		return make("abyss", "Entre dans le Gouffre : bouton Gouffre !")
	end

	local sellable = bagValue(state, catalog)

	-- Guide de départ : miner, vendre, acheter le premier bâtiment.
	local first = catalog.buildings[1]
	if state.rebirths == 0 and state.buildings == 0 and first ~= nil then
		if state.coins >= first.price then
			return make("build", `Achète « {first.name} » sur ton île !`)
		elseif state.coins + sellable >= first.price then
			return make("sell", "Vends tes cristaux au point de vente.")
		elseif state.bagCount == 0 and state.coins == 0 then
			return make("mine", "Mine un cristal dans la mine centrale.")
		end
		return make("mine", `Continue à miner ({Format.compact(state.coins + sellable)}/{Format.compact(first.price)} pièces).`)
	end

	if state.coins >= state.rebirthCost then
		return make("rebirth", "Tu peux faire une Renaissance !")
	end

	-- Après le Gouffre, la pioche est aussi l'arme : on la propose d'abord.
	local pickaxe = catalog.pickaxes[state.pickaxe + 1]
	if record and pickaxe and state.coins >= pickaxe.price then
		return make("shop", `Améliore ta pioche : « {pickaxe.name} » !`)
	end

	local item, isBuilding = nextPurchase(state, catalog)
	local target: Item = { name = "Renaissance", price = state.rebirthCost }
	local kind: Kind = "rebirth"
	if item ~= nil and item.price <= state.rebirthCost then
		target = item
		kind = if isBuilding then "build" else "shop"
	end

	if state.coins >= target.price then
		local where = if isBuilding then "sur ton île" else "dans la Boutique"
		return make(kind, `Achète « {target.name} » {where} !`)
	elseif state.collector > 0 and state.coins + state.collector >= target.price then
		return make("collect", `Récupère tes pièces au collecteur : {target.name} !`)
	elseif sellable > 0 and state.coins + sellable >= target.price then
		return make("sell", `Vends tes cristaux : {target.name} !`)
	end
	if record then
		return make("abyss", `Record à battre : étage {record}. Retourne au Gouffre !`)
	end
	return make(kind, `Objectif : {target.name} ({Format.compact(state.coins)}/{Format.compact(target.price)})`)
end

return Goal
