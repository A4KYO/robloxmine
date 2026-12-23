--!strict
-- Arc lumineux du coup et traînée sur la pioche, sans texture. Tout est local et temporaire.

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Slash = {}

local PIECES = 8 -- courbes de Bézier mises bout à bout : un arc de cercle lisse
local FADE = 0.14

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

local function arc(root: BasePart, direction: Vector3, combo: number)
	local shape = SHAPES[combo] or SHAPES[1]
	local holder = Instance.new("Part")
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanQuery = false
	holder.CanTouch = false
	holder.CastShadow = false
	holder.Transparency = 1
	holder.Size = Vector3.one * 0.2
	holder.CFrame = CFrame.lookAt(root.Position, root.Position + direction)
	holder.Parent = folder

	local axis: Vector3 = shape.axis.Unit
	local forward = Vector3.new(0, 0, -1)
	local span = math.rad(shape.to - shape.from)
	local points: { Attachment } = {}
	local widths: { number } = {}
	for index = 0, PIECES do
		local t = index / PIECES
		local angle = math.rad(shape.from) + span * t
		local outward = axis * math.sin(angle) + forward * math.cos(angle)
		local tangent = axis * math.cos(angle) - forward * math.sin(angle)
		local point = Instance.new("Attachment")
		-- L'axe X de l'attache donne la tangente de la courbe.
		point.CFrame = CFrame.fromMatrix(outward * shape.radius + Vector3.new(0, 0.4, 0), tangent, outward)
		point.Parent = holder
		points[index + 1] = point
		-- Pointu aux deux bouts, large vers la tête du coup.
		widths[index + 1] = shape.width * 1.35 * math.max(0, math.sin(math.pi * t ^ 0.7))
	end

	local handle = 4 / 3 * math.tan(span / PIECES / 4) * shape.radius
	local function alpha(t: number): number
		return 0.6 - 0.5 * t
	end
	for index = 1, PIECES do
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = points[index], points[index + 1]
		beam.CurveSize0, beam.CurveSize1 = handle, handle
		beam.Width0, beam.Width1 = widths[index], widths[index + 1]
		beam.Color = ColorSequence.new(shape.color)
		beam.Transparency = NumberSequence.new(alpha((index - 1) / PIECES), alpha(index / PIECES))
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.FaceCamera = true
		beam.Segments = 8
		beam.Parent = holder
		-- La queue s'efface d'abord.
		TweenService:Create(beam, TweenInfo.new(FADE * (0.5 + 0.5 * index / PIECES), Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
			Width0 = 0,
			Width1 = 0,
		}):Play()
	end
	task.delay(FADE, holder.Destroy, holder)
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
