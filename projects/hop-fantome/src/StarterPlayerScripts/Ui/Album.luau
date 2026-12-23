--!strict
-- Album : 12 espèces × 4 variantes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local Types = require(ReplicatedStorage.Shared.Types)
local Icon3D = require(script.Parent.Icon3D)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)
local Window = require(script.Parent.Window)

local Album = {}

local NAMES: { [string]: string } = { normal = "Normal", dore = "En or", geant = "XXL", cristal = "Cristal" }

type Cell = { frame: Frame, label: TextLabel, variant: string, species: string, icon: Icon3D.Icon?, badge: Icon3D.Icon? }

function Album.new(window: Window.Window)
	local cells: { [string]: Cell } = {}
	local heads: { [string]: Frame } = {}
	local headers: { [string]: Frame } = {}
	local known: Types.PlayerState? = nil

	local function row(order: number): Frame
		local frame = Widgets.frame(window.list, UDim2.new(1, -10, 0, if order == 0 then 22 else 42))
		frame.LayoutOrder = order
		return frame
	end
	local function column(parent: Frame, index: number, color: Color3?): Frame
		return Widgets.frame(parent, UDim2.new(0.18, -4, 1, 0), UDim2.fromScale(0.28 + (index - 1) * 0.18, 0), color)
	end

	local head = row(0)
	for index, variant in Balance.Variants do
		local frame = column(head, index)
		headers[variant.id] = frame
		Widgets.label(frame, { text = NAMES[variant.id], size = UDim2.new(1, -20, 1, 0), position = UDim2.fromOffset(20, 0), maxSize = 13, color = Icons.variants[variant.id] })
	end
	for order, species in Animals.List do
		local line = row(order)
		heads[species.id] = line
		Widgets.label(line, { text = species.name, size = UDim2.new(0.28, -44, 1, 0), position = UDim2.fromOffset(42, 0), maxSize = 16, alignX = Enum.TextXAlignment.Left })
		for index, variant in Balance.Variants do
			local cell = column(line, index, Theme.card)
			Widgets.gloss(cell)
			local label = Widgets.label(cell, { size = UDim2.fromScale(1, 1), maxSize = 20 })
			label.ZIndex = 2
			cells[`{species.id}:{variant.id}`] = { frame = cell, label = label, variant = variant.id, species = species.id }
		end
	end

	local function apply()
		local state = known
		if not state then
			return
		end
		local found, total = 0, 0
		for key, cell in cells do
			local owned = (state.album[key] or 0) > 0
			total += 1
			if owned then
				found += 1
			end
			local icon, badge = cell.icon, cell.badge
			if icon then
				icon.setSilhouette(not owned)
			end
			if badge then
				badge.setVisible(owned)
			end
			-- Le « ? » et le « ✓ » doublent la couleur : l'état ne repose pas sur elle seule.
			if icon and icon.isMesh() then
				cell.label.Text = if owned then "✓" else "?"
				cell.label.Position = if owned then UDim2.new(1, -18, 1, -18) else UDim2.new()
				cell.label.Size = if owned then UDim2.fromOffset(16, 16) else UDim2.fromScale(1, 1)
			elseif icon then
				cell.label.Text = if owned then "✓" else ""
				cell.label.Position = UDim2.new(1, -18, 1, -18)
				cell.label.Size = UDim2.fromOffset(16, 16)
			else
				cell.label.Text = if owned then "✓" else "?"
			end
			cell.label.TextColor3 = if owned then Icons.variants[cell.variant] else Theme.text
			cell.frame.BackgroundColor3 = if owned then Theme.violet else Theme.card
		end
		local bonus = math.floor((state.albumBonus - 1) * 100 + 0.5)
		window.subtitle.Text = `{found}/{total} trouvés · Bonus d'âmes : +{bonus} %`
	end

	window.onFirstOpen(function()
		for id, frame in headers do
			local model = Icons.markModels[id]
			if model then
				Icon3D.new(frame, model, { size = UDim2.fromOffset(20, 20), position = UDim2.fromOffset(0, 1), emoji = Icons.marks[id] })
			end
		end
		for id, line in heads do
			Icon3D.new(line, id, { size = UDim2.fromOffset(40, 40), position = UDim2.fromOffset(0, 1), emoji = Icons.species[id] })
		end
		for _, cell in cells do
			cell.icon = Icon3D.new(cell.frame, cell.species, {
				size = UDim2.fromOffset(38, 38), position = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5),
				emoji = Icons.species[cell.species], tint = cell.variant, silhouette = true, unknown = "?",
			})
			local model = Icons.markModels[cell.variant]
			if model then
				local badge = Icon3D.new(cell.frame, model, { size = UDim2.fromOffset(16, 16), position = UDim2.fromOffset(2, 2), emoji = Icons.marks[cell.variant] })
				badge.setVisible(false)
				cell.badge = badge
			end
		end
		apply()
	end)

	return {
		setState = function(state: Types.PlayerState)
			known = state
			apply()
		end,
	}
end

return Album
