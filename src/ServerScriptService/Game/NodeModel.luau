--!strict
-- Apparence d'un nœud de cristal (modèle Blender ou pièces de base).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Config.Economy)
local Build = require(script.Parent.Build)
local Meshes = require(script.Parent.Meshes)

local NodeModel = {}

function NodeModel.setVisible(hitbox: BasePart, shards: { BasePart }, visible: boolean)
	for _, shard in shards do
		shard.Transparency = if visible then 0 else 1
		local light = shard:FindFirstChildOfClass("PointLight")
		if light then
			light.Enabled = visible
		end
	end
	hitbox.CanCollide = visible
	hitbox.CanQuery = visible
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

function NodeModel.build(info: Economy.Crystal, position: Vector3, random: Random): (Model, BasePart, { BasePart })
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

	return model, hitbox, shards
end

return NodeModel
