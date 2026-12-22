--!strict
-- Salle fermée d'un étage : sol, parois rocheuses, plafond, piliers et cristaux lumineux.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Build = require(script.Parent.Parent.Build)
local Core = require(script.Parent.Core)

local HEIGHT = 30
local SEGMENTS = 18

local Arena = {}

local function light(part: BasePart, color: Color3, range: number)
	local point = Instance.new("PointLight")
	point.Color = color
	point.Range = range
	point.Brightness = 1.6
	point.Parent = part
end

local function walls(model: Model, center: Vector3, biome: Abyss.Biome, random: Random)
	local radius = Abyss.Radius
	local width = 2 * math.pi * (radius + 3) / SEGMENTS + 2
	for i = 1, SEGMENTS do
		local angle = i * 2 * math.pi / SEGMENTS
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local middle = center + out * (radius + 3) + Vector3.new(0, HEIGHT / 2, 0)
		local frame = CFrame.lookAt(middle, middle + out)
		Build.part(model, frame, Vector3.new(width, HEIGHT, 6), biome.rock, Enum.Material.Rock)
		-- Rocher au pied de la paroi, en relief.
		local size = random:NextNumber(5, 9)
		local foot = center + out * (radius + 0.5) + Vector3.new(0, size * 0.2, 0)
		local turn = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0)
		Build.part(model, CFrame.new(foot) * turn, Vector3.one * size * 0.7, biome.rock, Enum.Material.Slate)
	end
end

local function crystal(model: Model, position: Vector3, biome: Abyss.Biome, random: Random, withLight: boolean)
	for i = 1, 2 do
		local height = random:NextNumber(3, 7)
		local tilt = CFrame.Angles(random:NextNumber(-0.4, 0.4), random:NextNumber(0, 6), random:NextNumber(-0.4, 0.4))
		local cf = CFrame.new(position + Vector3.new(i * 1.2 - 1.8, height / 2 - 0.3, 0)) * tilt
		local shard = Build.part(model, cf, Vector3.new(1.3, height, 1.3), biome.glow, Enum.Material.Neon)
		Build.ghost(shard)
		if withLight and i == 1 then
			light(shard, biome.glow, 40)
		end
	end
end

-- Renvoie le modèle et les piliers (pour la simulation des monstres).
function Arena.build(parent: Instance, name: string, center: Vector3, biomeIndex: number, random: Random): (Model, { Core.Pillar })
	local biome = Abyss.Biomes[biomeIndex]
	local radius = Abyss.Radius
	local model = Instance.new("Model")
	model.Name = name

	local diameter = radius * 2 + 16
	Build.cylinder(model, CFrame.new(center - Vector3.new(0, 2, 0)), 4, diameter, biome.floor, Enum.Material.Slate)
	Build.cylinder(model, CFrame.new(center + Vector3.new(0, HEIGHT + 2, 0)), 4, diameter, biome.rock, Enum.Material.Rock)
	walls(model, center, biome, random)

	local pillars: { Core.Pillar } = {}
	local count = 4 + math.floor(random:NextNumber(0, 2.99))
	local offset = random:NextNumber(0, 6)
	for i = 1, count do
		-- Anneau de rayon 20 : le centre et le point d'arrivée restent libres.
		local angle = offset + i * 2 * math.pi / count
		local position = center + Vector3.new(math.cos(angle) * 20, 0, math.sin(angle) * 20)
		local width = random:NextNumber(5, 7)
		local top = CFrame.new(position + Vector3.new(0, HEIGHT / 2, 0))
		Build.cylinder(model, top, HEIGHT, width, biome.rock, Enum.Material.Rock)
		table.insert(pillars, { x = position.X, z = position.Z, r = width / 2 })
	end

	for i = 1, 6 do
		local angle = i * math.pi / 3 + 0.3
		local position = center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (radius - 4)
		crystal(model, position, biome, random, i % 2 == 0)
	end
	local lamp = Build.ball(model, CFrame.new(center + Vector3.new(0, HEIGHT - 3, 0)), 4, biome.glow, Enum.Material.Neon)
	Build.ghost(lamp)
	light(lamp, Color3.new(1, 1, 1), 60)

	model.Parent = parent
	return model, pillars
end

return Arena
