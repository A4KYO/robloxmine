--!strict
-- Affichage permanent : pièces, multiplicateur, sac, objectif et boutons de menu.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Economy = require(ReplicatedStorage.Config.Economy)
local Images = require(ReplicatedStorage.Config.Images)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Goal = require(script.Parent.Goal)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local HudView = {}

export type Callbacks = {
	shop: () -> (),
	rebirth: () -> (),
	daily: () -> (),
	relics: () -> (),
	abyss: () -> (),
	multiplierInfo: (text: string) -> (),
}

export type HudView = {
	update: (state: Types.PlayerState) -> (),
}

local function catalog(): Goal.Catalog
	local result: Goal.Catalog = { buildings = {}, pickaxes = {}, backpacks = {}, crystalValues = {} }
	for _, item in Economy.Buildings do
		table.insert(result.buildings, { name = item.name, price = item.price })
	end
	for _, item in Economy.Pickaxes do
		table.insert(result.pickaxes, { name = item.name, price = item.price })
	end
	for _, item in Economy.Backpacks do
		table.insert(result.backpacks, { name = item.name, price = item.price })
	end
	for _, crystal in Economy.Crystals do
		result.crystalValues[crystal.id] = crystal.value
	end
	return result
end

local function percent(value: number): number
	return math.floor(value * 100 + 0.5)
end

