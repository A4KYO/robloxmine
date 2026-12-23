--!strict
-- Habillage d'une salle, sans collision ni hasard : sol incrusté, torches, stalactites, brume, poussière.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Build = require(script.Parent.Parent.Build)
local Props = require(script.Parent.Props)

local Scenery = {}

local BLACK = Color3.new(0, 0, 0)
local WHITE = Color3.new(1, 1, 1)
local FLAME = Color3.fromRGB(255, 160, 70)

-- Disque plat dont le dessus est à `top` au-dessus du sol (sous les cercles de danger).
local function inlay(model: Model, center: Vector3, offset: Vector3, diameter: number, top: number, color: Color3, material: Enum.Material)
	local part = Build.cylinder(model, CFrame.new(center + offset + Vector3.new(0, top - 0.1, 0)), 0.2, diameter, color, material)
	part.CastShadow = false
	Build.ghost(part)
end

local function floor(model: Model, center: Vector3, biome: Abyss.Biome)
	-- Plaques de variation, puis cercle central incrusté (lueur discrète).
	for i = 1, 12 do
		local angle = i * 2.4
		local distance = 13 + (i * 7) % 27
		local shade = if i % 2 == 0 then biome.floor:Lerp(BLACK, 0.12) else biome.floor:Lerp(WHITE, 0.07)
		inlay(model, center, Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance), 5 + i % 5, 0.012 + i * 0.001, shade, Enum.Material.Slate)
	end
	local ring = biome.glow:Lerp(biome.floor, 0.45)
	inlay(model, center, Vector3.zero, 19, 0.03, ring, Enum.Material.Neon)
	inlay(model, center, Vector3.zero, 17.8, 0.042, biome.floor:Lerp(BLACK, 0.2), Enum.Material.Cobblestone)
	inlay(model, center, Vector3.zero, 6, 0.054, ring, Enum.Material.Neon)
	inlay(model, center, Vector3.zero, 5, 0.066, biome.floor, Enum.Material.Slate)
end

local function emitter(part: BasePart, texture: string, color: Color3, rate: number, life: number, size: number, transparency: number, speed: number): ParticleEmitter
	local particles = Instance.new("ParticleEmitter")
	particles.Texture = `rbxasset://textures/particles/{texture}.dds`
	particles.Color = ColorSequence.new(color)
	particles.Rate = rate
	particles.Lifetime = NumberRange.new(life * 0.7, life)
	particles.Speed = NumberRange.new(speed * 0.5, speed)
	particles.SpreadAngle = Vector2.new(25, 25)
	particles.Size = NumberSequence.new(size)
	particles.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.3, transparency),
		NumberSequenceKeypoint.new(1, 1),
	})
	particles.RotSpeed = NumberRange.new(-20, 20)
	particles.Parent = part
	return particles
end

local function hidden(model: Model, cf: CFrame, size: Vector3): BasePart
	local part = Build.part(model, cf, size, WHITE)
	part.Transparency = 1
	Build.ghost(part)
	return part
end

-- Torche sur pied. La lumière est un projecteur tourné vers la paroi : elle n'éclaire pas l'arène.
local function torch(model: Model, position: Vector3, inward: Vector3)
	local top = 7
	if not Props.place(model, "grotte_torche", CFrame.lookAt(position, position + inward)) then
		top = 5
		local stick = Build.part(model, CFrame.new(position + Vector3.new(0, 2.4, 0)), Vector3.new(0.6, 4.8, 0.6), Color3.fromRGB(100, 65, 40), Enum.Material.Wood)
		Build.ghost(stick)
		-- Noyau incandescent (les maillages ont déjà le leur).
		local core = Build.part(model, CFrame.new(position + Vector3.new(0, top + 0.4, 0)), Vector3.new(0.9, 1.4, 0.9), Color3.fromRGB(255, 130, 25), Enum.Material.Neon)
		core.CastShadow = false
		Build.ghost(core)
		local round = Instance.new("SpecialMesh")
		round.MeshType = Enum.MeshType.Sphere
		round.Parent = core
	end
	local at = position + Vector3.new(0, top, 0)
	local flame = hidden(model, CFrame.lookAt(at, at - inward), Vector3.new(0.8, 0.4, 0.8))
	local fire = emitter(flame, "fire_main", FLAME, 22, 0.7, 2.4, 0, 3)
	fire.LightEmission = 0.5
	fire.EmissionDirection = Enum.NormalId.Top
	fire.Size = NumberSequence.new(2.4, 0.5)
	local light = Instance.new("SpotLight")
	light.Color = FLAME
	light.Face = Enum.NormalId.Front
	light.Angle = 150
	light.Range = 20
	light.Brightness = 3
	light.Shadows = false
	light.Parent = flame
	CollectionService:AddTag(light, "Torche")
end

function Scenery.build(model: Model, center: Vector3, biome: Abyss.Biome, ceiling: number)
	floor(model, center, biome)
	local radius = Abyss.Radius
	local function around(i: number, count: number, turn: number, distance: number, height: number): (Vector3, Vector3)
		local angle = i * 2 * math.pi / count + turn
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		return center + out * distance + Vector3.new(0, height, 0), -out
	end
	-- Angles choisis entre les cristaux et les rochers d'Arena (17° et 0° modulo 60°).
	for i = 1, 6 do
		torch(model, around(i, 6, math.rad(34), radius - 2, 0))
	end
	-- Tout ce qui suit reste contre les parois ou au plafond, loin du combat.
	for i = 1, 8 do
		local position, inward = around(i, 8, 0.15, 24 + (i % 2) * 14, ceiling)
		Props.place(model, "grotte_stalactites", CFrame.lookAt(position, position + inward), biome)
	end
	for i = 1, 3 do
		local position, inward = around(i, 3, math.rad(47), radius - 3, 0)
		Props.place(model, "grotte_champignons", CFrame.lookAt(position, position + inward), biome)
	end
	-- Brume rasante près des parois et poussière dans l'air.
	for i = 1, 6 do
		local mist = hidden(model, CFrame.new((around(i, 6, 0, radius - 7, 0.5))), Vector3.new(14, 0.5, 14))
		emitter(mist, "smoke_main", biome.glow:Lerp(biome.rock, 0.6), 1.5, 6, 7, 0.88, 0.4)
	end
	local air = hidden(model, CFrame.new(center + Vector3.new(0, 9, 0)), Vector3.new(radius * 1.6, 14, radius * 1.6))
	emitter(air, "sparkles_main", biome.glow:Lerp(WHITE, 0.4), 14, 7, 0.22, 0.35, 0.8)
end

return Scenery
