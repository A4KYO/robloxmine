--!strict
-- Messages courts sous le bandeau du haut. Ils ne bloquent aucun clic.

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Toasts = {}

local DURATION = 3.5
local MAX_VISIBLE = 2

local STYLES: { [string]: { color: Color3, prefix: string } } = {
	info = { color = Theme.card, prefix = "👻 " },
	bien = { color = Theme.mintDark, prefix = "✓ " },
	rare = { color = Color3.fromRGB(176, 122, 20), prefix = "★ " },
	alerte = { color = Theme.red, prefix = "⚠ " },
}

function Toasts.new(root: Frame)
	local list = Widgets.frame(root, UDim2.fromOffset(290, 84), UDim2.new(0.5, -145, 0, 118))
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	local order = 0
	local most = MAX_VISIBLE
	local recent: { [string]: number } = {}
	local visible: { TextLabel } = {}

	local function remove(label: TextLabel)
		local index = table.find(visible, label)
		if index then
			table.remove(visible, index)
			label:Destroy()
		end
	end

	return {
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
			local label = Widgets.label(list, { text = style.prefix .. text, size = UDim2.new(1, 0, 0, 32), maxSize = 15 })
			label.LayoutOrder = order
			label.BackgroundColor3 = style.color
			label.BackgroundTransparency = 0.05
			Widgets.corner(label)
			table.insert(visible, label)
			while #visible > most do
				remove(visible[1])
			end
			task.delay(DURATION, remove, label)
		end,
	}
end

return Toasts
