--!strict
-- État affiché par le client, leaderstats et panneaux d'île.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")

local Economy = require(ReplicatedStorage.Config.Economy)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Islands = require(script.Parent.Islands)
local Sessions = require(script.Parent.Sessions)
local Daily = require(script.Parent.Logic.Daily)
local Rules = require(script.Parent.Logic.EconomyRules)

local StateSync = {}

function StateSync.state(session: Sessions.Session): Types.PlayerState
	local profile = session.profile
	local available, day = Daily.status(profile.streak, profile.lastDay, Daily.day(os.time()), #Economy.Daily)
	return {
		coins = math.floor(profile.coins),
		rebirths = profile.rebirths,
		pickaxe = profile.pickaxe,
		backpack = profile.backpack,
		bag = table.clone(profile.bag),
		bagCount = Rules.bagCount(profile),
		bagCapacity = Rules.capacity(profile),
		buildings = profile.buildings,
		incomePerSecond = Rules.income(profile, session.friends),
		collector = math.floor(profile.collector),
		multiplier = Economy.multiplier(profile.rebirths, session.friends),
		friends = session.friends,
		rebirthCost = Economy.rebirthCost(profile.rebirths),
		dailyStreak = day,
		dailyAvailable = available,
		depthRecord = profile.record,
		relics = table.clone(profile.relics),
		saveEnabled = session.saveEnabled,
	}
end

local function setStat(folder: Instance, name: string, value: number)
	local stat = folder:FindFirstChild(name)
	if not stat then
		local created = Instance.new("IntValue")
		created.Name = name
		created.Parent = folder
		stat = created
	end
	(stat :: IntValue).Value = math.floor(value)
end

function StateSync.leaderstats(session: Sessions.Session)
	local folder = session.player:FindFirstChild("leaderstats")
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "leaderstats"
		created.Parent = session.player
		folder = created
	end
	setStat(folder :: Instance, "Pièces", session.profile.coins)
	setStat(folder :: Instance, "Renaissances", session.profile.rebirths)
	setStat(folder :: Instance, "Étage max", session.profile.record)
end

-- N'envoie que si quelque chose a changé ; appeler au plus 4 fois par seconde.
function StateSync.push(session: Sessions.Session)
	local state = StateSync.state(session)
	-- L'ordre des clés d'une même table reste stable : une différence = un envoi.
	local signature = HttpService:JSONEncode(state)
	if signature == session.lastState then
		return
	end
	session.lastState = signature
	StateSync.leaderstats(session)
	Islands.setCollector(session.island, state.collector)
	Net.StateUpdate:FireClient(session.player, state)
end

return StateSync
