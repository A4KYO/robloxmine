--!strict
-- Construit un animal (maillages si présents, sinon pièces simples) : une racine ancrée aux pieds,
-- le reste soudé ou articulé. Mêmes os et mêmes parents dans les deux cas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)
local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local MeshModels = require(ReplicatedStorage.Shared.MeshModels)
local Models = require(ReplicatedStorage.Config.Models)
local Specs = require(script.Parent.Specs)

export type Joint = { motor: Motor6D, base: CFrame }
-- Ce qui doit suivre quand le corps s'écrase ou s'étire.
export type Swell = {
	welds: { { part: BasePart, weld: Weld, size: Vector3, offset: CFrame } },
	joints: { { joint: Joint, offset: CFrame } },
}
export type Eye = { part: BasePart, size: Vector3, reflect: boolean }
export type Rig = {
	model: Model,
	root: Part,
	body: BasePart,
	bodySize: Vector3,
	joints: { [string]: Joint },
	species: Types.Species,
	variant: Types.VariantId,
	height: number, -- hauteur à l'échelle
	style: string,
	parts: { BasePart },
	phase: number,
	squash: number,
	wasAirborne: boolean,
	frozen: boolean,
	colors: { Color3 },
	swell: Swell,
	swollen: number, -- étirement actuellement appliqué
	eyes: { Eye }, -- yeux en maillages (clignement)
	blinkAt: number,
	closed: boolean,
	lag: number, -- ressort des oreilles et de la queue
	lagSpeed: number,
}

-- La couleur d'une pièce peinte multiplie ses couleurs de sommet : teintes claires pour rester lisibles.
local GOLD = Color3.fromRGB(255, 205, 45)
local CRYSTAL = Color3.fromRGB(120, 235, 255)

local AnimalModel = {}

local function colorOf(species: Types.Species, key: string): Color3
	if key == "c" then
		return species.color
	elseif key == "a" then
		return species.accent
	elseif key == "k" then
		return Color3.fromRGB(20, 18, 28)
	elseif key == "w" then
		return Color3.fromRGB(255, 255, 255)
	elseif key == "d" then
		return species.color:Lerp(Color3.new(0, 0, 0), 0.3)
	end
	return Color3.fromHex(key)
end

