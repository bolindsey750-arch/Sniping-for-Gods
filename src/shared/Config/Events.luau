--!nonstrict
-- Server-wide events. `auto` events happen on their own; the rest are for admins.
local c = Color3.fromHex
return {
	AutoEvery = 720, -- seconds between automatic events
	Weekend = { luck = 1.5, name = "Weekend Luck", icon = "🍀" },
	Order = { "massive", "luck10", "golden", "meteor", "secrets", "raining", "boss", "breeze", "goldrush", "rush" },
	Info = {
		breeze = { name = "Lucky Breeze", icon = "🍀", auto = true, seconds = 180, luck = 2, color = c("6BE675"), blurb = "x2 luck for everyone!" },
		goldrush = { name = "Glory Rush", icon = "💎", auto = true, seconds = 180, glory = 2, color = c("7DF9FF"), blurb = "x2 Glory for everyone!" },
		rush = { name = "God Parade", icon = "👑", auto = true, seconds = 150, sightings = 1.75, color = c("FFD45E"), blurb = "Gods are showing up everywhere!" },
		massive = { name = "MASSIVE GOD SPAWN", icon = "👑", seconds = 120, sightings = 3, luck = 2, color = c("FFC52E"), blurb = "Triple gods and x2 luck!" },
		luck10 = { name = "10X LUCK", icon = "🍀", seconds = 90, luck = 10, color = c("3DFF7A"), blurb = "Everything is 10 times luckier!" },
		golden = { name = "GOLDEN ISLAND", icon = "🌟", seconds = 120, glory = 2, gilded = true, color = c("FFD23F"), blurb = "Every god you capture is Gilded!" },
		meteor = { name = "METEOR SHOWER", icon = "☄️", seconds = 90, meteors = true, color = c("FF7A3D"), blurb = "Grab the glowing meteors where they land!" },
		secrets = { name = "SECRET GOD INVASION", icon = "💗", seconds = 120, invasion = true, color = c("FF3DF2"), blurb = "SECRET gods are attacking. Work together!" },
		raining = { name = "RAINING GODS", icon = "🌧️", seconds = 90, sightings = 2.5, raining = true, color = c("4DB8FF"), blurb = "Look up!" },
		boss = { name = "GIANT GOD BOSS", icon = "👹", seconds = 180, boss = true, color = c("FF4D6D"), blurb = "Everybody shoot! Everyone who helps gets a reward." },
	},
	BossHitsPerPlayer = 45,
	InvasionHits = 14, -- base hits, plus 8 per extra player
	InvasionBind = 0.12, -- shown to players on the god's label
	BossReward = { minutes = 10, luckPotions = 1, stars = 1 },
	MeteorReward = { minutes = 1 },
}
