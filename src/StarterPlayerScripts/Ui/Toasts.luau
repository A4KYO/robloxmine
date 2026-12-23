--!strict
-- Messages courts en haut de l'écran. Ils ne bloquent aucun clic.

local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Toasts = {}

local DURATION = 3.5
local MAX_VISIBLE = 3

local STYLES: { [string]: { color: Color3, prefix: string } } = {
	success = { color = Theme.green, prefix = "✓ " },
	info = { color = Theme.blue, prefix = "" },
	error = { color = Theme.red, prefix = "✕ " },
}

export type Toasts = { show: (kind: string, text: string) -> () }

-- `side` : au Gouffre, petite colonne sous les améliorations, à côté des cartes et des annonces.
function Toasts.new(root: Frame, side: boolean?, y: number?): Toasts
	local list = Widgets.frame(
		root,
		UDim2.fromOffset(if side then 120 else 248, 170),
		if side then UDim2.fromOffset(4, 178) else UDim2.new(0.5, 0, 0, y or 70)
	)
	list.AnchorPoint = Vector2.new(if side then 0 else 0.5, 0)
	local duration = if side then 5 else DURATION
	local most = if side then 2 else MAX_VISIBLE
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list

	local order = 0
	local visible: { TextLabel } = {}
	local recent: { [string]: number } = {}

	local function remove(label: TextLabel)
		local index = table.find(visible, label)
		if index then
			table.remove(visible, index)
			label:Destroy()
		end
	end

	return {
		show = function(kind: string, text: string)
			-- Un même message peut arriver par Notice et par le résultat d'une action.
			local now = os.clock()
			if text == "" or (recent[text] and now - recent[text] < 1.5) then
				return
			end
			recent[text] = now

			local style = STYLES[kind] or STYLES.info
			order += 1
			local label = Widgets.label(list, {
				text = style.prefix .. text,
				size = UDim2.new(1, 0, 0, if side then 58 else 44),
				maxSize = if side then 14 else 16,
			})
			label.LayoutOrder = order
			label:SetAttribute("Traversant", true)
			label.BackgroundTransparency = 0.05
			label.BackgroundColor3 = style.color
			Widgets.corner(label)
			Widgets.stroke(label, Theme.stroke, 3)

			table.insert(visible, label)
			if #visible > most then
				remove(visible[1])
			end
			task.delay(duration, remove, label)
		end,
	}
end

return Toasts
