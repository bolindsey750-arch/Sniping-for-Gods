--!nonstrict
-- Buildings you can walk into: one boss lair and at least one more place to explore in every zone.
-- Where they stand comes from Config/Places. In every local space here, the front door is at -Z.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PartKit = require(Shared.PartKit)
local GodModel = require(Shared.GodModel)
local GodRig = require(Shared.GodRig)
local Gods = require(Shared.Config.Gods)
local Places = require(Shared.Config.Places)
local V, CF, A, rad, pi, sin, cos = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi, math.sin, math.cos
local hex = Color3.fromHex
local part, disc = PartKit.part, PartKit.disc
local WHITE, GOLD, DARK, WOOD = Color3.new(1, 1, 1), hex("FFC93C"), hex("1C1626"), hex("7A5233")

local Structures = {}
local K -- helpers borrowed from Scenery: model, sign, pillar, brazier, relic

-- BUILDING BLOCKS ---------------------------------------------------------------------------------
local function tint(c: Color3, k: number): Color3
	return if k < 0 then c:Lerp(Color3.new(), -k) else c:Lerp(WHITE, k)
end
local function solid(m, size, cf, color, mat, extra)
	local p = { size = size, cf = cf, color = color, mat = mat, collide = true, shadow = true }
	for k, v in pairs(extra or {}) do p[k] = v end
	return part(m, p)
end
local function deco(m, size, cf, color, mat, extra)
	local p = { size = size, cf = cf, color = color, mat = mat }
	for k, v in pairs(extra or {}) do p[k] = v end
	return part(m, p)
end

-- A straight wall along X, standing on `cf`. holes = { { x, width, height, sill = 0, glass = color? } } from left to right.
local function wall(m, cf, len, h, t, color, mat, holes)
	local x = -len / 2
	local function piece(x0, x1, y0, y1)
		if x1 - x0 > 0.05 and y1 - y0 > 0.05 then solid(m, V(x1 - x0, y1 - y0, t), cf * CF((x0 + x1) / 2, (y0 + y1) / 2, 0), color, mat) end
	end
	for _, o in ipairs(holes or {}) do
		local x0, x1, sill = o[1] - o[2] / 2, o[1] + o[2] / 2, o.sill or 0
		piece(x, x0, 0, h)
		piece(x0, x1, 0, sill)
		piece(x0, x1, sill + o[3], h)
		if o.glass then deco(m, V(o[2], o[3], 0.4), cf * CF(o[1], sill + o[3] / 2, 0), o.glass, "Neon", { alpha = 0.35 }) end
		x = x1
	end
	piece(x, len / 2, 0, h)
end

-- Steps climbing toward -Z from `cf` (the bottom, front edge). Returns nothing; top is rise * n high and depth * n away.
local function stairs(m, cf, w, n, rise, depth, color, mat, rail)
	for i = 0, n - 1 do
		solid(m, V(w, rise + 0.7, depth + 0.4), cf * CF(0, (i + 0.5) * rise - 0.35, -(i + 0.5) * depth), if i % 2 == 0 then color else tint(color, -0.07), mat, { shadow = i % 3 == 0 })
	end
	if rail then
		local len, ang = math.sqrt((n * rise) ^ 2 + (n * depth) ^ 2), math.atan2(n * rise, n * depth)
		for _, s in ipairs(if rail == "left" then { -1 } elseif rail == "right" then { 1 } else { -1, 1 }) do
			deco(m, V(0.5, 0.5, len), cf * CF(s * (w / 2 - 0.2), n * rise / 2 + 3, -n * depth / 2) * A(ang, 0, 0), GOLD, "SmoothPlastic")
			for i = 0, n, 4 do deco(m, V(0.4, 3, 0.4), cf * CF(s * (w / 2 - 0.2), math.min(i + 0.5, n) * rise + 1.4, -math.min(i + 0.5, n) * depth), GOLD, "SmoothPlastic") end
		end
	end
end

-- Steps winding up around a middle post. Starts at angle `from` and climbs `h`.
local function spiral(m, cf, radius, w, h, from, color, mat, post)
	local rise = 1.4
	local n = math.floor(h / rise)
	local step = 2.9 / radius
	for i = 1, n do
		solid(m, V(w, 1, 3.5), cf * A(0, from + i * step, 0) * CF(radius, i * rise - 0.5, 0), if i % 2 == 0 then color else tint(color, -0.08), mat, { shadow = false })
	end
	if post then disc(m, cf * CF(0, h / 2, 0), post, h, { color = tint(color, -0.15), mat = mat, collide = true }) end
	return from + n * step -- the angle you arrive at
end

-- Round wall of `n` flat pieces. skip[i] leaves a gap; piece 0 is the front (-Z).
local function ringWall(m, cf, radius, h, t, n, color, mat, skip, alt)
	local w = 2 * (radius + t / 2) * math.tan(pi / n) + 0.1
	for i = 0, n - 1 do
		if not (skip and skip[i]) then
			solid(m, V(w, h, t), cf * A(0, -i / n * 2 * pi, 0) * CF(0, h / 2, -radius), if alt and i % 2 == 1 then alt else color, mat)
		end
	end
end
-- Flat ring floor between two radii. `cf` is the walking surface.
local function ringFloor(m, cf, r0, r1, n, color, mat, skip, thick)
	local w = 2 * r1 * math.tan(pi / n) + 0.1
	for i = 0, n - 1 do
		if not (skip and skip[i]) then
			solid(m, V(w, thick or 1.2, r1 - r0), cf * A(0, -i / n * 2 * pi, 0) * CF(0, -(thick or 1.2) / 2, -(r0 + r1) / 2), color, mat, { shadow = i % 2 == 0 })
		end
	end
end
local function ringRail(m, cf, radius, n, color, skip)
	local w = 2 * radius * math.tan(pi / n) + 0.1
	for i = 0, n - 1 do
		if not (skip and skip[i]) then
			local c = cf * A(0, -i / n * 2 * pi, 0) * CF(0, 0, -radius)
			solid(m, V(w, 0.7, 0.7), c * CF(0, 3, 0), color, "SmoothPlastic", { shadow = false })
			deco(m, V(0.8, 3, 0.8), c * CF(w / 2, 1.5, 0), color, "SmoothPlastic")
		end
	end
end
-- Curved roof built from leaning panels. tiers t0..t1 of `of` (0 = where the wall ends, `of` = the very top).
local function dome(m, cf, radius, h, n, of, t0, t1, thick, paint)
	for k = t0, t1 - 1 do
		local a0, a1 = k / of * pi / 2, (k + 1) / of * pi / 2
		local r0, r1, y0, y1 = radius * cos(a0), radius * cos(a1), h * sin(a0), h * sin(a1)
		local len, lean = math.sqrt((r0 - r1) ^ 2 + (y1 - y0) ^ 2), math.atan2(r0 - r1, y1 - y0)
		local w = 2 * r0 * math.tan(pi / n) + 0.2
		for i = 0, n - 1 do
			local look = paint(k, i)
			if look then
				look.size = V(w, len + 0.4, thick)
				look.cf = cf * A(0, -i / n * 2 * pi, 0) * CF(0, (y0 + y1) / 2, -(r0 + r1) / 2) * A(lean, 0, 0)
				if look.collide == nil then look.collide = true end
				look.shadow = look.shadow ~= false
				part(m, look)
			end
		end
	end
end

local function lamp(m, cf, color, range)
	local p = deco(m, V(1, 1, 1), cf, color, nil, { alpha = 1 })
	PartKit.light(p, color, range or 40, 0.8)
end
local function torch(m, cf, flame)
	-- sticks out of a wall; -Z points into the room
	deco(m, V(0.5, 2.6, 0.5), cf * CF(0, 0, -1) * A(rad(-24), 0, 0), WOOD, "Wood")
	local f = deco(m, V(1.1, 1.9, 1.1), cf * CF(0, 2, -1.7), flame, "Neon", { shape = "Ellipsoid" })
	PartKit.light(f, flame, 26, 1.2)
	PartKit.emitter(f, { texture = "rbxasset://textures/particles/fire_main.dds", color = flame, rate = 4, size = 1.2, speed = 2.5, spread = 10, life = 0.6 })
end
local function banner(m, cf, w, h, color, trim)
	deco(m, V(w, h, 0.25), cf * CF(0, -h / 2, 0), color, "Fabric")
	deco(m, V(w * 0.16, h, 0.3), cf * CF(-w * 0.36, -h / 2, 0), trim, "Fabric")
	deco(m, V(w * 0.16, h, 0.3), cf * CF(w * 0.36, -h / 2, 0), trim, "Fabric")
	deco(m, V(w * 0.62, w * 0.62, 0.28), cf * CF(0, -h, 0) * A(0, 0, pi / 4), color, "Fabric")
	deco(m, V(w * 0.36, w * 0.36, 0.4), cf * CF(0, -h * 0.45, 0) * A(0, 0, pi / 4), trim, "Neon")
	deco(m, V(w + 1.4, 0.5, 0.5), cf, GOLD, "SmoothPlastic")
