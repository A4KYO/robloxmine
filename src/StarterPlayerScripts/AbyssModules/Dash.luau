--!strict
-- Esquive : impulsion (bloquée par les murs), roulade, images rémanentes, poussière et jauge ronde.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local Motion = require(script.Parent.Parent.Ui.Motion)
local Screen = require(script.Parent.Parent.Ui.Screen)
local Theme = require(script.Parent.Parent.Ui.Theme)
local Widgets = require(script.Parent.Parent.Ui.Widgets)
local DashFx = require(script.Parent.DashFx)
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
	if not enabled or os.clock() < ready or not character or not humanoid or not body or not body:IsA("BasePart") or humanoid.Health <= 0 then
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

	Feel.play("dash")
	Feel.punch(-1)
	DashFx.play(character, body, direction)

	task.delay(DURATION, function()
		push:Destroy()
		attachment:Destroy()
		body.AssemblyLinearVelocity *= Vector3.new(0.2, 1, 0.2)
	end)
end

-- Au-dessus et à gauche du bouton de saut sur téléphone.
local button = Widgets.button(root, "", Theme.blue, UDim2.fromOffset(66, 66), UDim2.new(1, -170, 1, -76), dash)
button.setText("Esquive")
local corner = button.instance:FindFirstChildOfClass("UICorner")
if corner then
	corner.CornerRadius = UDim.new(1, 0)
end
Motion.hover(button.instance)

-- Jauge : deux moitiés découpées, chacune avec un anneau masqué par un dégradé qui tourne.
local function half(left: boolean): UIGradient
	local clip = Widgets.frame(button.instance, UDim2.fromScale(0.5, 1), UDim2.fromScale(if left then 0 else 0.5, 0))
	clip.ClipsDescendants = true
	clip.ZIndex = 4
	local ring = Widgets.frame(clip, UDim2.new(2, -10, 1, -10), UDim2.new(if left then 0 else -1, 5, 0, 5))
	local round = Instance.new("UICorner")
	round.CornerRadius = UDim.new(1, 0)
	round.Parent = ring
	local stroke = Widgets.stroke(ring, Color3.new(1, 1, 1), 5)
	local gradient = Instance.new("UIGradient")
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.499, 0),
		NumberSequenceKeypoint.new(0.5, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Parent = stroke
	return gradient
end
local rightHalf, leftHalf = half(false), half(true)

local function gauge(progress: number)
	rightHalf.Rotation = 360 * math.min(progress, 0.5)
	leftHalf.Rotation = 360 * math.max(progress - 0.5, 0) - 180
end
gauge(1)

local hint = Widgets.label(root, {
	text = "Maj ou " .. UserInputService:GetStringForKeyCode(Enum.KeyCode.Q),
	size = UDim2.fromOffset(66, 14),
	position = UDim2.new(1, -170, 1, -92),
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
	if not value then
		DashFx.clear()
	end
end

local charging = false

function Dash.step()
	local left = ready - os.clock()
	if left > 0 then
		charging = true
		gauge(1 - left / RECHARGE)
		button.instance.BackgroundColor3 = Theme.disabled
	elseif charging then
		charging = false
		gauge(1)
		button.instance.BackgroundColor3 = Theme.blue
		Motion.pulse(button.instance, 0.25)
	end
end

return Dash
