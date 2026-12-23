--!strict
-- Panneau des 5 améliorations. Le serveur seul valide l'achat.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Config.Balance)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Icon3D = require(script.Parent.Icon3D)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)
local Window = require(script.Parent.Window)

local Upgrades = {}

local CARDS = { Theme.blue, Theme.violet, Color3.fromRGB(20, 165, 185), Color3.fromRGB(225, 60, 120), Color3.fromRGB(55, 160, 60) }

local function effect(id: string, level: number, max: number): string
	local after = if level >= max then level else level + 1
	local function step(before: string, afterText: string): string
		return if level >= max then before else `{before} → {afterText}`
	end
	if id == "portee" then
		return "Portée " .. step(`+{level * 8} %`, `+{after * 8} %`)
	elseif id == "vitesse" then
		return "Vitesse " .. step(`+{level * 8} %`, `+{after * 8} %`)
	elseif id == "duree" then
		return "Temps par corps " .. step(`+{Format.decimal(level * 0.6)} s`, `+{Format.decimal(after * 0.6)} s`)
	elseif id == "coeur" then
		return "Cœurs par série : " .. step(tostring(level), tostring(after))
	end
	return "Chance " .. step(`niveau {level}`, `niveau {after}`)
end

function Upgrades.new(window: Window.Window, buy: (Types.UpgradeId) -> (boolean, string), notify: (string, string) -> ())
	local state: Types.PlayerState? = nil
	local pending: string? = nil
	local rows = {}
	local prices: { Icon3D.Icon } = {} -- vignettes créées à la première ouverture
	local refresh: () -> ()

	for index, upgrade in Balance.Upgrades do
		local row = Widgets.frame(window.list, UDim2.new(1, -10, 0, 68), nil, Theme.card)
		row.LayoutOrder = index
		local color = CARDS[(index - 1) % #CARDS + 1]
		Widgets.gradient(row, color, color:Lerp(Theme.stroke, 0.45))
		Widgets.stroke(row, Theme.stroke, 3)
		local function line(y: number, height: number, size: number, color: Color3?): TextLabel
			return Widgets.label(row, { size = UDim2.new(1, -174, 0, height), position = UDim2.fromOffset(58, y), maxSize = size, color = color, alignX = Enum.TextXAlignment.Left })
		end
		local title = line(3, 22, 18)
		local info = line(25, 18, 13)
		info.Text = upgrade.info
		local next = line(44, 18, 14)
		Widgets.tint(next, Theme.gold)
		local button = Widgets.button(row, "", Theme.mintDark, UDim2.fromOffset(104, 50), UDim2.new(1, -110, 0, 8), function()
			if pending then
				return
			end
			pending = upgrade.id
			refresh()
			task.spawn(function()
				local ok, success, message = pcall(buy, upgrade.id)
				pending = nil
				if not ok then
					notify("alerte", "Achat impossible, réessaie.")
				elseif message ~= "" then
					notify(if success then "bien" else "alerte", message)
				end
				refresh()
			end)
		end)
		rows[index] = { upgrade = upgrade, title = title, next = next, button = button, frame = row }
	end

	function refresh()
		local souls = if state then state.souls else 0
		window.subtitle.Text = `Tu as {Format.number(souls)} âmes`
		for index, row in rows do
			local upgrade = row.upgrade
			local level = if state then state.upgrades[upgrade.id] or 0 else 0
			row.title.Text = `{upgrade.name}  ·  Niv. {level}/{upgrade.max}`
			row.next.Text = effect(upgrade.id, level, upgrade.max)
			local cost = Balance.Formulas.upgradeCost(upgrade.id, level)
			local short = pending ~= upgrade.id and cost ~= nil and souls < cost
			local priced = pending ~= upgrade.id and cost ~= nil
			if pending == upgrade.id then
				row.button.setText("…")
			elseif not cost then
				row.button.setText("✓ MAX")
			else
				row.button.setText(Format.number(cost))
			end
			-- Cadenas : pas assez d'âmes.
			local price = prices[index]
			if price then
				price.set(if short then "icone_cadenas" else "fantome", if short then "🔒" else "👻")
				price.setVisible(priced)
			end
			row.button.label.Position = UDim2.fromOffset(if priced then 28 else 5, 3)
			row.button.label.Size = UDim2.new(1, if priced then -31 else -10, 1, -6)
			row.button.setEnabled(state ~= nil and pending == nil and cost ~= nil and souls >= cost)
		end
	end
	refresh()

	window.onFirstOpen(function()
		for index, row in rows do
			local look = Icons.upgrades[row.upgrade.id]
			Icon3D.new(row.frame, look.model, { size = UDim2.fromOffset(48, 48), position = UDim2.fromOffset(5, 9), emoji = look.emoji })
			prices[index] = Icon3D.new(row.button.face, "fantome", { size = UDim2.fromOffset(24, 24), position = UDim2.new(0, 3, 0.5, -12), emoji = "👻" })
		end
		refresh()
	end)

	return {
		setState = function(value: Types.PlayerState)
			state = value
			refresh()
		end,
	}
end

return Upgrades
