--!strict
-- Échelle des 7 rangs, à gauche : rang actuel (▶), rang suivant accessible (✓), rangs bloqués (cadenas, emojis estompés).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage.Config.Animals)
local Icon3D = require(script.Parent.Icon3D)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Ladder = {}

local TIERS = 7
local ROW = 22

function Ladder.new(root: Frame)
	local holder = Widgets.frame(root, UDim2.fromOffset(72, TIERS * ROW), UDim2.fromOffset(6, 114))
	local rows: { Frame } = {}
	local labels: { TextLabel } = {}
	local locks: { TextLabel } = {}
	-- Emoji partout ; la tête 3D n'est créée que pour le rang actuel et le suivant.
	type Head = { id: string, emoji: TextLabel, icon: Icon3D.Icon? }
	local heads: { { Head } } = {}
	-- Le rang 7 (dragon) est en haut.
	for tier = 1, TIERS do
		local row = Widgets.frame(holder, UDim2.new(1, 0, 0, ROW - 2), UDim2.fromOffset(0, (TIERS - tier) * ROW), Theme.panel)
		Widgets.corner(row, 8)
		Widgets.gloss(row, 8)
		rows[tier] = row
		labels[tier] = Widgets.label(row, { maxSize = 13, size = UDim2.new(0, 22, 1, 0) })
		locks[tier] = Widgets.label(row, { text = "🔒", size = UDim2.fromOffset(13, 16), position = UDim2.fromOffset(1, 2), maxSize = 13 })
		heads[tier] = {}
	end
	for _, species in Animals.List do
		local emoji = Widgets.label(rows[species.tier], { text = Icons.species[species.id], size = UDim2.fromOffset(20, 20), maxSize = 16 })
		table.insert(heads[species.tier], { id = species.id, emoji = emoji })
	end

	local tierNow, compact = 0, false

	local function draw()
		local step = if compact then 18 else 23
		holder.Size = UDim2.fromOffset(24 + step * 2, TIERS * ROW)
		for tier = 1, TIERS do
			local locked = tier > tierNow + 1
			local mark = if tier == tierNow then "▶" elseif tier == tierNow + 1 then "✓" else ""
			labels[tier].Text = `{mark}{tier}`
			labels[tier].Position = UDim2.fromOffset(if locked then 12 else 1, 0)
			labels[tier].Size = UDim2.new(0, if locked then 11 else 22, 1, 0)
			locks[tier].Visible = locked
			local near = tier == tierNow or tier == tierNow + 1
			for index, head in heads[tier] do
				local position = UDim2.fromOffset(23 + (index - 1) * step, 0)
				local icon = head.icon
				if near and not icon then
					icon = Icon3D.new(rows[tier], head.id, { size = UDim2.fromOffset(20, 20), emoji = Icons.species[head.id] })
					head.icon = icon
				end
				if icon then
					icon.instance.Position = position
					icon.setVisible(near)
				end
				head.emoji.Position = position
				head.emoji.Visible = not near
				head.emoji.TextTransparency = if locked then 0.5 else 0
			end
			rows[tier].BackgroundColor3 = if tier == tierNow
				then Theme.violet
				elseif tier == tierNow + 1 then Theme.mintDark
				else Theme.card
			rows[tier].BackgroundTransparency = if locked then 0.3 else 0.05
			labels[tier].TextColor3 = if tier == tierNow then Theme.gold elseif locked then Theme.muted else Theme.text
		end
	end
	draw()

	return {
		setTier = function(tier: number)
			if tier ~= tierNow then
				tierNow = tier
				draw()
			end
		end,
		setCompact = function(value: boolean)
			compact = value
			draw()
		end,
		setVisible = function(visible: boolean)
			holder.Visible = visible
		end,
	}
end

return Ladder
