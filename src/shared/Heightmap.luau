--!nonstrict
-- The island's shape as a function. The server builds terrain from it, the spawner uses it to
-- keep gods above ground, and the map screen draws from it.
local Places = require(script.Parent.Config.Places)
local Heightmap = {}

Heightmap.SeaLevel = 0
Heightmap.Extent = 1000 -- half-size of the generated square
local noise, sqrt, exp, clamp, max, min, abs = math.noise, math.sqrt, math.exp, math.clamp, math.max, math.min, math.abs

local function smooth(a, b, x)
	local t = clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end
local function dist(x, z, cx, cz)
	local dx, dz = x - cx, z - cz
	return sqrt(dx * dx + dz * dz)
end

-- Paths from the plaza to each zone.
local PATHS = {
	{ 0, -60, 0, 740 }, { 0, -60, 150, 60 }, { 150, 60, 420, 300 }, { 0, -60, 170, -120 }, { 170, -120, 420, -200 },
	{ 0, -60, -170, -90 }, { -170, -90, -400, -150 }, { 0, -60, 0, -345 }, { 0, 500, -330, 420 },
}
local function pathDistance(x, z)
	local best = math.huge
	for i = 1, #PATHS do
		local p = PATHS[i]
		local ax, az, bx, bz = p[1], p[2], p[3], p[4]
		local vx, vz = bx - ax, bz - az
		local t = clamp(((x - ax) * vx + (z - az) * vz) / (vx * vx + vz * vz), 0, 1)
		local d = dist(x, z, ax + vx * t, az + vz * t)
		if d < best then best = d end
	end
	return best
end
Heightmap.pathDistance = pathDistance

-- level ground under buildings, so dunes and lava never poke through a floor
local FLATS = {}
for _, id in ipairs(Places.Order) do
	local p = Places.Info[id]
	if p.flat then table.insert(FLATS, { x = p.x, z = p.z, y = p.y, r = p.flat, zone = p.zone }) end
end
local FLAT_MATERIAL = { beach = "Sand", desert = "Sand", underworld = "Slate", olympus = "Limestone" }
local FLAT_EDGE = 26

