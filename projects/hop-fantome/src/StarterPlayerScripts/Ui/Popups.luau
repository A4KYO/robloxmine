--!strict
-- Retour immédiat après un tir : « +24 », variante, échange, raté.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Icon3D = require(script.Parent.Icon3D)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Popups = {}

local function partnerName(userId: number?): string?
	local partner = if userId then Players:GetPlayerByUserId(userId) else nil
	return if partner then partner.DisplayName else nil
end

function Popups.new(root: Frame)
	local live: TextLabel? = nil
	-- Une seule icône réutilisée sous le texte, pour ne pas monter sur le bandeau du haut.
	local icon = Icon3D.new(root, "fantome", { size = UDim2.fromOffset(44, 44), anchor = Vector2.new(0.5, 0), emoji = "👻" })
	icon.setVisible(false)

	local function show(text: string, color: Color3, model: string?, emoji: string?)
		if live then
			live:Destroy()
		end
		local label = Widgets.label(root, {
			text = text, maxSize = 34,
			size = UDim2.fromOffset(340, 64), position = UDim2.fromScale(0.5, 0.44), anchor = Vector2.new(0.5, 0.5),
		})
		Widgets.tint(label, color)
		live = label
		icon.setVisible(model ~= nil)
		if model then
			icon.set(model, emoji)
			icon.fade(nil)
			icon.instance.Position = UDim2.new(0.5, 0, 0.44, 32)
		end
		Widgets.pop(Widgets.scale(label), 1.6)
		local info = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.8)
		TweenService:Create(label, info, { Position = UDim2.fromScale(0.5, 0.4), TextTransparency = 1 }):Play()
		local outline = label:FindFirstChildOfClass("UIStroke")
		if outline then
			TweenService:Create(outline, info, { Transparency = 1 }):Play()
		end
		if model then
			icon.fade(info)
			TweenService:Create(icon.instance, info, { Position = UDim2.new(0.5, 0, 0.4, 32) }):Play()
		end
		task.delay(1.2, function()
			if live == label then
				live = nil
				icon.setVisible(false)
			end
			label:Destroy()
		end)
	end

	return {
		-- Réserve de ma base vidée.
		collected = function(amount: number)
			show(`+{Format.number(amount)} âmes`, Theme.cyan, "fantome", "👻")
		end,
		result = function(result: Types.ShotResult)
			local gain = if result.gain then `+{Format.number(result.gain)}` else ""
			if result.result == "rate" then
				show("Raté !", Theme.muted, "icone_cible", "💨")
			elseif result.result == "tropfort" then
				show("Trop fort !", Theme.red, "icone_cadenas", "🔒")
			elseif result.result == "devore" then
				local count = result.count or 1
				show(if count > 1 then `{gain}\n{count} animaux d'un coup !` else gain, Theme.gold, "icone_eclair", "🔥")
			elseif result.result == "echange" then
				local other = partnerName(result.partnerId)
				show(`{if other then `Échange avec {other} !` else "Échange de corps !"}\n{gain}`, Theme.gold, "fantome", "🔄")
			else
				local variant = result.variant or "normal"
				local species = if result.species then Animals.ById[result.species] else nil
				local text = gain
				if variant ~= "normal" and species then
					text ..= `\n{species.name} {Balance.VariantById[variant].name} !`
				end
				show(text, if variant == "normal" then Theme.mint else Icons.variants[variant], Icons.markModels[variant], Icons.marks[variant])
			end
		end,
	}
end

return Popups
