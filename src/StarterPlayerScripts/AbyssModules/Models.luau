--!strict
-- Apparence de repli des monstres en pièces de base, avec os et pivots.
-- Unités : fractions de la taille, sol à y = 0, face vers -Z.

export type Piece = {
	part: BasePart,
	offset: CFrame, -- repère du modèle à l'échelle 1 (en studs)
	size: Vector3,
	color: Color3,
	bone: string,
}
export type Bone = { pivot: Vector3, parent: string? }
export type Bones = { [string]: Bone }

local Models = {}

local DARK = Color3.fromRGB(25, 20, 40)
local WHITE = Color3.fromRGB(255, 255, 255)
local GOLD = Color3.fromRGB(255, 205, 50)

-- Pivots en fractions de la taille ; `body` est la racine.
local PIVOTS: { [string]: { [string]: { number } } } = {
	blob = { eyes = { 0, 0.5, -0.45 } },
	chauve = { body = { 0, 1.1, 0 }, head = { 0, 1.1, 0 }, wing_l = { -0.3, 1.12, 0.05 }, wing_r = { 0.3, 1.12, 0.05 } },
	mage = { head = { 0, 0.88, 0 }, arm_l = { -0.36, 0.82, 0 }, arm_r = { 0.36, 0.82, 0 }, orb = { 0.48, 1.45, -0.1 } },
	golem = { body = { 0, 0.4, 0 }, head = { 0, 0.85, 0 }, arm_l = { -0.5, 0.78, 0 }, arm_r = { 0.5, 0.78, 0 }, leg_l = { -0.23, 0.28, 0 }, leg_r = { 0.23, 0.28, 0 } },
	coffre = { lid = { 0, 0.55, 0.35 } },
}
PIVOTS.roi = PIVOTS.golem

function Models.part(parent: Instance, size: Vector3, color: Color3, shape: string?, material: Enum.Material?): BasePart
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Size = size
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	if shape == "ball" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere -- ellipsoïde libre
		mesh.Parent = part
	elseif shape == "disc" then
		part.Shape = Enum.PartType.Cylinder
	end
	part.Parent = parent
	return part
end

-- Barre de vie au-dessus d'un monstre.
function Models.healthBar(size: number, parent: Instance): (BillboardGui, Frame)
	local bar = Instance.new("BillboardGui")
	bar.Size = UDim2.fromOffset(64, 9)
	bar.StudsOffsetWorldSpace = Vector3.new(0, size * 1.3, 0)
	bar.AlwaysOnTop = true
	bar.ResetOnSpawn = false
	bar.Enabled = false
	local back = Instance.new("Frame")
	back.Size = UDim2.fromScale(1, 1)
	back.BackgroundColor3 = Color3.fromRGB(30, 25, 45)
	back.BorderSizePixel = 2
	back.BorderColor3 = Color3.fromRGB(16, 18, 48)
	back.Parent = bar
	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
	fill.BorderSizePixel = 0
	fill.Parent = back
	bar.Parent = parent
	return bar, fill
end

