--!strict
-- Petites fonctions de construction. Toutes les pièces sont ancrées.

local CollectionService = game:GetService("CollectionService")

local Build = {}

-- kind : "Spin" (tourne autour de la verticale) ou "Bob" (monte et descend), animé côté client.
function Build.animate(part: BasePart, kind: string)
	part:SetAttribute("Anim", kind)
	part:SetAttribute("BaseCFrame", part.CFrame)
	CollectionService:AddTag(part, "Animated")
end

-- Pièce de collision seulement.
function Build.invisible(part: BasePart): BasePart
	part.Transparency = 1
	part.CastShadow = false
	return part
end

function Build.part(parent: Instance, cf: CFrame, size: Vector3, color: Color3, material: Enum.Material?): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- Cylindre debout ; cf = centre.
function Build.cylinder(
	parent: Instance,
	cf: CFrame,
	height: number,
	diameter: number,
	color: Color3,
	material: Enum.Material?
): Part
	local part = Build.part(parent, cf, Vector3.one, color, material)
	part.Shape = Enum.PartType.Cylinder
	part.Size = Vector3.new(height, diameter, diameter)
	part.CFrame = cf * CFrame.Angles(0, 0, math.rad(90))
	return part
end

function Build.ball(parent: Instance, cf: CFrame, diameter: number, color: Color3, material: Enum.Material?): Part
	local part = Build.part(parent, cf, Vector3.one, color, material)
	part.Shape = Enum.PartType.Ball
	part.Size = Vector3.one * diameter
	return part
end

function Build.wedge(parent: Instance, cf: CFrame, size: Vector3, color: Color3, material: Enum.Material?): WedgePart
	local part = Instance.new("WedgePart")
	part.Anchored = true
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Parent = parent
	return part
end

-- Décor non solide, ignoré par les rayons.
function Build.ghost(part: BasePart): BasePart
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	return part
end

-- Panneau flottant, taille en studs. Renvoie le texte pour mise à jour.
function Build.sign(parent: Instance, position: Vector3, width: number, height: number, text: string): TextLabel
	local anchor = Build.part(parent, CFrame.new(position), Vector3.one, Color3.new())
	anchor.Name = "Panneau"
	anchor.Transparency = 1
	Build.ghost(anchor)

	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromScale(width, height)
	gui.MaxDistance = 140 -- au-delà, les panneaux se chevauchent
	gui.LightInfluence = 0
	gui.Parent = anchor

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(35, 30, 60)
	label.BackgroundTransparency = 0.15
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.Text = text
	label.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.2, 0)
	corner.Parent = label
	return label
end

return Build
