--!strict
-- Battements d'ailes et vol plané, pour le joueur local uniquement.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Me = require(script.Parent.Me)
local Sounds = require(script.Parent.Sounds)
local Effects = require(script.Parent.Effects)

local FLAP_SPEED = 48
local FLAP_COOLDOWN = 0.22
local MAX_HEIGHT = 70
local GLIDE_SPEED = -12

local nextFlap = 0

local Flight = {}

local function flyer(): (BasePart?, Humanoid?)
	local species = Me.species()
	local character = Players.LocalPlayer.Character
	if not (species and species.flaps and character) then
		return nil, nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if root and root:IsA("BasePart") and humanoid and humanoid.FloorMaterial == Enum.Material.Air then
		return root, humanoid
	end
	return nil, nil
end

function Flight.start()
	UserInputService.JumpRequest:Connect(function()
		local root = flyer()
		local now = os.clock()
		if not root or now < nextFlap or root.Position.Y >= MAX_HEIGHT then
			return
		end
		nextFlap = now + FLAP_COOLDOWN
		local velocity = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, FLAP_SPEED, velocity.Z)
		Sounds.play("aile")
		Effects.puff(root.Position - Vector3.new(0, 3, 0), Color3.fromRGB(255, 255, 255), 1.2)
	end)
	RunService.PreSimulation:Connect(function()
		local root = flyer()
		if not root then
			return
		end
		local velocity = root.AssemblyLinearVelocity
		local y = velocity.Y
		if root.Position.Y > MAX_HEIGHT and y > 0 then
			y = 0
		elseif y < GLIDE_SPEED then
			y = GLIDE_SPEED
		else
			return
		end
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, y, velocity.Z)
	end)
end

return Flight