function AnimalModel.part(name: string, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Color = color
	part.Material = Enum.Material.SmoothPlastic
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	return part
end

local function shaped(piece: Specs.Piece, size: Vector3, color: Color3): Part
	local part: Part = AnimalModel.part(piece.group, size, color)
	if piece.shape == "e" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
	elseif piece.shape == "c" then
		part.Shape = Enum.PartType.Cylinder
	elseif piece.shape == "w" then
		part.Shape = Enum.PartType.Wedge
	end
	return part
end

local PARENT: { [string]: string } = { head = "body", tail = "body", wingL = "body", wingR = "body", armL = "body", armR = "body", earL = "head", earR = "head", trunk = "head" }

local LEGS = { legFL = true, legFR = true, legBL = true, legBR = true }

local function blank(species: Types.Species, variant: Types.VariantId, h: number, style: string): Rig
	local model = Instance.new("Model")
	model.Name = species.id
	local root: Part = AnimalModel.part("Racine", Vector3.one * 0.2, species.color)
	root.Transparency = 1
	root.Anchored = true
	root.Parent = model
	model.PrimaryPart = root
	return {
		model = model,
		root = root,
		body = root,
		bodySize = Vector3.one,
		joints = {},
		species = species,
		variant = variant,
		height = h,
		style = style,
		parts = {},
		phase = math.random() * 6,
		squash = 0,
		wasAirborne = false,
		frozen = false,
		colors = {},
		swell = { welds = {}, joints = {} },
		swollen = 0,
		eyes = {},
		blinkAt = 1 + math.random() * 4,
		closed = false,
		lag = 0,
		lagSpeed = 0,
	}
end

local function recolor(part: BasePart, variant: Types.VariantId, group: string, painted: boolean)
	local color = part.Color
	if painted then
		-- SmoothPlastic + reflet : Metal, Glass et Neon abîment les couleurs de sommet.
		if variant == "dore" then
			part.Color = GOLD
			part.Reflectance = 0.18
		elseif variant == "cristal" then
			part.Color = CRYSTAL
			part.Reflectance = 0.3
			part.Transparency = 0.15
		end
	elseif variant == "dore" then
		part.Color = GOLD:Lerp(color, 0.12)
		part.Material = Enum.Material.Metal
		part.Reflectance = 0.25
	elseif variant == "cristal" then
		part.Color = CRYSTAL:Lerp(color, 0.15)
		part.Material = if group == "body" then Enum.Material.Glass else Enum.Material.Neon
		part.Transparency = 0.25
	end
end

-- Ajoute une pièce à l'os `group` : la première est articulée sur l'os parent, les suivantes soudées.
local function attach(rig: Rig, primaries: { [string]: BasePart }, group: string, part: BasePart, pivot: Vector3?)
	local primary = primaries[group]
	if primary then
		local weld = Instance.new("Weld")
		weld.Part0 = primary
		weld.Part1 = part
		weld.C0 = primary.CFrame:ToObjectSpace(part.CFrame)
		weld.Parent = part
		if group == "body" then
			table.insert(rig.swell.welds, { part = part, weld = weld, size = part.Size, offset = weld.C0 })
		end
	else
		primaries[group] = part
		local parent: BasePart = primaries[PARENT[group] or ""] or rig.root
		local at: Vector3
		if pivot then
			at = pivot
		elseif LEGS[group] then
			at = part.Position + Vector3.new(0, part.Size.Y / 2, 0)
		else
			at = part.Position
		end
		local motor = Instance.new("Motor6D")
		motor.Name = group
		motor.Part0 = parent
		motor.Part1 = part
		motor.C0 = parent.CFrame:ToObjectSpace(CFrame.new(at))
		motor.C1 = part.CFrame:ToObjectSpace(CFrame.new(at))
		motor.Parent = part
		local joint = { motor = motor, base = motor.C0 }
		rig.joints[group] = joint
		if group == "body" then
			part.CastShadow = true
			rig.body = part
			rig.bodySize = part.Size
		elseif parent == rig.body then
			table.insert(rig.swell.joints, { joint = joint, offset = motor.C0 })
		end
	end
	part.Parent = rig.model
	table.insert(rig.parts, part)
	table.insert(rig.colors, part.Color)
end

local function addEffects(rig: Rig)
	if rig.variant == "dore" then
		local light = Instance.new("PointLight")
		light.Color = GOLD
		light.Range = math.clamp(rig.height * 2, 6, 24)
		light.Brightness = 1.2
		light.Parent = rig.body
		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = Color3.fromRGB(255, 230, 120)
		sparkles.Parent = rig.body
	elseif rig.variant == "cristal" then
		local light = Instance.new("PointLight")
		light.Color = CRYSTAL
		light.Range = math.clamp(rig.height * 2.5, 8, 30)
		light.Brightness = 2
		light.Parent = rig.body
	end
end

-- Ordre d'assemblage : le corps d'abord, puis la tête (les articulations ont besoin de leur parent).
local function ordered(groups: { string }): { string }
	local order = { "body", "head" }
	for _, group in groups do
		if not table.find(order, group) then
			table.insert(order, group)
		end
	end
	return order
end

local function fromMeshes(rig: Rig, scale: number)
	local data = MeshModels.model(rig.species.id)
	assert(data, "manifeste absent")
	local specs = table.clone(data.parts)
	-- La plus grosse pièce de chaque os (hors yeux) porte l'articulation.
	local function weight(spec: Models.Part): number
		return if MeshModels.isEye(spec.name) then 0 else spec.size.X * spec.size.Y * spec.size.Z
	end
	table.sort(specs, function(a, b)
		return weight(a) > weight(b)
	end)
	local groups: { string } = {}
	for _, spec in specs do
		table.insert(groups, spec.bone)
	end
	local primaries: { [string]: BasePart } = {}
	local all = Vector3.one * scale
	for _, group in ordered(groups) do
		local bone = data.bones[group]
		for _, spec in specs do
			if spec.bone ~= group then
				continue
			end
			local part = MeshModels.clone(spec, all)
			assert(part, "maillage absent")
			part.CFrame = MeshModels.placement(spec, all)
			if not MeshModels.isEye(spec.name) then
				recolor(part, rig.variant, group, true)
			elseif MeshModels.blinks(spec.name, spec.bone) then
				table.insert(rig.eyes, { part = part, size = part.Size, reflect = MeshModels.matter(spec.name) == "eclat" })
			end
			attach(rig, primaries, group, part, if bone then bone.pivot * scale else nil)
		end
	end
end

local function fromPieces(rig: Rig, plan: Specs.Plan)
	local h = rig.height
	local groups: { string } = {}
	for _, piece in plan.pieces do
		table.insert(groups, piece.group)
	end
	local primaries: { [string]: BasePart } = {}
	for _, group in ordered(groups) do
		for _, piece in plan.pieces do
			if piece.group ~= group then
				continue
			end
			local color = colorOf(rig.species, piece.color)
			local part = shaped(piece, piece.size * h, color)
			local rot = piece.rot * (math.pi / 180)
			part.CFrame = CFrame.new(piece.pos * h) * CFrame.fromOrientation(rot.X, rot.Y, rot.Z)
			local eye = piece.color == "k" or (piece.color == "w" and group == "head")
			if not eye then
				recolor(part, rig.variant, group, false)
			end
			local pivot = plan.pivots[group]
			attach(rig, primaries, group, part, if pivot then pivot * h else nil)
		end
	end
end

-- `factor` : réduction supplémentaire (animaux exposés dans les bases).
function AnimalModel.build(speciesId: string, variant: Types.VariantId, factor: number?): Rig?
	local species = Animals.ById[speciesId]
	local plan = Specs[speciesId]
	if not species or not plan then
		return nil
	end
	local info = Balance.VariantById[variant]
	local scale = (if info then info.scale else 1) * (factor or 1)
	local rig = blank(species, variant, species.height * scale, plan.style)
	if MeshModels.has(speciesId) then
		fromMeshes(rig, scale)
	else
		fromPieces(rig, plan)
	end
	addEffects(rig)
	return rig
end

-- Écrase (< 0) ou étire (> 0) le corps : toutes ses pièces et ce qui y est attaché suivent.
function AnimalModel.stretch(rig: Rig, amount: number)
	-- Rien n'est réécrit tant que la différence ne se voit pas.
	if math.abs(amount - rig.swollen) < 0.012 or rig.body == rig.root then
		return
	end
	rig.swollen = amount
	local k = Vector3.new(1 - amount * 0.5, 1 + amount, 1 - amount * 0.5)
	rig.body.Size = rig.bodySize * k
	for _, item in rig.swell.welds do
		item.part.Size = item.size * k
		item.weld.C0 = CFrame.new(item.offset.Position * k) * item.offset.Rotation
	end
	for _, item in rig.swell.joints do
		item.joint.base = CFrame.new(item.offset.Position * k) * item.offset.Rotation
		item.joint.motor.C0 = item.joint.base
	end
end

-- Ferme ou rouvre les yeux (maillages seulement).
function AnimalModel.blink(rig: Rig, closed: boolean)
	if rig.closed == closed then
		return
	end
	rig.closed = closed
	for _, eye in rig.eyes do
		if eye.reflect then
			eye.part.Transparency = if closed then 1 else 0
		else
			eye.part.Size = if closed then eye.size * Vector3.new(1, 0.15, 1) else eye.size
		end
	end
end

function AnimalModel.setFrozen(rig: Rig, frozen: boolean)
	if rig.frozen == frozen then
		return
	end
	rig.frozen = frozen
	local ice = Color3.fromRGB(110, 180, 255)
	for i, part in rig.parts do
		part.Color = if frozen then rig.colors[i]:Lerp(ice, 0.65) else rig.colors[i]
	end
end

return AnimalModel
