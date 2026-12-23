--!strict
-- Salle fermée d'un étage : sol, parois rocheuses, plafond, piliers et cristaux lumineux.
-- Les maillages ne remplacent que l'apparence : les collisions restent celles des pièces simples.
-- Le nombre d'appels à `random` ne dépend pas des maillages présents.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Build = require(script.Parent.Parent.Build)
local Core = require(script.Parent.Core)
local Props = require(script.Parent.Props)
local Scenery = require(script.Parent.Scenery)

local HEIGHT = 30
local SEGMENTS = 18

local Arena = {}

local function light(part: BasePart, color: Color3, range: number, brightness: number)
	local point = Instance.new("PointLight")
	point.Color = color
	point.Range = range
	point.Brightness = brightness
	point.Shadows = false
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
		local wall = Build.part(model, frame, Vector3.new(width, HEIGHT, 6), biome.rock, Enum.Material.Rock)
		CollectionService:AddTag(wall, "GouffreParoi")
		local kind = if i % 2 == 0 then "grotte_paroi_a" else "grotte_paroi_b"
		local foot = center + out * (radius + Props.front(kind))
		local panel = Props.place(model, kind, CFrame.lookAt(foot, foot - out), biome)
		if panel then
			wall.Transparency = 1
			-- Derrière le mur : ne change pas les déplacements, mais retient les rayons.
			-- Les maillages de paroi doivent être importés avec CollisionFidelity = Box
			-- (non modifiable par un script du jeu).
			for _, part in panel do
				part.CanCollide = true
				part.CanQuery = true
				CollectionService:AddTag(part, "GouffreParoi")
			end
		end
		-- Rocher au pied de la paroi, en relief.
		local size = random:NextNumber(5, 9)
		local at = center + out * (radius + 0.5) + Vector3.new(0, size * 0.2, 0)
		local turn = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0)
		local rock = Build.part(model, CFrame.new(at) * turn, Vector3.one * size * 0.7, biome.rock, Enum.Material.Slate)
		rock.CastShadow = false
		local base = center + out * (radius - 0.5)
		if i % 3 == 0 and Props.place(model, "grotte_rochers", CFrame.lookAt(base, center), biome) then
			rock.Transparency = 1
		end
	end
end

local function crystal(model: Model, position: Vector3, center: Vector3, biome: Abyss.Biome, random: Random, withLight: boolean)
	local meshes = Props.place(model, "grotte_cristaux", CFrame.lookAt(position, Vector3.new(center.X, position.Y, center.Z)), biome)
	for i = 1, 2 do
		local height = random:NextNumber(3, 7)
		local tilt = CFrame.Angles(random:NextNumber(-0.4, 0.4), random:NextNumber(0, 6), random:NextNumber(-0.4, 0.4))
		local cf = CFrame.new(position + Vector3.new(i * 1.2 - 1.8, height / 2 - 0.3, 0)) * tilt
		local shard = Build.part(model, cf, Vector3.new(1.3, height, 1.3), biome.glow, Enum.Material.Neon)
		Build.ghost(shard)
		shard.CastShadow = false
		shard.Transparency = if meshes then 1 else 0
		if withLight and i == 1 then
			light(shard, biome.glow, 18, 0.45)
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
		local pillar = Build.cylinder(model, top, HEIGHT, width, biome.rock, Enum.Material.Rock)
		CollectionService:AddTag(pillar, "GouffrePilier")
		local panel = Props.place(model, "grotte_pilier", CFrame.new(position), biome, width / 6)
		if panel then
			pillar.Transparency = 1
			for _, part in panel do
				-- Interrogeable, pour que la caméra l'efface devant le joueur.
				part.CanQuery = true
				CollectionService:AddTag(part, "GouffrePilier")
			end
			-- Âme cachée dans le maillage : la caméra ne passe pas à travers.
			local core = Build.cylinder(model, top, HEIGHT, width * 0.5, biome.rock, Enum.Material.Rock)
			CollectionService:AddTag(core, "GouffrePilier")
		end
		table.insert(pillars, { x = position.X, z = position.Z, r = width / 2 })
	end

	for i = 1, 6 do
		local angle = i * math.pi / 3 + 0.3
		local position = center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (radius - 4)
		crystal(model, position, center, biome, random, i % 2 == 0)
	end
	local lamp = Build.ball(model, CFrame.new(center + Vector3.new(0, HEIGHT - 3, 0)), 4, biome.glow, Enum.Material.Neon)
	Build.ghost(lamp)
	lamp.CastShadow = false
	light(lamp, Color3.new(1, 1, 1), 48, 0.4) -- voir le budget de lumière dans Ambiance
	Scenery.build(model, center, biome, HEIGHT)

	model.Parent = parent
	return model, pillars
end

return Arena
