--!strict
-- Sensations : sons, secousse et zoom de caméra, flashs, vie basse, « Bloqué ! » et combo.

local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")

local Motion = require(script.Parent.Parent.Ui.Motion)
local Screen = require(script.Parent.Parent.Ui.Screen)
local Theme = require(script.Parent.Parent.Ui.Theme)
local Widgets = require(script.Parent.Parent.Ui.Widgets)
local PlayerPoses = require(script.Parent.PlayerPoses)
local Vignette = require(script.Parent.Vignette)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Feel = {}

local COMBO_TIMEOUT = 2

-- Paliers du combo : couleur et cri.
local TIERS = {
	{ from = 20, color = Color3.fromRGB(210, 120, 255), word = "DÉCHAÎNÉ !" },
	{ from = 10, color = Color3.fromRGB(255, 80, 110), word = "Énorme !" },
	{ from = 5, color = Color3.fromRGB(255, 145, 40), word = "Super !" },
	{ from = 2, color = Theme.gold, word = "" },
}

local speeds: { [string]: number } = {}
local sounds: { [string]: Sound } = {}

local function sound(name: string, id: string, volume: number, speed: number)
	local created = Instance.new("Sound")
	created.SoundId = "rbxasset://sounds/" .. id
	created.Volume = volume
	created.Parent = script
	sounds[name], speeds[name] = created, speed
end

sound("swing", "action_jump.mp3", 0.25, 2)
sound("hit", "clickfast.wav", 0.6, 1)
sound("crit", "electronicpingshort.wav", 0.5, 1.6)
sound("die", "electronicpingshort.wav", 0.4, 0.9)
sound("hurt", "action_jump_land.mp3", 0.9, 0.7)
sound("boom", "action_jump_land.mp3", 1, 0.45)
sound("block", "electronicpingshort.wav", 0.6, 0.55)
sound("dash", "action_jump.mp3", 0.5, 1.4)

function Feel.play(name: string)
	local found = sounds[name]
	if found then
		found.PlaybackSpeed = speeds[name] * (0.9 + math.random() * 0.2)
		SoundService:PlayLocalSound(found)
	end
end

local root = Screen.new(playerGui, "GouffreSensations", 7)
local screen = Vignette.new(playerGui)

local function banner(y: number, height: number, maxSize: number): TextLabel
	return Widgets.label(root, {
		size = UDim2.fromOffset(150, height),
		position = UDim2.new(1, -8, 0.4, y),
		anchor = Vector2.new(1, 0.5),
		color = Theme.gold,
		maxSize = maxSize,
	})
end
local combo = banner(0, 44, 40)
local cheer = banner(32, 22, 20)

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
local shake, shakeTime = 0, 0
local shakeAxis = Vector3.yAxis
local zoom = 0
local baseFov: number? = nil
local health = 1

local function quiet()
	count = 0
	combo.Text = ""
	cheer.Text = ""
end

local function show()
	for _, tier in TIERS do
		if count >= tier.from then
			combo.Text = `Combo ×{count}`
			combo.TextColor3 = tier.color
			cheer.Text = tier.word
			cheer.TextColor3 = tier.color
			combo.Rotation = if Motion.reduced() then 0 else math.random(-7, 7)
			Motion.pop(combo, if count == tier.from then 2 else 1.4, 0.2)
			return
		end
	end
end

-- Les cartes prennent la place du combo.
function Feel.endCombo()
	quiet()
end

function Feel.swung()
	lastSwing = os.clock()
	Feel.play("swing")
end

function Feel.shake(strength: number, direction: Vector3?)
	if Motion.reduced() then
		return
	end
	if strength > shake then
		shake, shakeTime = strength, 0
		shakeAxis = direction or Vector3.new(math.random() - 0.5, 1, 0).Unit
	end
end

-- Zoom bref du champ de vision : positif resserre, négatif élargit.
function Feel.punch(force: number)
	local camera = Workspace.CurrentCamera
	if not camera or Motion.reduced() then
		return
	end
	baseFov = baseFov or camera.FieldOfView
	local wanted = math.clamp(force * -4, -12, 8)
	if math.abs(wanted) > math.abs(zoom) then
		zoom = wanted
	end
end

-- Un coup qui touche compte une fois, même s'il frappe plusieurs monstres.
function Feel.landed(crit: boolean)
	local now = os.clock()
	Feel.play(if crit then "crit" else "hit")
	if crit then
		Feel.punch(1)
	end
	if now - lastSwing < 0.6 and counted ~= lastSwing then
		counted = lastSwing
		count += 1
		lastHit = now
		PlayerPoses.freeze(player.Character, if crit then 0.09 else 0.05)
		Feel.shake(if crit then 0.4 else 0.18, Vector3.xAxis)
		show()
	end
end

function Feel.hurt(isBlocked: boolean)
	if isBlocked then
		Feel.play("block")
		blocked.Visible = true
		Motion.pop(blocked, 1.6)
		task.delay(0.7, function()
			blocked.Visible = false
		end)
		return
	end
	quiet()
	Feel.play("hurt")
	Feel.shake(0.7, Vector3.yAxis)
	screen.flash()
end

-- `ratio` : vie restante de 0 à 1.
function Feel.setLowHealth(ratio: number)
	health = math.clamp(ratio, 0, 1)
end

function Feel.reset()
	quiet()
	shake, zoom, health = 0, 0, 1
end

local shaking = false

local function stepCamera(dt: number)
	local camera, base = Workspace.CurrentCamera, baseFov
	if camera and base then
		zoom *= math.exp(-8 * dt)
		if math.abs(zoom) < 0.05 then
			zoom, baseFov = 0, nil
			camera.FieldOfView = base
		else
			camera.FieldOfView = base + zoom
		end
	end
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	if shake > 0.02 then
		shakeTime += dt
		humanoid.CameraOffset = shakeAxis * math.sin(shakeTime * 45) * shake * 0.6
		shake *= math.exp(-9 * dt)
		shaking = true
	elseif shaking then
		humanoid.CameraOffset = Vector3.zero
		shaking, shake = false, 0
	end
end

function Feel.step(dt: number)
	if count > 0 and os.clock() - lastHit > COMBO_TIMEOUT then
		quiet()
	end
	screen.low(health)
	stepCamera(dt)
end

return Feel
