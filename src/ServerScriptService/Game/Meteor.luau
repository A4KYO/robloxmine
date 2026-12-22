--!strict
-- Météorite de la mine commune : tout le monde la casse, la prime est partagée selon les dégâts.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Economy = require(ReplicatedStorage.Config.Economy)
local Net = require(ReplicatedStorage.Shared.Net)
local Crystals = require(script.Parent.Crystals)
local Sessions = require(script.Parent.Sessions)
local StateSync = require(script.Parent.StateSync)
local Rules = require(script.Parent.Logic.AbyssRules)
local Format = require(script.Parent.Logic.EconomyRules)
local Layout = require(script.Parent.Logic.Layout)

local MIN_SHARE = 0.25 -- prime minimale, en part de Meteor.value
local DISTANCE = 42
local ANGLES = { 54, 126, 198, 342 } -- entre les zones (270 = portail)

local Meteor = {}

local nextAt = 0
local position = Vector3.zero
local landsAt = 0
local expiresAt = 0
local remove: (() -> ())? = nil

-- Vie : health × facteur de groupe coups « moyens », soit une durée indépendante des pioches.
local function health(): number
	local present, all = {}, {}
	for player, session in Sessions.all do
		local pickaxe = Economy.Pickaxes[session.profile.pickaxe]
		local power = pickaxe.damage * 0.5 / pickaxe.cooldown
		table.insert(all, power)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") and not player:GetAttribute("InAbyss") then
			if Vector3.new(root.Position.X, 0, root.Position.Z).Magnitude <= Layout.MineRadius then
				table.insert(present, power)
			end
		end
	end
	local list = if #present > 0 then present else all
	local total = 0
	for _, power in list do
		total += power
	end
	local average = if #list > 0 then total / #list else 0.5
	local factor = 1 + Abyss.Meteor.partyHealth * math.max(#list - 1, 0)
	return math.ceil(Abyss.Meteor.health * factor * average)
end

local function broken(damage: { [number]: number })
	remove = nil
	expiresAt = 0
	local total, count = 0, 0
	for _, amount in damage do
		total += amount
		count += 1
	end
	for userId, amount in damage do
		local player = Players:GetPlayerByUserId(userId)
		local session = player and Sessions.get(player)
		if player and session and total > 0 then
			local share = math.max(amount / total * count, MIN_SHARE)
			local profile = session.profile
			local coins = Rules.gain(Abyss.Meteor.value * share, profile.rebirths, session.friends, profile.relics)
			profile.coins += coins
			StateSync.leaderstats(session)
			Sessions.notice(session, "success", `Météorite détruite : +{Format.format(coins)} Pièces !`)
			Net.AbyssFx:FireClient(player, "MeteorEnd", { pos = position, coins = coins })
		end
	end
end

-- Appelé par la boucle à 10 Hz.
function Meteor.step()
	local now = Workspace:GetServerTimeNow()
	if nextAt == 0 then
		nextAt = now + Abyss.Meteor.interval
	end
	if landsAt > 0 and now >= landsAt then
		landsAt = 0
		expiresAt = now + Abyss.Meteor.duration
		remove = Crystals.addMeteor(position, health(), broken)
	elseif remove and now >= expiresAt then
		remove()
		remove = nil
		Net.AbyssFx:FireAllClients("MeteorEnd", { pos = position, coins = 0 })
	elseif now >= nextAt and not remove and landsAt == 0 then
		nextAt = now + Abyss.Meteor.interval
		if next(Sessions.all) then
			local angle = math.rad(ANGLES[math.random(#ANGLES)])
			position = Vector3.new(math.cos(angle) * DISTANCE, Layout.GroundY, math.sin(angle) * DISTANCE)
			landsAt = now + Abyss.Meteor.warning
			Net.AbyssFx:FireAllClients("Meteor", { pos = position, lands = landsAt })
		end
	end
end

return Meteor
