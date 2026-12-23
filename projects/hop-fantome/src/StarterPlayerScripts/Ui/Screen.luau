--!strict
-- ScreenGui avec une racine mise à l'échelle (1 sur téléphone, jusqu'à 1,9 en 1080p).

local Screen = {}

function Screen.new(playerGui: Instance, name: string, displayOrder: number): Frame
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.DisplayOrder = displayOrder
	-- Monte dans la barre du haut (vide au centre) pour dégager l'horizon.
	gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.BackgroundTransparency = 1
	root.Parent = gui

	local scale = Instance.new("UIScale")
	scale.Parent = root

	local function resize()
		local size = gui.AbsoluteSize
		local factor = math.clamp(math.min(size.X / 800, size.Y / 450), 1, 1.9)
		scale.Scale = factor
		root.Size = UDim2.fromScale(1 / factor, 1 / factor)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	gui.Parent = playerGui
	resize()

	return root
end

return Screen
