--!strict
-- Ce que le client sait du joueur local : corps actuel et améliorations.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)
local Net = require(ReplicatedStorage.Shared.Net)
local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)

local HUMAN_COOLDOWN = 0.5

local upgrades: { [string]: number } = {}

local Me = {}

function Me.species(): Types.Species?
	local id = Players.LocalPlayer:GetAttribute("Body")
	if type(id) == "string" then
		return Animals.ById[id]
	end
	return nil
end

function Me.tier(): number
	local species = Me.species()
	return if species then species.tier else 0
end

-- Caractéristiques du prochain tir, selon le corps.
function Me.shot(): (Types.ShotKind, number, number, number, number)
	local species = Me.species()
	local kind: Types.ShotKind = if species then species.shot else "simple"
	local range = Balance.Formulas.ghostRange(upgrades.portee or 0, if species then species.range else 1)
	local speed = Balance.Formulas.ghostSpeed(upgrades.vitesse or 0)
	local radius = Balance.Values.GHOST_RADIUS
	if kind == "large" then
		radius = Balance.Values.LARGE_RADIUS
	elseif kind == "explosif" then
		radius = Balance.Values.EXPLOSIVE_RADIUS
	end
	local cooldown = if species then species.cooldown else HUMAN_COOLDOWN
	return kind, range, speed, radius, cooldown
end

local function apply(state: any)
	if type(state) == "table" and type(state.upgrades) == "table" then
		upgrades = state.upgrades
	end
end

function Me.start()
	Net.State.OnClientEvent:Connect(apply)
	task.spawn(function()
		local ok, state = pcall(function()
			return Net.GetState:InvokeServer()
		end)
		if ok and state and next(upgrades) == nil then
			apply(state)
		end
	end)
end

return Me
