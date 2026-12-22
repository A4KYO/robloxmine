--!strict
-- Entre deux étages : une amélioration sur trois, puis Remonter ou Descendre.

local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Types = require(ReplicatedStorage.Shared.Types)
local Format = require(script.Parent.Format)
local Theme = require(script.Parent.Theme)
local Widgets = require(script.Parent.Widgets)

local AbyssChoice = {}

local ARM = 0.4 -- évite de choisir par accident en finissant le combat
local KEYS = { [Enum.KeyCode.One] = 1, [Enum.KeyCode.Two] = 2, [Enum.KeyCode.Three] = 3 }

export type AbyssChoice = {
	update: (state: Types.AbyssState?, keep: number) -> (),
	step: () -> (),
}

local function text(parent: Instance, y: number, height: number, color: Color3, maxSize: number): TextLabel
	local label = Widgets.label(parent, {
		size = UDim2.new(1, -12, 0, height),
		position = UDim2.fromOffset(6, y),
		color = color,
		maxSize = maxSize,
	})
	label.ZIndex = 3
	return label
end

function AbyssChoice.new(root: Frame, send: (choice: string, index: number?) -> ()): AbyssChoice
	-- Le voile absorbe les clics : on ne frappe pas à travers.
	local veil = Instance.new("TextButton")
	veil.Size = UDim2.fromScale(1, 1)
	veil.BackgroundColor3 = Color3.new(0, 0, 0)
	veil.BackgroundTransparency = 0.5
	veil.BorderSizePixel = 0
	veil.Text = ""
	veil.AutoButtonColor = false
	veil.Selectable = false
	veil.Visible = false
	veil.Parent = root

	local box = Widgets.frame(veil, UDim2.new(1, -16, 0, 236), UDim2.fromScale(0.5, 0.5))
	box.AnchorPoint = Vector2.new(0.5, 0.5)
	box.SelectionGroup = true
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(540, 236)
	limit.Parent = box

	local title = text(box, 0, 30, Theme.gold, 26)
	local timer = text(box, 214, 20, Theme.muted, 17)

	local state: Types.AbyssState? = nil
	local step = ""
	local openedAt = 0
	local sentAt = -10

	-- Vrai une seule fois par étape (le serveur peut refuser : on réessaie après 1 s).
	local function choose(choice: string, index: number?)
		local now = os.clock()
		if now - openedAt < ARM or now - sentAt < 1 then
			return
		end
		sentAt = now
		send(choice, index)
	end

	local cards = Widgets.frame(box, UDim2.new(1, 0, 0, 170), UDim2.fromOffset(0, 36))
	type Card = { button: Widgets.Button, name: TextLabel, info: TextLabel, level: TextLabel }
	local list: { Card } = {}
	for index = 1, 3 do
		local button = Widgets.button(cards, "", Theme.card, UDim2.new(1 / 3, -8, 1, 0), UDim2.new((index - 1) / 3, 4, 0, 0), function()
			choose("Perk", index)
		end)
		local key = text(button.instance, 6, 18, Theme.muted, 15)
		key.Text = if UserInputService.KeyboardEnabled then `[{index}]` else ""
		table.insert(list, {
			button = button,
			name = text(button.instance, 28, 46, Theme.gold, 22),
			info = text(button.instance, 76, 56, Theme.text, 17),
			level = text(button.instance, 136, 22, Theme.muted, 16),
		})
	end

	local actions = Widgets.frame(box, UDim2.new(1, 0, 0, 170), UDim2.fromOffset(0, 36))
	local leave = Widgets.button(actions, "", Theme.green, UDim2.new(0.5, -8, 0, 128), UDim2.fromOffset(4, 6), function()
		choose("Leave")
	end)
	local descend = Widgets.button(actions, "", Theme.purple, UDim2.new(0.5, -8, 0, 128), UDim2.new(0.5, 4, 0, 6), function()
		choose("Descend")
	end)
	local leaveTitle = text(leave.instance, 16, 62, Theme.text, 26)
	local leaveInfo = text(leave.instance, 84, 30, Theme.muted, 15)
	local descendTitle = text(descend.instance, 16, 62, Theme.text, 26)
	local descendInfo = text(descend.instance, 84, 30, Theme.gold, 17)
	local warning = text(actions, 142, 24, Color3.fromRGB(255, 150, 140), 18)
	local waiting = text(box, 90, 44, Theme.text, 28)

	local function bindKeys(on: boolean)
		if not on then
			ContextActionService:UnbindAction("GouffreChoix")
			return
		end
		ContextActionService:BindActionAtPriority("GouffreChoix", function(_, inputState: Enum.UserInputState, input: InputObject)
			local index = KEYS[input.KeyCode]
			if inputState == Enum.UserInputState.Begin and step == "perk" and index and list[index].button.instance.Visible then
				choose("Perk", index)
			end
			return Enum.ContextActionResult.Sink
		end, false, 3000, Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three)
	end

	local function focus(target: GuiObject?)
		if string.find(UserInputService:GetLastInputType().Name, "Gamepad") then
			GuiService.SelectedObject = target
		end
	end

	return {
		update = function(newState: Types.AbyssState?, keep: number)
			state = newState
			local nextStep = ""
			if newState and newState.phase == "choice" then
				nextStep = if newState.choice ~= "" then "wait" elseif #newState.offers > 0 then "perk" else "action"
			end
			local changed = nextStep ~= step
			if changed then
				if step == "" then
					bindKeys(true)
				elseif nextStep == "" then
					bindKeys(false)
				end
				openedAt = os.clock()
				step, sentAt = nextStep, -10
				veil.Visible = step ~= ""
				if step == "" or step == "wait" then
					focus(nil)
				end
			end
			if not newState or step == "" then
				return
			end
			cards.Visible = step == "perk"
			actions.Visible = step == "action"
			waiting.Visible = step == "wait"
			title.Text = if step == "perk" then "Choisis une amélioration" elseif step == "action" then "Et maintenant ?" else ""
			waiting.Text = if newState.choice == "Leave" then "Tu remontes avec ton butin…" else "En attente des autres…"

			for index, card in list do
				local id = newState.offers[index]
				card.button.instance.Visible = id ~= nil
				for _, perk in Abyss.Perks do
					if perk.id == id then
						card.name.Text = perk.name
						card.info.Text = perk.text
						card.level.Text = `Niveau {(newState.perks[id] or 0) + 1} / {perk.max}`
					end
				end
			end
			leaveTitle.Text = `Remonter avec {Format.compact(newState.pot)} pièces`
			leaveInfo.Text = "Butin mis à l'abri, bonus en plus"
			descendTitle.Text = `Descendre à l'étage {newState.floor + 1}`
			descendInfo.Text = `Il vaut {Format.compact(newState.nextValue)} pièces`
			warning.Text = `Si tu tombes, tu gardes {math.floor(keep * 100 + 0.5)} %`
			if changed then
				focus(if step == "perk" then list[1].button.instance elseif step == "action" then leave.instance else nil)
			end
		end,
		step = function()
			if state and step ~= "" then
				local left = math.max(0, math.ceil(state.endsAt - Workspace:GetServerTimeNow()))
				timer.Text = if state.endsAt <= 0
					then ""
					elseif step == "wait" then `Encore {left} s au plus`
					else `{left} s · sans réponse, tu remontes`
			end
		end,
	}
end

return AbyssChoice
