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

-- Oscillation de marche : petit recul d'élan, puis coup rapide vers l'avant.
local function stride(phase: number): number
	return (math.sin(phase) - 0.24 * math.sin(2 * phase)) * 0.93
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
	rig.squash = math.max(0, rig.squash - dt * 3.5)
	local landing = math.sin(rig.squash * math.pi)

	local y, roll, pitch = 0, 0, 0
	local stretch = breath * 0.025
	local style = rig.style

	-- Le corps d'abord : l'écrasement déplace les articulations animées ensuite.
	if style == "hop" and moving then
		stretch += ((if airborne then 0 else math.abs(s)) - 0.45) * 0.3
	end
	stretch += if airborne and style ~= "fly" then 0.12 else 0
	stretch -= landing * 0.3
	AnimalModel.stretch(rig, stretch)

	if style == "fly" then
		local flap = math.sin(now * (if airborne then 9 else 2) * math.max(big, 0.6))
		local amount = if airborne then 0.75 else 0.15
		set(rig, "wingL", CFrame.Angles(0, 0, -flap * amount))
		set(rig, "wingR", CFrame.Angles(0, 0, flap * amount))
		y = if airborne then -flap * h * 0.06 else 0
		pitch = if airborne and moving then -0.12 else 0
		local k = if moving then stride(rig.phase) else 0
		local legAngle = if airborne then -0.6 else k * 0.6
		swing(rig, "legFL", legAngle)
		swing(rig, "legFR", if airborne then legAngle else -legAngle)
		swing(rig, "legBL", legAngle)
		swing(rig, "legBR", legAngle)
	elseif style == "waddle" then
		local k = if moving then s else 0
		local step = if moving then stride(rig.phase) else 0
		roll = k * 0.22
		y = math.abs(k) * h * 0.05
		swing(rig, "legFL", step * 0.7)
		swing(rig, "legFR", -step * 0.7)
		local flap = if airborne then 1.1 + math.sin(now * 20) * 0.4 else math.abs(k) * 0.35 + 0.05
		set(rig, "wingL", CFrame.Angles(0, 0, -flap))
		set(rig, "wingR", CFrame.Angles(0, 0, flap))
	else
		local k = if moving then stride(rig.phase) else 0
		if style == "hop" then
			local hop = if moving and not airborne then math.abs(s) else 0
			y = hop * h * 0.3
			pitch = if moving then math.cos(rig.phase * 2) * 0.12 else 0
			-- Les pattes se ramassent juste avant chaque bond.
			local crouch = if moving then math.max(0, 0.35 - hop) else 0
			local legs = hop * 0.9 - crouch
			swing(rig, "legFL", -legs)
			swing(rig, "legFR", -legs)
			swing(rig, "legBL", legs)
			swing(rig, "legBR", legs)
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

	-- Ressort : oreilles, queue et trompe suivent le corps avec un temps de retard.
	local target = y / h - landing * 0.12
	local step = math.min(dt, 1 / 30)
	rig.lagSpeed += ((target - rig.lag) * 180 - rig.lagSpeed * 10) * step
	rig.lag += rig.lagSpeed * step
	local drag = math.clamp((rig.lag - target) * 5, -0.7, 0.7)

	-- Hochement de tête.
	local nod = if moving then math.sin(rig.phase * 2 - 0.6) * 0.07 else math.sin(now * 0.9 + rig.phase * 0.1) * 0.09
	local bob = if moving then -math.abs(math.cos(rig.phase)) * h * 0.018 else 0
	set(rig, "head", CFrame.new(0, bob, 0) * CFrame.Angles(nod - landing * 0.22, 0, 0))

	set(rig, "tail", CFrame.Angles(drag, math.sin(now * (if moving then 9 else 3)) * 0.35, 0))
	local flop = if moving or airborne then 0.45 + math.sin(rig.phase - 0.9) * 0.3 else math.max(0, math.sin(now * 1.7) - 0.9) * 4
	swing(rig, "earL", flop + drag)
	swing(rig, "earR", flop * 0.8 + drag)
	set(rig, "trunk", CFrame.Angles(math.sin(now * 2 + rig.phase * 0.3) * 0.2 + drag * 0.6, 0, math.sin(now * 1.3 + rig.phase * 0.2) * 0.08))

	if #rig.eyes > 0 then
		if now >= rig.blinkAt then
			-- L'horloge serveur est grande : on reprogramme à partir de maintenant.
			local since = now - rig.blinkAt
			AnimalModel.blink(rig, since < 0.12)
			if since >= 0.12 then
				rig.blinkAt = now + 2 + math.random() * 4
			end
		end
	end

	return CFrame.new(0, y, 0) * CFrame.Angles(pitch, 0, roll)
end

return Rig
