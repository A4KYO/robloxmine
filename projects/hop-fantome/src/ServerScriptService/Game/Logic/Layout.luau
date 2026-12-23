--!strict
-- Placement pur des obstacles du décor (graine fixée par l'appelant).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Zones = require(ReplicatedStorage.Config.Zones)
local Wander = require(script.Parent.Wander)

local Layout = {}

Layout.PER_ZONE = 12
Layout.LANE = 14 -- couloir central dégagé

export type Spot = { zone: string, x: number, z: number, radius: number, size: number }

function Layout.obstacles(rng: Wander.Rng): { Spot }
	local spots: { Spot } = {}
	for _, zone in Zones.List do
		local placed = 0
		for _ = 1, 200 do
			if placed >= Layout.PER_ZONE then
				break
			end
			local radius = 1.5 + rng() * 2
			local side = if rng() < 0.5 then -1 else 1
			local inner = Layout.LANE + radius
			local x = side * (inner + rng() * (Zones.HALF_WIDTH - 10 - inner))
			local z = zone.z0 + 14 + rng() * (zone.z1 - zone.z0 - 28)
			local free = true
			for _, other in spots do
				if (other.x - x) ^ 2 + (other.z - z) ^ 2 < (other.radius + radius + 9) ^ 2 then
					free = false
					break
				end
			end
			if free then
				placed += 1
				table.insert(spots, { zone = zone.id, x = x, z = z, radius = radius, size = 0.8 + rng() * 0.6 })
			end
		end
	end
	return spots
end

return Layout
