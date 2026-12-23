--!strict
-- Interface pendant une série : temps dans le corps, pouvoir, maillons, cagnotte et cœurs.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animals = require(ReplicatedStorage.Config.Animals)
local Format = require(script.Parent.Format)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local RunHud = {}

local URGENT = 3
local STEPS = 240 -- finesse de la barre, sans recalcul à chaque image

function RunHud.new(root: Frame, player: Player)
	local holder = Widgets.frame(root, UDim2.fromScale(1, 1))
	holder.Visible = false

	local card = Widgets.frame(holder, UDim2.fromOffset(290, 82), UDim2.new(0.5, -145, 0, 4), Theme.panel)
	card.BackgroundTransparency = 0.1
	local edge = Widgets.stroke(card, Theme.violet, 3)
	local cardScale = Widgets.scale(card)
	local name = Widgets.label(card, { size = UDim2.new(1, -12, 0, 22), position = UDim2.fromOffset(6, 2), maxSize = 20 })
	local power = Widgets.label(card, {
		size = UDim2.new(1, -12, 0, 26), position = UDim2.fromOffset(6, 24), maxSize = 13,
		body = true, color = Theme.muted,
	})
	local track = Widgets.frame(card, UDim2.new(1, -16, 0, 24), UDim2.fromOffset(8, 52), Theme.stroke)
	local fill = Widgets.frame(track, UDim2.fromScale(1, 1), nil, Theme.mint)
	local seconds = Widgets.label(track, { size = UDim2.fromScale(1, 1), maxSize = 22 })

	local function box(x: number, width: number, anchorX: number): Frame
		local frame = Widgets.frame(holder, UDim2.fromOffset(width, 58), UDim2.new(0.5, x, 0, 4), Theme.card)
		frame.AnchorPoint = Vector2.new(anchorX, 0)
		frame.BackgroundTransparency = 0.1
		Widgets.stroke(frame, Theme.stroke, 3)
		return frame
	end
	local chainBox = box(-151, 76, 1)
	local chain = Widgets.label(chainBox, { size = UDim2.new(1, -4, 0, 34), position = UDim2.fromOffset(2, 2), maxSize = 32, color = Theme.gold })
	Widgets.label(chainBox, { text = "maillons", size = UDim2.new(1, -4, 0, 18), position = UDim2.fromOffset(2, 36), maxSize = 14 })
	local chainScale = Widgets.scale(chain)

	local potBox = box(151, 104, 0)
	local pot = Widgets.label(potBox, { size = UDim2.new(1, -6, 0, 28), position = UDim2.fromOffset(3, 2), maxSize = 24, color = Theme.mint })
	local hearts = Widgets.label(potBox, { size = UDim2.new(1, -6, 0, 22), position = UDim2.fromOffset(3, 32), maxSize = 18 })
	local potScale = Widgets.scale(pot)
	local heartScale = Widgets.scale(hearts)

	local connection: RBXScriptConnection? = nil
	local endsAt, duration = 0, 1
	local lastStep, lastShown = -1, -1
	local urgent = false
	local maxHearts = 0
	local lastChain, lastPot, lastHearts, lastBody = 0, 0, 0, ""

	local function tick()
		local left = math.max(0, endsAt - workspace:GetServerTimeNow())
		local nowUrgent = left < URGENT
		if nowUrgent ~= urgent then
			urgent = nowUrgent
			fill.BackgroundColor3 = if urgent then Theme.red else Theme.mint
			edge.Color = if urgent then Theme.red else Theme.violet
			cardScale.Scale = 1
			lastShown = -1
		end
		if urgent then
			cardScale.Scale = 1 + 0.05 * math.abs(math.sin(left * math.pi * 2))
		end
		local step = math.ceil(math.clamp(left / duration, 0, 1) * STEPS)
		if step ~= lastStep then
			lastStep = step
			fill.Size = UDim2.fromScale(step / STEPS, 1)
			fill.Visible = step > 0
		end
		local shown = if urgent then math.ceil(left * 10) else math.ceil(left) * 10
		if shown ~= lastShown then
			lastShown = shown
			seconds.Text = if urgent then `⚠ {Format.decimal(shown / 10)} s` else `⏳ {shown // 10} s`
		end
	end

	local function stop()
		if connection then
			connection:Disconnect()
			connection = nil
		end
		cardScale.Scale = 1
	end

	local function number(attribute: string): number
		local value = player:GetAttribute(attribute)
		return if type(value) == "number" then value else 0
	end

	local function refresh()
		local inRun = player:GetAttribute("InRun") == true
		holder.Visible = inRun
		if not inRun then
			stop()
			lastChain, lastPot, lastHearts, lastBody = 0, 0, 0, ""
			return
		end
		local body = player:GetAttribute("Body")
		local species = if type(body) == "string" then Animals.ById[body] else nil
		if species then
			local variant = player:GetAttribute("Variant")
			local mark = if type(variant) == "string" then Icons.marks[variant] or "" else ""
			name.Text = `{Icons.species[species.id] or "👻"} {species.name} {mark}`
			power.Text = species.power
		else
			name.Text = "👻 Fantôme"
			power.Text = ""
		end
		local chainValue, potValue, heartValue = number("Chain"), number("Pot"), number("Hearts")
		chain.Text = `×{chainValue}`
		pot.Text = `👻 {Format.number(potValue)}`
		local total = math.max(maxHearts, heartValue)
		hearts.Text = if total == 0
			then "Aucun cœur"
			else string.rep("❤️", heartValue) .. string.rep("🖤", total - heartValue)
		if chainValue > lastChain or (type(body) == "string" and body ~= lastBody) then
			Widgets.pop(chainScale, 1.8)
		end
		if potValue > lastPot then
			Widgets.pop(potScale)
		end
		if heartValue < lastHearts then
			Widgets.pop(heartScale, 1.8)
		end
		lastChain, lastPot, lastHearts = chainValue, potValue, heartValue
		lastBody = if type(body) == "string" then body else ""

		endsAt = number("BodyEndsAt")
		duration = math.max(0.1, number("BodyTime"))
		if endsAt > 0 then
			lastStep, lastShown = -1, -1
			tick()
			if not connection then
				connection = RunService.RenderStepped:Connect(tick)
			end
		else
			stop()
		end
	end

	return {
		refresh = refresh,
		setMaxHearts = function(value: number)
			maxHearts = value
			refresh()
		end,
	}
end

return RunHud
