--!strict
-- Les trois cartes d'amélioration : retournement à l'arrivée, brillance par niveau, explosion au choix.

local UserInputService = game:GetService("UserInputService")

local Motion = require(script.Parent.Motion)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local AbyssCards = {}

local HEIGHT = 170
local SHINE = { Theme.stroke, Color3.fromRGB(100, 200, 255), Theme.gold } -- niveau 1, 2, 3 et plus

type Card = {
	button: Widgets.Button,
	name: TextLabel,
	info: TextLabel,
	level: TextLabel,
	back: Frame,
	sweep: Frame,
	glint: UIGradient,
	stroke: UIStroke,
	rank: number,
}

export type AbyssCards = {
	frame: Frame,
	set: (index: number, name: string, info: string, level: number, max: number) -> (),
	hide: (index: number) -> (),
	button: (index: number) -> TextButton,
	arrive: () -> (),
	burst: (chosen: number) -> (),
	step: () -> (),
}

local function text(parent: Instance, y: number, height: number, color: Color3, maxSize: number): TextLabel
	local label = Widgets.label(parent, {
		size = UDim2.new(1, -12, 0, height),
		position = UDim2.fromOffset(6, y),
		color = color,
		maxSize = maxSize,
	})
	label.ZIndex = 3
	return label
end

local function slot(index: number): UDim2
	return UDim2.new((index - 0.5) / 3, 0, 0, HEIGHT / 2)
end

local FULL = UDim2.new(1 / 3, -8, 0, HEIGHT)
local EDGE = UDim2.new(0, 2, 0, HEIGHT)

function AbyssCards.new(box: Frame, y: number, choose: (index: number) -> ()): AbyssCards
	local frame = Widgets.frame(box, UDim2.new(1, 0, 0, HEIGHT), UDim2.fromOffset(0, y))
	local list: { Card } = {}
	for index = 1, 3 do
		local button = Widgets.button(frame, "", Theme.card, FULL, slot(index), function()
			choose(index)
		end)
		local instance = button.instance
		instance.AnchorPoint = Vector2.new(0.5, 0.5)
		Motion.hover(instance)
		local key = text(instance, 6, 18, Theme.muted, 15)
		key.Text = if UserInputService.KeyboardEnabled then `[{index}]` else ""

		local sweep = Widgets.frame(instance, UDim2.fromScale(1, 1), nil, Color3.new(1, 1, 1))
		sweep.ZIndex = 2
		local glint = Instance.new("UIGradient")
		glint.Rotation = 25
		glint.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.6),
			NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		glint.Parent = sweep

		local back = Widgets.frame(instance, UDim2.fromScale(1, 1), nil, Theme.purple)
		back.ZIndex = 5
		back.Visible = false
		text(back, 45, 80, Theme.gold, 60).Text = "?"

		table.insert(list, {
			button = button,
			name = text(instance, 28, 46, Theme.gold, 22),
			info = text(instance, 76, 56, Theme.text, 17),
			level = text(instance, 136, 22, Theme.muted, 16),
			back = back,
			sweep = sweep,
			glint = glint,
			stroke = instance:FindFirstChildOfClass("UIStroke") :: UIStroke,
			rank = 1,
		})
	end

	local ticket = 0

	-- Copie non cliquable d'une carte, pour l'explosion : les vraies restent utilisables.
	local function ghost(index: number, chosen: boolean)
		local card = list[index]
		local copy = Widgets.frame(box, FULL, slot(index) + UDim2.fromOffset(0, y), if chosen then Theme.gold else Theme.card)
		copy.AnchorPoint = Vector2.new(0.5, 0.5)
		copy.ZIndex = 10
		local name = text(copy, 50, 60, Theme.text, 24)
		name.Text = card.name.Text
		local goal: { [string]: any } = { BackgroundTransparency = 1 }
		if chosen then
			Motion.tween(Motion.scale(copy), 0.35, { Scale = 1.35 }, Enum.EasingStyle.Back)
		else
			goal.Position = copy.Position + UDim2.fromOffset(0, 220)
			goal.Rotation = if index < 2 then -25 else 25
		end
		Motion.tween(copy, 0.4, goal, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		Motion.tween(name, 0.4, { TextTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		local outline = name:FindFirstChildOfClass("UIStroke")
		if outline then
			Motion.tween(outline, 0.4, { Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		end
		task.delay(0.4, copy.Destroy, copy)
	end

	return {
		frame = frame,
		set = function(index: number, name: string, info: string, level: number, max: number)
			local card = list[index]
			card.button.instance.Visible = true
			card.name.Text = name
			card.info.Text = info
			card.level.Text = `Niveau {level} / {max}`
			card.rank = math.min(level, 3)
			card.level.TextColor3 = if level >= 2 then SHINE[card.rank] else Theme.muted
			card.stroke.Color = SHINE[card.rank]
		end,
		hide = function(index: number)
			list[index].button.instance.Visible = false
		end,
		button = function(index: number): TextButton
			return list[index].button.instance
		end,
		-- Dos de carte, demi-tour, face : 0,25 s au plus pour la dernière.
		arrive = function()
			ticket += 1
			local mine = ticket
			for index, card in list do
				local instance = card.button.instance
				card.back.Visible = false
				instance.Size = FULL
				if Motion.reduced() then
					continue
				end
				instance.Size = EDGE
				task.delay((index - 1) * 0.04, function()
					if mine ~= ticket then
						return
					end
					card.back.Visible = true
					instance.Size = FULL
					Motion.tween(instance, 0.07, { Size = EDGE }, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
					task.delay(0.07, function()
						if mine == ticket then
							card.back.Visible = false
							Motion.tween(instance, 0.1, { Size = FULL }, Enum.EasingStyle.Back)
						end
					end)
				end)
			end
		end,
		burst = function(chosen: number)
			if Motion.reduced() then
				return
			end
			for index, card in list do
				if card.button.instance.Visible then
					ghost(index, index == chosen)
				end
			end
		end,
		-- Reflet qui passe : plus souvent sur les niveaux élevés.
		step = function()
			local now = os.clock()
			for index, card in list do
				local shining = card.rank >= 2 and not Motion.reduced()
				card.sweep.Visible = shining
				if shining then
					local period = if card.rank >= 3 then 1.4 else 2.6
					card.glint.Offset = Vector2.new((now + index * 0.2) % period * 2.4 - 1, 0)
					card.stroke.Thickness = 3 + (card.rank - 1) * (0.7 + 0.5 * math.sin(now * 5))
				else
					card.stroke.Thickness = 3
				end
			end
		end,
	}
end

return AbyssCards
