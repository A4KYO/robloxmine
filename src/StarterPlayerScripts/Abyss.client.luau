--!strict
-- Le Gouffre côté client : relie les remotes à l'affichage. Le serveur décide de tout.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)

local ChatWindow = require(script.Parent:WaitForChild("ChatWindow"))
local Ui = script.Parent:WaitForChild("Ui")
local AbyssAnnounce = require(Ui.AbyssAnnounce)
local AbyssChoice = require(Ui.AbyssChoice)
local AbyssEnd = require(Ui.AbyssEnd)
local AbyssHud = require(Ui.AbyssHud)
local AbyssIntro = require(Ui.AbyssIntro)
local Screen = require(Ui.Screen)
local Toasts = require(Ui.Toasts)

local modules = script.Parent:WaitForChild("AbyssModules")
local Ambiance = require(modules.Ambiance)
local Attack = require(modules.Attack)
local CaveCamera = require(modules.CaveCamera)
local Dash = require(modules.Dash)
local Feel = require(modules.Feel)
local Fx = require(modules.Fx)
local Meteor = require(modules.Meteor)
local Monsters = require(modules.Monsters)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local hudRoot = Screen.new(playerGui, "GouffreHud", 6)
local hudGui = hudRoot.Parent :: ScreenGui
hudGui.Enabled = false
local overlay = Screen.new(playerGui, "GouffreEcrans", 15)
local announce = AbyssAnnounce.new(overlay)
local hud = AbyssHud.new(hudRoot)
local choice = AbyssChoice.new(overlay, function(kind: string, index: number?)
	Net.AbyssChoose:FireServer(kind, index)
end)
local summary = AbyssEnd.new(overlay)
local messages = Screen.new(playerGui, "GouffreMessages", 21)
local toasts = Toasts.new(messages, true)
local news = Toasts.new(messages, false, 122) -- dans la mine : sous les messages du jeu
local intro = AbyssIntro.new(hud.cinematic)

local state: Types.AbyssState? = nil
local ownedRelics: { string } = {}

