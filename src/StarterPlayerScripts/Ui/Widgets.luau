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

-- Dégradé vertical ; avec lip, le bas est plus sombre (effet de relief).
function Widgets.gradient(parent: GuiObject, lip: boolean?)
	local function grey(time: number, value: number): ColorSequenceKeypoint
		return ColorSequenceKeypoint.new(time, Color3.fromRGB(value, value, value))
	end
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(
		if lip
			then { grey(0, 255), grey(0.8, 220), grey(0.82, 155), grey(1, 155) }
			else { grey(0, 255), grey(1, 190) }
	)
	gradient.Parent = parent
end

-- Icône image ; nil si l'id est vide, pour que la mise en page reste sans trou.
function Widgets.icon(parent: Instance, id: string?, size: UDim2, position: UDim2): ImageLabel?
	if id == nil or id == "" then
		return nil
	end
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.Size = size
	image.Position = position
	image.Image = id
	image.ScaleType = Enum.ScaleType.Fit
	image.ZIndex = 2
	image.Parent = parent
	return image
end

local function fitText(target: TextLabel, maxSize: number)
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
	local maxSize = props.maxSize or 18
	fitText(label, maxSize)
	-- Contour du texte (mode contextuel : n'affecte pas la bordure du fond).
	local outline = Instance.new("UIStroke")
	outline.Color = Theme.stroke
	outline.Thickness = if props.body then 1 elseif maxSize < 18 then 1.5 else 2
	outline.Parent = label
	label.Parent = parent
	return label
end

function Widgets.button(
	parent: Instance,
	text: string,
	color: Color3,
	size: UDim2,
	position: UDim2,
	onActivated: () -> (),
	icon: string? -- affichée au-dessus du texte
): Button
	local button = Instance.new("TextButton")
	button.Size = size
	button.Position = position
	button.BackgroundColor3 = color
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Text = ""
	Widgets.corner(button, 12)
	Widgets.stroke(button, Theme.stroke, 3)
	Widgets.gradient(button, true)

	local shine = Widgets.frame(button, UDim2.new(1, -12, 0.28, 0), UDim2.fromOffset(6, 3), Theme.text)
	shine.BackgroundTransparency = 0.72

	-- Le texte est un enfant pour rester au-dessus du reflet.
	local hasIcon = Widgets.icon(button, icon, UDim2.new(1, -8, 1, -28), UDim2.fromOffset(4, 1)) ~= nil
	local label = Widgets.label(button, {
		text = text,
		size = if hasIcon then UDim2.new(1, -4, 0, 21) else UDim2.new(1, -10, 1, -12),
		position = if hasIcon then UDim2.new(0, 2, 1, -28) else UDim2.fromOffset(5, 3),
		maxSize = 18,
	})
	label.ZIndex = 3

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
			label.TextColor3 = if value then Theme.text else Theme.muted
		end,
		setText = function(value: string)
			label.Text = value
		end,
	}
end

return Widgets
