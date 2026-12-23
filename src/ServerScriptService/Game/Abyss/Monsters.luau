--!strict
-- Monstres simulés par le serveur (sans Humanoid) ; le client les dessine d'après les attributs.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Rules = require(script.Parent.Parent.Logic.AbyssRules)
local Core = require(script.Parent.Core)

local Monsters = {}

local function publish(monster: Core.Monster)
	monster.config:SetAttribute("Pos", monster.pos)
	monster.config:SetAttribute("Yaw", monster.yaw)
	monster.config:SetAttribute("Windup", monster.state == "windup")
	monster.config:SetAttribute("Health", monster.health)
end
Monsters.publish = publish

function Monsters.size(kind: string): number
	return if kind == "coffre" then 4 else Abyss.Monsters[kind].size
end

function Monsters.count(run: Core.Run): number
	local total = 0
	for _ in run.monsters do
		total += 1
	end
	return total
end

function Monsters.spawn(run: Core.Run, kind: string, pos: Vector3, health: number, share: number): Core.Monster
	run.nextId += 1
	local id = "m" .. run.nextId
	local config = Instance.new("Configuration")
	config.Name = id
	config:SetAttribute("Kind", kind)
	config:SetAttribute("MaxHealth", health)
	local def = Abyss.Monsters[kind]
	local monster: Core.Monster = {
		id = id,
		kind = kind,
		pos = pos,
		yaw = 0,
		health = health,
		maxHealth = health,
		damage = if def then Rules.scaledDamage(def.damage, run.floor) else 0,
		share = share,
		state = "chase",
		timer = 0,
		push = Vector3.zero,
		attacks = 0,
		summoning = false,
		config = config,
	}
	run.monsters[id] = monster
	publish(monster)
	config.Parent = run.folder
	return monster
end

function Monsters.remove(run: Core.Run, monster: Core.Monster)
	run.monsters[monster.id] = nil
	-- Les clients ont le temps de voir la vie à 0 et de jouer la mort.
	if monster.health <= 0 then
		task.delay(0.3, monster.config.Destroy, monster.config)
	else
		monster.config:Destroy()
	end
	-- Un coup de mêlée annoncé disparaît avec son auteur.
	for index = #run.warns, 1, -1 do
		if run.warns[index].owner == monster.id then
			table.remove(run.warns, index)
		end
	end
end

-- Point libre au hasard, côté opposé à l'arrivée des joueurs.
function Monsters.freeSpot(run: Core.Run): Vector3
	for _ = 1, 20 do
		local x, z = run.rng:NextNumber(-34, 34), run.rng:NextNumber(-34, 8)
		local pos = run.center + Vector3.new(x, 0, z)
		local free = x * x + z * z < 36 * 36
		for _, pillar in run.pillars do
			free = free and Core.flat(pos, Vector3.new(pillar.x, pos.Y, pillar.z)) > pillar.r + 4
		end
		if free then
			return pos
		end
	end
	return run.center - Vector3.new(0, 0, 10)
end

-- Reste dans la salle et glisse autour des piliers.
local function confine(run: Core.Run, monster: Core.Monster, goal: Vector3, slide: number)
	local half = Monsters.size(monster.kind) / 2
	for _, pillar in run.pillars do
		local dx, dz = monster.pos.X - pillar.x, monster.pos.Z - pillar.z
		local distance = math.sqrt(dx * dx + dz * dz)
		local minimum = pillar.r + half * 0.6
		if distance < minimum then
			local out = if distance > 0.01 then Vector3.new(dx / distance, 0, dz / distance) else Vector3.xAxis
			local side = Vector3.new(-out.Z, 0, out.X)
			if side:Dot(goal - monster.pos) < 0 then
				side = -side
			end
			monster.pos = Vector3.new(pillar.x, monster.pos.Y, pillar.z) + out * minimum + side * slide
		end
	end
	local offset = monster.pos - run.center
	local limit = Abyss.Radius - half - 1
	if offset.Magnitude > limit then
		monster.pos = run.center + offset.Unit * limit
	end
end

local function summon(run: Core.Run, king: Core.Monster, party: number)
	for i = 1, 3 do
		if Monsters.count(run) >= Rules.MaxAlive then
			return
		end
		local angle = i * 2 * math.pi / 3
		local pos = king.pos + Vector3.new(math.cos(angle) * 10, 0, math.sin(angle) * 10)
		local blob = Monsters.spawn(run, "blob", pos, Rules.health("blob", run.floor, party), 0)
		confine(run, blob, king.pos, 0)
		publish(blob)
	end
end

local function windup(monster: Core.Monster, now: number, duration: number)
	monster.state = "windup"
	monster.timer = now + duration
end

