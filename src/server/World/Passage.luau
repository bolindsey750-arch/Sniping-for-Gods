--!nonstrict
-- THE PASSAGE: one long hall, open to the sky, with a hunting zone behind every arch. Gods step out of the portals
-- on the left and leave through the ones on the right. Each zone lies further away and a little higher.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PartKit = require(Shared.PartKit)
local Zones = require(Shared.Config.Zones)
local Props = require(script.Parent.Props)
local Passage = {}
local V, CF, A, rad, pi = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi
local hex = Color3.fromHex
local W = Zones.HalfWidth
local rng = Random.new(11)
local function dark(c, k) return c:Lerp(Color3.new(), k) end
local function lite(c, k) return c:Lerp(Color3.new(1, 1, 1), k) end

-- a gateway: side -1 = where gods come from, 1 = where they go
local function portal(m, z, side)
	local info = Zones.Info[z]
	local w, h = 2 * (Zones.Lanes + 2.2 * info.scale), 9.5 * info.scale + 5
	local base = CF(side * W, info.floor, -info.distance) * A(0, side * pi / 2, 0) -- front (-Z) looks into the hall
	local k = 0.8 + info.scale * 0.35
	local stone = lite(info.groundColor, 0.15)
	for _, s in ipairs({ -1, 1 }) do
		Props.column(m, base * CF(s * (w / 2 + 2 * k), 0, 0), h, 1.7 * k, stone, nil, if z == "frozen" then "Ice" else nil)
		Props.brazier(m, base * CF(s * (w / 2 + 6 * k), 0, -2), k, info.color)
	end
	Props.solid(m, V(w + 11 * k, 3.2 * k, 4.6 * k), base * CF(0, h + 1.4 * k, 0), stone, "Marble")
	Props.deco(m, V(w + 11.4 * k, 0.8 * k, 5 * k), base * CF(0, h + 3.3 * k, 0), Props.Gold, "SmoothPlastic", { reflect = 0.08 })
	for _, s in ipairs({ -1, 1 }) do Props.deco(m, V(4.4 * k, 5 * k, (w + 11 * k) / 2), base * CF(s * (w + 11 * k) / 4, h + 6 * k, 0) * A(0, s * pi / 2, 0), stone, "Marble", { shape = "Wedge" }) end
	Props.deco(m, V(5 * k, 5 * k, 1), base * CF(0, h + 6 * k, -2.6 * k), info.color, "Neon", { shape = "Ellipsoid" })
	-- the swirling surface, in two layers so it has depth
	local veil = Props.deco(m, V(w, h, 0.5), base * CF(0, h / 2, 1.2), info.color, "Neon", { alpha = 0.25 })
	Props.deco(m, V(w, h, 0.4), base * CF(0, h / 2, -0.4), lite(info.color, 0.45), "ForceField", { alpha = 0.2 })
	PartKit.emitter(veil, { color = lite(info.color, 0.5), color2 = info.color, rate = 14, size = 0.5 * info.scale + 0.4, speed = 5, life = 1.6, spread = 25 })
	PartKit.light(veil, info.color, 40, 2)
	veil.Name = (if side < 0 then "In_" else "Out_") .. z
end

-- decoration: low in front of the walking lane, tall at the sides and behind it
local Decor = {}
function Decor.beach(m, at)
	for _, s in ipairs({ -1, 1 }) do
		for i, p in ipairs({ { 58, 26 }, { 46, 34 }, { 60, 44 }, { 34, 40 } }) do Props.palm(m, at(s * p[1], p[2]) * A(0, i * 1.7, 0), 1.3 + (i % 3) * 0.25) end
		Props.crystal(m, at(s * 50, -26), 0.7, hex("FF9E8A"), "SmoothPlastic")
		Props.deco(m, V(7, 3.4, 6), at(s * 26, -30) * CF(0, 0.8, 0), hex("C9B48A"), "Slate", { shape = "Ellipsoid", shadow = true })
	end
	Props.deco(m, V(2 * W, 0.5, 20), at(0, 44) * CF(0, 0.3, 0), hex("35C6D9"), "Glass", { alpha = 0.25, reflect = 0.15 })
	Props.deco(m, V(2 * W, 0.6, 2), at(0, 33.5) * CF(0, 0.3, 0), hex("F4FFFD"), nil, { alpha = 0.2 })
	for i = 1, 6 do Props.deco(m, V(1.6, 0.8, 1.6), at(rng:NextNumber(-55, 55), rng:NextNumber(-34, -20)) * CF(0, 0.3, 0), if i % 2 == 0 then hex("FFC9D6") else hex("FFF1C9"), nil, { shape = "Ellipsoid" }) end
