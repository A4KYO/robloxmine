--!strict
-- Compte à rebours de la pleine lune (attributs de workspace).

local Format = require(script.Parent.Format)
local Icon3D = require(script.Parent.Icon3D)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Moon = {}

local ACTIVE = Color3.fromRGB(176, 122, 20)

function Moon.new(root: Frame)
	local pill = Widgets.frame(root, UDim2.fromOffset(220, 24), UDim2.new(0.5, -110, 0, 44), Theme.panel)
	pill.Visible = false
	local edge = Widgets.stroke(pill, Theme.stroke, 2)
	Widgets.gloss(pill)
	local icon = Icon3D.new(pill, "icone_lune", { size = UDim2.fromOffset(28, 28), position = UDim2.fromOffset(2, -2), emoji = "🌙" })
	local text = Widgets.label(pill, { size = UDim2.new(1, -36, 1, -2), position = UDim2.fromOffset(32, 1), maxSize = 15 })
	local scale = Widgets.scale(pill)
	local wasFull = false

	local function refresh()
		local full = workspace:GetAttribute("PleineLune") == true
		local change = workspace:GetAttribute("PleineLuneChange")
		-- Hors pleine lune, le compte à rebours n'apparaît que dans les dernières secondes.
		pill.Visible = type(change) == "number" and (full or change - workspace:GetServerTimeNow() <= 10)
		if type(change) ~= "number" then
			return
		end
		local left = Format.clock(change - workspace:GetServerTimeNow())
		text.Text = if full then `PLEINE LUNE ! {left}` else `Pleine lune dans {left}`
		icon.set("icone_lune", if full then "🌕" else "🌙")
		pill.BackgroundColor3 = if full then ACTIVE else Theme.panel
		edge.Color = if full then Theme.gold else Theme.stroke
		if full and not wasFull then
			Widgets.pop(scale, 1.7)
		end
		wasFull = full
	end

	task.spawn(function()
		while pill.Parent do
			refresh()
			task.wait(0.5)
		end
	end)
end

return Moon
