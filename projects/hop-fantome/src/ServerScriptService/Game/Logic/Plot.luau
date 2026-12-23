--!strict
-- Calculs purs des bases : réserve d'âmes, dalle de collecte, emplacement libre.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Base = require(ReplicatedStorage.Config.Base)

local Plot = {}

local PAD_MARGIN = 0.75 -- décalage réseau du personnage

-- Réserve après `seconds` de production. Une réserve déjà au-dessus du plafond n'est jamais réduite.
function Plot.accrue(pot: number, rate: number, seconds: number): number
	local cap = Base.capacity(rate)
	if pot >= cap then
		return pot
	end
	return math.min(cap, pot + rate * math.max(0, seconds) / 60)
end

function Plot.onPad(index: number, feet: Vector3): boolean
	local spot = Base.origin(index):PointToObjectSpace(feet)
	local flat = Vector3.new(spot.X, 0, spot.Z + Base.PAD_OFFSET).Magnitude
	return flat <= Base.PAD_RADIUS + PAD_MARGIN and spot.Y > -1 and spot.Y < 6
end

function Plot.inside(index: number, feet: Vector3): boolean
	local spot = Base.origin(index):PointToObjectSpace(feet)
	local depth = -spot.Z
	return math.abs(spot.X) <= Base.WIDTH / 2 + 1 and depth >= -3 and depth <= Base.DEPTH + 2 and spot.Y < 15
end

-- Plus petit numéro libre, ou nil si tout est pris.
function Plot.firstFree(owners: { [number]: any }): number?
	for index = 1, Base.COUNT do
		if owners[index] == nil then
			return index
		end
	end
	return nil
end

return Plot
