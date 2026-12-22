--!strict
-- Éclairage local pendant l'expédition, restauré exactement à la sortie.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)

local player = Players.LocalPlayer

local Ambiance = {}

local PROPERTIES = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "FogColor", "FogStart", "FogEnd", "ExposureCompensation" }

local saved: { [string]: any }? = nil
local setAside: { Instance } = {}
local light: Attachment? = nil -- porte la lumière, au-dessus de la tête pour ne pas éblouir

function Ambiance.apply(biomeIndex: number)
	local biome = Abyss.Biomes[(biomeIndex - 1) % #Abyss.Biomes + 1]
	local target = Lighting :: any
	if not saved then
		local values: { [string]: any } = {}
		for _, name in PROPERTIES do
			values[name] = target[name]
		end
		saved = values
		-- L'atmosphère remplacerait le brouillard et le halo éblouirait : on les met de côté.
		for _, child in Lighting:GetChildren() do
			if child:IsA("Atmosphere") or child:IsA("BloomEffect") then
				table.insert(setAside, child)
				child.Parent = nil
			end
		end
	end
	Lighting.Ambient = biome.glow:Lerp(Color3.new(0.3, 0.3, 0.35), 0.75)
	Lighting.OutdoorAmbient = biome.rock
	Lighting.Brightness = 1
	Lighting.ClockTime = 0
	Lighting.ExposureCompensation = -0.3
	Lighting.FogColor = biome.rock:Lerp(Color3.new(0, 0, 0), 0.55)
	Lighting.FogStart = 45
	Lighting.FogEnd = 190
end

-- La lumière suit le personnage, y compris après une réapparition.
function Ambiance.step()
	if not saved then
		return
	end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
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
	local target = Lighting :: any
	for name, value in values do
		target[name] = value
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
