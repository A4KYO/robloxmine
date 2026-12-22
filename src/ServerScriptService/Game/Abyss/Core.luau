--!strict
-- Types d'une expédition et petites fonctions communes aux modules du Gouffre.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Net = require(ReplicatedStorage.Shared.Net)
local Sessions = require(script.Parent.Parent.Sessions)

export type Member = {
	player: Player,
	session: Sessions.Session,
	character: Model,
	hp: number,
	perks: { [string]: number },
	offers: { string },
	choice: string,
	pot: number,
	found: { string }, -- reliques pas encore rapportées
	shield: number,
	phoenix: boolean, -- seconde chance déjà utilisée
	swings: number,
	nextSwing: number,
	safeUntil: number,
	sent: string,
}

export type Monster = {
	id: string,
	kind: string,
	pos: Vector3,
	yaw: number,
	health: number,
	maxHealth: number,
	damage: number,
	share: number, -- butin donné à chaque joueur
	state: string, -- "chase" | "windup" | "rest"
	timer: number,
	push: Vector3, -- recul
	attacks: number,
	summoning: boolean,
	config: Instance,
}

export type Warn = { pos: Vector3, radius: number, lands: number, damage: number, owner: string?, judged: { [Player]: boolean } }
export type Pillar = { x: number, z: number, r: number }

export type Run = {
	id: string,
	slot: number,
	center: Vector3,
	members: { [Player]: Member },
	floor: number,
	room: string,
	phase: "play" | "choice",
	endsAt: number,
	biome: number,
	value: number,
	monsters: { [string]: Monster },
	warns: { Warn },
	pillars: { Pillar },
	arena: Model?,
	folder: Folder,
	rng: Random,
	nextId: number,
	graceUntil: number,
	nextRock: number,
}

local Core = {}

function Core.now(): number
	return Workspace:GetServerTimeNow()
end

function Core.rand(run: Run): () -> number
	return function()
		return run.rng:NextNumber()
	end
end

-- Distance au sol (hauteur ignorée).
function Core.flat(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end

function Core.root(member: Member): BasePart?
	local root = member.character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

function Core.fx(run: Run, kind: string, data: { [string]: any })
	for player in run.members do
		Net.AbyssFx:FireClient(player, kind, data)
	end
end

function Core.warn(run: Run, pos: Vector3, radius: number, windup: number, damage: number, from: Vector3?, owner: string?)
	local start = Core.now()
	local judged: { [Player]: boolean } = {}
	local warn: Warn = { pos = pos, radius = radius, lands = start + windup, damage = damage, owner = owner, judged = judged }
	table.insert(run.warns, warn)
	Core.fx(run, "Warn", { pos = pos, radius = radius, start = start, lands = start + windup, from = from, owner = owner })
end

return Core