end
local function bookcase(m, cf, w, h, wood)
	solid(m, V(w, h, 2), cf * CF(0, h / 2, 0.2), wood, "Wood")
	local cols = { hex("C0392B"), hex("2F80ED"), hex("27AE60"), hex("F2C14E"), hex("8E44AD"), hex("E9E2D0") }
	for shelf = 0, math.floor(h / 3) - 1 do
		local x, i = -w / 2 + 0.7, shelf
		while x < w / 2 - 0.9 do
			local bw = 0.7 + (i * 7 % 5) * 0.14
			deco(m, V(bw * 1.7, 1.9 + (i % 3) * 0.2, 0.6), cf * CF(x + bw * 0.8, shelf * 3 + 1.8, -0.9), cols[i % 6 + 1])
			x += bw * 1.75
			i += 1
		end
	end
end
local function treasurePile(m, cf, k)
	deco(m, V(9, 3.6, 7) * k, cf * CF(0, 0.2, 0), GOLD, "SmoothPlastic", { shape = "Ellipsoid", reflect = 0.15 })
	deco(m, V(5, 4.4, 5) * k, cf * CF(1.5 * k, 0.8 * k, 0.6 * k), hex("FFDD6B"), "SmoothPlastic", { shape = "Ellipsoid", reflect = 0.15 })
	for i, c in ipairs({ "FF4D6D", "4DB8FF", "6BE675" }) do deco(m, V(1, 1, 1) * k, cf * CF((i - 2) * 2.4 * k, 1.9 * k, -1.6 * k) * A(0.7, i, 0.6), hex(c), "Neon") end
	-- an open chest on top
	solid(m, V(4, 2.2, 2.8) * k, cf * CF(-3.4 * k, 1.3 * k, 1 * k) * A(0, 0.4, 0), hex("8A5A2B"), "Wood")
	deco(m, V(4.2, 0.5, 2.9) * k, cf * CF(-3.4 * k, 3.4 * k, 2.2 * k) * A(rad(60), 0.4, 0), GOLD, "SmoothPlastic")
	deco(m, V(3.2, 1.2, 2) * k, cf * CF(-3.4 * k, 2.5 * k, 1 * k) * A(0, 0.4, 0), hex("FFE27A"), "Neon", { shape = "Ellipsoid" })
end
-- a god carved from one kind of stone
local function statue(m, cf, godId, k, stone, mat)
	local recipe = table.clone(Gods.Info[godId].recipe)
	recipe.scale, recipe.seat, recipe.halo, recipe.x = nil, nil, nil, nil
	local paint = { color = stone, color2 = tint(stone, -0.12), material = Enum.Material[mat or "Marble"], reflect = 0 }
	local g = GodModel.dress({ name = "Statue of " .. Gods.Info[godId].short, recipe = recipe, rarity = "Common" }, godId, { still = true, detail = 1, scale = k, onReady = function(m)
		for _, x in ipairs(m:GetDescendants()) do if x:IsA("ParticleEmitter") or x:IsA("Light") then x:Destroy() end end
		GodRig.paint(m, paint)
	end })
	GodRig.paint(g, paint)
	g:PivotTo(cf * CF(0, 1.6 + 3 * k, 0))
	g.Parent = m
	solid(m, V(5.4 * k, 1.8, 5.4 * k), cf * CF(0, 0.9, 0), tint(stone, -0.15), mat or "Marble")
end
-- glowing circle that marks a boss arena
local function arenaMark(m, place, color)
	local a = Places.Info[place].arena
	local cf = Places.cframe(place) * CF(a.x, a.y, a.z)
	local n = 36
	local w = 2 * a.r * math.tan(pi / n) * 0.72
	for i = 0, n - 1 do deco(m, V(w, 0.14, 0.7), cf * A(0, i / n * 2 * pi, 0) * CF(0, 0.1, -a.r), color, "Neon", { alpha = 0.15 }) end
	for i = 0, 5 do deco(m, V(0.5, 0.12, a.r * 0.8), cf * A(0, i / 6 * 2 * pi, 0) * CF(0, 0.08, -a.r * 0.52), color, "Neon", { alpha = 0.55 }) end
end
local function open(id): (any, CFrame)
	local p = Places.Info[id]
	return K.model(p.name, p.zone), Places.cframe(id)
end

-- 🏖️ BEACH ----------------------------------------------------------------------------------------
local function tides()
	local m, b = open("tides")
	local STONE, SEA, DEEP = hex("F1EBDD"), hex("4FC3D9"), hex("1F7FA6")
	disc(m, b * CF(0, -0.2, 0), 41, 2, { color = hex("E3D9C3"), mat = "Marble", collide = true })
	disc(m, b * CF(0, 0, 0), 36, 2.4, { color = STONE, mat = "Marble", collide = true })
	disc(m, b * CF(0, 0.03, 0), 21, 2.42, { color = DEEP, mat = "Marble", collide = true })
	disc(m, b * CF(0, 0.1, 0), 19, 2.44, { color = SEA, mat = "Neon", alpha = 0.55 })
	for i = 0, 2 do solid(m, V(18 - i, 0.7, 3), b * CF(0, 0.2 + i * 0.3, -44 + i * 2.6), STONE, "Marble") end
	-- outer wall with tall sea windows
	local gaps = { [0] = true, [4] = true, [8] = true, [12] = true }
	ringWall(m, b * CF(0, 1, 0), 36, 19, 2.4, 16, STONE, "Marble", gaps)
	for i = 4, 12, 4 do
		local c = b * A(0, -i / 16 * 2 * pi, 0) * CF(0, 1, -36)
		solid(m, V(15.4, 6, 2.4), c * CF(0, 3, 0), STONE, "Marble")
		deco(m, V(15, 13, 0.4), c * CF(0, 12.5, 0), SEA, "Neon", { alpha = 0.5 })
	end
	ringFloor(m, b * CF(0, 20.6, 0), 33, 38.4, 16, hex("E3D9C3"), "Marble", nil, 1.6)
	for i = 0, 15 do
		if i ~= 0 then K.pillar(m, b * A(0, -(i + 0.5) / 16 * 2 * pi, 0) * CF(0, 1, -27.4), 19, 1.1, STONE) end
	end
	-- balcony, reached by two staircases, with a view of the pool and the sea
	local openFront = { [0] = true, [1] = true, [2] = true, [3] = true, [4] = true, [12] = true, [13] = true, [14] = true, [15] = true }
	ringFloor(m, b * CF(0, 13, 0), 28.6, 35, 16, hex("E3D9C3"), "Marble", openFront)
	ringRail(m, b * CF(0, 13, 0), 28.8, 16, GOLD, openFront)
	for _, s in ipairs({ -1, 1 }) do
		stairs(m, b * CF(s * 31, 1.2, -13) * A(0, pi, 0) * CF(0, 0, 0), 5, 10, 1.2, 1.5, hex("E3D9C3"), "Marble", if s > 0 then "right" else "left")
		solid(m, V(6.4, 1.2, 8), b * CF(s * 31.4, 12.4, 5.6), hex("E3D9C3"), "Marble")
	end
	-- half-open shell roof
	dome(m, b * CF(0, 20.6, 0), 35, 20, 16, 5, 0, 3, 1.2, function(k, i)
		if i % 2 == 1 and k == 1 then return { color = SEA, mat = "Glass", alpha = 0.35, collide = false } end
		return { color = if (i + k) % 2 == 0 then hex("FFD9C7") else hex("FFF4EA"), mat = "SmoothPlastic", shadow = k == 0 }
	end)
	for i = 0, 7 do lamp(m, b * A(0, i / 8 * 2 * pi, 0) * CF(0, 12, -24), hex("9BF0FF"), 34) end
	for _, s in ipairs({ -1, 1 }) do
		statue(m, b * CF(s * 15, 0.8, -40), "poseidon", 1.5, hex("E9E1CF"))
		banner(m, b * CF(s * 12.5, 19, -34.2), 4, 10, DEEP, hex("7DF9FF"))
	end
	treasurePile(m, b * CF(0, 13, 32), 0.8)
	K.sign(m, b * CF(0, 24.5, -38.8), "🌊 TEMPLE OF THE TIDES", DEEP, 26, 4.4)
	arenaMark(m, "tides", hex("7DF9FF"))
end

