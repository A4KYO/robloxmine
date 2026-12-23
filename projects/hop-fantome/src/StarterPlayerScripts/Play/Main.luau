--!strict
-- Branche les modules entre eux et tient la boucle d'affichage.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Me = require(script.Parent.Me)
local Effects = require(script.Parent.Effects)
local HerdView = require(script.Parent.HerdView)
local BaseView = require(script.Parent.BaseView)
local Bodies = require(script.Parent.Bodies)
local Aim = require(script.Parent.Aim)
local Outline = require(script.Parent.Outline)
local Ghosts = require(script.Parent.Ghosts)
local Camera = require(script.Parent.Camera)
local Flight = require(script.Parent.Flight)
local Moon = require(script.Parent.Moon)

return function()
	local player = Players.LocalPlayer
	Me.start()
	Effects.start()
	Moon.start()
	Flight.start()
	Camera.start()
	Bodies.start(function(position: Vector3, weight: number)
		Camera.shakeAt(position, weight)
	end)
	Ghosts.start()
	Aim.start()
	Outline.start()
	task.spawn(BaseView.start)
	task.spawn(HerdView.start)

	RunService:BindToRenderStep("HopFantomeJeu", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		if not player.Parent then
			return
		end
		local step = math.min(dt, 0.1)
		HerdView.update(step)
		Bodies.update(step)
		Ghosts.update(step)
		Effects.update(step)
		Aim.update()
		Outline.update(step)
		Camera.update(step)
		BaseView.update(step) -- en dernier : une erreur ici n'arrête pas le jeu
	end)
end
