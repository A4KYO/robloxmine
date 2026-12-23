--!strict
-- Affichage pendant l'expédition : butin, étage, boss, vie et améliorations.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Motion = require(script.Parent.Motion)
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
	cinematic: (on: boolean) -> (),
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

-- Barre avec traînée blanche et texte centré.
local function bar(frame: Frame, color: Color3): (Motion.Bar, TextLabel)
	local fill = Motion.bar(frame, color)
	local text = line(frame, 3, frame.Size.Y.Offset - 6, Theme.text, 18)
	text.ZIndex = 3
	return fill, text
end

function AbyssHud.new(root: Frame): AbyssHud
	local pot = panel(root, UDim2.fromOffset(128, 48), UDim2.fromOffset(8, 4), Theme.gold)
	line(pot, 2, 14, Theme.muted, 13).Text = "Butin"
	local potText = line(pot, 16, 30, Theme.gold, 26)

	local top = panel(root, UDim2.fromOffset(250, 48), UDim2.new(0.5, -125, 0, 4), Theme.stroke)
	local title = line(top, 3, 22, Theme.text, 19)
	local goal = line(top, 26, 18, Theme.muted, 15)

	local bossFrame = panel(root, UDim2.fromOffset(250, 26), UDim2.new(0.5, -125, 0, 4), Theme.stroke)
	local bossFill, bossText = bar(bossFrame, Theme.purple)

	local healthFrame = panel(root, UDim2.fromOffset(220, 30), UDim2.new(0.5, -110, 1, -36), Theme.stroke)
	local healthFill, healthText = bar(healthFrame, Theme.green)
	local healthStroke = healthFrame:FindFirstChildOfClass("UIStroke") :: UIStroke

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
	local lastFloor = 0
	local levels: { [string]: number } = {}
	local bossShown = false
	local filling = 0
	local hidden = false

	return {
		-- Seule la vie reste pendant le plan sur le boss.
		cinematic = function(on: boolean)
			hidden = on
			pot.Visible, top.Visible, chips.Visible = not on, not on, not on
			if on then
				bossFrame.Visible = false
			end
		end,
		update = function(state: Types.AbyssState)
			current = state
			if state.pot > lastPot then
				-- Le butin défile et rebondit.
				Motion.count(potText, lastPot, state.pot, 0.6, Format.compact)
				Motion.pop(pot, 1.35, 0.4)
			elseif state.pot < lastPot then
				Motion.count(potText, state.pot, state.pot, 0, Format.compact)
			elseif potText.Text == "" then
				potText.Text = Format.compact(state.pot)
			end
			lastPot = state.pot
			if state.floor ~= lastFloor then
				lastFloor = state.floor
				Motion.pulse(top, 0.2)
			end
			for id, chip in labels do
				local level = state.perks[id] or 0
				chip.Visible = level > 0
				chip.Text = `{SHORT[id] or id} {level}`
				-- Les pouvoirs montés brillent en or.
				chip.TextColor3 = if level >= 3 then Theme.gold else Theme.text
				if level > (levels[id] or 0) then
					Motion.pop(chip, 1.8, 0.4)
				end
				levels[id] = level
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
			-- Roi vaincu avant ses blobs : il reste la salle à vider.
			if state.room == "boss" and boss == nil then
				objective = "Bats les derniers monstres"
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
			healthFill.set(ratio)
			healthFill.color(if ratio > 0.35 then Theme.green else Theme.red)
			healthStroke.Color = if ratio > 0 and ratio <= 0.35 and os.clock() % 0.6 < 0.3 then Theme.red else Theme.stroke
			healthText.Text = `PV {math.ceil(health)} / {math.floor(maxHealth)}`
			if health < lastHealth - 2 then
				healthText.TextColor3 = Theme.gold
				Motion.pulse(healthFrame, 0.12)
				task.delay(0.25, function()
					healthText.TextColor3 = Theme.text
				end)
			end
			lastHealth = health

			local visible = not hidden and boss ~= nil and state.phase == "play"
			-- La barre du boss remplace l'encart d'étage : son visage reste visible.
			bossFrame.Visible = visible
			top.Visible = not hidden and not visible
			if not visible then
				bossShown = false
			elseif boss then
				bossText.Text = `Étage {state.floor} · {bossName}`
				if not bossShown then
					-- La barre du boss se remplit à son entrée.
					bossShown = true
					filling = os.clock() + 0.9
					bossFill.fill(boss, 0.9)
					Motion.pop(bossFrame, 1.5, 0.4)
				elseif os.clock() >= filling then
					bossFill.set(boss)
				end
			end
		end,
	}
end

return AbyssHud
