--!strict
-- Animation procédurale partagée par les animaux sauvages et les corps portés.

local AnimalModel = require(script.Parent.AnimalModel)

local Rig = {}

local function set(rig: AnimalModel.Rig, name: string, turn: CFrame)
	local joint = rig.joints[name]
	if joint then
		joint.motor.C0 = joint.base * turn
	end
end

local function swing(rig: AnimalModel.Rig, name: string, angle: number)
	set(rig, name, CFrame.Angles(angle, 0, 0))
end

-- Anime les membres et rend le décalage à appliquer à la racine (saut, dandinement).
function Rig.animate(rig: AnimalModel.Rig, dt: number, now: number, speed: number, airborne: boolean): CFrame
	local h = rig.height
	local moving = speed > 0.8
	local big = math.clamp(4 / h, 0.35, 1.6) -- les gros animaux bougent plus lentement
	rig.phase += dt * (if moving then math.clamp(speed * 0.55, 5, 16) * big else 2)
	local s = math.sin(rig.phase)
	local breath = math.sin(now * 2.4 + rig.root.Position.X)

	if rig.wasAirborne and not airborne then
		rig.squash = 1
	end
	rig.wasAirborne = airborne
	rig.squash = math.max(0, rig.squash - dt * 4)

	local y, roll, pitch = 0, 0, 0
	local stretch = breath * 0.025
	local style = rig.style

	if style == "fly" then
		local flap = math.sin(now * (if airborne then 9 else 2) * math.max(big, 0.6))
		local amount = if airborne then 0.75 else 0.15
		set(rig, "wingL", CFrame.Angles(0, 0, -flap * amount))
		set(rig, "wingR", CFrame.Angles(0, 0, flap * amount))
		y = if airborne then -flap * h * 0.06 else 0
		pitch = if airborne and moving then -0.12 else 0
		local legAngle = if airborne then -0.6 elseif moving then s * 0.6 else 0
		swing(rig, "legFL", legAngle)
		swing(rig, "legFR", if airborne then legAngle else -legAngle)
		swing(rig, "legBL", legAngle)
		swing(rig, "legBR", legAngle)
	elseif style == "waddle" then
		local k = if moving then s else 0
		roll = k * 0.22
		y = math.abs(k) * h * 0.05
		swing(rig, "legFL", k * 0.7)
		swing(rig, "legFR", -k * 0.7)
		local flap = if airborne then 1.1 + math.sin(now * 20) * 0.4 else math.abs(k) * 0.35 + 0.05
		set(rig, "wingL", CFrame.Angles(0, 0, -flap))
		set(rig, "wingR", CFrame.Angles(0, 0, flap))
	else
		local k = if moving then s else 0
		if style == "hop" then
			local hop = if moving and not airborne then math.abs(s) else 0
			y = hop * h * 0.3
			pitch = if moving then math.cos(rig.phase * 2) * 0.12 else 0
			stretch += if moving then (hop - 0.45) * 0.3 else 0
			swing(rig, "legFL", -hop * 0.9)
			swing(rig, "legFR", -hop * 0.9)
			swing(rig, "legBL", hop * 0.9)
			swing(rig, "legBR", hop * 0.9)
		else
			y = math.abs(k) * h * 0.035
			swing(rig, "legFL", k * 0.65)
			swing(rig, "legBR", k * 0.65)
			swing(rig, "legFR", -k * 0.65)
			swing(rig, "legBL", -k * 0.65)
		end
		swing(rig, "armL", if airborne then 2.6 else k * 0.9)
		swing(rig, "armR", if airborne then 2.6 else -k * 0.9)
	end

	swing(rig, "head", if moving then math.sin(rig.phase * 2) * 0.05 else math.sin(now * 0.9 + rig.phase * 0.1) * 0.09)
	set(rig, "tail", CFrame.Angles(0, math.sin(now * (if moving then 9 else 3)) * 0.35, 0))
	local flop = if moving or airborne then 0.45 + s * 0.3 else math.max(0, math.sin(now * 1.7) - 0.9) * 4
	swing(rig, "earL", flop)
	swing(rig, "earR", flop * 0.8)
	swing(rig, "trunk", math.sin(now * 2 + rig.phase * 0.3) * 0.2)

	-- Écrasement à l'atterrissage et étirement en l'air.
	stretch += if airborne and style ~= "fly" then 0.12 else 0
	stretch -= math.sin(rig.squash * math.pi) * 0.3
	local wanted = rig.bodySize * Vector3.new(1 - stretch * 0.5, 1 + stretch, 1 - stretch * 0.5)
	if (rig.body.Size - wanted).Magnitude > h * 0.008 then
		rig.body.Size = wanted
	end

	return CFrame.new(0, y, 0) * CFrame.Angles(pitch, 0, roll)
end

return Rig
