--!strict
-- Gros bouton doré « SAUTE ! » en bas au centre, avec remplissage de recharge.
-- Maintenu (doigt, souris ou touche E), il retire dès que la recharge le permet.

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Icon3D = require(script.Parent.Icon3D)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local FireButton = {}

local KEY = Enum.KeyCode.E

function FireButton.new(root: Frame, touch: boolean, onDown: (boolean) -> ())
	local button = Instance.new("TextButton")
	button.Name = "Tir"
	button.Text = ""
	button.AutoButtonColor = false
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.new(0.5, 10, 1, -81) -- au-dessus de la barre des rangs
	button.Size = UDim2.fromOffset(220, 54)
	button.BackgroundColor3 = Color3.fromRGB(175, 80, 10) -- lèvre orange foncé
	button.Parent = root
	Widgets.corner(button, 14)
	Widgets.stroke(button, Theme.stroke, 4)
	local face = Widgets.frame(button, UDim2.new(1, 0, 1, -7), nil, Theme.gold)
	Widgets.gradient(face, Color3.fromRGB(255, 228, 80), Color3.fromRGB(255, 132, 20))
	Widgets.studs(face, 7, 2)

	local shade = Widgets.frame(face, UDim2.fromScale(1, 1), nil, Theme.stroke)
	local recharge = Instance.new("UIGradient")
	recharge.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.499, 1),
		NumberSequenceKeypoint.new(0.5, 0.45),
		NumberSequenceKeypoint.new(1, 0.45),
	})
	recharge.Offset = Vector2.new(0.5, 0)
	recharge.Parent = shade

	local label = Widgets.label(face, {
		text = "SAUTE !",
		size = UDim2.new(1, if touch then -46 else -82, 1, -8),
		position = UDim2.fromOffset(40, 4),
		maxSize = 28,
	})
	label.ZIndex = 2
	label.TextWrapped = false
	if not touch then
		local key = Widgets.frame(face, UDim2.fromOffset(30, 30), UDim2.new(1, -38, 0.5, -15), Color3.fromRGB(92, 66, 20))
		Widgets.corner(key, 8)
		key.ZIndex = 2
		Widgets.label(key, { text = KEY.Name, size = UDim2.fromScale(1, 1), maxSize = 18 })
	end
	-- Le fantôme chevauche le bord gauche.
	local icon = Icon3D.new(button, "fantome", { size = UDim2.fromOffset(62, 64), position = UDim2.fromOffset(-24, -10), emoji = "👻" })
	icon.instance.ZIndex = 3
	local scale = Widgets.scale(button)

	local function press(value: number)
		TweenService:Create(scale, TweenInfo.new(0.07), { Scale = value }):Play()
	end

	local held: InputObject? = nil
	local function start(input: InputObject)
		held = input
		press(0.92)
		onDown(true)
	end
	local function release()
		if held then
			held = nil
			press(1)
			onDown(false)
		end
	end
	button.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if held or (kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1) then
			return
		end
		if input.UserInputState == Enum.UserInputState.Begin then
			start(input)
		end
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and not held and input.KeyCode == KEY and button.Visible then
			start(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		local current = held
		if not current then
			return
		end
		local mouse = input.UserInputType == Enum.UserInputType.MouseButton1 and current.UserInputType == input.UserInputType
		local key = input.KeyCode == KEY and current.KeyCode == KEY
		if input == current or mouse or key then
			release()
		end
	end)
	UserInputService.WindowFocusReleased:Connect(release)

	local tween: Tween? = nil
	return {
		cooldown = function(seconds: number)
			if tween then
				tween:Cancel()
			end
			recharge.Offset = Vector2.new(-0.5, 0)
			local nextTween = TweenService:Create(recharge, TweenInfo.new(math.max(0.05, seconds), Enum.EasingStyle.Linear), { Offset = Vector2.new(0.5, 0) })
			tween = nextTween
			nextTween:Play()
		end,
		setVisible = function(visible: boolean)
			if not visible then
				release()
			end
			button.Visible = visible
		end,
	}
end

return FireButton
