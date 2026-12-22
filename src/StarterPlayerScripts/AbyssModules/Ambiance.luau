--!strict
-- Éclairage local pendant l'expédition, restauré exactement à la sortie.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)

local player = Players.LocalPlayer

local Ambiance = {}

local PROPERTIES = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "FogColor", "FogStart", "FogEnd" }

local saved: { [string]: any }? = nil
local atmospheres: { Instance } = {}
local light: PointLight? = nil

function Ambiance.apply(biomeIndex: number)
	local biome = Abyss.Biomes[(biomeIndex - 1) % #Abyss.Biomes + 1]
	local target = Lighting :: any
	if not saved then
		local values: { [string]: any } = {}
		for _, name in PROPERTIES do
			values[name] = target[name]
		end
		saved = values
		-- Une atmosphère remplacerait le brouillard : on la met de côté.
		for _, child in Lighting:GetChildren() do
			if child:IsA("Atmosphere") then
				table.insert(atmospheres, child)
				child.Parent = nil
			end
		end
	end
	Lighting.Ambient = biome.glow:Lerp(Color3.new(0.3, 0.3, 0.35), 0.75)
	Lighting.OutdoorAmbient = biome.rock
	Lighting.Brightness = 1
	Lighting.ClockTime = 0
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
		local created = Instance.new("PointLight")
		created.Range = 30
		created.Brightness = 1.2
		created.Color = Color3.fromRGB(255, 236, 200)
		created.Parent = root
		light = created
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
	for _, atmosphere in atmospheres do
		atmosphere.Parent = Lighting
	end
	table.clear(atmospheres)
	if light then
		light:Destroy()
		light = nil
	end
end

return Ambiance
