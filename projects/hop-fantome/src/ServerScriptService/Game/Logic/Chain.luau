--!strict
-- Règles pures d'une série : tir raté, échange, chance.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Balance = require(ReplicatedStorage.Config.Balance)

local Chain = {}

export type MissOutcome = "coeur" | "rate" | "temps"

-- Que se passe-t-il quand un tir en série ne possède rien ?
-- Le temps écoulé passe avant le cœur : il ne consomme jamais de cœur.
function Chain.onMiss(hearts: number, expired: boolean): MissOutcome
	if expired then
		return "temps"
	elseif hearts > 0 then
		return "coeur"
	end
	return "rate"
end

-- Un échange n'est possible qu'entre deux joueurs en série, une fois par paire.
function Chain.canSwap(shooterInRun: boolean, targetInRun: boolean, alreadySwapped: boolean): boolean
	return shooterInRun and targetInRun and not alreadySwapped
end

-- Multiplicateur de chance des variantes (moyenne du niveau "chance" des joueurs présents).
function Chain.luck(levels: { number }, moon: boolean): number
	local total = 0
	for _, level in levels do
		total += level
	end
	local average = if #levels > 0 then total / #levels else 0
	return (1 + 0.15 * average) * (if moon then Balance.Values.MOON_LUCK else 1)
end

return Chain
