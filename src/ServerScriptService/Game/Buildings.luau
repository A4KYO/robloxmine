--!strict
-- Les 14 bâtiments : modèles Blender s'ils sont importés, sinon pièces de base. Chacun tient dans un carré de 12 x 12 studs.
-- Les pièces animées portent les attributs Anim / BaseCFrame (animées côté client).

local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")

local Build = require(script.Parent.Build)
local Meshes = require(script.Parent.Meshes)

local WOOD = Color3.fromRGB(150, 98, 56)
local DARK_WOOD = Color3.fromRGB(105, 68, 40)
local PLANK = Color3.fromRGB(226, 196, 142)
local GREY = Color3.fromRGB(150, 155, 165)
local LIGHT = Color3.fromRGB(215, 220, 228)
local BLACK = Color3.fromRGB(40, 40, 48)
local YELLOW = Color3.fromRGB(255, 215, 70)
local BLUE = Color3.fromRGB(45, 125, 225)
local PURPLE = Color3.fromRGB(150, 80, 220)
local RED = Color3.fromRGB(220, 60, 60)
local WHITE = Color3.fromRGB(245, 245, 240)
local WATER = Color3.fromRGB(90, 200, 255)

local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon

local Buildings = {}

type Builder = (model: Model, origin: CFrame) -> ()

local function box(model: Model, o: CFrame, x: number, y: number, z: number, sx: number, sy: number, sz: number, color: Color3, material: Enum.Material?): Part
	return Build.part(model, o * CFrame.new(x, y, z), Vector3.new(sx, sy, sz), color, material)
end

local function cyl(model: Model, o: CFrame, x: number, y: number, z: number, height: number, diameter: number, color: Color3, material: Enum.Material?): Part
	return Build.cylinder(model, o * CFrame.new(x, y, z), height, diameter, color, material)
end

local animate = Build.animate

