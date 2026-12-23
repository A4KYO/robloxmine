--!strict
-- Portail du Gouffre dans la mine : décor, détection et compte à rebours.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Build = require(script.Parent.Parent.Build)
local Sessions = require(script.Parent.Parent.Sessions)
local Layout = require(script.Parent.Parent.Logic.Layout)
local Props = require(script.Parent.Props)

-- Entre les zones de cristaux, loin des ponts et du plot de vente.
local POSITION = Vector3.new(0, Layout.GroundY, -44)
local RADIUS = 6

local Portal = {}

-- Devant le portail (sans être dessus), côté centre de la mine.
Portal.Beside = CFrame.lookAt(POSITION + Vector3.new(0, 4, 10), POSITION + Vector3.new(0, 4, 0))

local disc: BasePart? = nil
local deadline = 0

local ARM_COLORS = { Color3.fromRGB(175, 60, 255), Color3.fromRGB(120, 40, 235), Color3.fromRGB(220, 70, 230) }

-- Disque de 12 x 14 et trois bras en spirale. Les lames tournent chez le client (Ambiance).
local function vortex(parent: Instance, color: Color3)
	local centre = POSITION + Vector3.new(0, 7, 0)
	local heart = Build.part(parent, CFrame.new(centre), Vector3.new(12, 14, 0.2), Color3.fromRGB(70, 15, 140), Enum.Material.Neon)
	heart.Name = "Tourbillon"
	heart.Transparency = 0.25
	heart.CastShadow = false
	Build.ghost(heart)
	local round = Instance.new("SpecialMesh")
	round.MeshType = Enum.MeshType.Sphere
	round.Parent = heart
	for arm = 1, 3 do
		for i = 1, 7 do
			local reach = 0.12 + i * 0.115
			local angle = arm * 2 * math.pi / 3 + i * 0.55
			local x, y = math.cos(angle) * 6 * reach, math.sin(angle) * 7 * reach
			local tilt = math.atan2(0.115 * 7 * math.sin(angle) + 0.55 * reach * 7 * math.cos(angle), 0.115 * 6 * math.cos(angle) - 0.55 * reach * 6 * math.sin(angle))
			local size = Vector3.new(1.2 + reach * 3.4, 0.25 + reach * 0.45, 0.1)
			-- Devant le disque, des deux côtés.
			for _, ahead in { 0.3, -0.3 } do
				local frame = CFrame.new(centre + Vector3.new(x, y, ahead)) * CFrame.Angles(0, 0, tilt)
				local blade = Build.part(parent, frame, size, ARM_COLORS[arm], Enum.Material.Neon)
				blade.Transparency = 0.3
				blade.CastShadow = false
				Build.ghost(blade)
				blade:SetAttribute("Centre", centre)
				blade:SetAttribute("Portee", reach)
				blade:SetAttribute("Angle", angle)
				blade:SetAttribute("Vitesse", 0.9)
				blade:SetAttribute("Avance", ahead)
				CollectionService:AddTag(blade, "PortailLame")
			end
		end
	end
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(color)
	sparks.Rate = 4
	sparks.Lifetime = NumberRange.new(1, 1.6)
	sparks.Speed = NumberRange.new(0.5, 1.5)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.LightEmission = 0.2
	sparks.Size = NumberSequence.new(0.6, 0)
	sparks.Parent = heart
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = 14
	light.Brightness = 0.6
	light.Shadows = false
	light.Parent = heart
end

function Portal.build(parent: Instance)
	local violet = Color3.fromRGB(150, 50, 245)
	local rock = Color3.fromRGB(60, 45, 90)
	local pad = Build.cylinder(parent, CFrame.new(POSITION + Vector3.new(0, 0.3, 0)), 0.4, RADIUS * 2, violet, Enum.Material.Neon)
	pad.Name = "Portail"
	pad.Transparency = 0.35
	pad.CastShadow = false
	Build.ghost(pad)
	pad:SetAttribute("Countdown", 0)
	pad:SetAttribute("Waiting", 0)
	local frame: { BasePart } = {}
	for _, x in { -7, 7 } do
		table.insert(frame, Build.part(parent, CFrame.new(POSITION + Vector3.new(x, 7, 0)), Vector3.new(2, 14, 2), rock, Enum.Material.Rock))
	end
	table.insert(frame, Build.part(parent, CFrame.new(POSITION + Vector3.new(0, 14.9, 0)), Vector3.new(16.5, 1.8, 2.4), rock, Enum.Material.Rock))
	-- Façade de l'arche tournée vers la mine (+Z).
	local look: Abyss.Biome = { name = "Portail", rock = rock, floor = rock, glow = violet }
	if Props.place(parent, "portail_arche", CFrame.new(POSITION) * CFrame.Angles(0, math.pi, 0), look) then
		for _, part in frame do
			part.Transparency = 1
		end
	end
	vortex(parent, violet)
	-- Pancarte basse sur le côté : plus haut, elle passe sous les boutons de l'écran.
	local post = Build.part(parent, CFrame.new(POSITION + Vector3.new(11.5, 1.6, 4)), Vector3.new(0.5, 3.2, 0.5), Color3.fromRGB(100, 65, 40), Enum.Material.Wood)
	Build.ghost(post)
	local label = Build.sign(parent, POSITION + Vector3.new(11.5, 4.2, 4), 9, 2.6, "LE GOUFFRE\nEntre dans le portail")
	local board = label.Parent
	local margin = Instance.new("UIPadding")
	margin.PaddingTop, margin.PaddingBottom = UDim.new(0.08, 0), UDim.new(0.14, 0)
	margin.PaddingLeft, margin.PaddingRight = UDim.new(0.06, 0), UDim.new(0.06, 0)
	margin.Parent = label
	if board and board:IsA("BillboardGui") then
		board.MaxDistance = 90
	end
	disc = pad
end

local function standing(session: Sessions.Session): boolean
	local player = session.player
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if player:GetAttribute("InAbyss") or not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return false
	end
	local offset = root.Position - POSITION
	return offset.X * offset.X + offset.Z * offset.Z <= RADIUS * RADIUS and offset.Y > 0 and offset.Y < 14
end

-- Renvoie le groupe qui part, quand le compte à rebours se termine.
function Portal.step(now: number): { Sessions.Session }?
	local pad = disc
	if not pad then
		return nil
	end
	local waiting = {}
	for _, session in Sessions.all do
		if standing(session) then
			table.insert(waiting, session)
		end
	end
	if #waiting == 0 then
		deadline = 0
	elseif deadline == 0 then
		deadline = now + Abyss.Gather
	end
	local go = deadline > 0 and now >= deadline
	if go then
		deadline = 0
	end
	pad:SetAttribute("Waiting", if go then 0 else #waiting)
	pad:SetAttribute("Countdown", if deadline > 0 then math.ceil(deadline - now) else 0)
	return if go then waiting else nil
end

return Portal
