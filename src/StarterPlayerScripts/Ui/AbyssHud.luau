--!strict
-- Affichage pendant l'expédition : butin, étage, boss, vie et améliorations.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local AbyssHud = {}

local SHORT: { [string]: string } = {
	force = "Force",
	rapidite = "Cadence",
	vitesse = "Bottes",
	coeur = "Cœur",
	critique = "Critique",
	vampire = "Vampire",
	explosion = "Dynamite",
	foudre = "Foudre",
	bouclier = "Bouclier",
	butin = "Aimant",
}

export type AbyssHud = {
	update: (state: Types.AbyssState) -> (),
	step: (health: number, maxHealth: number, boss: number?, bossName: string) -> (),
}

local function panel(parent: Instance, size: UDim2, position: UDim2, stroke: Color3): Frame
	local frame = Widgets.frame(parent, size, position, Theme.panel)
	frame.BackgroundTransparency = 0.1
	Widgets.stroke(frame, stroke, 3)
	return frame
end

local function line(parent: Instance, y: number, height: number, color: Color3, maxSize: number): TextLabel
	return Widgets.label(parent, {
		size = UDim2.new(1, -8, 0, height),
		position = UDim2.fromOffset(4, y),
		color = color,
		maxSize = maxSize,
	})
end

-- Barre remplie avec texte centré.
local function bar(frame: Frame, color: Color3): (Frame, TextLabel)
	local fill = Widgets.frame(frame, UDim2.fromScale(1, 1), nil, color)
	Widgets.gradient(fill, true)
	local text = line(frame, 3, frame.Size.Y.Offset - 6, Theme.text, 18)
	text.ZIndex = 2
	return fill, text
end

function AbyssHud.new(root: Frame): AbyssHud
	local pot = panel(root, UDim2.fromOffset(128, 48), UDim2.fromOffset(8, 4), Theme.gold)
	line(pot, 2, 14, Theme.muted, 13).Text = "Butin"
	local potText = line(pot, 16, 30, Theme.gold, 26)
	local potScale = Instance.new("UIScale")
	potScale.Parent = pot

	local top = panel(root, UDim2.fromOffset(250, 48), UDim2.new(0.5, -125, 0, 4), Theme.stroke)
	local title = line(top, 3, 22, Theme.text, 19)
	local goal = line(top, 26, 18, Theme.muted, 15)

	local bossFrame = panel(root, UDim2.fromOffset(240, 24), UDim2.new(0.5, -120, 0, 58), Theme.stroke)
	local bossFill, bossText = bar(bossFrame, Theme.purple)

	local healthFrame = panel(root, UDim2.fromOffset(220, 30), UDim2.new(0.5, -110, 1, -36), Theme.stroke)
	local healthFill, healthText = bar(healthFrame, Theme.green)

	local chips = Widgets.frame(root, UDim2.fromOffset(150, 120), UDim2.fromOffset(8, 58))
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(72, 20)
	grid.CellPadding = UDim2.fromOffset(3, 3)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = chips

	local labels: { [string]: TextLabel } = {}
	for order, perk in Abyss.Perks do
		local chip = Widgets.label(chips, { size = UDim2.fromOffset(72, 20), maxSize = 13 })
		chip.BackgroundTransparency = 0.1
		chip.BackgroundColor3 = Theme.purple
		chip.LayoutOrder = order
		chip.Visible = false
		Widgets.corner(chip, 8)
		Widgets.stroke(chip, Theme.stroke, 2)
		labels[perk.id] = chip
	end

	local current: Types.AbyssState? = nil
	local lastPot = 0
	local lastHealth = -1

	return {
		update = function(state: Types.AbyssState)
			current = state
			potText.Text = Format.compact(state.pot)
			if state.pot > lastPot then
				potScale.Scale = 1.3
				TweenService:Create(potScale, TweenInfo.new(0.45, Enum.EasingStyle.Bounce), { Scale = 1 }):Play()
			end
			lastPot = state.pot
			for id, chip in labels do
				local level = state.perks[id] or 0
				chip.Visible = level > 0
				chip.Text = `{SHORT[id] or id} {level}`
			end
		end,
		step = function(health: number, maxHealth: number, boss: number?, bossName: string)
			local state = current
			if not state then
				return
			end
			local name, objective = "Boss", "Bats le Roi Golem"
			for _, room in Abyss.Rooms do
				if room.id == state.room then
					name, objective = room.name, room.goal
				end
			end
			title.Text = `Étage {state.floor} · {name}`
			local left = math.max(0, math.ceil(state.endsAt - Workspace:GetServerTimeNow()))
			if state.phase == "choice" then
				goal.Text = "Étage terminé !"
			elseif state.room == "tresor" then
				goal.Text = `{left} s · coffres : {state.remaining}`
			elseif state.endsAt > 0 then
				goal.Text = `{objective} : {left} s`
			else
				goal.Text = `{objective} · restants : {state.remaining}`
			end

			local ratio = math.clamp(health / math.max(1, maxHealth), 0, 1)
			healthFill.Visible = ratio > 0
			healthFill.Size = UDim2.fromScale(ratio, 1)
			healthFill.BackgroundColor3 = if ratio > 0.35 then Theme.green else Theme.red
			healthText.Text = `PV {math.ceil(health)} / {math.floor(maxHealth)}`
			if health < lastHealth - 2 then
				healthText.TextColor3 = Theme.gold
				task.delay(0.25, function()
					healthText.TextColor3 = Theme.text
				end)
			end
			lastHealth = health

			bossFrame.Visible = boss ~= nil and state.phase == "play"
			if boss then
				bossFill.Visible = boss > 0
				bossFill.Size = UDim2.fromScale(boss, 1)
				bossText.Text = bossName
			end
		end,
	}
end

return AbyssHud
