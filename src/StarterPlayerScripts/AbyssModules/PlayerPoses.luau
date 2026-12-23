--!strict
-- Poses procédurales du personnage (R15 et R6). On compose avec la pose de l'Animator en écrivant
-- `Transform` avant la simulation : la marche continue, et C0 ou les attaches ne bougent jamais.

local RunService = game:GetService("RunService")

local PlayerPoses = {}

-- { rx, ry, rz (degrés, repère de la pièce parente), tx, ty, tz }
export type Pose = { [string]: { number } }
export type Frame = { at: number, pose: Pose, ease: string? }

-- Articulation : pièce et nom en R15, puis en R6.
local JOINTS: { [string]: { string? } } = {
	root = { "LowerTorso", "Root", "HumanoidRootPart", "RootJoint" },
	waist = { "UpperTorso", "Waist" },
	neck = { "Head", "Neck", "Torso", "Neck" },
	rShoulder = { "RightUpperArm", "RightShoulder", "Torso", "Right Shoulder" },
	lShoulder = { "LeftUpperArm", "LeftShoulder", "Torso", "Left Shoulder" },
	rElbow = { "RightLowerArm", "RightElbow" },
	lElbow = { "LeftLowerArm", "LeftElbow" },
	rHip = { "RightUpperLeg", "RightHip", "Torso", "Right Hip" },
	lHip = { "LeftUpperLeg", "LeftHip", "Torso", "Left Hip" },
	rKnee = { "RightLowerLeg", "RightKnee" },
	lKnee = { "LeftLowerLeg", "LeftKnee" },
}

type Joint = {
	instance: any,
	motor: boolean,
	base: CFrame, -- pose de l'Animator, sans notre décalage
	written: CFrame?,
	physical: boolean, -- à remettre en simulation physique à la fin
}
type Play = {
	joints: { [string]: Joint },
	frames: { Frame },
	from: Pose,
	now: Pose,
	duration: number,
	time: number,
	frozen: number,
	links: { RBXScriptConnection },
}

local plays: { [Model]: Play } = {}
local loop: RBXScriptConnection? = nil

local ZERO = { 0, 0, 0, 0, 0, 0 }

local function find(character: Model, spec: { string? }): any
	for index = 1, 3, 2 do
		local holder, name = spec[index], spec[index + 1]
		local part = holder and character:FindFirstChild(holder)
		local joint = part and name and part:FindFirstChild(name)
		if joint and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
			return joint
		end
	end
	return nil
end

local function collect(character: Model): { [string]: Joint }
	local joints: { [string]: Joint } = {}
	for key, spec in JOINTS do
		local instance = find(character, spec)
		if not instance then
			continue
		end
		local motor = instance:IsA("Motor6D")
		-- Une articulation simulée par des forces n'atteint pas les grands angles (bras à 37° au
		-- lieu de 172°) : elle suit exactement `Transform` le temps de l'animation.
		local physical = not motor and instance.IsKinematic == false
		if physical then
			instance.IsKinematic = true
		end
		local joint: Joint = { instance = instance, motor = motor, base = CFrame.identity, written = nil, physical = physical }
		joints[key] = joint
	end
	return joints
end

-- `values` est exprimé dans les axes de la pièce parente, autour du pivot ; `Transform` l'est dans
-- le repère de l'articulation (Part1 = Part0 * C0 * Transform * C1:Inverse()). `rotation` est
-- l'orientation de C0 (ou de Attachment0) dans la pièce parente.
function PlayerPoses.offset(rotation: CFrame, values: { number }): CFrame
	local turn = CFrame.fromEulerAnglesYXZ(math.rad(values[1]), math.rad(values[2]), math.rad(values[3]))
	local move = Vector3.new(values[4] or 0, values[5] or 0, values[6] or 0)
	return rotation:Inverse() * (CFrame.new(move) * turn) * rotation
end

local function ease(kind: string?, t: number): number
	if kind == "in" then
		return t * t * t
	elseif kind == "out" then
		return 1 - (1 - t) ^ 3
	elseif kind == "linear" then
		return t
	end
	return t * t * (3 - 2 * t)
end

