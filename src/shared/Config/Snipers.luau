--!nonstrict
-- Every rifle has its own look (`style`), voice (`sound`) and tracer.
local c = Color3.fromHex
local Snipers = {}

-- price in Glory. range in studs: how far a shot reaches. luck: multiplies the chance of rare sizes and variants.
-- delay: seconds between shots. zoom: how close the scope looks. sway: scope drift in degrees.
local function s(id, name, icon, price, range, delay, zoom, sway, luck, style)
	return { id = id, name = name, icon = icon, price = price, range = range, delay = delay, zoom = zoom, sway = sway, luck = luck, style = style }
end

local list = {
	s("wooden", "Olive Wood Rifle", "🌿", 0, 195, 1.15, 2.4, 1.1, 1, { body = c("9B6A3F"), trim = c("5E3B1E"), glow = c("FFE0A3"), mat = "Wood", barrel = 3.4, shape = "plain" }),
	s("basic", "Bronze Longshot", "🏺", 250, 230, 1.05, 2.8, 0.95, 1.4, { body = c("4C6A8A"), trim = c("20303F"), glow = c("8FD3FF"), mat = "SmoothPlastic", barrel = 3.8, shape = "plain" }),
	s("military", "Spartan Marksman", "🛡️", 6000, 340, 1, 3.4, 0.85, 2, { body = c("5B6B3A"), trim = c("2C331F"), glow = c("C7FF6B"), mat = "Metal", barrel = 4.4, shape = "tactical" }),
	s("golden", "Midas Touch", "👑", 70000, 385, 0.95, 3.8, 0.75, 2.8, { body = c("FFC83D"), trim = c("A86A00"), glow = c("FFF0A8"), mat = "SmoothPlastic", barrel = 4.4, shape = "royal" }),
	s("frostfang", "Frostfang", "🧊", 900000, 495, 0.9, 4.5, 0.66, 4, { body = c("9BE3FF"), trim = c("2E6FA8"), glow = c("E6FBFF"), mat = "Ice", barrel = 4.6, shape = "crystal" }),
	s("inferno", "Forge of Hephaestus", "🔥", 12000000, 620, 0.86, 5, 0.58, 5.5, { body = c("3A1512"), trim = c("FF5A1F"), glow = c("FFB14A"), mat = "Slate", barrel = 4.8, shape = "jagged" }),
	s("plasma", "Hecate's Whisper", "🔮", 150000000, 700, 0.8, 5.8, 0.5, 8, { body = c("2B2250"), trim = c("B14CFF"), glow = c("F07BFF"), mat = "SmoothPlastic", barrel = 5, shape = "coil" }),
	s("storm", "Stormcaller", "🌩️", 2200000000, 790, 0.75, 6.4, 0.44, 11, { body = c("28406B"), trim = c("FFE14D"), glow = c("9CF1FF"), mat = "Metal", barrel = 5.2, shape = "fork" }),
	s("divine", "Sun Chariot", "☀️", 40000000000, 880, 0.7, 7.2, 0.36, 16, { body = c("FFFDF0"), trim = c("FFC93C"), glow = c("FFF7B0"), mat = "Marble", barrel = 5.4, shape = "winged" }),
	s("celestial", "Star Weaver", "🌌", 700000000000, 975, 0.64, 7.8, 0.3, 23, { body = c("1C1F5C"), trim = c("7DF9FF"), glow = c("B8A7FF"), mat = "Glass", barrel = 5.6, shape = "orbital" }),
	s("void", "Voice of Chaos", "🕳️", 15000000000000, 1060, 0.56, 8.8, 0.22, 34, { body = c("0B0612"), trim = c("FF2E9A"), glow = c("8A2BFF"), mat = "Slate", barrel = 5.8, shape = "void" }),
	s("infinity", "Thread Cutter", "♾️", 400000000000000, 1150, 0.48, 9.6, 0.14, 50, { body = c("FFFFFF"), trim = c("FF7AE0"), glow = c("7DF9FF"), mat = "Neon", barrel = 6.2, shape = "infinity" }),
}

Snipers.Order, Snipers.Info = {}, {}
for i, data in ipairs(list) do
	data.order = i
	Snipers.Info[data.id] = data
	table.insert(Snipers.Order, data.id)
end
-- Colour sets for SniperForge.
Snipers.Skins = { default = { name = "Original" } }

return Snipers
