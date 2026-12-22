--!strict
-- Coup de pioche sans animation importée : rotation de l'épaule droite (R6 et R15).

local TweenService = game:GetService("TweenService")

local Swing = {}

local originals: { [Instance]: CFrame } = setmetatable({}, { __mode = "k" }) :: any

-- Renvoie l'instance à animer et sa propriété : Motor6D.C0, ou l'attache d'un AnimationConstraint.
local function shoulder(character: Model): (Instance?, string)
	local arm = character:FindFirstChild("RightUpperArm")
	local joint = arm and arm:FindFirstChild("RightShoulder")
	if not joint then
		local torso = character:FindFirstChild("Torso")
		joint = torso and torso:FindFirstChild("Right Shoulder")
	end
	if joint and joint:IsA("Motor6D") then
		return joint, "C0"
	end
	if joint and joint:IsA("AnimationConstraint") then
		return joint.Attachment0, "CFrame"
	end
	return nil, ""
end

function Swing.play(character: Model, duration: number)
	local joint, property = shoulder(character)
	if not joint then
		return
	end
	local target = joint :: any
	local original: CFrame = originals[joint] or target[property]
	originals[joint] = original

	local function pose(degrees: number): CFrame
		return CFrame.new(original.Position) * CFrame.Angles(math.rad(degrees), 0, 0) * original.Rotation
	end
	local function tween(goal: CFrame, time: number): Tween
		local created = TweenService:Create(joint, TweenInfo.new(time, Enum.EasingStyle.Quad), { [property] = goal })
		created:Play()
		return created
	end

	local step = math.min(duration, 0.5) / 3
	tween(pose(120), step).Completed:Once(function()
		tween(pose(35), step).Completed:Once(function()
			tween(original, step)
		end)
	end)
end

return Swing
