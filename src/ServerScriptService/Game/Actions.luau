--!strict
-- RemoteFunction Action : achats de boutique, Renaissance, récompense quotidienne.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Config.Economy)
local Runs = require(script.Parent.Abyss.Runs)
local Islands = require(script.Parent.Islands)
local Pickaxe = require(script.Parent.Pickaxe)
local Sessions = require(script.Parent.Sessions)
local StateSync = require(script.Parent.StateSync)
local Daily = require(script.Parent.Logic.Daily)
local Rules = require(script.Parent.Logic.EconomyRules)

local MIN_INTERVAL = 0.3

local Actions = {}

function Actions.equip(session: Sessions.Session)
	session.player:SetAttribute("PickaxeTier", session.profile.pickaxe)
	local character = session.player.Character
	if character then
		Pickaxe.equip(character, session.profile.pickaxe)
	end
end

local function claimDaily(session: Sessions.Session): (boolean, string)
	local profile = session.profile
	local today = Daily.day(os.time())
	local available, day = Daily.status(profile.streak, profile.lastDay, today, #Economy.Daily)
	if not available then
		return false, "Reviens demain pour ta prochaine récompense !"
	end
	local reward = Economy.Daily[day]
	profile.coins += reward
	profile.streak = day
	profile.lastDay = today
	return true, `Jour {day} : +{Rules.format(reward)} Pièces !`
end

local handlers: { [string]: (Sessions.Session) -> (boolean, string) } = {
	BuyPickaxe = function(session)
		local ok, message = Rules.buyPickaxe(session.profile)
		if ok then
			Actions.equip(session)
		end
		return ok, message
	end,
	BuyBackpack = function(session)
		return Rules.buyBackpack(session.profile)
	end,
	Rebirth = function(session)
		local ok, message = Rules.rebirth(session.profile)
		if ok then
			Actions.equip(session)
			Islands.setBuildings(session.island, 0, false)
		end
		return ok, message
	end,
	ClaimDaily = claimDaily,
	GoAbyss = Runs.goAbyss,
}

function Actions.invoke(player: Player, action: unknown): (boolean, string)
	local session = Sessions.get(player)
	if not session then
		return false, "Ton île est encore en préparation."
	end
	if type(action) ~= "string" or not handlers[action] then
		return false, "Action inconnue."
	end
	if player:GetAttribute("InAbyss") == true then
		return false, "Termine d'abord ton expédition."
	end
	local now = os.clock()
	if now < session.nextAction then
		return false, "Doucement ! Réessaie dans un instant."
	end
	session.nextAction = now + MIN_INTERVAL
	local ok, message = handlers[action](session)
	StateSync.leaderstats(session)
	return ok, message
end

return Actions
