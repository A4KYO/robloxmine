--!strict
-- Animation des foreuses, uniquement côté client (pièces marquées "Animated" par le serveur).

local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local MAX_DISTANCE = 220

local Animations = {}

function Animations.start()
	RunService.Heartbeat:Connect(function()
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local t = os.clock()
		for _, part in CollectionService:GetTagged("Animated") do
			if not part:IsA("BasePart") then
				continue
			end
			local base = part:GetAttribute("BaseCFrame")
			if typeof(base) ~= "CFrame" or (base.Position - camera.CFrame.Position).Magnitude > MAX_DISTANCE then
				continue
			end
			if part:GetAttribute("Anim") == "Spin" then
				part.CFrame = CFrame.new(base.Position) * CFrame.Angles(0, t * 3, 0) * base.Rotation
			else
				part.CFrame = base + Vector3.new(0, math.sin(t * 4 + base.Position.X) * 0.6, 0)
			end
		end
	end)
end

return Animations
