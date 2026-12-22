--!strict
-- Trouve le cristal visé : sous un point de l'écran, ou le plus proche à portée.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local folder = Workspace:WaitForChild("IleMiniere"):WaitForChild("Crystals") :: Folder

local Targeting = {}

Targeting.folder = folder

local function rootPosition(): Vector3?
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root.Position else nil
end

function Targeting.inReach(node: BasePart): boolean
	local position = rootPosition()
	local range = folder:GetAttribute("Range")
	return position ~= nil
		and type(range) == "number"
		and node:IsDescendantOf(folder)
		and node:GetAttribute("Alive") == true
		and (node.Position - position).Magnitude <= range
end

-- (x, y) : coordonnées d'un InputObject.
function Targeting.atScreen(x: number, y: number): BasePart?
	local camera = Workspace.CurrentCamera
	if not camera then
		return nil
	end
	local ray = camera:ScreenPointToRay(x, y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = if player.Character then { player.Character :: Instance } else {}
	local result = Workspace:Raycast(ray.Origin, ray.Direction * 500, params)
	local hit = result and result.Instance
	if hit and hit:IsA("BasePart") and hit:IsDescendantOf(folder) and Targeting.inReach(hit) then
		return hit
	end
	return nil
end

-- Le plus proche à portée, en préférant ceux que la pioche peut casser.
function Targeting.nearest(tier: number): BasePart?
	local position = rootPosition()
	if not position then
		return nil
	end
	local best: BasePart? = nil
	local bestScore = math.huge
	for _, model in folder:GetChildren() do
		local node = model:FindFirstChild("Node")
		if node and node:IsA("BasePart") and Targeting.inReach(node) then
			local required = node:GetAttribute("Tier")
			local penalty = if type(required) == "number" and required > tier then 1000 else 0
			local score = (node.Position - position).Magnitude + penalty
			if score < bestScore then
				best, bestScore = node, score
			end
		end
	end
	return best
end

return Targeting