end
function Decor.desert(m, at)
	for _, s in ipairs({ -1, 1 }) do
		-- obelisks
		for j = 0, 1 do
			local cf = at(s * (28 + j * 26), 34 + j * 8)
			Props.solid(m, V(6, 2, 6), cf * CF(0, 1, 0), hex("C9954E"), "Sandstone")
			Props.solid(m, V(3.8, 24, 3.8), cf * CF(0, 14, 0), hex("E0B066"), "Sandstone")
			for k = 1, 5 do Props.deco(m, V(2.4, 0.5, 4), cf * CF(0, k * 4, 0), hex("2A8C9B"), "SmoothPlastic") end
			for q = 0, 3 do Props.deco(m, V(1.9, 3.4, 1.9), cf * CF(0, 27.6, 0) * A(0, q * pi / 2, 0) * CF(0.95, 0, 0.95), Props.Gold, "SmoothPlastic", { shape = "Corner", reflect = 0.1 }) end
		end
		Props.palm(m, at(s * 62, 24), 1.5)
		Props.deco(m, V(16, 4, 9), at(s * 44, -34) * CF(0, 0, 0), hex("DDAE66"), "Sand", { shape = "Ellipsoid" })
	end
	-- a stepped pyramid behind the lane
	for i = 0, 7 do Props.solid(m, V(46 - i * 5.6, 3.4, 26 - i * 3.1), at(0, 54) * CF(0, 1.7 + i * 3.4, 0), if i % 2 == 0 then hex("D9A860") else hex("CF9B52"), "Sandstone") end
	Props.deco(m, V(5, 5, 5), at(0, 54) * CF(0, 30.5, 0), hex("FFE27A"), "Neon", { shape = "Ellipsoid" })
end
function Decor.frozen(m, at)
	for _, s in ipairs({ -1, 1 }) do
		for i, p in ipairs({ { 60, 26 }, { 44, 40 }, { 60, 52 }, { 26, 48 } }) do Props.pine(m, at(s * p[1], p[2]), 1.7 + (i % 3) * 0.35) end
		Props.crystal(m, at(s * 50, -28), 1, hex("A6E6FF"), "Ice")
		Props.crystal(m, at(s * 34, 32), 1.9, hex("8FD8FF"), "Ice")
	end
	for i = -4, 4 do
		local h = 26 - math.abs(i) * 2.6
		Props.solid(m, V(7, h, 6), at(i * 8, 62) * CF(0, h / 2, 0) * A(0, 0, rad(i * 1.5)), if i % 2 == 0 then hex("BFEBFF") else hex("94D4F7"), "Ice", { alpha = 0.08 })
	end
end
function Decor.underworld(m, at)
	Props.deco(m, V(2 * W, 0.6, 9), at(0, 34) * CF(0, 0.25, 0), hex("FF6A1E"), "CrackedLava")
	for i = -3, 3 do -- ribs
		local cf = at(i * 19, 56)
		for _, s in ipairs({ -1, 1 }) do
			for k = 0, 5 do Props.deco(m, V(2.4, 7, 2.4), cf * A(0, 0, -s * rad(8 + k * 13)) * CF(s * (7 - k * 0.7), 4 + k * 4.6, 0), hex("D8CDB4"), "Slate", { shape = "Ellipsoid", shadow = k % 2 == 0 }) end
		end
	end
	for _, s in ipairs({ -1, 1 }) do
		Props.crystal(m, at(s * 56, 28), 2.1, hex("9B3DFF"), "Neon")
		Props.crystal(m, at(s * 46, -34), 0.9, hex("C13DFF"), "Neon")
		Props.brazier(m, at(s * 30, 26), 2, hex("58E0FF"), true)
	end