local function glow(biome: number): Color3
	return Abyss.Biomes[(biome - 1) % #Abyss.Biomes + 1].glow
end

-- À l'arrivée dans une salle, la caméra regarde le centre, donc les monstres.
local function faceRoom(center: Vector3)
	task.spawn(function()
		for _ = 1, 40 do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local camera = Workspace.CurrentCamera
			-- On attend la téléportation : les joueurs arrivent à 30 studs au sud du centre.
			local offset = if root and root:IsA("BasePart") then root.Position - center else nil
			if root and root:IsA("BasePart") and offset and camera and offset.Z > 24 and offset.Magnitude < 40 then
				local forward = -offset * Vector3.new(1, 0, 1)
				if forward.Magnitude > 1 then
					local eye = root.Position - forward.Unit * 16 + Vector3.new(0, 8, 0)
					camera.CFrame = CFrame.lookAt(eye, root.Position + Vector3.new(0, 1.5, 0))
				end
				return
			end
			task.wait(0.05)
		end
	end)
end

local function receive(newState: Types.AbyssState?)
	local previous = state
	state = newState
	if not newState then
		intro.stop()
		Monsters.clear()
		Fx.clear()
		Feel.reset()
		Attack.reset()
		Ambiance.restore()
		CaveCamera.leave()
		if previous then
			ChatWindow.setEnabled(true)
		end
	else
		if not previous then
			ChatWindow.setEnabled(false)
		end
		if not previous or previous.floor ~= newState.floor or previous.runId ~= newState.runId then
			faceRoom(newState.center)
		end
		if not previous or previous.runId ~= newState.runId then
			summary.hide()
			Monsters.setRun(newState.runId, glow(newState.biome))
		elseif previous.floor ~= newState.floor then
			Fx.clear()
		end
		Ambiance.apply(newState.biome)
		CaveCamera.enter(newState.center, newState.room == "boss")
		if newState.phase ~= "play" then
			Feel.endCombo()
		end
		hud.update(newState)
	end
	local keep = if table.find(ownedRelics, "corde") then 0.5 else Abyss.KeepOnDeath
	choice.update(newState, keep)
	hudGui.Enabled = newState ~= nil
	Dash.setEnabled(newState ~= nil and newState.phase == "play")
end

local function attackHelp(): string
	local last = UserInputService:GetLastInputType()
	if string.find(last.Name, "Gamepad") then
		return "R2 pour frapper, B pour esquiver les cercles rouges"
	elseif last == Enum.UserInputType.Touch then
		return "Garde le doigt appuyé pour frapper, et sors des cercles rouges"
	end
	return "Maintiens le clic pour frapper, et sors des cercles rouges"
end

local handlers: { [string]: (any) -> () } = {
	Warn = function(data)
		Fx.warn(data.pos, data.radius, data.start, data.lands, data.from, nil, data.owner)
	end,
	Hit = function(data)
		Monsters.flash(tostring(data.id), data.crit == true)
		Feel.landed(data.crit == true)
		local text = tostring(math.floor(data.damage + 0.5))
		if data.crit then
			Fx.text(data.pos, text .. " !", Color3.fromRGB(255, 212, 56), 34)
		else
			Fx.text(data.pos, text, Color3.new(1, 1, 1), 22)
		end
	end,
	Die = function(data)
		Fx.cancel(data.id)
		local stats = Abyss.Monsters[data.kind]
		local size = if stats then stats.size else 3.5
		local biome = state and glow(state.biome) or Color3.fromRGB(255, 212, 56)
		Fx.shards(data.pos, biome, if data.boss then 40 else 10, size * 0.16)
		Feel.play("die")
		if data.boss then
			Fx.boom(data.pos, size)
			Feel.shake(1.5)
			Feel.punch(2.5)
		end
	end,
	Chain = function(data)
		Fx.chain(data.points)
	end,
	Boom = function(data)
		Fx.boom(data.pos, data.radius)
		Feel.play("boom")
		Feel.shake(0.4)
	end,
	Hurt = function(data)
		Feel.hurt(data.blocked == true)
	end,
	Floor = function(data)
		summary.hide()
		announce.floor(data.floor, data.name, data.goal, data.boss == true)
		if data.floor == 1 then
			-- Après le volet d'étage et son titre.
			task.delay(1.8, function()
				if state and state.floor == 1 then
					toasts.show("info", attackHelp())
				end
			end)
		end
		if data.boss then
			if state then
				intro.play(state.runId)
			end
			Feel.shake(1)
			Feel.play("boom")
		end
	end,
	End = function(data)
		receive(nil)
		summary.show(data)
	end,
	Relic = function(data)
		toasts.show("success", `Relique trouvée : {AbyssEnd.relicName(data.id)} ! Remonte pour la garder.`)
		Feel.play("crit")
	end,
	Meteor = function(data)
		if player:GetAttribute("InAbyss") ~= true then
			news.show("info", "Météorite en vue ! Cassez-la tous ensemble dans la mine.")
			Meteor.fall(data.pos, data.lands)
		end
	end,
	MeteorEnd = function(data)
		if player:GetAttribute("InAbyss") ~= true then
			Meteor.finish(data.pos, data.coins or 0)
		end
	end,
}

Net.AbyssState.OnClientEvent:Connect(receive)
Net.AbyssFx.OnClientEvent:Connect(function(kind: string, data: any)
	local handler = handlers[kind]
	if handler and type(data) == "table" then
		handler(data)
	end
end)

-- Reliques possédées (pour le pourcentage gardé en cas de chute).
local function remember(value: any)
	if type(value) == "table" and type(value.relics) == "table" then
		ownedRelics = value.relics
	end
end
Net.StateUpdate.OnClientEvent:Connect(remember)
task.spawn(function()
	local success, result = pcall(function()
		return Net.GetState:InvokeServer()
	end)
	if success then
		remember(result)
	end
end)

local portalTimer = 0

RunService.RenderStepped:Connect(function(dt: number)
	Fx.step()
	Feel.step(dt)
	Dash.step()
	portalTimer += dt
	if portalTimer >= 0.1 then
		portalTimer = 0
		announce.portal()
	end
	local current = state
	if not current then
		return
	end
	Monsters.step(dt)
	Ambiance.step()
	if current.phase == "play" and player:GetAttribute("InAbyss") == true then
		Attack.step(current.perks.rapidite or 0)
	else
		Attack.release()
	end
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	local boss, bossName = Monsters.boss()
	if humanoid then
		hud.step(humanoid.Health, humanoid.MaxHealth, boss, bossName)
		Feel.setLowHealth(humanoid.Health / math.max(1, humanoid.MaxHealth))
	end
	choice.step()
end)
