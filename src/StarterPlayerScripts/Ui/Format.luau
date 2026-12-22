--!strict
-- Formatage français des nombres. Module pur (aucun service Roblox).

local Format = {}

local NBSP = "\u{00A0}"
local UNITS = {
	{ size = 1e12, suffix = "Bn" },
	{ size = 1e9, suffix = "Md" },
	{ size = 1e6, suffix = "M" },
	{ size = 1e3, suffix = "k" },
}
local EPSILON = 1e-7

-- Tronque à `decimals` décimales, virgule française, sans zéros inutiles.
local function truncated(value: number, decimals: number): string
	local factor = 10 ^ decimals
	local floored = math.floor(value * factor + EPSILON) / factor
	local text = string.format(`%.{decimals}f`, floored)
	if decimals > 0 then
		text = (string.gsub(string.gsub(text, "0+$", ""), "%.$", ""))
	end
	return (string.gsub(text, "%.", ","))
end

-- 950 -> "950", 1234 -> "1,2 k", 3400000 -> "3,4 M" (toujours arrondi vers le bas).
function Format.compact(value: number): string
	local n = math.max(0, value)
	for _, unit in UNITS do
		if n >= unit.size then
			local scaled = n / unit.size
			return truncated(scaled, if scaled < 100 then 1 else 0) .. NBSP .. unit.suffix
		end
	end
	return truncated(n, 0)
end

-- Pour les revenus : garde une décimale sous 1000 (0,5 ; 71,5).
function Format.rate(value: number): string
	if value < 1000 then
		return truncated(math.max(0, value), 1)
	end
	return Format.compact(value)
end

function Format.multiplier(value: number): string
	return "×" .. truncated(value, 2)
end

function Format.decimal(value: number): string
	return truncated(value, 2)
end

return Format
