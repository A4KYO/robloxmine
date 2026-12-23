--!strict
-- Fenêtre centrale avec titre, fermeture et liste défilante.

local Icon3D = require(script.Parent.Icon3D)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Window = {}

export type Window = {
	list: ScrollingFrame,
	subtitle: TextLabel,
	open: () -> (),
	close: () -> (),
	isOpen: () -> boolean,
	onFirstOpen: (() -> ()) -> (), -- pour ne construire les vignettes qu'à la première ouverture
}

function Window.new(root: Frame, title: string, onChanged: () -> (), model: string, emoji: string, color: Color3?): Window
	local veil = Instance.new("TextButton")
	veil.Text = ""
	veil.AutoButtonColor = false
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundColor3 = Theme.stroke
	veil.BackgroundTransparency = 0.45
	veil.BorderSizePixel = 0
	veil.Visible = false
	veil.Parent = root

	-- Centré dans la place libre sous les boutons de Roblox.
	local area = Widgets.frame(veil, UDim2.new(1, 0, 1, -68), UDim2.fromOffset(0, 62))
	local panel = Widgets.frame(area, UDim2.fromScale(0.92, 1), UDim2.fromScale(0.5, 0.5), Theme.panel)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Active = true
	Widgets.stroke(panel, Theme.stroke, 5)
	Widgets.gloss(panel, 14, false)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(520, 420)
	limit.Parent = panel

	local header = Widgets.frame(panel, UDim2.new(1, 0, 0, 50), nil, Theme.violet)
	local base = color or Theme.violet
	Widgets.gradient(header, base:Lerp(Color3.new(1, 1, 1), 0.3), base)
	Widgets.stroke(header, Theme.stroke, 3)
	Widgets.studs(header, 14, 2)
	Widgets.label(header, { text = title, size = UDim2.new(1, -120, 0, 36), position = UDim2.fromOffset(60, 7), maxSize = 28 })
	Icon3D.new(header, model, { size = UDim2.fromOffset(56, 56), position = UDim2.fromOffset(2, -8), emoji = emoji })
	local subtitle = Widgets.label(panel, { size = UDim2.new(1, -24, 0, 20), position = UDim2.fromOffset(12, 54), maxSize = 16 })
	Widgets.tint(subtitle, Theme.gold)

	local list = Instance.new("ScrollingFrame")
	list.Position = UDim2.fromOffset(10, 78)
	list.Size = UDim2.new(1, -20, 1, -86)
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 8
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	-- Marge pour que les bordures des cartes ne soient pas rognées.
	local margin = Instance.new("UIPadding")
	margin.PaddingLeft = UDim.new(0, 3)
	margin.PaddingTop = UDim.new(0, 3)
	margin.PaddingBottom = UDim.new(0, 3)
	margin.Parent = list

	local pending: (() -> ())? = nil
	local function set(open: boolean)
		if veil.Visible ~= open then
			if open and pending then
				local build = pending
				pending = nil
				build()
			end
			veil.Visible = open
			onChanged()
		end
	end
	Widgets.button(panel, "X", Theme.red, UDim2.fromOffset(44, 44), UDim2.new(1, -48, 0, 3), function()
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
		onFirstOpen = function(build: () -> ())
			pending = build
		end,
	}
end

return Window
