--!strict
-- ScreenGui avec une racine mise à l'échelle (1 sur téléphone, jusqu'à 1,6 en 1080p).

local Screen = {}

function Screen.new(playerGui: Instance, name: string, displayOrder: number): Frame
	local gui = Instance.new("ScreenGui")
	gui.Name = name
	gui.ResetOnSpawn = false
	gui.DisplayOrder = displayOrder
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local root = Instance.new("Frame")
	root.Name = "Root"
	root.BackgroundTransparency = 1
	root.Parent = gui

	local scale = Instance.new("UIScale")
	scale.Parent = root

	local function resize()
		local size = gui.AbsoluteSize
		local factor = math.clamp(math.min(size.X / 800, size.Y / 450), 1, 1.6)
		scale.Scale = factor
		root.Size = UDim2.fromScale(1 / factor, 1 / factor)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	gui.Parent = playerGui
	resize()

	return root
end

-- Le fond sombre d'un voile couvre tout l'écran, barre du haut et encoche comprises ; le voile
-- reste à sa place et continue d'absorber les clics.
function Screen.backdrop(veil: GuiObject)
	local owner = veil:FindFirstAncestorOfClass("ScreenGui") :: ScreenGui
	local gui = Instance.new("ScreenGui")
	gui.Name = owner.Name .. "Fond"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.DisplayOrder = owner.DisplayOrder - 1

	local shade = Instance.new("Frame")
	shade.Size = UDim2.fromScale(1, 1)
	shade.BorderSizePixel = 0
	shade.BackgroundColor3 = veil.BackgroundColor3
	shade.BackgroundTransparency = veil.BackgroundTransparency
	shade:SetAttribute("Traversant", true)
	shade.Parent = gui
	veil.BackgroundTransparency = 1

	local function sync()
		gui.Enabled = veil.Visible and owner.Enabled
	end
	veil:GetPropertyChangedSignal("Visible"):Connect(sync)
	owner:GetPropertyChangedSignal("Enabled"):Connect(sync)
	sync()
	gui.Parent = owner.Parent
end

return Screen
