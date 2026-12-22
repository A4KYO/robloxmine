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
local PlayerPoses = require(script.Parent.PlayerPoses)
local Slash = require(script.Parent.Slash)

local player = Players.LocalPlayer

local BUFFER = 0.2 -- un clic un peu trop tôt n'est pas perdu
local COMBO_RESET = 0.9
local STEP = 1.4 -- petit pas vers la cible, en studs
local STEP_TIME = 0.09
local KEEP = 4.5 -- on ne colle pas le monstre

local Attack = {}

local nextSwing = 0
local wanted = -1
local turning = 0
local combo = 0
local lastSwing = 0
local advance: { direction: Vector3, left: number, speed: number }? = nil
local lastStep = 0

local function flat(vector: Vector3): Vector3?
	local result = vector * Vector3.new(1, 0, 1)
	return if result.Magnitude > 0.05 then result.Unit else nil
end

-- Vers le monstre le plus proche à portée, sinon la caméra.
local function aim(root: BasePart): (Vector3, number)
	local target = Monsters.nearest(root.Position, Abyss.Swing.range)
	local direction = target and flat(target - root.Position)
	if not direction then
		local camera = Workspace.CurrentCamera
		direction = camera and flat(camera.CFrame.LookVector)
	end
	local room = if target then ((target - root.Position) * Vector3.new(1, 0, 1)).Magnitude - KEEP else 0
	return direction or flat(root.CFrame.LookVector) or Vector3.new(0, 0, -1), room
end

-- Raccourcit le pas devant un mur.
local function clear(character: Model, root: BasePart, direction: Vector3, length: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.RespectCanCollide = true
	local hit = Workspace:Raycast(root.Position, direction * (length + 1.5), params)
	return if hit then math.max(0, math.min(length, hit.Distance - 1.5)) else length
end

local function move(root: BasePart, dt: number)
	local current = advance
	if not current then
		return
	end
	local travel = math.min(current.left, current.speed * dt)
	root.CFrame += current.direction * travel
	current.left -= travel
	if current.left <= 0.001 then
		advance = nil
	end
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
	move(root, math.min(now - lastStep, 0.05))
	lastStep = now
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
	local direction, room = aim(root)
	humanoid.AutoRotate = false
	turning = now + 0.2
	root.CFrame = CFrame.lookAt(root.Position, root.Position + direction)
	combo = if now - lastSwing > COMBO_RESET then 1 else combo % 3 + 1
	lastSwing = now
	local length = Swing.length(cooldown)
	Swing.play(character, cooldown, combo)
	Slash.play(character, direction, combo, length * Swing.impact[combo], length)
	Feel.swung()
	Net.AbyssSwing:FireServer(direction)
	-- Le pas suit l'envoi ; il est trop court pour changer la portée de façon sensible.
	local travel = math.min(STEP, room)
	if travel > 0.1 and humanoid.MoveDirection.Magnitude < 0.1 then
		travel = clear(character, root, direction, travel)
		if travel > 0.1 then
			advance = { direction = direction, left = travel, speed = travel / STEP_TIME }
		end
	end
end

-- Hors du combat (choix, fin d'étage) : le personnage se tourne à nouveau librement.
function Attack.release()
	advance = nil
	if turning > 0 then
		turning = 0
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid.AutoRotate = true
		end
	end
end

function Attack.reset()
	wanted = -1
	combo = 0
	PlayerPoses.stop(player.Character)
	Slash.clear()
	Attack.release()
end

return Attack
