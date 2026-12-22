--!strict
-- Récompense quotidienne : bande de 7 jours et bouton de récupération.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Config.Economy)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Panel = require(script.Parent.Panel)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Daily = {}

export type Daily = {
	open: () -> (),
	update: (state: Types.PlayerState, busy: boolean) -> (),
}

type Cell = { frame: Frame, stroke: UIStroke, status: TextLabel }

function Daily.new(root: Frame, run: (Types.ActionName) -> ()): Daily
	local panel = Panel.new(root, "Récompense du jour", 210)
	local days = #Economy.Daily
	local cells: { Cell } = {}

	for day, amount in Economy.Daily do
		local frame = Widgets.frame(
			panel.body,
			UDim2.new(1 / days, -4, 0, 96),
			UDim2.new((day - 1) / days, 2, 0, 4),
			Theme.card
		)
		local function line(text: string, y: number, height: number, color: Color3): TextLabel
			return Widgets.label(frame, {
				text = text,
				size = UDim2.new(1, -4, 0, height),
				position = UDim2.fromOffset(2, y),
				color = color,
				maxSize = 15,
			})
		end
		line(`Jour {day}`, 6, 20, Theme.text)
		line(Format.compact(amount), 34, 24, Theme.gold)
		local status = line("", 68, 20, Theme.muted)
		table.insert(cells, { frame = frame, stroke = Widgets.stroke(frame), status = status })
	end

	Widgets.label(panel.body, {
		text = "Une récompense par jour (heure UTC). Un jour manqué relance la série au jour 1.",
		size = UDim2.new(1, -8, 0, 36),
		position = UDim2.fromOffset(4, 108),
		color = Theme.muted,
		maxSize = 14,
		body = true,
	})

	local claim = Widgets.button(panel.body, "", Theme.green, UDim2.new(1, -4, 0, 52), UDim2.fromOffset(2, 152), function()
		run("ClaimDaily")
	end)

	return {
		open = function()
			panel.open(claim.instance)
		end,
		update = function(state: Types.PlayerState, busy: boolean)
			local today = math.clamp(state.dailyStreak, 1, days)
			for day, cell in cells do
				local isNext = day == today
				cell.status.Text = if day < today
					then "✓ Reçu"
					elseif isNext then (if state.dailyAvailable then "★ Prêt" else "Bientôt")
					else "À venir"
				cell.stroke.Color = if isNext then Theme.gold else Theme.stroke
				cell.stroke.Thickness = if isNext then 4 else 2
				cell.frame.BackgroundColor3 = if day < today then Theme.green else Theme.card
				cell.status.TextColor3 = if day < today then Theme.text else Theme.muted
			end
			if busy then
				claim.setText("Patiente…")
			elseif state.dailyAvailable then
				claim.setText(`Récupérer {Format.compact(Economy.Daily[today])} pièces`)
			else
				claim.setText("Déjà récupérée : reviens demain")
			end
			claim.setEnabled(state.dailyAvailable and not busy)
		end,
	}
end

return Daily
