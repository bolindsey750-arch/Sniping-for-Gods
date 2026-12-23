--!nonstrict
local c = Color3.fromHex
local Bases = {}

Bases.PlotCount = 12
Bases.SlotsPerFloor = 22
Bases.Levels = {
	{ slots = 5, floors = 1, price = 0 },
	{ slots = 10, floors = 1, price = 3000 },
	{ slots = 20, floors = 1, price = 300000 },
	{ slots = 35, floors = 2, price = 50000000 },
	{ slots = 50, floors = 3, price = 15000000000 },
}

Bases.ThemeOrder = { "marble", "sandstone", "jungle", "frost", "ember", "galaxy" }
Bases.Themes = {
	marble = { name = "Marble", icon = "🏛️", price = 0, floor = c("F3EFE6"), wall = c("FFFFFF"), trim = c("E8B84A"), mat = "Marble" },
	sandstone = { name = "Sandstone", icon = "🏜️", price = 20000, floor = c("E2BE84"), wall = c("CFA262"), trim = c("3CB6B0"), mat = "Sandstone" },
	jungle = { name = "Jungle", icon = "🌴", price = 250000, floor = c("7FB069"), wall = c("5A7D4F"), trim = c("FFD166"), mat = "Slate" },
	frost = { name = "Frost Palace", icon = "❄️", price = 5000000, floor = c("D9F4FF"), wall = c("A6DEFF"), trim = c("5EA9FF"), mat = "Ice" },
	ember = { name = "Ember Hall", icon = "🌋", price = 200000000, floor = c("3B2A2A"), wall = c("2A1B1E"), trim = c("FF6B2C"), mat = "Basalt" },
	galaxy = { name = "Galaxy", icon = "🌌", price = 20000000000, floor = c("2A2466"), wall = c("1A1745"), trim = c("7DF9FF"), mat = "Glass" },
}

-- Decorations go in the garden corners in front of the base.
Bases.DecorSlots = 4
Bases.DecorOrder = { "palm", "lanterns", "fountain", "statue", "crystals", "fire", "arch", "portal" }
Bases.Decor = {
	palm = { name = "Palm Trees", icon = "🌴", price = 2000 },
	lanterns = { name = "Lanterns", icon = "🏮", price = 15000 },
	fountain = { name = "Fountain", icon = "⛲", price = 120000 },
	statue = { name = "Hero Statue", icon = "🗿", price = 1500000 },
	crystals = { name = "Crystals", icon = "💠", price = 25000000 },
	fire = { name = "Eternal Flame", icon = "🔥", price = 400000000 },
	arch = { name = "Star Arch", icon = "🌈", price = 9000000000 },
	portal = { name = "Mini Portal", icon = "🌀", price = 150000000000 },
	snowman = { name = "Snowman", icon = "⛄", season = "winter" },
	pinetree = { name = "Festive Pine", icon = "🎄", season = "christmas" },
	sandcastle = { name = "Sandcastle", icon = "🏰", season = "summer" },
	pumpkins = { name = "Pumpkin Patch", icon = "🎃", season = "halloween" },
	eggs = { name = "Giant Eggs", icon = "🥚", season = "easter" },
}

return Bases
