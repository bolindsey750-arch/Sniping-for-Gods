--!nonstrict
-- ROBUX SHOP. Create each item on create.roblox.com, then paste its ID over the 0.
-- An item with ID 0 is hidden from players. In Studio it shows as a free TEST purchase so you can try it.
-- `luck = true` marks probability boosts. Roblox counts those as paid random items, so the shop
-- shows live odds next to them and hides them from players in regions where they are restricted.
return {
	Passes = {
		{ key = "VIP", id = 0, robux = 399, icon = "👑", name = "VIP", desc = "x1.25 Glory forever, a crown by your name, VIP chat tag" },
		{ key = "Slots10", id = 0, robux = 249, icon = "🏛️", name = "+10 God Slots", desc = "10 extra pedestals in your base, forever" },
		{ key = "CharmSlot", id = 0, robux = 199, icon = "🧿", name = "+1 Charm Slot", desc = "Equip one more charm. Works right away" },
		{ key = "SkinBubblegum", id = 0, robux = 99, icon = "🍬", name = "Bubblegum Skin", desc = "Sniper skin. Looks only, no stats" },
		{ key = "SkinToxic", id = 0, robux = 99, icon = "☢️", name = "Toxic Skin", desc = "Sniper skin. Looks only, no stats" },
		{ key = "SkinGalaxy", id = 0, robux = 149, icon = "🪐", name = "Galaxy Skin", desc = "Sniper skin. Looks only, no stats" },
		{ key = "Trail", id = 0, robux = 129, icon = "🌈", name = "Rainbow Trail", desc = "Leave a rainbow behind you. Looks only" },
	},
	Products = {
		{ key = "Glory15", id = 0, robux = 49, icon = "💎", name = "x2 Glory, 15 min", desc = "Doubles all Glory for 15 minutes", boost = "glory", seconds = 900 },
		{ key = "Glory60", id = 0, robux = 149, icon = "💎", name = "x2 Glory, 60 min", desc = "Doubles all Glory for 60 minutes", boost = "glory", seconds = 3600 },
		{ key = "Luck15", id = 0, robux = 59, icon = "🍀", name = "x2 Luck, 15 min", desc = "Doubles your luck for 15 minutes", boost = "luck", seconds = 900, luck = true },
		{ key = "Luck60", id = 0, robux = 179, icon = "🍀", name = "x2 Luck, 60 min", desc = "Doubles your luck for 60 minutes", boost = "luck", seconds = 3600, luck = true },
		{ key = "ServerGlory", id = 0, robux = 299, icon = "🎉", name = "Server Glory Rush", desc = "x2 Glory for everyone here for 10 minutes", server = "goldrush", seconds = 600 },
	},
	-- Owners of a private server get this for free inside it.
	PrivateServerGlory = 1.1,
}
