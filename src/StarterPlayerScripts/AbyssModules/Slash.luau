--!strict
-- Arc lumineux du coup et traînée sur la pioche, sans texture. Tout est local et temporaire.

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Slash = {}

local SEGMENTS = 10

-- Sens de chaque coup : axe de balayage (x droite, y haut), angles de départ et d'arrivée.
local SHAPES = {
	{ axis = Vector3.new(-0.76, -0.65, 0), from = -85, to = 85, radius = 5, width = 1, color = Color3.fromRGB(190, 240, 255) },
	{ axis = Vector3.new(0.99, 0.12, 0), from = -90, to = 90, radius = 5.2, width = 1, color = Color3.fromRGB(150, 210, 255) },
	{ axis = Vector3.new(0, -1, 0), from = -105, to = 55, radius = 6.4, width = 2.1, color = Color3.fromRGB(255, 205, 50) },
}

local folder = Instance.new("Folder")
folder.Name = "GouffreCoups"
folder.Parent = Workspace

local ticket = 0

local function part(size: Vector3, color: Color3): Part
	local created = Instance.new("Part")
	created.Anchored = true
	created.CanCollide = false
	created.CanQuery = false
	created.CanTouch = false
	created.CastShadow = false
	created.Material = Enum.Material.Neon
	created.Color = color
	created.Size = size
	return created
end

local function arc(root: BasePart, direction: Vector3, combo: number)
	local shape = SHAPES[combo] or SHAPES[1]
	local base = CFrame.lookAt(root.Position, root.Position + direction)
	local function point(degrees: number): Vector3
		local angle = math.rad(degrees)
		local axis: Vector3 = shape.axis
		local offset = axis * math.sin(angle) + Vector3.new(0, 0, -math.cos(angle))
		return (base:PointToWorldSpace(offset * shape.radius + Vector3.new(0, 0.4, 0)))
	end
	local span = shape.to - shape.from
	for index = 1, SEGMENTS do
		local a = point(shape.from + span * (index - 1) / SEGMENTS)
		local b = point(shape.from + span * index / SEGMENTS)
		-- Fin au départ, large vers la tête du coup.
		local taper = math.sin(math.pi * (index / (SEGMENTS + 1)) ^ 0.7)
		local width = shape.width * (0.25 + 1.1 * taper)
		local segment = part(Vector3.new(width, 0.12, (b - a).Magnitude * 1.15), shape.color)
		local middle = a:Lerp(b, 0.5)
		local outward = middle - base.Position
		segment.CFrame = CFrame.lookAt(middle, b, outward:Cross(b - a))
		segment.Transparency = 0.15
		segment.Parent = folder
		local time = 0.1 + index * 0.012
		TweenService:Create(segment, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Transparency = 1,
			Size = Vector3.new(0.05, 0.05, segment.Size.Z),
		}):Play()
		task.delay(time, segment.Destroy, segment)
	end
end

-- Traînée le long de la tête de pioche (la prise suit Pickaxe.equip côté serveur).
local function streak(character: Model, combo: number, time: number)
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not hand or not hand:IsA("BasePart") then
		return
	end
	local grip = if hand.Name == "RightHand" then 0 else -1
	local near, far = Instance.new("Attachment"), Instance.new("Attachment")
	near.Position = Vector3.new(0, grip, -1.4)
	far.Position = Vector3.new(0, grip, -3.3)
	near.Parent, far.Parent = hand, hand
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = near, far
	trail.Color = ColorSequence.new((SHAPES[combo] or SHAPES[1]).color)
	trail.Transparency = NumberSequence.new(0.15, 1)
	trail.Lifetime = if combo == 3 then 0.2 else 0.13
	trail.LightEmission = 1
	trail.Parent = hand
	task.delay(time, function()
		trail.Enabled = false
		task.wait(trail.Lifetime)
		trail:Destroy()
		near:Destroy()
		far:Destroy()
	end)
end

-- `after` : délai avant la frappe ; `time` : durée totale du coup.
function Slash.play(character: Model, direction: Vector3, combo: number, after: number, time: number)
	streak(character, combo, time * 0.8)
	local mine = ticket
	task.delay(after, function()
		local root = character:FindFirstChild("HumanoidRootPart")
		if mine == ticket and root and root:IsA("BasePart") then
			arc(root, direction, combo)
		end
	end)
end

-- Annule les arcs en attente et retire ceux à l'écran.
function Slash.clear()
	ticket += 1
	folder:ClearAllChildren()
end

return Slash
