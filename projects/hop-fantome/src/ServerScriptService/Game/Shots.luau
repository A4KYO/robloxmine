--!strict
-- Tirs : validation, simulation à partir de firedAt et résultat.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local Motion = require(ReplicatedStorage.Shared.Motion)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Bodies = require(script.Parent.Bodies)
local Herd = require(script.Parent.Herd)
local Aim = require(script.Parent.Logic.Aim)
local Chain = require(script.Parent.Logic.Chain)
local Flight = require(script.Parent.Logic.Flight)
local Runs = require(script.Parent.Runs)
local Sessions = require(script.Parent.Sessions)

local Shots = {}

local STEP = 1 / 60
local HUMAN_COOLDOWN = 0.5
local REPLY_EVERY = 0.2

type Shot = {
	session: Sessions.Session,
	run: Sessions.Run?, -- série au moment du tir (nil : humain)
	fromSpecies: string?,
	ghosts: { Flight.Ghost },
	params: Flight.Params,
	time: number, -- jusqu'où la simulation est faite
	strong: { position: Vector3, animalId: number? }?,
}

local shots: { Shot } = {}
local lastReply: { [Player]: number } = {}
local worldParams = RaycastParams.new()

local function raycast(from: Vector3, delta: Vector3): (number?, Vector3?)
	local length = delta.Magnitude
	if length < 1e-4 then
		return nil, nil
	end
	local result = workspace:Raycast(from, delta, worldParams)
	if not result then
		return nil, nil
	end
	return math.clamp(result.Distance / length, 0, 1), result.Normal
end

-- Le client attend toujours une réponse : un tir refusé est annulé chez lui seul.
local function refuse(player: Player, origin: unknown)
	local now = os.clock()
	if now - (lastReply[player] or 0) < REPLY_EVERY then
		return
	end
	lastReply[player] = now
	local result: Types.ShotResult = {
		userId = player.UserId,
		result = "rate",
		position = if typeof(origin) == "Vector3" then origin :: Vector3 else Vector3.zero,
	}
	Net.ShotEnd:FireClient(player, result)
end

local function fire(player: Player, origin: unknown, direction: unknown, firedAt: unknown)
	local session = Sessions.get(player)
	local _, _, root = Bodies.parts(player)
	if not session or not session.loaded or session.returning or session.flying or not root then
		refuse(player, origin)
		return
	end
	local run = session.run
	local species = if run then Animals.ById[run.species] else nil
	local request = Aim.check(origin, direction, firedAt, {
		now = workspace:GetServerTimeNow(),
		rootPosition = root.Position,
		lastFiredAt = session.lastFiredAt,
		cooldown = session.lastCooldown, -- celle du corps qui a tiré
	})
	if not request or (run and request.firedAt > run.endsAt) then
		refuse(player, origin)
		return
	end

	local upgrades = session.profile.upgrades
	local kind: Types.ShotKind = if species then species.shot else "simple"
	local radius = if kind == "large"
		then Balance.Values.LARGE_RADIUS
		elseif kind == "explosif" then Balance.Values.EXPLOSIVE_RADIUS
		else Balance.Values.GHOST_RADIUS
	local params: Flight.Params = {
		kind = kind,
		speed = Balance.Formulas.ghostSpeed(upgrades.vitesse or 0),
		range = Balance.Formulas.ghostRange(upgrades.portee or 0, if species then species.range else 1),
		radius = radius,
		raycast = raycast,
	}
	local directions = Motion.directions(kind, request.direction, Balance.Values.TRIPLE_ANGLE)
	local ghosts: { Flight.Ghost } = {}
	for _, way in directions do
		table.insert(ghosts, { position = request.origin, direction = way, travelled = 0, bounced = false, alive = true })
	end

	session.flying = true
	session.lastFiredAt = request.firedAt
	session.lastCooldown = if species then species.cooldown else HUMAN_COOLDOWN
	table.insert(shots, {
		session = session,
		run = run,
		fromSpecies = if species then species.id else nil,
		ghosts = ghosts,
		params = params,
		time = request.firedAt,
		strong = nil,
	})

	local info: Types.ShotInfo = {
		userId = player.UserId,
		origin = request.origin,
		directions = directions,
		kind = kind,
		speed = params.speed,
		range = params.range,
		radius = radius,
		firedAt = request.firedAt,
	}
	for _, other in Players:GetPlayers() do
		if other ~= player then
			Net.Shot:FireClient(other, info)
		end
	end
end

