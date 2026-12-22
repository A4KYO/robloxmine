--!strict
-- Effets dans le monde : façade des cercles annoncés (Danger), des impacts (Impacts) et des chiffres.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Parent.Ui.Theme)
local Widgets = require(script.Parent.Parent.Ui.Widgets)
local Danger = require(script.Parent.Danger)
local Impacts = require(script.Parent.Impacts)
local Models = require(script.Parent.Models)
local Particles = require(script.Parent.Particles)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local Fx = {}

local MAX_NUMBERS = 18
local numbers = 0

-- Cercle de danger qui se remplit jusqu'à `lands` (heures serveur).
function Fx.warn(pos: Vector3, radius: number, start: number, lands: number, from: Vector3?, color: Color3?, owner: string?)
	Danger.add(Impacts.folder, pos, radius, start, lands, from, color, owner)
end

-- Le monstre est battu : ses coups annoncés disparaissent.
Fx.cancel = Danger.cancel
Fx.owns = Danger.owns
Fx.chain = Impacts.chain
Fx.boom = Impacts.boom
Fx.coins = Impacts.coins

function Fx.step()
	Danger.step(Impacts.land)
	Impacts.step()
end

-- Chiffre qui jaillit, rebondit puis monte ; les grands (critiques) éclatent davantage.
function Fx.text(pos: Vector3, text: string, color: Color3, size: number)
	if numbers >= MAX_NUMBERS then
		return
	end
	numbers += 1
	local big = size >= 30
	local anchor = Models.part(Impacts.folder, Vector3.one * 0.1, color)
	anchor.Transparency = 1
	anchor.CFrame = CFrame.new(pos + Vector3.new(math.random() * 3 - 1.5, 3, math.random() * 3 - 1.5))
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(size * 8, size * 2)
	gui.AlwaysOnTop = true
	gui.Adornee = anchor
	local label = Widgets.label(gui, { text = text, size = UDim2.fromScale(1, 1), color = color, maxSize = size })
	label.Font = Theme.font
	label.Rotation = if big then math.random(-10, 10) else 0
	local scale = Instance.new("UIScale")
	scale.Scale = if big then 2 else 0.3
	scale.Parent = label
	gui.Parent = playerGui
	TweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	TweenService:Create(gui, TweenInfo.new(0.25, Enum.EasingStyle.Back), { StudsOffsetWorldSpace = Vector3.new(0, 2, 0) }):Play()
	task.delay(0.45, function()
		TweenService:Create(gui, TweenInfo.new(0.3), { StudsOffsetWorldSpace = Vector3.new(0, 3.5, 0) }):Play()
		TweenService:Create(scale, TweenInfo.new(0.3), { Scale = 0.2 }):Play()
	end)
	task.delay(0.75, function()
		numbers -= 1
		gui:Destroy()
		anchor:Destroy()
	end)
end

-- Éclats qui giclent (mort d'un monstre, pièces de la météorite).
function Fx.shards(pos: Vector3, color: Color3, count: number, size: number)
	Impacts.shards(pos, color, count, size)
	Particles.burst("spark", pos + Vector3.new(0, 2, 0), count, color, 1.3)
end

function Fx.clear()
	Danger.clear()
	Impacts.clear()
end

return Fx
