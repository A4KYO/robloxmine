--!strict
-- Le petit fantôme rond (maillage « fantome » si présent, réserve réutilisée) et le cadenas « trop fort ».

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MeshModels = require(ReplicatedStorage.Shared.MeshModels)
local Models = require(ReplicatedStorage.Config.Models)
local AnimalModel = require(script.Parent.AnimalModel)

local MESH_HEIGHT = 2
local CENTER = Vector3.new(0, MESH_HEIGHT / 2, 0)

type Piece = { part: BasePart, weld: Weld, spec: Models.Part }
-- `model` contient la racine et ses pièces (contour : Highlight sur un Model).
export type Visual = { model: Model, root: Part, size: number, pieces: { Piece }? }

local free: { Visual } = {}
local HIDDEN = CFrame.new(0, -500, 0)
local lockPart: Part? = nil
local lockGui: BillboardGui? = nil
local lockTime = 0

local GhostModel = {}

-- Repère d'une pièce par rapport au centre du fantôme ; les bras tournent autour de leur pivot.
local function pose(spec: Models.Part, scale: number, turn: CFrame?): CFrame
	local model = MeshModels.model("fantome")
	local bone = if model then model.bones[spec.bone] else nil
	if turn and bone then
		return CFrame.new((bone.pivot - CENTER) * scale) * turn * CFrame.new((spec.offset - bone.pivot) * scale) * MeshModels.IMPORT
	end
	return CFrame.new((spec.offset - CENTER) * scale) * MeshModels.IMPORT
end

local function wrap(root: Part, size: number, pieces: { Piece }?): Visual
	local model = Instance.new("Model")
	model.Name = "HopFantome"
	root.Parent = model
	model.PrimaryPart = root
	return { model = model, root = root, size = size, pieces = pieces }
end

local function buildMesh(): Visual
	local root: Part = AnimalModel.part("HopFantome", Vector3.one * 0.2, Color3.new(1, 1, 1))
	root.Transparency = 1
	root.Anchored = true
	root.CFrame = CFrame.identity
	local pieces: { Piece } = {}
	local model = MeshModels.model("fantome")
	for _, spec in if model then model.parts else {} do
		local part = MeshModels.clone(spec, Vector3.one)
		if part then
			if not MeshModels.isEye(spec.name) then
				part.Transparency = 0.12
			end
			part.CFrame = pose(spec, 1)
			local weld = Instance.new("Weld")
			weld.Part0 = root
			weld.Part1 = part
			weld.C0 = pose(spec, 1)
			part.Parent = root
			weld.Parent = part
			table.insert(pieces, { part = part, weld = weld, spec = spec })
		end
	end
	return wrap(root, MESH_HEIGHT, pieces)
end

local function build(): Visual
	if MeshModels.has("fantome") then
		return buildMesh()
	end
	local white = Color3.fromRGB(235, 245, 255)
	local root: Part = AnimalModel.part("HopFantome", Vector3.one, white)
	root.Shape = Enum.PartType.Ball
	root.Material = Enum.Material.Neon
	root.Transparency = 0.35
	root.Anchored = true
	local function piece(size: Vector3, offset: Vector3, color: Color3, transparency: number)
		local part: Part = AnimalModel.part("Bout", size, color)
		part.Transparency = transparency
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = part
		part.CFrame = CFrame.new(offset)
		local weld = Instance.new("Weld")
		weld.Part0 = root
		weld.Part1 = part
		weld.C0 = CFrame.new(offset)
		part.Parent = root
		weld.Parent = part
	end
	root.CFrame = CFrame.identity
	for side = -1, 1, 2 do
		piece(Vector3.new(0.2, 0.3, 0.12), Vector3.new(side * 0.18, 0.1, -0.48), Color3.fromRGB(30, 30, 60), 0)
	end
	piece(Vector3.new(0.16, 0.2, 0.1), Vector3.new(0, -0.18, -0.47), Color3.fromRGB(30, 30, 60), 0)
	piece(Vector3.new(0.7, 0.6, 0.9), Vector3.new(0, -0.15, 0.45), white, 0.5)
	return wrap(root, 1, nil)
