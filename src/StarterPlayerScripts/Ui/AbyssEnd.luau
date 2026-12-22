--!strict
-- Fin d'expédition : victoire ou chute, pièces qui défilent, record et reliques qui tournent.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Format = require(script.Parent.Format)
local Motion = require(script.Parent.Motion)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local AbyssEnd = {}

local DURATION = 12

export type AbyssEnd = { show: (data: any) -> (), hide: () -> () }

function AbyssEnd.relicName(id: string): string
	for _, relic in Abyss.Relics do
		if relic.id == id then
			return relic.name
		end
	end
	return id
end

function AbyssEnd.new(root: Frame): AbyssEnd
	local window = Widgets.frame(root, UDim2.fromOffset(340, 256), UDim2.fromScale(0.5, 0.5), Theme.panel)
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Active = true
	window.Visible = false
	local stroke = Widgets.stroke(window, Theme.gold, 4)

	local function line(y: number, height: number, color: Color3, maxSize: number): TextLabel
		return Widgets.label(window, {
			size = UDim2.new(1, -16, 0, height),
			position = UDim2.fromOffset(8, y),
			color = color,
			maxSize = maxSize,
		})
	end
	local title = line(6, 40, Theme.text, 34)
	local coins = line(50, 38, Theme.gold, 32)
	local record = line(92, 22, Theme.muted, 17)
	local relics = line(148, 46, Theme.text, 17)

	local gems = Widgets.frame(window, UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 117))
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.HorizontalAlignment = Enum.HorizontalAlignment.Center
	row.Padding = UDim.new(0, 14)
	row.Parent = gems

	local spins: { Tween } = {}
	local function clearGems()
		for _, spin in spins do
			spin:Cancel()
		end
		table.clear(spins)
		for _, child in gems:GetChildren() do
			if child:IsA("Frame") then
				child:Destroy()
			end
		end
	end

	-- Relique : un losange qui tourne (grisé si elle est perdue).
	local function gem(win: boolean)
		local holder = Widgets.frame(gems, UDim2.fromOffset(28, 28))
		local stone = Widgets.frame(holder, UDim2.fromOffset(20, 20), UDim2.fromScale(0.5, 0.5), if win then Theme.gold else Theme.disabled)
		stone.AnchorPoint = Vector2.new(0.5, 0.5)
		stone.Rotation = 45
		Widgets.stroke(stone, Theme.stroke, 2)
		Widgets.gradient(stone)
		if not Motion.reduced() then
			local info = TweenInfo.new(1.6, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1)
			local spin = TweenService:Create(stone, info, { Rotation = 405 })
			spin:Play()
			table.insert(spins, spin)
		end
		Motion.pop(holder, 2.5, 0.5)
	end

	-- Pluie de confettis pour la victoire ; elle n'attrape aucun clic.
	local function confetti()
		if Motion.reduced() then
			return
		end
		for index = 1, 24 do
			local x = math.random()
			local color = Color3.fromHSV(index / 24, 0.75, 1)
			local bit = Widgets.frame(root, UDim2.fromOffset(8, 14), UDim2.new(x, 0, 0, -20), color)
			bit:SetAttribute("Traversant", true)
			local time = 1 + math.random()
			Motion.tween(bit, time, {
				Position = UDim2.new(x + math.random() * 0.2 - 0.1, 0, 1, 20),
				Rotation = math.random(-360, 360),
			}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			task.delay(time, bit.Destroy, bit)
		end
	end

	local shown = 0
	local button: Widgets.Button
	local function hide()
		window.Visible = false
		clearGems()
		if GuiService.SelectedObject == button.instance then
			GuiService.SelectedObject = nil
		end
	end
	button = Widgets.button(window, "Continuer", Theme.green, UDim2.fromOffset(180, 48), UDim2.new(0.5, -90, 1, -56), hide)
	Motion.hover(button.instance)

	return {
		hide = hide,
		show = function(data: any)
			shown += 1
			local mine = shown
			local win = data.result == "win"
			title.Text = if win then "Victoire !" else "Tu es tombé…"
			title.TextColor3 = if win then Theme.gold else Color3.fromRGB(255, 130, 120)
			stroke.Color = if win then Theme.gold else Theme.red
			record.Text = `Étage atteint : {data.floor or 1} · Record : {data.record or 0}`
			local names: { string } = {}
			clearGems()
			for _, id in data.relics or {} do
				table.insert(names, AbyssEnd.relicName(id))
				gem(win)
			end
			relics.Text = if #names == 0
				then (if win then "Les boss gardent des reliques." else "Remonte à temps pour garder plus de butin.")
				else (if win then "Reliques rapportées : " else "Reliques perdues : ") .. table.concat(names, ", ")
			window.Visible = true
			Motion.pop(window, 0.6)
			Motion.count(coins, 0, data.coins or 0, 1.4, function(value: number)
				return `+{Format.compact(value)} pièces`
			end)
			if win then
				confetti()
			end
			if string.find(UserInputService:GetLastInputType().Name, "Gamepad") then
				GuiService.SelectedObject = button.instance
			end
			task.delay(DURATION, function()
				if mine == shown then
					hide()
				end
			end)
		end,
	}
end

return AbyssEnd
