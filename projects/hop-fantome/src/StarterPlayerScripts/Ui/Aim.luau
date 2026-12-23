--!strict
-- Étiquette de visée, en bas au centre.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage.Config.Animals)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Aim = {}

function Aim.new(root: Frame)
	local box = Widgets.frame(root, UDim2.fromOffset(270, 46), UDim2.new(0.5, 0, 1, -20), Theme.panel)
	box.AnchorPoint = Vector2.new(0.5, 1)
	box.BackgroundTransparency = 0.1
	box.Visible = false
	local edge = Widgets.stroke(box, Theme.mint, 3)
	local text = Widgets.label(box, { size = UDim2.new(1, -12, 1, -6), position = UDim2.fromOffset(6, 3), maxSize = 18 })
	local scale = Widgets.scale(box)
	local current: string? = nil

	return {
		set = function(id: string?, possessable: boolean)
			local species = if id then Animals.ById[id] else nil
			box.Visible = species ~= nil
			if not species then
				current = nil
				return
			end
			if current ~= species.id then
				current = species.id
				Widgets.pop(scale, 1.12)
			end
			edge.Color = if possessable then Theme.mint else Theme.red
			text.TextColor3 = if possessable then Theme.mint else Theme.text
			text.Text = if possessable
				then `✅ {Icons.species[species.id] or ""} {species.name}`
				else `🔒 Trop fort ! Il te faut un corps de rang {species.tier - 1}`
		end,
	}
end

return Aim
