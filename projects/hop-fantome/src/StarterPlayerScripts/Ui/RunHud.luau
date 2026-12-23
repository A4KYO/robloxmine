--!strict
-- Interface pendant une série : temps dans le corps, pouvoir, maillons, cagnotte et cœurs.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animals = require(ReplicatedStorage.Config.Animals)
local Format = require(script.Parent.Format)
local Icon3D = require(script.Parent.Icon3D)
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
	card.BackgroundTransparency = 0.2
	local edge = Widgets.stroke(card, Theme.stroke, 3)
	Widgets.gloss(card)
	local cardScale = Widgets.scale(card)
	local fill = Widgets.frame(card, UDim2.fromScale(1, 1), nil, Theme.mintDark)
	fill.BackgroundTransparency = 0.15
	Widgets.gloss(fill)
	local head = Icon3D.new(card, "fantome", { size = UDim2.fromOffset(34, 34), emoji = "👻" })
	local badge = Icon3D.new(card, "icone_etoile", { size = UDim2.fromOffset(15, 15), position = UDim2.fromOffset(23, 20), emoji = "★" })
	badge.setVisible(false)
	local name = Widgets.label(card, { size = UDim2.new(1, -96, 1, -6), position = UDim2.fromOffset(40, 3), maxSize = 18, alignX = Enum.TextXAlignment.Left })
	local seconds = Widgets.label(card, { size = UDim2.new(0, 52, 1, -4), position = UDim2.new(1, -56, 0, 2), maxSize = 20, alignX = Enum.TextXAlignment.Right })
	-- Pouvoir du corps, affiché quelques secondes à chaque changement.
	local power = Widgets.label(holder, {
		size = UDim2.fromOffset(300, 32), position = UDim2.new(0.5, -150, 0, 108), maxSize = 16, -- deux lignes au besoin
	})
	Widgets.tint(power, Theme.gold)
	power.Visible = false
	local powerToken = 0

	local function box(x: number, width: number, anchorX: number): Frame
		local frame = Widgets.frame(holder, UDim2.fromOffset(width, 34), UDim2.new(0.5, x, 0, 4), Theme.card)
		frame.AnchorPoint = Vector2.new(anchorX, 0)
		frame.BackgroundTransparency = 0.15
		Widgets.stroke(frame, Theme.stroke, 3)
		Widgets.gloss(frame)
		return frame
	end
	local chainBox = box(-101, 50, 1)
	local chain = Widgets.label(chainBox, { size = UDim2.new(1, -4, 1, -4), position = UDim2.fromOffset(2, 2), maxSize = 26 })
	Widgets.tint(chain, Theme.gold)
	local chainScale = Widgets.scale(chain)

	local potBox = box(101, 92, 0)
	Icon3D.new(potBox, "fantome", { size = UDim2.fromOffset(18, 18), position = UDim2.fromOffset(3, 1), emoji = "👻" })
	local pot = Widgets.label(potBox, { size = UDim2.new(1, -25, 0, 18), position = UDim2.fromOffset(22, 1), maxSize = 17 })
	Widgets.tint(pot, Theme.cyan)
	local hearts = Widgets.frame(potBox, UDim2.new(1, -6, 0, 14), UDim2.fromOffset(3, 19))
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.Padding = UDim.new(0, 2)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = hearts
	local heartIcons: { Icon3D.Icon } = {}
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
			edge.Color = if urgent then Theme.red else Theme.stroke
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
			local kind = if type(variant) == "string" then variant else "normal"
			local model = Icons.markModels[kind]
			head.set(species.id, Icons.species[species.id] or "👻")
			head.setTint(kind)
			badge.setVisible(model ~= nil)
			if model then
				badge.set(model, Icons.marks[kind])
			end
			name.Text = species.name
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
			head.set("fantome", "👻")
			head.setTint(nil)
			badge.setVisible(false)
			name.Text = "Fantôme"
			power.Visible = false
		end
		local chainValue, potValue, heartValue = number("Chain"), number("Pot"), number("Hearts")
		chain.Text = `×{chainValue}`
		pot.Text = Format.number(potValue)
		local total = math.max(maxHearts, heartValue)
		for index = 1, math.max(total, #heartIcons) do
			local heart = heartIcons[index]
			if not heart then
				heart = Icon3D.new(hearts, "icone_coeur", { size = UDim2.fromOffset(14, 14), emoji = "❤️", unknown = "🖤" })
				heart.instance.LayoutOrder = index
				heartIcons[index] = heart
			end
			heart.setVisible(index <= total)
			heart.setSilhouette(index > heartValue)
		end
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