local function attack(run: Core.Run, monster: Core.Monster, target: Vector3, targets: { Vector3 }, now: number)
	local def = Abyss.Monsters[monster.kind]
	local enraged = monster.health < monster.maxHealth / 2
	local duration = def.windup * (if enraged then 0.85 else 1)
	local pattern = 0
	if monster.kind == "roi" then
		pattern = monster.attacks % 3
		monster.attacks += 1
		if pattern == 0 and Core.flat(target, monster.pos) > def.radius then
			pattern = 1
		end
	end
	windup(monster, now, duration)
	monster.summoning = pattern == 2
	if pattern == 1 then
		for i = 0, 4 do
			local around = targets[i % #targets + 1]
			local spread = if i < #targets then 0 else 11
			local angle = i * 2 * math.pi / 5 + monster.attacks
			local pos = Vector3.new(around.X, run.center.Y, around.Z)
				+ Vector3.new(math.cos(angle) * spread, 0, math.sin(angle) * spread)
			Core.warn(run, pos, 7, duration, monster.damage)
		end
	elseif pattern == 0 then
		if def.radius >= def.reach then
			Core.warn(run, monster.pos, def.radius, duration, monster.damage, nil, monster.id)
		else
			local pos = Vector3.new(target.X, run.center.Y, target.Z)
			local ranged = monster.kind == "mage"
			local from = if ranged then monster.pos + Vector3.new(0, 4, 0) else nil
			Core.warn(run, pos, def.radius, duration, monster.damage, from, if ranged then nil else monster.id)
		end
	end
end

-- Peu d'attaques en même temps : le joueur a toujours une ouverture.
local function mayAttack(run: Core.Run, monster: Core.Monster, players: number): boolean
	if monster.kind == "roi" then
		return true
	end
	local busy = 0
	for _, other in run.monsters do
		if other.state == "windup" and other.kind ~= "roi" then
			busy += 1
		end
	end
	return busy < Abyss.AttackersPerPlayer * players + run.floor // 4
end

local function think(run: Core.Run, monster: Core.Monster, targets: { Vector3 }, dt: number, now: number, party: number)
	local def = Abyss.Monsters[monster.kind]
	local enraged = monster.health < monster.maxHealth / 2
	if monster.state == "windup" then
		if now >= monster.timer then
			if monster.summoning then
				monster.summoning = false
				summon(run, monster, party)
			end
			monster.state = "rest"
			monster.timer = now + def.rest * (if enraged then 0.6 else 1)
		end
		return
	end
	local target = targets[1]
	for _, pos in targets do
		if Core.flat(pos, monster.pos) < Core.flat(target, monster.pos) then
			target = pos
		end
	end
	local toward = Vector3.new(target.X - monster.pos.X, 0, target.Z - monster.pos.Z)
	local distance = toward.Magnitude
	if distance > 0.1 then
		monster.yaw = math.atan2(-toward.X, -toward.Z)
	end
	if monster.state == "rest" then
		if now < monster.timer then
			return
		end
		monster.state = "chase"
	end
	local speed = def.speed * (if enraged then 1.3 else 1) * dt
	local flee = monster.kind == "mage" and distance < 12
	local reach = if monster.kind == "roi" then 30 else def.reach
	if not flee and distance <= reach and now >= run.graceUntil and mayAttack(run, monster, #targets) then
		attack(run, monster, target, targets, now)
	elseif distance > 0.1 and (flee or distance > Monsters.size(monster.kind) / 2 + 2) then
		monster.pos += toward.Unit * (if flee then -speed else math.min(speed, distance))
		confine(run, monster, target, speed * 0.6)
	end
end

local SPACING = 0.55 -- distance voulue : cette part de la somme des tailles
local PUSH_SPEED = 9 -- studs par seconde au plus : les corps s'écartent sans sauter

-- Écarte les corps qui se chevauchent. Ordre fixe (numéro du monstre), donc résultat reproductible.
-- Un monstre qui prépare un coup ne bouge pas : son cercle reste centré sur lui.
local function separate(run: Core.Run, dt: number)
	local list: { Core.Monster } = {}
	local order: { [Core.Monster]: number } = {}
	for _, monster in run.monsters do
		table.insert(list, monster)
		order[monster] = tonumber(string.sub(monster.id, 2)) or 0
	end
	table.sort(list, function(a, b)
		return order[a] < order[b]
	end)
	local shift = table.create(#list, Vector3.zero)
	for i = 1, #list do
		for j = i + 1, #list do
			local a, b = list[i], list[j]
			local sizeA, sizeB = Monsters.size(a.kind), Monsters.size(b.kind)
			local dx, dz = b.pos.X - a.pos.X, b.pos.Z - a.pos.Z
			local distance = math.sqrt(dx * dx + dz * dz)
			local overlap = (sizeA + sizeB) * SPACING - distance
			if overlap <= 0 then
				continue
			end
			-- Le plus gros bouge le moins.
			local moveA = if a.state == "windup" then 0 else sizeB
			local moveB = if b.state == "windup" then 0 else sizeA
			if moveA + moveB == 0 then
				continue
			end
			local away = if distance > 0.01 then Vector3.new(dx / distance, 0, dz / distance) else Vector3.new(math.cos(i + j), 0, math.sin(i + j))
			shift[i] -= away * (overlap * moveA / (moveA + moveB))
			shift[j] += away * (overlap * moveB / (moveA + moveB))
		end
	end
	local limit = PUSH_SPEED * dt
	for i, monster in list do
		local length = shift[i].Magnitude
		if length > 0 then
			monster.pos += shift[i] * (math.min(length, limit) / length)
		end
	end
end

-- `targets` : positions des joueurs vivants.
function Monsters.step(run: Core.Run, targets: { Vector3 }, dt: number, now: number, party: number)
	if #targets == 0 or run.room == "tresor" then
		return
	end
	for _, monster in table.clone(run.monsters) do
		think(run, monster, targets, dt, now, party)
		monster.pos += monster.push * dt
		monster.push *= 0.65
	end
	separate(run, dt)
	for _, monster in run.monsters do
		confine(run, monster, monster.pos, 0)
		publish(monster)
	end
end

return Monsters
