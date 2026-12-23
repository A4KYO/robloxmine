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

local BUILDS_PER_FRAME = 4 -- vignettes 3D construites par image

local NAMES: { [string]: string } = { normal = "Normal", dore = "En or", geant = "XXL", cristal = "Cristal" }

type Cell = { frame: Frame, label: TextLabel, variant: string, species: string, icon: Icon3D.Icon?, badge: TextLabel, queued: boolean }

function Album.new(window: Window.Window)
	local cells: { [string]: Cell } = {}
	local heads: { [string]: Frame } = {}
	local headers: { [string]: Frame } = {}
	local known: Types.PlayerState? = nil

	local function row(order: number): Frame
		local frame = Widgets.frame(window.list, UDim2.new(1, -10, 0, if order == 0 then 22 else 44))
		frame.LayoutOrder = order
		return frame
	end
	local function column(parent: Frame, index: number, color: Color3?): Frame
		return Widgets.frame(parent, UDim2.new(0.18, -6, 1, -8), UDim2.new(0.28 + (index - 1) * 0.18, 0, 0, 4), color)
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
		-- Carte à la couleur du rang.
		local rank = Theme.tiers[species.tier]
		line.BackgroundTransparency = 0
		Widgets.corner(line, 10)
		Widgets.gradient(line, rank, rank:Lerp(Theme.stroke, 0.35))
		Widgets.stroke(line, Theme.stroke, 2.5)
		Widgets.label(line, { text = species.name, size = UDim2.new(0.28, -44, 1, 0), position = UDim2.fromOffset(42, 0), maxSize = 16, alignX = Enum.TextXAlignment.Left })
		for index, variant in Balance.Variants do
			local cell = column(line, index, Theme.card)
			Widgets.gloss(cell)
			Widgets.stroke(cell, Theme.stroke, 2)
			local label = Widgets.label(cell, { size = UDim2.fromScale(1, 1), maxSize = 20 })
			label.ZIndex = 2
			-- Marque de variante en texte : pas de vignette 3D.
			local badge = Widgets.label(cell, { text = Icons.marks[variant.id], size = UDim2.fromOffset(14, 14), position = UDim2.fromOffset(2, 2), maxSize = 14, color = Icons.variants[variant.id] })
			badge.ZIndex = 2
			badge.Visible = false
			cells[`{species.id}:{variant.id}`] = { frame = cell, label = label, badge = badge, variant = variant.id, species = species.id, queued = false }
		end
	end

	-- File de construction : quelques vignettes par image, pour ne pas figer le jeu.
	local queue: { () -> () } = {}
	local pumping = false
	local opened = false
	local function pump()
		if pumping then
			return
		end
		pumping = true
		task.spawn(function()
			while #queue > 0 do
				for _ = 1, math.min(BUILDS_PER_FRAME, #queue) do
					local build = table.remove(queue, 1) :: () -> ()
					build()
				end
				task.wait()
			end
			pumping = false
		end)
	end

	local function paint(cell: Cell, owned: boolean)
		local icon = cell.icon
		if icon then
			icon.setVisible(owned)
		end
		cell.badge.Visible = owned
		-- Le « ? » et le « ✓ » doublent la couleur : l'état ne repose pas sur elle seule.
		local corner = owned and icon ~= nil
		cell.label.Text = if owned then "✓" else "?"
		cell.label.Position = if corner then UDim2.new(1, -18, 1, -18) else UDim2.new()
		cell.label.Size = if corner then UDim2.fromOffset(16, 16) else UDim2.fromScale(1, 1)
		cell.label.TextColor3 = if owned then Icons.variants[cell.variant] else Theme.text
		cell.frame.BackgroundColor3 = if owned then Theme.violet else Theme.panel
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
			paint(cell, owned)
			-- Vignette 3D seulement pour les cases trouvées.
			if owned and opened and not cell.queued then
				cell.queued = true
				table.insert(queue, function()
					cell.icon = Icon3D.new(cell.frame, cell.species, {
						size = UDim2.fromOffset(38, 38), position = UDim2.fromScale(0.5, 0.5), anchor = Vector2.new(0.5, 0.5),
						emoji = Icons.species[cell.species], tint = cell.variant,
					})
					paint(cell, true)
				end)
			end
		end
		pump()
		local bonus = math.floor((state.albumBonus - 1) * 100 + 0.5)
		window.subtitle.Text = `{found}/{total} trouvés · Bonus d'âmes : +{bonus} %`
	end

	window.onFirstOpen(function()
		opened = true
		for id, frame in headers do
			if Icons.markModels[id] then
				Widgets.label(frame, { text = Icons.marks[id], size = UDim2.fromOffset(20, 20), position = UDim2.fromOffset(0, 1), maxSize = 16, color = Icons.variants[id] })
			end
		end
		for _, species in Animals.List do
			table.insert(queue, function()
				Icon3D.new(heads[species.id], species.id, { size = UDim2.fromOffset(40, 40), position = UDim2.fromOffset(0, 1), emoji = Icons.species[species.id] })
			end)
		end
		apply()
		pump() -- les têtes, même si l'état n'est pas encore arrivé
	end)

	return {
		setState = function(state: Types.PlayerState)
			known = state
			apply()
		end,
	}
end

return Album
