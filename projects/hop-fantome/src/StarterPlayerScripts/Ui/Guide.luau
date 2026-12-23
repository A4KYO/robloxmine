--!strict
-- Trois indices contextuels pour la première partie (State.runs == 0). Jamais bloquants.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage.Config.Animals)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Guide = {}

function Guide.new(root: Frame, touch: boolean)
	local box = Widgets.frame(root, UDim2.fromOffset(280, 34), UDim2.new(0.5, 0, 0, 72), Theme.card)
	box.AnchorPoint = Vector2.new(0.5, 0)
	box.Visible = false
	Widgets.stroke(box, Theme.stroke, 3)
	Widgets.gloss(box)
	local text = Widgets.label(box, { size = UDim2.new(1, -12, 1, -4), position = UDim2.fromOffset(6, 2), maxSize = 15 })
	local scale = Widgets.scale(box)

	return {
		update = function(firstTime: boolean, inRun: boolean, body: string, chain: number)
			local message = ""
			if firstTime then
				local species = Animals.ById[body]
				if not inRun then
					message = if touch
						then "Vise un animal et touche SAUTE ! pour y envoyer ton fantôme"
						else "Vise un animal et clique pour y envoyer ton fantôme"
				elseif chain <= 1 and species then
					local article = if species.id == "souris" then "une" else "un"
					message = `Tu es {article} {string.lower(species.name)} ! Saute vite dans un autre corps`
				elseif chain > 1 then
					message = "Vise plus gros à chaque saut, jusqu'au dragon"
				end
			end
			box.Visible = message ~= ""
			if message ~= "" and message ~= text.Text then
				text.Text = message
				Widgets.pop(scale, 1.2)
			end
		end,
	}
end

return Guide
