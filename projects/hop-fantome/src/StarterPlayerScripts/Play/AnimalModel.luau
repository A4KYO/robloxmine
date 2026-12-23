--!strict
-- Construit un animal en pièces simples : une racine ancrée aux pieds, le reste soudé ou articulé.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)
local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local Specs = require(script.Parent.Specs)

export type Joint = { motor: Motor6D, base: CFrame }
export type Rig = {
	model: Model,
	root: Part,
	body: Part,
	bodySize: Vector3,
	joints: { [string]: Joint },
	species: Types.Species,
	variant: Types.VariantId,
	height: number, -- hauteur à l'échelle
	style: string,
	parts: { Part },
	phase: number,
	squash: number,
	wasAirborne: boolean,
	frozen: boolean,
	colors: { Color3 },
}

local GOLD = Color3.fromRGB(255, 196, 40)
local CRYSTAL = Color3.fromRGB(90, 235, 255)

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

function AnimalModel.build(speciesId: string, variant: Types.VariantId): Rig?
	local species = Animals.ById[speciesId]
	local plan = Specs[speciesId]
	if not species or not plan then
		return nil
	end
	local info = Balance.VariantById[variant]
	local h = species.height * (if info then info.scale else 1)

	local model = Instance.new("Model")
	model.Name = speciesId
	local root: Part = AnimalModel.part("Racine", Vector3.one * 0.2, species.color)
	root.Transparency = 1
	root.Anchored = true
	root.Parent = model
	model.PrimaryPart = root

	local rig: Rig = {
		model = model,
		root = root,
		body = root,
		bodySize = Vector3.one,
		joints = {},
		species = species,
		variant = variant,
		height = h,
		style = plan.style,
		parts = {},
		phase = math.random() * 6,
		squash = 0,
		wasAirborne = false,
		frozen = false,
		colors = {},
	}

	local primaries: { [string]: Part } = {}
	-- Le corps d'abord, puis la tête : les articulations ont besoin de leur parent.
	local order = { "body", "head" }
	for _, piece in plan.pieces do
		if not table.find(order, piece.group) then
			table.insert(order, piece.group)
		end
	end
	for _, group in order do
		for _, piece in plan.pieces do
			if piece.group ~= group then
				continue
			end
			local size = piece.size * h
			local color = colorOf(species, piece.color)
			local part = shaped(piece, size, color)
			local rot = piece.rot * (math.pi / 180)
			part.CFrame = CFrame.new(piece.pos * h) * CFrame.fromOrientation(rot.X, rot.Y, rot.Z)
			local eye = piece.color == "k" or (piece.color == "w" and group == "head")
			if not eye then
				if variant == "dore" then
					part.Color = GOLD:Lerp(color, 0.12)
					part.Material = Enum.Material.Metal
					part.Reflectance = 0.25
				elseif variant == "cristal" then
					part.Color = CRYSTAL:Lerp(color, 0.15)
					part.Material = if group == "body" then Enum.Material.Glass else Enum.Material.Neon
					part.Transparency = 0.25
				end
			end
			local primary = primaries[group]
			if primary then
				local weld = Instance.new("Weld")
				weld.Part0 = primary
				weld.Part1 = part
				weld.C0 = primary.CFrame:ToObjectSpace(part.CFrame)
				weld.Parent = part
			else
				primaries[group] = part
				local parent = primaries[PARENT[group] or ""] or root
				local pivot = plan.pivots[group]
				local at: Vector3
				if pivot then
					at = pivot * h
				elseif string.sub(group, 1, 3) == "leg" then
					at = part.Position + Vector3.new(0, size.Y / 2, 0)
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
				rig.joints[group] = { motor = motor, base = motor.C0 }
				if group == "body" then
					part.CastShadow = true
					rig.body = part
					rig.bodySize = part.Size
				end
			end
			part.Parent = model
			table.insert(rig.parts, part)
			table.insert(rig.colors, part.Color)
		end
	end

	if variant == "dore" then
		local sparkles = Instance.new("Sparkles")
		sparkles.SparkleColor = Color3.fromRGB(255, 230, 120)
		sparkles.Parent = rig.body
	elseif variant == "cristal" then
		local light = Instance.new("PointLight")
		light.Color = CRYSTAL
		light.Range = math.clamp(h * 2.5, 8, 30)
		light.Brightness = 2
		light.Parent = rig.body
	end
	return rig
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
