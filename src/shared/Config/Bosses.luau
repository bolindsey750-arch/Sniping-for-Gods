--!nonstrict
-- One boss per zone, each with its own lair, look and attacks. Lairs are in Places.luau.
-- Bosses count hits, not power, so new and strong players help equally.
--   strikes (what `kind` means)
--     rain    circles under players, plus `extra` random ones, radius r
--     lines   n long strips across the arena, w wide
--     fan     n strips that all start at the boss
--     nova    one big circle around the boss, radius r
--     shelter the whole arena EXCEPT n safe circles, radius r
local hex = Color3.fromHex
local Bosses = {}

Bosses.HitsBase = 36 -- for the first player in the fight
Bosses.HitsPerExtra = 24 -- added when each extra player lands a first hit
Bosses.Seconds = 180 -- time limit
Bosses.WakeSeconds = 2 -- how long somebody has to stand in the arena
Bosses.EmptySeconds = 14 -- the boss falls asleep again when the lair has been empty this long
Bosses.RestAfterWin = 240
Bosses.RestAfterLoss = 20
Bosses.MinHits = 3 -- hits needed to earn the reward
Bosses.Damage = 34 -- out of 100 health
Bosses.StrikeEvery, Bosses.AngryEvery, Bosses.AngryAt = 4.2, 3, 0.4 -- faster below 40% health
Bosses.Warning, Bosses.AngryWarning = 1.9, 1.5 -- seconds you get to step out of the red
Bosses.FirstReward = { minutes = 12, stars = 2, luckPotions = 1 } -- the first win of the day against each boss
Bosses.Reward = { minutes = 4 }

Bosses.Order = { "kraken", "ammit", "fenrir", "cerberus", "typhon", "bakunawa" }
Bosses.Info = {
	kraken = {
		name = "The Kraken", icon = "🐙", zone = "beach", place = "tides", rarity = "Epic", pantheon = "Norse",
		lore = "Sailors thought it was an island. Then it blinked.", roar = "The pool begins to bubble...",
		strikes = { { kind = "rain", r = 7, extra = 2, name = "Tentacle Slam" }, { kind = "lines", n = 2, w = 9, name = "Tidal Wave" } },
		scale = 3.3, roam = 6, feet = 2.3,
		recipe = { skin = "9B4DB8", main = "5E2A84", trim = "FF9EC7", glow = "7DF9FF", hs = "none", body = "kraken", head = "none", noarms = true },
	},
	ammit = {
		name = "Ammit the Devourer", icon = "🐊", zone = "desert", place = "pyramid", rarity = "Legendary", pantheon = "Egyptian",
		lore = "Part crocodile, part lion, part hippo, all appetite.", roar = "Something hungry stirs in the dark...",
		strikes = { { kind = "nova", r = 21, name = "Heart Hunger" }, { kind = "rain", r = 8, extra = 3, name = "Sand Burst" }, { kind = "lines", n = 3, w = 8, name = "Sandstorm" } },
		scale = 3.6, roam = 14,
		recipe = { skin = "6FA04E", main = "E0A756", trim = "8A3F1D", glow = "FFC93C", hs = "none", body = "beast4", head = "ammit", noarms = true },
	},
	fenrir = {
		name = "Fenrir", icon = "🐺", zone = "frozen", place = "castle", rarity = "Legendary", pantheon = "Norse",
		lore = "The gods needed a magic ribbon to hold him. It snapped.", roar = "A howl shakes the castle...",
		strikes = { { kind = "rain", r = 7, extra = 4, name = "Icicle Rain" }, { kind = "nova", r = 18, name = "Howl" }, { kind = "fan", n = 5, w = 6, name = "Frozen Claws" } },
		scale = 3.6, roam = 9,
		recipe = { skin = "A9C4D6", main = "5B7A94", trim = "E8F8FF", glow = "6FE9FF", hs = "none", body = "beast4", head = "wolf", back = "ice", noarms = true },
	},
	cerberus = {
		name = "Cerberus", icon = "🐕", zone = "underworld", place = "skull", rarity = "Mythical", pantheon = "Greek",
		lore = "Three heads. Not one of them wants to be petted.", roar = "Three growls, all at once...",
		strikes = { { kind = "fan", n = 3, w = 9, name = "Triple Fire Breath" }, { kind = "rain", r = 7, extra = 4, name = "Falling Embers" }, { kind = "fan", n = 6, w = 6, name = "Hellfire Ring" } },
		scale = 3.7, roam = 8,
		recipe = { skin = "4A3038", main = "2B1D26", trim = "FF5A2E", glow = "FFB52E", hs = "none", body = "beast4", head = "cerberus", back = "flame", noarms = true },
	},
	typhon = {
		name = "Typhon, Father of Monsters", icon = "🌪️", zone = "olympus", place = "colosseum", rarity = "Divine", pantheon = "Greek",
		lore = "Even Zeus had to try twice.", roar = "The sky goes dark over the colosseum...",
		strikes = { { kind = "rain", r = 6, extra = 6, name = "Lightning" }, { kind = "shelter", n = 3, r = 8, name = "Cyclone" }, { kind = "lines", n = 3, w = 7, name = "Storm Front" } },
		scale = 3.4, roam = 10,
		recipe = { skin = "7E93AD", main = "33415C", trim = "FFC93C", glow = "8FE9FF", hair = "8FE9FF", hs = "flame", beard = "long", body = "typhon", head = "titan", wings = "bat", r = "bolt", l = "bolt", x = { "stormring" } },
	},
	bakunawa = {
		name = "Bakunawa, Moon Eater", icon = "🌙", zone = "celestial", place = "observatory", rarity = "Celestial", pantheon = "Visayan",
		lore = "There used to be seven moons.", roar = "The stars go out, one by one...",
		strikes = { { kind = "shelter", n = 2, r = 7, name = "Moonfall" }, { kind = "fan", n = 8, w = 4.5, name = "Starlight" }, { kind = "rain", r = 6, extra = 5, name = "Falling Stars" } },
		scale = 3, roam = 6,
		recipe = { skin = "3F6FD6", main = "22306B", trim = "C9BFFF", glow = "9FF3FF", hs = "none", body = "wyrm", head = "dragon", crown = "bighorns", wings = "energy", noarms = true },
	},
}
Bosses.ByZone = {}
for _, id in ipairs(Bosses.Order) do
	local b = Bosses.Info[id]
	b.id, b.boss = id, true
	b.tag = string.match(string.gsub(b.name, "^The ", ""), "^%a+") -- one word, for small buttons
	b.short = string.match(b.name, "^[^,]+")
	Bosses.ByZone[b.zone] = id
end

return Bosses
