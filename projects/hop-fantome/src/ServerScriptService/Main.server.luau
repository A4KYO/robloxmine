--!strict
-- Câblage du serveur : démarre les modules et relie les événements.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
require(ReplicatedStorage.Shared.Net) -- crée les remotes avant tout le reste

local Game = script.Parent.Game
local Bases = require(Game.Bases)
local Bodies = require(Game.Bodies)
local Economy = require(Game.Economy)
local Herd = require(Game.Herd)
local Chain = require(Game.Logic.Chain)
local Moon = require(Game.Moon)
local Profiles = require(Game.Profiles)
local Runs = require(Game.Runs)
local Sessions = require(Game.Sessions)
local Shots = require(Game.Shots)
local World = require(Game.World)

Players.RespawnTime = 1.5

-- Modèles importés à la main dans Studio : rangés dans ReplicatedStorage, où qu'ils soient tombés.
if not ReplicatedStorage:FindFirstChild("HopModeles") then
	local sample = workspace:FindFirstChild("souris__body__peint", true)
	local import = sample and sample.Parent
	while import and import ~= workspace and import.Parent ~= workspace do
		import = import.Parent
	end
	local folder = Instance.new("Folder")
	folder.Name = "HopModeles"
	if import == workspace then
		for _, child in workspace:GetChildren() do
			if child:IsA("MeshPart") and string.find(child.Name, "__", 1, true) then
				child.Parent = folder
			end
		end
	elseif import then
		import.Parent = folder
	end
	if import then
		folder.Parent = ReplicatedStorage
	end
end

local map, spots = World.build()
Herd.start(spots, function()
	local levels: { number } = {}
	for _, session in Sessions.all() do
		table.insert(levels, session.profile.upgrades.chance or 0)
	end
	return Chain.luck(levels, Moon.isActive())
end)
Moon.start()
Economy.start()
Bases.start()
Shots.start(map)
Profiles.start()

RunService.Heartbeat:Connect(function(dt: number)
	Herd.step(dt)
	Shots.step()
	Runs.step()
	Bodies.step(dt, Players:GetPlayers())
	Bases.step(dt)
end)
