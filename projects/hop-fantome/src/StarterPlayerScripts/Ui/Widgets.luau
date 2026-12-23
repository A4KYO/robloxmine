--!strict
-- Petites briques d'interface construites par code.

local TweenService = game:GetService("TweenService")

local Theme = require(script.Parent.Theme)

local Widgets = {}

local LIP = 4

export type Button = {
	instance: TextButton,
	setEnabled: (boolean) -> (),
	setText: (string) -> (),
	face: Frame, -- dessus du bouton (s'enfonce à l'appui)
	label: TextLabel,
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
	corner.CornerRadius = UDim.new(0, radius or 14)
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

-- Aspect brillant : ombrage vertical (multiplie la couleur du fond) et reflet en haut.
-- `band = false` pour les grands panneaux. Ne pas utiliser sur un objet qui affiche du texte.
function Widgets.gloss(target: GuiObject, radius: number?, band: boolean?)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(178, 168, 205))
	gradient.Parent = target
	if band ~= false then
		local shine = Instance.new("Frame")
		shine.Name = "Reflet"
		shine.BackgroundColor3 = Color3.new(1, 1, 1)
		shine.BackgroundTransparency = 0.84
		shine.BorderSizePixel = 0
		shine.Position = UDim2.fromOffset(4, 2)
		shine.Size = UDim2.new(1, -8, 0.36, 0)
		shine.ZIndex = 0
		Widgets.corner(shine, radius or 14)
		shine.Parent = target
	end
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
	button.BorderSizePixel = 0
	button.AutoButtonColor = false
	button.Text = ""
	Widgets.corner(button, 16)
	Widgets.stroke(button, Theme.stroke, 3)
	-- Le fond sombre du bouton dépasse sous le dessus : c'est la lèvre.
	local face = Widgets.frame(button, UDim2.new(1, 0, 1, -LIP), nil, color)
	Widgets.corner(face, 16)
	Widgets.gloss(face, 16)
	local label = Widgets.label(face, {
		text = text,
		size = UDim2.new(1, -10, 1, -6),
		position = UDim2.fromOffset(5, 3),
	})
	local scale = Widgets.scale(button)

	local enabled = true
	local function paint()
		local base = if enabled then color else Theme.disabled
		face.BackgroundColor3 = base
		button.BackgroundColor3 = base:Lerp(Color3.new(0, 0, 0), 0.45)
		label.TextColor3 = if enabled then Theme.text else Theme.muted
	end
	paint()

	local function press(down: boolean)
		local y = if down and enabled then LIP - 1 else 0
		TweenService:Create(face, TweenInfo.new(0.07), { Position = UDim2.fromOffset(0, y) }):Play()
	end
	local function isPress(input: InputObject): boolean
		local kind = input.UserInputType
		return kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1
	end
	button.InputBegan:Connect(function(input)
		if isPress(input) then
			press(true)
		end
	end)
	button.InputEnded:Connect(function(input)
		if isPress(input) then
			press(false)
		end
	end)
	button.MouseLeave:Connect(function()
		press(false)
	end)
	button.Activated:Connect(function()
		if enabled then
			Widgets.pop(scale, 0.94)
			onActivated()
		end
	end)
	button.Parent = parent

	return {
		instance = button,
		face = face,
		label = label,
		setEnabled = function(value: boolean)
			enabled = value
			paint()
		end,
		setText = function(value: string)
			label.Text = value
		end,
	}
end

return Widgets
