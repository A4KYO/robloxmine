--!strict
-- Météorite de la mine commune : boule de feu à traînée, gros impact, puis pièces qui giclent.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Theme = require(script.Parent.Parent.Ui.Theme)
local Format = require(script.Parent.Parent.Ui.Format)
local Feel = require(script.Parent.Feel)
local Fx = require(script.Parent.Fx)
local Models = require(script.Parent.Models)
local Particles = require(script.Parent.Particles)

local Meteor = {}

local ORANGE = Color3.fromRGB(255, 130, 30)

function Meteor.fall(pos: Vector3, lands: number)
	local now = Workspace:GetServerTimeNow()
	local time = math.max(0.1, lands - now)
	Fx.warn(pos, Abyss.Meteor.range, now, lands, nil, ORANGE)
	local ball = Models.part(Workspace, Vector3.one * 9, ORANGE, "ball", Enum.Material.Neon)
	ball.CFrame = CFrame.new(pos + Vector3.new(70, 160, 40))
	local light = Instance.new("PointLight")
	light.Color = ORANGE
	light.Range = 24
	light.Brightness = 0.8
	light.Parent = ball
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position, bottom.Position = Vector3.new(-4, 0, 0), Vector3.new(4, 0, 0)
	top.Parent, bottom.Parent = ball, ball
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = top, bottom
	trail.Lifetime = 0.6
	trail.LightEmission = 1
	trail.FaceCamera = true
	trail.Color = ColorSequence.new(Color3.fromRGB(255, 220, 80), Color3.fromRGB(255, 60, 20))
	trail.Transparency = NumberSequence.new(0.1, 1)
	trail.Parent = ball
	local tween = TweenService:Create(ball, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		CFrame = CFrame.new(pos),
	})
	tween:Play()
	task.spawn(function()
		while ball.Parent do
			Particles.burst("fire", ball.CFrame.Position, 3)
			Particles.burst("smoke", ball.CFrame.Position, 2, nil, 1.6)
			task.wait(0.07)
		end
	end)
	tween.Completed:Once(function()
		ball:Destroy()
		Fx.boom(pos, Abyss.Meteor.range)
		Particles.burst("fire", pos + Vector3.new(0, 2, 0), 16, nil, 1.8)
		Particles.burst("ember", pos + Vector3.new(0, 2, 0), 40, nil, 1.8)
		Fx.shards(pos, ORANGE, 16, 1.2)
		local camera = Workspace.CurrentCamera
		if camera and (camera.CFrame.Position - pos).Magnitude < 140 then
			Feel.shake(1.4)
			Feel.play("boom")
		end
	end)
end

function Meteor.finish(pos: Vector3, coins: number)
	if coins <= 0 then
		return -- météorite disparue sans prime
	end
	Fx.coins(pos + Vector3.new(0, 3, 0), 24)
	Particles.burst("coin", pos + Vector3.new(0, 3, 0), 40, nil, 1.6)
	Fx.shards(pos, Theme.gold, 26, 0.9)
	Feel.play("crit")
	Fx.text(pos, `+{Format.compact(coins)} pièces !`, Theme.gold, 30)
end

return Meteor
