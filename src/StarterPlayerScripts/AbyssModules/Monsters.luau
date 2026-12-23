--!strict
-- Monstres affichés côté client à partir des Configuration du serveur : interpolation et animations.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Fx = require(script.Parent.Fx)
local Motion = require(script.Parent.MonsterMotion)
local Models = require(script.Parent.Models)
local Particles = require(script.Parent.Particles)
local Poses = require(script.Parent.Poses)
local Rig = require(script.Parent.Rig)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

type Monster = Motion.Monster

local Monsters = {}

local active: { [string]: Monster } = {}
local dying: { Monster } = {} -- encore visibles, mais plus comptés
local folderConnections: { RBXScriptConnection } = {}
local generation = 0
local glow = Color3.new(1, 1, 1)
local DUST = Color3.fromRGB(190, 180, 170)

local container = Instance.new("Folder")
container.Name = "GouffreClient"
container.Parent = Workspace

local function number(config: Instance, name: string, fallback: number): number
	local value = config:GetAttribute(name)
	return if type(value) == "number" then value else fallback
end

local function add(config: Instance)
	local kind = config:GetAttribute("Kind")
	local position = config:GetAttribute("Pos")
	-- Les attributs peuvent arriver juste après l'instance.
	if type(kind) ~= "string" or typeof(position) ~= "Vector3" then
		local owner = generation
		task.delay(0.1, function()
			if owner == generation and config.Parent then
				add(config)
			end
		end)
		return
	end
	if active[config.Name] then
		return
	end
	local stats = Abyss.Monsters[kind]
	local size = if stats then stats.size else 3.5
	local model = Instance.new("Model")
	model.Name = kind
	local rig = Rig.build(model, kind, size, glow)
	model.Parent = container
	local bar, fill = Models.healthBar(size, playerGui)
	bar.Adornee = rig.root
	bar.StudsOffsetWorldSpace = Vector3.new(0, rig.top, 0)
	active[config.Name] = {
		config = config,
		kind = kind,
		size = size,
		model = model,
		rig = rig,
		pose = Poses.new(),
		input = { time = 0, move = 0, stride = 0, turn = 0, windup = -1, strike = 9, hurt = 9, spawn = 0, death = -1, slam = true },
		position = position,
		yaw = number(config, "Yaw", 0),
		phase = math.random() * 6,
		spawned = os.clock(),
		hurtAt = -9,
		strikeAt = -9,
		steps = 0,
		tint = 0,
		fade = 0,
		see = 0,
		bar = bar,
		fill = fill,
	}
	Particles.burst("dust", position, 8, DUST, size / 4)
end

local function destroy(monster: Monster)
	monster.model:Destroy()
	monster.bar:Destroy()
end

-- Un monstre battu (vie à 0) s'anime avant de disparaître ; sinon il est retiré d'un coup.
local function remove(name: string)
	local monster = active[name]
	if not monster then
		return
	end
	active[name] = nil
	if number(monster.config, "Health", 1) > 0 then
		destroy(monster)
		return
	end
	monster.diedAt = os.clock()
	monster.bar:Destroy()
	table.insert(dying, monster)
	local center = monster.position + Vector3.new(0, monster.size * 0.4, 0)
	Particles.burst("smoke", center, 10, nil, monster.size / 4)
	Fx.coins(center, if monster.kind == "coffre" then 14 elseif monster.kind == "roi" then 24 else 4)
	if monster.kind == "coffre" then
		Particles.burst("coin", center, 30)
	end
end

function Monsters.clear()
	generation += 1
	for _, connection in folderConnections do
		connection:Disconnect()
	end
	table.clear(folderConnections)
	for _, monster in active do
		destroy(monster)
	end
	table.clear(active)
	for _, monster in dying do
		destroy(monster)
	end
	table.clear(dying)
end

-- Suit les monstres d'une expédition.
function Monsters.setRun(runId: string, biomeGlow: Color3)
	Monsters.clear()
	glow = biomeGlow
	local owner = generation
	task.spawn(function()
		local root = ReplicatedStorage:WaitForChild("AbyssMonsters", 30)
		local folder = root and root:WaitForChild(runId, 30)
		if not folder or owner ~= generation then
			return
		end
		table.insert(folderConnections, folder.ChildAdded:Connect(add))
		table.insert(folderConnections, folder.ChildRemoved:Connect(function(child)
			remove(child.Name)
		end))
		for _, child in folder:GetChildren() do
			add(child)
		end
	end)
end

function Monsters.flash(id: string, crit: boolean?)
	local monster = active[id]
	if monster then
		monster.hurtAt = os.clock()
		local center = monster.position + Vector3.new(0, monster.size * 0.6, 0)
		Particles.burst(if crit then "crit" else "spark", center)
	end
end

