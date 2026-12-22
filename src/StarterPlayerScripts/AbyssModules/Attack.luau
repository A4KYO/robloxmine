--!strict
-- Coup de pioche au Gouffre : visée automatique, cadence et envoi de la direction.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Net = require(ReplicatedStorage.Shared.Net)
local Input = require(script.Parent.Parent.MiningModules.Input)
local Swing = require(script.Parent.Parent.MiningModules.Swing)
local Feel = require(script.Parent.Feel)
local Monsters = require(script.Parent.Monsters)

local player = Players.LocalPlayer

local BUFFER = 0.2 -- un clic un peu trop tôt n'est pas perdu

local Attack = {}

local nextSwing = 0
local wanted = -1
local turning = 0

local function flat(vector: Vector3): Vector3?
	local result = vector * Vector3.new(1, 0, 1)
	return if result.Magnitude > 0.05 then result.Unit else nil
end

-- Vers le monstre le plus proche à portée, sinon la caméra.
local function aim(root: BasePart): Vector3
	local target = Monsters.nearest(root.Position, Abyss.Swing.range)
	local direction = target and flat(target - root.Position)
	if not direction then
		local camera = Workspace.CurrentCamera
		direction = camera and flat(camera.CFrame.LookVector)
	end
	return direction or flat(root.CFrame.LookVector) or Vector3.new(0, 0, -1)
end

-- `haste` : niveau de l'amélioration « rapidite ».
function Attack.step(haste: number)
	local now = os.clock()
	if Input.intent() then
		wanted = now
		Input.consumeTap()
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not character or not humanoid or not root or not root:IsA("BasePart") then
		return
	end
	if turning > 0 and now >= turning then
		turning = 0
		humanoid.AutoRotate = true
	end
	if now < nextSwing or now - wanted > BUFFER or humanoid.Health <= 0 then
		return
	end
	wanted = -1
	local cooldown = Abyss.Swing.cooldown / (1 + 0.18 * haste) -- même formule que le serveur
	nextSwing = now + cooldown
	local direction = aim(root)
	humanoid.AutoRotate = false
	turning = now + 0.2
	root.CFrame = CFrame.lookAt(root.Position, root.Position + direction)
	Swing.play(character, cooldown)
	Feel.swung()
	Net.AbyssSwing:FireServer(direction)
end

function Attack.reset()
	wanted = -1
	if turning > 0 then
		turning = 0
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.AutoRotate = true
		end
	end
end

return Attack
