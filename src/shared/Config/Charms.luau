--!nonstrict
-- Special equipment. Charms unlock after your first Ascension (1 slot), with more slots from star perks.
return {
	Order = { "clover", "eagle", "hourglass", "idol", "comet", "crown", "snowglobe", "conch", "jack", "carrot" },
	Info = {
		clover = { name = "Four-Leaf Clover", icon = "🍀", stat = "luck", mult = 1.25, desc = "x1.25 luck", how = "Find all 6 hidden relics" },
		eagle = { name = "Eagle Eye", icon = "🦅", stat = "power", mult = 1.3, desc = "x1.3 sniper power", how = "Land 500 halo shots" },
		hourglass = { name = "Sands of Time", icon = "⌛", stat = "speed", mult = 1.15, desc = "x1.15 shooting speed", how = "Play for 5 hours" },
		idol = { name = "Golden Idol", icon = "🗿", stat = "glory", mult = 1.3, desc = "x1.3 capture Glory", how = "Collect 25 different gods" },
		comet = { name = "Falling Comet", icon = "☄️", stat = "crit", add = 0.05, desc = "+5% critical chance", how = "Capture a Mythical god" },
		crown = { name = "Crown of Ages", icon = "👑", stat = "passive", mult = 1.4, desc = "x1.4 shrine income", how = "Ascend 5 times" },
		snowglobe = { name = "Snow Globe", icon = "🔮", stat = "luck", mult = 1.3, desc = "x1.3 luck", how = "Winter event shop", season = "winter" },
		conch = { name = "Singing Conch", icon = "🐚", stat = "glory", mult = 1.35, desc = "x1.35 capture Glory", how = "Summer event shop", season = "summer" },
		jack = { name = "Jack's Lantern", icon = "🎃", stat = "crit", add = 0.06, desc = "+6% critical chance", how = "Halloween event shop", season = "halloween" },
		carrot = { name = "Lucky Carrot", icon = "🥕", stat = "speed", mult = 1.18, desc = "x1.18 shooting speed", how = "Easter event shop", season = "easter" },
	},
}
