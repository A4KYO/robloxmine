--!strict
-- Messages courts en texte contouré sous le bandeau du haut (à droite pendant une série). Ils ne bloquent aucun clic.

local Icon3D = require(script.Parent.Icon3D)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Toasts = {}

local DURATION = 3.5
local MAX_VISIBLE = 2

local STYLES: { [string]: { color: Color3, prefix: string, model: string?, emoji: string? } } = {
	info = { color = Theme.text, prefix = "", model = "fantome", emoji = "👻" },
	bien = { color = Theme.mint, prefix = "✓ " },
	rare = { color = Theme.gold, prefix = "", model = "icone_etoile", emoji = "★" },
	alerte = { color = Color3.fromRGB(255, 100, 90), prefix = "⚠ " },
}

function Toasts.new(root: Frame)
	local list = Widgets.frame(root, UDim2.fromOffset(290, 84), UDim2.new(0.5, -145, 0, 112))
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	local order = 0
	local most = MAX_VISIBLE
	local recent: { [string]: number } = {}
	local visible: { Frame } = {}

	local function remove(label: Frame)
		local index = table.find(visible, label)
		if index then
			table.remove(visible, index)
			label:Destroy()
		end
	end

	return {
		-- En série, le centre est pris par les popups : les messages passent à droite, au-dessus du bouton de tir.
		setInRun = function(inRun: boolean)
			list.Size = UDim2.fromOffset(if inRun then 220 else 290, 84)
			list.Position = if inRun then UDim2.new(1, -228, 0, 190) else UDim2.new(0.5, -145, 0, 112)
		end,
		-- Panneau ouvert : les messages ne passent pas par-dessus.
		setVisible = function(shown: boolean)
			list.Visible = shown
		end,
		-- Petit écran : un seul message à la fois, pour laisser le centre libre.
		setCompact = function(compact: boolean)
			most = if compact then 1 else MAX_VISIBLE
		end,
		show = function(kind: string, text: string)
			local now = os.clock()
			if text == "" or (recent[text] and now - recent[text] < 1.5) then
				return
			end
			recent[text] = now
			local style = STYLES[kind] or STYLES.info
			order += 1
			-- Texte contouré, sans boîte.
			local toast = Widgets.frame(list, UDim2.new(1, 0, 0, 32))
			toast.LayoutOrder = order
			local left = 8
			if style.model then
				Icon3D.new(toast, style.model, { size = UDim2.fromOffset(28, 28), position = UDim2.fromOffset(4, 2), emoji = style.emoji or "" })
				left = 36
			end
			local label = Widgets.label(toast, { text = style.prefix .. text, size = UDim2.new(1, -left - 8, 1, 0), position = UDim2.fromOffset(left, 0), maxSize = 17 })
			Widgets.tint(label, style.color)
			Widgets.pop(Widgets.scale(label), 1.3)
			table.insert(visible, toast)
			while #visible > most do
				remove(visible[1])
			end
			task.delay(DURATION, remove, toast)
		end,
	}
end

return Toasts
