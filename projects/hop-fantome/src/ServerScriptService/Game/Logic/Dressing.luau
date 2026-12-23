--!strict
-- Placement pur des petits décors et des nuages (graine fixée par l'appelant). Purement visuel.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Zones = require(ReplicatedStorage.Config.Zones)
local Layout = require(script.Parent.Layout)
local Wander = require(script.Parent.Wander)

local Dressing = {}

Dressing.PER_ZONE = 14
Dressing.MIN_X = 12 -- rien à moins de cette distance de l'axe central, emprise comprise
Dressing.CLOUDS = 10

export type Item = { model: string, zone: string, x: number, z: number, radius: number, yaw: number, scale: number }
export type Cloud = { x: number, y: number, z: number, yaw: number, scale: number }

-- emprise au sol et nombre maximal par zone
local KINDS: { [string]: { radius: number, max: number } } = {
	fleurs = { radius = 1.6, max = 14 },
	herbe = { radius = 1.5, max = 14 },
	champignons = { radius = 2.3, max = 8 },
	buisson = { radius = 2.8, max = 6 },
	neige_tas = { radius = 3.6, max = 12 },
	igloo = { radius = 6, max = 2 },
	squelette_cotes = { radius = 6.3, max = 2 },
	cactus = { radius = 3, max = 7 },
	lave_flaque = { radius = 5.7, max = 6 },
	rocher_fume = { radius = 3.3, max = 8 },
}

local BY_ZONE: { [string]: { string } } = {
	prairie = { "fleurs", "fleurs", "herbe", "herbe", "buisson" },
	foret = { "champignons", "buisson", "herbe", "herbe" },
	jungle = { "buisson", "buisson", "herbe", "champignons", "fleurs" },
	banquise = { "neige_tas", "neige_tas", "igloo" },
	savane = { "herbe", "cactus", "herbe", "squelette_cotes" },
	volcan = { "lave_flaque", "rocher_fume", "rocher_fume", "squelette_cotes" },
}

local function overlaps(x: number, z: number, radius: number, ox: number, oz: number, other: number): boolean
	return (x - ox) ^ 2 + (z - oz) ^ 2 < (radius + other + 1) ^ 2
end

function Dressing.place(rng: Wander.Rng, obstacles: { Layout.Spot }): { Item }
	local items: { Item } = {}
	for _, zone in Zones.List do
		local palette = BY_ZONE[zone.id]
		if not palette then
			continue
		end
		local placed = 0
		local counts: { [string]: number } = {}
		for _ = 1, 400 do
			if placed >= Dressing.PER_ZONE then
				break
			end
			local model = palette[1 + math.floor(rng() * #palette) % #palette]
			local kind = KINDS[model]
			local scale = 0.8 + rng() * 0.4
			local radius = kind.radius * scale
			local side = if rng() < 0.5 then -1 else 1
			local inner, outer = Dressing.MIN_X + radius, Zones.HALF_WIDTH - 3 - radius
			local x = side * (inner + rng() * (outer - inner))
			-- marge en début de zone : les poteaux de l'arche
			local z0, z1 = zone.z0 + 6 + radius, zone.z1 - 3 - radius
			local z = z0 + rng() * (z1 - z0)
			local free = (counts[model] or 0) < kind.max
			for _, spot in obstacles do
				if free and overlaps(x, z, radius, spot.x, spot.z, spot.radius) then
					free = false
				end
			end
			for _, item in items do
				if free and overlaps(x, z, radius, item.x, item.z, item.radius) then
					free = false
				end
			end
			if free then
				placed += 1
				counts[model] = (counts[model] or 0) + 1
				table.insert(items, { model = model, zone = zone.id, x = x, z = z, radius = radius, yaw = rng() * math.pi * 2, scale = scale })
			end
		end
	end
	return items
end

function Dressing.clouds(rng: Wander.Rng, z0: number, z1: number): { Cloud }
	local clouds: { Cloud } = {}
	local step = (z1 - z0) / Dressing.CLOUDS
	for i = 1, Dressing.CLOUDS do
		local side = if i % 2 == 0 then 1 else -1
		table.insert(clouds, {
			x = side * (20 + rng() * 110),
			y = 95 + rng() * 45,
			z = z0 + (i - 1 + rng()) * step,
			yaw = (rng() - 0.5) * 0.8,
			scale = 0.8 + rng() * 0.8,
		})
	end
	return clouds
end

return Dressing
