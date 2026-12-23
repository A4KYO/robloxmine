--!strict
-- Le petit fantôme rond (réserve réutilisée) et le cadenas « trop fort ».

local AnimalModel = require(script.Parent.AnimalModel)

export type Visual = { root: Part, size: number }

local free: { Visual } = {}
local HIDDEN = CFrame.new(0, -500, 0)
local lockPart: Part? = nil
local lockGui: BillboardGui? = nil
local lockTime = 0

local GhostModel = {}

local function build(): Visual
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
	return { root = root, size = 1 }
end

-- La taille est fixée à la sortie de la réserve : les bouts soudés sont replacés à l'échelle.
local function resize(visual: Visual, size: number)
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
	visual.root.Parent = workspace
	resize(visual, math.clamp(radius * 1.6, 2, 9))
	return visual
end

function GhostModel.give(visual: Visual)
	visual.root.Parent = nil
	table.insert(free, visual)
end

function GhostModel.place(visual: Visual, position: Vector3, direction: Vector3, age: number)
	local wobble = CFrame.Angles(0, 0, math.sin(age * 18) * 0.25)
	visual.root.CFrame = CFrame.lookAt(position, position + direction) * wobble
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
