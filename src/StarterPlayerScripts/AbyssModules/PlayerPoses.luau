--!strict
-- Poses procédurales du personnage (R15 et R6), composées avec la marche : on déplace C0
-- (ou l'attache d'un AnimationConstraint), jamais Transform. L'origine est toujours remise.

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

type Joint = { instance: any, property: string, original: CFrame }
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

local function find(character: Model, spec: { string? }): (any, string)
	for index = 1, 3, 2 do
		local holder, name = spec[index], spec[index + 1]
		local part = holder and character:FindFirstChild(holder)
		local joint = part and name and part:FindFirstChild(name)
		if joint and joint:IsA("Motor6D") then
			return joint, "C0"
		end
		if joint and joint:IsA("AnimationConstraint") then
			return (joint :: any).Attachment0, "CFrame"
		end
	end
	return nil, ""
end

local function collect(character: Model): { [string]: Joint }
	local joints: { [string]: Joint } = {}
	for key, spec in JOINTS do
		local instance, property = find(character, spec)
		if instance then
			joints[key] = { instance = instance, property = property, original = instance[property] }
		end
	end
	return joints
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
		local original = joint.original
		local turn = CFrame.fromEulerAnglesYXZ(math.rad(v[1]), math.rad(v[2]), math.rad(v[3]))
		joint.instance[joint.property] = CFrame.new(original.Position + Vector3.new(v[4], v[5], v[6])) * turn * original.Rotation
	end
end

-- Remet exactement l'état d'origine.
function PlayerPoses.stop(character: Model?)
	local play = character and plays[character]
	if not character or not play then
		return
	end
	plays[character] = nil
	for _, joint in play.joints do
		joint.instance[joint.property] = joint.original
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
		loop = RunService.RenderStepped:Connect(step)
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
