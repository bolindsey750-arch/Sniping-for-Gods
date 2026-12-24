--!nonstrict
-- `event` is the name systems report to QuestService; `goal` scales nothing, it is exactly what players see.
-- Rewards: glory is in minutes of the player's own income, so it always feels worthwhile.
local Quests = {}

Quests.Daily = {
	{ id = "d_cap", icon = "👑", text = "Capture %d gods", event = "capture", goal = 25, reward = { minutes = 6 } },
	{ id = "d_cap2", icon = "👑", text = "Capture %d gods", event = "capture", goal = 60, reward = { minutes = 10, stars = 1 } },
	{ id = "d_halo", icon = "😇", text = "Land %d halo shots", event = "halo", goal = 20, reward = { minutes = 8 } },
	{ id = "d_rare", icon = "💙", text = "Capture %d Rare or better gods", event = "rarePlus", goal = 8, reward = { minutes = 8, luckPotions = 1 } },
	{ id = "d_epic", icon = "💜", text = "Capture %d Epic or better gods", event = "epicPlus", goal = 2, reward = { minutes = 10, luckPotions = 1 } },
	{ id = "d_long", icon = "🔭", text = "Capture %d gods from 180+ studs", event = "longshot", goal = 10, reward = { minutes = 8 } },
	{ id = "d_upg", icon = "⚡", text = "Buy %d upgrades", event = "upgrade", goal = 10, reward = { minutes = 6 } },
	{ id = "d_find", icon = "🎁", text = "Pick up %d island treasures", event = "treasure", goal = 8, reward = { minutes = 8, gloryPotions = 1 } },
	{ id = "d_sell", icon = "💰", text = "Sell %d gods", event = "sell", goal = 10, reward = { minutes = 5 } },
	{ id = "d_boss", icon = "🐺", text = "Defeat %d zone boss", event = "boss", goal = 1, reward = { minutes = 10, luckPotions = 1 } },
	{ id = "d_visit", icon = "🏠", text = "Like %d other bases", event = "like", goal = 2, reward = { minutes = 6 } },
}
Quests.Weekly = {
	{ id = "w_cap", icon = "👑", text = "Capture %d gods", event = "capture", goal = 400, reward = { minutes = 45, stars = 3 } },
	{ id = "w_halo", icon = "😇", text = "Land %d halo shots", event = "halo", goal = 200, reward = { minutes = 40, stars = 2 } },
	{ id = "w_leg", icon = "🧡", text = "Capture %d Legendary or better gods", event = "legendaryPlus", goal = 4, reward = { minutes = 60, stars = 3 } },
	{ id = "w_new", icon = "📖", text = "Discover %d new gods", event = "discover", goal = 5, reward = { minutes = 45, stars = 3 } },
	{ id = "w_find", icon = "🎁", text = "Pick up %d island treasures", event = "treasure", goal = 60, reward = { minutes = 45, luckPotions = 3 } },
	{ id = "w_boss", icon = "🐉", text = "Defeat %d zone bosses", event = "boss", goal = 12, reward = { minutes = 60, stars = 4 } },
	{ id = "w_days", icon = "📅", text = "Finish %d daily quests", event = "dailyDone", goal = 10, reward = { minutes = 60, stars = 4 } },
}
Quests.Season = {
	{ id = "s_coin", icon = "🎟️", text = "Earn %d event tokens", event = "token", goal = 150, reward = { tokens = 60, luckPotions = 1 } },
	{ id = "s_god", icon = "🌟", text = "Capture %d event gods", event = "seasonal", goal = 5, reward = { tokens = 80, stars = 1 } },
	{ id = "s_target", icon = "🎯", text = "Pop %d event targets", event = "target", goal = 15, reward = { tokens = 70, gloryPotions = 1 } },
	{ id = "s_find", icon = "🎁", text = "Find %d event treasures", event = "treasure", goal = 20, reward = { tokens = 70, luckPotions = 1 } },
}
Quests.DailyCount, Quests.WeeklyCount = 3, 3

