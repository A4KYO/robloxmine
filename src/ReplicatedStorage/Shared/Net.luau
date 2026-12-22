--!strict
-- Accès unique aux remotes. Le serveur les crée au premier require, le client les attend.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "Remotes"

local function getFolder(): Folder
	if RunService:IsServer() then
		local existing = ReplicatedStorage:FindFirstChild(FOLDER_NAME)
		if existing then
			return existing :: Folder
		end
		local folder = Instance.new("Folder")
		folder.Name = FOLDER_NAME
		folder.Parent = ReplicatedStorage
		return folder
	end
	return ReplicatedStorage:WaitForChild(FOLDER_NAME) :: Folder
end

local folder = getFolder()

local function get(className: string, name: string): Instance
	if RunService:IsServer() then
		local existing = folder:FindFirstChild(name)
		if existing then
			return existing
		end
		local remote = Instance.new(className)
		remote.Name = name
		remote.Parent = folder
		return remote
	end
	return folder:WaitForChild(name)
end

return {
	-- Client -> serveur : (node: BasePart)
	MineHit = get("RemoteEvent", "MineHit") :: RemoteEvent,
	-- Client -> serveur : (action: Types.ActionName) -> (ok: boolean, message: string)
	Action = get("RemoteFunction", "Action") :: RemoteFunction,
	-- Client -> serveur : () -> Types.PlayerState?
	GetState = get("RemoteFunction", "GetState") :: RemoteFunction,
	-- Serveur -> client : (state: Types.PlayerState)
	StateUpdate = get("RemoteEvent", "StateUpdate") :: RemoteEvent,
	-- Serveur -> client : (kind: Types.NoticeKind, text: string)
	Notice = get("RemoteEvent", "Notice") :: RemoteEvent,
	-- Client -> serveur : (direction: Vector3) coup de pioche au Gouffre
	AbyssSwing = get("RemoteEvent", "AbyssSwing") :: RemoteEvent,
	-- Client -> serveur : ("Perk", index) | ("Descend") | ("Leave")
	AbyssChoose = get("RemoteEvent", "AbyssChoose") :: RemoteEvent,
	-- Serveur -> client : (state: Types.AbyssState?)
	AbyssState = get("RemoteEvent", "AbyssState") :: RemoteEvent,
	-- Serveur -> client : (kind: string, data: table), voir docs/GOUFFRE.md
	AbyssFx = get("RemoteEvent", "AbyssFx") :: RemoteEvent,
}
