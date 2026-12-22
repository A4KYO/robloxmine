--!strict
-- Fenêtres modales : titre, bouton X, fermeture avec B (manette), une seule ouverte.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Panel = {}

local CLOSE_ACTION = "IleMiniereFermerPanneau"

export type Panel = {
	body: ScrollingFrame,
	open: (focus: GuiObject?) -> (),
	close: () -> (),
	isOpen: () -> boolean,
	onClose: (callback: () -> ()) -> (),
}

local current: Panel? = nil

local function usingGamepad(): boolean
	return string.find(UserInputService:GetLastInputType().Name, "Gamepad") ~= nil
end

function Panel.new(root: Frame, title: string, bodyHeight: number): Panel
	-- Voile qui absorbe les clics pour ne pas miner à travers la fenêtre.
	local veil = Instance.new("TextButton")
	veil.Name = title
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundColor3 = Color3.new(0, 0, 0)
	veil.BackgroundTransparency = 0.45
	veil.BorderSizePixel = 0
	veil.Text = ""
	veil.AutoButtonColor = false
	veil.Selectable = false
	veil.Visible = false
	veil.Parent = root

	local window = Widgets.frame(veil, UDim2.new(1, -16, 1, -8), UDim2.fromScale(0.5, 0.5), Theme.panel)
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Active = true
	window.SelectionGroup = true
	window.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
	window.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
	window.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
	window.SelectionBehaviorRight = Enum.SelectionBehavior.Stop
	Widgets.stroke(window, Theme.blue, 3)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(560, bodyHeight + 60)
	limit.Parent = window
	local pop = Instance.new("UIScale")
	pop.Parent = window

	Widgets.label(window, {
		text = title,
		size = UDim2.new(1, -112, 0, 36),
		position = UDim2.fromOffset(56, 8),
		maxSize = 24,
		color = Theme.gold,
	})

	local body = Instance.new("ScrollingFrame")
	body.Position = UDim2.fromOffset(8, 56)
	body.Size = UDim2.new(1, -16, 1, -60)
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.CanvasSize = UDim2.fromOffset(0, bodyHeight)
	body.ScrollingDirection = Enum.ScrollingDirection.Y
	body.ScrollBarThickness = 5
	body.Selectable = false
	body.Parent = window

	local closeCallbacks: { () -> () } = {}
	local returnFocus: GuiObject? = nil
	local panel: Panel

	local function close()
		if not veil.Visible then
			return
		end
		veil.Visible = false
		if current == panel then
			current = nil
			ContextActionService:UnbindAction(CLOSE_ACTION)
		end
		local selected = GuiService.SelectedObject
		if selected and selected:IsDescendantOf(veil) then
			GuiService.SelectedObject = if usingGamepad() then returnFocus else nil
		end
		for _, callback in closeCallbacks do
			callback()
		end
	end

	local closeButton =
		Widgets.button(window, "X", Theme.red, UDim2.fromOffset(44, 44), UDim2.new(1, -50, 0, 6), close)

	panel = {
		body = body,
		open = function(focus: GuiObject?)
			local previous = current
			if previous and previous ~= panel then
				previous.close()
			end
			current = panel
			returnFocus = GuiService.SelectedObject
			veil.Visible = true
			body.CanvasPosition = Vector2.zero
			pop.Scale = 0.9
			TweenService:Create(pop, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
			ContextActionService:BindActionAtPriority(CLOSE_ACTION, function(_, inputState: Enum.UserInputState)
				if inputState == Enum.UserInputState.Begin then
					close()
				end
				return Enum.ContextActionResult.Sink
			end, false, 3000, Enum.KeyCode.ButtonB)
			if usingGamepad() then
				GuiService.SelectedObject = focus or closeButton.instance
			end
		end,
		close = close,
		isOpen = function()
			return veil.Visible
		end,
		onClose = function(callback: () -> ())
			table.insert(closeCallbacks, callback)
		end,
	}
	return panel
end

return Panel
