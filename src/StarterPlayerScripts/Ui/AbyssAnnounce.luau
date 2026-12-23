--!strict
-- Grande annonce d'étage et compte à rebours du portail.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local AbyssCinema = require(script.Parent.AbyssCinema)
local Motion = require(script.Parent.Motion)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local AbyssAnnounce = {}

export type AbyssAnnounce = {
	floor: (floor: number, name: string, goal: string, boss: boolean) -> (),
	portal: () -> (),
}

local function onPortal(portal: BasePart): boolean
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not root:IsA("BasePart") then
		return false
	end
	local offset = portal.CFrame:PointToObjectSpace(root.Position)
	-- Marge large : le portail peut être un cylindre couché.
	local half = math.max(portal.Size.X, portal.Size.Y, portal.Size.Z) / 2 + 1
	return math.abs(offset.X) <= half and math.abs(offset.Y) <= half and math.abs(offset.Z) <= half
end

function AbyssAnnounce.new(root: Frame): AbyssAnnounce
	local banner = Widgets.frame(root, UDim2.fromOffset(360, 82), UDim2.fromScale(0.5, 0.38), Theme.panel)
	banner.AnchorPoint = Vector2.new(0.5, 0.5)
	banner.Visible = false
	banner:SetAttribute("Traversant", true)
	local stroke = Widgets.stroke(banner, Theme.gold, 4)
	local title = Widgets.label(banner, { size = UDim2.new(1, -12, 0, 44), position = UDim2.fromOffset(6, 4), maxSize = 38 })
	local subtitle = Widgets.label(banner, { size = UDim2.new(1, -12, 0, 26), position = UDim2.fromOffset(6, 50), maxSize = 20 })

	local countdown = Widgets.label(root, {
		size = UDim2.fromOffset(280, 46),
		position = UDim2.fromScale(0.5, 0.3),
		anchor = Vector2.new(0.5, 0.5),
		color = Theme.gold,
		maxSize = 22,
	})
	countdown.BackgroundTransparency = 0.1
	countdown.BackgroundColor3 = Theme.panel
	countdown.Visible = false
	countdown:SetAttribute("Traversant", true)
	Widgets.corner(countdown)
	Widgets.stroke(countdown, Theme.purple, 3)

	local cinema = AbyssCinema.new(Players.LocalPlayer:WaitForChild("PlayerGui"))
	local shown = 0
	local lastCount = 0

	return {
		floor = function(floor: number, name: string, goal: string, boss: boolean)
			shown += 1
			local mine = shown
			title.Text = if boss then Abyss.Monsters.roi.name else `Étage {floor}`
			subtitle.Text = if boss then `BOSS · Étage {floor} : {goal}` else `{name} : {goal}`
			banner.BackgroundColor3 = if boss then Theme.red else Theme.panel
			stroke.Color = Theme.gold
			-- Le boss occupe le centre : son nom s'affiche en bas.
			banner.Position = UDim2.fromScale(0.5, if boss then 0.79 else 0.38)
			banner.Size = UDim2.fromOffset(360, if boss then 60 else 82)
			title.Size = UDim2.new(1, -12, 0, if boss then 34 else 44)
			title.Position = UDim2.fromOffset(6, if boss then 2 else 4)
			subtitle.Size = UDim2.new(1, -12, 0, if boss then 20 else 26)
			subtitle.Position = UDim2.fromOffset(6, if boss then 37 else 50)
			banner.Visible = true
			if boss then
				cinema.boss()
			else
				cinema.floor()
			end
			-- Le nom ou le numéro claque depuis très grand.
			Motion.pop(banner, if boss then 2.6 else 2, if boss then 0.45 else 0.3)
			task.delay(if boss then 2.4 else 1.6, function()
				if mine == shown then
					banner.Visible = false
				end
			end)
		end,
		portal = function()
			local island = Workspace:FindFirstChild("IleMiniere")
			local portal = island and island:FindFirstChild("Portail")
			local visible = false
			if portal and portal:IsA("BasePart") and Players.LocalPlayer:GetAttribute("InAbyss") ~= true then
				local seconds = portal:GetAttribute("Countdown")
				if type(seconds) == "number" and seconds > 0 and onPortal(portal) then
					local waiting = portal:GetAttribute("Waiting")
					local players = if type(waiting) == "number" then waiting else 1
					if math.ceil(seconds) ~= lastCount then
						lastCount = math.ceil(seconds)
						Motion.pulse(countdown, 0.15)
					end
					countdown.Text = `Départ dans {math.ceil(seconds)} s · {players} joueur{if players > 1 then "s" else ""}`
					visible = true
				end
			end
			countdown.Visible = visible
		end,
	}
end

return AbyssAnnounce
