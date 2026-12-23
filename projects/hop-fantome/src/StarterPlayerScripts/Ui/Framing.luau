--!strict
-- Cadrage d'une vignette 3D (vue carrée). Module pur.

local Framing = {}

-- Base de la caméra : `yaw` et `pitch` en degrés autour de la façade (-Z).
function Framing.basis(yaw: number, pitch: number): (Vector3, Vector3, Vector3)
	local y, p = math.rad(yaw), math.rad(pitch)
	local back = Vector3.new(math.sin(y) * math.cos(p), math.sin(p), -math.cos(y) * math.cos(p))
	local forward = -back
	local right = forward:Cross(Vector3.yAxis).Unit
	return right, right:Cross(forward), forward
end

-- Les 8 coins d'une boîte.
function Framing.corners(centre: Vector3, size: Vector3, into: { Vector3 })
	for _, x in { -0.5, 0.5 } do
		for _, y in { -0.5, 0.5 } do
			for _, z in { -0.5, 0.5 } do
				table.insert(into, centre + size * Vector3.new(x, y, z))
			end
		end
	end
end

-- Recentre les points tels que vus par la caméra, puis donne la distance qui les contient tous.
function Framing.fit(points: { Vector3 }, yaw: number, pitch: number, fov: number): (Vector3, number)
	local right, up, forward = Framing.basis(yaw, pitch)
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, point in points do
		local seen = Vector3.new(point:Dot(right), point:Dot(up), point:Dot(forward))
		low = low:Min(seen)
		high = high:Max(seen)
	end
	if low.X > high.X then
		return Vector3.zero, 1
	end
	local middle = (low + high) / 2
	local target = right * middle.X + up * middle.Y + forward * middle.Z
	local slope = math.tan(math.rad(fov) / 2)
	local distance = 0.1
	for _, point in points do
		local rel = point - target
		local across = math.max(math.abs(rel:Dot(right)), math.abs(rel:Dot(up)))
		distance = math.max(distance, across / slope - rel:Dot(forward))
	end
	return target, distance
end

return Framing
