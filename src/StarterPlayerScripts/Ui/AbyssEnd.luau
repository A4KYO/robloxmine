--!strict
-- Fin d'expédition : victoire ou chute, pièces, record et reliques.

local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Format = require(script.Parent.Format)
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
	local window = Widgets.frame(root, UDim2.fromOffset(340, 236), UDim2.fromScale(0.5, 0.5), Theme.panel)
	window.AnchorPoint = Vector2.new(0.5, 0.5)
	window.Active = true
	window.Visible = false
	local stroke = Widgets.stroke(window, Theme.gold, 4)
	local scale = Instance.new("UIScale")
	scale.Parent = window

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
	local relics = line(118, 58, Theme.text, 17)

	local shown = 0
	local button: Widgets.Button
	local function hide()
		window.Visible = false
		if GuiService.SelectedObject == button.instance then
			GuiService.SelectedObject = nil
		end
	end
	button = Widgets.button(window, "Continuer", Theme.green, UDim2.fromOffset(180, 48), UDim2.new(0.5, -90, 1, -56), hide)

	return {
		hide = hide,
		show = function(data: any)
			shown += 1
			local mine = shown
			local win = data.result == "win"
			title.Text = if win then "Victoire !" else "Tu es tombé…"
			title.TextColor3 = if win then Theme.gold else Color3.fromRGB(255, 130, 120)
			stroke.Color = if win then Theme.gold else Theme.red
			coins.Text = `+{Format.compact(data.coins or 0)} pièces`
			record.Text = `Étage atteint : {data.floor or 1} · Record : {data.record or 0}`
			local names: { string } = {}
			for _, id in data.relics or {} do
				table.insert(names, AbyssEnd.relicName(id))
			end
			relics.Text = if #names == 0
				then (if win then "Les boss gardent des reliques." else "Remonte à temps pour garder plus de butin.")
				else (if win then "Reliques rapportées : " else "Reliques perdues : ") .. table.concat(names, ", ")
			window.Visible = true
			scale.Scale = 0.7
			TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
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
