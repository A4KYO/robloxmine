--!strict
-- Contenu d'un étage : salle, monstres, coffres, éboulement et fin d'étage.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Rules = require(script.Parent.Parent.Logic.AbyssRules)
local Arena = require(script.Parent.Arena)
local Combat = require(script.Parent.Combat)
local Core = require(script.Parent.Core)
local Monsters = require(script.Parent.Monsters)
local Party = require(script.Parent.Party)

local ROCK_DAMAGE = 18
local ROCK_RADIUS = 7
local ROCK_WINDUP = 1.1

local Floors = {}

local function room(id: string)
	for _, info in Abyss.Rooms do
		if info.id == id then
			return info
		end
	end
	return { id = "boss", name = "Antre du Roi Golem", goal = "Terrasse le Roi Golem", weight = 0, time = 0 }
end

local function count(run: Core.Run): number
	local total = 0
	for _ in run.members do
		total += 1
	end
	return total
end
Floors.party = count

local function fill(run: Core.Run)
	local party = count(run)
	if run.room == "tresor" then
		-- Les coffres valent jusqu'à deux fois la part « monstres » d'un étage.
		local share = Rules.killShare(run.value, Abyss.Chests) * 2
		for _ = 1, Abyss.Chests do
			local health = 1 + math.floor(run.rng:NextNumber(0, 2.99))
			Monsters.spawn(run, "coffre", Monsters.freeSpot(run), health, share)
		end
	elseif run.room ~= "eboulement" then
		local kinds = Rules.composition(run.floor, party, run.room == "boss", Core.rand(run))
		for _, kind in kinds do
			local share = Rules.killShare(run.value, #kinds)
			Monsters.spawn(run, kind, Monsters.freeSpot(run), Rules.health(kind, run.floor, party), share)
		end
	end
end

function Floors.spawnPoint(run: Core.Run, index: number): CFrame
	local pos = run.center + Vector3.new((index - 3.5) * 4, 3.5, 30)
	return CFrame.lookAt(pos, pos - Vector3.new(0, 0, 1))
end

function Floors.clear(run: Core.Run)
	for _, monster in table.clone(run.monsters) do
		Monsters.remove(run, monster)
	end
	table.clear(run.warns)
end

-- Passe à l'étage suivant.
function Floors.start(run: Core.Run)
	Floors.clear(run)
	run.floor += 1
	run.room = Rules.room(run.floor, run.room, Core.rand(run))
	run.biome = (run.floor - 1) // Abyss.BossEvery % #Abyss.Biomes + 1
	run.value = Rules.value(run.floor)
	run.phase = "play"

	local old = run.arena
	local parent = (Workspace:FindFirstChild("IleMiniere") :: Instance):FindFirstChild("Abyss") :: Instance
	run.arena, run.pillars = Arena.build(parent, run.id, run.center, run.biome, run.rng)
	if old then
		old:Destroy()
	end

	local info = room(run.room)
	local now = Core.now()
	run.graceUntil = now + 2
	run.nextRock = now + 2
	run.endsAt = if info.time > 0 then now + info.time else 0
	fill(run)

	local index = 0
	for player, member in run.members do
		index += 1
		member.choice = ""
		member.offers = {}
		member.shield = Rules.level(member.perks, "bouclier")
		if run.floor > 1 then
			Party.heal(member, Abyss.HealPerFloor)
		end
		Party.teleport(player, Floors.spawnPoint(run, index))
	end
	Core.fx(run, "Floor", { floor = run.floor, name = info.name, goal = info.goal, boss = run.room == "boss" })
end

-- Vagues de rochers de plus en plus denses.
function Floors.rocks(run: Core.Run, targets: { Vector3 }, now: number)
	if run.room ~= "eboulement" or now < run.nextRock or now + ROCK_WINDUP > run.endsAt then
		return
	end
	local progress = math.clamp(1 - (run.endsAt - now) / room("eboulement").time, 0, 1)
	run.nextRock = now + 1.6 - progress
	local damage = Rules.scaledDamage(ROCK_DAMAGE, run.floor)
	for _, pos in targets do
		Core.warn(run, Vector3.new(pos.X, run.center.Y, pos.Z), ROCK_RADIUS, ROCK_WINDUP, damage, Vector3.new(pos.X, run.center.Y + 27, pos.Z))
	end
	for _ = 1, 3 + math.floor(progress * 9) do
		local angle = run.rng:NextNumber(0, 2 * math.pi)
		local distance = math.sqrt(run.rng:NextNumber()) * (Abyss.Radius - 4)
		local pos = run.center + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
		Core.warn(run, pos, ROCK_RADIUS, ROCK_WINDUP, damage, pos + Vector3.new(0, 27, 0))
	end
end

function Floors.done(run: Core.Run, now: number): boolean
	if run.room == "eboulement" then
		return now >= run.endsAt
	elseif run.room == "tresor" then
		return now >= run.endsAt or next(run.monsters) == nil
	end
	return next(run.monsters) == nil
end

-- Étage réussi : fin du butin et choix.
function Floors.finish(run: Core.Run, now: number)
	Floors.clear(run)
	run.phase = "choice"
	run.endsAt = now + Abyss.Choice
	-- L'éboulement n'a pas de monstres : toute la valeur tombe à la fin.
	local share = if run.room == "eboulement" then run.value else Rules.endShare(run.value)
	for _, member in run.members do
		Combat.addPot(member, share)
		member.offers = Rules.offers(member.perks, Core.rand(run))
		member.choice = ""
	end
end

return Floors