local function galleon()
	local m, b = open("galleon")
	local PLANK, HULL, SAIL = hex("B58A5C"), hex("6E4A2C"), hex("F0E6D2")
	b *= CF(0, -0.6, 0) * A(0, 0, rad(4)) -- run aground, leaning a little
	solid(m, V(17, 1.4, 58), b * CF(0, 0.6, 0), PLANK, "WoodPlanks") -- hold floor
	-- hull sides; the front-right side has a hole you can walk through
	for _, s in ipairs({ -1, 1 }) do
		local side = b * CF(s * 9.6, 0.6, 0) * A(0, pi / 2, 0) * A(s * rad(-7), 0, 0)
		wall(m, side, 58, 11.4, 1.2, HULL, "WoodPlanks", if s < 0 then { { 15, 9, 8 } } else { { -14, 5, 3.4, sill = 5 }, { 6, 5, 3.4, sill = 5 } })
		deco(m, V(59, 0.9, 1.6), side * CF(0, 11.8, 0), GOLD, "Wood")
	end
	solid(m, V(20, 11.6, 1.2), b * CF(0, 6.4, 29), HULL, "WoodPlanks")
	for i = 0, 3 do -- pointed bow
		solid(m, V(19 - i * 5, 11.6 - i, 2.8), b * CF(0, 6.4 + i * 0.7, -30 - i * 2.6), HULL, "WoodPlanks")
	end
	deco(m, V(1.2, 1.2, 20), b * CF(0, 14.5, -44) * A(rad(20), 0, 0), HULL, "Wood") -- bowsprit
	-- deck with a hatch in the middle
	solid(m, V(20.6, 1, 20), b * CF(0, 12.4, -19), PLANK, "WoodPlanks")
	solid(m, V(20.6, 1, 22), b * CF(0, 12.4, 18), PLANK, "WoodPlanks")
	solid(m, V(12.4, 1, 16), b * CF(4.1, 12.4, -1), PLANK, "WoodPlanks")
	stairs(m, b * CF(-6, 1.3, -9) * A(0, pi, 0), 5, 9, 1.24, 1.8, PLANK, "WoodPlanks", "left")
	for _, s in ipairs({ -1, 1 }) do
		solid(m, V(0.5, 0.6, 56), b * CF(s * 10, 15.8, 0), HULL, "Wood")
		for i = -4, 4 do deco(m, V(0.5, 3, 0.5), b * CF(s * 10, 14.2, i * 6.6), HULL, "Wood") end
	end
	-- captain's cabin with a roof deck
	local c = b * CF(0, 12.9, 20)
	wall(m, c * CF(0, 0, -8), 18, 9, 0.8, HULL, "WoodPlanks", { { 0, 5, 7 } })
	wall(m, c * CF(0, 0, 9), 18, 9, 0.8, HULL, "WoodPlanks", { { -4.5, 4, 3.4, sill = 3, glass = hex("FFE27A") }, { 4.5, 4, 3.4, sill = 3, glass = hex("FFE27A") } })
	for _, s in ipairs({ -1, 1 }) do wall(m, c * CF(s * 9, 0, 0.5) * A(0, pi / 2, 0), 17, 9, 0.8, HULL, "WoodPlanks", { { 0, 4, 3.4, sill = 3 } }) end
	solid(m, V(20, 1, 19), c * CF(0, 9.5, 0.5), PLANK, "WoodPlanks")
	stairs(m, c * CF(-6.6, 0, -19) * A(0, pi, 0), 4, 8, 1.25, 1.36, PLANK, "WoodPlanks", "left")
	solid(m, V(8, 0.6, 4), c * CF(0, 3, 4), WOOD, "Wood")
	for _, s in ipairs({ -1, 1 }) do solid(m, V(0.8, 3, 3.4), c * CF(s * 3.2, 1.5, 4), WOOD, "Wood") end
	deco(m, V(4.6, 0.1, 3), c * CF(0, 3.4, 4) * A(0, 0.2, 0), hex("F3E3B5")) -- map
	bookcase(m, c * CF(-7.4, 0, 3) * A(0, -pi / 2, 0), 7, 7, WOOD)
	lamp(m, c * CF(0, 7, 2), hex("FFD9A0"), 26)
	-- masts and torn sails
	for i, z in ipairs({ -16, 6 }) do
		disc(m, b * CF(4, 32, z), 0.9, 42, { color = HULL, mat = "Wood", collide = true, shadow = true })
		for k = 0, 1 do
			deco(m, V(24 - k * 6, 0.8, 0.8), b * CF(4, 44 - k * -7 - 8, z), HULL, "Wood")
			deco(m, V(21 - k * 6, 11, 0.4), b * CF(4 + k, 30 + k * 13, z + 1.4) * A(rad(8), 0, rad(if i == 1 then 3 else -4)), SAIL, "Fabric")
		end
	end
	disc(m, b * CF(4, 41, -16), 3.4, 0.8, { color = PLANK, mat = "WoodPlanks", collide = true }) -- crow's nest
	local truss = Instance.new("TrussPart")
	truss.Size, truss.CFrame, truss.Anchored, truss.Color = V(2, 28, 2), b * CF(4, 26.9, -13.8), true, HULL
	truss.Parent = m
	-- the hold: barrels, crates, a hammock and a lot of gold
	for i = 0, 5 do disc(m, b * CF(6 - (i % 2) * 2.6, 2.7, 10 + (i // 2) * 3), 1.4, 3, { color = if i % 2 == 0 then hex("8A5A2B") else hex("9C6B38"), mat = "Wood", collide = true }) end
	for i = 0, 2 do solid(m, V(3, 3, 3), b * CF(-6, 2.8 + (i // 2) * 3, 17 + (i % 2) * 3.4) * A(0, i * 0.3, 0), hex("A9764A"), "WoodPlanks") end
	treasurePile(m, b * CF(1, 1.6, 23), 0.9)
	lamp(m, b * CF(0, 9, 14), hex("FFB866"), 30)
	lamp(m, b * CF(0, 9, -14), hex("FFB866"), 30)
end

local function lighthouse()
	local m, b = open("lighthouse")
	local R, H = 11, 58
	disc(m, b * CF(0, -0.4, 0), 14, 2.4, { color = hex("9A938C"), mat = "Slate", collide = true, shadow = true })
	for k = 0, 3 do
		ringWall(m, b * CF(0, 0.8 + k * H / 4, 0), R - k * 0.35, H / 4, 1.2, 10, if k % 2 == 0 then WHITE else hex("E8505B"), nil, if k == 0 then { [0] = true } else nil)
	end
	solid(m, V(7.6, 3.6, 1.2), b * CF(0, 13.4, -R), WHITE)
	local top = spiral(m, b * CF(0, 0.8, 0) , 6.4, 6.6, H - 0.6, rad(150), hex("C49A6C"), "WoodPlanks", 2.4)
	-- lamp room: the stairs arrive through the opening in the floor
	local last = math.floor((pi / 2 - top) / (2 * pi) * 10 + 0.5) % 10
	local gap, edge = {}, {}
	for i = 0, 9 do
		local over = (i - last) % 10 < 4
		if over then gap[i] = true else edge[i] = true end
	end
	ringFloor(m, b * CF(0, H + 1, 0), 2, 15, 10, hex("3B4252"), "SmoothPlastic", gap)
	ringFloor(m, b * CF(0, H + 1, 0), 10.6, 15, 10, hex("3B4252"), "SmoothPlastic", edge)
	ringRail(m, b * CF(0, H + 1, 0), 14.6, 10, WHITE)
	disc(m, b * CF(0, H + 6, 0), 2.6, 7, { color = hex("FFF3B0"), mat = "Neon", collide = true })
	for i = 0, 4 do disc(m, b * A(0, i / 5 * 2 * pi, 0) * CF(0, H + 6, -9.6), 0.4, 11, { color = WHITE, collide = true }) end
	for i = 0, 2 do disc(m, b * CF(0, H + 12 + i * 1.7, 0), 11.6 - i * 3.6, 1.8, { color = hex("E8505B"), shadow = i == 0 }) end
	lamp(m, b * CF(0, H + 8, 0), hex("FFF3B0"), 60)
	for i = 0, 3 do lamp(m, b * CF(0, 8 + i * 14, 4), hex("FFE0A8"), 24) end
end

-- 🏜️ DESERT ----------------------------------------------------------------------------------------
-- A hollow stepped pyramid: solid layers above, four walls per layer around the hall below.
local function pyramid(m, b, w, layers, hall, door, hollow)
	local step = w / 2 / layers
	local lh = step * 1.24
	local A1, B1 = hex("E3B566"), hex("D9A652")
	for i = 0, layers - 1 do
		local out = w / 2 - i * step
		local col = if i % 2 == 0 then A1 else B1
		local y = (i + 0.5) * lh
		if i >= hollow then
			solid(m, V(out * 2, lh + 0.1, out * 2), b * CF(0, y, 0), col, "Sandstone")
		else
			local t = out - hall
			for s = -1, 1, 2 do
				solid(m, V(t, lh + 0.1, out * 2), b * CF(s * (hall + t / 2), y, 0), col, "Sandstone")
				if s > 0 or i > 1 then
					solid(m, V(hall * 2, lh + 0.1, t), b * CF(0, y, s * (hall + t / 2)), col, "Sandstone")
				else -- the way in
					local side = hall - door / 2
					for k = -1, 1, 2 do solid(m, V(side, lh + 0.1, t), b * CF(k * (door / 2 + side / 2), y, -(hall + t / 2)), col, "Sandstone") end
				end
			end
		end
	end
	part(m, { size = V(step * 1.5, step * 1.5, step * 1.5), cf = b * CF(0, layers * lh + step * 0.5, 0) * A(0, pi / 4, 0), color = GOLD, mat = "Neon" })
	return lh * hollow, lh
end

local function sunPyramid()
	local m, b = open("pyramid")
	b *= CF(0, -0.4, 0)
	local STONE, TEAL = hex("E8C78A"), hex("2FA7A0")
	local hall = 45
	local ceiling, lh = pyramid(m, b, 150, 13, hall, 14, 5)
	solid(m, V(hall * 2, 2, hall * 2), b * CF(0, 0.4, 0), hex("D2A860"), "Sandstone")
	solid(m, V(14, 2, 34), b * CF(0, 0.4, -60), hex("D2A860"), "Sandstone")
	-- gate
	for _, s in ipairs({ -1, 1 }) do
		solid(m, V(5, 20, 8), b * CF(s * 10, 9, -74), hex("C98F3E"), "Sandstone")
		statue(m, b * CF(s * 17, 1, -82) * A(0, 0, 0), "anubis", 1.8, hex("E2C48D"), "Sandstone")
		K.brazier(m, b * CF(s * 9, 1.4, -86), hex("FFB14A"))
	end
	solid(m, V(26, 5, 9), b * CF(0, 20, -74), hex("C98F3E"), "Sandstone")
	K.sign(m, b * CF(0, 20, -79), "☀️ PYRAMID OF THE SUN", hex("8A4B12"), 24, 4)
	for i = 0, 2 do for _, s in ipairs({ -1, 1 }) do torch(m, b * CF(s * 6.9, 7, -52 - i * 8) * A(0, s * pi / 2, 0), hex("FFB14A")) end end
	-- the great hall
	for _, x in ipairs({ -38, 38 }) do
		for i = 0, 3 do
			local c = b * CF(x, 1.4, -36 + i * 24)
			disc(m, c * CF(0, 7, 0), 2.6, 14, { color = STONE, mat = "Sandstone", collide = true, shadow = true })
			for k = 0, 2 do disc(m, c * CF(0, 3 + k * 4.4, 0), 2.8, 1.1, { color = if k == 1 then GOLD else TEAL, mat = "SmoothPlastic" }) end
		end
	end
	-- upper walkway around three sides, with two staircases
	local up = 15.4
	for _, s in ipairs({ -1, 1 }) do
		solid(m, V(10, 1.4, 80), b * CF(s * 40, up, 5), STONE, "Sandstone")
		solid(m, V(0.8, 2.6, 41), b * CF(s * 35, up + 2, 14.5), GOLD, "SmoothPlastic", { shadow = false })
		stairs(m, b * CF(s * 32, 1.4, -34) * A(0, pi, 0) * CF(0, 0, 0), 6, 11, 1.3, 1.8, STONE, "Sandstone", if s > 0 then "right" else "left")
		solid(m, V(6.4, 1.4, 7), b * CF(s * 32, up, -10.6), STONE, "Sandstone")
		for i = 0, 2 do torch(m, b * CF(s * 44.8, up + 6, -20 + i * 26) * A(0, s * pi / 2, 0), hex("FFB14A")) end
	end
	solid(m, V(70, 1.4, 10), b * CF(0, up, 40), STONE, "Sandstone")
	solid(m, V(60, 2.6, 0.8), b * CF(0, up + 2, 35), GOLD, "SmoothPlastic", { shadow = false })
	for i = -2, 2 do banner(m, b * CF(i * 15, ceiling - 4, 44.4), 6, 12, if i % 2 == 0 then hex("B23A2E") else TEAL, GOLD) end
	-- hieroglyph walls
	for i = 0, 17 do
		local s = if i % 2 == 0 then -1 else 1
		deco(m, V(0.3, 2.4, 1 + i % 3), b * CF(s * 44.8, 6 + (i * 5 % 7), -38 + (i // 2) * 8.6), if i % 3 == 0 then GOLD else TEAL, "Neon", { alpha = 0.2 })
	end
	-- sarcophagi under the walkway, treasure at the back
	for i = 0, 2 do
		for _, s in ipairs({ -1, 1 }) do
			local c = b * CF(s * 41, 1.4, -22 + i * 24)
			solid(m, V(4.4, 2.4, 9), c * CF(0, 1.2, 0), GOLD, "SmoothPlastic")
			deco(m, V(3.4, 1.6, 8), c * CF(0, 2.6, 0), TEAL, "SmoothPlastic", { shape = "Ellipsoid" })
			deco(m, V(2, 1.4, 2), c * CF(0, 3.1, -2.6), hex("D9A066"), nil, { shape = "Ellipsoid" })
		end
	end
	treasurePile(m, b * CF(-16, 1.4, 38), 1.5)
	treasurePile(m, b * CF(16, 1.4, 39), 1.4)
	statue(m, b * CF(0, 1, 39), "ra", 2, GOLD, "SmoothPlastic")
	lamp(m, b * CF(0, ceiling - 5, 0), hex("FFDFA0"), 60)
	lamp(m, b * CF(0, ceiling - 8, 30), hex("FFDFA0"), 50)
	lamp(m, b * CF(0, ceiling - 8, -30), hex("FFDFA0"), 50)
	arenaMark(m, "pyramid", hex("FFC93C"))
	return lh
end

local function tomb()
	local m, b = open("tomb")
	b *= CF(0, -0.5, 0)
	local STONE = hex("DDBB80")
	pyramid(m, b, 80, 9, 24, 10, 3)
	solid(m, V(48, 2, 48), b * CF(0, 0.4, 0), hex("C9A05C"), "Sandstone")
	solid(m, V(10, 2, 18), b * CF(0, 0.4, -32), hex("C9A05C"), "Sandstone")
	-- three small rooms around a crossing: a little maze
	local f = b * CF(0, 1.4, 0)
	wall(m, f * CF(0, 0, -8), 48, 11, 1.6, STONE, "Sandstone", { { -15, 6, 8 }, { 15, 6, 8 } })
	wall(m, f * CF(0, 0, 8), 48, 11, 1.6, STONE, "Sandstone", { { 0, 6, 8 } })
	wall(m, f * CF(-6, 0, 0) * A(0, pi / 2, 0), 14.4, 11, 1.6, STONE, "Sandstone", { { 0, 5, 8 } })
	for i, d in ipairs({ { 0, -23.4, 0 }, { -23.8, 0, -pi / 2 }, { 23.8, 0, pi / 2 }, { 0, 23.8, pi } }) do
		if i > 1 then torch(m, f * CF(d[1], 7, d[2]) * A(0, d[3], 0), hex("6BFFCF")) end
	end
	for i = -1, 1, 2 do
		solid(m, V(4, 2.4, 8), f * CF(i * 13, 1.2, 16), hex("8C6A3A"), "Sandstone")
		deco(m, V(3.2, 1.4, 7), f * CF(i * 13, 2.8, 16), hex("F2EAD8"), nil, { shape = "Ellipsoid" })
	end
	statue(m, f * CF(-15, 0, 2) * A(0, -pi / 2, 0), "bastet", 1.1, hex("3B3346"), "Slate")
	treasurePile(m, f * CF(0, 0, 19), 0.9)
	lamp(m, f * CF(-15, 9, -15), hex("9BFFE0"), 26)
	lamp(m, f * CF(15, 9, 0), hex("FFD9A0"), 26)
	lamp(m, f * CF(0, 9, 16), hex("FFD9A0"), 30)
end

-- ❄️ FROZEN KINGDOM ---------------------------------------------------------------------------------
local function castle()
	local m, b = open("castle")
	local ICE, DEEP, PALE, SNOW = hex("BFEBFF"), hex("6FB9EA"), hex("E4F7FF"), hex("F4FBFF")
	local FLOOR = hex("D6F0FC")
	local WX, Z0, Z1, H = 56, -58, 62, 24 -- curtain wall
	solid(m, V(WX * 2 + 6, 2, Z1 - Z0 + 6), b * CF(0, 0, 2), PALE, "Ice")
	for i = 0, 1 do solid(m, V(20, 0.7, 4), b * CF(0, 0.1 + i * 0.4, -66 + i * 3), PALE, "Ice") end
	local f = b * CF(0, 1, 0)
	-- outer walls with a walkway on top
	wall(m, f * CF(0, 0, Z0), WX * 2, H, 4, ICE, "Ice", { { 0, 16, 17 } })
	wall(m, f * CF(0, 0, Z1), WX * 2, H, 4, ICE, "Ice")
	for _, s in ipairs({ -1, 1 }) do
		wall(m, f * CF(s * WX, 0, 2) * A(0, pi / 2, 0), Z1 - Z0, H, 4, ICE, "Ice")
		solid(m, V(7, 1, 95), f * CF(s * (WX - 5), H - 0.5, 12.5), PALE, "Ice")
		solid(m, V(7, 1, 8), f * CF(s * (WX - 5), H - 0.5, -50), PALE, "Ice")
		stairs(m, f * CF(s * (WX - 6.5), 0, -8), 4.6, 18, 1.3, 2.1, PALE, "Ice")
		for i = 0, 9 do solid(m, V(1.6, 3.4, 6), f * CF(s * (WX + 1), H + 1.7, -50 + i * 11.6), ICE, "Ice", { shadow = false }) end
	end
	solid(m, V(106, 1, 7), f * CF(0, H - 0.5, Z0 + 5), PALE, "Ice")
	for i = -4, 4 do solid(m, V(6, 3.4, 1.6), f * CF(i * 12, H + 1.7, Z0 - 1), ICE, "Ice", { shadow = false }) end
	-- corner towers and gatehouse
	local function tower(x, z, h, r, from) -- `from`: stands on the roof instead of the ground
		from = from or -1
		disc(m, f * CF(x, (h + from) / 2, z), r, h - from, { color = ICE, mat = "Ice", collide = true, shadow = true })
		disc(m, f * CF(x, h, z), r * 1.2, 2, { color = DEEP, mat = "Ice" })
		for i = 0, 4 do disc(m, f * CF(x, h + 2 + i * r * 0.66, z), r * (1.1 - i * 0.22), r * 0.7, { color = if i % 2 == 0 then DEEP else hex("8CCBF2"), mat = "Ice", shadow = i == 0 }) end
		deco(m, V(2, 2, 2), f * CF(x, h + 3 + 5 * r * 0.66, z), WHITE, "Neon", { shape = "Ball" })
		for i = 0, if from > 0 then 1 else 2 do deco(m, V(1.6, 4, 0.5), f * CF(x, (if from > 0 then from + 8 else h * 0.42) + i * 9, z) * A(0, (if z < 0 then 0 else pi) + (i - 1) * 0.5, 0) * CF(0, 0, -r), hex("FFF3B0"), "Neon") end
	end
	tower(-WX, Z0, 42, 8) tower(WX, Z0, 42, 8) tower(-WX, Z1, 52, 9) tower(WX, Z1, 52, 9)
	tower(-13, Z0 - 1, 34, 5) tower(13, Z0 - 1, 34, 5)
	K.sign(m, f * CF(0, 21, Z0 - 3), "❄️ CASTLE OF THE FROST KING", hex("2C5F8A"), 20, 4)
	for i = -3, 3 do disc(m, f * CF(i * 2.2, 15.6, Z0 - 1.4), 0.3, 4, { color = hex("3E5C76") }) end -- raised gate
	-- courtyard: frozen fountain, trees and guards of ice
	disc(m, f * CF(0, 0.8, -36), 7, 1.8, { color = ICE, mat = "Ice", collide = true, shadow = true })
	disc(m, f * CF(0, 1.4, -36), 6, 1, { color = hex("7FD6F7"), mat = "Neon", alpha = 0.3 })
	for i = 0, 6 do deco(m, V(1.6, 9 - i % 3 * 2, 1.6), f * CF(0, 4, -36) * A(0, i * 0.9, 0) * A(rad(16), 0, 0) * CF(0, 1, 0), if i % 2 == 0 then hex("9FE6FF") else WHITE, "Glass", { alpha = 0.15, shape = "Ellipsoid" }) end
	for _, s in ipairs({ -1, 1 }) do
		statue(m, f * CF(s * 14, 0, -20), "thor", 1.5, hex("A9DDF5"), "Ice")
		statue(m, f * CF(s * 26, 0, -47) * A(0, -s * rad(60), 0), "skadi", 1.2, hex("A9DDF5"), "Ice")
		for i = 0, 1 do K.Plants.pine(m, f * CF(s * (24 + i * 10), 0, -36 + i * 7), 0.9, true) end
	end
	-- THE GREAT HALL
	local KX, K0, K1, KH = 40, -12, 48, 40
	wall(m, f * CF(0, 0, K0), KX * 2, KH, 3, hex("CDEFFF"), "Ice", { { -27, 7, 14, sill = 14, glass = hex("7DE3FF") }, { 0, 15, 20 }, { 27, 7, 14, sill = 14, glass = hex("7DE3FF") } })
	wall(m, f * CF(0, 0, K1), KX * 2, KH, 3, hex("CDEFFF"), "Ice", { { -24, 8, 16, sill = 18, glass = hex("7DE3FF") }, { 0, 14, 18, sill = 18, glass = hex("C9F2FF") }, { 24, 8, 16, sill = 18, glass = hex("7DE3FF") } })
	for _, s in ipairs({ -1, 1 }) do
		wall(m, f * CF(s * KX, 0, (K0 + K1) / 2) * A(0, pi / 2, 0), K1 - K0 - 3, KH, 3, hex("CDEFFF"), "Ice", { { -16, 6, 12, sill = 20, glass = hex("7DE3FF") }, { 0, 6, 12, sill = 20, glass = hex("7DE3FF") }, { 16, 6, 12, sill = 20, glass = hex("7DE3FF") } })
	end
	solid(m, V(76, 0.6, 57), f * CF(0, 0.3, 18), FLOOR, "Marble")
	deco(m, V(9, 0.14, 46), f * CF(0, 0.66, 12), hex("2C5F8A"), "Fabric")
	-- balcony on three sides; two grand staircases lead up
	local up = 17.4
	for _, s in ipairs({ -1, 1 }) do
		solid(m, V(9, 1.2, 40), f * CF(s * 34, up - 0.6, 26), PALE, "Ice")
		solid(m, V(0.8, 0.8, 32), f * CF(s * 29.8, up + 3, 22), DEEP, "SmoothPlastic", { shadow = false })
		for i = 0, 6 do deco(m, V(0.7, 3, 0.7), f * CF(s * 29.8, up + 1.5, 6 + i * 5.3), DEEP, "SmoothPlastic") end
		stairs(m, f * CF(s * 34, 0.6, -10) * A(0, pi, 0), 8, 12, 1.4, 1.4, PALE, "Ice", if s > 0 then "right" else "left")
		for i = 0, 2 do K.pillar(m, f * CF(s * 30.4, 0.6, 9 + i * 14), up - 1.2, 1.2, WHITE, "Marble") end
		-- under the balcony: a library on one side, an armoury on the other
		if s < 0 then
			for i = 0, 2 do bookcase(m, f * CF(-37, 0.6, 12 + i * 11) * A(0, -pi / 2, 0), 9, 12, hex("8CB4CC")) end
		else
			for i = 0, 4 do
				local c = f * CF(37.6, 7, 9 + i * 7) * A(0, pi / 2, 0)
				deco(m, V(4, 4, 0.6), c * CF(0, 0, 0), if i % 2 == 0 then hex("3E5C76") else hex("7D1F2C"), nil, { shape = "Ellipsoid" })
				deco(m, V(0.35, 7, 0.35), c * CF(0, 0, -0.4) * A(0, 0, rad(40)), hex("DDE7F0"), "SmoothPlastic")
				deco(m, V(0.35, 7, 0.35), c * CF(0, 0, -0.4) * A(0, 0, rad(-40)), hex("DDE7F0"), "SmoothPlastic")
			end
		end
	end
	solid(m, V(60, 1.2, 9), f * CF(0, up - 0.6, 41.6), PALE, "Ice")
	solid(m, V(58, 0.8, 0.8), f * CF(0, up + 3, 37.4), DEEP, "SmoothPlastic", { shadow = false })
	for i = -5, 5 do deco(m, V(0.7, 3, 0.7), f * CF(i * 5.4, up + 1.5, 37.4), DEEP, "SmoothPlastic") end
	-- throne under the balcony
	for i = 0, 2 do solid(m, V(18 - i * 3, 0.9, 9 - i * 2), f * CF(0, 1 + i * 0.9, 42), if i == 1 then DEEP else PALE, "Ice") end
	solid(m, V(6, 2.6, 4), f * CF(0, 4.4, 43), hex("9FE6FF"), "Ice")
	solid(m, V(6.4, 11, 1.2), f * CF(0, 8, 45), hex("9FE6FF"), "Ice")
	for i = -2, 2 do deco(m, V(1.1, 6 - math.abs(i) * 1.4, 1), f * CF(i * 1.5, 13.6 - math.abs(i) * 0.5, 45) * A(0, 0, rad(-i * 12)), WHITE, "Neon", { shape = "Ellipsoid" }) end
	for _, s in ipairs({ -1, 1 }) do
		treasurePile(m, f * CF(s * 16, 0.6, 42), 1)
		banner(m, f * CF(s * 14, 36, K1 - 1.8), 6, 13, hex("2C5F8A"), hex("BFEBFF"))
		banner(m, f * CF(s * 13, 36, K0 + 1.8), 6, 13, hex("2C5F8A"), hex("BFEBFF"))
		statue(m, f * CF(s * 25, up, 41.6), "odin", 1.1, hex("A9DDF5"), "Ice")
	end
	-- chandeliers
	for _, z in ipairs({ 6, 28 }) do
		disc(m, f * CF(0, 33, z), 0.2, 12, { color = GOLD })
		for i = 0, 7 do
			local c = f * CF(0, 27, z) * A(0, i / 8 * 2 * pi, 0) * CF(0, 0, -6)
			deco(m, V(4.8, 0.5, 0.5), c, GOLD, "SmoothPlastic")
			deco(m, V(0.9, 2.6, 0.9), c * CF(0, -1.4, 0), hex("BDF1FF"), "Neon", { shape = "Ellipsoid" })
		end
		lamp(m, f * CF(0, 24, z), hex("8FC9F0"), 44)
	end
	-- roof: you can reach it from the balcony by the spiral stair in the corner
	solid(m, V(68, 1.6, 63), f * CF(-7.5, KH + 0.8, 18), hex("A8DDF5"), "Ice")
	solid(m, V(15, 1.6, 47), f * CF(34, KH + 0.8, 10), hex("A8DDF5"), "Ice")
	local sc = f * CF(33, up, 41)
	spiral(m, sc, 3.6, 4.4, KH + 1.6 - up, rad(-60), PALE, "Ice", 1.2)
	for _, s in ipairs({ -1, 1 }) do
		for i = 0, 5 do solid(m, V(1.4, 3, 5), f * CF(s * (KX + 0.6), KH + 3, -8 + i * 10.4), ICE, "Ice", { shadow = false }) end
	end
	for i = -3, 3 do solid(m, V(5, 3, 1.4), f * CF(i * 11, KH + 3, K0 - 0.6), ICE, "Ice", { shadow = false }) end
	tower(-30, 38, 74, 7, KH)
	tower(0, 40, 92, 8, KH)
	-- between the hall and the outer wall, at the very back
	K.relic("frozen", f * CF(20, 3, 55), hex("6FE3FF"))
	arenaMark(m, "castle", hex("6FE3FF"))
end

local function igloo(x, z, face, y)
	local m = K.model("Igloo", "frozen")
	local b = CF(x, y, z) * A(0, face, 0)
	disc(m, b * CF(0, 0, 0), 11, 0.8, { color = hex("D9F2FF"), mat = "Ice", collide = true })
	dome(m, b, 11, 11, 10, 3, 0, 3, 1.4, function(k, i)
		if i == 0 and k == 0 then return nil end
		return { color = if (i + k) % 2 == 0 then hex("F0FAFF") else hex("DDF3FF"), mat = "Ice", shadow = k < 2 }
	end)
	for i = 0, 2 do deco(m, V(0.7, 3.4, 0.7), b * CF(0, 0.7, 2) * A(0, i * 1.05, 0) * A(rad(80), 0, 0), WOOD, "Wood") end
	local fire = deco(m, V(1.8, 2.8, 1.8), b * CF(0, 1.9, 2), hex("FFB14A"), "Neon", { shape = "Ellipsoid" })
	PartKit.light(fire, hex("FFB14A"), 24, 1.4)
	solid(m, V(4, 1, 6.4), b * CF(-6, 0.9, 2) * A(0, 0.4, 0), hex("8C5A3A"), "Fabric")
	solid(m, V(3, 2, 3), b * CF(6, 1.4, 2) * A(0, 0.6, 0), hex("8A5A2B"), "Wood")
end

-- 💀 UNDERWORLD ---------------------------------------------------------------------------------------
local function skull()
	local m, b = open("skull")
	local BONE, SHADE, FIRE = hex("EDE3CF"), hex("D6C9B0"), hex("FF4D3D")
	local R = 41
	disc(m, b * CF(0, -0.4, 0), 45, 2.4, { color = hex("3A2A44"), mat = "Slate", collide = true })
	disc(m, b * CF(0, -0.1, 0), 38, 2.2, { color = hex("4A3A55"), mat = "Slate", collide = true })
	for i = 0, 2 do solid(m, V(17, 0.8, 5), b * CF(0, 0.1 + i * 0.2, -52 + i * 4), SHADE, "Slate") end
	-- the skull: jaw wall, then a dome with two eye windows you can shoot out of
	ringWall(m, b * CF(0, 0.6, 0), R, 15, 3, 16, BONE, "Slate", { [0] = true }, SHADE)
	dome(m, b * CF(0, 15.2, 0), R, 42, 16, 5, 0, 5, 2.4, function(k, i)
		if k == 0 and (i == 1 or i == 15) then return nil end
		return { color = if (i + k) % 2 == 0 then BONE else hex("E5DAC4"), mat = "Slate", shadow = k < 3 }
	end)
	for _, s in ipairs({ -1, 1 }) do
		local e = b * A(0, -s / 16 * 2 * pi, 0) * CF(0, 21, -42)
		for i = 0, 11 do deco(m, V(5, 2.4, 3), e * A(0, 0, i / 12 * 2 * pi) * CF(0, 8.4, 0), DARK, "Slate") end
		local eye = deco(m, V(5, 5, 2), e * CF(0, 0, -1), FIRE, "Neon", { shape = "Ellipsoid", alpha = 0.25 })
		PartKit.light(eye, FIRE, 44, 2)
		deco(m, V(20, 8, 9), b * CF(s * 17, 33.5, -34) * A(0, s * rad(-22), s * rad(-12)), BONE, "Slate", { shape = "Ellipsoid" }) -- brows
		deco(m, V(13, 9, 9), b * CF(s * 27, 13, -30), BONE, "Slate", { shape = "Ellipsoid" }) -- cheeks
		-- horns
		local h = b * CF(s * 26, 46, -14) * A(0, 0, -s * rad(38))
		for i = 0, 4 do
			deco(m, V(9 - i * 1.6, 13, 9 - i * 1.6), h * CF(0, 5, 0), if i > 2 then hex("5A4A3A") else hex("8A7A66"), "Slate", { shape = "Ellipsoid", shadow = i < 2 })
			h = h * CF(0, 9, 0) * A(0, 0, s * rad(20))
		end
	end
	for _, s in ipairs({ -1, 1 }) do deco(m, V(3.4, 7, 2.4), b * CF(s * 2.6, 22, -43.6) * A(0, 0, s * rad(18)), DARK, "Slate", { shape = "Ellipsoid" }) end
	for i = -3, 3 do -- teeth over the door
		solid(m, V(2.3, 5.4 - math.abs(i) * 0.5, 2.4), b * CF(i * 2.4, 13.6 + math.abs(i) * 0.3, -42.4), WHITE, "Slate", { shadow = false })
	end
	for _, s in ipairs({ -1, 1 }) do for i = 0, 1 do deco(m, V(2.6, 3.4 - i, 2.4), b * CF(s * (6.6 - i * 0.2), 2 - i * 0.2, -43.4 - i * 2), WHITE, "Slate") end end
	-- inside: balcony at eye level, bone stairs on both sides
	local gone = { [0] = false, [2] = true, [3] = true, [4] = true, [12] = true, [13] = true, [14] = true }
	ringFloor(m, b * CF(0, 15.4, 0), 30, 40, 16, hex("5A4668"), "Slate", { [3] = true, [4] = true, [12] = true, [13] = true })
	ringRail(m, b * CF(0, 15.4, 0), 30.2, 16, SHADE, gone)
	for _, s in ipairs({ -1, 1 }) do
		stairs(m, b * CF(s * 34, 1, 13), 7, 11, 1.32, 1.9, SHADE, "Slate")
		solid(m, V(8.4, 1.2, 14), b * CF(s * 34, 14.8, -14.8), hex("5A4668"), "Slate")
	end
	for i = 0, 7 do
		local c = b * A(0, (i + 0.5) / 8 * 2 * pi, 0) * CF(0, 1, -31)
		for k = 0, 2 do disc(m, c * CF(0, 2.6 + k * 4.8, 0), 1.3 + (k % 2) * 0.3, 4.9, { color = if k % 2 == 0 then BONE else SHADE, mat = "Slate", collide = true, shadow = true }) end
	end
	-- throne of bones, soul fire, chandelier of ribs
	local t = b * CF(0, 1, 33)
	solid(m, V(14, 1.4, 9), t * CF(0, 0.7, 0), hex("2A1E33"), "Slate")
	solid(m, V(6, 3, 4), t * CF(0, 2.8, 0.6), BONE, "Slate")
	solid(m, V(7, 10, 1.4), t * CF(0, 7, 3), BONE, "Slate")
	for i = -2, 2 do deco(m, V(1.2, 6, 1.2), t * CF(i * 1.7, 12.6 - math.abs(i), 3) * A(0, 0, -i * rad(14)), hex("6BFFCF"), "Neon", { shape = "Ellipsoid" }) end
	for i = 0, 5 do
		local c = b * A(0, (i + 0.5) / 6 * 2 * pi, 0) * CF(0, 0, -37)
		if i == 2 or i == 3 then K.brazier(m, c * CF(0, 1, 2.4), if i % 2 == 0 then hex("6BFFCF") else hex("B45CFF")) end
	end
	treasurePile(m, b * CF(-13, 1, 33) * A(0, 0.4, 0), 0.9)
	lamp(m, b * CF(0, 34, 0), hex("C08CFF"), 60)
	lamp(m, b * CF(0, 10, 0), hex("FF8A6B"), 50)
	K.sign(m, b * CF(0, 31, -47), "💀 SKULL OF EREBUS", hex("3A1420"), 20, 4)
	K.relic("underworld", b * CF(0, 4, 48), hex("FFD75E"))
	arenaMark(m, "skull", FIRE)
end

local function judgement()
	local m, b = open("judgement")
	local STONE, VIOLET = hex("4B3C5C"), hex("B45CFF")
	solid(m, V(44, 2, 38), b * CF(0, 0, 0), hex("352A42"), "Slate")
	for i = 0, 1 do solid(m, V(16, 0.7, 3), b * CF(0, i * 0.4, -21.6 + i * 1.6), STONE, "Slate") end
	local f = b * CF(0, 1, 0)
	wall(m, f * CF(0, 0, -17), 40, 18, 2, STONE, "Slate", { { -12, 5, 9, sill = 6, glass = VIOLET }, { 0, 9, 13 }, { 12, 5, 9, sill = 6, glass = VIOLET } })
	wall(m, f * CF(0, 0, 17), 40, 18, 2, STONE, "Slate")
	for _, s in ipairs({ -1, 1 }) do
		wall(m, f * CF(s * 20, 0, 0) * A(0, pi / 2, 0), 34, 18, 2, STONE, "Slate", { { -8, 4, 9, sill = 6, glass = VIOLET }, { 8, 4, 9, sill = 6, glass = VIOLET } })
		for i = 0, 2 do K.pillar(m, f * CF(s * 12, 0, -10 + i * 10), 17, 1.2, hex("6A587E"), "Slate") end
		torch(m, f * CF(s * 6, 8, 15.8), hex("6BFFCF"))
		for i = -1, 1 do solid(m, V(5, 1.4, 2.4), f * CF(s * 6.4, 0.7, -8 + i * 5), hex("5A4668"), "Slate", { shadow = false }) end -- benches
	end
	-- roof with stairs up to it
	solid(m, V(34.6, 1.4, 36), f * CF(3.7, 18.7, 0), hex("352A42"), "Slate")
	solid(m, V(7.4, 1.4, 17.5), f * CF(-17.3, 18.7, 9.25), hex("352A42"), "Slate")
	solid(m, V(7.4, 1.4, 8.9), f * CF(-17.3, 18.7, -13.55), hex("352A42"), "Slate")
	stairs(m, f * CF(-16.4, 0, 15) , 5.4, 14, 1.37, 1.72, hex("6A587E"), "Slate", "right")
	for i = -3, 3 do solid(m, V(3.4, 3, 1.2), f * CF(i * 6, 20.8, 17), STONE, "Slate", { shadow = false }) end
	-- the scales that weigh every soul
	local c = f * CF(0, 0, 10)
	solid(m, V(10, 1.6, 7), c * CF(0, 0.8, 0), hex("2A1E33"), "Slate")
	disc(m, c * CF(0, 7, 0), 0.6, 11, { color = GOLD, collide = true })
	deco(m, V(14, 0.7, 0.7), c * CF(0, 12.4, 0) * A(0, 0, rad(8)), GOLD, "SmoothPlastic")
	for _, s in ipairs({ -1, 1 }) do
		local y = 12.4 + s * 0.97
		disc(m, c * CF(s * 6.6, y - 3, 0), 0.12, 6, { color = GOLD })
		disc(m, c * CF(s * 6.6, y - 6, 0), 2.4, 0.5, { color = GOLD })
		deco(m, V(2, 2, 2), c * CF(s * 6.6, y - 4.8, 0), if s > 0 then hex("FF4D6D") else hex("9BFFE0"), "Neon", { shape = "Ellipsoid" })
	end
	lamp(m, f * CF(0, 14, 0), hex("C9A6FF"), 44)
	K.sign(m, f * CF(0, 20.6, -19), "⚖️ HALL OF JUDGEMENT", hex("2A1E33"), 20, 3.6)
end

local function crypt(id, glow)
	local m, b = open(id)
	local STONE = hex("5A4A6B")
	solid(m, V(16, 1.6, 20), b * CF(0, 0, 0), hex("352A42"), "Slate")
	local f = b * CF(0, 0.8, 0)
	wall(m, f * CF(0, 0, -9), 14, 10, 1.4, STONE, "Slate", { { 0, 5.4, 8 } })
	wall(m, f * CF(0, 0, 9), 14, 10, 1.4, STONE, "Slate", { { 0, 4, 4, sill = 4, glass = glow } })
	for _, s in ipairs({ -1, 1 }) do
		wall(m, f * CF(s * 7, 0, 0) * A(0, pi / 2, 0), 18, 10, 1.4, STONE, "Slate")
		part(m, { shape = "Wedge", size = V(21, 5, 8.4), cf = f * CF(s * 4.2, 12.5, 0) * A(0, -s * pi / 2, 0), color = hex("2A1E33"), mat = "Slate", collide = true, shadow = true })
		K.pillar(m, f * CF(s * 5, -0.6, -11), 10.4, 0.7, hex("8A7A9C"), "Slate")
	end
	solid(m, V(4.4, 2.6, 8), f * CF(0, 1.3, 3), hex("7A6A8C"), "Slate")
	deco(m, V(3.4, 1, 7), f * CF(0.9, 3.2, 3) * A(0, 0.14, rad(-8)), hex("8A7A9C"), "Slate")
	deco(m, V(3, 1.4, 6), f * CF(0, 2.3, 3), glow, "Neon", { shape = "Ellipsoid", alpha = 0.2 })
	lamp(m, f * CF(0, 7, 0), glow, 22)
	for i = 0, 3 do deco(m, V(0.5, 1 + i % 2 * 0.6, 0.5), f * CF(-5 + (i % 2) * 10, 0.7, -5 + (i // 2) * 9), hex("FFF3D9"), "Neon") end
end

local function nyxTower()
	local m, b = open("nyxtower")
	local STONE, H = hex("2E2440"), 50
	disc(m, b * CF(0, -0.4, 0), 13, 2.4, { color = hex("1F1830"), mat = "Slate", collide = true })
	for k = 0, 4 do
		ringWall(m, b * CF(0, 0.6 + k * H / 5, 0), 10.6, H / 5, 1.4, 8, if k % 2 == 0 then STONE else hex("3A2F52"), "Slate", if k == 0 then { [0] = true } else { [(k * 3) % 8] = true })
		local c = b * A(0, -((k * 3) % 8) / 8 * 2 * pi, 0) * CF(0, 0.6 + (k + 0.5) * H / 5, -10.6)
		if k > 0 then deco(m, V(8.6, H / 5, 0.4), c, hex("9C7BFF"), "Neon", { alpha = 0.55 }) end
	end
	spiral(m, b * CF(0, 0.6, 0), 6, 6.4, H - 1, rad(150), hex("5A4A78"), "Slate", 2.2)
	ringFloor(m, b * CF(0, H + 0.8, 0), 9.4, 15, 8, STONE, "Slate")
	ringRail(m, b * CF(0, H + 0.8, 0), 14.6, 8, hex("9C7BFF"))
	deco(m, V(9, 9, 9), b * CF(0, H + 14, 0), hex("B8A7FF"), "Neon", { shape = "Ball", alpha = 0.1 })
	deco(m, V(8, 8.4, 8.4), b * CF(2.6, H + 15, -1), hex("1F1830"), nil, { shape = "Ball" })
	lamp(m, b * CF(0, H + 9, 0), hex("B8A7FF"), 40)
	for i = 0, 2 do lamp(m, b * CF(0, 8 + i * 16, 4), hex("9C7BFF"), 24) end
end

-- ⚡ OLYMPUS -------------------------------------------------------------------------------------------
local function colosseum()
	local m, b = open("colosseum")
	local STONE, CREAM, SKY = hex("F4EDDC"), hex("E6DAC0"), hex("7FD8FF")
	disc(m, b * CF(0, -2, 0), 51, 5, { color = CREAM, mat = "Marble", collide = true })
	disc(m, b * CF(0, 0, 0), 31, 2, { color = hex("E9D3A2"), mat = "Sand", collide = true })
	local gates = { [0] = true, [10] = true }
	-- outer arcade: two floors of arches
	for floor = 0, 1 do
		for i = 0, 19 do
			local c = b * A(0, -(i + 0.5) / 20 * 2 * pi, 0) * CF(0, 0.5 + floor * 16, -47)
			solid(m, V(5, 16, 4), c * CF(0, 8, 0), STONE, "Marble")
			local a = b * A(0, -i / 20 * 2 * pi, 0) * CF(0, 0.5 + floor * 16, -47)
			solid(m, V(16, 4.6, 3.4), a * CF(0, 13.8, 0), if floor == 0 then CREAM else STONE, "Marble")
		end
	end
	ringFloor(m, b * CF(0, 17, 0), 41, 49, 20, CREAM, "Marble")
	ringFloor(m, b * CF(0, 33.4, 0), 41.4, 50, 20, STONE, "Marble", { [12] = true })
	ringRail(m, b * CF(0, 33.4, 0), 41.6, 20, GOLD)
	-- seats, with tunnels under them at the front and back
	for k = 0, 3 do
		local r0 = 31 + k * 3.2
		ringWall(m, b * CF(0, 0.5, 0), r0 + 1.6, 4 + k * 3.6, 3.3, 20, if k % 2 == 0 then STONE else CREAM, "Marble", gates)
	end
	for _, s in ipairs({ 0, pi }) do
		local g = b * A(0, s, 0)
		for i = 0, 2 do solid(m, V(14, 2, 2.4), g * CF(0, -0.6 - i * 1.2, -51.6 - i * 2), CREAM, "Marble") end
		for _, x in ipairs({ -1, 1 }) do
			solid(m, V(1.6, 13, 15), g * CF(x * 6.4, 7, -37.5), CREAM, "Marble")
			K.brazier(m, g * CF(x * 9, 0.4, -53), hex("FFD45E"))
		end
	end
	stairs(m, b * A(0, rad(90), 0) * CF(0, 1, -30.4), 5, 12, 1.36, 1.0, STONE, "Marble")
	stairs(m, b * A(0, rad(-90), 0) * CF(0, 1, -30.4), 5, 12, 1.36, 1.0, STONE, "Marble")
	-- up to the rim
	stairs(m, b * A(0, rad(144), 0) * CF(14.6, 17, -43.4) * A(0, pi / 2, 0), 5, 12, 1.37, 1.9, CREAM, "Marble")
	for i = 0, 9 do
		local c = b * A(0, -(i * 2 + 1) / 20 * 2 * pi, 0) * CF(0, 33.4, -46.5)
		if i % 2 == 0 then banner(m, c * CF(0, -4, 2) * A(0, pi, 0), 4.4, 10, hex("2A5FA5"), GOLD) end
		disc(m, c * CF(0, 5, 0), 0.3, 10, { color = GOLD })
		deco(m, V(5, 3, 0.2), c * CF(2.5, 8.4, 0), if i % 2 == 0 then SKY else GOLD, "Fabric")
	end
	for i, id in ipairs({ "zeus", "athena", "ares", "apollo" }) do
		statue(m, b * A(0, rad(({ 36, -36, 108, -108 })[i]), 0) * CF(0, 17, -45), id, 1.3, hex("EFE7D3"))
	end
	-- broken chains in the sand: something got out
	for i = 0, 3 do
		for k = 0, 4 do deco(m, V(0.9, 0.7, 2.6), b * A(0, i * pi / 2 + 0.6, 0) * CF(k % 2 * 0.5, 1.4, -27 + k * 2.2) * A(0, 0, k * pi / 2), hex("7D8794"), "SmoothPlastic") end
	end
	K.sign(m, b * CF(0, 36, -50), "⚡ TITAN COLOSSEUM", hex("2A5FA5"), 26, 5)
	arenaMark(m, "colosseum", hex("FFD23F"))
end

-- 🌌 CELESTIAL ----------------------------------------------------------------------------------------
local function observatory()
	local m, b = open("observatory")
	local STONE, NIGHT, STAR = hex("F4EFFF"), hex("2B2466"), hex("FFE79A")
	local R = 32
	disc(m, b * CF(0, -0.2, 0), 35, 2.2, { color = STONE, mat = "Marble", collide = true })
	disc(m, b * CF(0, 0, 0), 30, 2.1, { color = NIGHT, mat = "Marble", collide = true })
	ringWall(m, b * CF(0, 0.9, 0), R, 18, 2, 14, STONE, "Marble", { [0] = true })
	-- star map dome with a slit for the telescope
	dome(m, b * CF(0, 18.9, 0), R, 26, 14, 5, 0, 5, 1.2, function(k, i)
		if i == 0 and k > 0 then return nil end
		return { color = if (i + k) % 3 == 0 then hex("4A3FA0") else NIGHT, mat = if (i + k) % 3 == 0 then "Glass" else "SmoothPlastic", alpha = if (i + k) % 3 == 0 then 0.35 else 0, shadow = k < 2 }
	end)
	for i = 0, 27 do
		local a, h = i * 2.4, rad(12 + (i * 37 % 62))
		deco(m, V(0.9, 0.9, 0.9), b * CF(0, 18.9, 0) * A(0, a, 0) * CF(0, 24.4 * sin(h), -30.4 * cos(h)) * A(0.8, 0.8, 0), STAR, "Neon")
	end
	-- gallery with the great telescope
	local gone = { [0] = true, [1] = true, [2] = true, [3] = true, [11] = true, [12] = true, [13] = true }
	ringFloor(m, b * CF(0, 14, 0), 24.6, 31.4, 14, STONE, "Marble", gone)
	ringRail(m, b * CF(0, 14, 0), 24.8, 14, GOLD, gone)
	for _, s in ipairs({ -1, 1 }) do stairs(m, b * CF(s * 26.8, 1, -13) * A(0, pi, 0), 4.6, 9, 1.445, 1.45, STONE, "Marble", if s > 0 then "right" else "left") end
	local t = b * CF(0, 14, 27)
	disc(m, t * CF(0, 2, 0), 2, 4, { color = GOLD, collide = true })
	local tube = t * CF(0, 6.5, 0) * A(rad(-42), 0, 0)
	disc(m, tube * CF(0, 4, 0), 1.7, 9, { color = hex("E9E1FF"), shadow = true })
	disc(m, tube * CF(0, 11, 0), 2.2, 6, { color = GOLD, shadow = true })
	disc(m, tube * CF(0, 14.1, 0), 2, 0.3, { color = hex("7DF9FF"), mat = "Neon" })
	-- planets drifting under the dome
	for i, c in ipairs({ "FF9F6B", "7DF9FF", "FFC4F0", "9CFF7A" }) do
		deco(m, V(3, 3, 3) * (0.7 + i * 0.16), b * A(0, i * 1.6, 0) * CF(0, 30 + i, -9 - i * 1.6), hex(c), "Neon", { shape = "Ball" })
	end
	for i = 0, 6 do
		if i ~= 0 then K.pillar(m, b * A(0, i / 7 * 2 * pi, 0) * CF(0, 1, -25.4), 12, 0.9, STONE) end
	end
	lamp(m, b * CF(0, 22, 0), hex("C9BFFF"), 60)
	lamp(m, b * CF(0, 9, 18), hex("FFE79A"), 34)
	lamp(m, b * CF(0, 9, -18), hex("FFE79A"), 34)
	for _, s in ipairs({ -1, 1 }) do statue(m, b * CF(s * 11, 0.4, -36), "selene", 1.2, hex("DCD6F5")) end
	K.sign(m, b * CF(0, 21.4, -34.4), "🌙 MOONLIGHT OBSERVATORY", NIGHT, 24, 4)
	arenaMark(m, "observatory", hex("C9BFFF"))
end

local function library()
	local m, b = open("library")
	local STONE, SHELF, STAR = hex("F4EFFF"), hex("6A5AA8"), hex("FFE79A")
	solid(m, V(46, 2, 38), b * CF(0, 0, 0), STONE, "Marble")
	local f = b * CF(0, 1, 0)
	wall(m, f * CF(0, 0, -16), 42, 26, 2, STONE, "Marble", { { -13, 7, 16, sill = 4, glass = hex("9C8CFF") }, { 0, 10, 15 }, { 13, 7, 16, sill = 4, glass = hex("9C8CFF") } })
	wall(m, f * CF(0, 0, 16), 42, 26, 2, STONE, "Marble", { { 0, 16, 16, sill = 6, glass = hex("7DF9FF") } })
	for _, s in ipairs({ -1, 1 }) do
		wall(m, f * CF(s * 21, 0, 0) * A(0, pi / 2, 0), 32, 26, 2, STONE, "Marble")
		for i = 0, 1 do bookcase(m, f * CF(s * 19, 0, -8 + i * 13) * A(0, s * pi / 2, 0), 10, 11, SHELF) end
		solid(m, V(10, 1.2, 30), f * CF(s * 15, 12.4, 0), hex("DCD6F5"), "Marble") -- second floor
		bookcase(m, f * CF(s * 19, 13, 8) * A(0, s * pi / 2, 0), 12, 11, SHELF)
		solid(m, V(0.7, 0.7, if s > 0 then 23 else 14), f * CF(s * 10.4, 16, if s > 0 then -3.5 else 1.4), GOLD, "SmoothPlastic", { shadow = false })
		part(m, { shape = "Wedge", size = V(40, 11, 23), cf = f * CF(s * 11.5, 31.5, 0) * A(0, -s * pi / 2, 0), color = hex("4A3FA0"), mat = "Slate", collide = true, shadow = true })
	end
	solid(m, V(20.4, 1.2, 6), f * CF(0, 12.4, 12), hex("DCD6F5"), "Marble")
	stairs(m, f * CF(-7, 0, 9), 5, 10, 1.3, 1.8, hex("DCD6F5"), "Marble", "right")
	solid(m, V(6, 1.2, 5), f * CF(-7.4, 12.4, -11.4), hex("DCD6F5"), "Marble")
	-- reading table, floating books and a globe of stars
	solid(m, V(9, 0.8, 5), f * CF(6, 3, -1), SHELF, "Wood")
	for _, s in ipairs({ -1, 1 }) do solid(m, V(1, 3, 4), f * CF(6 + s * 3.6, 1.5, -1), SHELF, "Wood") end
	for i = 0, 5 do
		local c = f * A(0, i * 1.05, 0) * CF(0, 17 + (i % 3) * 1.8, -5) * A(rad(20), i, 0)
		for _, s in ipairs({ -1, 1 }) do deco(m, V(1.8, 0.3, 2.4), c * CF(s * 0.9, 0, 0) * A(0, 0, s * rad(18)), if i % 2 == 0 then hex("FFF7E3") else STAR) end
	end
	deco(m, V(5, 5, 5), f * CF(0, 21, 0), hex("8C7BFF"), "Neon", { shape = "Ball", alpha = 0.3 })
	lamp(m, f * CF(0, 20, 0), hex("C9BFFF"), 46)
	lamp(m, f * CF(0, 7, 0), STAR, 36)
	K.sign(m, f * CF(0, 21, -18), "📚 LIBRARY OF STARS", hex("4A3FA0"), 20, 3.8)
end

-- builds everything for one zone
function Structures.build(zone, kit)
	K = kit
	if zone == "beach" then
		tides() galleon() lighthouse()
	elseif zone == "desert" then
		sunPyramid() tomb()
	elseif zone == "frozen" then
		castle()
		igloo(544, -227, rad(60), 22) igloo(548, -368, rad(120), 22) igloo(506, -296, rad(180), 22)
	elseif zone == "underworld" then
		skull() judgement() nyxTower()
		crypt("crypt1", hex("6BFFCF")) crypt("crypt2", hex("FF7A3D"))
	elseif zone == "olympus" then
		colosseum()
	elseif zone == "celestial" then
		observatory() library()
	end
end

return Structures
