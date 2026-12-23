--!strict
-- Album : 12 espèces × 4 variantes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local Types = require(ReplicatedStorage.Shared.Types)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)
local Window = require(script.Parent.Window)

local Album = {}

local NAMES: { [string]: string } = { normal = "Normal", dore = "★ Doré", geant = "⬆ Géant", cristal = "💎 Cristal" }

function Album.new(window: Window.Window)
	local cells: { [string]: { frame: Frame, label: TextLabel, variant: string } } = {}

	local function row(order: number): Frame
		local frame = Widgets.frame(window.list, UDim2.new(1, -10, 0, if order == 0 then 20 else 42))
		frame.LayoutOrder = order
		return frame
	end
	local function column(parent: Frame, index: number, color: Color3?): Frame
		return Widgets.frame(parent, UDim2.new(0.18, -4, 1, 0), UDim2.fromScale(0.28 + (index - 1) * 0.18, 0), color)
	end

	local head = row(0)
	for index, variant in Balance.Variants do
		Widgets.label(column(head, index), { text = NAMES[variant.id], size = UDim2.fromScale(1, 1), maxSize = 13, color = Icons.variants[variant.id] })
	end
	for order, species in Animals.List do
		local line = row(order)
		Widgets.label(line, { text = `{Icons.species[species.id]} {species.name}`, size = UDim2.new(0.28, -6, 1, 0), maxSize = 16, alignX = Enum.TextXAlignment.Left })
		for index, variant in Balance.Variants do
			local cell = column(line, index, Theme.card)
			local label = Widgets.label(cell, { size = UDim2.fromScale(1, 1), maxSize = 20 })
			cells[`{species.id}:{variant.id}`] = { frame = cell, label = label, variant = variant.id }
		end
	end

	return {
		setState = function(state: Types.PlayerState)
			local found, total = 0, 0
			for key, cell in cells do
				local count = state.album[key] or 0
				total += 1
				if count > 0 then
					found += 1
				end
				local species = string.split(key, ":")[1]
				cell.label.Text = if count > 0 then `{Icons.species[species]} ✓` else "?"
				cell.label.TextColor3 = if count > 0 then Icons.variants[cell.variant] else Theme.muted
				cell.frame.BackgroundColor3 = if count > 0 then Theme.violet else Theme.card
				cell.frame.BackgroundTransparency = if count > 0 then 0 else 0.4
			end
			local bonus = math.floor((state.albumBonus - 1) * 100 + 0.5)
			window.subtitle.Text = `{found}/{total} trouvés · Bonus d'âmes : +{bonus} %`
		end,
	}
end

return Album
