--!strict
-- Bilan de fin de série : carte non bloquante en haut, fermée après 4 s, au toucher ou au tir suivant.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local EndCard = {}

local DURATION = 4
local MAX_ICONS = 14
local REASONS: { [string]: string } = {
	rate = "💨 Tir raté !",
	temps = "⌛ Trop longtemps dans le même corps !",
	sacre = "👑 Fin du règne : +1 couronne, cagnotte ×1,5 !",
	chute = "🕳 Tu es tombé !",
}

function EndCard.new(root: Frame)
	local card = Instance.new("TextButton")
	card.Text = ""
	card.AutoButtonColor = false
	card.AnchorPoint = Vector2.new(0.5, 0)
	card.Position = UDim2.new(0.5, 0, 0, 4)
	card.Size = UDim2.fromOffset(320, 164)
	card.BackgroundColor3 = Theme.panel
	card.Visible = false
	card.ZIndex = 5
	card.Parent = root
	Widgets.corner(card, 14)
	Widgets.stroke(card, Theme.gold, 3)
	local scale = Widgets.scale(card)

	local function line(y: number, height: number, size: number, color: Color3?): TextLabel
		return Widgets.label(card, { size = UDim2.new(1, -16, 0, height), position = UDim2.fromOffset(8, y), maxSize = size, color = color })
	end
	local reason = line(6, 24, 18)
	local souls = line(30, 40, 36, Theme.mint)
	local chain = line(72, 22, 18, Theme.gold)
	local icons = line(96, 30, 24)
	local hint = line(130, 26, 13, Theme.muted)

	local counter = Instance.new("NumberValue")
	counter.Changed:Connect(function(value)
		souls.Text = `👻 +{Format.number(value)} âmes`
	end)

	local token = 0
	local openedAt = 0
	local function close()
		token += 1
		card.Visible = false
	end
	card.Activated:Connect(close)

	return {
		close = close,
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
			reason.Text = REASONS[summary.reason] or "Série terminée"
			chain.Text = `{if summary.record then "🏆 NOUVEAU RECORD ! " else "Série : "}{summary.chain} maillon{if summary.chain > 1 then "s" else ""}`
			local row = {}
			for index, entry in summary.species do
				if index > MAX_ICONS then
					table.insert(row, "…")
					break
				end
				table.insert(row, (Icons.species[entry.species] or "👻") .. (Icons.marks[entry.variant] or ""))
			end
			icons.Text = table.concat(row, " ")
			hint.Text = if summary.newEntries > 0 then `📖 {summary.newEntries} nouveauté(s) dans l'album · touche pour fermer` else "Touche pour fermer"
			counter.Value = 0
			souls.Text = "👻 +0 âmes"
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
