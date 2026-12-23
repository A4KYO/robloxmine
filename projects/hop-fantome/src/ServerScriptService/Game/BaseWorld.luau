--!strict
-- Construit les 8 bases dans le dossier `Bases`, hors de `Carte` : les tirs passent à travers.
-- Repères locaux : x le long de l'entrée, y depuis le sol, depth de l'entrée vers la colline.
-- Les cylindres (Socle_*, Collecte) sont couchés puis redressés : leur hauteur est Size.X.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Base = require(ReplicatedStorage.Config.Base)
local Decor = require(script.Parent.Decor)

local BaseWorld = {}

local rgb = Color3.fromRGB
local STONE = rgb(74, 50, 126)
local STONE_DARK = rgb(50, 32, 88)
local FLOOR = rgb(98, 66, 164)
local AISLE = rgb(136, 106, 204) -- les teintes claires éblouissent en plein jour
local AISLE_LIGHT = rgb(166, 138, 224)
local PEDESTAL = rgb(172, 156, 210)
local GOLD = rgb(255, 196, 50)
local GLOW = rgb(255, 214, 90)

-- Une couleur par base, bien distincte de ses voisines.
local ACCENTS = {
	rgb(255, 138, 36),
	rgb(40, 208, 214),
	rgb(255, 92, 168),
	rgb(98, 218, 72),
	rgb(242, 66, 72),
	rgb(255, 112, 84),
	rgb(236, 226, 70),
	rgb(204, 112, 255),
}

local FLOOR_TOP = Base.FLOOR_TOP
local HALF = Base.WIDTH / 2
local DEPTH = Base.DEPTH
local WALL = 0.8
local WALL_TOP = 3.1
local BACK_TOP = 4.8
local BACK = DEPTH + 0.4 -- milieu du mur du fond
local BEAM = 9.3 -- poutre du portail, au-dessus des têtes
local SIGN = Vector3.new(14, 3.5, 1)
local UPRIGHT = CFrame.Angles(0, 0, math.pi / 2)
local TO_ALTAR = CFrame.Angles(0, math.pi, 0) -- façade (-Z) vers l'entrée