function HudView.new(root: Frame, callbacks: Callbacks): HudView
	local items = catalog()

	-- En haut à gauche : pièces et multiplicateur.
	local wallet = Widgets.frame(root, UDim2.fromOffset(148, 52), UDim2.fromOffset(8, 4), Theme.panel)
	Widgets.stroke(wallet, Theme.gold, 3)
	local coinIcon = Widgets.icon(wallet, Images.piece, UDim2.fromOffset(38, 38), UDim2.fromOffset(4, 7))
	local left = if coinIcon then 44 else 6
	local coins = Widgets.label(wallet, {
		size = UDim2.new(1, -left - 6, 0, 30),
		position = UDim2.fromOffset(left, 2),
		color = Theme.gold,
		maxSize = 26,
	})
	local income = Widgets.label(wallet, {
		size = UDim2.new(1, -left - 6, 0, 17),
		position = UDim2.fromOffset(left, 32),
		color = Theme.muted,
		maxSize = 14,
	})

	local multiplierText = ""
	local multiplier = Widgets.button(root, "", Theme.purple, UDim2.fromOffset(148, 44), UDim2.fromOffset(8, 62), function()
		callbacks.multiplierInfo(multiplierText)
	end)

	local saveNote = Widgets.label(root, {
		text = "! Sauvegarde désactivée",
		size = UDim2.fromOffset(148, 20),
		position = UDim2.fromOffset(8, 164),
		color = Theme.gold,
		maxSize = 13,
	})
	saveNote.Visible = false

	-- Sous le multiplicateur : l'entrée du Gouffre, bien visible, et les reliques.
	local abyss = Widgets.button(root, "Gouffre", Theme.red, UDim2.fromOffset(90, 48), UDim2.fromOffset(8, 112), callbacks.abyss)
	local abyssStroke = abyss.instance:FindFirstChildOfClass("UIStroke")
	if abyssStroke then
		abyssStroke.Color = Theme.gold
	end
	Widgets.button(root, "Reliques", Theme.purple, UDim2.fromOffset(54, 48), UDim2.fromOffset(102, 112), callbacks.relics)

	-- En haut au centre : menus (à l'écart du classement à droite).
	local menu = Widgets.frame(root, UDim2.fromOffset(248, 60), UDim2.new(0.5, 0, 0, 4))
	menu.AnchorPoint = Vector2.new(0.5, 0)
	local function menuButton(text: string, color: Color3, x: number, width: number, icon: string, action: () -> ())
		return Widgets.button(menu, text, color, UDim2.fromOffset(width, 60), UDim2.fromOffset(x, 0), action, icon)
	end
	menuButton("Boutique", Theme.blue, 0, 72, Images.boutique, callbacks.shop)
	menuButton("Renaissance", Theme.purple, 76, 86, Images.renaissance, callbacks.rebirth)
	local daily = menuButton("Récompense", Theme.green, 166, 82, Images.cadeau, callbacks.daily)
	local badge = Widgets.label(menu, {
		text = "!",
		size = UDim2.fromOffset(20, 20),
		position = UDim2.fromOffset(234, -4),
		maxSize = 16,
	})
	badge.BackgroundTransparency = 0
	badge.BackgroundColor3 = Theme.red
	badge.ZIndex = 4
	Widgets.corner(badge, 10)
	Widgets.stroke(badge, Theme.text, 2)
	badge.Visible = false

	-- En bas au centre : objectif et sac, entre le joystick et le bouton de saut.
	local bottom = Widgets.frame(root, UDim2.new(1, -300, 0, 78), UDim2.new(0.5, 0, 1, -6))
	bottom.AnchorPoint = Vector2.new(0.5, 1)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(420, 78)
	limit.Parent = bottom

	local goal = Widgets.label(bottom, { size = UDim2.new(1, 0, 0, 38), maxSize = 18 })
	goal.BackgroundTransparency = 0.15
	goal.BackgroundColor3 = Theme.panel
	Widgets.corner(goal)
	Widgets.stroke(goal, Theme.stroke, 3)

	local bagIcon = Widgets.icon(bottom, Images.sac, UDim2.fromOffset(40, 40), UDim2.fromOffset(0, 39))
	local barX = if bagIcon then 44 else 0
	local bar = Widgets.frame(bottom, UDim2.new(1, -barX, 0, 34), UDim2.fromOffset(barX, 44), Theme.panel)
	local barStroke = Widgets.stroke(bar, Theme.stroke, 3)
	local fill = Widgets.frame(bar, UDim2.fromScale(0, 1), nil, Theme.blue)
	Widgets.gradient(fill, true)
	local bagText = Widgets.label(bar, {
		size = UDim2.new(1, -12, 1, -6),
		position = UDim2.fromOffset(6, 3),
		maxSize = 18,
	})
	bagText.ZIndex = 2
	local barScale = Instance.new("UIScale")
	barScale.Parent = bar

	local wasFull = false

	return {
		update = function(state: Types.PlayerState)
			-- Avec l'icône pièce, le mot « pièces » est inutile.
			coins.Text = if coinIcon then Format.compact(state.coins) else `{Format.compact(state.coins)} pièces`
			income.Text = `+{Format.rate(state.incomePerSecond)} /s sur ton île`
			multiplier.setText(`Gains {Format.multiplier(state.multiplier)} · Amis : {state.friends}`)
			local social = math.min(state.friends * Economy.Social.bonusPerFriend, Economy.Social.maxBonus)
			multiplierText = `Gains {Format.multiplier(state.multiplier)} : +{percent(state.rebirths * Economy.Rebirth.bonusPerRebirth)} % (Renaissances), +{percent(social)} % (amis : +{percent(Economy.Social.bonusPerFriend)} % chacun, max +{percent(Economy.Social.maxBonus)} %)`
			saveNote.Visible = not state.saveEnabled
			badge.Visible = state.dailyAvailable
			daily.setText(if state.dailyAvailable then "Cadeau !" else "Récompense")

			local full = state.bagCount >= state.bagCapacity
			local ratio = math.clamp(state.bagCount / math.max(1, state.bagCapacity), 0, 1)
			fill.Visible = ratio > 0
			fill.Size = UDim2.fromScale(ratio, 1)
			fill.BackgroundColor3 = if full then Theme.red else Theme.blue
			barStroke.Color = if full then Theme.gold else Theme.stroke
			barStroke.Thickness = if full then 4 else 3
			bagText.Text = if full
				then `Sac plein, va vendre ! {state.bagCount}/{state.bagCapacity}`
				else `Sac {state.bagCount}/{state.bagCapacity}`
			if full and not wasFull then
				barScale.Scale = 1.15
				TweenService:Create(barScale, TweenInfo.new(0.4, Enum.EasingStyle.Bounce), { Scale = 1 }):Play()
			end
			wasFull = full

			goal.Text = "Objectif : " .. Goal.select(state :: any, items).text -- depthRecord est optionnel pour Goal
		end,
	}
end

return HudView
