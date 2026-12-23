--!strict
-- Retour immédiat après un tir : « +24 », variante, échange, raté.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animals = require(ReplicatedStorage.Config.Animals)
local Balance = require(ReplicatedStorage.Config.Balance)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Icons = require(script.Parent.Icons)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local Popups = {}

local PARTNER_DISTANCE = 20

-- ShotResult ne nomme pas le partenaire : on prend le joueur en série le plus proche de l'impact.
local function partnerName(position: Vector3): string?
	local best, bestDistance = nil, PARTNER_DISTANCE
	for _, other in Players:GetPlayers() do
		local character = other.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if other ~= Players.LocalPlayer and other:GetAttribute("InRun") == true and root and root:IsA("BasePart") then
			local distance = (root.Position - position).Magnitude
			if distance < bestDistance then
				best, bestDistance = other.DisplayName, distance
			end
		end
	end
	return best
end

function Popups.new(root: Frame)
	local live: TextLabel? = nil

	local function show(text: string, color: Color3)
		if live then
			live:Destroy()
		end
		local label = Widgets.label(root, {
			text = text, color = color, maxSize = 30,
			size = UDim2.fromOffset(340, 64), position = UDim2.fromScale(0.5, 0.38), anchor = Vector2.new(0.5, 0.5),
		})
		live = label
		Widgets.pop(Widgets.scale(label), 1.6)
		local info = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.8)
		TweenService:Create(label, info, { Position = UDim2.fromScale(0.5, 0.3), TextTransparency = 1 }):Play()
		local outline = label:FindFirstChildOfClass("UIStroke")
		if outline then
			TweenService:Create(outline, info, { Transparency = 1 }):Play()
		end
		task.delay(1.2, function()
			label:Destroy()
		end)
	end

	return {
		result = function(result: Types.ShotResult)
			local gain = if result.gain then `+{Format.number(result.gain)}` else ""
			if result.result == "rate" then
				show("💨 Raté !", Theme.muted)
			elseif result.result == "tropfort" then
				show("🔒 Trop fort !", Theme.red)
			elseif result.result == "echange" then
				local other = partnerName(result.position)
				show(`🔄 {if other then `Échange avec {other} !` else "Échange de corps !"}\n{gain}`, Theme.gold)
			else
				local variant = result.variant or "normal"
				local species = if result.species then Animals.ById[result.species] else nil
				local text = gain
				if variant ~= "normal" and species then
					text ..= `\n{Icons.marks[variant]} {species.name} {Balance.VariantById[variant].name} !`
				end
				show(text, if variant == "normal" then Theme.mint else Icons.variants[variant])
			end
		end,
	}
end

return Popups