local builders: { Builder } = {
	function(m, o) -- Foreuse à manivelle
		box(m, o, 0, 0.3, 0, 5, 0.6, 5, DARK_WOOD, Enum.Material.WoodPlanks)
		cyl(m, o, 0, 3.6, 0, 6, 1.6, WOOD, Enum.Material.Wood)
		cyl(m, o, 0, 7.2, 0, 1.4, 3, GREY, METAL)
		animate(box(m, o, 0, 8.2, 0, 5, 0.5, 0.6, BLACK, METAL), "Spin")
		box(m, o, 3.4, 0.8, 3, 1.4, 1, 1.4, GREY, Enum.Material.Slate)
	end,
	function(m, o) -- Chemin de planches
		for i = -2, 2 do
			box(m, o, 0, 0.2, i * 2.2, 9, 0.4, 1.9, PLANK, Enum.Material.WoodPlanks)
		end
		for _, x in { -4.8, 4.8 } do
			box(m, o, x, 0.3, 0, 0.5, 0.6, 11, DARK_WOOD, Enum.Material.Wood)
		end
	end,
	function(m, o) -- Foreuse à vapeur
		box(m, o, 0, 1.5, 0, 6, 3, 5, GREY, METAL)
		box(m, o, -0.5, 4, 0, 4, 2, 4, LIGHT, METAL)
		cyl(m, o, 1, 6.5, 0, 3, 1.4, BLACK, METAL)
		cyl(m, o, 1, 8.2, 0, 0.4, 2, BLACK, METAL)
		animate(cyl(m, o, -1.5, 6, 0, 2, 1.8, RED, METAL), "Bob")
		cyl(m, o, 0, 1.2, -3, 2.4, 1, BLACK, METAL)
	end,
	function(m, o) -- Cabane du mineur
		box(m, o, 0, 3, 0, 8, 6, 7, WOOD, Enum.Material.WoodPlanks)
		local roof = Vector3.new(9, 3, 4.2)
		Build.wedge(m, o * CFrame.new(0, 7.5, -2.1), roof, RED, Enum.Material.Slate)
		Build.wedge(m, o * CFrame.new(0, 7.5, 2.1) * CFrame.Angles(0, math.pi, 0), roof, RED, Enum.Material.Slate)
		box(m, o, 0, 2, -3.55, 2.2, 4, 0.2, DARK_WOOD, Enum.Material.Wood)
		for _, x in { -2.6, 2.6 } do
			box(m, o, x, 3.6, -3.55, 1.6, 1.6, 0.2, YELLOW, NEON)
		end
		box(m, o, 2.5, 8.6, 1.5, 1, 2.4, 1, GREY, Enum.Material.Brick)
	end,
	function(m, o) -- Foreuse électrique
		cyl(m, o, 0, 0.5, 0, 1, 6, BLACK, METAL)
		cyl(m, o, 0, 5.5, 0, 9, 2, GREY, METAL)
		for _, y in { 3, 5.5, 8 } do
			cyl(m, o, 0, y, 0, 0.4, 2.6, BLUE, NEON)
		end
		Build.ball(m, o * CFrame.new(0, 11, 0), 2.6, YELLOW, NEON)
		animate(box(m, o, 0, 1.6, 0, 7, 0.6, 1, YELLOW, METAL), "Spin")
	end,
	function(m, o) -- Lampadaire
		cyl(m, o, 0, 0.4, 0, 0.8, 2.4, BLACK, METAL)
		cyl(m, o, 0, 5, 0, 9, 0.7, BLACK, METAL)
		local bulb = Build.ball(m, o * CFrame.new(0, 10.2, 0), 2, YELLOW, NEON)
		local light = Instance.new("PointLight")
		light.Color = YELLOW
		light.Range = 18
		light.Parent = bulb
		cyl(m, o, 0, 11.4, 0, 0.4, 2.4, BLACK, METAL)
	end,
	function(m, o) -- Wagonnet
		for _, z in { -1.8, 1.8 } do
			box(m, o, 0, 0.2, z, 11, 0.4, 0.5, GREY, METAL)
		end
		for _, x in { -2, 2 } do
			Build.cylinder(m, o * CFrame.new(x, 1.2, 0) * CFrame.Angles(math.rad(90), 0, 0), 4.2, 1.8, BLACK, METAL)
		end
		box(m, o, 0, 3, 0, 7, 2.6, 4, DARK_WOOD, Enum.Material.Wood)
		for i, x in { -2, 0.2, 2.2 } do
			local ore = box(m, o, x, 4.6, (i - 2) * 0.6, 1.4, 1.6, 1.4, if i == 2 then PURPLE else WATER, NEON)
			ore.CFrame *= CFrame.Angles(0.5, i, 0.4)
		end
	end,
	function(m, o) -- Clôture de bois
		for _, z in { -4.5, 4.5 } do
			for i = -2, 2 do
				box(m, o, i * 2.6, 1.8, z, 0.7, 3.6, 0.7, WOOD, Enum.Material.Wood)
				Build.ball(m, o * CFrame.new(i * 2.6, 3.8, z), 0.9, DARK_WOOD, Enum.Material.Wood)
			end
			for _, y in { 1.3, 2.7 } do
				box(m, o, 0, y, z, 11, 0.4, 0.4, PLANK, Enum.Material.Wood)
			end
		end
	end,
	function(m, o) -- Foreuse hydraulique
		box(m, o, 0, 2.5, 0, 5, 5, 5, BLUE, METAL)
		box(m, o, 0, 5.3, 0, 5.6, 0.6, 5.6, BLACK, METAL)
		for _, x in { -3.8, 3.8 } do
			cyl(m, o, x, 4, 0, 6, 1.2, GREY, METAL)
			animate(cyl(m, o, x, 7.5, 0, 2.6, 1.8, YELLOW, METAL), "Bob")
		end
		animate(cyl(m, o, 0, 7, 0, 2.6, 2.4, LIGHT, METAL), "Bob")
		box(m, o, 0, 2.8, -2.55, 2.4, 1.4, 0.2, WATER, NEON)
	end,
	function(m, o) -- Fontaine
		cyl(m, o, 0, 0.7, 0, 1.4, 11, LIGHT, Enum.Material.Marble)
		cyl(m, o, 0, 1.5, 0, 0.3, 9.6, WATER, NEON)
		cyl(m, o, 0, 3, 0, 3.4, 1.6, LIGHT, Enum.Material.Marble)
		cyl(m, o, 0, 4.8, 0, 0.6, 5, LIGHT, Enum.Material.Marble)
		cyl(m, o, 0, 5.2, 0, 0.3, 4.2, WATER, NEON)
		animate(Build.ball(m, o * CFrame.new(0, 7, 0), 1.6, WATER, Enum.Material.Glass), "Bob")
	end,
	function(m, o) -- Tour de forage
		for _, x in { -3, 3 } do
			for _, z in { -3, 3 } do
				box(m, o, x, 6, z, 0.8, 12, 0.8, GREY, METAL)
			end
		end
		box(m, o, 0, 12.4, 0, 8, 0.8, 8, BLACK, Enum.Material.DiamondPlate)
		cyl(m, o, 0, 15.5, 0, 6, 2, GREY, METAL)
		cyl(m, o, 0, 21, 0, 5, 0.6, RED, METAL)
		animate(box(m, o, 0, 18.7, 0, 6, 0.4, 1, YELLOW, METAL), "Spin")
		animate(cyl(m, o, 0, 5, 0, 8, 1.6, LIGHT, METAL), "Bob")
	end,
	function(m, o) -- Pont suspendu
		for _, x in { -4.5, 4.5 } do
			for _, z in { -2.4, 2.4 } do
				box(m, o, x, 4.5, z, 1, 9, 1, DARK_WOOD, Enum.Material.Wood)
			end
		end
		box(m, o, 0, 2.5, 0, 10, 0.5, 4, PLANK, Enum.Material.WoodPlanks)
		for _, z in { -2.4, 2.4 } do
			for _, side in { -1, 1 } do
				local from = o:PointToWorldSpace(Vector3.new(side * 4.5, 8.8, z))
				local to = o:PointToWorldSpace(Vector3.new(0, 4, z))
				local length = (to - from).Magnitude
				Build.part(m, CFrame.lookAt((from + to) / 2, to), Vector3.new(0.2, 0.2, length), BLACK, METAL)
			end
		end
		for _, x in { -5.4, 5.4 } do
			box(m, o, x, 1.2, 0, 1.2, 2.4, 4, WOOD, Enum.Material.Wood)
		end
	end,
	function(m, o) -- Usine de cristal
		box(m, o, -2.8, 2.5, 1, 5, 5, 7, PURPLE)
		box(m, o, 2.4, 3.5, 1.5, 5, 7, 6, PURPLE:Lerp(BLACK, 0.2))
		box(m, o, 0, 1.5, -3.8, 8, 3, 3, PURPLE:Lerp(WHITE, 0.25))
		cyl(m, o, 2.4, 9.5, 2.5, 5, 2, LIGHT, METAL)
		cyl(m, o, 2.4, 12.2, 2.5, 0.5, 2.6, BLACK, METAL)
		for _, x in { -2.5, 0, 2.5 } do
			box(m, o, x, 1.7, -5.35, 1.4, 1.4, 0.2, YELLOW, NEON)
		end
		local gem = box(m, o, -2.8, 7.4, 1, 2, 2, 2, WATER, NEON)
		gem.CFrame *= CFrame.Angles(math.rad(45), 0, math.rad(45))
		animate(gem, "Spin")
	end,
	function(m, o) -- Phare de la mine
		cyl(m, o, 0, 0.8, 0, 1.6, 8, GREY, Enum.Material.Slate)
		for i = 0, 4 do
			cyl(m, o, 0, 3.1 + i * 3, 0, 3, 5.6 - i * 0.4, if i % 2 == 0 then WHITE else RED)
		end
		cyl(m, o, 0, 16.3, 0, 0.4, 5.6, BLACK, METAL)
		local lamp = cyl(m, o, 0, 17.5, 0, 2, 3, YELLOW, NEON)
		local light = Instance.new("PointLight")
		light.Color = YELLOW
		light.Range = 30
		light.Parent = lamp
		animate(box(m, o, 0, 17.5, 0, 6, 0.8, 0.8, YELLOW, NEON), "Spin")
		for i = 0, 3 do -- cône en disques
			cyl(m, o, 0, 19 + i * 0.8, 0, 0.8, 4.6 - i * 1.2, RED)
		end
	end,
}

