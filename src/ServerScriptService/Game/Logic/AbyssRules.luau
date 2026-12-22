--!strict
-- Règles du Gouffre : calculs purs, sans service Roblox. `rand` renvoie un nombre dans [0, 1).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Abyss = require(ReplicatedStorage.Config.Abyss)
local Economy = require(ReplicatedStorage.Config.Economy)

export type Perks = { [string]: number }
export type Rand = () -> number

local Rules = {}

local BASE_SPEED = 16
Rules.MaxAlive = 14

local function round(value: number): number
	return math.floor(value + 0.5)
end

local function level(perks: Perks, id: string): number
	return perks[id] or 0
end
Rules.level = level

function Rules.has(relics: { string }, id: string): boolean
	return table.find(relics, id) ~= nil
end

-- Étage 1 : combat ; boss tous les BossEvery ; jamais deux fois de suite la même salle spéciale.
function Rules.room(floor: number, previous: string, rand: Rand): string
	if floor % Abyss.BossEvery == 0 then
		return "boss"
	end
	if floor == 1 then
		return "combat"
	end
	local total = 0
	for _, room in Abyss.Rooms do
		if room.id == "combat" or room.id ~= previous then
			total += room.weight
		end
	end
	local pick = rand() * total
	for _, room in Abyss.Rooms do
		if room.id == "combat" or room.id ~= previous then
			pick -= room.weight
			if pick < 0 then
				return room.id
			end
		end
	end
	return "combat"
end

-- Liste des monstres d'un étage (clés de Abyss.Monsters).
function Rules.composition(floor: number, party: number, boss: boolean, rand: Rand): { string }
	local list = {}
	if boss then
		table.insert(list, "roi")
		for _ = 1, math.min(1 + floor // Abyss.BossEvery + party - 1, Rules.MaxAlive - 1) do
			table.insert(list, "blob")
		end
		return list
	end
	local count = if floor == 1 then 5 else math.min(4 + floor + party - 1, Rules.MaxAlive)
	local kinds, total = {}, 0
	for _, kind in { "blob", "chauve", "mage", "golem" } do
		local def = Abyss.Monsters[kind]
		if floor >= def.from then
			table.insert(kinds, kind)
			total += def.weight
		end
	end
	for _ = 1, count do
		local pick = rand() * total
		for _, kind in kinds do
			pick -= Abyss.Monsters[kind].weight
			if pick < 0 then
				table.insert(list, kind)
				break
			end
		end
	end
	return list
end

function Rules.health(kind: string, floor: number, party: number): number
	local base = Abyss.Monsters[kind].health * Abyss.Growth.health ^ (floor - 1)
	return math.max(1, round(base * (1 + Abyss.PartyHealth * (party - 1))))
end

function Rules.scaledDamage(base: number, floor: number): number
	return round(base * Abyss.Growth.damage ^ (floor - 1))
end

function Rules.value(floor: number): number
	local value = round(Abyss.FloorValue * Abyss.Growth.value ^ (floor - 1))
	return if floor % Abyss.BossEvery == 0 then value * Abyss.BossValue else value
end

function Rules.killShare(value: number, monsters: number): number
	return value * Abyss.KillShare / math.max(monsters, 1)
end

function Rules.endShare(value: number): number
	return value * (1 - Abyss.KillShare)
end

function Rules.loot(amount: number, perks: Perks): number
	return amount * (1 + 0.25 * level(perks, "butin"))
end

function Rules.baseDamage(pickaxe: number, perks: Perks, relics: { string }): number
	local damage = Abyss.Damage[pickaxe] * (1 + 0.3 * level(perks, "force"))
	return if Rules.has(relics, "gant") then damage * 1.2 else damage
end

-- Dégâts d'un coup : renvoie (dégâts, critique ?).
function Rules.hit(pickaxe: number, perks: Perks, relics: { string }, rand: Rand): (number, boolean)
	local chance = Abyss.Crit.chance + 0.15 * level(perks, "critique")
	if Rules.has(relics, "oeil") then
		chance += 0.1
	end
	local crit = rand() < chance
	local damage = Rules.baseDamage(pickaxe, perks, relics)
	if crit then
		damage *= Abyss.Crit.multiplier
	end
	return math.max(1, round(damage)), crit
end

function Rules.cooldown(perks: Perks): number
	return Abyss.Swing.cooldown / (1 + 0.18 * level(perks, "rapidite"))
end

function Rules.maxHealth(perks: Perks, relics: { string }): number
	local relic = if Rules.has(relics, "coeur_roche") then 25 else 0
	return Abyss.PlayerHealth + 30 * level(perks, "coeur") + relic
end

function Rules.walkSpeed(relics: { string }, vitesse: number): number
	return BASE_SPEED + (if Rules.has(relics, "plume") then 3 else 0) + 2.5 * vitesse
end

-- Trois améliorations distinctes parmi celles qui ne sont pas au maximum.
function Rules.offers(perks: Perks, rand: Rand): { string }
	local pool: { string } = {}
	for _, perk in Abyss.Perks do
		if level(perks, perk.id) < perk.max then
			table.insert(pool, perk.id)
		end
	end
	local offers: { string } = {}
	while #offers < 3 and #pool > 0 do
		local index = math.floor(rand() * #pool) + 1
		table.insert(offers, pool[index])
		table.remove(pool, index)
	end
	return offers
end

-- Relique ni possédée ni déjà trouvée ; nil s'il n'en reste pas.
function Rules.relic(owned: { string }, found: { string }, rand: Rand): string?
	local pool: { string } = {}
	for _, relic in Abyss.Relics do
		if not Rules.has(owned, relic.id) and not Rules.has(found, relic.id) then
			table.insert(pool, relic.id)
		end
	end
	return pool[math.floor(rand() * #pool) + 1]
end

-- Pièces touchées en rapportant `pot`.
function Rules.gain(pot: number, rebirths: number, friends: number, relics: { string }): number
	local lantern = if Rules.has(relics, "lanterne") then 1.1 else 1
	return math.floor(pot * Economy.multiplier(rebirths, friends) * lantern + 1e-6)
end

function Rules.fallPot(pot: number, relics: { string }): number
	return pot * (if Rules.has(relics, "corde") then 0.5 else Abyss.KeepOnDeath)
end

return Rules
