--!strict

local MiningRules = {}

MiningRules.Range = 13 -- portée affichée au client
MiningRules.RangeSlack = 4 -- marge serveur pour la latence
MiningRules.LatencyTolerance = 0.2
MiningRules.MinShare = 0.25

-- Cadence avec tolérance : un coup peut arriver un peu tôt, mais la moyenne reste bornée.
-- Renvoie : accepté ?, prochaine date autorisée.
function MiningRules.cooldown(nextAllowed: number, now: number, cooldown: number): (boolean, number)
	if now < nextAllowed - MiningRules.LatencyTolerance then
		return false, nextAllowed
	end
	return true, math.max(nextAllowed, now) + cooldown
end

-- Joueurs ayant fait au moins 25 % des dégâts ; à défaut (6 joueurs à parts égales), le meilleur.
function MiningRules.rewarded(damage: { [number]: number }): { number }
	local total = 0
	for _, amount in damage do
		total += amount
	end
	local result = {}
	local best: number? = nil
	for id, amount in damage do
		if total > 0 and amount / total >= MiningRules.MinShare then
			table.insert(result, id)
		end
		if best == nil or amount > damage[best] then
			best = id
		end
	end
	if #result == 0 and best ~= nil then
		table.insert(result, best)
	end
	table.sort(result)
	return result
end

return MiningRules
