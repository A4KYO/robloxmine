--!strict
-- Tout ce qu'un fantôme peut toucher : animaux sauvages et joueurs dans un corps.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)
local Motion = require(ReplicatedStorage.Shared.Motion)
local Me = require(script.Parent.Me)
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

function Targets.each(visit: (Target) -> ())
	local tier = Me.tier()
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
		if player ~= Players.LocalPlayer and rig and player:GetAttribute("InRun") then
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