-- Position au sol et taille du monstre le plus proche à portée.
function Monsters.nearest(from: Vector3, range: number): (Vector3?, number)
	local best: Vector3? = nil
	local bestDistance = math.huge
	local bestSize = 0
	for _, monster in active do
		local position = monster.config:GetAttribute("Pos")
		if typeof(position) == "Vector3" then
			local flat = (position - from) * Vector3.new(1, 0, 1)
			local distance = flat.Magnitude - monster.size / 2
			if distance <= range and distance < bestDistance then
				best, bestDistance, bestSize = position, distance, monster.size
			end
		end
	end
	return best, bestSize
end

-- Vie du boss (0..1) et son nom, pour la grande barre.
function Monsters.boss(): (number?, string)
	for _, monster in active do
		if monster.kind == "roi" then
			local health = number(monster.config, "Health", 0)
			local maximum = math.max(1, number(monster.config, "MaxHealth", 1))
			return math.clamp(health / maximum, 0, 1), Abyss.Monsters.roi.name
		end
	end
	return nil, ""
end

local SEE_THROUGH = 0.6

-- Un grand monstre entre la caméra et le personnage ?
local function hides(monster: Monster, eye: Vector3, focus: Vector3): boolean
	local line = focus - eye
	local length = line.Magnitude
	if length < 0.1 then
		return false
	end
	local centre = monster.position + Vector3.new(0, monster.size * 0.5, 0)
	local along = (centre - eye):Dot(line) / length
	if along <= 0 or along >= length then
		return false
	end
	return (centre - (eye + line * (along / length))).Magnitude < monster.size * 0.65
end

-- LocalTransparencyModifier se cumule avec Transparency : le fondu de mort reste intact.
local function seeThrough(monster: Monster, goal: number, dt: number)
	if monster.see == goal then
		return
	end
	local see = monster.see + (goal - monster.see) * (1 - math.exp(-10 * dt))
	monster.see = if math.abs(goal - see) < 0.01 then goal else see
	for _, piece in monster.rig.pieces do
		piece.part.LocalTransparencyModifier = monster.see
	end
end

local parts: { BasePart } = {}
local frames: { CFrame } = {}

function Monsters.step(dt: number)
	local now = os.clock()
	local alpha = 1 - math.exp(-14 * dt)
	table.clear(parts)
	table.clear(frames)
	local camera = Workspace.CurrentCamera
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	for name, monster in active do
		if number(monster.config, "Health", 1) <= 0 then
			remove(name) -- battu : le serveur garde sa fiche un instant pour jouer la mort
			continue
		end
		local config = monster.config
		local goal = config:GetAttribute("Pos")
		local moved = 0
		if typeof(goal) == "Vector3" then
			local previous = monster.position
			if (goal - previous).Magnitude > 25 then
				monster.position = goal
			else
				monster.position = previous:Lerp(goal, alpha)
				moved = (monster.position - previous).Magnitude
			end
		end
		local yaw = number(config, "Yaw", monster.yaw)
		local turn = (yaw - monster.yaw + math.pi) % (2 * math.pi) - math.pi
		monster.yaw += turn * alpha

		local input = monster.input
		local stats = Abyss.Monsters[monster.kind]
		local speed = moved / math.max(dt, 1 / 240)
		input.move += (math.clamp(speed / ((if stats then stats.speed else 8) * 0.6), 0, 1) - input.move) * alpha * 0.6
		input.stride += moved / (monster.size * 0.22)
		input.turn += (math.clamp(turn * 2, -1, 1) - input.turn) * alpha * 0.5
		input.time = now + monster.phase
		input.spawn = now - monster.spawned
		input.hurt = now - monster.hurtAt
		Motion.attacks(monster, name, now)
		input.strike = now - monster.strikeAt
		Motion.footsteps(monster)
		Motion.animate(monster, now, parts, frames)
		if monster.kind == "golem" or monster.kind == "roi" then
			local hidden = camera and root and root:IsA("BasePart") and hides(monster, camera.CFrame.Position, root.Position)
			seeThrough(monster, if hidden then SEE_THROUGH else 0, dt)
		end

		local health = number(config, "Health", 1)
		local maximum = math.max(1, number(config, "MaxHealth", 1))
		monster.bar.Enabled = health < maximum and monster.kind ~= "roi"
		monster.fill.Size = UDim2.fromScale(math.clamp(health / maximum, 0, 1), 1)
	end
	for i = #dying, 1, -1 do
		local monster = dying[i]
		local since = now - (monster.diedAt :: number)
		if since >= Poses.duration(monster.kind) then
			destroy(monster)
			table.remove(dying, i)
		else
			monster.input.death = since
			monster.input.windup = -1
			seeThrough(monster, 0, dt)
			Motion.animate(monster, now, parts, frames)
		end
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

Monsters.container = container

return Monsters
