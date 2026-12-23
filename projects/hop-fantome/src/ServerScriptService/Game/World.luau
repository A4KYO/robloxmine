--!strict
-- Construit les collisions dans workspace.Carte et règle l'ambiance. Tout est ancré.
-- Quand un maillage existe (voir Decor), la pièce simple reste pour les collisions mais devient invisible.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Zones = require(ReplicatedStorage.Config.Zones)
local MeshModels = require(ReplicatedStorage.Shared.MeshModels)
local BaseWorld = require(script.Parent.BaseWorld)
local Decor = require(script.Parent.Decor)
local Dressing = require(script.Parent.Logic.Dressing)
local Layout = require(script.Parent.Logic.Layout)

local World = {}

local SEED = 4207
local rgb = Color3.fromRGB
local WIDTH = Zones.HALF_WIDTH * 2 + 120
local MANOR_GROUND = rgb(130, 95, 210)
local TILE = Vector3.new(100, 0, 85) -- maillage « dalle »
local TILE_COLUMNS = 3
local TILE_LIFT = 0.02 -- juste au-dessus du sol de collision

local map: Folder
local built: { BasePart } = {}
local HALF_TURN = CFrame.Angles(0, math.pi, 0) -- façade vers +Z

local function part(name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material?): Part
	local block = Instance.new("Part")
	block.Name = name
	block.Anchored = true
	block.Size = size
	block.CFrame = cframe
	block.Color = color
	block.Material = material or Enum.Material.SmoothPlastic
	block.TopSurface = Enum.SurfaceType.Smooth
	block.BottomSurface = Enum.SurfaceType.Smooth
	block.Parent = map
	table.insert(built, block)
	return block
end

-- Rend invisibles les pièces construites après `mark` si leur maillage a été posé.
local function replaced(placed: boolean, mark: number)
	if placed then
		for i = mark + 1, #built do
			built[i].Transparency = 1
			built[i].CastShadow = false
		end
	end
end

local function at(x: number, y: number, z: number, yaw: number?): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(0, yaw or 0, 0)
end

local function box(name: string, size: Vector3, position: Vector3, color: Color3, material: Enum.Material?): Part
	return part(name, size, CFrame.new(position), color, material)
end

local function ball(diameter: number, position: Vector3, color: Color3, material: Enum.Material?): Part
	local sphere = box("Boule", Vector3.one * diameter, position, color, material)
	sphere.Shape = Enum.PartType.Ball
	return sphere
end

-- Cylindre debout.
local function column(height: number, diameter: number, base: Vector3, color: Color3, material: Enum.Material?): Part
	local cylinder = part(
		"Colonne",
		Vector3.new(height, diameter, diameter),
		CFrame.new(base + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.rad(90)),
		color,
		material
	)
	cylinder.Shape = Enum.PartType.Cylinder
	return cylinder
end

local function ground(name: string, z0: number, z1: number, color: Color3)
	box("Sol_" .. name, Vector3.new(WIDTH, 4, z1 - z0), Vector3.new(0, -2, (z0 + z1) / 2), color)
	-- Dalles à plots par-dessus, étirées pour remplir exactement le rectangle.
	local rows = math.max(1, math.ceil((z1 - z0) / TILE.Z - 0.01))
	local width, depth = WIDTH / TILE_COLUMNS, (z1 - z0) / rows
	for column = 0, TILE_COLUMNS - 1 do
		for row = 0, rows - 1 do
			local origin = CFrame.new(-WIDTH / 2 + (column + 0.5) * width, TILE_LIFT, z0 + (row + 0.5) * depth)
			Decor.place("dalle", origin, Vector3.new(width / TILE.X, 1, depth / TILE.Z), { ground = color })
		end
	end
end

-- Les falaises du maillage regardent -X : demi-tour du côté gauche pour qu'elles donnent sur le couloir.
-- Modèle dessiné en 44 x 24 x 34.
local function hillMesh(index: number, side: number, z: number, height: number, depth: number, color: Color3): boolean
	local name = if index % 2 == 0 then "colline_a" else "colline_b"
	local origin = at(side * (Zones.HALF_WIDTH + 30), 0, z, if side < 0 then math.pi else 0)
	return Decor.place(name, origin, Vector3.new(1, height / 24, depth / 34), { ground = color })