end
function Decor.olympus(m, at)
	for i = -4, 4 do if i ~= 0 then Props.column(m, at(i * 14, 40), 40, 2.6, hex("FBF7EA")) end end
	Props.solid(m, V(126, 6, 10), at(0, 40) * CF(0, 43, 0), hex("FBF7EA"), "Marble")
	Props.deco(m, V(128, 1.4, 11), at(0, 40) * CF(0, 46.6, 0), Props.Gold, "SmoothPlastic", { reflect = 0.1 })
	for _, s in ipairs({ -1, 1 }) do
		Props.deco(m, V(10, 16, 64), at(s * 32, 40) * CF(0, 55, 0) * A(0, s * pi / 2, 0), hex("F4EFDF"), "Marble", { shape = "Wedge" })
		Props.brazier(m, at(s * 44, 22), 2.6, hex("FFC93C"), true)
		for i = 0, 5 do Props.deco(m, V(20, 8, 13) * (0.7 + (i % 3) * 0.25), at(s * (24 + i * 8), -40 - (i % 2) * 6) * CF(0, 0.5, 0), Color3.new(1, 1, 1), nil, { shape = "Ellipsoid", alpha = 0.06 }) end
	end
	Props.deco(m, V(12, 12, 3), at(0, 34.5) * CF(0, 56, 0), hex("FFE27A"), "Neon", { shape = "Ellipsoid" })
end
function Decor.celestial(m, at)
	for i = 0, 15 do
		local cf = at(rng:NextNumber(-64, 64), rng:NextNumber(34, 78)) * CF(0, rng:NextNumber(8, 74), 0)
		Props.crystal(m, cf * A(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0), rng:NextNumber(0.5, 1.5), ({ hex("8C7BFF"), hex("7DF9FF"), hex("FF8AE6") })[i % 3 + 1], "Neon")
	end
	for r = 0, 2 do
		local n, rad0 = 30, 30 + r * 9
		for i = 1, n do Props.deco(m, V(2 * rad0 * math.sin(pi / n) + 0.6, 1.1, 1.1), at(0, 66) * CF(0, 44, 0) * A(rad(18 * r), rad(14 * r), 0) * A(0, 0, i / n * 2 * pi) * CF(0, rad0, 0), ({ hex("FFE27A"), hex("8C7BFF"), hex("7DF9FF") })[r + 1], "Neon", { alpha = 0.1 }) end
	end
	Props.deco(m, V(30, 30, 30), at(0, 66) * CF(0, 44, 0), hex("1B1450"), "SmoothPlastic", { shape = "Ball", reflect = 0.25 })
	for _, s in ipairs({ -1, 1 }) do Props.crystal(m, at(s * 48, -30), 1.4, hex("B8A7FF"), "Neon") end
end
local STATUE = { beach = "poseidon", desert = "anubis", frozen = "thor", underworld = "hades", olympus = "athena", celestial = "nyx" }

