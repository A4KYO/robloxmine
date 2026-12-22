--!strict
-- Détection par position (vente, bouton, collecteur, chute). Une action par passage sur une plateforme.

local Islands = require(script.Parent.Islands)
local Sessions = require(script.Parent.Sessions)
local StateSync = require(script.Parent.StateSync)
local Rules = require(script.Parent.Logic.EconomyRules)
local Layout = require(script.Parent.Logic.Layout)

local REARM_DELAY = 0.4

local Pads = {}

type Latch = { inside: boolean, left: number }
local latches: { [Player]: { [string]: Latch } } = {}

local function isOn(root: BasePart, pad: BasePart): boolean
	local offset = pad.CFrame:PointToObjectSpace(root.Position)
	return math.abs(offset.X) <= pad.Size.X / 2
		and math.abs(offset.Z) <= pad.Size.Z / 2
		and offset.Y > 0
		and offset.Y < 14 -- un saut sur place ne compte pas comme une sortie
end

-- Vrai une seule fois à chaque nouvelle entrée sur la plateforme.
local function entered(player: Player, name: string, inside: boolean): boolean
	local perPlayer = latches[player]
	if not perPlayer then
		perPlayer = {}
		latches[player] = perPlayer
	end
	local latch = perPlayer[name]
	if not latch then
		latch = { inside = false, left = 0 }
		perPlayer[name] = latch
	end
	local now = os.clock()
	if inside then
		local fresh = not latch.inside and now - latch.left >= REARM_DELAY
		latch.inside = true
		return fresh
	end
	if latch.inside then
		latch.inside = false
		latch.left = now
	end
	return false
end

local function rescue(root: BasePart, character: Model, island: Islands.Island)
	root.Anchored = true
	character:PivotTo(island.spawn.CFrame * CFrame.new(0, 4, 0))
	task.delay(0.2, function()
		root.Anchored = false
	end)
end

local function step(session: Sessions.Session, sellPad: BasePart)
	local player = session.player
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if player:GetAttribute("InAbyss") or not character or not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return
	end
	if root.Position.Y < Layout.VoidY then
		rescue(root, character, session.island)
		return
	end

	local profile = session.profile
	if entered(player, "sell", isOn(root, sellPad)) then
		if Rules.bagCount(profile) > 0 then
			local gain = Rules.sell(profile, session.friends)
			Sessions.notice(session, "success", `Vendu ! +{Rules.format(gain)} Pièces`)
		else
			Sessions.notice(session, "info", "Ton sac est vide : va miner des cristaux !")
		end
		StateSync.leaderstats(session)
	end

	local island = session.island
	if entered(player, "collector", isOn(root, island.collector)) and profile.collector >= 1 then
		local amount = Rules.collect(profile)
		Sessions.notice(session, "success", `Collecteur : +{Rules.format(amount)} Pièces`)
		StateSync.leaderstats(session)
	end

	if entered(player, "button", isOn(root, island.button)) then
		local ok, message = Rules.buyBuilding(profile)
		if ok then
			Islands.setBuildings(island, profile.buildings, true)
			StateSync.leaderstats(session)
		end
		Sessions.notice(session, if ok then "success" else "error", message)
	end
end

function Pads.step(sellPad: BasePart)
	for _, session in Sessions.all do
		step(session, sellPad)
	end
end

function Pads.forget(player: Player)
	latches[player] = nil
end

return Pads
