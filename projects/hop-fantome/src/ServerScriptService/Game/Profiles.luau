--!strict
-- Arrivée et départ des joueurs : personnage, chargement, sauvegarde.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Net = require(ReplicatedStorage.Shared.Net)
local Bases = require(script.Parent.Bases)
local Bodies = require(script.Parent.Bodies)
local Economy = require(script.Parent.Economy)
local Persistence = require(script.Parent.Persistence)
local Runs = require(script.Parent.Runs)
local SaveData = require(script.Parent.SaveData)
local Sessions = require(script.Parent.Sessions)
local Shots = require(script.Parent.Shots)

local Profiles = {}

local AUTOSAVE = 120
local leaving = 0 -- sauvegardes de départ en cours

local function characterAdded(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not humanoid or not root or not humanoid:IsA("Humanoid") then
		return
	end
	humanoid.Died:Connect(function()
		local session = Sessions.get(player)
		if session then
			Runs.finish(session, "chute")
		end
	end)
	task.wait() -- laisse le moteur poser le personnage avant de le replacer
	if player.Character == character then
		Bodies.apply(player, nil)
		Bodies.toAltar(player)
	end
end

-- `release` rend le verrou ; les écritures d'un joueur ne se chevauchent jamais.
local function save(session: Sessions.Session, release: boolean)
	while session.saving do
		task.wait(0.2)
	end
	if not session.canSave or (session.closing and not release) then
		return
	end
	session.saving = true
	local ok = Persistence.save(session.player.UserId, SaveData.serialize(session.profile), release)
	session.saving = false
	if not ok and release then
		warn(`[Hop Fantôme] Sauvegarde de départ échouée pour {session.player.UserId}`)
	end
	if not ok and not release and session.player.Parent ~= nil then
		Net.Notice:FireClient(session.player, "alerte", "La sauvegarde a échoué, nouvel essai bientôt.")
	end
end

local function added(player: Player)
	local session = Sessions.create(player)
	Bases.join(player)
	Runs.publish(session)
	player.CharacterAdded:Connect(function(character: Model)
		characterAdded(player, character)
	end)
	player.CharacterRemoving:Connect(function()
		Runs.finish(session, "chute")
	end)
	if player.Character then
		task.spawn(characterAdded, player, player.Character)
	end

	local status, data = Persistence.load(player.UserId, function()
		return player.Parent == nil
	end)
	if player.Parent == nil or session.closing then
		if status == "ok" then
			Persistence.save(player.UserId, SaveData.serialize(SaveData.sanitize(data)), true)
		end
		return
	end
	if status == "ok" then
		session.profile = SaveData.sanitize(data)
		session.canSave = true
	else
		Net.Notice:FireClient(player, "alerte", "Sauvegarde indisponible : ta progression ne sera pas gardée.")
	end
	session.loaded = true
	Bases.load(session)
	Runs.publish(session)
	Economy.push(session)
end

local function removing(player: Player)
	local session = Sessions.get(player)
	if not session or session.closing then
		return
	end
	leaving += 1
	session.closing = true
	Runs.finish(session, "chute") -- verse la cagnotte avant d'écrire
	Bases.leave(session)
	save(session, true)
	Sessions.remove(player)
	Bodies.forget(player)
	Economy.forget(player)
	Shots.forget(player)
	leaving -= 1
end

function Profiles.start()
	Players.PlayerAdded:Connect(added)
	Players.PlayerRemoving:Connect(removing)
	for _, player in Players:GetPlayers() do
		task.spawn(added, player)
	end

	task.spawn(function()
		while true do
			task.wait(AUTOSAVE)
			for _, session in Sessions.all() do
				if not session.closing then
					task.spawn(save, session, false)
				end
			end
		end
	end)

	game:BindToClose(function()
		for player in Sessions.all() do
			task.spawn(removing, player)
		end
		local deadline = os.clock() + 25
		while leaving > 0 and os.clock() < deadline do
			task.wait(0.1)
		end
	end)
end

return Profiles
