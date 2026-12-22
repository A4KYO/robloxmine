--!strict
-- Surbrillance, barre de vie, particules, tremblement et sons.

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local Effects = {}

local highlight = Instance.new("Highlight")
highlight.FillTransparency = 0.75
highlight.DepthMode = Enum.HighlightDepthMode.Occluded
highlight.Enabled = false
highlight.Parent = game:GetService("Workspace")

local bar = Instance.new("BillboardGui")
bar.Name = "VieCristal"
bar.Size = UDim2.fromOffset(110, 12) -- taille fixe à l'écran, même de tout près
bar.StudsOffsetWorldSpace = Vector3.new(0, 4.6, 0)
bar.AlwaysOnTop = true
bar.ResetOnSpawn = false
bar.Enabled = false
bar.Parent = playerGui

local back = Instance.new("Frame")
back.Size = UDim2.fromScale(1, 1)
back.BackgroundColor3 = Color3.fromRGB(30, 25, 45)
back.BorderSizePixel = 0
back.Parent = bar

local fill = Instance.new("Frame")
fill.BackgroundColor3 = Color3.fromRGB(90, 230, 110)
fill.BorderSizePixel = 0
fill.Parent = back

local function sound(id: string, volume: number): Sound
	local created = Instance.new("Sound")
	created.SoundId = id
	created.Volume = volume
	created.Parent = script
	return created
end

local hitSound = sound("rbxasset://sounds/clickfast.wav", 0.6)
local breakSound = sound("rbxasset://sounds/electronicpingshort.wav", 0.5)

local originals: { [BasePart]: CFrame } = setmetatable({}, { __mode = "k" }) :: any

-- `allowed` : la pioche du joueur suffit.
function Effects.target(node: BasePart?, allowed: boolean)
	if not node then
		highlight.Enabled = false
		bar.Enabled = false
		return
	end
	local color = if allowed then Color3.new(1, 1, 1) else Color3.fromRGB(255, 70, 70)
	highlight.Adornee = node.Parent
	highlight.FillColor = color
	highlight.OutlineColor = color
	highlight.Enabled = true

	local health = node:GetAttribute("Health")
	local maximum = node:GetAttribute("MaxHealth")
	if type(health) == "number" and type(maximum) == "number" and maximum > 0 then
		bar.Adornee = node
		fill.Size = UDim2.fromScale(math.clamp(health / maximum, 0, 1), 1)
		bar.Enabled = true
	end
end

local function shake(model: Instance)
	for _, child in model:GetChildren() do
		-- Les éclats animés (étoile flottante) sont laissés à Animations.
		if child:IsA("BasePart") and child.Name == "Eclat" and child:GetAttribute("Anim") == nil then
			local original = originals[child] or child.CFrame
			originals[child] = original
			child.CFrame = original + Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 0.7
			TweenService:Create(child, TweenInfo.new(0.18, Enum.EasingStyle.Elastic), { CFrame = original }):Play()
		end
	end
end

local function burst(node: BasePart, count: number)
	local emitter = node:FindFirstChild("Eclats")
	if not emitter then
		local created = Instance.new("ParticleEmitter")
		created.Name = "Eclats"
		created.Enabled = false
		created.Color = ColorSequence.new(node.Color)
		created.LightEmission = 0.7
		created.Size = NumberSequence.new(0.7, 0)
		created.Lifetime = NumberRange.new(0.3, 0.6)
		created.Speed = NumberRange.new(10, 18)
		created.SpreadAngle = Vector2.new(180, 180)
		created.Acceleration = Vector3.new(0, -40, 0)
		created.Parent = node
		emitter = created
	end
	(emitter :: ParticleEmitter):Emit(count)
end

function Effects.hit(node: BasePart)
	local model = node.Parent
	if model then
		shake(model)
	end
	burst(node, 10)
	hitSound.PlaybackSpeed = 0.85 + math.random() * 0.3
	SoundService:PlayLocalSound(hitSound)
end

function Effects.broke(node: BasePart)
	burst(node, 35)
	SoundService:PlayLocalSound(breakSound)
end

return Effects
