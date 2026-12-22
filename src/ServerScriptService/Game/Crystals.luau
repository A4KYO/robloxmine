--!strict
-- Nœuds de cristaux et validation des coups.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Config.Economy)
local NodeModel = require(script.Parent.NodeModel)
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
	onShatter: (({ [number]: number }) -> ())?, -- météorite : pas de sac ni de réapparition
}

local Crystals = {}

local nodes: { [Instance]: Node } = {}
local nodeFolder: Folder

local function createNode(parent: Instance, info: Economy.Crystal, position: Vector3, random: Random): BasePart
	local model, hitbox, shards = NodeModel.build(info, position, random)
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
	return hitbox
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
	nodeFolder = folder
end

-- Ajoute la météorite ; renvoie la fonction qui la retire.
function Crystals.addMeteor(position: Vector3, health: number, onShatter: ({ [number]: number }) -> ()): () -> ()
	local info: Economy.Crystal = {
		id = "meteorite",
		name = "Météorite",
		tier = 1,
		health = health,
		value = 0,
		respawn = 0,
		count = 1,
		color = Color3.fromRGB(255, 110, 40),
	}
	local hitbox = createNode(nodeFolder, info, position, Random.new())
	hitbox:SetAttribute("Meteor", true)
	local light = Instance.new("PointLight")
	light.Color = info.color
	light.Range = 18
	light.Parent = hitbox
	nodes[hitbox].onShatter = onShatter
	local function remove()
		nodes[hitbox] = nil
		if hitbox.Parent then
			hitbox.Parent:Destroy()
		end
	end
	return remove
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
	local onShatter = node.onShatter
	if onShatter then
		nodes[node.hitbox] = nil
		node.hitbox:SetAttribute("Alive", false)
		local model = node.hitbox.Parent :: Instance
		model:Destroy()
		onShatter(node.damage)
		return
	end
	give(node)
	node.alive = false
	node.hitbox:SetAttribute("Alive", false)
	NodeModel.setVisible(node.hitbox, node.shards, false)
	local present = math.max(#Players:GetPlayers(), 1)
	task.delay(node.info.respawn / present, function()
		node.alive = true
		restore(node)
		NodeModel.setVisible(node.hitbox, node.shards, true)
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
	if not node.onShatter and Rules.bagCount(profile) >= Rules.capacity(profile) then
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

	if not node.onShatter and now - node.lastHit > REGEN_AFTER then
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
