--!strict
-- Envoie à chaque joueur l'état de son expédition, seulement quand il change.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)
local Rules = require(script.Parent.Parent.Logic.AbyssRules)
local Core = require(script.Parent.Core)
local Floors = require(script.Parent.Floors)
local Monsters = require(script.Parent.Monsters)

local Report = {}

function Report.send(run: Core.Run, member: Core.Member)
	local state: Types.AbyssState = {
		runId = run.id,
		floor = run.floor,
		room = run.room,
		phase = run.phase,
		endsAt = run.endsAt,
		center = run.center,
		biome = run.biome,
		party = Floors.party(run),
		remaining = Monsters.count(run),
		pot = math.floor(member.pot),
		nextValue = Rules.value(run.floor + 1),
		perks = table.clone(member.perks),
		offers = table.clone(member.offers),
		relics = table.clone(member.found),
		choice = member.choice,
	}
	local perks = {}
	for id, level in member.perks do
		table.insert(perks, id .. level)
	end
	table.sort(perks)
	local signature = table.concat({
		run.floor, run.phase, run.endsAt, state.party, state.remaining, state.pot, member.choice,
		table.concat(member.offers, ","), table.concat(member.found, ","), table.concat(perks, ","),
	}, "|")
	if signature ~= member.sent then
		member.sent = signature
		Net.AbyssState:FireClient(member.player, state)
	end
end

return Report
