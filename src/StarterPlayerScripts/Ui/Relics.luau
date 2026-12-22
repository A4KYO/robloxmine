--!strict
-- Panneau des reliques (possédées et à trouver) et record d'étage.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Types = require(ReplicatedStorage.Shared.Types)
local Panel = require(script.Parent.Panel)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Relics = {}

export type Relics = { open: () -> (), update: (state: Types.PlayerState) -> () }

function Relics.new(root: Frame): Relics
	local rows = math.ceil(#Abyss.Relics / 2)
	local panel = Panel.new(root, "Reliques", 30 + rows * 58)
	local record = Widgets.label(panel.body, { size = UDim2.new(1, -8, 0, 24), color = Theme.gold, maxSize = 18 })

	type Row = { id: string, frame: Frame, name: TextLabel }
	local list: { Row } = {}
	for index, relic in Abyss.Relics do
		local column = (index - 1) % 2
		local frame = Widgets.frame(
			panel.body,
			UDim2.new(0.5, -8, 0, 52),
			UDim2.new(column * 0.5, 3, 0, 28 + math.floor((index - 1) / 2) * 58),
			Theme.card
		)
		Widgets.stroke(frame, Theme.stroke, 2)
		local function line(y: number, height: number, color: Color3, maxSize: number): TextLabel
			return Widgets.label(frame, {
				size = UDim2.new(1, -8, 0, height),
				position = UDim2.fromOffset(4, y),
				color = color,
				maxSize = maxSize,
			})
		end
		local name = line(2, 20, Theme.text, 16)
		line(23, 27, Theme.muted, 13).Text = relic.text
		table.insert(list, { id = relic.id, frame = frame, name = name })
	end

	return {
		open = function()
			panel.open()
		end,
		update = function(state: Types.PlayerState)
			local owned = state.relics or {}
			record.Text = `Record : étage {state.depthRecord or 0} · Reliques {#owned}/{#Abyss.Relics}`
			for index, row in list do
				local has = table.find(owned, row.id) ~= nil
				local name = Abyss.Relics[index].name
				row.name.Text = if has then `✓ {name}` else `? {name}`
				row.name.TextColor3 = if has then Theme.gold else Theme.muted
				row.frame.BackgroundColor3 = if has then Theme.purple else Theme.card
			end
		end,
	}
end

return Relics
