--!strict
-- Monstres affichés côté client à partir des Configuration du serveur : interpolation et animations.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Models = require(script.Parent.Models)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

type Monster = {
	config: Instance,
	kind: string,
	size: number,
	model: Model,
	pieces: { Models.Piece },
	position: Vector3,
	yaw: number,
	phase: number,
	scale: number,
	applied: number, -- échelle déjà appliquée aux tailles
	tint: Color3?,
	flashUntil: number,
	bar: BillboardGui,
	fill: Frame,
}

local Monsters = {}

local active: { [string]: Monster } = {}
local folderConnections: { RBXScriptConnection } = {}
local generation = 0
local glow = Color3.new(1, 1, 1)
local RED = Color3.fromRGB(255, 60, 50)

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
	local pieces = Models.build(model, kind, size, glow)
	model.Parent = container
	local bar, fill = Models.healthBar(size, playerGui)
	bar.Adornee = pieces[1].part
	active[config.Name] = {
		config = config,
		kind = kind,
		size = size,
		model = model,
		pieces = pieces,
		position = position,
		yaw = number(config, "Yaw", 0),
		phase = math.random() * 6,
		scale = 0.2, -- apparition en grossissant
		applied = 1,
		flashUntil = 0,
		bar = bar,
		fill = fill,
	}
end

local function remove(name: string)
	local monster = active[name]
	if monster then
		active[name] = nil
		monster.model:Destroy()
		monster.bar:Destroy()
	end
end

function Monsters.clear()
	generation += 1
	for _, connection in folderConnections do
		connection:Disconnect()
	end
	table.clear(folderConnections)
	for name in table.clone(active) do
		remove(name)
	end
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

function Monsters.flash(id: string)
	local monster = active[id]
	if monster then
		monster.flashUntil = os.clock() + 0.09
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

local parts: { BasePart } = {}
local frames: { CFrame } = {}

function Monsters.step(dt: number)
	local now = os.clock()
	local alpha = 1 - math.exp(-14 * dt)
	table.clear(parts)
	table.clear(frames)
	for _, monster in active do
		local config = monster.config
		local goal = config:GetAttribute("Pos")
		if typeof(goal) == "Vector3" then
			monster.position = if (goal - monster.position).Magnitude > 25 then goal else monster.position:Lerp(goal, alpha)
		end
		local yaw = number(config, "Yaw", monster.yaw)
		monster.yaw += ((yaw - monster.yaw + math.pi) % (2 * math.pi) - math.pi) * alpha

		local windup = config:GetAttribute("Windup") == true
		monster.scale += ((if windup then 1.25 else 1) - monster.scale) * (1 - math.exp(-(if windup then 4 else 14) * dt))
		local t = now + monster.phase
		local bob, tilt = 0, 0
		if monster.kind == "blob" then
			bob = math.abs(math.sin(t * 5)) * 0.25 * monster.size
		elseif monster.kind == "chauve" or monster.kind == "mage" then
			bob = math.sin(t * 3) * 0.1 * monster.size + (if monster.kind == "mage" then 0.6 else 0)
		elseif monster.kind ~= "coffre" then
			tilt = math.sin(t * 5) * 0.05
		end
		local base = CFrame.new(monster.position + Vector3.new(0, bob, 0)) * CFrame.Angles(0, monster.yaw, tilt)

		local tint: Color3? = nil
		if now < monster.flashUntil then
			tint = Color3.new(1, 1, 1)
		elseif windup then
			tint = RED
		end
		local scale = monster.scale
		local resize = math.abs(scale - monster.applied) > 0.01
		local recolor = tint ~= monster.tint
		for _, piece in monster.pieces do
			local offset = piece.offset.Rotation + piece.offset.Position * scale
			local wing = piece.wing
			if wing then
				local hinge = Vector3.new(wing * 0.3 * monster.size, offset.Y, 0)
				offset = CFrame.new(hinge) * CFrame.Angles(0, 0, wing * math.sin(t * 16) * 0.7) * CFrame.new(-hinge) * offset
			end
			if resize then
				piece.part.Size = piece.size * scale
			end
			if recolor then
				piece.part.Color = if tint == RED then piece.color:Lerp(RED, 0.6) else tint or piece.color
			end
			table.insert(parts, piece.part)
			table.insert(frames, base * offset)
		end
		if resize then
			monster.applied = scale
		end
		monster.tint = tint

		local health = number(config, "Health", 1)
		local maximum = math.max(1, number(config, "MaxHealth", 1))
		monster.bar.Enabled = health < maximum and monster.kind ~= "roi"
		monster.fill.Size = UDim2.fromScale(math.clamp(health / maximum, 0, 1), 1)
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

Monsters.container = container

return Monsters
