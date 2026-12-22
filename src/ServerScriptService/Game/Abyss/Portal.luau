--!strict
-- Portail du Gouffre dans la mine : décor, détection et compte à rebours.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Build = require(script.Parent.Parent.Build)
local Sessions = require(script.Parent.Parent.Sessions)
local Layout = require(script.Parent.Parent.Logic.Layout)

-- Entre les zones de cristaux, loin des ponts et du plot de vente.
local POSITION = Vector3.new(0, Layout.GroundY, -44)
local RADIUS = 6

local Portal = {}

-- Devant le portail (sans être dessus), côté centre de la mine.
Portal.Beside = CFrame.lookAt(POSITION + Vector3.new(0, 4, 10), POSITION + Vector3.new(0, 4, 0))

local disc: BasePart? = nil
local deadline = 0

function Portal.build(parent: Instance)
	local violet = Color3.fromRGB(170, 70, 255)
	local rock = Color3.fromRGB(60, 45, 90)
	local pad = Build.cylinder(parent, CFrame.new(POSITION + Vector3.new(0, 0.3, 0)), 0.4, RADIUS * 2, violet, Enum.Material.Neon)
	pad.Name = "Portail"
	Build.ghost(pad)
	pad:SetAttribute("Countdown", 0)
	pad:SetAttribute("Waiting", 0)
	local light = Instance.new("PointLight")
	light.Color = violet
	light.Range = 18
	light.Parent = pad
	for _, x in { -7, 7 } do
		Build.part(parent, CFrame.new(POSITION + Vector3.new(x, 6, 0)), Vector3.new(2, 12, 2), rock, Enum.Material.Rock)
	end
	Build.part(parent, CFrame.new(POSITION + Vector3.new(0, 12.5, 0)), Vector3.new(16.5, 1.8, 2.4), rock, Enum.Material.Rock)
	Build.sign(parent, POSITION + Vector3.new(0, 16, 0), 14, 3.5, "LE GOUFFRE\nMarche sur le disque violet")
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
