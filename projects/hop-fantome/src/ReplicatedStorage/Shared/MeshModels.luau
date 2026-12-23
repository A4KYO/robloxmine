--!strict
-- Accès aux maillages : manifeste (Config.Models) + MeshPart de ReplicatedStorage.HopModeles.
-- Tout renvoie « absent » s'il manque le dossier ou une seule pièce : l'appelant garde ses formes simples.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Models = require(ReplicatedStorage.Config.Models)

local MeshModels = {}

-- Rotation propre à l'import : aucune (vérifié dans Studio, l'avant des maillages reste vers -Z).
MeshModels.IMPORT = CFrame.identity

local data: { [string]: Models.Model } = Models
local override: Instance? = nil
local templates: { [string]: MeshPart } = {}
local warned: { [string]: boolean } = {}

-- Pour les tests : faux manifeste et faux dossier.
function MeshModels.setSource(manifest: { [string]: Models.Model }, folder: Instance?)
	data = manifest
	override = folder
	table.clear(templates)
	table.clear(warned)
end

local function folder(): Instance?
	return override or ReplicatedStorage:FindFirstChild("HopModeles")
end

local function template(name: string): MeshPart?
	local found = templates[name]
	if found then
		return found
	end
	local source = folder()
	local mesh = if source then source:FindFirstChild(name, true) else nil
	if mesh and mesh:IsA("MeshPart") then
		templates[name] = mesh
		return mesh
	end
	return nil
end

function MeshModels.model(name: string): Models.Model?
	return data[name]
end

-- Vrai seulement si toutes les pièces du modèle sont là.
function MeshModels.has(name: string): boolean
	local model = data[name]
	if not model or #model.parts == 0 then
		return false
	end
	for _, spec in model.parts do
		if not template(spec.name) then
			if folder() and not warned[name] then
				warned[name] = true
				warn(`[MeshModels] maillage absent : {spec.name} (formes simples à la place)`)
			end
			return false
		end
	end
	return true
end

-- « modele__os__matiere » -> « matiere »
function MeshModels.matter(partName: string): string
	return string.match(partName, "^.-__.-__(.+)$") or ""
end

-- Lueurs (yeux, mais aussi griffes, lave, fenêtres) : jamais recolorées ni articulation principale.
function MeshModels.isEye(partName: string): boolean
	local matter = MeshModels.matter(partName)
	return matter == "lueur" or matter == "eclat"
end

-- Ne clignent que les yeux : lueurs de la tête, ou du corps du fantôme.
function MeshModels.blinks(partName: string, bone: string): boolean
	return MeshModels.isEye(partName) and (bone == "head" or string.match(partName, "^fantome__body__") ~= nil)
end

-- Boîte englobante du modèle entier, à l'échelle 1.
function MeshModels.bounds(name: string): (Vector3, Vector3)
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	local model = data[name]
	for _, spec in if model then model.parts else {} do
		low = low:Min(spec.offset - spec.size / 2)
		high = high:Max(spec.offset + spec.size / 2)
	end
	if low.X > high.X then
		return Vector3.zero, Vector3.zero
	end
	return low, high
end

-- Repère d'une pièce par rapport à l'origine du modèle.
function MeshModels.placement(spec: Models.Part, scale: Vector3): CFrame
	return CFrame.new(spec.offset * scale) * MeshModels.IMPORT
end

-- Copie prête à poser : taille, couleur, matière ; sans collision, requête ni ombre.
function MeshModels.clone(spec: Models.Part, scale: Vector3): MeshPart?
	local source = template(spec.name)
	if not source then
		return nil
	end
	local part = source:Clone()
	part:ClearAllChildren()
	part.Name = spec.name
	part.TextureID = ""
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Massless = true
	part.Anchored = false
	part.Size = spec.size * scale
	part.Color = spec.color
	part.Material = spec.material
	part.Transparency = 0
	return part
end

return MeshModels