-- Boîtes de collision des modèles, dans le repère du manifeste : { x, y, z, sx, sy, sz, yaw? }.
local COLLIDERS: { { { number } } } = {
	{ { 0, 0.3, 0, 9, 0.6, 9.5 }, { 0, 4.6, 0, 5.4, 8, 5.4 } },
	{ { 0, 0.22, 0, 11, 0.44, 11.6 } }, -- chemin : assez bas pour marcher dessus
	{ { 0, 3, 0, 9.4, 6, 5.6 } },
	{ { 0, 3, 0, 8.4, 6, 7.4 }, { 0, 8, 0, 9.6, 4, 8.2 } },
	{ { 0, 0.95, 0, 7, 1.9, 7 }, { 0, 6.9, 0, 3.6, 10, 3.6 } },
	{ { 0, 0.7, 0, 3.4, 1.4, 3.4 }, { 0, 6.4, 0, 1, 10, 1 } },
	{ { 0, 0.35, 0, 11.4, 0.7, 5 }, { 0, 2.9, 0, 8.4, 4.4, 5 } },
	{ { 0, 1.8, -4.5, 11.2, 3.6, 0.8 }, { 0, 1.8, 4.5, 11.2, 3.6, 0.8 } },
	{ { 0, 3.2, 0, 9.6, 6.4, 7.8 } },
	{ { 0, 1.15, 0, 10.8, 2.3, 10.8 }, { 0, 4, 0, 3, 8, 3 } },
	{ { 0, 9.8, 0, 7, 19.6, 7 } },
	{ { 0, 1.3, 0, 11.2, 2.6, 5.8 } },
	{ { 0, 0.4, 0, 11.6, 0.8, 11 }, { 0, 4.6, 0, 10.6, 7.6, 8 } },
	{ { 0, 1, 0, 9, 2, 9 }, { 0, 12, 0, 6, 20, 6 } },
}

