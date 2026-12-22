--!strict
-- Point d'entrée de l'interface. Affichage seulement : le serveur décide de tout.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")

local ChatWindow = require(script.Parent:WaitForChild("ChatWindow"))
local Ui = script.Parent:WaitForChild("Ui")
local Daily = require(Ui.Daily)
local HudView = require(Ui.HudView)
local Panel = require(Ui.Panel)
local Rebirth = require(Ui.Rebirth)
local Relics = require(Ui.Relics)
local Screen = require(Ui.Screen)
local Shop = require(Ui.Shop)
local Theme = require(Ui.Theme)
local Toasts = require(Ui.Toasts)
local Widgets = require(Ui.Widgets)
local Types = require(ReplicatedStorage.Shared.Types)

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

-- La vie s'affiche dans notre interface, seulement au Gouffre.
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
ChatWindow.fold()

-- Le projet place le chat en bas pour ne pas cacher les pièces ; sur téléphone, le joystick est là.
if UserInputService.TouchEnabled then
	task.spawn(function()
		local config = TextChatService:WaitForChild("ChatWindowConfiguration", 20)
		if config and config:IsA("ChatWindowConfiguration") then
			config.VerticalAlignment = Enum.VerticalAlignment.Top
		end
	end)
end

local hudRoot = Screen.new(playerGui, "IleMiniereHud", 5)
local panelRoot = Screen.new(playerGui, "IleMinierePanneaux", 10)
local toasts = Toasts.new(Screen.new(playerGui, "IleMiniereMessages", 20))

local loading = Widgets.label(hudRoot, {
	text = "Chargement de ton île…",
	size = UDim2.fromOffset(280, 48),
	position = UDim2.fromScale(0.5, 0.4),
	anchor = Vector2.new(0.5, 0.5),
})
loading.BackgroundTransparency = 0.1
loading.BackgroundColor3 = Theme.panel
Widgets.corner(loading)
Widgets.stroke(loading, Theme.gold, 3)

-- Attend les remotes du serveur : l'écran de chargement est déjà visible.
local Net = require(ReplicatedStorage.Shared.Net)

local state: Types.PlayerState? = nil
local busy = false
local render: () -> ()

local function run(action: Types.ActionName)
	if busy then
		return
	end
	busy = true
	render()
	task.spawn(function()
		local success, ok, message = pcall(function()
			return Net.Action:InvokeServer(action)
		end)
		busy = false
		render()
		if not success then
			toasts.show("error", "Le serveur ne répond pas, réessaie.")
		elseif type(message) == "string" then
			toasts.show(if ok == true then "success" else "error", message)
		end
	end)
end

local shop = Shop.new(panelRoot, run)
local rebirth = Rebirth.new(panelRoot, run)
local daily = Daily.new(panelRoot, run)
local relics = Relics.new(panelRoot)

-- Pendant l'expédition, le HUD normal et ses fenêtres disparaissent.
local player = Players.LocalPlayer
local function inAbyss(): boolean
	return player:GetAttribute("InAbyss") == true
end
local function applyAbyss()
	local hidden = inAbyss()
	if hidden then
		Panel.closeAll()
	end
	(hudRoot.Parent :: ScreenGui).Enabled = not hidden;
	(panelRoot.Parent :: ScreenGui).Enabled = not hidden
end
player:GetAttributeChangedSignal("InAbyss"):Connect(applyAbyss)
applyAbyss()

local hud: HudView.HudView? = nil

render = function()
	local current = state
	if not current then
		return
	end
	if hud then
		hud.update(current)
	end
	shop.update(current, busy)
	rebirth.update(current, busy)
	daily.update(current, busy)
	relics.update(current)
end

local function receive(newState: Types.PlayerState)
	local first = state == nil
	state = newState
	if first then
		loading:Destroy()
		hud = HudView.new(hudRoot, {
			shop = shop.open,
			rebirth = rebirth.open,
			daily = daily.open,
			relics = relics.open,
			abyss = function()
				run("GoAbyss")
			end,
			multiplierInfo = function(text: string)
				toasts.show("info", text)
			end,
		})
	end
	render()
	if first and newState.dailyAvailable and not inAbyss() then
		daily.open()
	end
end

Net.StateUpdate.OnClientEvent:Connect(receive)
Net.Notice.OnClientEvent:Connect(function(kind: Types.NoticeKind, text: string)
	toasts.show(kind, text)
end)

local attempts = 0
while state == nil do
	local success, result = pcall(function()
		return Net.GetState:InvokeServer()
	end)
	-- Une mise à jour poussée pendant l'appel est plus récente que la réponse.
	if state == nil and success and type(result) == "table" then
		receive(result :: Types.PlayerState)
	elseif state == nil then
		attempts += 1
		if attempts >= 5 then
			loading.Text = "Toujours en chargement, patiente…"
		end
		task.wait(math.min(0.5 * attempts, 3))
	end
end