-- Returns height in studs and a material name.
function Heightmap.sample(x: number, z: number): (number, string)
	local r = sqrt(x * x + z * z)
	local edge = 900 + noise(x / 260, z / 260, 7.3) * 130 + noise(x / 90, z / 90, 2.1) * 28
	-- make sure the spawn beach always reaches the water in the same place
	edge = edge + (878 - edge) * (1 - smooth(140, 300, abs(x))) * smooth(300, 600, z)
	local inland = edge - r
	if inland < -90 then return -42, "Sand" end

	local shore = smooth(-90, 25, inland) * 46 - 42 -- seabed up to about +4
	local plain = smooth(10, 170, inland) * 15
	local hills = (noise(x / 170, z / 170, 0.5) * 9 + noise(x / 60, z / 60, 4.4) * 2.5) * smooth(60, 240, inland)
	local h = shore + plain + hills
	local mat = "Grass"
	if h < 7.5 then mat = "Sand" end

	-- flat ground for the plaza and the base avenue
	local flat = (1 - smooth(130, 200, abs(x))) * (1 - smooth(470, 540, z)) * smooth(-190, -130, z)
	if flat > 0 then h = h + (19 - h) * flat end
	-- gentle spawn beach
	local beach = (1 - smooth(190, 330, abs(x))) * smooth(560, 640, z)
	if beach > 0 and inland > -10 then
		local target = 2.5 + smooth(0, 190, inland) * 11 + noise(x / 40, z / 40, 9) * 0.7
		h = h + (target - h) * beach
		if beach > 0.4 then mat = "Sand" end
	end

	-- Olympus: a steep mountain with a flat summit
	local dO = dist(x, z, 0, -560)
	if dO < 330 then
		local ridge = 1 + (abs(noise(x / 55, z / 55, 3.3)) * 0.5 - 0.12) * smooth(80, 150, dO)
		local cone = (1 - smooth(70, 330, dO)) ^ 1.35 * 262 * ridge
		if dO < 92 then cone = cone + (262 - cone) * (1 - smooth(72, 92, dO)) end
		if cone > 3 then
			h = max(h, 14)
			h = h + (14 - h) * (1 - smooth(92, 150, dO)) -- a level summit for the temple
			h = h + cone * (1 - 14 / 300)
			if cone > 30 then mat = "Rock" end
			if cone > 120 then mat = "Limestone" end
			if dO < 86 then mat = "Pavement" end
		end
	end

	-- Frozen Kingdom: peaks around a frozen lake
	local dF = dist(x, z, 590, -300)
	if dF < 300 then
		local k = 1 - smooth(230, 300, dF)
		local ring = exp(-((dF - 185) / 52) ^ 2)
		-- leave an opening toward the plaza so players can walk in
		local dx, dz = x - 590, z + 300
		local open = smooth(0.35, 0.75, (-dx * 0.87 + dz * 0.5) / max(dF, 1))
		local peaks = ring * (62 + noise(x / 45, z / 45, 8.8) * 90) * (1 - open * 0.93)
		local target = 24 + max(0, peaks) + noise(x / 30, z / 30, 1.7) * 2 * smooth(95, 120, dF)
		if dF < 100 then target = 22 end
		h = h + (target - h) * k
		if k > 0.35 then
			mat = "Snow"
			if dF < 96 then mat = "Ice" elseif peaks > 70 then mat = "Glacier" end
		end
	end

	-- Underworld: a crater with lava channels
	local dU = dist(x, z, -610, -230)
	if dU < 300 then
		local k = 1 - smooth(225, 300, dU)
		local ring = exp(-((dU - 200) / 38) ^ 2)
		local dx, dz = x + 610, z + 230
		local open = smooth(0.55, 0.85, (dx * 0.93 + dz * 0.37) / max(dU, 1))
		local rim = ring * (78 + noise(x / 35, z / 35, 6.1) * 60) * (1 - open * 0.96)
		local target = 13 + max(0, rim) + noise(x / 26, z / 26, 5.2) * 2.5
		h = h + (target - h) * k
		if k > 0.35 then
			mat = if rim > 12 then "Basalt" else "Slate"
			local vein = abs(noise(x / 58, z / 58, 12.7))
			if vein < 0.055 and dU < 172 and open < 0.5 then
				mat = "CrackedLava"
				h -= 3
			elseif vein < 0.09 and dU < 178 then
				mat = "Basalt"
			end
		end
	end

	-- Ancient Desert: dunes
	local dD = dist(x, z, 610, 330)
	if dD < 310 then
		local k = 1 - smooth(230, 310, dD)
		local dune = abs(noise(x / 85 + z / 260, z / 130, 1.1)) * 26 + noise(x / 28, z / 28, 3) * 1.5
		local target = 16 + dune * smooth(60, 130, dD)
		if inland > 20 then h = h + (target - h) * k end
		if k > 0.3 then mat = if noise(x / 50, z / 50, 14) > 0.42 then "Sandstone" else "Sand" end
	end

	for i = 1, #FLATS do
		local f = FLATS[i]
		local d = dist(x, z, f.x, f.z)
		if d < f.r + FLAT_EDGE then
			local k = 1 - smooth(f.r, f.r + FLAT_EDGE, d)
			h = h + (f.y - h) * k
			if k > 0.5 then mat = FLAT_MATERIAL[f.zone] end
		end
	end

	if h > 3 and pathDistance(x, z) < 7 and dO > 120 and mat ~= "CrackedLava" then
		mat = "Ground"
	end
	return h, mat
end

function Heightmap.height(x: number, z: number): number
	return (Heightmap.sample(x, z))
end

-- Celestial islands: { x, y (top surface), z, radius }
Heightmap.SkyIslands = {
	{ -560, 330, 400, 88 }, { -690, 352, 330, 46 }, { -440, 356, 300, 42 }, { -600, 376, 255, 38 },
	{ -470, 322, 510, 34 }, { -700, 318, 470, 36 }, { -390, 372, 420, 16 },
}

return Heightmap
