--!strict
-- Nœuds de cristaux et validation des coups.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Config.Economy)
local Build = require(script.Parent.Build)
local Meshes = require(script.Parent.Meshes)
local Sessions = require(script.Parent.Sessions)
local Rules = require(script.Parent.Logic.EconomyRules)
local Layout = require(script.Parent.Logic.Layout)
local MiningRules = require(script.Parent.Logic.MiningRules)

local REGEN_AFTER = 15

type Node = {
	info: Economy.Crystal,
	hitbox: BasePart,
	shards: { BasePart },
	health: number,
	alive: boolean,
	damage: { [number]: number },
	lastHit: number,
}

local Crystals = {}

local nodes: { [Instance]: Node } = {}

local function setVisible(node: Node, visible: boolean)
	for _, shard in node.shards do
		shard.Transparency = if visible then 0 else 1
		local light = shard:FindFirstChildOfClass("PointLight")
		if light then
			light.Enabled = visible
		end
	end
	node.hitbox.CanCollide = visible
	node.hitbox.CanQuery = visible
end

local function buildShards(model: Model, info: Economy.Crystal, position: Vector3, random: Random, shards: { BasePart })
	local base = Build.part(
		model,
		CFrame.new(position + Vector3.new(0, 0.4, 0)) * CFrame.Angles(0, random:NextNumber(0, 6), 0),
		Vector3.new(4.4, 0.8, 4.4),
		Color3.fromRGB(95, 85, 105),
		Enum.Material.Slate
	)
	Build.ghost(base)

	local shapes = { { 0, 0, 1.8, 5.2 }, { 1.2, 0.4, 1.1, 3.4 }, { -1.1, -0.6, 1.2, 3 }, { -0.2, 1.2, 0.9, 2.4 } }
	for i, shape in shapes do
		local x, z, width, height = shape[1], shape[2], shape[3], shape[4]
		local tilt = CFrame.Angles(z * 0.25, i * 0.8 + random:NextNumber(), -x * 0.25)
		local shard = Build.part(
			model,
			CFrame.new(position + Vector3.new(x, height / 2 + 0.3, z)) * tilt,
			Vector3.new(width, height, width),
			info.color,
			if i == 1 then Enum.Material.Neon else Enum.Material.Ice
		)
		shard.Name = "Eclat"
		Build.ghost(shard)
		table.insert(shards, shard)
	end
end

local function createNode(parent: Instance, info: Economy.Crystal, position: Vector3, random: Random)
	local model = Instance.new("Model")
	model.Name = info.id
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic

	local hitbox = Build.part(model, CFrame.new(position + Vector3.new(0, 3, 0)), Vector3.new(4.6, 6, 4.6), info.color)
	hitbox.Name = "Node"
	hitbox.Transparency = 1
	hitbox.CastShadow = false
	model.PrimaryPart = hitbox

	local shards: { BasePart } = {}
	local meshKey = "crystal_" .. info.id
	if Meshes.has(meshKey) then
		local origin = CFrame.new(position) * CFrame.Angles(0, random:NextNumber(0, 6), 0)
		for _, part in Meshes.place(model, meshKey, origin, { castShadow = false }) do
			local key = Meshes.key(part)
			if key ~= "rock" and key ~= "rock_dark" then -- le socle reste visible
				part.Name = "Eclat"
				table.insert(shards, part)
			end
		end
	else
		buildShards(model, info, position, random, shards)
	end
	if info.tier >= 4 then
		local light = Instance.new("PointLight")
		light.Color = info.color
		light.Range = 9
		light.Parent = shards[1]
	end

	hitbox:SetAttribute("CrystalId", info.id)
	hitbox:SetAttribute("Tier", info.tier)
	hitbox:SetAttribute("MaxHealth", info.health)
	hitbox:SetAttribute("Health", info.health)
	hitbox:SetAttribute("Alive", true)
	model.Parent = parent

	nodes[hitbox] = {
		info = info,
		hitbox = hitbox,
		shards = shards,
		health = info.health,
		alive = true,
		damage = {},
		lastHit = 0,
	}
end

function Crystals.create(parent: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "Crystals"
	folder:SetAttribute("Range", MiningRules.Range)
	local random = Random.new(7)
	for index, info in Economy.Crystals do
		local zx, zz = Layout.zoneCenter(index, #Economy.Crystals)
		for _, offset in Layout.crystalOffsets(info.count) do
			createNode(folder, info, Vector3.new(zx + offset.x, Layout.GroundY, zz + offset.z), random)
		end
	end
	folder.Parent = parent
end

local function restore(node: Node)
	node.health = node.info.health
	table.clear(node.damage)
	node.hitbox:SetAttribute("Health", node.health)
end

local function give(node: Node)
	for _, userId in MiningRules.rewarded(node.damage) do
		local player = Players:GetPlayerByUserId(userId)
		local session = player and Sessions.get(player)
		if session then
			local profile = session.profile
			if Rules.bagCount(profile) < Rules.capacity(profile) then
				profile.bag[node.info.id] = (profile.bag[node.info.id] or 0) + 1
				if Rules.bagCount(profile) >= Rules.capacity(profile) then
					Sessions.notice(session, "info", "Ton sac est plein ! Va vendre au centre de la mine.")
				end
			end
		end
	end
end

local function shatter(node: Node)
	give(node)
	node.alive = false
	node.hitbox:SetAttribute("Alive", false)
	setVisible(node, false)
	local present = math.max(#Players:GetPlayers(), 1)
	task.delay(node.info.respawn / present, function()
		node.alive = true
		restore(node)
		setVisible(node, true)
		node.hitbox:SetAttribute("Alive", true)
	end)
end

-- Gestionnaire de MineHit : ne fait confiance à rien venant du client.
function Crystals.hit(player: Player, target: unknown)
	local session = Sessions.get(player)
	if not session or typeof(target) ~= "Instance" then
		return
	end
	local node = nodes[target]
	if not node or not node.alive then
		return
	end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return
	end
	if (root.Position - node.hitbox.Position).Magnitude > MiningRules.Range + MiningRules.RangeSlack then
		return
	end

	local profile = session.profile
	if profile.pickaxe < node.info.tier then
		Sessions.warn(session, `Il te faut : {Economy.Pickaxes[node.info.tier].name} pour miner ce cristal.`)
		return
	end
	if Rules.bagCount(profile) >= Rules.capacity(profile) then
		Sessions.warn(session, "Ton sac est plein ! Va vendre au centre de la mine.")
		return
	end

	local now = os.clock()
	local pickaxe = Economy.Pickaxes[profile.pickaxe]
	local accepted, nextHit = MiningRules.cooldown(session.nextHit, now, pickaxe.cooldown)
	if not accepted then
		return
	end
	session.nextHit = nextHit

	if now - node.lastHit > REGEN_AFTER then
		restore(node)
	end
	node.lastHit = now

	local dealt = math.min(pickaxe.damage, node.health)
	node.health -= dealt
	node.damage[player.UserId] = (node.damage[player.UserId] or 0) + dealt
	node.hitbox:SetAttribute("Health", node.health)
	if node.health <= 0 then
		shatter(node)
	end
end

function Crystals.forget(userId: number)
	for _, node in nodes do
		node.damage[userId] = nil
	end
end

return Crystals
