--!strict
-- Fenêtre centrale avec titre, fermeture et liste défilante.

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Window = {}

export type Window = {
	list: ScrollingFrame,
	subtitle: TextLabel,
	open: () -> (),
	close: () -> (),
	isOpen: () -> boolean,
}

function Window.new(root: Frame, title: string, onChanged: () -> ()): Window
	local veil = Instance.new("TextButton")
	veil.Text = ""
	veil.AutoButtonColor = false
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundColor3 = Theme.stroke
	veil.BackgroundTransparency = 0.45
	veil.BorderSizePixel = 0
	veil.Visible = false
	veil.Parent = root

	local panel = Widgets.frame(veil, UDim2.new(0.92, 0, 0.94, 0), UDim2.fromScale(0.5, 0.5), Theme.panel)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Active = true
	Widgets.stroke(panel, Theme.violet, 4)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(520, 420)
	limit.Parent = panel

	Widgets.label(panel, { text = title, size = UDim2.new(1, -116, 0, 32), position = UDim2.fromOffset(58, 6), maxSize = 26 })
	local subtitle = Widgets.label(panel, { size = UDim2.new(1, -24, 0, 20), position = UDim2.fromOffset(12, 42), maxSize = 15, color = Theme.gold })

	local list = Instance.new("ScrollingFrame")
	list.Position = UDim2.fromOffset(10, 66)
	list.Size = UDim2.new(1, -20, 1, -76)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 8
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	local function set(open: boolean)
		if veil.Visible ~= open then
			veil.Visible = open
			onChanged()
		end
	end
	Widgets.button(panel, "X", Theme.red, UDim2.fromOffset(46, 46), UDim2.new(1, -52, 0, 6), function()
		set(false)
	end)

	return {
		list = list,
		subtitle = subtitle,
		open = function()
			set(true)
		end,
		close = function()
			set(false)
		end,
		isOpen = function()
			return veil.Visible
		end,
	}
end

return Window
