--!strict
-- Formatage français des nombres. Module pur.

local Format = {}

local NBSP = "\u{00A0}"

-- 1234567 -> "1 234 567" ; au-delà du million : "12,3 M".
function Format.number(value: number): string
	local n = math.floor(math.max(0, value))
	if n >= 1e6 then
		local unit, suffix = 1e6, "M"
		if n >= 1e9 then
			unit, suffix = 1e9, "Md"
		end
		local text = string.format("%.1f", math.floor(n / unit * 10) / 10)
		text = (string.gsub(text, "%.0$", ""))
		return (string.gsub(text, "%.", ",")) .. NBSP .. suffix
	end
	local text = tostring(n)
	local count: number
	repeat
		text, count = string.gsub(text, "^(%d+)(%d%d%d)", "%1" .. NBSP .. "%2")
	until count == 0
	return text
end

-- 0.6 -> "0,6" ; 3 -> "3".
function Format.decimal(value: number): string
	local text = string.format("%.1f", value)
	text = (string.gsub(text, "%.0$", ""))
	return (string.gsub(text, "%.", ","))
end

-- 95 -> "1:35".
function Format.clock(seconds: number): string
	local s = math.max(0, math.ceil(seconds))
	return string.format("%d:%02d", s // 60, s % 60)
end

return Format
