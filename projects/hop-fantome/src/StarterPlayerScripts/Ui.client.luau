--!strict
-- Interface de Hop Fantôme : assemble les modules de Ui/ et les relie à l'état du jeu.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Animals = require(ReplicatedStorage.Config.Animals)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Signals = require(script.Parent:WaitForChild("Shared"):WaitForChild("Signals"))

-- Ce script et le dossier de modules portent le même nom « Ui » : on cherche le dossier.
local function moduleFolder(): Folder
	while true do
		for _, child in script.Parent:GetChildren() do
			if child:IsA("Folder") and child.Name == "Ui" then
				return child
			end
		end
		script.Parent.ChildAdded:Wait()
	end
end
local ui = moduleFolder()
-- L'analyseur ne sait pas suivre un dossier homonyme : chargement sans type ici.
local load = require :: any

local Aim = load(ui:WaitForChild("Aim"))
local Album = load(ui:WaitForChild("Album"))
local BaseHud = load(ui:WaitForChild("BaseHud"))
local EndCard = load(ui:WaitForChild("EndCard"))
local FireButton = load(ui:WaitForChild("FireButton"))
local Guide = load(ui:WaitForChild("Guide"))
local Ladder = load(ui:WaitForChild("Ladder"))
local MenuHud = load(ui:WaitForChild("MenuHud"))
local Moon = load(ui:WaitForChild("Moon"))
local Popups = load(ui:WaitForChild("Popups"))
local RunHud = load(ui:WaitForChild("RunHud"))
local Screen = load(ui:WaitForChild("Screen"))
local Theme = load(ui:WaitForChild("Theme"))
local Toasts = load(ui:WaitForChild("Toasts"))
local Upgrades = load(ui:WaitForChild("Upgrades"))
local Widgets = load(ui:WaitForChild("Widgets"))
local Window = load(ui:WaitForChild("Window"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local touch = UserInputService.TouchEnabled

local hud = Screen.new(playerGui, "HopHud", 5)
local panels = Screen.new(playerGui, "HopPanneaux", 10)
local cards = Screen.new(playerGui, "HopCartes", 11)
local messages = Screen.new(playerGui, "HopMessages", 12)

local state: Types.PlayerState? = nil
local refreshRun: () -> ()

local runHud = RunHud.new(hud, player)
local aim = Aim.new(hud)
local ladder = Ladder.new(hud)
local guide = Guide.new(hud, touch)
local popups = Popups.new(hud)
Moon.new(hud)
local endCard = EndCard.new(cards)
local toasts = Toasts.new(messages)
local fire = FireButton.new(hud, touch, function(down: boolean)
	Signals.FireButton:Fire(down)
end)

local function onWindowChanged()
	refreshRun()
end
local upgradeWindow = Window.new(panels, "Améliorations", onWindowChanged, "icone_fleche", "⬆", Theme.orange)
local albumWindow = Window.new(panels, "Album", onWindowChanged, "icone_album", "📖", Theme.blue)
local upgrades = Upgrades.new(upgradeWindow, function(id)
	return Net.BuyUpgrade:InvokeServer(id)
end, function(kind, text)
	if kind ~= "bien" then -- un achat réussi se voit déjà dans la ligne
		toasts.show(kind, text)
	end
end)
local album = Album.new(albumWindow)
local goBase: () -> ()
local menu = MenuHud.new(hud, touch, function()
	endCard.close()
	upgradeWindow.open()
end, function()
	endCard.close()
	albumWindow.open()
end, function()
	endCard.close()
	goBase()
end)
local base = BaseHud.new(player, menu, toasts.show, function(): boolean
	local busy = player:GetAttribute("InRun") == true or endCard.isOpen()
	return not (busy or upgradeWindow.isOpen() or albumWindow.isOpen())
end)
goBase = base.go

local unsaved = Widgets.label(hud, {
	text = "Sauvegarde inactive", size = UDim2.fromOffset(150, 16), position = UDim2.new(1, -8, 1, -110),
	anchor = Vector2.new(1, 1), maxSize = 13, body = true, color = Theme.muted,
})
unsaved.Visible = false

local wasInRun = false
local inBase = false
function refreshRun()
	local inRun = player:GetAttribute("InRun") == true
	local started = inRun and not wasInRun
	wasInRun = inRun
	if started then
		endCard.close()
	end
	if inRun then
		upgradeWindow.close()
		albumWindow.close()
	end
	local panelOpen = upgradeWindow.isOpen() or albumWindow.isOpen()
	toasts.setVisible(not panelOpen)
	local body = player:GetAttribute("Body")
	local bodyId = if type(body) == "string" then body else ""
	local species = Animals.ById[bodyId]
	local chain = player:GetAttribute("Chain")
	runHud.refresh()
	toasts.setInRun(inRun)
	menu.setVisible(not inRun and bodyId == "") -- aussi caché pendant le retour à l'autel
	ladder.setTier(if species then species.tier else 0, bodyId)
	ladder.setVisible(not panelOpen)
	fire.setVisible(not panelOpen)
	guide.update(
		state ~= nil and state.runs == 0 and not panelOpen and not inBase,
		inRun,
		bodyId,
		if type(chain) == "number" then chain else 0
	)
end

local function applyState(value: Types.PlayerState)
	state = value
	menu.setStats(value.souls, value.bestChain, value.crowns)
	upgrades.setState(value)
	album.setState(value)
	runHud.setMaxHearts(value.upgrades.coeur or 0)
	unsaved.Visible = not value.saved
	refreshRun()
end

-- Plusieurs attributs changent ensemble : un seul rafraîchissement.
local queued = false
player.AttributeChanged:Connect(function(name: string)
	-- Les attributs de base (la réserve change chaque seconde) sont suivis par BaseHud.
	if not queued and string.sub(name, 1, 4) ~= "Base" then
		queued = true
		task.defer(function()
			queued = false
			refreshRun()
		end)
	end
end)

local function onViewport()
	local gui = hud:FindFirstAncestorOfClass("ScreenGui")
	if gui then
		ladder.setCompact(gui.AbsoluteSize.Y < 500)
		toasts.setCompact(gui.AbsoluteSize.Y < 500)
	end
end
local hudGui = hud:FindFirstAncestorOfClass("ScreenGui")
if hudGui then
	hudGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(onViewport)
end
onViewport()

Signals.AimTarget.Event:Connect(aim.set)
Signals.InBase.Event:Connect(function(inside: boolean)
	inBase = inside
	base.setInside(inside)
	refreshRun()
end)
Signals.Toast.Event:Connect(toasts.show)
Signals.Fired.Event:Connect(function(cooldown: number)
	fire.cooldown(cooldown)
	endCard.onShot()
end)
Net.ShotEnd.OnClientEvent:Connect(function(result: Types.ShotResult)
	if result.userId == player.UserId then
		popups.result(result)
	end
end)
Net.BaseCollected.OnClientEvent:Connect(popups.collected)
Net.RunEnd.OnClientEvent:Connect(function(summary: Types.RunSummary)
	upgradeWindow.close()
	albumWindow.close()
	endCard.show(summary)
end)
Net.Notice.OnClientEvent:Connect(toasts.show)
Net.State.OnClientEvent:Connect(applyState)

refreshRun()

task.spawn(function()
	while not state do
		local ok, value = pcall(function()
			return Net.GetState:InvokeServer()
		end)
		if ok and value and not state then
			applyState(value)
		else
			task.wait(1)
		end
	end
end)
