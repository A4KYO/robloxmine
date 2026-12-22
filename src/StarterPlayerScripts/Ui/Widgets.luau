--!strict
-- Petites briques d'interface construites par code.

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)

local Widgets = {}

export type Button = {
	instance: TextButton,
	setEnabled: (boolean) -> (),
	setText: (string) -> (),
}

export type LabelProps = {
	text: string?,
	size: UDim2,
	position: UDim2?,
	anchor: Vector2?,
	color: Color3?,
	maxSize: number?,
	alignX: Enum.TextXAlignment?,
	body: boolean?,
}

function Widgets.corner(parent: Instance, radius: number?)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 10)
	corner.Parent = parent
end

function Widgets.stroke(parent: GuiObject, color: Color3?, thickness: number?): UIStroke
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Theme.stroke
	stroke.Thickness = thickness or 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent
	return stroke
end

function Widgets.frame(parent: Instance, size: UDim2, position: UDim2?, color: Color3?): Frame
	local frame = Instance.new("Frame")
	frame.Size = size
	frame.Position = position or UDim2.new()
	frame.BorderSizePixel = 0
	if color then
		frame.BackgroundColor3 = color
		Widgets.corner(frame)
	else
		frame.BackgroundTransparency = 1
	end
	frame.Parent = parent
	return frame
end

local function fitText(target: TextLabel | TextButton, maxSize: number)
	target.TextScaled = true
	target.TextWrapped = true
	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = 9
	constraint.MaxTextSize = maxSize
	constraint.Parent = target
end

function Widgets.label(parent: Instance, props: LabelProps): TextLabel
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = props.size
	label.Position = props.position or UDim2.new()
	label.AnchorPoint = props.anchor or Vector2.zero
	label.Font = if props.body then Theme.bodyFont else Theme.font
	label.TextColor3 = props.color or Theme.text
	label.TextXAlignment = props.alignX or Enum.TextXAlignment.Center
	label.Text = props.text or ""
	fitText(label, props.maxSize or 18)
	label.Parent = parent
	return label
end

function Widgets.button(
	parent: Instance,
	text: string,
	color: Color3,
	size: UDim2,
	position: UDim2,
	onActivated: () -> ()
): Button
	local button = Instance.new("TextButton")
	button.Size = size
	button.Position = position
	button.BackgroundColor3 = color
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Font = Theme.font
	button.TextColor3 = Theme.text
	button.TextStrokeTransparency = 0.6
	button.Text = text
	fitText(button, 17)
	Widgets.corner(button)
	Widgets.stroke(button)

	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 6)
	padding.PaddingRight = UDim.new(0, 6)
	padding.PaddingTop = UDim.new(0, 4)
	padding.PaddingBottom = UDim.new(0, 4)
	padding.Parent = button

	local shine = Instance.new("UIGradient")
	shine.Rotation = 90
	shine.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(200, 200, 200))
	shine.Parent = button

	local scale = Instance.new("UIScale")
	scale.Parent = button

	local enabled = true
	button.Activated:Connect(function()
		if not enabled then
			return
		end
		scale.Scale = 0.93
		TweenService:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		onActivated()
	end)
	button.Parent = parent

	return {
		instance = button,
		-- Le bouton reste sélectionnable pour que la manette ne perde pas le focus.
		setEnabled = function(value: boolean)
			enabled = value
			button.AutoButtonColor = value
			button.BackgroundColor3 = if value then color else Theme.disabled
			button.TextColor3 = if value then Theme.text else Theme.muted
		end,
		setText = function(value: string)
			button.Text = value
		end,
	}
end

return Widgets
