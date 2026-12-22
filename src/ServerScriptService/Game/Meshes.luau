--!strict
-- Modèles Blender importés à la main (3D Importer) sous ServerStorage.Modeles.
-- Un modèle n'est utilisé que si toutes ses pièces sont là ; sinon le jeu garde ses pièces de base.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Models = require(ReplicatedStorage.Config.Models)
local Build = require(script.Parent.Build)

local FOLDER = "Modeles"
local SHADOW_MIN_SIZE = 2 -- en dessous, pas d'ombre

export type Options = {
	weldTo: BasePart?, -- pièces soudées (non ancrées, sans masse) au lieu d'ancrées
	castShadow: boolean?,
}

local Meshes = {}

local templates: { [string]: MeshPart }? = nil

-- Retire les suffixes ajoutés à l'import ("x.001", "x_1", "xMesh"). Aucun nom du manifeste
-- ne finit par un chiffre ou "Mesh".
local function normalize(name: string): string
	local previous
	repeat
		previous = name
		name = (name:gsub("[%._%- ]?%d+$", ""))
		name = (name:gsub("[%._%- ]?[Mm]esh$", ""))
	until name == previous
	return name
end

local function index(): { [string]: MeshPart }
	if templates then
		return templates
	end
	local exact: { [string]: MeshPart } = {}
	local loose: { [string]: { MeshPart } } = {}
	local folder = ServerStorage:FindFirstChild(FOLDER)
	if folder then
		for _, item in folder:GetDescendants() do
			if item:IsA("MeshPart") then
				exact[item.Name] = exact[item.Name] or item
				local short = normalize(item.Name)
				loose[short] = loose[short] or {}
				table.insert(loose[short], item)
			end
		end
	end

	local found: { [string]: MeshPart } = {}
	local missing: { string } = {}
	for _, parts in Models do
		for _, spec in parts do
			local candidates = loose[spec.name]
			local template = exact[spec.name] or (if candidates and #candidates == 1 then candidates[1] else nil)
			if template then
				found[spec.name] = template
			else
				table.insert(missing, spec.name)
			end
		end
	end
	if #missing > 0 then
		table.sort(missing)
		local shown = table.concat(missing, ", ", 1, math.min(#missing, 5))
		warn(`[Meshes] {#missing} modèle(s) absent(s) de ServerStorage.{FOLDER} (pièces de base à la place) : {shown}`)
	end
	templates = found
	return found
end

function Meshes.has(modelKey: string): boolean
	local parts = Models[modelKey]
	if not parts then
		return false
	end
	local found = index()
	for _, spec in parts do
		if not found[spec.name] then
			return false
		end
	end
	return true
end

-- Clé de matériau : "b01__07_red__spin" -> "red".
function Meshes.key(part: BasePart): string
	local key = part.Name:match("__%d+_(.+)$") or ""
	return (key:gsub("__%a+$", ""))
end

-- origin : centre de la base du modèle, façade du manifeste vers +Z. N'appeler que si has().
function Meshes.place(parent: Instance, modelKey: string, origin: CFrame, options: Options?): { MeshPart }
	local found = index()
	local weldTo = if options then options.weldTo else nil
	local placed: { MeshPart } = {}
	for _, spec in Models[modelKey] do
		local part = found[spec.name]:Clone()
		part:ClearAllChildren() -- SurfaceAppearance, soudures d'import...
		part.Name = spec.name
		part.TextureID = ""
		part.Size = spec.size
		part.CFrame = origin * CFrame.new(spec.offset)
		part.Color = spec.color
		part.Material = spec.material
		part.Transparency = 0
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = (not options or options.castShadow ~= false)
			and math.max(spec.size.X, spec.size.Y, spec.size.Z) >= SHADOW_MIN_SIZE
		if weldTo then
			part.Anchored = false
			part.Massless = true
			local weld = Instance.new("Weld")
			weld.Part0 = weldTo
			weld.Part1 = part
			weld.C0 = weldTo.CFrame:ToObjectSpace(part.CFrame)
			weld.Parent = part
		else
			part.Anchored = true
		end
		if spec.anim then
			Build.animate(part, spec.anim)
		end
		part.Parent = parent
		table.insert(placed, part)
	end
	return placed
end

return Meshes
