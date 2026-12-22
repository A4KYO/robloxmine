--!strict
-- Minage : cible, cadence, envoi au serveur et retours visuels.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Economy = require(ReplicatedStorage.Config.Economy)
local Net = require(ReplicatedStorage.Shared.Net)

local modules = script.Parent:WaitForChild("MiningModules")
local Animations = require(modules.Animations)
local Effects = require(modules.Effects)
local Input = require(modules.Input)
local Swing = require(modules.Swing)
local Targeting = require(modules.Targeting)

local player = Players.LocalPlayer

local nextHit = 0

Animations.start()

local function tier(): number
	local value = player:GetAttribute("PickaxeTier")
	return if type(value) == "number" then value else 1
end

local function targetFor(intent: Input.Intent): BasePart?
	if intent.mode == "gamepad" then
		local camera = Workspace.CurrentCamera
		if camera then
			local inset = game:GetService("GuiService"):GetGuiInset()
			local center = camera.ViewportSize / 2
			return Targeting.atScreen(center.X - inset.X, center.Y - inset.Y) or Targeting.nearest(tier())
		end
		return nil
	end
	return Targeting.atScreen(intent.x, intent.y)
end

local function allowed(node: BasePart): boolean
	local required = node:GetAttribute("Tier")
	return type(required) == "number" and tier() >= required
end

local function swingAt(node: BasePart)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return
	end
	local cooldown = Economy.Pickaxes[tier()].cooldown
	nextHit = os.clock() + cooldown
	Swing.play(character, cooldown)
	Net.MineHit:FireServer(node)
	if allowed(node) then
		Effects.hit(node)
	end
end

-- Éclats à la destruction d'un cristal proche.
local function watch(model: Instance)
	task.spawn(function()
		local node = model:WaitForChild("Node", 30)
		if node and node:IsA("BasePart") then
			node:GetAttributeChangedSignal("Alive"):Connect(function()
				if node:GetAttribute("Alive") == false then
					Effects.broke(node)
				end
			end)
		end
	end)
end

Targeting.folder.ChildAdded:Connect(watch)
for _, model in Targeting.folder:GetChildren() do
	watch(model)
end

RunService.RenderStepped:Connect(function()
	-- Au Gouffre, c'est Abyss.client qui lit les entrées.
	if player:GetAttribute("InAbyss") == true then
		Effects.target(nil, false)
		return
	end
	local intent = Input.intent()
	local node: BasePart? = nil
	if intent then
		node = targetFor(intent)
		if os.clock() >= nextHit then
			if node then
				swingAt(node)
			end
			Input.consumeTap()
		end
	end
	if not node then
		local hover = Input.hover()
		if hover then
			node = Targeting.atScreen(hover.X, hover.Y)
		else
			node = Targeting.nearest(tier())
		end
	end
	Effects.target(node, node ~= nil and allowed(node))
end)