local function spheresFor(shot: Shot, time: number): { Flight.Sphere }
	local spheres: { Flight.Sphere } = {}
	local run = shot.run
	local tier = if shot.fromSpecies then Animals.ById[shot.fromSpecies].tier else 0
	for id, animal in Herd.all() do
		local scale = Herd.scale(animal)
		table.insert(spheres, {
			center = Motion.center(animal.species, scale, animal.state.leg, time),
			radius = animal.species.radius * scale,
			allowed = Motion.canPossess(tier, animal.species.tier),
			animalId = id,
		})
	end
	if not run then
		return spheres
	end
	for player, other in Sessions.all() do
		local theirs = other.run
		if other == shot.session or not theirs or run.reign or theirs.reign or not Chain.canSwap(true, true, run.swapped[player.UserId] == true) then
			continue
		end
		local feet = Bodies.feet(player)
		if feet then
			local species = Animals.ById[theirs.species]
			local variant = Balance.VariantById[theirs.variant]
			local scale = if variant then variant.scale else 1
			table.insert(spheres, {
				center = feet + Vector3.new(0, species.height * scale * 0.5, 0),
				radius = species.radius * scale,
				allowed = true,
				userId = player.UserId,
			})
		end
	end
	return spheres
end

local function announce(shot: Shot, result: Types.ShotResult)
	shot.session.flying = false
	Net.ShotEnd:FireAllClients(result)
end

local function succeed(shot: Shot, hit: Flight.Hit)
	local session = shot.session
	local sphere = hit.sphere
	local result: Types.ShotResult = { userId = session.player.UserId, result = "touche", position = hit.position }
	local animalId, userId = sphere.animalId, sphere.userId
	if animalId then
		local animal = Herd.get(animalId) :: Herd.Animal
		result.animalId = animalId
		result.species = animal.species.id
		result.variant = animal.state.variant
		if shot.run and shot.run.reign then
			result.result = "devore"
			result.gain, result.count = Runs.devour(session, animal)
			result.chain = shot.run.chain
		else
			result.gain, result.chain = Runs.possess(session, animal, shot.fromSpecies)
		end
	elseif userId then
		local player = Players:GetPlayerByUserId(userId)
		local target = if player then Sessions.get(player) else nil
		if not target or not target.run or not Bodies.feet(target.player) or not Bodies.feet(session.player) then
			result.result = "rate"
			announce(shot, result)
			return
		end
		result.result = "echange"
		result.partnerId = userId
		result.species = target.run.species
		result.variant = target.run.variant
		result.gain, result.chain = Runs.swap(session, target)
	end
	announce(shot, result)
end

local function fail(shot: Shot)
	local ghost = shot.ghosts[math.ceil(#shot.ghosts / 2)]
	local strong = shot.strong
	announce(shot, {
		userId = shot.session.player.UserId,
		result = if strong then "tropfort" else "rate",
		position = if strong then strong.position else ghost.position,
		animalId = if strong then strong.animalId else nil,
	})
	Runs.miss(shot.session)
end

-- Fait avancer un tir jusqu'à `now`. Renvoie vrai quand il est terminé.
local function advance(shot: Shot, now: number): boolean
	local session = shot.session
	-- tir annulé si le joueur est parti ou si sa série a changé
	if session.player.Parent == nil or session.run ~= shot.run then
		session.flying = false
		if session.player.Parent ~= nil then
			Net.ShotEnd:FireAllClients({
				userId = session.player.UserId,
				result = "rate",
				position = shot.ghosts[1].position,
			} :: Types.ShotResult)
		end
		return true
	end
	while shot.time < now - 1e-4 do
		local dt = math.min(STEP, now - shot.time)
		shot.time += dt
		local spheres = spheresFor(shot, shot.time)
		local best: Flight.Hit? = nil
		local alive = false
		for _, ghost in shot.ghosts do
			local hit = Flight.step(ghost, dt, shot.params, spheres)
			if hit then
				if not hit.sphere.allowed then
					shot.strong = shot.strong or { position = hit.position, animalId = hit.sphere.animalId }
				elseif not best or hit.fraction < best.fraction then
					best = hit
				end
			end
			alive = alive or ghost.alive
		end
		if best then
			succeed(shot, best)
			return true
		end
		if not alive then
			fail(shot)
			return true
		end
	end
	return false
end

function Shots.step()
	local now = workspace:GetServerTimeNow()
	for index = #shots, 1, -1 do
		if advance(shots[index], now) then
			table.remove(shots, index)
		end
	end
end

function Shots.forget(player: Player)
	lastReply[player] = nil
end

function Shots.start(map: Instance)
	worldParams.FilterType = Enum.RaycastFilterType.Include
	worldParams.FilterDescendantsInstances = { map }
	Net.Fire.OnServerEvent:Connect(fire)
end

return Shots
