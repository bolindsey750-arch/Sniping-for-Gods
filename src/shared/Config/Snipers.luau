--!nonstrict
-- Every rifle has its own look (`style`), voice (`sound`) and tracer.
-- sway: scope drift in degrees, lower is more accurate. bind: added to the binding chance.
local c = Color3.fromHex
local Snipers = {}

local function s(id, name, icon, price, power, range, delay, zoom, sway, luck, bind, style)
	return { id = id, name = name, icon = icon, price = price, power = power, range = range, delay = delay, zoom = zoom, sway = sway, luck = luck, bind = bind, style = style }
end

local list = {
	s("wooden", "Wooden Sniper", "🪵", 0, 5, 220, 1.05, 2.2, 1.1, 1, 0, { body = c("9B6A3F"), trim = c("5E3B1E"), glow = c("FFE0A3"), mat = "Wood", barrel = 3.4, shape = "plain" }),
	s("basic", "Basic Sniper", "🔫", 400, 12, 260, 1, 2.6, 0.95, 1.1, 0, { body = c("4C6A8A"), trim = c("20303F"), glow = c("8FD3FF"), mat = "SmoothPlastic", barrel = 3.8, shape = "plain" }),
	s("military", "Military Sniper", "🎖️", 12000, 32, 310, 0.95, 3, 0.8, 1.25, 0.01, { body = c("5B6B3A"), trim = c("2C331F"), glow = c("C7FF6B"), mat = "Metal", barrel = 4.4, shape = "tactical" }),
	s("golden", "Golden Sniper", "👑", 180000, 90, 350, 0.9, 3.2, 0.72, 1.5, 0.02, { body = c("FFC83D"), trim = c("A86A00"), glow = c("FFF0A8"), mat = "SmoothPlastic", barrel = 4.4, shape = "royal" }),
	s("frostfang", "Frostfang", "🧊", 2600000, 250, 390, 0.86, 3.4, 0.64, 1.8, 0.03, { body = c("9BE3FF"), trim = c("2E6FA8"), glow = c("E6FBFF"), mat = "Ice", barrel = 4.6, shape = "crystal" }),
	s("inferno", "Inferno Sniper", "🔥", 45000000, 720, 430, 0.82, 3.6, 0.58, 2.2, 0.04, { body = c("3A1512"), trim = c("FF5A1F"), glow = c("FFB14A"), mat = "Slate", barrel = 4.8, shape = "jagged" }),
	s("plasma", "Plasma Sniper", "🟣", 900000000, 2100, 470, 0.76, 3.8, 0.5, 2.8, 0.05, { body = c("2B2250"), trim = c("B14CFF"), glow = c("F07BFF"), mat = "SmoothPlastic", barrel = 5, shape = "coil" }),
	s("storm", "Stormcaller", "🌩️", 20000000000, 6200, 510, 0.7, 4, 0.44, 3.6, 0.06, { body = c("28406B"), trim = c("FFE14D"), glow = c("9CF1FF"), mat = "Metal", barrel = 5.2, shape = "fork" }),
	s("divine", "Divine Sniper", "😇", 500000000000, 19000, 560, 0.64, 4.3, 0.36, 4.8, 0.08, { body = c("FFFDF0"), trim = c("FFC93C"), glow = c("FFF7B0"), mat = "Marble", barrel = 5.4, shape = "winged" }),
	s("celestial", "Celestial Sniper", "🌌", 14000000000000, 60000, 610, 0.58, 4.6, 0.28, 6.5, 0.1, { body = c("1C1F5C"), trim = c("7DF9FF"), glow = c("B8A7FF"), mat = "Glass", barrel = 5.6, shape = "orbital" }),
	s("void", "Voidpiercer", "🕳️", 450000000000000, 200000, 660, 0.52, 5, 0.2, 9, 0.12, { body = c("0B0612"), trim = c("FF2E9A"), glow = c("8A2BFF"), mat = "Slate", barrel = 5.8, shape = "void" }),
	s("infinity", "Infinity Sniper", "♾️", 20000000000000000, 700000, 740, 0.45, 5.5, 0.1, 13, 0.15, { body = c("FFFFFF"), trim = c("FF7AE0"), glow = c("7DF9FF"), mat = "Neon", barrel = 6.2, shape = "infinity" }),
}

-- Seasonal rifles are "attuned": they always match the best regular rifle you own, plus a little.
-- That keeps them exciting forever without ever becoming a must-buy.
local seasonal = {
	s("frostbite", "Frostbite", "☃️", 0, 0, 0, 0, 0, 0, 0, 0, { body = c("F4FBFF"), trim = c("E23B4E"), glow = c("9BE7FF"), mat = "Ice", barrel = 5, shape = "candy" }),
	s("tidebreaker", "Tidebreaker", "🏄", 0, 0, 0, 0, 0, 0, 0, 0, { body = c("2FD6C3"), trim = c("FFB347"), glow = c("FFF29C"), mat = "SmoothPlastic", barrel = 5, shape = "wave" }),
	s("hexshot", "Hexshot", "🎃", 0, 0, 0, 0, 0, 0, 0, 0, { body = c("2A1636"), trim = c("FF7A18"), glow = c("9CFF3B"), mat = "Wood", barrel = 5, shape = "jagged" }),
	s("eggsniper", "Eggsecutor", "🐣", 0, 0, 0, 0, 0, 0, 0, 0, { body = c("FFC4E1"), trim = c("9BE8A8"), glow = c("FFF6A6"), mat = "SmoothPlastic", barrel = 5, shape = "orbital" }),
}

Snipers.Order, Snipers.Info = {}, {}
for i, data in ipairs(list) do
	data.order = i
	Snipers.Info[data.id] = data
	table.insert(Snipers.Order, data.id)
end
for _, data in ipairs(seasonal) do
	data.attuned = 1.1
	Snipers.Info[data.id] = data
end

-- Paid skins only change colours. No stats.
Snipers.Skins = {
	default = { name = "Original", icon = "🎯" },
	bubblegum = { name = "Bubblegum", icon = "🍬", pass = "SkinBubblegum", body = c("FF8AD4"), trim = c("7CE0FF"), glow = c("FFFFFF") },
	toxic = { name = "Toxic", icon = "☢️", pass = "SkinToxic", body = c("1E2B12"), trim = c("A6FF00"), glow = c("DBFF6B") },
	galaxy = { name = "Galaxy", icon = "🪐", pass = "SkinGalaxy", body = c("1B1140"), trim = c("FF5CE1"), glow = c("6BE8FF") },
	phantom = { name = "Phantom", icon = "👻", earned = "Capture 25 Legendary or better gods", body = c("DDE6F0"), trim = c("7F8FA6"), glow = c("FFFFFF") },
	trophy = { name = "Trophy", icon = "🏆", earned = "Collect 40 different gods", body = c("B8860B"), trim = c("FFF1B8"), glow = c("FFD700") },
}
Snipers.SkinOrder = { "default", "phantom", "trophy", "bubblegum", "toxic", "galaxy" }

return Snipers
