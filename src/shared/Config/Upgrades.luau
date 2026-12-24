--!nonstrict
-- Glory upgrades reset when you Ascend. Star perks are permanent.
-- `value(level)` is the live multiplier or bonus; the UI and the server both read it from here.
local Upgrades = {}

local function pct(x)
	return string.format("+%d%%", math.floor(x * 100 + 0.5))
end
local function mult(x)
	return string.format("x%.2f", x)
end

Upgrades.Order = { "luck", "power", "glory", "passive", "bind", "speed", "crit", "range", "walk" }
Upgrades.Info = {
	luck = { name = "Luck", icon = "🍀", desc = "Rarer gods appear for you", max = 100, base = 60, growth = 1.42, value = function(l) return 1 + 0.06 * l end, show = mult },
	power = { name = "Sniper Power", icon = "💥", desc = "Break a god's shield faster", max = 100, base = 45, growth = 1.36, value = function(l) return 1 + 0.12 * l end, show = mult },
	glory = { name = "Glory Bonus", icon = "💎", desc = "More Glory from captures", max = 80, base = 90, growth = 1.42, value = function(l) return 1 + 0.1 * l end, show = mult },
	passive = { name = "Shrine Income", icon = "🏛️", desc = "More Glory from gods in your base", max = 80, base = 120, growth = 1.45, value = function(l) return 1 + 0.1 * l end, show = mult },
	bind = { name = "Capture Chance", icon = "🎯", desc = "Added to every capture chance", max = 25, base = 400, growth = 2.4, value = function(l) return 0.008 * l end, show = pct },
	speed = { name = "Shooting Speed", icon = "⏱️", desc = "Reload faster between shots", max = 30, base = 300, growth = 2.1, value = function(l) return 1 + 0.03 * l end, show = mult },
	crit = { name = "Critical Capture", icon = "✨", desc = "Chance for a x5 hit that always captures on a break", max = 40, base = 500, growth = 1.85, value = function(l) return 0.03 + 0.005 * l end, show = pct },
	range = { name = "Range", icon = "🔭", desc = "Shoot gods from further away", max = 25, base = 200, growth = 1.8, value = function(l) return 1 + 0.03 * l end, show = mult },
	walk = { name = "Move Speed", icon = "👟", desc = "Run around the island faster", max = 20, base = 150, growth = 2, value = function(l) return 18 + l end, show = function(x) return string.format("%d speed", x) end },
}

-- cost(level) is the star price of going from level to level+1
Upgrades.StarOrder = { "starLuck", "starGlory", "starPower", "starSlots", "starOffline", "starHead", "starCharm" }
Upgrades.Stars = {
	starLuck = { name = "Eternal Luck", icon = "🍀", desc = "Permanent luck", max = 50, cost = function(l) return 1 + l // 2 end, value = function(l) return 1 + 0.2 * l end, show = mult },
	starGlory = { name = "Eternal Glory", icon = "💎", desc = "Permanent Glory from everything", max = 50, cost = function(l) return 1 + l // 2 end, value = function(l) return 1 + 0.25 * l end, show = mult },
	starPower = { name = "Eternal Power", icon = "💥", desc = "Permanent sniper power", max = 50, cost = function(l) return 1 + l // 2 end, value = function(l) return 1 + 0.25 * l end, show = mult },
	starSlots = { name = "Extra Pedestals", icon = "🏛️", desc = "Permanent god slots in your base", max = 5, cost = function(l) return 3 + 2 * l end, value = function(l) return l end, show = function(x) return string.format("+%d slots", x) end },
	starOffline = { name = "Night Watch", icon = "🌙", desc = "Hours of offline income", max = 8, cost = function(l) return 1 + l end, value = function(l) return 4 + l end, show = function(x) return string.format("%d hours", x) end },
	starHead = { name = "Head Start", icon = "🚀", desc = "Glory you begin with after an Ascension", max = 10, cost = function(l) return 2 + l end, value = function(l) return if l == 0 then 0 else 500 * 6 ^ (l - 1) end, show = function(x) return "💎 " .. require(script.Parent.Parent.NumberFormat).short(x) end },
	starCharm = { name = "Charm Pouch", icon = "🧿", desc = "Charm slots", max = 2, cost = function(l) return 5 + 10 * l end, value = function(l) return 1 + l end, show = function(x) return string.format("%d slots", x) end },
}

return Upgrades
