--!strict
-- Pioche visible (modèle Blender ou pièces de base) : soudée à la main droite (R6 et R15).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Config.Economy)
local Meshes = require(script.Parent.Meshes)

local Pickaxe = {}

local function piece(model: Model, hand: BasePart, offset: CFrame, size: Vector3, color: Color3, material: Enum.Material)
	local part = Instance.new("Part")
	part.Size = size
	part.Color = color
	part.Material = material
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.CFrame = hand.CFrame * offset
	local weld = Instance.new("Weld")
	weld.Part0 = hand
	weld.Part1 = part
	weld.C0 = offset
	weld.Parent = part
	part.Parent = model
end

function Pickaxe.equip(character: Model, tier: number)
	local hand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
	if not hand or not hand:IsA("BasePart") then
		return
	end
	local old = character:FindFirstChild("Pioche")
	if old then
		old:Destroy()
	end

	local info = Economy.Pickaxes[tier]
	local model = Instance.new("Model")
	model.Name = "Pioche"
	local grip = CFrame.new(0, if hand.Name == "RightHand" then 0 else -1, 0)
	local material = if tier >= 4 then Enum.Material.Neon else Enum.Material.Metal
	if Meshes.has("pickaxe") then
		-- Même repère que la prise : manche vers -Z, pointes en haut et en bas.
		for _, part in Meshes.place(model, "pickaxe", hand.CFrame * grip, { weldTo = hand }) do
			if Meshes.key(part) == "iron" then
				part.Color = info.color
				part.Material = material
			end
		end
	else
		piece(model, hand, grip * CFrame.new(0, 0, -1.2), Vector3.new(0.3, 0.3, 3.2), Color3.fromRGB(130, 85, 50), Enum.Material.Wood)
		piece(model, hand, grip * CFrame.new(0, 0, -2.6), Vector3.new(0.45, 1.5, 0.5), info.color, material)
		for _, side in { -1, 1 } do
			local tip = CFrame.new(0, side * 0.95, -2.42) * CFrame.Angles(side * math.rad(30), 0, 0)
			piece(model, hand, grip * tip, Vector3.new(0.3, 0.8, 0.3), info.color, material)
		end
	end
	model.Parent = character
end

return Pickaxe