function Passage.build()
	local world = Instance.new("Folder")
	world.Name = "Passage"
	world.Parent = workspace
	local front = -6 -- z where the hall begins, just under the balcony
	for i, z in ipairs(Zones.Order) do
		local info = Zones.Info[z]
		local m = Props.model(world, z)
		local nextInfo = Zones.Info[Zones.Order[i + 1]]
		local back = if nextInfo then -(info.distance + nextInfo.distance) / 2 - 4 else -info.distance - 110
		local mid, len = (front + back) / 2, front - back
		-- ground, with a step up to the next zone
		Props.solid(m, V(2 * W + 40, 40, len), CF(0, info.floor - 20, mid), info.groundColor, info.ground, { shadow = false })
		Props.deco(m, V(2 * W + 20, 1.2, 1.6), CF(0, info.floor + 0.2, front - 0.5), Props.Gold, "SmoothPlastic")
		-- the walking lane glows faintly
		for _, s in ipairs({ -1, 1 }) do Props.deco(m, V(2 * W, 0.12, 0.6), CF(0, info.floor + 0.08, -info.distance + s * (Zones.Lanes + 3 + info.scale)), info.color, "Neon", { alpha = 0.35 }) end
		-- side walls with pillars
		local wall = dark(lite(info.groundColor, 0.05), if z == "underworld" or z == "celestial" then 0.25 else 0.12)
		for _, s in ipairs({ -1, 1 }) do
			Props.solid(m, V(10, 74 + i * 6, len), CF(s * (W + 14), info.floor + 27 + i * 3, mid), wall, if z == "frozen" then "Glacier" else "Marble")
			Props.deco(m, V(12, 3, len), CF(s * (W + 13.6), info.floor + 65 + i * 6, mid), Props.Gold, "SmoothPlastic", { reflect = 0.06 })
			local n = math.max(2, math.floor(len / 30))
			for k = 0, n - 1 do
				local cz = front - (k + 0.5) * len / n
				if math.abs(cz + info.distance) > Zones.Lanes + 14 + info.scale * 4 then
					Props.column(m, CF(s * (W + 6), info.floor, cz), 60 + i * 5, 2.6 + i * 0.2, lite(wall, 0.35))
				end
			end
			Props.statue(m, CF(s * (W - 12), info.floor, -info.distance + Zones.Lanes + 14 + info.scale * 3) * A(0, pi + s * rad(24), 0), STATUE[z], 1.1 + info.scale * 0.35, lite(info.groundColor, 0.25), if z == "frozen" then "Ice" elseif z == "underworld" then "Basalt" else "Marble")
			-- tapestries hang between the pillars
			for k = 0, n - 2 do
				local cz = front - (k + 1) * len / n
				if math.abs(cz + info.distance) > Zones.Lanes + 12 + info.scale * 3 then
					local at = CF(s * (W + 8.4), info.floor + 34 + i * 2, cz) * A(0, s * pi / 2, 0)
					local wide, tall = 13 + i, 34 + i * 2
					Props.deco(m, V(wide, tall, 0.5), at, dark(info.color, 0.55), "Fabric")
					Props.deco(m, V(wide + 3, 1.2, 1.2), at * CF(0, tall / 2, -0.2), Props.Gold, "SmoothPlastic", { reflect = 0.1 })
					Props.deco(m, V(wide, 1.4, 0.7), at * CF(0, -tall / 2 + 2, 0), Props.Gold, "SmoothPlastic")
					Props.deco(m, V(wide * 0.62, wide * 0.62, 0.8), at * CF(0, 3, 0), Props.Gold, "SmoothPlastic", { shape = "Ellipsoid" })
					Props.deco(m, V(wide * 0.4, wide * 0.4, 1), at * CF(0, 3, 0), info.color, "Neon", { shape = "Ellipsoid" })
				end
			end
			portal(m, z, s)
		end
		Decor[z](m, function(x, behind) return CF(x, info.floor, -info.distance - behind) end)
		-- the zone's name on a banner high above its entrance
		if i > 1 then
			local y = info.floor + 66 + i * 5
			Props.solid(m, V(2 * W + 20, 5, 6), CF(0, y + 9, front - 3), lite(wall, 0.3), "Marble")
			Props.sign(m, CF(0, y, front + 0.4) * A(0, pi, 0), 60 + i * 7, 9 + i * 1.2, info.icon .. " " .. string.upper(info.name), hex("FFE9B0"), Props.Ink, 12)
		end
		front = back
	end
	-- the far end: a sealed golden gate
	local last = Zones.Info[Zones.Order[#Zones.Order]]
	local gate = Props.model(world, "Gate")
	Props.solid(gate, V(2 * W + 40, 190, 14), CF(0, last.floor + 60, front - 6), hex("241B52"), "Marble")
	Props.deco(gate, V(66, 110, 4), CF(0, last.floor + 55, front + 2), Props.Gold, "SmoothPlastic", { reflect = 0.12 })
	Props.deco(gate, V(1.6, 106, 5), CF(0, last.floor + 53, front + 2.4), hex("241B52"))
	-- a sea of clouds far below everything
	for x = -1, 1 do for zz = -1, 1 do Props.deco(world, V(2040, 6, 2040), CF(x * 2040, -70, zz * 2040 - 400), hex("CFE4F7"), "SmoothPlastic") end end
end
return Passage
