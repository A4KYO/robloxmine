--!strict
-- Accès unique aux remotes. Le serveur les crée au premier require, le client les attend.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local FOLDER_NAME = "Remotes"

local function getFolder(): Folder
	if RunService:IsServer() then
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
		local remote = Instance.new(className)
		remote.Name = name
		remote.Parent = folder
		return remote
	end
	return folder:WaitForChild(name)
end

return {
	-- Client -> serveur : (origin: Vector3, direction: Vector3, firedAt: number)
	Fire = get("RemoteEvent", "Fire") :: RemoteEvent,
	-- Serveur -> tous sauf le tireur : (shot: Types.ShotInfo)
	Shot = get("RemoteEvent", "Shot") :: RemoteEvent,
	-- Serveur -> tous : (result: Types.ShotResult)
	ShotEnd = get("RemoteEvent", "ShotEnd") :: RemoteEvent,
	-- Serveur -> tous : (update: Types.HerdUpdate)
	Herd = get("RemoteEvent", "Herd") :: RemoteEvent,
	-- Client -> serveur : () -> { Types.AnimalState }
	GetHerd = get("RemoteFunction", "GetHerd") :: RemoteFunction,
	-- Client -> serveur : () -> Types.PlayerState?
	GetState = get("RemoteFunction", "GetState") :: RemoteFunction,
	-- Serveur -> client : (state: Types.PlayerState)
	State = get("RemoteEvent", "State") :: RemoteEvent,
	-- Serveur -> client : (summary: Types.RunSummary)
	RunEnd = get("RemoteEvent", "RunEnd") :: RemoteEvent,
	-- Client -> serveur : (id: Types.UpgradeId) -> (ok: boolean, message: string)
	BuyUpgrade = get("RemoteFunction", "BuyUpgrade") :: RemoteFunction,
	-- Serveur -> client : (kind: "info" | "bien" | "rare" | "alerte", text: string)
	Notice = get("RemoteEvent", "Notice") :: RemoteEvent,
	-- Client -> serveur : () -> (ok: boolean, message: string)
	BuySlot = get("RemoteFunction", "BuySlot") :: RemoteFunction,
	-- Client -> serveur : (toBase: boolean), faux pour revenir à l'autel
	GoBase = get("RemoteEvent", "GoBase") :: RemoteEvent,
	-- Serveur -> client : (amount: number)
	BaseCollected = get("RemoteEvent", "BaseCollected") :: RemoteEvent,
}
