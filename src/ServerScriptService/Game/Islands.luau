--!strict
-- Les 6 îles de joueur : sol, panneaux, apparition, collecteur, bouton, bâtiments.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Config.Economy)
local Build = require(script.Parent.Build)
local Buildings = require(script.Parent.Buildings)
local Decor = require(script.Parent.Decor)
local Meshes = require(script.Parent.Meshes)
local Rules = require(script.Parent.Logic.EconomyRules)
local Layout = require(script.Parent.Logic.Layout)

export type Island = {
	slot: number,
	frame: CFrame, -- centre au niveau du sol, -Z vers la mine
	spawn: SpawnLocation,
	collector: BasePart,
	button: BasePart,
	ownerLabel: TextLabel,
	collectorLabel: TextLabel,
	buttonLabel: TextLabel,
	buildingsFolder: Folder,
	built: number,
}

local Islands = {}

local function pad(parent: Instance, frame: CFrame, rect: Layout.Rect, color: Color3, material: Enum.Material): Part
	local part = Build.part(parent, frame * CFrame.new(rect.x, 0.3, rect.z), Vector3.new(rect.w, 0.6, rect.d), color, material)
	return part
end

function Islands.create(parent: Instance, slot: number): Island
	local folder = Instance.new("Folder")
	folder.Name = "Ile" .. slot
	folder.Parent = parent

	local cx, cz = Layout.islandCenter(slot)
	local center = Vector3.new(cx, Layout.GroundY, cz)
	local frame = CFrame.lookAt(center, Vector3.new(0, Layout.GroundY, 0))
	local w, d = Layout.IslandWidth, Layout.IslandDepth

	local grass = Color3.fromRGB(110, 200, 90)
	local ground = Build.part(folder, frame * CFrame.new(0, -2, 0), Vector3.new(w, 4, d), grass, Enum.Material.Grass)
	if Meshes.has("island") then
		Build.invisible(ground)
		Meshes.place(folder, "island", frame)
	else
		for i, scale in { 0.8, 0.55, 0.3 } do
			Build.part(
				folder,
				frame * CFrame.new(0, -4 - (i - 1) * 8 - 4, 0),
				Vector3.new(w * scale, 8, d * scale),
				Color3.fromRGB(125, 92, 70),
				Enum.Material.Rock
			)
		end
	end
	Decor.place(folder, frame, Layout.IslandDecor)

	-- Allée.
	local path = Build.part(
		folder,
		frame * CFrame.new(Layout.Path.x, 0.05, Layout.Path.z),
		Vector3.new(Layout.Path.w, 0.1, Layout.Path.d),
		Color3.fromRGB(222, 200, 160),
		Enum.Material.Sand
	)
	Build.ghost(path)

	-- Arche d'entrée avec le nom du propriétaire.
	local signHeight = 15
	if Meshes.has("lantern_arch") then
		-- Cristaux de l'arche face au pont (-Z local).
		Meshes.place(folder, "lantern_arch", frame * CFrame.new(0, 0, Layout.ArchZ) * CFrame.Angles(0, math.pi, 0))
		for _, x in { -8.3, 8.3 } do
			local cf = frame * CFrame.new(x, 7, Layout.ArchZ)
			Build.invisible(Build.part(folder, cf, Vector3.new(2.2, 14, 2.2), Color3.new()))
		end
		signHeight = 18.5 -- au-dessus des pointes de l'arche
	else
		local wood = Color3.fromRGB(150, 98, 56)
		for _, x in { -7, 7 } do
			Build.part(folder, frame * CFrame.new(x, 6, Layout.ArchZ), Vector3.new(1.2, 12, 1.2), wood, Enum.Material.Wood)
		end
		Build.part(folder, frame * CFrame.new(0, 12, Layout.ArchZ), Vector3.new(15.2, 1.2, 1.4), wood, Enum.Material.Wood)
	end
	local ownerLabel = Build.sign(folder, frame:PointToWorldSpace(Vector3.new(0, signHeight, Layout.ArchZ)), 16, 3.5, "Île libre")

	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = Vector3.new(Layout.Spawn.w, 0.4, Layout.Spawn.d)
	spawn.CFrame = frame * CFrame.new(Layout.Spawn.x, 0.2, Layout.Spawn.z)
	spawn.Color = Color3.fromRGB(120, 180, 255)
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Parent = folder

	local collector = pad(folder, frame, Layout.Collector, Color3.fromRGB(255, 200, 50), Enum.Material.Neon)
	local collectorLabel = Build.sign(
		folder,
		frame:PointToWorldSpace(Vector3.new(Layout.Collector.x, 6.5, Layout.Collector.z)),
		9,
		3,
		"Collecteur"
	)

	local button = pad(folder, frame, Layout.Button, Color3.fromRGB(240, 70, 90), Enum.Material.Neon)
	-- Avec les modèles, le panneau se décale pour ne pas couper la fontaine voisine.
	local buttonShift = if Meshes.has("b10") then 0.5 else 2
	local buttonLabel = Build.sign(
		folder,
		frame:PointToWorldSpace(Vector3.new(Layout.Button.x + buttonShift, 5, Layout.Button.z)),
		9,
		3.2,
		"Acheter"
	)

	local buildingsFolder = Instance.new("Folder")
	buildingsFolder.Name = "Batiments"
	buildingsFolder.Parent = folder

	local island: Island = {
		slot = slot,
		frame = frame,
		spawn = spawn,
		collector = collector,
		button = button,
		ownerLabel = ownerLabel,
		collectorLabel = collectorLabel,
		buttonLabel = buttonLabel,
		buildingsFolder = buildingsFolder,
		built = 0,
	}
	Islands.reset(island)
	return island
end

local function refreshButton(island: Island)
	local building = Economy.Buildings[island.built + 1]
	if building then
		island.buttonLabel.Text = `🔨 {building.name}\n{Rules.format(building.price)} Pièces`
		island.button.Color = Color3.fromRGB(240, 70, 90)
	else
		island.buttonLabel.Text = "⭐ Tous les bâtiments\nsont construits !"
		island.button.Color = Color3.fromRGB(150, 150, 160)
	end
end

function Islands.setOwner(island: Island, name: string?)
	island.ownerLabel.Text = if name then `Île de {name}` else "Île libre"
end

function Islands.setCollector(island: Island, amount: number)
	island.collectorLabel.Text = `Collecteur\n{Rules.format(amount)} Pièces`
end

-- Affiche les `count` premiers bâtiments. `animated` : petite apparition pour un achat.
function Islands.setBuildings(island: Island, count: number, animated: boolean)
	if count < island.built then
		island.buildingsFolder:ClearAllChildren()
		island.built = 0
	end
	while island.built < count do
		island.built += 1
		local rect = Layout.plot(island.built)
		-- Façade tournée vers l'allée centrale.
		local yaw = if rect.x < 0 then math.rad(-90) else math.rad(90)
		local origin = island.frame * CFrame.new(rect.x, 0, rect.z) * CFrame.Angles(0, yaw, 0)
		Buildings.create(island.built, origin, island.buildingsFolder, animated)
	end
	refreshButton(island)
end

function Islands.reset(island: Island)
	Islands.setBuildings(island, 0, false)
	Islands.setOwner(island, nil)
	Islands.setCollector(island, 0)
end

return Islands
