--!strict
-- Série quotidienne en jours calendaires UTC (GDD §4.9).

local Daily = {}

function Daily.day(unixTime: number): number
	return math.floor(unixTime / 86400)
end

-- Renvoie : réclamable aujourd'hui ?, jour (1..maxDay) de la prochaine récompense.
function Daily.status(streak: number, lastDay: number, today: number, maxDay: number): (boolean, number)
	local following = math.min(streak + 1, maxDay)
	if lastDay >= today then
		return false, following
	end
	if lastDay == today - 1 then
		return true, following
	end
	return true, 1
end

return Daily
