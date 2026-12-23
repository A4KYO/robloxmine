--!strict
-- Avancée pure d'un fantôme pendant un petit pas de temps : guidage, décor, sphères.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Balance = require(ReplicatedStorage.Config.Balance)
local Motion = require(ReplicatedStorage.Shared.Motion)
local Types = require(ReplicatedStorage.Shared.Types)

local Flight = {}

export type Ghost = { position: Vector3, direction: Vector3, travelled: number, bounced: boolean, alive: boolean }

-- `allowed` faux : trop fort (le fantôme s'arrête dessus sans posséder).
export type Sphere = { center: Vector3, radius: number, allowed: boolean, animalId: number?, userId: number? }

export type Params = {
	kind: Types.ShotKind,
	speed: number,
	range: number,
	radius: number,
	-- fraction 0..1 et normale du premier décor entre a et a + delta
	raycast: (a: Vector3, delta: Vector3) -> (number?, Vector3?),
}

export type Hit = { sphere: Sphere, fraction: number, position: Vector3 }

local function home(ghost: Ghost, dt: number, params: Params, spheres: { Sphere })
	local cone = math.rad(Balance.Values.HOMING_ANGLE)
	local best: Vector3? = nil
	local bestAngle = cone
	for _, sphere in spheres do
		if sphere.allowed then
			local offset = sphere.center - ghost.position
			local distance = offset.Magnitude
			if distance > 0.1 and distance <= params.range - ghost.travelled + sphere.radius then
				local angle = ghost.direction:Angle(offset.Unit)
				if angle <= bestAngle then
					best, bestAngle = offset.Unit, angle
				end
			end
		end
	end
	if best then
		ghost.direction = Motion.turn(ghost.direction, best, math.rad(Balance.Values.HOMING_TURN) * dt)
	end
end

function Flight.step(ghost: Ghost, dt: number, params: Params, spheres: { Sphere }): Hit?
	if not ghost.alive then
		return nil
	end
	if params.kind == "guide" then
		home(ghost, dt, params, spheres)
	end
	local length = math.min(params.speed * dt, params.range - ghost.travelled)
	local delta = ghost.direction * length
	local start = ghost.position

	local wall: number? = nil
	local normal: Vector3? = nil
	if params.kind ~= "perce" then
		wall, normal = params.raycast(start, delta)
	end
	local stop = start + delta * (wall or 1)

	local best: Sphere? = nil
	local bestFraction = math.huge
	for _, sphere in spheres do
		local fraction = Motion.segmentSphere(start, stop, sphere.center, sphere.radius + params.radius)
		if fraction and fraction < bestFraction then
			best, bestFraction = sphere, fraction
		end
	end
	if best then
		local position = start:Lerp(stop, bestFraction)
		ghost.position = position
		ghost.alive = false
		return { sphere = best, fraction = bestFraction, position = position }
	end

	ghost.position = stop
	ghost.travelled += length * (wall or 1)
	if wall and normal then
		if params.kind == "rebond" and not ghost.bounced then
			ghost.bounced = true
			ghost.direction = (ghost.direction - normal * (2 * ghost.direction:Dot(normal))).Unit
			ghost.position = stop + normal * 0.05
		else
			ghost.alive = false
		end
	end
	if ghost.travelled >= params.range - 0.001 then
		ghost.alive = false
	end
	return nil
end

return Flight
