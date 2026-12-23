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
	label.TextScaled = true
	label.TextWrapped = true
	local maxSize = props.maxSize or 18
	local constraint = Instance.new("UITextSizeConstraint")
	constraint.MinTextSize = 9
	constraint.MaxTextSize = maxSize
	constraint.Parent = label
	-- Contour du texte (mode contextuel : n'affecte pas la bordure du fond).
	local outline = Instance.new("UIStroke")
	outline.Color = Theme.stroke
	outline.Thickness = if props.body then 1 elseif maxSize < 18 then 1.5 else 2
	outline.Parent = label
	label.Parent = parent
	return label
end

-- Petit rebond d'échelle pour signaler un changement.
function Widgets.pop(scale: UIScale, from: number?)
	scale.Scale = from or 1.3
	TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

function Widgets.scale(parent: GuiObject): UIScale
	local scale = Instance.new("UIScale")
	scale.Parent = parent
	return scale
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
	button.Text = ""
	Widgets.corner(button, 12)
	Widgets.stroke(button, Theme.stroke, 3)
	local label = Widgets.label(button, {
		text = text,
		size = UDim2.new(1, -10, 1, -8),
		position = UDim2.fromOffset(5, 4),
	})
	local scale = Widgets.scale(button)

	local enabled = true
	button.Activated:Connect(function()
		if enabled then
			Widgets.pop(scale, 0.92)
			onActivated()
		end
	end)
	button.Parent = parent

	return {
		instance = button,
		setEnabled = function(value: boolean)
			enabled = value
			button.AutoButtonColor = value
			button.BackgroundColor3 = if value then color else Theme.disabled
			label.TextColor3 = if value then Theme.text else Theme.muted
		end,
		setText = function(value: string)
			label.Text = value
		end,
	}
end

return Widgets
