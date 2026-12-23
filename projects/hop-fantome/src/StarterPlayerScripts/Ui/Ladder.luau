--!strict
-- Échelle des 7 rangs en barre de cases, en bas au centre. Case à bord blanc : rang actuel.
-- Tête 3D pour le rang actuel et le suivant, emoji pour les rangs passés, cadenas au-delà.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage.Config.Animals)
local Icon3D = require(script.Parent.Icon3D)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Ladder = {}

local TIERS = 7

type Slot = {
	frame: Frame,
	edge: UIStroke,
	number: TextLabel,
	emoji: TextLabel,
	second: TextLabel, -- autre espèce du même rang
	mark: TextLabel,
	icon: Icon3D.Icon?,
	scale: UIScale,
	species: { string },
}

function Ladder.new(root: Frame)
	local holder = Widgets.frame(root, UDim2.fromOffset(0, 0), UDim2.new(0.5, 0, 1, -4))
	holder.AnchorPoint = Vector2.new(0.5, 1)
	local slots: { Slot } = {}

	for tier = 1, TIERS do
		local color = Theme.tiers[tier]
		local frame = Widgets.frame(holder, UDim2.fromOffset(0, 0), nil, color)
		Widgets.corner(frame, 9)
		Widgets.gradient(frame, color:Lerp(Theme.stroke, 0.55), color:Lerp(Theme.stroke, 0.15))
		local species = {}
		for _, one in Animals.List do
			if one.tier == tier then
				table.insert(species, one.id)
			end
		end
		local emoji = Widgets.label(frame, { size = UDim2.fromScale(0.74, 0.74), position = UDim2.fromScale(0.13, 0.16), maxSize = 34 })
		local second = Widgets.label(frame, { text = Icons.species[species[2] or ""] or "", size = UDim2.fromScale(0.4, 0.4), position = UDim2.fromScale(0.62, 0.62), maxSize = 18 })
		second.ZIndex = 3
		local number = Widgets.label(frame, { text = tostring(tier), size = UDim2.fromOffset(14, 14), position = UDim2.fromOffset(1, 0), maxSize = 13 })
		number.ZIndex = 3
		local mark = Widgets.label(frame, { text = "✓", size = UDim2.fromOffset(14, 14), position = UDim2.new(0, 0, 1, -13), maxSize = 14, color = Theme.mint })
		mark.ZIndex = 3
		slots[tier] = {
			frame = frame,
			edge = Widgets.stroke(frame, color, 2.5),
			number = number,
			emoji = emoji,
			second = second,
			mark = mark,
			scale = Widgets.scale(frame),
			species = species,
		}
	end

	local tierNow, bodyNow, compact = 0, "", false

	local function layout()
		local size, gap = if compact then 38 else 44, if compact then 3 else 4
		holder.Size = UDim2.fromOffset(TIERS * size + (TIERS - 1) * gap, size)
		for tier, slot in slots do
			slot.frame.Size = UDim2.fromOffset(size, size)
			slot.frame.Position = UDim2.fromOffset((tier - 1) * (size + gap), 0)
		end
	end

	local function draw()
		for tier, slot in slots do
			local current = tier == tierNow
			local locked = tier > tierNow + 1
			local near = current or tier == tierNow + 1
			local id = if current and table.find(slot.species, bodyNow) then bodyNow else slot.species[1]
			local icon = slot.icon
			if near then
				if not icon then
					icon = Icon3D.new(slot.frame, id, { size = UDim2.new(1, 0, 1, 0), emoji = Icons.species[id] })
					icon.instance.ZIndex = 2
					slot.icon = icon
				else
					icon.set(id, Icons.species[id])
				end
			end
			if icon then
				icon.setVisible(near)
			end
			slot.emoji.Visible = not near
			slot.emoji.Text = if locked then "🔒" else Icons.species[id]
			slot.second.Visible = not locked and slot.species[2] ~= nil and id == slot.species[1]
			slot.mark.Visible = tier == tierNow + 1
			-- La couleur ne porte pas seule l'état : ✓, cadenas et taille le doublent.
			slot.edge.Color = if current then Color3.new(1, 1, 1) elseif locked then Theme.stroke else Theme.tiers[tier]
			slot.edge.Thickness = if current then 3.5 else 2.5
		end
	end
	layout()
	draw()

	return {
		setTier = function(tier: number, body: string?)
			local id = body or ""
			if tier ~= tierNow or id ~= bodyNow then
				local moved = tier ~= tierNow
				tierNow, bodyNow = tier, id
				draw()
				if moved and slots[tier] then
					Widgets.pop(slots[tier].scale, 1.35)
				end
			end
		end,
		setCompact = function(value: boolean)
			if value ~= compact then
				compact = value
				layout()
			end
		end,
		setVisible = function(visible: boolean)
			holder.Visible = visible
		end,
	}
end

return Ladder
