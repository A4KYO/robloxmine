--!strict
-- Panneau des 5 améliorations. Le serveur seul valide l'achat.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Config.Balance)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)
local Window = require(script.Parent.Window)

local Upgrades = {}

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
	local refresh: () -> ()

	for index, upgrade in Balance.Upgrades do
		local row = Widgets.frame(window.list, UDim2.new(1, -10, 0, 66), nil, Theme.card)
		row.LayoutOrder = index
		local function line(y: number, height: number, size: number, color: Color3?): TextLabel
			return Widgets.label(row, { size = UDim2.new(1, -124, 0, height), position = UDim2.fromOffset(8, y), maxSize = size, color = color, alignX = Enum.TextXAlignment.Left })
		end
		local title = line(3, 22, 18)
		local info = line(25, 18, 13, Theme.muted)
		info.Text = upgrade.info
		local next = line(44, 18, 14, Theme.mint)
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
		rows[index] = { upgrade = upgrade, title = title, next = next, button = button }
	end

	function refresh()
		local souls = if state then state.souls else 0
		window.subtitle.Text = `👻 {Format.number(souls)} âmes`
		for _, row in rows do
			local upgrade = row.upgrade
			local level = if state then state.upgrades[upgrade.id] or 0 else 0
			row.title.Text = `{upgrade.name}  ·  Niv. {level}/{upgrade.max}`
			row.next.Text = effect(upgrade.id, level, upgrade.max)
			local cost = Balance.Formulas.upgradeCost(upgrade.id, level)
			if pending == upgrade.id then
				row.button.setText("⏳ …")
			elseif not cost then
				row.button.setText("✓ MAX")
			else
				row.button.setText(`{if souls >= cost then "" else "🔒 "}👻 {Format.number(cost)}`)
			end
			row.button.setEnabled(state ~= nil and pending == nil and cost ~= nil and souls >= cost)
		end
	end
	refresh()

	return {
		setState = function(value: Types.PlayerState)
			state = value
			refresh()
		end,
	}
end

return Upgrades
