--!nonstrict
-- The nine rarities, the sizes and the variants. Every number that shapes the odds or the rewards lives here,
-- in Zones.luau (what walks where) and in Snipers.luau (luck and range).
local Rarities = {}
local c = Color3.fromHex

-- weight: how often a god of this rarity steps out of a portal, compared to the others in its zone
-- income: Glory per second of a normal god in the first zone
-- walk:   walking speed compared to normal (rare gods give you a little more time)
Rarities.Order = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Divine", "Godlike", "Secret" }
Rarities.Info = {
	Common = { tier = 1, weight = 1, income = 1, walk = 1, color = c("C9D6DF"), color2 = c("8FA3B0") },
	Uncommon = { tier = 2, weight = 1 / 3, income = 2.5, walk = 1.05, color = c("6BE675"), color2 = c("2FA84F") },
	Rare = { tier = 3, weight = 1 / 12, income = 7, walk = 1.1, color = c("4DB8FF"), color2 = c("1F6FE0") },
	Epic = { tier = 4, weight = 1 / 60, income = 24, walk = 1.05, color = c("C06BFF"), color2 = c("7A2BE0") },
	Legendary = { tier = 5, weight = 1 / 350, income = 90, walk = 0.95, color = c("FFC52E"), color2 = c("FF8A00") },
	Mythic = { tier = 6, weight = 1 / 2500, income = 420, walk = 0.85, color = c("FF4D6D"), color2 = c("B3003C") },
	Divine = { tier = 7, weight = 1 / 15000, income = 2000, walk = 0.75, color = c("FFF3A6"), color2 = c("FFB300") },
	Godlike = { tier = 8, weight = 1 / 60000, income = 9000, walk = 0.7, color = c("7DF9FF"), color2 = c("6A5CFF") },
	Secret = { tier = 9, weight = 1 / 250000, income = 50000, walk = 0.65, color = c("FF3DF2"), color2 = c("5A1A8C") },
}

-- THE THREAD OF FATE: the first thing that is rolled after a hit. It multiplies your luck for this one god.
Rarities.Threads = {
	{ name = "Silver Thread", mult = 1, chance = 0.56, color = c("DDE6F0") },
	{ name = "Golden Thread", mult = 2, chance = 0.27, color = c("FFD23F") },
	{ name = "Crimson Thread", mult = 5, chance = 0.12, color = c("FF4D6D") },
	{ name = "Astral Thread", mult = 12, chance = 0.04, color = c("9C7BFF") },
	{ name = "Thread of the Fates", mult = 30, chance = 0.01, color = c("7DF9FF") },
}

-- chance: at x1 luck. cap: the most luck can make of it. scale: how much bigger the god really is.
-- Rolled from the rarest down; the first one that hits is the result.
Rarities.Sizes = {
	{ name = "Normal", mult = 1, scale = 1, color = c("FFFFFF") },
	{ name = "Big", mult = 1.6, scale = 1.25, chance = 1 / 6, cap = 0.5, color = c("9BE7FF") },
	{ name = "Huge", mult = 3, scale = 1.55, chance = 1 / 40, cap = 0.35, color = c("6BE675") },
	{ name = "Colossal", mult = 8, scale = 1.95, chance = 1 / 400, cap = 0.2, color = c("FFB02E") },
	{ name = "Titanic", mult = 25, scale = 2.5, chance = 1 / 5000, cap = 0.08, color = c("FF4D6D") },
}
Rarities.Variants = {
	{ name = "Mortal", label = "", mult = 1, color = c("FFFFFF") },
	{ name = "Gilded", label = "Gilded", mult = 2, chance = 1 / 14, cap = 0.4, color = c("FFD23F") },
	{ name = "Astral", label = "Astral", mult = 5, chance = 1 / 110, cap = 0.25, color = c("A98BFF") },
	{ name = "Prismatic", label = "Prismatic", mult = 15, chance = 1 / 900, cap = 0.12, color = c("FF8AE6") },
	{ name = "Primordial", label = "Primordial", mult = 60, chance = 1 / 12000, cap = 0.04, color = c("FF5A2E") },
}

function Rarities.get(name: string) return Rarities.Info[name] end
return Rarities
