--!strict
-- Modèles de décor du Gouffre (maillages de ReplicatedStorage.GouffreModeles), recolorés par biome.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)

local Props = {}

-- L'import de Roblox Studio tourne chaque maillage d'un demi-tour sur lui-même.
local IMPORT = CFrame.Angles(0, math.pi, 0)

local data: any = nil
do
	local config = ReplicatedStorage:FindFirstChild("Config")
	local source = config and config:FindFirstChild("AbyssModels")
	if source then
		local ok, result = pcall(require :: any, source)
		data = if ok then result else nil
		if not ok then
			warn(`[Props] AbyssModels illisible : {result}`)
		end
	end
end

local function template(name: string): MeshPart?
	local folder = ReplicatedStorage:FindFirstChild("GouffreModeles")
	local found = folder and folder:FindFirstChild(name, true)
	return if found and found:IsA("MeshPart") then found else nil
end

local function color(name: string, original: Color3, biome: Abyss.Biome): (Color3, boolean)
	local key = string.match(name, "^.-__.-__(.+)$")
	if key == "lueur" then
		return biome.glow, true
	elseif key == "roche" then
		return biome.rock, false
	elseif key == "roche_sombre" then
		return biome.rock:Lerp(Color3.new(0, 0, 0), 0.35), false
	end
	return original, false
end

-- Distance entre l'origine du modèle et sa face avant (-Z).
function Props.front(model: string): number
	local entry = data and data[model]
	local front = 0
	for _, spec in if entry then entry.parts else {} do
		front = math.max(front, spec.size.Z / 2 - spec.offset.Z)
	end
	return front
end

-- Pose le modèle à `origin` (centre au sol, façade -Z), élargi de `width`.
-- Renvoie nil s'il manque une pièce : l'appelant garde alors son décor en pièces de base.
function Props.place(parent: Instance, model: string, origin: CFrame, biome: Abyss.Biome?, width: number?): { MeshPart }?
	local entry = data and data[model]
	if not entry then
		return nil
	end
	local found: { MeshPart } = {}
	for i, spec in entry.parts do
		local mesh = template(spec.name)
		if not mesh then
			if ReplicatedStorage:FindFirstChild("GouffreModeles") then
				warn(`[Props] maillage absent : {spec.name}`)
			end
			return nil
		end
		found[i] = mesh
	end
	local w = width or 1
	local placed: { MeshPart } = {}
	for i, spec in entry.parts do
		local part = found[i]:Clone()
		part:ClearAllChildren()
		part.TextureID = ""
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Size = Vector3.new(spec.size.X * w, spec.size.Y, spec.size.Z * w)
		part.CFrame = origin * CFrame.new(spec.offset.X * w, spec.offset.Y, spec.offset.Z * w) * IMPORT
		local tint, bright = spec.color, string.match(spec.name, "__lueur$") ~= nil
		if biome then
			tint, bright = color(spec.name, spec.color, biome)
		end
		part.Color = tint
		part.Material = if bright then Enum.Material.Neon else spec.material
		part.Parent = parent
		table.insert(placed, part)
	end
	return placed
end

return Props