end

local function hills(rng: Random, z0: number, z1: number, color: Color3)
	for _, side in { -1, 1 } do
		local z = z0
		local index = 0
		while z < z1 - 1 do
			local depth = math.min(34, z1 - z)
			local height = rng:NextInteger(14, 36)
			local mark = #built
			box(
				"Colline",
				Vector3.new(44, height, depth),
				Vector3.new(side * (Zones.HALF_WIDTH + 30), height / 2, z + depth / 2),
				color:Lerp(rgb(70, 50, 110), 0.25),
				Enum.Material.SmoothPlastic
			)
			ball(depth * 0.7, Vector3.new(side * (Zones.HALF_WIDTH + 24), height, z + depth / 2), color:Lerp(rgb(255, 255, 255), 0.12))
			replaced(hillMesh(index, side, z + depth / 2, height, depth, color), mark)
			z += depth
			index += 1
		end
	end
end

local OBSTACLES = {
	prairie = "arbre_prairie",
	foret = "arbre_foret",
	jungle = "arbre_jungle",
	banquise = "glace",
	savane = "rocher_savane",
	volcan = "pic_volcan",
}

-- Les maillages d'obstacle sont dessinés pour un rayon de 3 et une taille de 1.
local function obstacleMesh(spot: Layout.Spot): boolean
	local name = (OBSTACLES :: { [string]: string })[spot.zone]
	-- visage (-Z) tourné vers le manoir, avec un peu de variété
	local origin = at(spot.x, 0, spot.z, (spot.x * 7 + spot.z) % 1 - 0.5)
	return Decor.place(name, origin, Vector3.new(spot.radius / 3, spot.size, spot.radius / 3), { shadow = true })
end

local function obstacle(spot: Layout.Spot)
	local mark = #built
	local base = Vector3.new(spot.x, 0, spot.z)
	local r, s = spot.radius, spot.size
	local zone = spot.zone
	if zone == "prairie" or zone == "foret" or zone == "jungle" then
		local tall = (if zone == "jungle" then 13 elseif zone == "foret" then 10 else 7) * s
		column(tall, r * 0.7, base, rgb(120, 80, 55), Enum.Material.Wood)
		local leaves = if zone == "prairie" then rgb(150, 215, 110) elseif zone == "foret" then rgb(45, 115, 70) else rgb(30, 150, 100)
		ball(r * 2, base + Vector3.new(0, tall, 0), leaves, Enum.Material.Grass)
		ball(r * 1.4, base + Vector3.new(0, tall + r, 0), leaves:Lerp(rgb(255, 255, 255), 0.12), Enum.Material.Grass)
	elseif zone == "banquise" then
		local ice = rgb(170, 225, 255)
		local spike = part("Glace", Vector3.new(r * 1.4, 9 * s, r * 1.4), CFrame.new(base + Vector3.new(0, 4 * s, 0)) * CFrame.Angles(0, spot.z, math.rad(8)), ice, Enum.Material.Ice)
		spike.Transparency = 0.2
		box("Neige", Vector3.new(r * 2, 2, r * 2), base + Vector3.new(0, 1, 0), rgb(245, 250, 255), Enum.Material.Snow)
	elseif zone == "savane" then
		ball(r * 2, base + Vector3.new(0, r * 0.6, 0), rgb(175, 120, 80), Enum.Material.Sandstone)
		ball(r * 1.2, base + Vector3.new(r * 0.5, r * 1.6, 0), rgb(195, 140, 90), Enum.Material.Sandstone)
	else
		ball(r * 2, base + Vector3.new(0, r * 0.6, 0), rgb(45, 35, 45), Enum.Material.Basalt)
		part("Pointe", Vector3.new(r, 8 * s, r), CFrame.new(base + Vector3.new(0, 4 * s, 0)) * CFrame.Angles(math.rad(6), spot.x, 0), rgb(60, 45, 55), Enum.Material.Basalt)
		ball(r * 0.7, base + Vector3.new(0, 8 * s, 0), rgb(255, 120, 30), Enum.Material.Neon)
	end
	replaced(obstacleMesh(spot), mark)
end

