--!strict
-- Visuels de l'esquive : roulade, images rémanentes, poussière et lignes de vitesse.

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Motion = require(script.Parent.Parent.Ui.Motion)
local PlayerPoses = require(script.Parent.PlayerPoses)

local DashFx = {}

local ROLL = 0.34
local CYAN = Color3.fromRGB(130, 220, 255)
local DUST = Color3.fromRGB(190, 175, 160)
-- Quelques pièces suffisent pour une silhouette.
local GHOSTS = { "Head", "UpperTorso", "Torso", "LowerTorso", "LeftUpperLeg", "RightUpperLeg", "Left Leg", "Right Leg" }

local folder = Instance.new("Folder")
folder.Name = "GouffreEsquiveFx"
folder.Parent = Workspace

local function piece(size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material, transparency: number): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.Transparency = transparency
	part.Parent = folder
	return part
end

local function vanish(part: Part, time: number, goal: { [string]: any })
	goal.Transparency = 1
	TweenService:Create(part, TweenInfo.new(time), goal):Play()
	task.delay(time, part.Destroy, part)
end

local function ghost(character: Model)
	for _, name in GHOSTS do
		local source = character:FindFirstChild(name)
		if source and source:IsA("BasePart") then
			vanish(piece(source.Size * 0.95, source.CFrame, CYAN, Enum.Material.Neon, 0.55), 0.22, {})
		end
	end
end

-- Roulade avant ou arrière, ou tonneau sur le côté, selon la direction vue du personnage.
local function roll(character: Model, body: BasePart, direction: Vector3)
	local local_ = body.CFrame:VectorToObjectSpace(direction)
	local axis, turn = 1, if local_.Z > 0 then 360 else -360
	if math.abs(local_.X) > math.abs(local_.Z) then
		axis, turn = 3, if local_.X > 0 then -360 else 360
	end
	local function tuck(progress: number): PlayerPoses.Pose
		local spin = { 0, 0, 0, 0, -0.9, 0 }
		spin[axis] = turn * progress
		return {
			root = spin,
			waist = { -30, 0, 0 },
			neck = { -20, 0, 0 },
			rShoulder = { 60, 0, 20 },
			lShoulder = { 60, 0, -20 },
			rElbow = { 80, 0, 0 },
			lElbow = { 80, 0, 0 },
			rHip = { 85, 0, 0 },
			lHip = { 85, 0, 0 },
			rKnee = { -110, 0, 0 },
			lKnee = { -110, 0, 0 },
		}
	end
	if Motion.reduced() then
		-- Simple glissade penchée.
		local slide: PlayerPoses.Frame = { at = 0.3, pose = { waist = { -30, 0, 0 }, rHip = { 50, 0, 0 }, lKnee = { -60, 0, 0 } } }
		PlayerPoses.play(character, { slide, { at = 1, pose = {} } }, ROLL)
		return
	end
	PlayerPoses.play(character, {
		{ at = 0.18, ease = "out", pose = tuck(0.08) },
		{ at = 0.8, ease = "linear", pose = tuck(0.92) },
		{ at = 1, ease = "out", pose = { root = { if axis == 1 then turn else 0, 0, if axis == 3 then turn else 0 } } },
	}, ROLL)
end

function DashFx.play(character: Model, body: BasePart, direction: Vector3)
	roll(character, body, direction)
	local feet = body.Position - Vector3.new(0, 2.6, 0)
	for index = 1, 6 do
		local offset = Vector3.new(math.random() - 0.5, math.random() * 0.4, math.random() - 0.5) * 2.4
		local puff = piece(Vector3.one * 0.8, CFrame.new(feet + offset), DUST, Enum.Material.SmoothPlastic, 0.35)
		puff.Shape = Enum.PartType.Ball
		vanish(puff, 0.25 + index * 0.03, { Size = Vector3.one * 2.2, CFrame = puff.CFrame - direction * 2 + Vector3.new(0, 1, 0) })
	end
	if Motion.reduced() then
		return
	end
	local side = direction:Cross(Vector3.yAxis)
	for _ = 1, 5 do
		local at = body.Position + side * (math.random() * 5 - 2.5) + Vector3.new(0, math.random() * 4 - 1.5, 0)
		local line = piece(Vector3.new(0.1, 0.1, 4), CFrame.lookAt(at, at + direction), Color3.new(1, 1, 1), Enum.Material.Neon, 0.3)
		vanish(line, 0.2, { Size = Vector3.new(0.02, 0.02, 7) })
	end
	for index = 0, 2 do
		task.delay(index * 0.06, function()
			if character.Parent then
				ghost(character)
			end
		end)
	end
end

function DashFx.clear()
	folder:ClearAllChildren()
end

return DashFx
