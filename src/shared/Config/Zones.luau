--!nonstrict
-- The hunting zones of the Passage, from the balcony outwards.
--   distance  how far the gods walk from the balcony (studs)      floor  how high the ground is
--   every     seconds between two gods                            speed  walking speed in studs per second
--   scale     how big gods are here, so far ones can still be seen
--   income    multiplies what every god from here earns           price  Glory to lift the veil
--   fortune   makes everything above Uncommon this much more common than in the first zone
local c = Color3.fromHex
local Zones = {}
Zones.Order = { "beach", "desert", "frozen", "underworld", "olympus", "celestial" }
Zones.Info = {
	beach = { name = "Siren Shore", icon = "🐚", distance = 135, floor = 0, every = 1.5, speed = 11, scale = 1.35, income = 1, price = 0, fortune = 1, color = c("35C6D9"), ground = "Sand", groundColor = c("E8D3A2") },
	desert = { name = "Sands of the Pharaohs", icon = "☀️", distance = 275, floor = 10, every = 1.5, speed = 12.5, scale = 1.7, income = 9, price = 4000, fortune = 1.3, color = c("F2A93B"), ground = "Sandstone", groundColor = c("D9A860") },
	frozen = { name = "Halls of Frost", icon = "❄️", distance = 420, floor = 21, every = 1.4, speed = 14, scale = 2.1, income = 90, price = 400000, fortune = 1.7, color = c("7FD4FF"), ground = "Snow", groundColor = c("E6F3FA") },
	underworld = { name = "The Underworld", icon = "💀", distance = 580, floor = 33, every = 1.4, speed = 16, scale = 2.6, income = 1100, price = 45000000, fortune = 2.2, color = c("A34DFF"), ground = "Basalt", groundColor = c("3A2B48") },
	olympus = { name = "Mount Olympus", icon = "⚡", distance = 750, floor = 46, every = 1.3, speed = 18, scale = 3.1, income = 15000, price = 7000000000, fortune = 3, color = c("FFD45E"), ground = "Marble", groundColor = c("F1ECDD") },
	celestial = { name = "Realm of Stars", icon = "🌌", distance = 935, floor = 60, every = 1.3, speed = 20, scale = 3.7, income = 220000, price = 1200000000000, fortune = 4, color = c("8C7BFF"), ground = "Glacier", groundColor = c("5A4FA8") },
}
Zones.HalfWidth = 72 -- the portals stand this far left and right of the middle
Zones.Lanes = 15 -- gods walk up to this far in front of or behind the middle of their zone
Zones.BalconyHeight = 38
for i, id in ipairs(Zones.Order) do Zones.Info[id].order = i Zones.Info[id].id = id end
return Zones
