--!strict
-- Boutique : prochaine pioche et prochain sac.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Economy = require(ReplicatedStorage.Config.Economy)
local Images = require(ReplicatedStorage.Config.Images)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Panel = require(script.Parent.Panel)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Shop = {}

type Card = { update: (tier: number, coins: number, busy: boolean) -> (), button: TextButton }
type Info = { name: string, price: number, stats: string }

local function pickaxeInfo(tier: number): Info?
	local item = Economy.Pickaxes[tier]
	if not item then
		return nil
	end
	local stats = `Dégâts {item.damage} · 1 coup / {Format.decimal(item.cooldown)} s`
	for _, crystal in Economy.Crystals do
		if crystal.tier == tier and tier > 1 then
			stats ..= `\nDébloque : {crystal.name}`
		end
	end
	return { name = item.name, price = item.price, stats = stats }
end

local function backpackInfo(tier: number): Info?
	local item = Economy.Backpacks[tier]
	if not item then
		return nil
	end
	return { name = item.name, price = item.price, stats = `Capacité : {item.capacity} cristaux` }
end

local function card(
	parent: Instance,
	title: string,
	icon: string,
	position: UDim2,
	getInfo: (number) -> Info?,
	maxTier: number,
	onBuy: () -> ()
): Card
	local frame = Widgets.frame(parent, UDim2.new(0.5, -8, 0, 188), position, Theme.card)
	Widgets.stroke(frame, Theme.stroke, 3)
	local image = Widgets.icon(frame, icon, UDim2.fromOffset(40, 40), UDim2.fromOffset(6, 3))
	local function line(y: number, height: number, color: Color3, maxSize: number, left: number?): TextLabel
		local x = left or 8
		return Widgets.label(frame, {
			size = UDim2.new(1, -x - 8, 0, height),
			position = UDim2.fromOffset(x, y),
			color = color,
			maxSize = maxSize,
		})
	end
	local headX = if image then 50 else 8
	local heading = line(4, 20, Theme.gold, 18, headX)
	local currentName = line(25, 17, Theme.text, 15, headX)
	local currentStats = line(44, 28, Theme.muted, 13)
	local nextName = line(75, 18, Theme.text, 16)
	local nextStats = line(93, 28, Theme.muted, 14)
	local price = line(121, 16, Theme.gold, 15)
	local button =
		Widgets.button(frame, "", Theme.green, UDim2.new(1, -16, 0, 46), UDim2.fromOffset(8, 138), onBuy)

	return {
		button = button.instance,
		update = function(tier: number, coins: number, busy: boolean)
			local owned = getInfo(tier)
			local upgrade = getInfo(tier + 1)
			heading.Text = `{title} · palier {tier}/{maxTier}`
			if owned then
				currentName.Text = `✓ Actuel : {owned.name}`
				currentStats.Text = owned.stats
			end
			if not upgrade then
				nextName.Text = "Niveau maximum atteint ★"
				nextStats.Text = "Tu possèdes le meilleur équipement."
				price.Text = ""
				button.setText("✓ Maximum")
				button.setEnabled(false)
				return
			end
			nextName.Text = `Suivant : {upgrade.name}`
			nextStats.Text = upgrade.stats
			price.Text = `Prix : {Format.compact(upgrade.price)} pièces`
			local missing = upgrade.price - coins
			if busy then
				button.setText("Patiente…")
			elseif missing > 0 then
				button.setText(`Il manque {Format.compact(math.ceil(missing))} pièces`)
			else
				button.setText("Acheter")
			end
			button.setEnabled(not busy and missing <= 0)
		end,
	}
end

export type Shop = {
	open: () -> (),
	update: (state: Types.PlayerState, busy: boolean) -> (),
}

function Shop.new(root: Frame, run: (Types.ActionName) -> ()): Shop
	local panel = Panel.new(root, "Boutique", 192)
	local pickaxe = card(panel.body, "Pioche", Images.pioche, UDim2.fromOffset(3, 2), pickaxeInfo, #Economy.Pickaxes, function()
		run("BuyPickaxe")
	end)
	local backpack = card(panel.body, "Sac", Images.sac, UDim2.new(0.5, 3, 0, 2), backpackInfo, #Economy.Backpacks, function()
		run("BuyBackpack")
	end)

	return {
		open = function()
			panel.open(pickaxe.button)
		end,
		update = function(state: Types.PlayerState, busy: boolean)
			pickaxe.update(state.pickaxe, state.coins, busy)
			backpack.update(state.backpack, state.coins, busy)
		end,
	}
end

return Shop
