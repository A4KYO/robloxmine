--!strict
-- Habillage en maillages dans workspace.Decor : ancré, sans collision ni requête.
-- Les collisions restent les pièces simples de workspace.Carte.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MeshModels = require(ReplicatedStorage.Shared.MeshModels)

local BUDGET = 1500 -- MeshPart au total

local Decor = {}

export type Options = { ground: Color3?, shadow: boolean? }

local folder: Folder
local meshes = 0

function Decor.start()
	folder = Instance.new("Folder")
	folder.Name = "Decor"
	meshes = 0
end

function Decor.finish()
	folder.Parent = workspace
end

-- Pose le modèle (origine au sol). Faux s'il manque : l'appelant garde ses formes simples visibles.
function Decor.place(name: string, origin: CFrame, scale: Vector3, options: Options?): boolean
	local model = MeshModels.model(name)
	if not model or not MeshModels.has(name) or meshes + #model.parts > BUDGET then
		return false
	end
	local ground = if options then options.ground else nil
	local biggest: BasePart? = nil
	local volume = 0
	for _, spec in model.parts do
		local part = MeshModels.clone(spec, scale)
		if not part then
			continue
		end
		part.Anchored = true
		part.CFrame = origin * MeshModels.placement(spec, scale)
		local matter = MeshModels.matter(spec.name)
		if ground and matter == "sol" then
			part.Color = ground
		elseif ground and matter == "sol_clair" then
			part.Color = ground:Lerp(Color3.new(1, 1, 1), 0.18)
		end
		part.Parent = folder
		meshes += 1
		local size = part.Size.X * part.Size.Y * part.Size.Z
		if size > volume then
			volume, biggest = size, part
		end
	end
	if options and options.shadow and biggest then
		biggest.CastShadow = true
	end
	return true
end

-- Pièce simple purement visuelle (bandes de sol, chemin, panneau d'arche).
function Decor.slab(name: string, size: Vector3, cframe: CFrame, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Parent = folder
	return part
end

return Decor