-- Construit les pièces d'un monstre dans `parent`.
function Models.build(parent: Instance, kind: string, s: number, glow: Color3): ({ Piece }, Bones)
	local pieces: { Piece } = {}
	local bone = "body"

	local function add(
		w: number, h: number, d: number, x: number, y: number, z: number,
		color: Color3, shape: string?, rotation: CFrame?, material: Enum.Material?
	): Piece
		local size = Vector3.new(w, h, d) * s
		local offset = CFrame.new(x * s, y * s, z * s) * (rotation or CFrame.identity)
		local part = Models.part(parent, size, color, shape, material)
		local piece: Piece = { part = part, offset = offset, size = size, color = color, bone = bone }
		table.insert(pieces, piece)
		return piece
	end
	-- Deux grands yeux mignons avec reflet.
	local function eyes(y: number, z: number, gap: number, width: number)
		for _, side in { -1, 1 } do
			add(width, width * 1.2, width * 0.6, side * gap, y, z, WHITE, "ball")
			add(width * 0.55, width * 0.7, width * 0.4, side * gap, y - width * 0.05, z - width * 0.28, DARK, "ball")
			add(width * 0.18, width * 0.18, width * 0.18, side * gap + width * 0.1, y + width * 0.15, z - width * 0.46, WHITE, "ball", nil, Enum.Material.Neon)
		end
	end
	local upright = CFrame.Angles(0, 0, math.pi / 2)

	if kind == "blob" then
		local body = add(1.05, 0.82, 1.05, 0, 0.41, 0, Color3.fromRGB(90, 220, 110), "ball")
		body.part.Transparency = 0.12
		add(0.22, 0.14, 0.1, -0.2, 0.68, -0.32, WHITE, "ball").part.Transparency = 0.3
		add(0.2, 0.08, 0.08, 0, 0.28, -0.51, DARK, "ball")
		bone = "eyes"
		eyes(0.5, -0.45, 0.18, 0.22)
	elseif kind == "chauve" then
		local purple = Color3.fromRGB(130, 80, 190)
		add(0.7, 0.7, 0.65, 0, 1.1, 0, purple, "ball")
		bone = "head"
		for _, side in { -1, 1 } do
			add(0.16, 0.34, 0.1, side * 0.22, 1.5, 0, purple, "ball", CFrame.Angles(0, 0, -side * 0.35))
			add(0.06, 0.13, 0.05, side * 0.08, 0.9, -0.32, WHITE)
		end
		eyes(1.17, -0.29, 0.14, 0.18)
		for _, side in { -1, 1 } do
			bone = if side < 0 then "wing_l" else "wing_r"
			add(0.75, 0.07, 0.42, side * 0.68, 1.12, 0.05, Color3.fromRGB(90, 52, 140))
		end
	elseif kind == "mage" then
		local robe = Color3.fromRGB(60, 90, 210)
		local skin = Color3.fromRGB(255, 220, 190)
		add(0.7, 0.75, 0.65, 0, 0.6, 0, robe, "ball")
		bone = "head"
		add(0.5, 0.45, 0.48, 0, 1.08, 0, skin, "ball")
		add(0.09, 0.72, 0.72, 0, 1.3, 0, robe, "disc", upright)
		add(0.2, 0.42, 0.42, 0, 1.43, 0, robe, "disc", upright)
		add(0.24, 0.24, 0.24, 0, 1.64, 0.03, robe, "disc", upright)
		add(0.12, 0.12, 0.12, 0, 1.82, 0.05, glow, "ball", nil, Enum.Material.Neon)
		eyes(1.08, -0.21, 0.11, 0.13)
		for _, side in { -1, 1 } do
			bone = if side < 0 then "arm_l" else "arm_r"
			add(0.18, 0.34, 0.18, side * 0.38, 0.66, -0.04, robe, "ball", CFrame.Angles(0, 0, side * 0.3))
			add(0.12, 0.12, 0.12, side * 0.45, 0.52, -0.08, skin, "ball")
		end
		add(0.07, 1.15, 0.07, 0.48, 0.75, -0.1, Color3.fromRGB(140, 90, 50))
		bone = "orb"
		add(0.24, 0.3, 0.24, 0.48, 1.45, -0.1, glow, nil, CFrame.Angles(0.6, 0.78, 0), Enum.Material.Neon)
	elseif kind == "golem" or kind == "roi" then
		local king = kind == "roi"
		local stone = if king then Color3.fromRGB(120, 110, 140) else Color3.fromRGB(135, 140, 155)
		local dark = stone:Lerp(DARK, 0.25)
		add(0.82, 0.6, 0.55, 0, 0.55, 0, stone)
		add(0.2, 0.2, 0.08, 0, 0.6, -0.29, glow, nil, CFrame.Angles(0, 0, math.pi / 4), Enum.Material.Neon)
		for _, side in { -1, 1 } do
			add(0.16, 0.34, 0.16, side * 0.38, 0.98, 0.1, glow, nil, CFrame.Angles(0.5, 0.78, -side * 0.45), Enum.Material.Neon)
		end
		bone = "head"
		add(0.5, 0.36, 0.45, 0, 1.0, -0.04, stone)
		add(0.22, 0.05, 0.05, 0, 0.9, -0.28, DARK)
		for _, side in { -1, 1 } do
			add(0.1, 0.09, 0.05, side * 0.12, 1.02, -0.27, glow, "ball", nil, Enum.Material.Neon)
		end
		if king then
			add(0.5, 0.1, 0.46, 0, 1.23, -0.04, GOLD)
			for _, x in { -0.2, 0, 0.2 } do
				add(0.09, 0.2, 0.09, x, 1.35, -0.22, GOLD)
				add(0.09, 0.2, 0.09, x, 1.35, 0.14, GOLD)
			end
			add(0.09, 0.09, 0.05, 0, 1.23, -0.28, Color3.fromRGB(235, 50, 80), "ball", nil, Enum.Material.Neon)
		end
		for _, side in { -1, 1 } do
			bone = if side < 0 then "arm_l" else "arm_r"
			add(0.3, 0.62, 0.32, side * 0.58, 0.48, -0.05, dark, nil, CFrame.Angles(0, 0, side * 0.18))
			add(0.36, 0.26, 0.38, side * 0.63, 0.2, -0.05, stone, "ball")
			bone = if side < 0 then "leg_l" else "leg_r"
			add(0.28, 0.3, 0.38, side * 0.23, 0.15, 0, dark)
		end
	elseif kind == "coffre" then
		local wood = Color3.fromRGB(184, 112, 52)
		add(1, 0.55, 0.7, 0, 0.28, 0, wood)
		add(0.9, 0.04, 0.6, 0, 0.55, 0, GOLD, nil, nil, Enum.Material.Neon) -- trésor, caché par le couvercle
		for _, x in { -0.32, 0.32 } do
			add(0.12, 0.56, 0.73, x, 0.28, 0, GOLD)
		end
		add(0.2, 0.24, 0.08, 0, 0.45, -0.37, GOLD, nil, nil, Enum.Material.Neon)
		bone = "lid"
		add(1, 0.56, 0.7, 0, 0.55, 0, wood:Lerp(DARK, 0.2), "disc")
		for _, x in { -0.32, 0.32 } do
			add(0.12, 0.6, 0.74, x, 0.55, 0, GOLD, "disc")
		end
	else
		add(1, 1, 1, 0, 0.5, 0, glow, "ball")
		eyes(0.6, -0.45, 0.2, 0.22)
	end

	local bones: Bones = { body = { pivot = Vector3.zero } }
	for name, v in PIVOTS[kind] or {} do
		bones[name] = { pivot = Vector3.new(v[1], v[2], v[3]) * s, parent = if name ~= "body" then "body" else nil }
	end
	if kind == "mage" then
		bones.orb.parent = "arm_r"
	end
	return pieces, bones
end

return Models
