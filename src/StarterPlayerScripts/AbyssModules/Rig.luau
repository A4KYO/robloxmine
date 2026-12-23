--!strict
-- Construit un monstre (maillages si tous présents, sinon pièces de base) et lui applique une pose.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Models = require(script.Parent.Models)
local Poses = require(script.Parent.Poses)

type Piece = Models.Piece

export type Rig = {
	pieces: { Piece },
	bones: Models.Bones,
	size: number,
	root: BasePart,
	top: number, -- hauteur de la barre de vie au-dessus de `root`
	base: { number }, -- transparence d'origine de chaque pièce
	stretch: { number }, -- dernière déformation appliquée aux tailles
	up: { Vector3 }, -- poids de la verticale sur les axes de chaque pièce
	frames: { [string]: CFrame }, -- repère de chaque os pour l'image en cours
}

local Rig = {}

local data: any = nil
do
	local config = ReplicatedStorage:FindFirstChild("Config")
	local source = config and config:FindFirstChild("AbyssModels")
	if source then
		local ok, result = pcall(require :: any, source)
		data = if ok then result else nil
		if not ok then
			warn(`[Rig] AbyssModels illisible : {result}`)
		end
	end
end

-- L'import de Roblox Studio tourne chaque maillage d'un demi-tour sur lui-même.
local IMPORT = CFrame.Angles(0, math.pi, 0)

local templates: { [string]: MeshPart } = {}
local warned: { [string]: boolean } = {}

local function find(name: string): MeshPart?
	if templates[name] then
		return templates[name]
	end
	local folder = ReplicatedStorage:FindFirstChild("GouffreModeles")
	local found = folder and folder:FindFirstChild(name, true)
	if found and found:IsA("MeshPart") then
		templates[name] = found
		return found
	end
	return nil
end

local function meshes(parent: Instance, kind: string, s: number, glow: Color3): ({ Piece }?, Models.Bones?)
	local model = data and data[kind]
	if not model or not ReplicatedStorage:FindFirstChild("GouffreModeles") then
		return nil, nil
	end
	local found: { MeshPart } = {}
	for i, spec in model.parts do
		local template = find(spec.name)
		if not template then
			if not warned[kind] then
				warned[kind] = true
				warn(`[Rig] maillage absent : {spec.name} (pièces de base à la place)`)
			end
			return nil, nil
		end
		found[i] = template
	end
	local pieces: { Piece } = {}
	for i, spec in model.parts do
		local part = found[i]:Clone()
		part:ClearAllChildren()
		part.TextureID = ""
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Size = spec.size
		local bright = string.match(spec.name, "__lueur$") ~= nil -- couleur du biome
		local color: Color3 = if bright then glow else spec.color
		part.Color = color
		part.Material = if bright then Enum.Material.Neon else spec.material
		part.Transparency = 0
		part.Parent = parent
		table.insert(pieces, { part = part, offset = CFrame.new(spec.offset) * IMPORT, size = spec.size, color = color, bone = spec.bone })
	end
	-- Les modèles générés sont en studs, à la taille réelle.
	local bones: Models.Bones = { body = { pivot = Vector3.zero } }
	for name, bone in model.bones do
		bones[name] = { pivot = bone.pivot, parent = if name ~= "body" then bone.parent or "body" else nil }
	end
	return pieces, bones
end

function Rig.build(parent: Instance, kind: string, size: number, glow: Color3): Rig
	local pieces, bones = meshes(parent, kind, size, glow)
	if not pieces or not bones then
		pieces, bones = Models.build(parent, kind, size, glow)
	end
	local list = pieces :: { Piece }
	local root = list[1].part
	local rig: Rig = {
		pieces = list,
		bones = bones :: Models.Bones,
		size = size,
		root = root,
		top = 0,
		base = {},
		stretch = {},
		up = {},
		frames = {},
	}
	for i, piece in list do
		if piece.bone == "body" and list[1].bone ~= "body" then
			rig.root = piece.part
		end
		rig.base[i] = piece.part.Transparency
		rig.stretch[i] = 0
		local up = piece.offset:VectorToObjectSpace(Vector3.yAxis)
		rig.up[i] = up * up
		rig.top = math.max(rig.top, piece.offset.Position.Y + piece.size.Y / 2)
	end
	for _, piece in list do
		if piece.part == rig.root then
			rig.top += 0.8 - piece.offset.Position.Y
			break
		end
	end
	return rig
