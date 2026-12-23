--!strict
-- Câblage du serveur : démarre les modules et relie les événements.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
require(ReplicatedStorage.Shared.Net) -- crée les remotes avant tout le reste

local Game = script.Parent.Game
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
Shots.start(map)
Profiles.start()

RunService.Heartbeat:Connect(function(dt: number)
	Herd.step(dt)
	Shots.step()
	Runs.step()
	Bodies.step(dt, Players:GetPlayers())
end)
