--!strict
-- Point d'entrée : construit le monde, gère les joueurs et les boucles.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

-- Personne n'apparaît avant que son île soit prête.
Players.CharacterAutoLoads = false

local Economy = require(ReplicatedStorage.Config.Economy)
local Net = require(ReplicatedStorage.Shared.Net)

local Game = script.Parent.Game
local Actions = require(Game.Actions)
local Crystals = require(Game.Crystals)
local Friends = require(Game.Friends)
local Islands = require(Game.Islands)
local Pads = require(Game.Pads)
local Persistence = require(Game.Persistence)
local Sessions = require(Game.Sessions)
local StateSync = require(Game.StateSync)
local World = require(Game.World)
local Rules = require(Game.Logic.EconomyRules)
local Layout = require(Game.Logic.Layout)
local SaveData = require(Game.Logic.SaveData)

local AUTOSAVE_INTERVAL = 120
local RESPAWN_DELAY = 1.5
local FULL_MESSAGE = "Le serveur est complet (6 joueurs maximum). Rejoins un autre serveur !"

local worldFolder = Instance.new("Folder")
worldFolder.Name = "IleMiniere"
local sellPad = World.build(worldFolder)
local islands: { Islands.Island } = {}
for slot = 1, Layout.IslandCount do
	islands[slot] = Islands.create(worldFolder, slot)
end
Crystals.create(worldFolder)
worldFolder.Parent = Workspace

local owners: { [number]: Player } = {}
local pendingSaves = 0
local closing = false
local releasing: { [number]: boolean } = {} -- sauvegardes de départ en cours

local function freeSlot(): number?
	for slot = 1, math.min(Layout.IslandCount, Economy.MaxPlayers) do
		if not owners[slot] then
			return slot
		end
	end
	return nil
end

local function onCharacter(session: Sessions.Session, character: Model)
	local player = session.player
	task.spawn(function()
		local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
		local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
		if not humanoid or not root then
			return
		end
		humanoid.Died:Connect(function()
			task.delay(RESPAWN_DELAY, function()
				if player.Parent and player.Character == character then
					player:LoadCharacterAsync()
				end
			end)
		end)
		task.wait() -- laisse le placement par défaut se faire avant de placer sur l'île
		if character.Parent then
			character:PivotTo(session.island.spawn.CFrame * CFrame.new(0, 4, 0))
		end
		if not character:FindFirstChild("RightHand") and not character:FindFirstChild("Right Arm") then
			character:WaitForChild("RightHand", 5)
		end
		Actions.equip(session)
	end)
end

local function onPlayerAdded(player: Player)
	local slot = freeSlot()
	if not slot then
		player:Kick(FULL_MESSAGE)
		return
	end
	owners[slot] = player
	local island = islands[slot]
	Islands.setOwner(island, player.DisplayName)

	local function gone(): boolean
		return player.Parent == nil or closing
	end
	local function freeIsland()
		if owners[slot] == player then
			owners[slot] = nil
			Islands.reset(island)
		end
	end
	-- Retour rapide sur le même serveur : attendre la fin de la sauvegarde de départ.
	while releasing[player.UserId] do
		task.wait(0.2)
	end
	pendingSaves += 1 -- le verrou posé ci-dessous doit être rendu même si le serveur ferme
	local status, raw = Persistence.load(player.UserId, gone)

	if gone() then
		if status == "ok" then
			-- Rend le verrou sans rien changer aux données.
			local record = table.clone(raw :: { [string]: any })
			record.Lock = nil
			Persistence.save(player.UserId, record, true)
		end
		freeIsland()
		pendingSaves -= 1
		return
	end
	pendingSaves -= 1
	if status == "locked" then
		freeIsland()
		player:Kick("Ta sauvegarde est encore ouverte sur un autre serveur. Réessaie dans quelques minutes.")
		return
	end

	local session: Sessions.Session = {
		player = player,
		profile = SaveData.sanitize(raw),
		island = island,
		friends = 0,
		saveEnabled = status == "ok",
		saving = false,
		nextHit = 0,
		nextAction = 0,
		nextWarning = 0,
		lastState = "",
	}
	Sessions.all[player] = session
	Islands.setBuildings(island, session.profile.buildings, false)
	StateSync.leaderstats(session)
	player:SetAttribute("PickaxeTier", session.profile.pickaxe)
	player.RespawnLocation = island.spawn
	player.CharacterAdded:Connect(function(character)
		onCharacter(session, character)
	end)
	player:LoadCharacterAsync()

	Sessions.notice(session, "info", "Bienvenue sur ton île ! Traverse le pont et mine des cristaux.")
	if not session.saveEnabled then
		Sessions.notice(session, "error", "Sauvegarde indisponible : ta progression ne sera pas conservée.")
	end
	Friends.refresh()
end

-- Une seule écriture à la fois par joueur.
local function save(session: Sessions.Session, release: boolean)
	if not session.saveEnabled then
		return
	end
	while session.saving do
		if not release then
			return
		end
		task.wait(0.2)
	end
	session.saving = true
	Persistence.save(session.player.UserId, SaveData.serialize(session.profile), release)
	session.saving = false
end

local function onPlayerRemoving(player: Player)
	Pads.forget(player)
	Crystals.forget(player.UserId)
	local session = Sessions.get(player)
	if not session then
		return
	end
	Sessions.all[player] = nil
	local slot = session.island.slot
	owners[slot] = nil
	Islands.reset(session.island)
	Friends.refresh()

	pendingSaves += 1
	releasing[player.UserId] = true
	save(session, true)
	releasing[player.UserId] = nil
	pendingSaves -= 1
end

Net.MineHit.OnServerEvent:Connect(Crystals.hit)
Net.Action.OnServerInvoke = Actions.invoke
Net.GetState.OnServerInvoke = function(player: Player)
	local session = Sessions.get(player)
	return if session then StateSync.state(session) else nil
end

Players.PlayerAdded:Connect(onPlayerAdded)
Players.PlayerRemoving:Connect(onPlayerRemoving)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

game:BindToClose(function()
	closing = true
	for player in table.clone(Sessions.all) do
		task.spawn(onPlayerRemoving, player)
	end
	local deadline = os.clock() + 25
	while pendingSaves > 0 and os.clock() < deadline do
		task.wait(0.1)
	end
end)

-- Contacts : 10 fois par seconde.
task.spawn(function()
	while true do
		task.wait(0.1)
		Pads.step(sellPad)
	end
end)

-- Revenu passif et envoi d'état : 4 fois par seconde.
task.spawn(function()
	local last = os.clock()
	while true do
		task.wait(0.25)
		local now = os.clock()
		local elapsed = now - last
		last = now
		for _, session in Sessions.all do
			Rules.accumulate(session.profile, session.friends, elapsed)
			StateSync.push(session)
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(60)
		Friends.refresh()
	end
end)

task.spawn(function()
	while true do
		task.wait(AUTOSAVE_INTERVAL)
		for _, session in table.clone(Sessions.all) do
			task.spawn(save, session, false)
		end
	end
end)

if RunService:IsStudio() then
	print("[Île Minière] Monde prêt.")
end
