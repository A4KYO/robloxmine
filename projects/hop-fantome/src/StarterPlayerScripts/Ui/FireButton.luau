--!strict
-- Bouton de tir rond pour le tactile, placé à côté du bouton de saut, avec remplissage de recharge.
-- Il a son propre ScreenGui sans mise à l'échelle, comme les contrôles tactiles de Roblox.

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local FireButton = {}

function FireButton.new(playerGui: Instance, onDown: (boolean) -> ())
	local gui = Instance.new("ScreenGui")
	gui.Name = "HopTir"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 6

	local button = Instance.new("TextButton")
	button.Text = ""
	button.AutoButtonColor = false
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.BackgroundColor3 = Theme.violet
	button.Parent = gui
	Widgets.corner(button, 999)
	Widgets.stroke(button, Theme.mint, 3)

	local shade = Widgets.frame(button, UDim2.fromScale(1, 1), nil, Theme.stroke)
	Widgets.corner(shade, 999)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.499, 1),
		NumberSequenceKeypoint.new(0.5, 0.35),
		NumberSequenceKeypoint.new(1, 0.35),
	})
	gradient.Offset = Vector2.new(0, 0.5)
	gradient.Parent = shade

	local label = Widgets.label(button, { text = "👻\nTIR", size = UDim2.new(1, -12, 1, -12), position = UDim2.fromOffset(6, 6), maxSize = 26 })
	label.ZIndex = 3
	local scale = Widgets.scale(button)

	-- Mêmes seuils que le bouton de saut de Roblox (petit écran : 70 px, sinon 120 px).
	local function place()
		local size = gui.AbsoluteSize
		local small = math.min(size.X, size.Y) <= 500
		button.Size = UDim2.fromOffset(if small then 78 else 96, if small then 78 else 96)
		button.Position = if small then UDim2.new(1, -150, 1, -105) else UDim2.new(1, -244, 1, -160)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(place)
	gui.Parent = playerGui
	place()

	local held: InputObject? = nil
	local function release()
		if held then
			held = nil
			scale.Scale = 1
			onDown(false)
		end
	end
	button.InputBegan:Connect(function(input)
		local kind = input.UserInputType
		if held or (kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1) then
			return
		end
		if input.UserInputState ~= Enum.UserInputState.Begin then
			return
		end
		held = input
		scale.Scale = 0.9
		onDown(true)
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input == held then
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
			gradient.Offset = Vector2.new(0, -0.5)
			local nextTween = TweenService:Create(gradient, TweenInfo.new(math.max(0.05, seconds), Enum.EasingStyle.Linear), { Offset = Vector2.new(0, 0.5) })
			tween = nextTween
			nextTween:Play()
		end,
		setVisible = function(visible: boolean)
			if not visible then
				release()
			end
			gui.Enabled = visible
		end,
	}
end

return FireButton