local function archway(zone: Zones.Zone)
	local z = zone.z0 + 1
	local wood = rgb(85, 60, 100)
	local mark = #built
	for _, x in { -30, 30 } do
		column(22, 3, Vector3.new(x, 0, z), wood, Enum.Material.Wood)
		ball(4, Vector3.new(x, 23, z), rgb(255, 190, 90), Enum.Material.Neon)
	end
	local beam = box("Arche_" .. zone.id, Vector3.new(58, 6, 2), Vector3.new(0, 23, z), wood, Enum.Material.Wood)
	local sign: BasePart = beam
	if Decor.place("arche", at(0, 0, z), Vector3.one, { shadow = true }) then
		replaced(true, mark)
		-- Panneau invisible à peine plus épais que la poutre (1,9) : le nom reste lisible des deux côtés.
		sign = Decor.slab("Nom_" .. zone.id, Vector3.new(44, 5, 2.2), CFrame.new(0, 23, z), wood)
		sign.Transparency = 1
	end
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back } do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 20
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Font = Enum.Font.FredokaOne
		label.TextScaled = true
		label.TextColor3 = rgb(255, 240, 200)
		label.TextStrokeColor3 = rgb(20, 10, 35)
		label.TextStrokeTransparency = 0
		label.Text = zone.name
		label.Parent = gui
		gui.Parent = sign
	end
end

local function manor()
	local wall, roof, glow = rgb(95, 80, 125), rgb(50, 35, 70), rgb(255, 210, 110)
	local mark = #built
	-- corps central, derrière l'autel : rien devant les tirs
	box("Manoir", Vector3.new(44, 22, 14), Vector3.new(0, 11, -66), wall, Enum.Material.WoodPlanks)
	box("Toit", Vector3.new(48, 3, 18), Vector3.new(0, 23.5, -66), roof, Enum.Material.Slate)
	box("Toit2", Vector3.new(32, 4, 12), Vector3.new(0, 27, -66), roof, Enum.Material.Slate)
	box("Porte", Vector3.new(8, 11, 0.6), Vector3.new(0, 5.5, -58.8), rgb(60, 35, 35), Enum.Material.Wood)
	ball(1.2, Vector3.new(2.5, 5, -58.4), glow, Enum.Material.Neon)
	for _, x in { -16, -8, 8, 16 } do
		for _, y in { 7, 16 } do
			box("Fenetre", Vector3.new(4, 5, 0.5), Vector3.new(x, y, -58.8), glow, Enum.Material.Neon)
		end
	end
	for _, x in { -28, 28 } do
		column(34, 12, Vector3.new(x, 0, -64), wall, Enum.Material.Brick)
		ball(13, Vector3.new(x, 34, -64), roof, Enum.Material.Slate)
		column(6, 1, Vector3.new(x, 39, -64), roof)
		box("Fenetre", Vector3.new(3, 5, 0.5), Vector3.new(x, 24, -57.8), glow, Enum.Material.Neon)
	end
	replaced(Decor.place("manoir", CFrame.new(0, 0, -66) * HALF_TURN, Vector3.one, { shadow = true }), mark)

	for _, side in { -1, 1 } do
		mark = #built
		for index = 0, 4 do
			local x = side * (24 + index * 4)
			box("Cloture", Vector3.new(0.6, 5, 0.6), Vector3.new(x, 2.5, -20), roof, Enum.Material.Metal)
		end
		box("Barre", Vector3.new(17, 0.5, 0.4), Vector3.new(side * 32, 4, -20), roof, Enum.Material.Metal)
		replaced(Decor.place("cloture", at(side * 32, 0, -20), Vector3.one), mark)
		for _, z in { -46, -34 } do
			mark = #built
			box("Tombe", Vector3.new(4, 5, 1.2), Vector3.new(side * 40, 2.5, z), rgb(150, 150, 170), Enum.Material.Slate)
			replaced(Decor.place("tombe", CFrame.new(side * 40, 0, z) * HALF_TURN, Vector3.one), mark)
		end
		mark = #built
		column(8, 1, Vector3.new(side * 12, 0, -20), roof, Enum.Material.Metal)
		local lamp = ball(2.4, Vector3.new(side * 12, 9, -20), glow, Enum.Material.Neon)
		local light = Instance.new("PointLight")
		light.Color = glow
		light.Range = 22
		light.Parent = lamp
		replaced(Decor.place("lampadaire", CFrame.new(side * 12, 0, -20) * HALF_TURN, Vector3.one), mark)
		mark = #built
		ball(5, Vector3.new(side * 19, 2.3, -52), rgb(255, 130, 40))
		replaced(Decor.place("citrouille", CFrame.new(side * 19, 0, -52) * HALF_TURN, Vector3.one), mark)
	end