local LIGHT_RANGE: { [number]: number } = { [6] = 18, [14] = 30 }

local function buildMesh(model: Model, key: string, index: number, origin: CFrame)
	local facing = origin * CFrame.Angles(0, math.pi, 0) -- façade du manifeste +Z, jeu -Z
	local lamp: BasePart? = nil
	for _, part in Meshes.place(model, key, facing) do
		if Meshes.key(part) == "glow" then
			lamp = part
		end
	end
	local range = LIGHT_RANGE[index]
	if lamp and range then
		local light = Instance.new("PointLight")
		light.Color = YELLOW
		light.Range = range
		light.Parent = lamp
	end
	for _, c in COLLIDERS[index] do
		local box = Build.part(model, facing * CFrame.new(c[1], c[2], c[3]), Vector3.new(c[4], c[5], c[6]), GREY)
		box.Name = "Collision"
		Build.invisible(box)
	end
end

local function popIn(model: Model, origin: CFrame)
	local info = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	local paused: { BasePart } = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") and part.Transparency < 1 then
			-- L'animation client écraserait le mouvement : elle reprend après l'apparition.
			if CollectionService:HasTag(part, "Animated") then
				CollectionService:RemoveTag(part, "Animated")
				table.insert(paused, part)
			end
			local size, cf = part.Size, part.CFrame
			local offset = cf.Position - origin.Position
			part.Size = size * 0.2
			part.CFrame = cf.Rotation + origin.Position + offset * 0.2
			TweenService:Create(part, info, { Size = size, CFrame = cf }):Play()
		end
	end
	task.delay(0.5, function()
		for _, part in paused do
			CollectionService:AddTag(part, "Animated")
		end
	end)
end

-- origin : centre de l'emplacement, au niveau du sol, avant tourné vers l'allée (-Z).
function Buildings.create(index: number, origin: CFrame, parent: Instance, animated: boolean): Model
	local model = Instance.new("Model")
	model.Name = "Batiment" .. index
	local key = string.format("b%02d", index)
	if Meshes.has(key) then
		buildMesh(model, key, index, origin)
	else
		builders[index](model, origin)
	end
	model.Parent = parent
	if animated then
		popIn(model, origin)
	end
	return model
end

return Buildings
