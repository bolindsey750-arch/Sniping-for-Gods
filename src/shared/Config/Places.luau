--!nonstrict
-- Buildings players can walk into. One list, so the terrain, scenery, spawner and bosses agree on where they are.
--   x, z      middle of the building          y     ground level it stands on
--   turn      which way the front faces (degrees; the front is -Z before turning)
--   flat      radius of ground that is levelled for it (nil on the frozen lake and the sky islands)
--   clear     radius kept free of trees and rocks
--   dig       ground scooped out under the floor: circles { x, z, r } or boxes { x, z, half width, half depth }
--   loot      where its treasure lies
--   arena     boss room: middle (x, y, z from the building's middle) and radius. door: where a knocked-out player wakes up
local Places = {}

Places.Order = {
	"tides", "galleon", "lighthouse",
	"pyramid", "tomb",
	"castle",
	"skull", "judgement", "crypt1", "crypt2", "nyxtower",
	"colosseum",
	"observatory", "library",
}
Places.Info = {
	tides = { zone = "beach", name = "Temple of the Tides", x = 215, y = 14, z = 655, turn = 97, flat = 42, clear = 46, dig = { { 0, 0, 34 } }, loot = { 6, 13, 32 }, arena = { x = 0, y = 1.2, z = 0, r = 27 }, door = { 0, 4, -50 } },
	galleon = { zone = "beach", name = "Wrecked Galleon", x = -214, y = 5, z = 806, turn = 118, flat = 32, clear = 36, dig = { { 0, 0, 7, 26 } }, loot = { 1, 1.6, 18 } },
	lighthouse = { zone = "beach", name = "Lighthouse", x = 205, y = 6, z = 770, turn = 70, flat = 13, clear = 18, dig = { { 0, 0, 9 } }, loot = { 0, 59, 13 } },
	pyramid = { zone = "desert", name = "Pyramid of the Sun", x = 655, y = 16.5, z = 345, turn = 90, flat = 84, clear = 100, dig = { { 0, 0, 52, 52 }, { 0, -58, 11, 15 } }, loot = { 0, 1, 33 }, arena = { x = 0, y = 1, z = 0, r = 36 }, door = { 0, 4, -92 } },
	tomb = { zone = "desert", name = "Forgotten Tomb", x = 560, y = 17, z = 470, turn = 20, flat = 42, clear = 54, dig = { { 0, 0, 28, 28 }, { 0, -30, 9, 7 } }, loot = { 5, 1, 15 } },
	castle = { zone = "frozen", name = "Castle of the Frost King", x = 600, y = 22, z = -308, turn = 121.5, clear = 92, dig = { { 0, 2, 54, 58 } }, loot = { 10, 42.6, 10 }, arena = { x = 0, y = 1.6, z = 17, r = 28 }, door = { 0, 5, -21 } },
	skull = { zone = "underworld", name = "Skull of Erebus", x = -690, y = 13, z = -262, turn = -112, flat = 46, clear = 54, dig = { { 0, 0, 40 } }, loot = { 14, 15.4, -34 }, arena = { x = 0, y = 1, z = 0, r = 26 }, door = { 0, 4, -56 } },
	judgement = { zone = "underworld", name = "Hall of Judgement", x = -574, y = 13, z = -306, turn = 200, flat = 26, clear = 34, dig = { { 0, 0, 19, 16 } }, loot = { 4, 20.4, 8 } },
	crypt1 = { zone = "underworld", name = "Old Crypt", x = -540, y = 13, z = -186, turn = -100, flat = 13, clear = 18, dig = { { 0, 0, 6, 8 } }, loot = { 3.4, 1, -5 } },
	crypt2 = { zone = "underworld", name = "Old Crypt", x = -596, y = 13, z = -146, turn = -20, flat = 13, clear = 18, dig = { { 0, 0, 6, 8 } }, loot = { 3.4, 1, -5 } },
	nyxtower = { zone = "underworld", name = "Tower of Nyx", x = -656, y = 13, z = -158, turn = -120, flat = 13, clear = 18, dig = { { 0, 0, 9 } }, loot = { 0, 51, 13 } },
	colosseum = { zone = "olympus", name = "Titan Colosseum", x = 188, y = 36, z = -376, turn = 100, flat = 50, clear = 58, dig = { { 0, 0, 46 } }, loot = { 0, 33.4, 46.6 }, arena = { x = 0, y = 1, z = 0, r = 29 }, door = { 0, 3, -63 } },
	observatory = { zone = "celestial", name = "Moonlight Observatory", x = -690, y = 352, z = 330, turn = -122, clear = 40, loot = { 6, 14, 29 }, arena = { x = 0, y = 1, z = 0, r = 23 }, door = { 0, 4, -39 } },
	library = { zone = "celestial", name = "Library of Stars", x = -444, y = 356, z = 296, turn = 131, clear = 32, loot = { 15, 13, 0 } },
}

-- Smooth terrain ends up to two studs above the height it is given, so buildings stand a little higher.
Places.Lift = 1.5
Places.DigDepth = 7

function Places.cframe(id: string): CFrame
	local p = Places.Info[id]
	return CFrame.new(p.x, p.y + Places.Lift, p.z) * CFrame.Angles(0, math.rad(p.turn), 0)
end

-- is this spot inside (or right next to) a building?
function Places.near(x: number, z: number, extra: number?): boolean
	for _, id in ipairs(Places.Order) do
		local p = Places.Info[id]
		local r = p.clear + (extra or 0)
		if (x - p.x) ^ 2 + (z - p.z) ^ 2 < r * r then return true end
	end
	return false
end

-- how much ground to scoop out here (terrain only; the height map keeps the original level)
function Places.digAt(x: number, z: number): number
	for _, id in ipairs(Places.Order) do
		local p = Places.Info[id]
		if p.dig and (x - p.x) ^ 2 + (z - p.z) ^ 2 < 95 * 95 then
			local at = CFrame.new(p.x, 0, p.z) * CFrame.Angles(0, math.rad(p.turn), 0)
			local q = at:PointToObjectSpace(Vector3.new(x, 0, z))
			for _, d in ipairs(p.dig) do
				local dx, dz = math.abs(q.X - d[1]), math.abs(q.Z - d[2])
				if if d[4] then dx < d[3] and dz < d[4] else dx * dx + dz * dz < d[3] * d[3] then return Places.DigDepth end
			end
		end
	end
	return 0
end

return Places
