--!strict
-- Interface hors série : âmes, record, boutons Améliorations et Album.

local Format = require(script.Parent.Format)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local MenuHud = {}

function MenuHud.new(root: Frame, onUpgrades: () -> (), onAlbum: () -> ())
	local card = Widgets.frame(root, UDim2.fromOffset(330, 34), UDim2.new(0.5, -165, 0, 4), Theme.panel)
	card.BackgroundTransparency = 0.1
	Widgets.stroke(card, Theme.violet, 3)
	local souls = Widgets.label(card, { text = "👻 …", size = UDim2.new(0.5, -8, 1, -4), position = UDim2.fromOffset(6, 2), maxSize = 20, color = Theme.mint })
	local record = Widgets.label(card, { size = UDim2.new(0.5, -8, 1, -4), position = UDim2.new(0.5, 2, 0, 2), maxSize = 15, color = Theme.gold })

	local buttons = Widgets.frame(root, UDim2.fromOffset(132, 98), UDim2.new(1, -140, 0, 72))
	Widgets.button(buttons, "⬆ Améliorations", Theme.violet, UDim2.new(1, 0, 0, 46), UDim2.new(), onUpgrades)
	Widgets.button(buttons, "📖 Album", Theme.mintDark, UDim2.new(1, 0, 0, 46), UDim2.fromOffset(0, 52), onAlbum)

	return {
		setStats = function(total: number, best: number, crowns: number)
			souls.Text = `👻 {Format.number(total)} âmes`
			record.Text = `🏆 Record : {best} maillon{if best > 1 then "s" else ""}{if crowns > 0 then `  👑 {crowns}` else ""}`
		end,
		setVisible = function(visible: boolean)
			card.Visible = visible
			buttons.Visible = visible
		end,
	}
end

return MenuHud
