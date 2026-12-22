--!strict
-- Expéditions : départ, étages, choix, récompenses et nettoyage.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Sessions = require(script.Parent.Parent.Sessions)
local Rules = require(script.Parent.Parent.Logic.AbyssRules)
local Combat = require(script.Parent.Combat)
local Core = require(script.Parent.Core)
local Floors = require(script.Parent.Floors)
local Life = require(script.Parent.Life)
local Monsters = require(script.Parent.Monsters)
local Party = require(script.Parent.Party)
local Portal = require(script.Parent.Portal)
local Report = require(script.Parent.Report)

local Runs = {}

Runs.all = Life.all

local MAX_LAG = 0.2 -- retard réseau compensé pour les esquives

local lastStep = 0

local function pickPerk(member: Core.Member, index: number)
	local id = member.offers[index]
	if not id then
		return
	end
	member.perks[id] = Rules.level(member.perks, id) + 1
	member.offers = {}
	if id == "coeur" then
		Party.heal(member, 30)
	else
		Party.apply(member)
	end
end

-- Descend dès que tous les présents ont décidé.
local function tryDescend(run: Core.Run)
	if run.phase ~= "choice" or next(run.members) == nil then
		return
	end
	for _, member in run.members do
		if member.choice ~= "Descend" then
			return
		end
	end
	for _, member in run.members do
		if #member.offers > 0 then
			pickPerk(member, math.floor(run.rng:NextNumber(0, #member.offers - 0.001)) + 1)
		end
	end
	Floors.start(run)
end

local function choose(player: Player, what: unknown, index: unknown)
	local run, member = Life.find(player)
	if not run or not member or run.phase ~= "choice" or not Party.alive(member) then
		return
	end
	if what == "Perk" and type(index) == "number" and index == math.floor(index) then
		pickPerk(member, index)
	elseif what == "Descend" then
		member.choice = "Descend"
		tryDescend(run)
	elseif what == "Leave" then
		Life.finish(run, member, "win")
		tryDescend(run)
	end
end

local function step(run: Core.Run, now: number, dt: number)
	for _, member in table.clone(run.members) do
		if not Party.alive(member) then
			Life.finish(run, member, "fall")
		end
	end
	if next(run.members) == nil then
		return
	end
	if run.phase == "choice" then
		if now >= run.endsAt then
			for _, member in table.clone(run.members) do
				if member.choice == "" then
					Life.finish(run, member, "win")
				end
			end
		end
		tryDescend(run)
	else
		local targets = {}
		for _, member in run.members do
			local root = Core.root(member)
			if root then
				table.insert(targets, root.Position)
			end
		end
		Monsters.step(run, targets, dt, now, Floors.party(run))
		Floors.rocks(run, targets, now)
		for index = #run.warns, 1, -1 do
			local warn = run.warns[index]
			if warn and now >= warn.lands then
				-- La position reçue a le retard du réseau : chacun est jugé quand elle correspond à l'impact.
				if now >= warn.lands + MAX_LAG then
					table.remove(run.warns, index)
				end
				for player, member in table.clone(run.members) do
					if warn.judged[player] or now < warn.lands + math.min(player:GetNetworkPing(), MAX_LAG) then
						continue
					end
					warn.judged[player] = true
					local root = Core.root(member)
					if root and Core.flat(root.Position, warn.pos) <= warn.radius and Party.hurt(run, member, warn.damage) then
						Life.finish(run, member, "fall")
					end
				end
			end
		end
		if next(run.members) and Floors.done(run, now) then
			Floors.finish(run, now)
		end
	end
	for _, member in run.members do
		Party.apply(member)
		Report.send(run, member)
	end
end

local function guard(run: Core.Run, action: () -> ())
	local ok = xpcall(action, function(message)
		warn("[Gouffre] " .. tostring(message) .. "\n" .. debug.traceback())
	end)
	if not ok then
		Life.close(run)
	end
end

-- Appelé 10 fois par seconde.
function Runs.step()
	local now = Core.now()
	local dt = math.clamp(now - lastStep, 0, 0.25)
	lastStep = now
	local group = Portal.step(now)
	if group then
		local ok, message = pcall(Life.start, group)
		if not ok then
			warn("[Gouffre] départ : " .. tostring(message))
			for _, run in table.clone(Runs.all) do
				if run.floor == 0 or not run.arena then
					Life.close(run)
				end
			end
		end
	end
	for _, run in table.clone(Runs.all) do
		guard(run, function()
			step(run, now, dt)
		end)
	end
end

-- Départ du joueur : pendant un choix il remonte, en plein étage c'est une chute.
function Runs.forget(player: Player)
	local run, member = Life.find(player)
	if run and member then
		Life.finish(run, member, if run.phase == "choice" then "win" else "fall", true)
		tryDescend(run)
	end
	Party.forget(player)
end

function Runs.died(player: Player)
	local run, member = Life.find(player)
	if run and member then
		Life.finish(run, member, "fall")
		tryDescend(run)
	end
end

function Runs.closeAll()
	for _, run in table.clone(Runs.all) do
		Life.close(run)
	end
end

function Runs.goAbyss(session: Sessions.Session): (boolean, string)
	local player = session.player
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if Life.find(player) then
		return false, "Tu es déjà au Gouffre."
	end
	if not humanoid or humanoid.Health <= 0 then
		return false, "Attends de réapparaître."
	end
	Party.teleport(player, Portal.Beside)
	return true, "Voici le Gouffre : marche sur le disque violet !"
end

function Runs.setup(world: Instance)
	local arenas = Instance.new("Folder")
	arenas.Name = "Abyss"
	arenas.Parent = world
	local monsters = Instance.new("Folder")
	monsters.Name = "AbyssMonsters"
	monsters.Parent = ReplicatedStorage
	Life.monsterRoot = monsters
	Portal.build(world)
	Net.AbyssSwing.OnServerEvent:Connect(function(player: Player, direction: unknown)
		local run, member = Life.find(player)
		if run and member then
			guard(run, function()
				Combat.swing(run, member, direction)
			end)
		end
	end)
	Net.AbyssChoose.OnServerEvent:Connect(function(player: Player, what: unknown, index: unknown)
		local run = Life.find(player)
		if run then
			guard(run, function()
				choose(player, what, index)
			end)
		end
	end)
end

return Runs
