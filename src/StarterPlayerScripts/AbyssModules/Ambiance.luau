--!strict
-- Ambiance locale pendant l'expédition (restaurée exactement à la sortie), torches et soins.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Particles = require(script.Parent.Particles)

local player = Players.LocalPlayer

local Ambiance = {}

local PROPERTIES = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "FogColor", "FogStart", "FogEnd", "ExposureCompensation" }

-- Une teinte par biome, dans l'ordre de Abyss.Biomes. Peu de luminosité : le personnage ne doit pas brûler.
local LOOKS = {
	{ tint = Color3.fromRGB(225, 238, 255), contrast = 0.1, saturation = 0.18, start = 45, stop = 185 },
	{ tint = Color3.fromRGB(255, 232, 214), contrast = 0.14, saturation = 0.2, start = 40, stop = 170 },
	{ tint = Color3.fromRGB(232, 248, 255), contrast = 0.08, saturation = 0.06, start = 35, stop = 165 },
	{ tint = Color3.fromRGB(242, 224, 255), contrast = 0.14, saturation = 0.24, start = 50, stop = 180 },
}

local saved: { [string]: any }? = nil
local setAside: { Instance } = {}
local grading: ColorCorrectionEffect? = nil
local light: Attachment? = nil -- porte la lumière, au-dessus de la tête pour ne pas éblouir
local flames: { [PointLight]: number } = {} -- luminosité d'origine
local scanAt = 0
local health = math.huge

function Ambiance.apply(biomeIndex: number)
	local index = (biomeIndex - 1) % #Abyss.Biomes + 1
	local biome = Abyss.Biomes[index]
	local look = LOOKS[(index - 1) % #LOOKS + 1]
	local target = Lighting :: any
	if not saved then
		local values: { [string]: any } = {}
		for _, name in PROPERTIES do
			values[name] = target[name]
		end
		saved = values
		-- L'atmosphère remplacerait le brouillard et les effets de l'île éblouiraient : on les met de côté.
		for _, child in Lighting:GetChildren() do
			if child:IsA("Atmosphere") or child:IsA("PostEffect") then
				table.insert(setAside, child)
				child.Parent = nil
			end
		end
		local effect = Instance.new("ColorCorrectionEffect")
		effect.Parent = Lighting
		grading = effect
	end
	if grading then
		grading.TintColor = look.tint
		grading.Contrast = look.contrast
		grading.Saturation = look.saturation
		grading.Brightness = -0.02
	end
	Lighting.Ambient = biome.glow:Lerp(Color3.new(0.3, 0.3, 0.35), 0.72)
	Lighting.OutdoorAmbient = biome.rock
	Lighting.Brightness = 1
	Lighting.ClockTime = 0
	Lighting.ExposureCompensation = -0.3
	Lighting.FogColor = biome.rock:Lerp(biome.glow, 0.12):Lerp(Color3.new(0, 0, 0), 0.55)
	Lighting.FogStart = look.start
	Lighting.FogEnd = look.stop
end

local function flicker(now: number)
	if now >= scanAt then
		scanAt = now + 1
		for flame in flames do
			if not flame.Parent then
				flames[flame] = nil
			end
		end
		for _, item in CollectionService:GetTagged("Torche") do
			if item:IsA("PointLight") and not flames[item] then
				flames[item] = item.Brightness
			end
		end
	end
	local i = 0
	for flame, base in flames do
		i += 1
		flame.Brightness = base * (1 + math.noise(now * 7, i * 3.7) * 0.6)
	end
end

-- La lumière suit le personnage, y compris après une réapparition.
function Ambiance.step()
	if not saved then
		return
	end
	flicker(os.clock())
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and root and root:IsA("BasePart") then
		-- Soin reçu (fin d'étage, vampire, phénix) : étincelles vertes.
		if humanoid.Health >= health + 4 then
			Particles.burst("heal", root.Position - Vector3.new(0, 2, 0))
		end
		health = humanoid.Health
	end
	if root and (not light or light.Parent ~= root) then
		if light then
			light:Destroy()
		end
		local holder = Instance.new("Attachment")
		holder.Position = Vector3.new(0, 10, 0)
		local lamp = Instance.new("PointLight")
		lamp.Range = 34
		lamp.Brightness = 0.2
		lamp.Color = Color3.fromRGB(255, 236, 200)
		lamp.Parent = holder
		holder.Parent = root
		light = holder
	end
end

function Ambiance.restore()
	local values = saved
	if not values then
		return
	end
	saved = nil
	health = math.huge
	table.clear(flames)
	local target = Lighting :: any
	for name, value in values do
		target[name] = value
	end
	if grading then
		grading:Destroy()
		grading = nil
	end
	for _, effect in setAside do
		effect.Parent = Lighting
	end
	table.clear(setAside)
	if light then
		light:Destroy()
		light = nil
	end
end

return Ambiance
