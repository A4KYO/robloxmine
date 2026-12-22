--!strict
-- Météorite de la mine commune : boule de feu annoncée, impact, puis pièces qui giclent.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Theme = require(script.Parent.Parent.Ui.Theme)
local Format = require(script.Parent.Parent.Ui.Format)
local Feel = require(script.Parent.Feel)
local Fx = require(script.Parent.Fx)
local Models = require(script.Parent.Models)

local Meteor = {}

local ORANGE = Color3.fromRGB(255, 130, 30)

function Meteor.fall(pos: Vector3, lands: number)
	local now = Workspace:GetServerTimeNow()
	local time = math.max(0.1, lands - now)
	Fx.warn(pos, Abyss.Meteor.range, now, lands, nil, ORANGE)
	local ball = Models.part(Workspace, Vector3.one * 9, ORANGE, "ball", Enum.Material.Neon)
	ball.CFrame = CFrame.new(pos + Vector3.new(70, 160, 40))
	local fire = Instance.new("Fire")
	fire.Size = 14
	fire.Heat = 20
	fire.Parent = ball
	local tween = TweenService:Create(ball, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		CFrame = CFrame.new(pos),
	})
	tween:Play()
	tween.Completed:Once(function()
		ball:Destroy()
		Fx.boom(pos, Abyss.Meteor.range)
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
	Fx.shards(pos, Theme.gold, 26, 0.9)
	Feel.play("crit")
	Fx.text(pos, `+{Format.compact(coins)} pièces !`, Theme.gold, 30)
end

return Meteor
