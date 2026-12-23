--!strict
-- Choix purs pour le troupeau : variantes, points d'apparition et trajets.
-- `rng` renvoie un nombre dans [0, 1).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Balance = require(ReplicatedStorage.Config.Balance)
local Zones = require(ReplicatedStorage.Config.Zones)
local Motion = require(ReplicatedStorage.Shared.Motion)
local Types = require(ReplicatedStorage.Shared.Types)

local Wander = {}

export type Rng = () -> number
export type Obstacle = { x: number, z: number, radius: number }

local MARGIN = 8
local MIN_LEG, MAX_LEG = 10, 45

function Wander.rollVariant(rng: Rng, luck: number): Types.VariantId
	local roll = rng()
	local acc = 0
	-- du plus rare au plus courant
	for index = #Balance.Variants, 1, -1 do
		local variant = Balance.Variants[index]
		if variant.chance > 0 then
			acc += variant.chance * luck
			if roll < acc then
				return variant.id
			end
		end
	end
	return "normal"
end

-- Variante rare garantie (début de pleine lune), pondérée par les chances de base.
function Wander.rollRare(rng: Rng): Types.VariantId
	local total = 0
	for _, variant in Balance.Variants do
		total += variant.chance
	end
	local roll = rng() * total
	for _, variant in Balance.Variants do
		if variant.chance > 0 then
			roll -= variant.chance
			if roll <= 0 then
				return variant.id
			end
		end
	end
	return "dore"
end

local function blocked(a: Vector3, b: Vector3, obstacles: { Obstacle }): boolean
	local abx, abz = b.X - a.X, b.Z - a.Z
	local length = abx * abx + abz * abz
	for _, obstacle in obstacles do
		local t = 0
		if length > 0 then
			t = math.clamp(((obstacle.x - a.X) * abx + (obstacle.z - a.Z) * abz) / length, 0, 1)
		end
		local dx, dz = a.X + abx * t - obstacle.x, a.Z + abz * t - obstacle.z
		if dx * dx + dz * dz < (obstacle.radius + 1) ^ 2 then
			return true
		end
	end
	return false
end

local function bounds(zone: Zones.Zone): (number, number, number, number)
	local half = Zones.HALF_WIDTH - MARGIN
	return -half, half, zone.z0 + MARGIN, zone.z1 - MARGIN
end

function Wander.spawnPoint(rng: Rng, zone: Zones.Zone, altitude: number, obstacles: { Obstacle }): Vector3
	local x0, x1, z0, z1 = bounds(zone)
	local point = Vector3.zero
	for _ = 1, 8 do
		point = Vector3.new(x0 + (x1 - x0) * rng(), altitude, z0 + (z1 - z0) * rng())
		if altitude > 0 or not blocked(point, point, obstacles) then
			break
		end
	end
	return point
end

-- Prochain trajet : part toujours de `from` à l'instant `now` (continuité).
function Wander.nextLeg(rng: Rng, zone: Zones.Zone, from: Vector3, speed: number, now: number, obstacles: { Obstacle }): Types.Leg
	local x0, x1, z0, z1 = bounds(zone)
	local to = from
	for _ = 1, 8 do
		local angle = rng() * math.pi * 2
		local length = MIN_LEG + (MAX_LEG - MIN_LEG) * rng()
		local candidate = Vector3.new(
			math.clamp(from.X + math.cos(angle) * length, x0, x1),
			from.Y,
			math.clamp(from.Z + math.sin(angle) * length, z0, z1)
		)
		if from.Y > 0 or not blocked(from, candidate, obstacles) then
			to = candidate
			break
		end
	end
	local duration = (to - from).Magnitude / math.max(speed, 0.1)
	return { from = from, to = to, t0 = now, t1 = now + duration }
end

-- Fuite en ligne droite loin de `danger` ; nil si le passage est bloqué.
function Wander.fleeLeg(zone: Zones.Zone, from: Vector3, danger: Vector3, speed: number, now: number, obstacles: { Obstacle }): Types.Leg?
	local x0, x1, z0, z1 = bounds(zone)
	local away = Vector3.new(from.X - danger.X, 0, from.Z - danger.Z)
	local way = if away.Magnitude > 0.1 then away.Unit else Vector3.zAxis
	local to = Vector3.new(math.clamp(from.X + way.X * 32, x0, x1), from.Y, math.clamp(from.Z + way.Z * 32, z0, z1))
	if (to - from).Magnitude < 4 or (from.Y == 0 and blocked(from, to, obstacles)) then
		return nil
	end
	return { from = from, to = to, t0 = now, t1 = now + (to - from).Magnitude / math.max(speed, 0.1) }
end

-- Trajet immobile à la position actuelle (animal figé).
function Wander.stopLeg(leg: Types.Leg, now: number): Types.Leg
	local here = Motion.position(leg, now)
	return { from = here, to = here, t0 = now, t1 = now }
end

return Wander