local function build(index: number, parent: Instance)
	local origin = Base.origin(index)
	local accent = ACCENTS[index]
	local folder = Instance.new("Folder")
	folder.Name = "Base_" .. index

	local function part(name: string, size: Vector3, cframe: CFrame, color: Color3, solid: boolean?): Part
		local block = Instance.new("Part")
		block.Name = name
		block.Anchored = true
		block.CanCollide = solid == true
		block.CanQuery = solid == true
		block.CanTouch = false
		block.CastShadow = solid == true
		block.Material = Enum.Material.SmoothPlastic
		block.TopSurface = Enum.SurfaceType.Smooth
		block.BottomSurface = Enum.SurfaceType.Smooth
		block.Size = size
		block.CFrame = origin * cframe
		block.Color = color
		block.Parent = folder
		return block
	end

	-- Bloc posé entre deux hauteurs.
	local function box(name: string, x: number, depth: number, width: number, length: number, low: number, top: number, color: Color3, solid: boolean?): Part
		return part(name, Vector3.new(width, top - low, length), CFrame.new(x, (low + top) / 2, -depth), color, solid)
	end

	local function disc(name: string, x: number, depth: number, diameter: number, low: number, top: number, color: Color3, solid: boolean?): Part
		local size = Vector3.new(top - low, diameter, diameter)
		local cylinder = part(name, size, CFrame.new(x, (low + top) / 2, -depth) * UPRIGHT, color, solid)
		cylinder.Shape = Enum.PartType.Cylinder
		return cylinder
	end

	-- Boudin arrondi le long de l'axe X local de `cframe`.
	local function roll(name: string, length: number, diameter: number, cframe: CFrame, color: Color3): Part
		local cylinder = part(name, Vector3.new(length, diameter, diameter), cframe, color)
		cylinder.Shape = Enum.PartType.Cylinder
		return cylinder
	end

	local function ball(x: number, y: number, depth: number, diameter: number, color: Color3): Part
		local sphere = part("Boule", Vector3.one * diameter, CFrame.new(x, y, -depth), color)
		sphere.Shape = Enum.PartType.Ball
		return sphere
	end

	-- Sol à deux marches (0,4 puis 0,3), allée claire et damier sous les socles.
	box("Marche", 0, 21.4, Base.WIDTH + 1.2, DEPTH + 2.6, -0.5, 0.4, accent, true)
	box("Sol", 0, 21.4, Base.WIDTH + 0.2, DEPTH + 1.8, -0.4, FLOOR_TOP, FLOOR, true)
	box("Allee", 0, 20.8, 6, 41.4, 0, FLOOR_TOP + 0.1, AISLE, true)
	for step = 0, 7 do
		box("Plot", 0, 11.2 + step * 4, 2.8, 2.8, 0.3, FLOOR_TOP + 0.2, AISLE_LIGHT)
	end

	-- Socles ronds à deux étages, tous de la même hauteur.
	for slot = 1, Base.MAX_SLOTS do
		local spot = Base.pedestal(slot)
		local x, depth = spot.X, -spot.Z
		local row = math.ceil(slot / 2)
		if (row + slot) % 2 == 0 then
			box("Damier", x, depth, 5, 5.6, 0.2, FLOOR_TOP + 0.08, FLOOR:Lerp(accent, 0.45))
		end
		disc("Pied", x, depth, 4.8, 0.2, 1.35, accent, true)
		disc("Socle_" .. slot, x, depth, 4.1, 0.2, Base.PEDESTAL_TOP, PEDESTAL, true)
	end

	-- Dalle de collecte : bord lumineux, disque doré, cœur lumineux.
	local pad = disc("Collecte", 0, Base.PAD_OFFSET, Base.PAD_RADIUS * 2, 0.2, FLOOR_TOP + 0.2, GLOW, true)
	pad.Material = Enum.Material.Neon
	pad.CastShadow = false
	local light = Instance.new("PointLight")
	light.Color = GLOW
	light.Range = 14
	light.Parent = pad
	disc("Piece", 0, Base.PAD_OFFSET, 5.7, 0.3, FLOOR_TOP + 0.3, GOLD)
	disc("Coeur", 0, Base.PAD_OFFSET, 2.4, 0.4, FLOOR_TOP + 0.4, GLOW).Material = Enum.Material.Neon

	-- Murs bas à dessus arrondi, pilastres à boule dorée.
	for _, side in { -1, 1 } do
		local x = side * (HALF - WALL / 2)
		box("Mur", x, 22, WALL, 40, 0.1, WALL_TOP, STONE, true)
		roll("Bourrelet", 40.4, 1.1, CFrame.new(x, WALL_TOP, -22) * CFrame.Angles(0, math.pi / 2, 0), accent)
		for _, depth in { 19.4, 30.6 } do
			box("Pilastre", x, depth, 1.3, 1.3, 0.2, WALL_TOP + 0.9, STONE_DARK)
			ball(x, WALL_TOP + 1.3, depth, 1.3, GOLD)
		end
		-- poteau du fond, surmonté d'une lanterne
		box("Poteau", x, BACK, 1.7, 1.7, 0.2, BACK_TOP + 0.8, STONE_DARK, true)
		local top = origin * CFrame.new(x, BACK_TOP + 0.8, -BACK) * TO_ALTAR
		if not Decor.place("lampadaire", top, Vector3.one * 0.5) then
			ball(x, BACK_TOP + 1.5, BACK, 1.8, GLOW).Material = Enum.Material.Neon
		end
	end
	box("Mur_fond", 0, BACK, Base.WIDTH - 1.6, 1, 0.1, BACK_TOP, STONE, true)
	roll("Bourrelet", Base.WIDTH - 1.6, 1.3, CFrame.new(0, BACK_TOP, -BACK), accent)
	local across = CFrame.new(0, BACK_TOP + 0.4, -BACK) * CFrame.Angles(0, math.pi / 2, 0)
	roll("Medaillon", 1.5, 6, across, GOLD)
	roll("Medaillon", 1.8, 4.8, across, accent)

	-- Portail : deux colonnes, poutre et pancarte tournée vers l'autel.
	for _, side in { -1, 1 } do
		local x = side * (HALF - 1)
		box("Base_colonne", x, 1, 2.3, 2.3, 0.1, 2.1, STONE_DARK, true)
		disc("Colonne", x, 1, 1.6, 2, BEAM, accent, true)
		box("Chapiteau", x, 1, 2.2, 2.2, BEAM - 0.7, BEAM + 0.68, GOLD) -- porte la citrouille quand la poutre s'efface
		local top = origin * CFrame.new(side * 8.6, BEAM + 0.7, -1) * TO_ALTAR
		if not Decor.place("citrouille", top, Vector3.one * 0.42) then
			ball(side * 8.6, BEAM + 1.6, 1, 2, rgb(255, 130, 40))
		end
	end
	-- Rangé à part : le client l'efface quand il passe entre la caméra et le joueur.
	local lintel = Instance.new("Folder")
	lintel.Name = "Fronton"
	local signY = BEAM + 0.7 + SIGN.Y / 2
	box("Poutre", 0, 1, Base.WIDTH + 1, 1.6, BEAM, BEAM + 0.7, STONE_DARK).Parent = lintel
	part("Cadre", Vector3.new(SIGN.X + 0.8, SIGN.Y + 0.4, 0.7), CFrame.new(0, signY + 0.2, -1), GOLD).Parent = lintel
	part("Pancarte", SIGN, CFrame.new(0, signY, -1) * TO_ALTAR, STONE_DARK).Parent = lintel
	local crest = signY + SIGN.Y / 2 + 0.5
	roll("Bourrelet", SIGN.X + 0.8, 1.2, CFrame.new(0, crest, -1), accent).Parent = lintel
	for _, side in { -1, 1 } do
		ball(side * (SIGN.X / 2 + 0.4), crest, 1, 1.5, GOLD).Parent = lintel
	end
	lintel.Parent = folder

	folder.Parent = parent
end

-- Renvoie le dossier, à ranger dans workspace par l'appelant. À appeler après Decor.start.
function BaseWorld.build(): Folder
	local bases = Instance.new("Folder")
	bases.Name = "Bases"
	for index = 1, Base.COUNT do
		build(index, bases)
	end
	return bases
end

return BaseWorld
