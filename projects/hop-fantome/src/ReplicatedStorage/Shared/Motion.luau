--!strict
-- Calculs purs communs au serveur (qui décide) et au client (qui affiche).

local Types = require(script.Parent.Types)

local Motion = {}

-- Position au sol (ou en vol) d'un animal sauvage. Un animal figé s'arrête : le serveur envoie
-- alors un trajet dont from == to.
function Motion.position(leg: Types.Leg, now: number): Vector3
	if leg.t1 <= leg.t0 then
		return leg.to
	end
	local alpha = math.clamp((now - leg.t0) / (leg.t1 - leg.t0), 0, 1)
	return leg.from:Lerp(leg.to, alpha)
end

-- Centre de la sphère de touche.
function Motion.center(species: Types.Species, scale: number, leg: Types.Leg, now: number): Vector3
	return Motion.position(leg, now) + Vector3.new(0, species.height * scale * 0.5, 0)
end

-- Première rencontre d'un segment avec une sphère : fraction 0..1, ou nil.
function Motion.segmentSphere(a: Vector3, b: Vector3, center: Vector3, radius: number): number?
	local d = b - a
	local f = a - center
	local c = f:Dot(f) - radius * radius
	if c <= 0 then
		return 0
	end
	local qa = d:Dot(d)
	if qa < 1e-9 then
		return nil
	end
	local qb = f:Dot(d)
	local disc = qb * qb - qa * c
	if disc < 0 then
		return nil
	end
	local t = (-qb - math.sqrt(disc)) / qa
	if t < 0 or t > 1 then
		return nil
	end
	return t
end

-- Directions d'un tir : une seule, ou un éventail de trois à plat pour "triple".
function Motion.directions(kind: Types.ShotKind, direction: Vector3, angle: number): { Vector3 }
	if kind ~= "triple" then
		return { direction }
	end
	local result = {}
	for step = -1, 1 do
		local turned = CFrame.fromAxisAngle(Vector3.yAxis, math.rad(angle * step)):VectorToWorldSpace(direction)
		table.insert(result, turned)
	end
	return result
end

-- Tourne `direction` vers `target` de `maxAngle` radians au plus.
function Motion.turn(direction: Vector3, target: Vector3, maxAngle: number): Vector3
	local angle = direction:Angle(target)
	if angle <= maxAngle or angle < 1e-4 then
		return target
	end
	local axis = direction:Cross(target)
	if axis.Magnitude < 1e-5 then
		return direction
	end
	return CFrame.fromAxisAngle(axis.Unit, maxAngle):VectorToWorldSpace(direction).Unit
end

function Motion.canPossess(bodyTier: number, targetTier: number): boolean
	return targetTier <= bodyTier + 1
end

return Motion
