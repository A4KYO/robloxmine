--!strict
-- Sensations : sons, secousse de caméra, flash rouge, « Bloqué ! » et combo.

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Screen = require(script.Parent.Parent.Ui.Screen)
local Theme = require(script.Parent.Parent.Ui.Theme)
local Widgets = require(script.Parent.Parent.Ui.Widgets)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Feel = {}

local COMBO_TIMEOUT = 2

local function sound(id: string, volume: number, speed: number): Sound
	local created = Instance.new("Sound")
	created.SoundId = "rbxasset://sounds/" .. id
	created.Volume = volume
	created.PlaybackSpeed = speed
	created.Parent = script
	return created
end

local sounds: { [string]: Sound } = {
	swing = sound("action_jump.mp3", 0.25, 2),
	hit = sound("clickfast.wav", 0.6, 1),
	crit = sound("electronicpingshort.wav", 0.5, 1.6),
	die = sound("electronicpingshort.wav", 0.4, 0.9),
	hurt = sound("action_jump_land.mp3", 0.9, 0.7),
	boom = sound("action_jump_land.mp3", 1, 0.45),
	block = sound("electronicpingshort.wav", 0.6, 0.55),
	dash = sound("action_jump.mp3", 0.5, 1.4),
}

function Feel.play(name: string)
	local found = sounds[name]
	if found then
		SoundService:PlayLocalSound(found)
	end
end

local root = Screen.new(playerGui, "GouffreSensations", 7)

-- Le flash couvre tout l'écran, encoche comprise.
local flashGui = Instance.new("ScreenGui")
flashGui.Name = "GouffreFlash"
flashGui.ResetOnSpawn = false
flashGui.IgnoreGuiInset = true
flashGui.DisplayOrder = 4
local flash = Widgets.frame(flashGui, UDim2.fromScale(1, 1), nil, Color3.fromRGB(255, 30, 30))
flash.BackgroundTransparency = 1
flash:SetAttribute("Traversant", true)
flashGui.Parent = playerGui

local combo = Widgets.label(root, {
	size = UDim2.fromOffset(130, 40),
	position = UDim2.new(1, -8, 0.4, 0),
	anchor = Vector2.new(1, 0.5),
	color = Theme.gold,
	maxSize = 30,
})
local comboScale = Instance.new("UIScale")
comboScale.Parent = combo

local blocked = Widgets.label(root, {
	text = "Bloqué !",
	size = UDim2.fromOffset(200, 40),
	position = UDim2.fromScale(0.5, 0.62),
	anchor = Vector2.new(0.5, 0.5),
	color = Color3.fromRGB(150, 220, 255),
	maxSize = 30,
})
blocked.Visible = false

local count, lastHit, lastSwing, counted = 0, 0, 0, -1
local shake = 0

function Feel.swung()
	lastSwing = os.clock()
	Feel.play("swing")
end

-- Un coup qui touche compte une fois, même s'il frappe plusieurs monstres.
function Feel.landed(crit: boolean)
	local now = os.clock()
	Feel.play(if crit then "crit" else "hit")
	if now - lastSwing < 0.6 and counted ~= lastSwing then
		counted = lastSwing
		count += 1
		lastHit = now
		if count >= 2 then
			combo.Text = `Combo ×{count}`
			comboScale.Scale = 1.4
			TweenService:Create(comboScale, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end
	end
end

function Feel.shake(strength: number)
	shake = math.max(shake, strength)
end

function Feel.hurt(isBlocked: boolean)
	if isBlocked then
		Feel.play("block")
		blocked.Visible = true
		task.delay(0.7, function()
			blocked.Visible = false
		end)
		return
	end
	count = 0
	combo.Text = ""
	Feel.play("hurt")
	Feel.shake(0.7)
	flash.BackgroundTransparency = 0.6
	TweenService:Create(flash, TweenInfo.new(0.35), { BackgroundTransparency = 1 }):Play()
end

function Feel.reset()
	count, shake = 0, 0
	combo.Text = ""
end

local shaking = false

function Feel.step(dt: number)
	if count > 0 and os.clock() - lastHit > COMBO_TIMEOUT then
		count = 0
		combo.Text = ""
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	if shake > 0.02 then
		humanoid.CameraOffset = Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * shake
		shake *= math.exp(-10 * dt)
		shaking = true
	elseif shaking then
		humanoid.CameraOffset = Vector3.zero
		shaking = false
	end
end

return Feel
