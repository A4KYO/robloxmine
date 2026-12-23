--!strict
-- Tout ce qu'un fantôme peut toucher : animaux sauvages et joueurs dans un corps.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animals = require(ReplicatedStorage.Config.Animals)
local Types = require(ReplicatedStorage.Shared.Types)
local Motion = require(ReplicatedStorage.Shared.Motion)
local HerdView = require(script.Parent.HerdView)
local Bodies = require(script.Parent.Bodies)

export type Target = {
	species: Types.Species,
	radius: number,
	possessable: boolean,
	model: Model?,
	center: (ahead: number) -> Vector3, -- position prévue dans `ahead` secondes
}

local Targets = {}

-- Une fiche par animal, réutilisée d'une image à l'autre.
local cache = setmetatable({}, { __mode = "k" }) :: any

-- Paires déjà échangées dans la série du tireur : son fantôme traverse ces joueurs.
local swapped: { [number]: { [number]: boolean } } = {}

function Targets.markSwap(shooterId: number, partnerId: number)
	local list = swapped[shooterId] or {}
	swapped[shooterId] = list
	list[partnerId] = true
end

function Targets.clearSwaps(shooterId: number)
	swapped[shooterId] = nil
end

-- Cibles vues par `shooterId` : ni lui-même, ni les joueurs avec qui il a déjà échangé.
function Targets.each(shooterId: number, visit: (Target) -> ())
	local shooter = Players:GetPlayerByUserId(shooterId)
	local body = if shooter then Animals.ById[(shooter:GetAttribute("Body") or "") :: string] else nil
	local tier = if body then body.tier else 0
	local already = swapped[shooterId]
	local canSwap = shooter ~= nil and shooter:GetAttribute("InRun") == true and shooter:GetAttribute("Body") ~= "dragon"
	for _, entry in HerdView.entries do
		local rig = entry.rig
		if not rig then
			continue
		end
		local target: Target? = cache[entry]
		if not target then
			target = {
				species = entry.species,
				radius = entry.species.radius * entry.scale,
				possessable = false,
				model = nil,
				center = function(ahead: number)
					return Motion.center(entry.species, entry.scale, entry.state.leg, workspace:GetServerTimeNow() + ahead)
				end,
			}
			cache[entry] = target
		end
		local found = target :: Target
		found.possessable = Motion.canPossess(tier, entry.species.tier)
		found.model = rig.model
		visit(found)
	end
	for player, worn in Bodies.worn do
		local rig = worn.rig
		if canSwap and player ~= shooter and not (already and already[player.UserId]) and rig and player:GetAttribute("InRun") and player:GetAttribute("Body") ~= "dragon" then
			visit({
				species = rig.species,
				radius = rig.species.radius * (rig.height / rig.species.height),
				possessable = true,
				model = rig.model,
				center = function(_ahead: number)
					return rig.root.Position + Vector3.new(0, rig.height * 0.5, 0)
				end,
			})
		end
	end
end

return Targets
