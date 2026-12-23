--!nonstrict
-- Seasons switch on by date (UTC). Admins can force one on. `from`/`to` are {month, day}.
local c = Color3.fromHex
local Seasons = {}

Seasons.Order = { "winter", "christmas", "summer", "halloween", "easter" }
Seasons.GodChance = 0.12 -- share of sightings that are seasonal while a season is on
Seasons.TargetChance = 0.07 -- share that are event targets, worth bonus tokens

Seasons.Info = {
	winter = { name = "Winter Event", icon = "❄️", from = { 12, 1 }, to = { 2, 28 }, token = "Snowflakes", tokenIcon = "❄️", treasure = "gift", target = "snowman", color = c("9BE7FF"), snow = true, particles = "snow", grass = c("D8E6F0"), leaf = c("EAF6FF"), sniper = "frostbite", charm = "snowglobe", decor = "snowman" },
	christmas = { name = "Christmas Event", icon = "🎄", parent = "winter", from = { 12, 14 }, to = { 1, 4 }, token = "Snowflakes", tokenIcon = "❄️", treasure = "gift", target = "snowman", color = c("FF5C6B"), snow = true, particles = "snow", grass = c("D8E6F0"), leaf = c("EAF6FF"), decor = "pinetree", lights = true },
	summer = { name = "Summer Event", icon = "🌞", from = { 6, 1 }, to = { 8, 31 }, token = "Seashells", tokenIcon = "🐚", treasure = "shell", target = "beachball", color = c("FFC24D"), particles = "sun", sniper = "tidebreaker", charm = "conch", decor = "sandcastle" },
	halloween = { name = "Halloween Event", icon = "🎃", from = { 10, 10 }, to = { 11, 3 }, token = "Candy", tokenIcon = "🍬", treasure = "candy", target = "pumpkin", color = c("FF7A18"), particles = "bats", night = true, leaf = c("D9731A"), sniper = "hexshot", charm = "jack", decor = "pumpkins" },
	easter = { name = "Easter Event", icon = "🐣", from = { 3, 20 }, to = { 4, 28 }, token = "Eggs", tokenIcon = "🥚", treasure = "egg", target = "egg", color = c("FFB3D9"), particles = "petals", leaf = c("FFC4E1"), sniper = "eggsniper", charm = "carrot", decor = "eggs" },
}

-- What the event shop sells for tokens. Seasons add their own sniper, charm and decoration.
Seasons.Shop = {
	{ id = "luckPotion", name = "Luck Potion", icon = "🍀", desc = "x2 luck for 15 minutes", price = 40, give = { luckPotions = 1 } },
	{ id = "gloryPotion", name = "Glory Potion", icon = "🧪", desc = "x2 Glory for 15 minutes", price = 30, give = { gloryPotions = 1 } },
	{ id = "stars", name = "Star", icon = "⭐", desc = "1 star for permanent perks", price = 90, give = { stars = 1 } },
}
Seasons.SniperPrice, Seasons.CharmPrice, Seasons.DecorPrice = 600, 450, 200
-- Exclusive collection reward: capture every god of the season.
Seasons.SetReward = { stars = 10, luckPotions = 5 }

function Seasons.isActive(id: string, now: number): boolean
	local s = Seasons.Info[id]
	local d = os.date("!*t", now)
	local today = d.month * 100 + d.day
	local from, to = s.from[1] * 100 + s.from[2], s.to[1] * 100 + s.to[2]
	if from <= to then
		return today >= from and today <= to
	end
	return today >= from or today <= to
end

function Seasons.endsAt(id: string, now: number): number
	local s = Seasons.Info[id]
	local d = os.date("!*t", now)
	local stamp = os.time({ year = d.year, month = s.to[1], day = s.to[2], hour = 23, min = 59, sec = 59 })
	if stamp < now then
		stamp = os.time({ year = d.year + 1, month = s.to[1], day = s.to[2], hour = 23, min = 59, sec = 59 })
	end
	return stamp
end

return Seasons