end

local function altar()
	local spawn = Zones.SPAWN
	local mark = #built
	column(0.3, 16, Vector3.new(spawn.X, 0, spawn.Z), rgb(70, 50, 100), Enum.Material.Slate)
	local rune = column(0.4, 11, Vector3.new(spawn.X, 0, spawn.Z), rgb(130, 255, 220), Enum.Material.Neon)
	rune.Transparency = 0.35
	local light = Instance.new("PointLight")
	light.Color = rune.Color
	light.Range = 20
	light.Parent = rune
	replaced(Decor.place("autel", at(spawn.X, 0, spawn.Z), Vector3.one), mark)

	local point = Instance.new("SpawnLocation")
	point.Name = "Autel"
	point.Anchored = true
	point.Size = Vector3.new(8, 0.4, 8)
	point.CFrame = CFrame.lookAt(Vector3.new(spawn.X, 0.3, spawn.Z), Vector3.new(spawn.X, 0.3, spawn.Z + 1))
	point.Transparency = 1
	point.CanCollide = false
	point.Neutral = true
	point.Duration = 0
	point.Parent = map
end

-- Murs hors de `Carte` : ils retiennent les joueurs sans arrêter les fantômes
-- (Roblox ignore CanQuery = false sur une pièce solide).
local function invisibleWalls(z0: number, z1: number)
	local limits = Instance.new("Folder")
	limits.Name = "Limites"
	local function wall(size: Vector3, position: Vector3)
		local block = box("Mur", size, position, rgb(255, 255, 255))
		block.Transparency = 1
		block.CanTouch = false
		block.Parent = limits
	end
	for _, side in { -1, 1 } do
		wall(Vector3.new(2, 300, z1 - z0), Vector3.new(side * (Zones.HALF_WIDTH + 1), 150, (z0 + z1) / 2))
	end
	wall(Vector3.new(WIDTH, 300, 2), Vector3.new(0, 150, z0 - 1))
	wall(Vector3.new(WIDTH, 300, 2), Vector3.new(0, 150, z1 + 1))
	limits.Parent = workspace
end

-- Bandes ondulées aux changements de zone et plaques de chemin : à des hauteurs distinctes, sans chevauchement.
local function groundDetails(rng: Random)
	local previous = MANOR_GROUND
	local segments = 16
	local length = (Zones.HALF_WIDTH * 2) / segments
	for _, zone in Zones.List do
		local phase = rng:NextNumber() * math.pi * 2
		for i = 0, segments - 1 do
			local x = -Zones.HALF_WIDTH + (i + 0.5) * length
			local reach = 4.5 + math.sin(i * 0.9 + phase) * 3
			Decor.slab("Lisiere", Vector3.new(length, 0.2, reach), CFrame.new(x, -0.06, zone.z0 - reach / 2), zone.ground)
			local thin = 1 + math.cos(i * 1.7 + phase) * 0.8
			local color = previous:Lerp(zone.ground, 0.5)
			Decor.slab("Lisiere", Vector3.new(length, 0.2, thin), CFrame.new(x, -0.05, zone.z0 - reach - thin / 2), color)
		end
		previous = zone.ground
	end
	local function path(z0: number, z1: number, color: Color3)
		local tone = color:Lerp(rgb(215, 180, 140), 0.35)
		local z = z0
		while z < z1 do
			local size = Vector3.new(rng:NextNumber(6, 10), 0.2, rng:NextNumber(5, 9))
			local yaw = rng:NextNumber(-0.2, 0.2)
			Decor.slab("Chemin", size, at(rng:NextNumber(-2.5, 2.5), -0.04, z, yaw), tone)
			z += 14
		end
	end
	path(-13, -4, MANOR_GROUND)
	for _, zone in Zones.List do
		path(zone.z0 + 9, zone.z1 - 16, zone.ground)
	end
