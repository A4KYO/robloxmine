--!strict
-- Petits mouvements d'interface communs. Tout respecte « animations réduites ».

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Motion = {}

function Motion.reduced(): boolean
	return GuiService.ReducedMotionEnabled
end

function Motion.tween(target: Instance, time: number, goal: { [string]: any }, style: Enum.EasingStyle?, direction: Enum.EasingDirection?): Tween
	local info = TweenInfo.new(time, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
	local tween = TweenService:Create(target, info, goal)
	tween:Play()
	return tween
end

function Motion.scale(target: GuiObject): UIScale
	local found = target:FindFirstChildOfClass("UIScale")
	if found then
		return found
	end
	local created = Instance.new("UIScale")
	created.Parent = target
	return created
end

-- Apparition élastique (ou « claque » si `from` > 1).
function Motion.pop(target: GuiObject, from: number?, time: number?)
	local scale = Motion.scale(target)
	if Motion.reduced() then
		scale.Scale = 1
		return
	end
	scale.Scale = from or 0.6
	Motion.tween(scale, time or 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
end

function Motion.pulse(target: GuiObject, strength: number?)
	Motion.pop(target, 1 + (strength or 0.2), 0.25)
end

local counters: { [TextLabel]: RBXScriptConnection } = setmetatable({}, { __mode = "k" }) :: any

-- Compteur qui défile de `from` à `to`.
function Motion.count(label: TextLabel, from: number, to: number, time: number, format: (number) -> string)
	local running = counters[label]
	if running then
		running:Disconnect()
		counters[label] = nil
	end
	if Motion.reduced() or from == to then
		label.Text = format(to)
		return
	end
	label.Text = format(from)
	local elapsed = 0
	local link: RBXScriptConnection
	link = RunService.RenderStepped:Connect(function(dt: number)
		elapsed += dt
		local t = math.min(1, elapsed / time)
		label.Text = format(math.floor(from + (to - from) * (1 - (1 - t) ^ 3) + 0.5))
		if t >= 1 then
			link:Disconnect()
			counters[label] = nil
		end
	end)
	counters[label] = link
end

-- Grossit au survol ou à la sélection manette, s'écrase à l'appui.
function Motion.hover(button: GuiButton)
	local scale = Motion.scale(button)
	local function to(value: number)
		if not Motion.reduced() then
			Motion.tween(scale, 0.12, { Scale = value })
		end
	end
	button.MouseEnter:Connect(function()
		to(1.05)
	end)
	button.MouseLeave:Connect(function()
		to(1)
	end)
	button.SelectionGained:Connect(function()
		to(1.07)
	end)
	button.SelectionLost:Connect(function()
		to(1)
	end)
	button.MouseButton1Down:Connect(function()
		to(0.94)
	end)
	button.MouseButton1Up:Connect(function()
		to(1)
	end)
end

export type Bar = { set: (ratio: number) -> (), fill: (ratio: number, time: number) -> (), color: (Color3) -> () }

-- Barre avec traînée blanche : la traînée rattrape le remplissage après un dégât.
function Motion.bar(parent: GuiObject, color: Color3): Bar
	local function layer(shade: Color3, z: number): Frame
		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(1, 1)
		frame.BorderSizePixel = 0
		frame.BackgroundColor3 = shade
		frame.ZIndex = z
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 10)
		corner.Parent = frame
		frame.Parent = parent
		return frame
	end
	local ghost = layer(Color3.new(1, 1, 1), 1)
	local main = layer(color, 2)
	local shine = Instance.new("UIGradient")
	shine.Rotation = 90
	shine.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170))
	shine.Parent = main
	local current = 1
	local ticket = 0
	local function resize(frame: Frame, ratio: number)
		frame.Visible = ratio > 0
		frame.Size = UDim2.fromScale(ratio, 1)
	end
	return {
		set = function(ratio: number)
			if ratio == current then
				return
			end
			local hurt = ratio < current
			current = ratio
			ticket += 1
			local mine = ticket
			resize(main, ratio)
			if not hurt or Motion.reduced() then
				resize(ghost, ratio)
				return
			end
			task.delay(0.3, function()
				if mine == ticket then
					ghost.Visible = true
					Motion.tween(ghost, 0.35, { Size = UDim2.fromScale(ratio, 1) })
				end
			end)
		end,
		fill = function(ratio: number, time: number)
			current = ratio
			ticket += 1
			resize(ghost, 0)
			main.Visible = true
			main.Size = UDim2.fromScale(if Motion.reduced() then ratio else 0, 1)
			Motion.tween(main, time, { Size = UDim2.fromScale(ratio, 1) })
		end,
		color = function(shade: Color3)
			main.BackgroundColor3 = shade
		end,
	}
end

return Motion
