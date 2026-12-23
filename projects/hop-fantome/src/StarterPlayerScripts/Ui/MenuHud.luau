--!strict
-- Interface hors série : âmes, record, boutons Améliorations et Album.

local Format = require(script.Parent.Format)
local Icon3D = require(script.Parent.Icon3D)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local MenuHud = {}

function MenuHud.new(root: Frame, onUpgrades: () -> (), onAlbum: () -> ())
	-- En haut à gauche, sous les boutons de Roblox : le centre reste libre pour le décor.
	local card = Widgets.frame(root, UDim2.fromOffset(170, 48), UDim2.fromOffset(6, 60), Theme.panel)
	Widgets.stroke(card, Theme.violet, 3)
	Widgets.gloss(card)
	Icon3D.new(card, "fantome", { size = UDim2.fromOffset(28, 28), position = UDim2.fromOffset(3, 1), emoji = "👻" })
	local souls = Widgets.label(card, { text = "…", size = UDim2.new(1, -40, 0, 24), position = UDim2.fromOffset(34, 2), maxSize = 20, color = Theme.mint, alignX = Enum.TextXAlignment.Left })
	Icon3D.new(card, "icone_trophee", { size = UDim2.fromOffset(18, 18), position = UDim2.fromOffset(8, 27), emoji = "🏆" })
	local record = Widgets.label(card, { size = UDim2.new(1, -40, 0, 18), position = UDim2.fromOffset(34, 27), maxSize = 14, color = Theme.gold, alignX = Enum.TextXAlignment.Left })
	local crown = Icon3D.new(card, "icone_couronne", { size = UDim2.fromOffset(20, 20), position = UDim2.new(1, -40, 0, 26), emoji = "👑" })
	local crownCount = Widgets.label(card, { size = UDim2.fromOffset(18, 18), position = UDim2.new(1, -20, 0, 27), maxSize = 14, color = Theme.gold })
	crown.setVisible(false)

	local buttons = Widgets.frame(root, UDim2.fromOffset(150, 98), UDim2.new(1, -158, 0, 72))
	local function menuButton(text: string, color: Color3, y: number, model: string, emoji: string, action: () -> ())
		local button = Widgets.button(buttons, text, color, UDim2.new(1, 0, 0, 46), UDim2.fromOffset(0, y), action)
		Icon3D.new(button.face, model, { size = UDim2.fromOffset(34, 34), position = UDim2.fromOffset(5, 4), emoji = emoji })
		button.label.Position = UDim2.fromOffset(42, 3)
		button.label.Size = UDim2.new(1, -46, 1, -6)
	end
	menuButton("Améliorations", Theme.violet, 0, "icone_fleche", "⬆", onUpgrades)
	menuButton("Album", Theme.mintDark, 52, "icone_album", "📖", onAlbum)

	return {
		setStats = function(total: number, best: number, crowns: number)
			souls.Text = `{Format.number(total)} âmes`
			record.Text = `Record : {best}`
			crown.setVisible(crowns > 0)
			crownCount.Text = if crowns > 0 then tostring(crowns) else ""
		end,
		setVisible = function(visible: boolean)
			card.Visible = visible
			buttons.Visible = visible
		end,
	}
end

return MenuHud
