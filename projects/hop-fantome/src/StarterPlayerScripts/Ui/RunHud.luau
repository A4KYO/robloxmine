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

	-- Une seule ligne fine : maillons, corps et temps, cagnotte et cœurs.
	local card = Widgets.frame(holder, UDim2.fromOffset(190, 34), UDim2.new(0.5, -95, 0, 4), Theme.stroke)
	card.BackgroundTransparency = 0.25
	local edge = Widgets.stroke(card, Theme.violet, 2)
	local cardScale = Widgets.scale(card)
	local fill = Widgets.frame(card, UDim2.fromScale(1, 1), nil, Theme.mintDark)
	fill.BackgroundTransparency = 0.15
	local name = Widgets.label(card, { size = UDim2.new(1, -62, 1, -6), position = UDim2.fromOffset(8, 3), maxSize = 18, alignX = Enum.TextXAlignment.Left })
	local seconds = Widgets.label(card, { size = UDim2.new(0, 52, 1, -4), position = UDim2.new(1, -56, 0, 2), maxSize = 20, alignX = Enum.TextXAlignment.Right })
	-- Pouvoir du corps, affiché quelques secondes à chaque changement.
	local power = Widgets.label(holder, {
		size = UDim2.fromOffset(360, 22), position = UDim2.new(0.5, -180, 1, -138), maxSize = 17, color = Theme.gold,
	})
	power.Visible = false
	local powerToken = 0

	local function box(x: number, width: number, anchorX: number): Frame
		local frame = Widgets.frame(holder, UDim2.fromOffset(width, 34), UDim2.new(0.5, x, 0, 4), Theme.card)
		frame.AnchorPoint = Vector2.new(anchorX, 0)
		frame.BackgroundTransparency = 0.25
		return frame
	end
	local chainBox = box(-101, 50, 1)
	local chain = Widgets.label(chainBox, { size = UDim2.new(1, -4, 1, -4), position = UDim2.fromOffset(2, 2), maxSize = 26, color = Theme.gold })
	local chainScale = Widgets.scale(chain)

	local potBox = box(101, 92, 0)
	local pot = Widgets.label(potBox, { size = UDim2.new(1, -6, 0, 18), position = UDim2.fromOffset(3, 1), maxSize = 17, color = Theme.mint })
	local hearts = Widgets.label(potBox, { size = UDim2.new(1, -6, 0, 14), position = UDim2.fromOffset(3, 19), maxSize = 12 })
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
			fill.BackgroundColor3 = if urgent then Theme.red else Theme.mintDark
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
			seconds.Text = if urgent then `{Format.decimal(shown / 10)} s` else `{shown // 10} s`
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
			if body ~= lastBody then
				power.Text = species.power
				power.Visible = true
				powerToken += 1
				local mine = powerToken
				task.delay(3, function()
					if mine == powerToken then
						power.Visible = false
					end
				end)
			end
		else
			name.Text = "👻 Fantôme"
			power.Visible = false
		end
		local chainValue, potValue, heartValue = number("Chain"), number("Pot"), number("Hearts")
		chain.Text = `×{chainValue}`
		pot.Text = `👻 {Format.number(potValue)}`
		local total = math.max(maxHearts, heartValue)
		hearts.Text = if total == 0
			then ""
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
