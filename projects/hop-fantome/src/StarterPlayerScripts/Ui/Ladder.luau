--!strict
-- Échelle des 7 rangs, à gauche : rang actuel (▶), rang suivant accessible (✓), rangs bloqués (🔒).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage.Config.Animals)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Ladder = {}

local TIERS = 7
local ROW = 22

function Ladder.new(root: Frame)
	local holder = Widgets.frame(root, UDim2.fromOffset(96, TIERS * ROW), UDim2.new(0, 6, 0, 76))
	local rows: { Frame } = {}
	local labels: { TextLabel } = {}
	local animals: { string } = {}
	for _, species in Animals.List do
		animals[species.tier] = (animals[species.tier] or "") .. (Icons.species[species.id] or "")
	end
	-- Le rang 7 (dragon) est en haut.
	for tier = 1, TIERS do
		local row = Widgets.frame(holder, UDim2.new(1, 0, 0, ROW - 2), UDim2.fromOffset(0, (TIERS - tier) * ROW), Theme.panel)
		rows[tier] = row
		labels[tier] = Widgets.label(row, { size = UDim2.new(1, -6, 1, 0), position = UDim2.fromOffset(3, 0), maxSize = 14, alignX = Enum.TextXAlignment.Left })
	end

	local tierNow, compact = 0, false

	local function draw()
		holder.Size = UDim2.fromOffset(if compact then 42 else 96, TIERS * ROW)
		for tier = 1, TIERS do
			local mark = if tier == tierNow then "▶" elseif tier == tierNow + 1 then "✓" elseif tier > tierNow then "🔒" else "·"
			labels[tier].Text = if compact then `{mark} {tier}` else `{mark} {tier} {animals[tier]}`
			rows[tier].BackgroundColor3 = if tier == tierNow
				then Theme.violet
				elseif tier == tierNow + 1 then Theme.mintDark
				else Theme.panel
			rows[tier].BackgroundTransparency = if tier <= tierNow + 1 then 0.1 else 0.5
			labels[tier].TextColor3 = if tier == tierNow then Theme.gold elseif tier <= tierNow + 1 then Theme.text else Theme.muted
		end
	end
	draw()

	return {
		setTier = function(tier: number)
			tierNow = tier
			draw()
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
