--!strict
-- Troupeau sauvage : uniquement des données, diffusées par Net.Herd.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local Zones = require(ReplicatedStorage.Config.Zones)
local Motion = require(ReplicatedStorage.Shared.Motion)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Layout = require(script.Parent.Logic.Layout)
local Wander = require(script.Parent.Logic.Wander)

local Herd = {}

local BATCH = 0.15

export type Animal = {
	state: Types.AnimalState,
	species: Types.Species,
	zone: Zones.Zone,
	restUntil: number,
}

local animals: { [number]: Animal } = {}
local dirty: { [number]: boolean } = {}
local removed: { number } = {}
local nextId = 0
local sinceBatch = 0
local obstacles: { Wander.Obstacle } = {}
local getLuck: () -> number = function()
	return 1
end
local random = Random.new()

local function rng(): number
	return random:NextNumber()
end

local function add(species: Types.Species, zone: Zones.Zone)
	nextId += 1
	local now = workspace:GetServerTimeNow()
	local point = Wander.spawnPoint(rng, zone, species.altitude, obstacles)
	animals[nextId] = {
		species = species,
		zone = zone,
		restUntil = now + rng() * 2,
		state = {
			id = nextId,
			species = species.id,
			variant = Wander.rollVariant(rng, getLuck()),
			leg = { from = point, to = point, t0 = now, t1 = now },
			frozenUntil = 0,
		},
	}
	dirty[nextId] = true
end

function Herd.all(): { [number]: Animal }
	return animals
end

function Herd.get(id: number): Animal?
	return animals[id]
end

function Herd.position(animal: Animal, now: number): Vector3
	return Motion.position(animal.state.leg, now)
end

function Herd.scale(animal: Animal): number
	local variant = Balance.VariantById[animal.state.variant]
	return if variant then variant.scale else 1
end

-- Retire un animal possédé ; un autre de la même espèce revient dans sa zone.
function Herd.take(id: number)
	local animal = animals[id]
	if not animal then
		return
	end
	animals[id] = nil
	dirty[id] = nil
	table.insert(removed, id)
	task.delay(Balance.Values.RESPAWN_TIME, add, animal.species, animal.zone)
end

function Herd.freeze(center: Vector3, radius: number, duration: number)
	local now = workspace:GetServerTimeNow()
	for id, animal in animals do
		local offset = Herd.position(animal, now) - center
		if Vector3.new(offset.X, 0, offset.Z).Magnitude <= radius then
			animal.state.leg = Wander.stopLeg(animal.state.leg, now)
			animal.state.frozenUntil = now + duration
			animal.restUntil = now + duration
			dirty[id] = true
		end
	end
end

-- Les animaux proches s'enfuient.
function Herd.scare(center: Vector3)
	local now = workspace:GetServerTimeNow()
	for id, animal in animals do
		if animal.state.frozenUntil > 0 then
			continue
		end
		local from = Herd.position(animal, now)
		if Vector3.new(from.X - center.X, 0, from.Z - center.Z).Magnitude > Balance.Values.SCARE_RADIUS then
			continue
		end
		local leg = Wander.fleeLeg(animal.zone, from, center, animal.species.wander * Balance.Values.SCARE_SPEED, now, obstacles)
		if leg then
			animal.state.leg = leg
			animal.restUntil = leg.t1
			dirty[id] = true
		end
	end
end

-- Au moins `minimum` animaux présents sont rares (début de pleine lune).
function Herd.ensureRare(minimum: number)
	local normals: { number } = {}
	local rare = 0
	for id, animal in animals do
		if animal.state.variant == "normal" then
			table.insert(normals, id)
		else
			rare += 1
		end
	end
	while rare < minimum and #normals > 0 do
		local id = table.remove(normals, random:NextInteger(1, #normals)) :: number
		animals[id].state.variant = Wander.rollRare(rng)
		dirty[id] = true
		rare += 1
	end
end

local function flush()
	local upsert: { Types.AnimalState } = {}
	for id in dirty do
		local animal = animals[id]
		if animal then
			table.insert(upsert, animal.state)
		end
	end
	if #upsert == 0 and #removed == 0 then
		return
	end
	local update: Types.HerdUpdate = { upsert = upsert, remove = removed }
	Net.Herd:FireAllClients(update)
	dirty = {}
	removed = {}
end

function Herd.step(dt: number)
	local now = workspace:GetServerTimeNow()
	for id, animal in animals do
		local state = animal.state
		if state.frozenUntil > 0 and now >= state.frozenUntil then
			state.frozenUntil = 0
			dirty[id] = true
		end
		-- restUntil = fin de la pause qui suit le trajet en cours
		if state.frozenUntil == 0 and now >= animal.restUntil then
			local from = Motion.position(state.leg, now)
			state.leg = Wander.nextLeg(rng, animal.zone, from, animal.species.wander, now, obstacles)
			local pause = if animal.species.altitude > 0 then 0 else 0.5 + rng() * 2.5
			animal.restUntil = state.leg.t1 + pause
			dirty[id] = true
		end
	end
	sinceBatch += dt
	if sinceBatch >= BATCH then
		sinceBatch = 0
		flush()
	end
end

function Herd.start(spots: { Layout.Spot }, luck: () -> number)
	for _, spot in spots do
		table.insert(obstacles, { x = spot.x, z = spot.z, radius = spot.radius })
	end
	getLuck = luck
	for _, zone in Zones.List do
		for _, species in Animals.List do
			for _ = 1, zone.herd[species.id] or 0 do
				add(species, zone)
			end
		end
	end
	Net.GetHerd.OnServerInvoke = function(): { Types.AnimalState }
		local list: { Types.AnimalState } = {}
		for _, animal in animals do
			table.insert(list, animal.state)
		end
		return list
	end
end

return Herd
