--!strict
-- Décor commun : ciel, île-mine, plot de vente, ponts.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Config.Economy)
local Build = require(script.Parent.Build)
local Decor = require(script.Parent.Decor)
local Meshes = require(script.Parent.Meshes)
local Layout = require(script.Parent.Logic.Layout)

local WOOD = Color3.fromRGB(166, 112, 66)
local ROCK = Color3.fromRGB(105, 92, 110)

local World = {}

local function lighting()
	for _, child in Lighting:GetChildren() do
		if child:IsA("Sky") or child:IsA("Atmosphere") or child:IsA("PostEffect") then
			child:Destroy()
		end
	end
	Lighting.ClockTime = 14.2
	Lighting.Brightness = 2.4
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.2
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	Lighting.Ambient = Color3.fromRGB(120, 110, 140)
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 170)

	Instance.new("Sky").Parent = Lighting

	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.28
	atmosphere.Color = Color3.fromRGB(190, 220, 255)
	atmosphere.Decay = Color3.fromRGB(255, 200, 190)
	atmosphere.Haze = 1
	atmosphere.Parent = Lighting

	local correction = Instance.new("ColorCorrectionEffect")
	correction.Saturation = 0.2
	correction.Contrast = 0.05
	correction.Parent = Lighting

	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.4
	bloom.Threshold = 1.6
	bloom.Parent = Lighting
end

local function mineIsland(parent: Instance)
	local y = Layout.GroundY
	local diameter = Layout.MineRadius * 2
	local top = CFrame.new(0, y - 2, 0)
	local floor = Build.cylinder(parent, top, 4, diameter, Color3.fromRGB(150, 140, 160), Enum.Material.Slate)
	if Meshes.has("mine_island") then
		Build.invisible(floor)
		Meshes.place(parent, "mine_island", CFrame.new(0, y, 0))
	else
		for i, scale in { 0.82, 0.6, 0.38, 0.18 } do
			Build.cylinder(parent, CFrame.new(0, y - 4 - (i - 1) * 9 - 4.5, 0), 9, diameter * scale, ROCK, Enum.Material.Rock)
		end
	end
	Decor.place(parent, CFrame.new(0, y, 0), Layout.mineDecor())
end

local function sellPad(parent: Instance): BasePart
	local y = Layout.GroundY
	local size = Layout.SellSize
	Build.part(parent, CFrame.new(0, y + 0.1, 0), Vector3.new(size + 2, 0.2, size + 2), Color3.fromRGB(255, 255, 255))
	local pad = Build.part(
		parent,
		CFrame.new(0, y + 0.3, 0),
		Vector3.new(size, 0.3, size),
		Color3.fromRGB(80, 230, 110),
		Enum.Material.Neon
	)
	pad.Name = "Vente"
	Build.sign(parent, Vector3.new(0, y + 13, 0), 18, 5, "💰 VENDRE\nMarche sur la plateforme verte")
	return pad
end

local function zones(parent: Instance)
	local y = Layout.GroundY
	for index, crystal in Economy.Crystals do
		local x, z = Layout.zoneCenter(index, #Economy.Crystals)
		local disc = Build.cylinder(
			parent,
			CFrame.new(x, y + 0.05, z),
			0.1,
			Layout.ZoneRadius * 2,
			crystal.color:Lerp(Color3.fromRGB(90, 80, 110), 0.6)
		)
		Build.ghost(disc)
		local pickaxe = Economy.Pickaxes[crystal.tier].name
		Build.sign(parent, Vector3.new(x, y + 12, z), 17, 4.5, `{crystal.name}\nRequis : {pickaxe}`)
	end
end

local function bridge(parent: Instance, slot: number)
	local cx, cz = Layout.islandCenter(slot)
	local direction = Vector3.new(cx, 0, cz).Unit
	local startDistance = Layout.MineRadius - 2
	local endDistance = Layout.IslandDistance - Layout.IslandDepth / 2
	local length = endDistance - startDistance
	local middle = direction * (startDistance + length / 2) + Vector3.new(0, Layout.GroundY, 0)
	local frame = CFrame.lookAt(middle, middle + direction)
	local width = Layout.BridgeWidth

	local solids: { BasePart } = {}
	local function solid(cf: CFrame, size: Vector3, material: Enum.Material)
		table.insert(solids, Build.part(parent, cf, size, WOOD, material))
	end

	-- Très légèrement plus bas que les sols pour éviter le scintillement aux raccords.
	solid(frame * CFrame.new(0, -0.52, 0), Vector3.new(width, 1, length), Enum.Material.WoodPlanks)
	for _, side in { -1, 1 } do
		local x = side * (width / 2 - 0.3)
		solid(frame * CFrame.new(x, 3, 0), Vector3.new(0.4, 0.4, length), Enum.Material.Wood)
		solid(frame * CFrame.new(x, 1.6, 0), Vector3.new(0.3, 0.3, length), Enum.Material.Wood)
		for i = 0, 4 do
			local z = -length / 2 + 0.5 + i * (length - 1) / 4
			solid(frame * CFrame.new(x, 1.6, z), Vector3.new(0.6, 3.2, 0.6), Enum.Material.Wood)
		end
	end

	if Meshes.has("bridge") then
		for _, part in solids do
			Build.invisible(part)
		end
		Meshes.place(parent, "bridge", frame * CFrame.new(0, -0.02, 0))
	end
end

-- Renvoie le plot de vente.
function World.build(parent: Instance): BasePart
	lighting()
	mineIsland(parent)
	zones(parent)
	for slot = 1, Layout.IslandCount do
		bridge(parent, slot)
	end
	return sellPad(parent)
end

return World