local function write(play: Play, pose: Pose)
	play.now = pose
	for key, joint in play.joints do
		local v = pose[key] or ZERO
		-- R6 n'a pas de taille : le bassin prend une partie de la torsion.
		local w: { number }? = pose.waist
		if key == "root" and not play.joints.waist and w then
			v = { v[1] + w[1] * 0.4, v[2] + w[2] * 0.5, v[3] + w[3] * 0.4, v[4], v[5], v[6] }
		end
		local instance = joint.instance
		local rest: CFrame = if joint.motor then instance.C0 else instance.Attachment0.CFrame
		-- Si l'Animator n'a pas réécrit (absent ou ralenti), notre décalage ne s'empile pas.
		local current: CFrame = instance.Transform
		if current ~= joint.written then
			joint.base = current
		end
		instance.Transform = PlayerPoses.offset(rest.Rotation, v) * joint.base
		joint.written = instance.Transform
	end
end

-- Rend les articulations à l'Animator.
function PlayerPoses.stop(character: Model?)
	local play = character and plays[character]
	if not character or not play then
		return
	end
	plays[character] = nil
	for _, joint in play.joints do
		local instance = joint.instance
		if instance.Transform == joint.written then
			instance.Transform = joint.base
		end
		if joint.physical then
			instance.IsKinematic = false
		end
	end
	for _, link in play.links do
		link:Disconnect()
	end
	if not next(plays) and loop then
		loop:Disconnect()
		loop = nil
	end
end

local function sample(play: Play, progress: number): Pose
	local previous, start = play.from, 0
	for _, frame in play.frames do
		if progress <= frame.at then
			local t = ease(frame.ease, math.clamp((progress - start) / math.max(1e-3, frame.at - start), 0, 1))
			local pose: Pose = {}
			for key in play.joints do
				local a, b = previous[key] or ZERO, frame.pose[key] or ZERO
				local value = table.create(6, 0)
				for i = 1, 6 do
					-- Les poses courtes (rotation seule) valent 0 pour le reste.
					local x, y = a[i] or 0, b[i] or 0
					value[i] = x + (y - x) * t
				end
				pose[key] = value
			end
			return pose
		end
		previous, start = frame.pose, frame.at
	end
	return previous
end

local function step(dt: number)
	for character, play in plays do
		if play.frozen > 0 then
			play.frozen -= dt
			write(play, play.now) -- l'Animator réécrit à chaque image : la pose figée aussi
			continue
		end
		play.time += dt
		if play.time >= play.duration then
			PlayerPoses.stop(character)
		else
			write(play, sample(play, play.time / play.duration))
		end
	end
end

-- Après l'Animator, avant la physique.
local function connect(): RBXScriptConnection
	local ok, fixed = pcall(function()
		return (workspace :: any).UseFixedSimulation
	end)
	if ok and fixed == true then
		return (RunService :: any):BindToSimulation(step)
	end
	return RunService.PreSimulation:Connect(step)
end

-- Joue une suite de poses ; `frames[i].at` va de 0 à 1. Remplace l'animation en cours sans saut.
function PlayerPoses.play(character: Model, frames: { Frame }, duration: number)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return
	end
	local play = plays[character]
	if play then
		-- Après une roulade, on repart de l'angle équivalent le plus court.
		local from: Pose = {}
		for key, v in play.now do
			local short = table.clone(v)
			for i = 1, 3 do
				short[i] = (v[i] + 180) % 360 - 180
			end
			from[key] = short
		end
		play.from, play.frames, play.duration, play.time, play.frozen = from, frames, duration, 0, 0
		return
	end
	local function cancel()
		PlayerPoses.stop(character)
	end
	plays[character] = {
		joints = collect(character),
		frames = frames,
		from = {},
		now = {},
		duration = duration,
		time = 0,
		frozen = 0,
		links = {
			humanoid.Died:Connect(cancel),
			character.AncestryChanged:Connect(function()
				if not character.Parent then
					cancel()
				end
			end),
		},
	}
	if not loop then
		loop = connect()
	end
end

-- Micro arrêt à l'impact : seule la pose est figée.
function PlayerPoses.freeze(character: Model?, time: number)
	local play = character and plays[character]
	if play then
		play.frozen = math.max(play.frozen, time)
	end
end

return PlayerPoses
