--!nonstrict
-- Hunting grounds. Positions are used by the island generator, the god spawner and the map.
local c = Color3.fromHex
local Zones = {}
-- `favor` multiplies luck for Uncommon to Legendary gods, so later places feel richer the moment you arrive.
-- Mythical and rarer gods only ever use your own luck.
Zones.FavorMaxTier = 5

Zones.Order = { "beach", "desert", "frozen", "underworld", "olympus", "celestial" }

Zones.Info = {
	beach = {
		name = "Spawn Beach", icon = "🏖️", order = 1, price = 0, rebirths = 0,
		center = Vector3.new(0, 8, 735), radius = 230, incomeMult = 1, favor = 1, resolveBase = 9,
		color = c("FFD98A"), floatMin = 10, floatMax = 42,
		blurb = "Warm sand, calm tides and friendly gods. Every legend starts here.",
		arrive = Vector3.new(0, 0, 700), secret = "pontus",
	},
	desert = {
		name = "Ancient Desert", icon = "🏜️", order = 2, price = 6000, rebirths = 0,
		center = Vector3.new(610, 18, 330), radius = 240, incomeMult = 3.6, favor = 1.5, resolveBase = 55,
		color = c("F2B25C"), floatMin = 12, floatMax = 55,
		blurb = "Pyramids, buried ruins and the gods of the Nile.",
		arrive = Vector3.new(420, 0, 300), secret = "apep",
	},
	frozen = {
		name = "Frozen Kingdom", icon = "❄️", order = 3, price = 450000, rebirths = 0,
		center = Vector3.new(590, 30, -300), radius = 250, incomeMult = 15, favor = 2, resolveBase = 380,
		color = c("A9E4FF"), floatMin = 14, floatMax = 70,
		blurb = "Ice castles on a frozen lake, guarded by the gods of the North.",
		arrive = Vector3.new(400, 0, -190), secret = "ymir",
	},
	underworld = {
		name = "Underworld", icon = "💀", order = 4, price = 40000000, rebirths = 0,
		center = Vector3.new(-610, 14, -230), radius = 240, incomeMult = 65, favor = 3, resolveBase = 2800,
		color = c("B03BFF"), floatMin = 10, floatMax = 60,
		blurb = "Lava rivers and lost souls. The dead have very powerful friends.",
		arrive = Vector3.new(-385, 0, -145), secret = "chaos",
	},
	olympus = {
		name = "Olympus Mountain", icon = "⚡", order = 5, price = 6000000000, rebirths = 1,
		center = Vector3.new(0, 150, -560), radius = 270, incomeMult = 300, favor = 8, resolveBase = 22000,
		color = c("FFE27A"), floatMin = 14, floatMax = 60,
		blurb = "The glowing temple at the summit, home of the Olympians.",
		arrive = Vector3.new(0, 0, -335), secret = "kronos",
	},
	celestial = {
		name = "Celestial Island", icon = "🌌", order = 6, price = 900000000000, rebirths = 2,
		center = Vector3.new(-560, 330, 380), radius = 210, incomeMult = 1500, favor = 14, resolveBase = 180000,
		color = c("9C8CFF"), floatMin = 8, floatMax = 70, sky = true,
		blurb = "Islands above the clouds where the oldest powers drift.",
		arrive = Vector3.new(-560, 0, 440), secret = "nameless",
	},
}

function Zones.get(id: string)
	return Zones.Info[id]
end

return Zones