end

-- La taille est fixée à la sortie de la réserve : les bouts soudés sont replacés à l'échelle.
local function resize(visual: Visual, size: number)
	local pieces = visual.pieces
	if pieces then
		if math.abs(size - visual.size) > 0.01 then
			visual.size = size
			for _, piece in pieces do
				piece.part.Size = piece.spec.size * (size / MESH_HEIGHT)
				piece.weld.C0 = pose(piece.spec, size / MESH_HEIGHT)
			end
		end
		return
	end
	local ratio = size / visual.size
	if math.abs(ratio - 1) < 0.01 then
		return
	end
	local root = visual.root
	root.Size *= ratio
	for _, child in root:GetChildren() do
		if child:IsA("BasePart") then
			local weld = child:FindFirstChildOfClass("Weld")
			if weld then
				child.Size *= ratio
				weld.C0 = CFrame.new(weld.C0.Position * ratio)
			end
		end
	end
	visual.size = size
end

function GhostModel.take(radius: number): Visual
	local visual = table.remove(free) or build()
	visual.root.CFrame = HIDDEN
	visual.model.Parent = workspace
	resize(visual, math.clamp(radius * 1.6, 2, 9))
	return visual
end

function GhostModel.give(visual: Visual)
	visual.model.Parent = nil
	table.insert(free, visual)
end

-- Bras qui traînent vers l'arrière (`trail` de 0 à 1) en battant.
local function arms(visual: Visual, time: number, trail: number)
	local pieces = visual.pieces
	if not pieces then
		return
	end
	local scale = visual.size / MESH_HEIGHT
	local flap = math.sin(time * (4 + trail * 10)) * 0.2
	for _, piece in pieces do
		local bone = piece.spec.bone
		if bone == "armL" or bone == "armR" then
			local side = if bone == "armL" then 1 else -1
			piece.weld.C0 = pose(piece.spec, scale, CFrame.Angles(-0.7 * trail + flap, side * (0.9 * trail + flap * 0.5), 0))
		end
	end
end

function GhostModel.place(visual: Visual, position: Vector3, direction: Vector3, age: number)
	local wobble = CFrame.Angles(math.sin(age * 13) * 0.12, 0, math.sin(age * 18) * 0.25)
	visual.root.CFrame = CFrame.lookAt(position, position + direction) * wobble
	arms(visual, age, 1)
end

-- Fantôme porté par un joueur humain : flotte, penche et traîne les bras quand il avance.
function GhostModel.float(visual: Visual, position: Vector3, yaw: number, now: number, trail: number)
	local bob = Vector3.new(0, math.sin(now * 2.6) * 0.25, 0)
	visual.root.CFrame = CFrame.new(position + bob) * CFrame.Angles(0, yaw, 0) * CFrame.Angles(-0.25 * trail, 0, math.sin(now * 1.9) * 0.07)
	arms(visual, now % 1000, trail * 0.8)
end

function GhostModel.lock(position: Vector3)
	if not lockPart then
		local part: Part = AnimalModel.part("HopCadenas", Vector3.one * 0.2, Color3.new(1, 0, 0))
		part.Transparency = 1
		part.Anchored = true
		local gui = Instance.new("BillboardGui")
		gui.Size = UDim2.fromOffset(70, 70)
		gui.AlwaysOnTop = true
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.TextScaled = true
		label.Text = "🔒"
		label.Parent = gui
		gui.Parent = part
		lockPart = part
		lockGui = gui
	end
	local part = lockPart :: Part
	part.CFrame = CFrame.new(position)
	part.Parent = workspace
	lockTime = 0.8
end

function GhostModel.update(dt: number)
	if lockTime <= 0 then
		return
	end
	lockTime -= dt
	local gui = lockGui :: BillboardGui
	gui.StudsOffsetWorldSpace = Vector3.new(math.sin(lockTime * 45) * 0.5, 2, 0)
	if lockTime <= 0 then
		(lockPart :: Part).Parent = nil
	end
end

return GhostModel
