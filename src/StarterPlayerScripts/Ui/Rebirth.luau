--!strict
-- Renaissance : pertes, gains, coût et confirmation explicite.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")

local Economy = require(ReplicatedStorage.Config.Economy)
local Images = require(ReplicatedStorage.Config.Images)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Panel = require(script.Parent.Panel)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Rebirth = {}

local CONFIRM_DELAY = 0.8

export type Rebirth = {
	open: () -> (),
	update: (state: Types.PlayerState, busy: boolean) -> (),
}

function Rebirth.new(root: Frame, run: (Types.ActionName) -> ()): Rebirth
	local panel = Panel.new(root, "Renaissance", 192)

	local function column(title: string, position: UDim2, color: Color3): TextLabel
		local frame = Widgets.frame(panel.body, UDim2.new(0.5, -8, 0, 104), position, Theme.card)
		Widgets.stroke(frame, color, 2)
		Widgets.label(frame, { text = title, size = UDim2.new(1, -12, 0, 21), position = UDim2.fromOffset(6, 3) })
		return Widgets.label(frame, {
			size = UDim2.new(1, -16, 1, -28),
			position = UDim2.fromOffset(8, 25),
			maxSize = 15,
			body = true,
		})
	end
	local lost = column("✕ Tu perds", UDim2.fromOffset(3, 2), Theme.red)
	local gained = column("✓ Tu gagnes", UDim2.new(0.5, 4, 0, 2), Theme.green)
	lost.Text = "Toutes tes pièces\nTa pioche (retour au bois)\nTon sac (retour en toile)\nLes bâtiments de ton île"

	local crystal = Widgets.icon(panel.body, Images.renaissance, UDim2.fromOffset(32, 32), UDim2.fromOffset(4, 108))
	local costX = if crystal then 40 else 4
	local costLabel = Widgets.label(panel.body, {
		size = UDim2.new(1, -costX - 4, 0, 30),
		position = UDim2.fromOffset(costX, 109),
		color = Theme.gold,
		maxSize = 16,
	})

	local confirming = false
	local armedAt = 0
	local latest: Types.PlayerState? = nil
	local latestBusy = false
	local refresh: () -> ()

	local start: Widgets.Button
	local cancel: Widgets.Button
	local confirm: Widgets.Button

	local function reset()
		confirming = false
		refresh()
	end

	start = Widgets.button(panel.body, "", Theme.purple, UDim2.new(1, -8, 0, 48), UDim2.fromOffset(4, 142), function()
		confirming = true
		armedAt = os.clock() + CONFIRM_DELAY
		refresh()
		if GuiService.SelectedObject then
			GuiService.SelectedObject = cancel.instance
		end
		task.delay(CONFIRM_DELAY + 0.05, function()
			refresh()
		end)
	end)
	cancel = Widgets.button(panel.body, "Annuler", Theme.blue, UDim2.new(0.55, -8, 0, 48), UDim2.fromOffset(4, 142), function()
		reset()
		if GuiService.SelectedObject then
			GuiService.SelectedObject = start.instance
		end
	end)
	confirm = Widgets.button(panel.body, "", Theme.red, UDim2.new(0.45, -4, 0, 48), UDim2.new(0.55, 0, 0, 142), function()
		reset()
		if GuiService.SelectedObject then
			GuiService.SelectedObject = start.instance
		end
		run("Rebirth")
	end)

	refresh = function()
		local state = latest
		if not state then
			return
		end
		local missing = state.rebirthCost - state.coins
		if missing > 0 then
			confirming = false
		end
		local nextMultiplier = Economy.multiplier(state.rebirths + 1, state.friends)
		gained.Text = `Multiplicateur {Format.multiplier(state.multiplier)} puis {Format.multiplier(nextMultiplier)}\nRenaissance n° {state.rebirths + 1}\nTu gardes ta série de récompenses`
		costLabel.Text = if confirming
			then "Confirmer ? Cette action est définitive."
			else `Coût : {Format.compact(state.rebirthCost)} pièces · Tu as {Format.compact(state.coins)}`

		start.instance.Visible = not confirming
		cancel.instance.Visible = confirming
		confirm.instance.Visible = confirming
		if latestBusy then
			start.setText("Patiente…")
		elseif missing > 0 then
			start.setText(`Il manque {Format.compact(math.ceil(missing))} pièces`)
		else
			start.setText("Renaître…")
		end
		start.setEnabled(not latestBusy and missing <= 0)
		local armed = os.clock() >= armedAt
		confirm.setText(if armed then "Oui, renaître" else "Attends…")
		confirm.setEnabled(armed and not latestBusy)
	end

	panel.onClose(reset)

	return {
		open = function()
			panel.open(start.instance)
		end,
		update = function(state: Types.PlayerState, busy: boolean)
			latest = state
			latestBusy = busy
			refresh()
		end,
	}
end

return Rebirth