end

local function scaled(v: Vector3, w: number, h: number): Vector3
	return Vector3.new(v.X * w, v.Y * h, v.Z * w)
end

local function boneFrame(rig: Rig, pose: Poses.Pose, name: string, w: number, h: number): CFrame
	local cached = rig.frames[name]
	if cached then
		return cached
	end
	local bone = rig.bones[name]
	if not bone then
		return if name == "body" then CFrame.identity else boneFrame(rig, pose, "body", w, h)
	end
	local parent = if bone.parent and bone.parent ~= name then boneFrame(rig, pose, bone.parent, w, h) else CFrame.identity
	local frame = parent
	local o = pose.bones[name]
	if o then
		local pivot = scaled(bone.pivot, w, h)
		local s = rig.size * pose.grow
		frame = parent
			* CFrame.new(pivot + Vector3.new(o.x, o.y, o.z) * s)
			* CFrame.Angles(o.rx, o.ry, o.rz)
			* CFrame.new(-pivot)
	end
	rig.frames[name] = frame
	return frame
end

-- Ajoute les pièces et leurs CFrame aux listes du BulkMoveTo. `base` : sol, orientée.
function Rig.apply(rig: Rig, base: CFrame, pose: Poses.Pose, parts: { BasePart }, frames: { CFrame })
	local h = pose.grow * math.max(0.05, pose.squash)
	local w = pose.grow / math.sqrt(math.max(0.15, pose.squash))
	local r = pose.root
	local s = rig.size
	local center = Vector3.new(0, pose.pivot * s, 0)
	local model = base
		* CFrame.new(center + Vector3.new(r.x, r.y, r.z) * s)
		* CFrame.Angles(r.rx, r.ry, r.rz)
		* CFrame.new(-center)
	table.clear(rig.frames)
	for i, piece in rig.pieces do
		local name = piece.bone
		local o = pose.bones[name]
		local position = scaled(piece.offset.Position, w, h)
		local k, tall = 1, 1
		if o and (o.k ~= 1 or o.h ~= 1) and rig.bones[name] then
			local pivot = scaled(rig.bones[name].pivot, w, h)
			local relative = (position - pivot) * o.k
			position = pivot + Vector3.new(relative.X, relative.Y * o.h, relative.Z)
			k, tall = o.k, o.h
		end
		local up = rig.up[i]
		local sw, sh = w * k, h * k * tall
		-- Les tailles ne sont réécrites que si la déformation change.
		local stretch = sw * 1000 + sh
		if math.abs(stretch - rig.stretch[i]) > 0.008 then
			rig.stretch[i] = stretch
			piece.part.Size = Vector3.new(
				piece.size.X * (sw + (sh - sw) * up.X),
				piece.size.Y * (sw + (sh - sw) * up.Y),
				piece.size.Z * (sw + (sh - sw) * up.Z)
			)
		end
		table.insert(parts, piece.part)
		table.insert(frames, model * boneFrame(rig, pose, name, w, h) * (piece.offset.Rotation + position))
	end
end

-- Teinte toutes les pièces vers `color` (0 = couleurs d'origine).
function Rig.tint(rig: Rig, color: Color3, amount: number)
	for _, piece in rig.pieces do
		piece.part.Color = if amount > 0 then piece.color:Lerp(color, amount) else piece.color
	end
end

function Rig.fade(rig: Rig, fade: number)
	for i, piece in rig.pieces do
		piece.part.Transparency = rig.base[i] + (1 - rig.base[i]) * fade
	end
end

return Rig
