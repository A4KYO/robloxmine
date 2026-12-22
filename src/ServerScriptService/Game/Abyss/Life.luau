--!strict
-- Vie d'une expédition : départ d'un groupe, sortie d'un joueur (récompense) et fermeture.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Net = require(ReplicatedStorage.Shared.Net)
local Sessions = require(script.Parent.Parent.Sessions)
local StateSync = require(script.Parent.Parent.StateSync)
local Rules = require(script.Parent.Parent.Logic.AbyssRules)
local Format = require(script.Parent.Parent.Logic.EconomyRules)
local Core = require(script.Parent.Core)
local Floors = require(script.Parent.Floors)
local Party = require(script.Parent.Party)
local Portal = require(script.Parent.Portal)

local Life = {}

Life.all = {} :: { [number]: Core.Run } -- par emplacement
Life.monsterRoot = nil :: Folder?

local FALL_DELAY = 2.5 -- la salle reste le temps que le joueur tombé réapparaisse

local runCount = 0
local busy: { [number]: boolean } = {} -- emplacements dont la salle existe encore

function Life.find(player: Player): (Core.Run?, Core.Member?)
	for _, run in Life.all do
		local member = run.members[player]
		if member then
			return run, member
		end
	end
	return nil, nil
end

function Life.destroy(run: Core.Run)
	Life.all[run.slot] = nil
	run.folder:Destroy()
	local arena = run.arena
	run.arena = nil
	if arena then
		busy[run.slot] = true
		task.delay(FALL_DELAY, function()
			arena:Destroy()
			busy[run.slot] = nil
		end)
	end
end

-- Fin d'expédition d'un joueur. Il est retiré d'abord : aucune double récompense possible.
function Life.finish(run: Core.Run, member: Core.Member, result: "win" | "fall", gone: boolean?)
	local player = member.player
	if run.members[player] ~= member then
		return
	end
	run.members[player] = nil
	local session = member.session
	local profile = session.profile
	local cleared = if run.phase == "choice" then run.floor else run.floor - 1
	local pot = if result == "win" then member.pot else Rules.fallPot(member.pot, profile.relics)
	local coins = Rules.gain(pot, profile.rebirths, session.friends, profile.relics)
	profile.coins += coins
	local brought = {}
	if result == "win" then
		for _, id in member.found do
			if not Rules.has(profile.relics, id) then
				table.insert(profile.relics, id)
				table.insert(brought, id)
			end
		end
		profile.record = math.max(profile.record, cleared)
	end
	Party.release(member, if result == "win" and not gone then Portal.Beside else nil)
	if not gone then
		Net.AbyssFx:FireClient(player, "End", { result = result, coins = coins, floor = run.floor, record = profile.record, relics = if result == "win" then brought else member.found })
		Net.AbyssState:FireClient(player, nil)
		StateSync.leaderstats(session)
		Sessions.notice(
			session,
			if result == "win" then "success" else "error",
			if result == "win" then `Tu remontes avec {Format.format(coins)} Pièces !` else `Chute ! Tu sauves {Format.format(coins)} Pièces.`
		)
		local humanoid = member.character:FindFirstChildOfClass("Humanoid")
		if result == "fall" and humanoid and player.Character == member.character then
			humanoid.Health = 0
		end
	end
	if next(run.members) == nil then
		Life.destroy(run)
	end
end

local function freeSlot(): number?
	for slot = 1, Abyss.MaxRuns do
		if not Life.all[slot] and not busy[slot] then
			return slot
		end
	end
	return nil
end

function Life.start(group: { Sessions.Session })
	local slot = freeSlot()
	if not slot then
		return
	end
	runCount += 1
	local folder = Instance.new("Folder")
	folder.Name = "r" .. runCount
	folder.Parent = Life.monsterRoot
	local run: Core.Run = {
		id = folder.Name, slot = slot, center = Vector3.new(2000 + 400 * slot, 100, 0),
		members = {}, floor = 0, room = "", phase = "play", endsAt = 0, biome = 1, value = 0,
		monsters = {}, warns = {}, pillars = {}, arena = nil, folder = folder,
		rng = Random.new(), nextId = 0, graceUntil = 0, nextRock = 0,
	}
	Life.all[slot] = run
	for _, session in group do
		local player = session.player
		local member: Core.Member = {
			player = player, session = session, character = player.Character :: Model,
			hp = 0, perks = {}, offers = {}, choice = "", pot = 0, found = {},
			shield = 0, phoenix = false, swings = 0, nextSwing = 0, safeUntil = 0, sent = "",
		}
		if Rules.has(session.profile.relics, "carte") then
			local offers = Rules.offers(member.perks, Core.rand(run))
			member.perks[offers[1]] = 1
		end
		member.hp = Party.maxHealth(member)
		run.members[player] = member
		player:SetAttribute("InAbyss", true)
		player.DevCameraOcclusionMode = Enum.DevCameraOcclusionMode.Invisicam -- les piliers ne poussent pas la caméra
		Party.apply(member)
	end
	Floors.start(run)
end

-- Ferme une expédition en rendant les joueurs avec leur butin (erreur, arrêt du serveur).
function Life.close(run: Core.Run)
	for _, member in table.clone(run.members) do
		local ok, message = pcall(Life.finish, run, member, "win", false)
		if not ok then
			warn("[Gouffre] fermeture : " .. tostring(message))
			run.members[member.player] = nil
			pcall(Party.release, member, Portal.Beside)
			pcall(Net.AbyssState.FireClient, Net.AbyssState, member.player, nil)
		end
	end
	Life.destroy(run)
end

return Life
