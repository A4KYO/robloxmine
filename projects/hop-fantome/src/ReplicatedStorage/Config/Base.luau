--!strict
-- Bases des joueurs : emplacements, socles, production d'âmes et prix. Règles : docs/BASES.md.

local Animals = require(script.Parent.Animals)
local Balance = require(script.Parent.Balance)
local Zones = require(script.Parent.Zones)

local Base = {
	COUNT = 8, -- 4 de chaque côté du manoir
	WIDTH = 18, -- le long du couloir (Z)
	DEPTH = 42, -- de l'entrée vers la colline (X)
	ENTRANCE = 52, -- |X| de l'entrée

	START_SLOTS = 4,
	MAX_SLOTS = 12,
	SLOT_COST = 100, -- prix du premier socle, puis doublé
	SLOT_GROWTH = 2,

	RATE = 0.4, -- âmes par minute = valeur x variante x RATE
	FILL_MINUTES = 30, -- la réserve contient 30 minutes de production, même hors ligne

	PAD_OFFSET = 5, -- dalle de collecte, depuis l'entrée
	PAD_RADIUS = 3.5,
	DISPLAY_HEIGHT = 4.5, -- taille maximale d'un animal exposé

	FLOOR_TOP = 0.7, -- hauteur du sol de la base (Y)
	PEDESTAL_TOP = 1.9, -- dessus de tous les socles (Y) : les animaux posent là
}

-- Emplacements les plus proches de l'autel d'abord.
local ROWS = { -30, -50, -10, -70 }

-- Repère au sol, au milieu de l'entrée ; LookVector va vers le fond de la base.
function Base.origin(index: number): CFrame
	local side = if index % 2 == 1 then -1 else 1
	local z = ROWS[math.ceil(index / 2)]
	local entrance = Vector3.new(side * Base.ENTRANCE, 0, z)
	return CFrame.lookAt(entrance, entrance + Vector3.new(side, 0, 0))
end

-- Repère au sol d'un socle, relatif à Base.origin ; l'animal (avant -Z) regarde l'allée centrale.
function Base.pedestal(slot: number): CFrame
	local side = if slot % 2 == 1 then -1 else 1
	local depth = 11 + 5.6 * (math.ceil(slot / 2) - 1)
	return CFrame.new(side * 5.7, 0, -depth) * CFrame.Angles(0, side * math.pi / 2, 0)
end

-- Âmes par minute d'un animal « espece:variante » (0 si la clé est inconnue).
function Base.income(key: string): number
	local speciesId, variantId = string.match(key, "^(%a+):(%a+)$")
	local species = if speciesId then Animals.ById[speciesId] else nil
	local variant = if variantId then Balance.VariantById[variantId] else nil
	return if species and variant then species.value * variant.multiplier * Base.RATE else 0
end

-- Prix du prochain socle quand on en a `slots`, ou nil au maximum.
function Base.slotCost(slots: number): number?
	if slots >= Base.MAX_SLOTS then
		return nil
	end
	return Base.SLOT_COST * Base.SLOT_GROWTH ^ math.max(0, slots - Base.START_SLOTS)
end

-- Les meilleurs animaux de l'album, du plus rentable au moins rentable (ordre stable).
function Base.residents(album: { [string]: number }, slots: number): { string }
	local keys: { string } = {}
	for key, count in album do
		if count > 0 and Base.income(key) > 0 then
			table.insert(keys, key)
		end
	end
	table.sort(keys, function(a: string, b: string)
		local x, y = Base.income(a), Base.income(b)
		return if x == y then a < b else x > y
	end)
	return table.move(keys, 1, math.min(slots, #keys), 1, {})
end

function Base.rate(residents: { string }): number
	local total = 0
	for _, key in residents do
		total += Base.income(key)
	end
	return math.round(total * 10) / 10
end

-- Réserve pleine, en âmes entières (même calcul au serveur et à l'écran).
function Base.capacity(rate: number): number
	return math.round(rate * Base.FILL_MINUTES)
end

assert(Zones.MANOR_DEPTH >= 80 and Zones.HALF_WIDTH >= Base.ENTRANCE + Base.DEPTH, "les bases sortent du terrain")

return Base
