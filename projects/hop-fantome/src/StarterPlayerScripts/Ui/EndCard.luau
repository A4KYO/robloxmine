--!strict
-- Bilan de fin de série : carte non bloquante en haut, fermée après 4 s, au toucher ou au tir suivant.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Icon3D = require(script.Parent.Icon3D)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local EndCard = {}

local DURATION = 4
local MAX_ICONS = 14
local REASONS: { [string]: { text: string, model: string, emoji: string } } = {
	rate = { text = "Tir raté !", model = "icone_cible", emoji = "💨" },
	temps = { text = "Trop longtemps dans le même corps !", model = "icone_sablier", emoji = "⌛" },
	sacre = { text = "Fin du règne : +1 couronne, cagnotte ×1,5 !", model = "icone_couronne", emoji = "👑" },
	chute = { text = "Tu es tombé !", model = "fantome", emoji = "🕳" },
}
local SLOT = 21

type Slot = { frame: Frame, icon: Icon3D.Icon, badge: Icon3D.Icon }

function EndCard.new(root: Frame)
	local card = Instance.new("TextButton")
	card.Text = ""
	card.AutoButtonColor = false
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.new(0.5, 0, 0, 4)
	card.Size = UDim2.fromOffset(320, 180)
	card.BackgroundColor3 = Theme.panel
	card.Visible = false
	card.ZIndex = 5
	card.Parent = root
	Widgets.corner(card, 14)
	Widgets.stroke(card, Theme.stroke, 5)
	Widgets.gloss(card, 14, false)
	local scale = Widgets.scale(card)

	local function line(y: number, height: number, size: number, color: Color3?): TextLabel
		return Widgets.label(card, { size = UDim2.new(1, -16, 0, height), position = UDim2.fromOffset(8, y), maxSize = size, color = color })
	end
	local header = Widgets.frame(card, UDim2.new(1, 0, 0, 40), nil, Theme.violet)
	Widgets.gradient(header, Color3.fromRGB(195, 130, 255), Color3.fromRGB(115, 55, 220))
	Widgets.stroke(header, Theme.stroke, 3)
	local reason = Widgets.label(header, { size = UDim2.new(1, -84, 1, -6), position = UDim2.fromOffset(42, 3), maxSize = 20 })
	local reasonIcon = Icon3D.new(header, "fantome", { size = UDim2.fromOffset(42, 42), position = UDim2.fromOffset(0, -4), emoji = "👻" })
	-- Croix rouge : la carte entière ferme aussi au toucher.
	local cross = Widgets.button(card, "X", Theme.red, UDim2.fromOffset(34, 34), UDim2.new(1, -37, 0, 3), function() end)
	local souls = line(44, 40, 36)
	Widgets.tint(souls, Theme.cyan)
	Icon3D.new(card, "fantome", { size = UDim2.fromOffset(40, 40), position = UDim2.fromOffset(12, 44), emoji = "👻" })
	local chain = line(86, 22, 18)
	Widgets.tint(chain, Theme.gold)
	local trophy = Icon3D.new(card, "icone_trophee", { size = UDim2.fromOffset(26, 26), position = UDim2.fromOffset(12, 84), emoji = "🏆" })
	local hint = line(146, 26, 13, Theme.muted)

	-- Rangée des corps traversés : les vignettes sont réutilisées d'une série à l'autre.
	local strip = Widgets.frame(card, UDim2.new(1, -16, 0, 30), UDim2.fromOffset(8, 112))
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Horizontal
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = strip
	local slots: { Slot } = {}
	local more = Widgets.label(strip, { text = "…", size = UDim2.fromOffset(10, 24), maxSize = 20 })
	more.LayoutOrder = MAX_ICONS + 1

	local function slot(index: number): Slot
		local existing = slots[index]
		if existing then
			return existing
		end
		local frame = Widgets.frame(strip, UDim2.fromOffset(SLOT, 26))
		frame.LayoutOrder = index
		local icon = Icon3D.new(frame, "fantome", { size = UDim2.fromOffset(SLOT, SLOT), position = UDim2.fromOffset(0, 1), emoji = "👻" })
		local badge = Icon3D.new(frame, "icone_etoile", { size = UDim2.fromOffset(12, 12), position = UDim2.fromOffset(SLOT - 11, 14), emoji = "★" })
		local made = { frame = frame, icon = icon, badge = badge }
		slots[index] = made
		return made
	end

	local counter = Instance.new("NumberValue")
	counter.Changed:Connect(function(value)
		souls.Text = `+{Format.number(value)} âmes`
	end)

	local token = 0
	local openedAt = 0
	local function close()
		token += 1
		card.Visible = false
	end
	card.Activated:Connect(close)
	cross.instance.Activated:Connect(close)

	return {
		close = close,
		isOpen = function(): boolean
			return card.Visible
		end,
		-- Un tir ferme la carte, sauf si elle vient juste d'apparaître.
		onShot = function()
			if card.Visible and os.clock() - openedAt > 0.8 then
				close()
			end
		end,
		show = function(summary: Types.RunSummary)
			token += 1
			local mine = token
			openedAt = os.clock()
			local why = REASONS[summary.reason]
			reason.Text = if why then why.text else "Série terminée"
			reasonIcon.set(if why then why.model else "fantome", if why then why.emoji else "👻")
			chain.Text = `{if summary.record then "NOUVEAU RECORD ! " else "Série : "}{summary.chain} maillon{if summary.chain > 1 then "s" else ""}`
			trophy.setVisible(summary.record)
			local count = math.min(#summary.species, MAX_ICONS)
			for index = 1, count do
				local entry = summary.species[index]
				local item = slot(index)
				item.frame.Visible = true
				item.icon.set(entry.species, Icons.species[entry.species] or "👻")
				item.icon.setTint(entry.variant)
				local model = Icons.markModels[entry.variant]
				item.badge.setVisible(model ~= nil)
				if model then
					item.badge.set(model, Icons.marks[entry.variant])
				end
			end
			for index = count + 1, #slots do
				slots[index].frame.Visible = false
			end
			more.Visible = #summary.species > MAX_ICONS
			hint.Text = if summary.newEntries > 0 then `{summary.newEntries} nouveauté(s) dans l'album · touche pour fermer` else "Touche pour fermer"
			counter.Value = 0
			souls.Text = "+0 âmes"
			TweenService:Create(counter, TweenInfo.new(0.9, Enum.EasingStyle.Quad), { Value = summary.souls }):Play()
			card.Visible = true
			Widgets.pop(scale, 0.8)
			task.delay(DURATION, function()
				if token == mine then
					close()
				end
			end)
		end,
	}
end

return EndCard