-- Achievements have tiers. Each tier pays its own reward.
Quests.Achievements = {
	{ id = "captures", icon = "👑", name = "God Collector", text = "Capture %s gods", stat = "captures", tiers = { 10, 100, 500, 2500, 10000, 50000 }, stars = { 1, 1, 2, 3, 5, 8 } },
	{ id = "halos", icon = "😇", name = "Halo Hunter", text = "Land %s halo shots", stat = "halos", tiers = { 25, 500, 2500, 10000 }, stars = { 1, 2, 3, 5 } },
	{ id = "index", icon = "📖", name = "Mythologist", text = "Discover %s different gods", stat = "indexCount", tiers = { 5, 15, 30, 50, 72, 90 }, stars = { 1, 2, 3, 5, 10, 12 } },
	{ id = "bosses", icon = "🐉", name = "Monster Hunter", text = "Defeat %s zone bosses", stat = "bosses", tiers = { 1, 10, 50, 200 }, stars = { 2, 3, 5, 10 } },
	{ id = "legend", icon = "🧡", name = "Legend Seeker", text = "Capture %s Legendary or better gods", stat = "legendaryPlus", tiers = { 1, 25, 100, 500 }, stars = { 1, 2, 4, 8 } },
	{ id = "divine", icon = "💛", name = "Touch of Divinity", text = "Capture %s Divine or better gods", stat = "divinePlus", tiers = { 1, 5, 25 }, stars = { 3, 5, 10 } },
	{ id = "secret", icon = "💗", name = "Keeper of Secrets", text = "Capture %s SECRET gods", stat = "secrets", tiers = { 1, 3, 6 }, stars = { 10, 15, 30 } },
	{ id = "long", icon = "🔭", name = "Eagle Eye", text = "Capture a god from %s studs away", stat = "bestShot", tiers = { 150, 250, 400, 600 }, stars = { 1, 1, 2, 4 } },
	{ id = "streak", icon = "🔥", name = "On Fire", text = "Hit %s shots in a row", stat = "bestStreak", tiers = { 10, 25, 75, 200 }, stars = { 1, 1, 3, 5 } },
	{ id = "glory", icon = "💎", name = "Rich in Glory", text = "Earn %s Glory in total", stat = "totalGlory", tiers = { 1e4, 1e6, 1e8, 1e10, 1e13 }, stars = { 1, 1, 2, 3, 5 } },
	{ id = "rebirths", icon = "⭐", name = "Ascended", text = "Ascend %s times", stat = "rebirths", tiers = { 1, 3, 7, 15 }, stars = { 2, 3, 6, 10 } },
	{ id = "trades", icon = "🤝", name = "Trader", text = "Complete %s trades", stat = "trades", tiers = { 1, 10, 50 }, stars = { 1, 2, 3 } },
	{ id = "relics", icon = "🗝️", name = "Relic Finder", text = "Find %s hidden relics", stat = "relicCount", tiers = { 1, 3, 6 }, stars = { 1, 2, 4 } },
	{ id = "time", icon = "⏰", name = "Devoted", text = "Play for %s minutes", stat = "minutes", tiers = { 30, 300, 1500, 6000 }, stars = { 1, 2, 4, 8 } },
}

-- Collection milestones: permanent luck for discovering gods.
Quests.Milestones = {
	{ count = 5, luck = 0.05 }, { count = 10, luck = 0.1 }, { count = 20, luck = 0.15 }, { count = 30, luck = 0.2 },
	{ count = 40, luck = 0.25 }, { count = 50, luck = 0.35 }, { count = 60, luck = 0.5 }, { count = 72, luck = 1 },
}
Quests.ZoneSetBonus = 0.25 -- a full zone set makes that zone's gods earn this much more

-- Day 7 repeats weekly. Missing a day drops you back one step, never to zero.
Quests.DailyRewards = {
	{ icon = "💎", text = "5 min of Glory", minutes = 5 },
	{ icon = "🍀", text = "1 Luck Potion", luckPotions = 1 },
	{ icon = "💎", text = "12 min of Glory", minutes = 12 },
	{ icon = "🧪", text = "2 Glory Potions", gloryPotions = 2 },
	{ icon = "⭐", text = "2 Stars", stars = 2 },
	{ icon = "🍀", text = "3 Luck Potions", luckPotions = 3 },
	{ icon = "🎁", text = "5 Stars + 30 min of Glory", stars = 5, minutes = 30 },
}
Quests.Playtime = {
	{ minutes = 3, icon = "💎", text = "2 min of Glory", reward = { minutes = 2 } },
	{ minutes = 8, icon = "🍀", text = "Luck Potion", reward = { luckPotions = 1 } },
	{ minutes = 15, icon = "💎", text = "6 min of Glory", reward = { minutes = 6 } },
	{ minutes = 25, icon = "🧪", text = "Glory Potion", reward = { gloryPotions = 1 } },
	{ minutes = 40, icon = "⭐", text = "1 Star", reward = { stars = 1 } },
	{ minutes = 60, icon = "🎁", text = "20 min of Glory + 2 Luck Potions", reward = { minutes = 20, luckPotions = 2 } },
}

-- One hidden relic per zone. Finding all six gives the Clover charm.
Quests.Relics = {
	beach = { name = "Message in a Bottle", icon = "🍾", hint = "Where the pier ends, look below." },
	desert = { name = "Scarab Seal", icon = "🪲", hint = "Behind the biggest pyramid, in its shade." },
	frozen = { name = "Rune Shard", icon = "🔷", hint = "The castle has a back wall. Has anyone checked it?" },
	underworld = { name = "Ferryman's Coin", icon = "🪙", hint = "The skull is smiling because it hides something." },
	olympus = { name = "Ambrosia Jar", icon = "🏺", hint = "Behind the king's throne." },
	celestial = { name = "Fallen Star", icon = "🌠", hint = "The smallest floating island is not empty." },
}

return Quests
