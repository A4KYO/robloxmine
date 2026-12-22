--!strict
-- Esquive : courte impulsion (bloquée par les murs), recharge, traînée et bouton.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Screen = require(script.Parent.Parent.Ui.Screen)
local Theme = require(script.Parent.Parent.Ui.Theme)
local Widgets = require(script.Parent.Parent.Ui.Widgets)
local Feel = require(script.Parent.Feel)

local player = Players.LocalPlayer

local SPEED = 70
local DURATION = 0.18
local RECHARGE = 1.2

local Dash = {}

local enabled = false
local ready = 0

local root = Screen.new(player:WaitForChild("PlayerGui"), "GouffreEsquive", 8)
local holder = root.Parent :: ScreenGui
holder.Enabled = false

local function dash()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local body = character and character:FindFirstChild("HumanoidRootPart")
	if not enabled or os.clock() < ready or not humanoid or not body or not body:IsA("BasePart") or humanoid.Health <= 0 then
		return
	end
	ready = os.clock() + RECHARGE
	local direction = humanoid.MoveDirection
	if direction.Magnitude < 0.1 then
		direction = body.CFrame.LookVector
	end
	direction = (direction * Vector3.new(1, 0, 1)).Unit

	local attachment = Instance.new("Attachment")
	attachment.Parent = body
	local push = Instance.new("LinearVelocity")
	push.Attachment0 = attachment
	push.RelativeTo = Enum.ActuatorRelativeTo.World
	push.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
	push.PrimaryTangentAxis = Vector3.xAxis
	push.SecondaryTangentAxis = Vector3.zAxis
	push.PlaneVelocity = Vector2.new(direction.X, direction.Z) * SPEED
	push.MaxForce = 1e6
	push.Parent = body

	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position = Vector3.new(0, 1.2, 0)
	bottom.Position = Vector3.new(0, -1.2, 0)
	top.Parent, bottom.Parent = body, body
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = top, bottom
	trail.Lifetime = 0.25
	trail.Color = ColorSequence.new(Color3.fromRGB(130, 220, 255))
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.LightEmission = 1
	trail.Parent = body
	Feel.play("dash")

	task.delay(DURATION, function()
		push:Destroy()
		attachment:Destroy()
		trail.Enabled = false
		body.AssemblyLinearVelocity *= Vector3.new(0.2, 1, 0.2)
		task.wait(0.3)
		trail:Destroy()
		top:Destroy()
		bottom:Destroy()
	end)
end

-- Au-dessus et à gauche du bouton de saut sur téléphone.
local button = Widgets.button(root, "", Theme.blue, UDim2.fromOffset(62, 62), UDim2.new(1, -166, 1, -72), dash)
button.setText("Esquive")
-- La recharge se vide de haut en bas.
local shade = Widgets.frame(button.instance, UDim2.fromScale(1, 0), nil, Color3.new(0, 0, 0))
shade.BackgroundTransparency = 0.45
shade.ZIndex = 4
local hint = Widgets.label(root, {
	text = "Maj ou " .. UserInputService:GetStringForKeyCode(Enum.KeyCode.Q),
	size = UDim2.fromOffset(62, 14),
	position = UDim2.new(1, -166, 1, -88),
	color = Theme.muted,
	maxSize = 12,
})

-- A sur un clavier AZERTY = KeyCode.Q (la touche KeyCode.A sert à se déplacer).
UserInputService.InputBegan:Connect(function(input)
	if UserInputService:GetFocusedTextBox() then
		return
	end
	local key = input.KeyCode
	if key == Enum.KeyCode.LeftShift or key == Enum.KeyCode.Q or key == Enum.KeyCode.ButtonB or key == Enum.KeyCode.ButtonL1 then
		dash()
	end
end)

function Dash.setEnabled(value: boolean)
	enabled = value
	holder.Enabled = value
	hint.Visible = UserInputService.KeyboardEnabled
end

local charging = false

function Dash.step()
	local left = ready - os.clock()
	if left > 0 then
		charging = true
		shade.Size = UDim2.fromScale(1, left / RECHARGE)
	elseif charging then
		charging = false
		shade.Size = UDim2.fromScale(1, 0)
		local scale = button.instance:FindFirstChildOfClass("UIScale")
		if scale then
			scale.Scale = 1.15
			TweenService:Create(scale, TweenInfo.new(0.2), { Scale = 1 }):Play()
		end
	end
end

return Dash
