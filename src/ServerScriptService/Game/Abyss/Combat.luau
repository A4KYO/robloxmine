--!strict
-- Coups de pioche au Gouffre : validation, dégâts, butin et améliorations.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Abyss = require(ReplicatedStorage.Config.Abyss)
local Net = require(ReplicatedStorage.Shared.Net)
local Rules = require(script.Parent.Parent.Logic.AbyssRules)
local MiningRules = require(script.Parent.Parent.Logic.MiningRules)
local Core = require(script.Parent.Core)
local Monsters = require(script.Parent.Monsters)
local Party = require(script.Parent.Party)

local SLACK = 1.5 -- marge de portée pour la latence
local BLAST_RADIUS = 9

local Combat = {}

function Combat.addPot(member: Core.Member, amount: number)
	member.pot += Rules.loot(amount, member.perks)
end

-- Relique pour chaque joueur à la mort du boss ; bonus de butin s'il les a toutes.
local function reward(run: Core.Run)
	for player, member in run.members do
		local id = Rules.relic(member.session.profile.relics, member.found, Core.rand(run))
		if id then
			table.insert(member.found, id)
			Net.AbyssFx:FireClient(player, "Relic", { id = id })
		else
			Combat.addPot(member, run.value)
		end
	end
end

local damage: (Core.Run, Core.Member, Core.Monster, number, boolean, boolean) -> ()

local function die(run: Core.Run, killer: Core.Member, monster: Core.Monster, direct: boolean)
	local boss = monster.kind == "roi"
	Monsters.remove(run, monster)
	Core.fx(run, "Die", { id = monster.id, pos = monster.pos, kind = monster.kind, boss = boss })
	for _, member in run.members do
		Combat.addPot(member, monster.share)
	end
	if monster.kind == "coffre" then
		return
	end
	local vampire = Rules.level(killer.perks, "vampire")
	if vampire > 0 then
		Party.heal(killer, 5 * vampire)
	end
	if boss then
		reward(run)
		-- Les sbires tombent avec leur roi (leur butin est acquis).
		for _, other in table.clone(run.monsters) do
			damage(run, killer, other, other.health, false, false)
		end
		return
	end
	local blast = Rules.level(killer.perks, "explosion")
	if direct and blast > 0 then
		local amount = math.ceil(Rules.baseDamage(killer.session.profile.pickaxe, killer.perks, killer.session.profile.relics) * 0.5 * blast)
		Core.fx(run, "Boom", { pos = monster.pos, radius = BLAST_RADIUS })
		for _, other in table.clone(run.monsters) do
			if Core.flat(other.pos, monster.pos) <= BLAST_RADIUS + Monsters.size(other.kind) / 2 then
				damage(run, killer, other, amount, false, false)
			end
		end
	end
end

damage = function(run: Core.Run, member: Core.Member, monster: Core.Monster, amount: number, crit: boolean, direct: boolean)
	if run.monsters[monster.id] ~= monster then
		return
	end
	monster.health = math.max(0, monster.health - amount)
	Monsters.publish(monster)
	Core.fx(run, "Hit", { id = monster.id, pos = monster.pos, damage = amount, crit = crit })
	if monster.health <= 0 then
		die(run, member, monster, direct)
	end
end

local function lightning(run: Core.Run, member: Core.Member, from: Vector3, first: Vector3, amount: number)
	local list: { Core.Monster } = {}
	for _, monster in run.monsters do
		if monster.kind ~= "coffre" then
			table.insert(list, monster)
		end
	end
	table.sort(list, function(a, b)
		return Core.flat(a.pos, first) < Core.flat(b.pos, first)
	end)
	local points = { from }
	local targets: { Core.Monster } = {}
	for i = 1, math.min(3, #list) do
		table.insert(targets, list[i])
		table.insert(points, list[i].pos)
	end
	if #targets == 0 then
		return
	end
	Core.fx(run, "Chain", { points = points })
	for _, monster in targets do
		damage(run, member, monster, amount, false, false)
	end
end

local function finite(value: number): boolean
	return value == value and math.abs(value) < 1e9
end

-- Ne fait confiance à rien : `direction` vient du client.
function Combat.swing(run: Core.Run, member: Core.Member, direction: unknown)
	if run.phase ~= "play" or typeof(direction) ~= "Vector3" then
		return
	end
	local v = direction :: Vector3
	if not (finite(v.X) and finite(v.Y) and finite(v.Z)) then
		return
	end
	local flat = Vector3.new(v.X, 0, v.Z)
	local root = Core.root(member)
	if flat.Magnitude < 1e-3 or not root or not Party.alive(member) then
		return
	end
	local accepted, nextSwing = MiningRules.cooldown(member.nextSwing, Core.now(), Rules.cooldown(member.perks))
	if not accepted then
		return
	end
	member.nextSwing = nextSwing

	local aim = flat.Unit
	local cone = math.cos(math.rad(Abyss.Swing.angle))
	local hits: { Core.Monster } = {}
	for _, monster in run.monsters do
		local offset = Vector3.new(monster.pos.X - root.Position.X, 0, monster.pos.Z - root.Position.Z)
		local distance = offset.Magnitude
		local half = Monsters.size(monster.kind) / 2
		if distance <= Abyss.Swing.range + half + SLACK and (distance <= half + 1 or offset.Unit:Dot(aim) >= cone) then
			table.insert(hits, monster)
		end
	end
	if #hits == 0 then
		return
	end
	member.swings += 1
	local profile = member.session.profile
	local first = hits[1].pos
	for _, monster in hits do
		local amount, crit = Rules.hit(profile.pickaxe, member.perks, profile.relics, Core.rand(run))
		if monster.kind == "coffre" then
			amount, crit = 1, false
		elseif Monsters.size(monster.kind) <= 5 then
			monster.push = aim * 24
		end
		damage(run, member, monster, amount, crit, true)
	end
	local bolt = Rules.level(member.perks, "foudre")
	if bolt > 0 and member.swings % 4 == 0 then
		local amount = math.ceil(Rules.baseDamage(profile.pickaxe, member.perks, profile.relics) * (0.5 + 0.5 * bolt))
		lightning(run, member, root.Position, first, amount)
	end
end

return Combat
