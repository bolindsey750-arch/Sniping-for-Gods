--!nonstrict
-- Rarity ladder. `oneIn` is the base chance at x1 luck; `cap` is the most a rarity can ever reach.
local Rarities = {}

Rarities.Order = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythical", "Divine", "Celestial", "SECRET" }

local c = Color3.fromHex
Rarities.Info = {
	Common = { tier = 1, oneIn = 1, cap = 1, income = 1, resolve = 1, bind = 1, flee = 25, speed = 0.6, color = c("C9D6DF"), color2 = c("8FA3B0"), hue = "calm" },
	Uncommon = { tier = 2, oneIn = 4, cap = 0.6, income = 2, resolve = 1.6, bind = 0.97, flee = 25, speed = 0.75, color = c("6BE675"), color2 = c("2FA84F") },
	Rare = { tier = 3, oneIn = 16, cap = 0.45, income = 4.5, resolve = 2.6, bind = 0.9, flee = 25, speed = 0.9, color = c("4DB8FF"), color2 = c("1F6FE0") },
	Epic = { tier = 4, oneIn = 90, cap = 0.3, income = 11, resolve = 4.2, bind = 0.8, flee = 28, speed = 1.05, color = c("C06BFF"), color2 = c("7A2BE0") },
	Legendary = { tier = 5, oneIn = 600, cap = 0.18, income = 28, resolve = 7, bind = 0.7, flee = 32, speed = 1.2, color = c("FFC52E"), color2 = c("FF8A00") },
	Mythical = { tier = 6, oneIn = 5000, cap = 0.08, income = 75, resolve = 11, bind = 0.6, flee = 38, speed = 1.35, color = c("FF4D6D"), color2 = c("B3003C") },
	Divine = { tier = 7, oneIn = 50000, cap = 0.03, income = 220, resolve = 18, bind = 0.5, flee = 60, speed = 1.45, shared = true, color = c("FFF3A6"), color2 = c("FFB300") },
	Celestial = { tier = 8, oneIn = 600000, cap = 0.012, income = 700, resolve = 28, bind = 0.42, flee = 75, speed = 1.55, shared = true, color = c("7DF9FF"), color2 = c("6A5CFF") },
	SECRET = { tier = 9, oneIn = 8000000, cap = 0.004, income = 2500, resolve = 45, bind = 0.35, flee = 90, speed = 1.6, shared = true, color = c("FF3DF2"), color2 = c("1A0033") },
}

-- Blessings are rolled when a god is captured. Luck helps, but only by its square root.
Rarities.BlessingOrder = { "None", "Gilded", "Astral", "Prismatic" }
Rarities.Blessings = {
	None = { mult = 1, label = "", color = c("FFFFFF") },
	Gilded = { mult = 2, oneIn = 20, cap = 0.3, label = "Gilded", color = c("FFD23F") },
	Astral = { mult = 5, oneIn = 160, cap = 0.12, label = "Astral", color = c("8C7BFF") },
	Prismatic = { mult = 15, oneIn = 2500, cap = 0.03, label = "Prismatic", color = c("FF7AE0") },
}

function Rarities.get(name: string)
	return Rarities.Info[name]
end

return Rarities
