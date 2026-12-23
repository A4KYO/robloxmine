--!strict
-- Étiquette de visée, en bas au centre.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage.Config.Animals)
local Icon3D = require(script.Parent.Icon3D)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Aim = {}

function Aim.new(root: Frame)
	local box = Widgets.frame(root, UDim2.fromOffset(270, 36), UDim2.new(0.5, 0, 1, -122), Theme.panel)
	box.AnchorPoint = Vector2.new(0.5, 1)
	box.BackgroundTransparency = 0.15
	box.Visible = false
	local edge = Widgets.stroke(box, Theme.mint, 3)
	Widgets.gloss(box)
	local icon = Icon3D.new(box, "fantome", { size = UDim2.fromOffset(42, 42), position = UDim2.fromOffset(2, -5), emoji = "👻" })
	local text = Widgets.label(box, { size = UDim2.new(1, -52, 1, -4), position = UDim2.fromOffset(46, 2), maxSize = 18 })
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
			if possessable then
				icon.set(species.id, Icons.species[species.id])
				text.Text = `✓ {species.name}`
			else
				icon.set("icone_cadenas", "🔒")
				text.Text = `Trop fort ! Il te faut un corps de rang {species.tier - 1}`
			end
		end,
	}
end

return Aim