end

local ZONE_SEED = 911

-- Petits décors, volcan du fond et nuages : visuels seulement.
local function dressing(spots: { Layout.Spot }, first: number, last: number)
	local rng = Random.new(ZONE_SEED)
	local function random(): number
		return rng:NextNumber()
	end
	for _, item in Dressing.place(random, spots) do
		Decor.place(item.model, at(item.x, 0, item.z, item.yaw), Vector3.one * item.scale)
	end
	if MeshModels.has("volcan") then
		local low, high = MeshModels.bounds("volcan")
		local center = last + (high.Z - low.Z) / 2 + 12
		Decor.slab("Sol_fond", Vector3.new(WIDTH, 4, (center - last) * 2), CFrame.new(0, -2, center + 1), rgb(100, 40, 52))
		Decor.place("volcan", at(0, 0, center), Vector3.one, { shadow = true })
	else
		-- Sans maillage : une dalle de sol et un pan de roche ferment la vue (le mur invisible retient déjà).
		local rock = rgb(100, 40, 52)
		Decor.slab("Sol_fond", Vector3.new(WIDTH, 4, 16), CFrame.new(0, -2, last + 8), rock)
		Decor.slab("Paroi_fond", Vector3.new(WIDTH, 60, 4), CFrame.new(0, 28, last + 18), rock)
	end
	for _, cloud in Dressing.clouds(random, first, last) do
		Decor.place("nuage", at(cloud.x, cloud.y, cloud.z, cloud.yaw), Vector3.one * cloud.scale)
	end
end

-- Plein jour vif (la pleine lune assombrit, voir Moon).
local function ambiance()
	Lighting.ClockTime = 14
	Lighting.Brightness = 2.8
	Lighting.Ambient = rgb(150, 150, 165)
	Lighting.OutdoorAmbient = rgb(175, 180, 195)
	Lighting.EnvironmentDiffuseScale = 0.5
	Lighting.EnvironmentSpecularScale = 0.5
	local atmosphere = Instance.new("Atmosphere")
	atmosphere.Density = 0.18
	atmosphere.Offset = 0.1
	atmosphere.Color = rgb(200, 225, 255)
	atmosphere.Decay = rgb(140, 180, 235)
	atmosphere.Glare = 0.1
	atmosphere.Haze = 0.6
	atmosphere.Parent = Lighting
	local colors = Instance.new("ColorCorrectionEffect")
	colors.Name = "HopJour"
	colors.Saturation = 0.15
	colors.Contrast = 0.05
	colors.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "HopEclat"
	bloom.Intensity = 0.3
	bloom.Size = 16
	bloom.Threshold = 1.6
	bloom.Parent = Lighting
end

-- Renvoie le dossier du décor et les obstacles (pour les trajets du troupeau).
function World.build(): (Folder, { Layout.Spot })
	map = Instance.new("Folder")
	map.Name = "Carte"
	table.clear(built)
	Decor.start()
	local rng = Random.new(SEED)
	local first, last = -Zones.MANOR_DEPTH, Zones.List[#Zones.List].z1

	ground("manoir", first, 0, MANOR_GROUND)
	hills(rng, first, 0, MANOR_GROUND)
	for _, zone in Zones.List do
		ground(zone.id, zone.z0, zone.z1, zone.ground)
		hills(rng, zone.z0, zone.z1, zone.ground)
		archway(zone)
	end
	local layoutRng = Random.new(SEED)
	local spots = Layout.obstacles(function()
		return layoutRng:NextNumber()
	end)
	for _, spot in spots do
		obstacle(spot)
	end
	manor()
	altar()
	-- Lisières et chemin se battraient avec les dalles : repli seulement.
	if not MeshModels.has("dalle") then
		groundDetails(Random.new(SEED + 1))
	end
	dressing(spots, first, last)
	invisibleWalls(first, last)
	ambiance()
	map.Parent = workspace
	BaseWorld.build().Parent = workspace -- en dernier : ne prend jamais le budget du reste du décor
	Decor.finish()
	return map, spots
end

return World
