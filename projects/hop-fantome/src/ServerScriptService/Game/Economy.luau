--!strict
-- Âmes, améliorations, état envoyé au client et classement.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Balance = require(ReplicatedStorage.Config.Balance)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Gain = require(script.Parent.Logic.Gain)
local Sessions = require(script.Parent.Sessions)

local Economy = {}

local lastBuy: { [Player]: number } = {}

function Economy.state(session: Sessions.Session): Types.PlayerState
	local profile = session.profile
	return {
		souls = profile.souls,
		bestChain = profile.bestChain,
		runs = profile.runs,
		crowns = profile.crowns,
		upgrades = table.clone(profile.upgrades),
		album = table.clone(profile.album),
		albumBonus = Gain.albumBonus(profile.album),
		saved = session.canSave,
	}
end

local function stat(folder: Instance, name: string): IntValue
	local value = folder:FindFirstChild(name)
	if not value then
		local created = Instance.new("IntValue")
		created.Name = name
		created.Parent = folder
		value = created
	end
	return value :: IntValue
end

-- Met à jour le classement et envoie l'état au client.
function Economy.push(session: Sessions.Session)
	local player = session.player
	if not session.loaded or player.Parent == nil then
		return
	end
	local folder = player:FindFirstChild("leaderstats")
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "leaderstats"
		created.Parent = player
		folder = created
	end
	stat(folder :: Instance, "Record").Value = session.profile.bestChain
	stat(folder :: Instance, "Couronnes").Value = session.profile.crowns
	stat(folder :: Instance, "Âmes").Value = session.profile.souls
	Net.State:FireClient(player, Economy.state(session))
end

local function buy(player: Player, id: unknown): (boolean, string)
	local session = Sessions.get(player)
	if not session or not session.loaded then
		return false, "Chargement en cours..."
	end
	if type(id) ~= "string" or not Balance.UpgradeById[id] then
		return false, "Amélioration inconnue."
	end
	local now = os.clock()
	if now - (lastBuy[player] or 0) < 0.15 then
		return false, "Doucement !"
	end
	lastBuy[player] = now
	local upgradeId = id :: Types.UpgradeId
	local level = session.profile.upgrades[upgradeId] or 0
	local cost = Balance.Formulas.upgradeCost(id, level)
	if not cost then
		return false, "Niveau maximum atteint."
	end
	if session.profile.souls < cost then
		return false, "Pas assez d'âmes."
	end
	session.profile.souls -= cost
	session.profile.upgrades[upgradeId] = level + 1
	if upgradeId == "coeur" and not session.run then
		player:SetAttribute("Hearts", level + 1)
	end
	Economy.push(session)
	return true, "Amélioration achetée !"
end

function Economy.start()
	Net.BuyUpgrade.OnServerInvoke = buy
	Net.GetState.OnServerInvoke = function(player: Player): Types.PlayerState?
		local session = Sessions.get(player)
		return if session and session.loaded then Economy.state(session) else nil
	end
end

function Economy.forget(player: Player)
	lastBuy[player] = nil
end

return Economy
