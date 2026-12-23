--!strict
local NumberFormat = {}
local SUFFIX = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc" }

function NumberFormat.short(n: number): string
	if n ~= n then return "0" end
	if n < 0 then return "-" .. NumberFormat.short(-n) end
	if n < 1000 then
		if n < 10 and n % 1 > 0.05 then return string.format("%.1f", n) end
		return tostring(math.floor(n + 1e-6))
	end
	local tier = math.min(math.floor(math.log10(n) / 3 + 1e-9), #SUFFIX - 1)
	local v = n / 10 ^ (tier * 3)
	if v < 10 then
		return string.format("%.2f%s", math.floor(v * 100) / 100, SUFFIX[tier + 1])
	elseif v < 100 then
		return string.format("%.1f%s", math.floor(v * 10) / 10, SUFFIX[tier + 1])
	end
	return string.format("%d%s", math.floor(v), SUFFIX[tier + 1])
end

function NumberFormat.oneIn(p: number): string
	if p <= 0 then return "-" end
	return "1 in " .. NumberFormat.short(math.max(1, math.floor(1 / p + 0.5)))
end

-- Odds as a percentage with at least four significant digits, which Roblox's odds policy asks for.
function NumberFormat.percent(p: number): string
	local x = p * 100
	if x >= 10 then return string.format("%.2f%%", x) end
	if x >= 1 then return string.format("%.3f%%", x) end
	if x <= 0 then return "0%" end
	local digits = math.min(12, 3 - math.floor(math.log10(x)))
	return string.format("%." .. digits .. "f%%", x)
end

function NumberFormat.time(s: number): string
	s = math.max(0, math.floor(s))
	if s >= 86400 then return string.format("%dd %dh", s // 86400, s % 86400 // 3600) end
	if s >= 3600 then return string.format("%dh %02dm", s // 3600, s % 3600 // 60) end
	return string.format("%d:%02d", s // 60, s % 60)
end

return NumberFormat
