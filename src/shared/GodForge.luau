--!nocheck
-- Builds a unique 3D model for every god from the recipe in its GodModels file.
-- No uploaded meshes are needed, so every god works the moment you open the place.
local PartKit = require(script.Parent.PartKit)
local Registry = require(script.Parent.GodRegistry)
local HALOS = false -- the team decided against rings of light behind the gods (docs/DECISIONS.md); the recipes still have them
local Rarities = require(script.Parent.Config.Rarities)

local GodForge = {}
local V, CF, A = Vector3.new, CFrame.new, CFrame.Angles
local rad, pi = math.rad, math.pi
local GOLD, BLACK, WHITE, WOOD, STEEL = Color3.fromHex("FFC93C"), Color3.fromHex("14121A"), Color3.new(1, 1, 1), Color3.fromHex("7A4E2B"), Color3.fromHex("C9D2DA")

local function shade(c: Color3, k: number): Color3
	return if k < 0 then c:Lerp(Color3.new(0, 0, 0), -k) else c:Lerp(Color3.new(1, 1, 1), k)
end

-- A builder collects parts into groups (body, head, armR, armL, wingL, wingR, halo) that can be animated.
local Builder = {}
Builder.__index = Builder

local function newBuilder(recipe, detail)
	local c = {}
	for _, k in ipairs({ "skin", "main", "trim", "glow", "hair" }) do
		c[k] = if recipe[k] then Color3.fromHex(recipe[k]) else nil
	end
	c.hair = c.hair or c.trim
	return setmetatable({ groups = {}, c = c, r = recipe, detail = detail, group = "body", at = CF() }, Builder)
end

function Builder:put(shape, size, cf, color, mat, extra)
	extra = extra or {}
	if extra.fine and self.detail < 2 then return nil end
	local list = self.groups[self.group]
	if not list then
		list = {}
		self.groups[self.group] = list
	end
	table.insert(list, { shape = shape, size = size, cf = self.at * cf, color = color, mat = mat, alpha = extra.alpha, reflect = extra.reflect, shadow = extra.shadow })
	return nil
end
function Builder:ell(size, cf, color, mat, extra) self:put("Ellipsoid", size, cf, color, mat, extra) end
function Builder:box(size, cf, color, mat, extra) self:put("Block", size, cf, color, mat, extra) end
function Builder:wedge(size, cf, color, mat, extra) self:put("Wedge", size, cf, color, mat, extra) end
function Builder:cyl(cf, radius, height, color, mat, extra)
	self:put("Cylinder", V(height, radius * 2, radius * 2), cf * A(0, 0, pi / 2), color, mat, extra)
end
-- ring of n blocks in the local XY plane
function Builder:ring(cf, radius, n, thick, color, mat, extra)
	if self.detail < 2 then n = math.max(6, n // 2) end
	local len = 2 * radius * math.sin(pi / n) + thick * 0.35
	for i = 1, n do
		local a = i / n * 2 * pi
		self:box(V(len, thick, thick), cf * A(0, 0, a) * CF(0, radius, 0), color, mat, extra)
	end
end
function Builder:spike(cf, len, width, color, mat, extra) self:ell(V(width, len, width), cf * CF(0, len * 0.42, 0), color, mat, extra) end

-- BODIES --------------------------------------------------------------------------------------
local Bodies = {}
local METAL = "SmoothPlastic" -- shiny through reflectance; the real Metal material turns gold a muddy olive
local function torso(b, color)
	b:ell(V(2.25, 1.75, 1.5), CF(0, 0.42, 0), color, nil, { shadow = true }) -- chest
	b:ell(V(1.75, 1.7, 1.3), CF(0, -0.35, 0), shade(color, -0.05)) -- waist
	b:cyl(CF(0, 1.12, 0), 0.42, 0.6, shade(b.c.skin, -0.08)) -- neck
end
-- cloth that falls in soft folds: a smooth bell with ridges around it and a trimmed hem
local function drape(b, color, trim, top, bottom, y0, y1)
	local h, mid = y0 - y1, (y0 + y1) / 2
	b:ell(V(top * 2.1, h * 1.15, top * 1.9), CF(0, y0 - h * 0.3, 0), color, nil, { shadow = true })
	b:ell(V(bottom * 1.86, h * 0.9, bottom * 1.8), CF(0, y1 + h * 0.3, 0), shade(color, -0.12), nil, { shadow = true })
	local n = 12
	for i = 1, n do
		local a = i / n * 2 * pi
		local lean = math.atan2(bottom - top, h)
		b:ell(V(bottom * 0.52, h * 1.26, 0.46), CF(math.sin(a) * (top + bottom) * 0.49, mid + 0.12, math.cos(a) * (top + bottom) * 0.47) * A(0, a, 0) * A(-lean, 0, 0), if i % 2 == 0 then shade(color, 0.07) else shade(color, -0.1), nil, { fine = i % 2 == 1 })
	end
	b:cyl(CF(0, y1 + 0.1, 0), bottom * 1.06, 0.2, trim, nil, { reflect = 0.06 })
end
local function belt(b, y, radius, color)
	b:cyl(CF(0, y, 0), radius, 0.3, color, METAL, { reflect = 0.12 })
	b:ell(V(0.5, 0.5, 0.25), CF(0, y, -radius * 0.98), b.c.glow, "Neon")
end
local function collar(b, color)
	b:cyl(CF(0, 1.02, 0), 0.86, 0.16, color, METAL, { reflect = 0.12 })
	b:cyl(CF(0, 0.9, 0), 1.02, 0.14, shade(color, -0.12), METAL, { reflect = 0.1, fine = true })
end
local function skirt(b, color, trim)
	drape(b, color, trim, 0.82, 1.42, -0.55, -2.75)
end
function Bodies.robe(b)
	torso(b, b.c.main)
	skirt(b, b.c.main, b.c.trim)
	belt(b, -0.6, 0.92, b.c.trim)
	collar(b, b.c.trim)
	-- sash over one shoulder, falling down the front
	b:ell(V(0.5, 2.3, 0.3), CF(0.28, 0.3, -0.68) * A(rad(-6), 0, rad(-34)), b.c.trim)
	b:ell(V(0.5, 2.2, 0.26), CF(-0.42, -1.62, -1.12) * A(rad(15), 0, rad(4)), b.c.trim, nil, { fine = true })
end
function Bodies.dress(b)
	torso(b, b.c.main)
	drape(b, b.c.main, b.c.trim, 0.78, 1.78, -0.4, -2.8)
	belt(b, -0.42, 0.88, b.c.trim)
	collar(b, b.c.trim)
	-- a lighter over-skirt that opens at the front
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(1.1, 2.0, 0.5), CF(s * 1.02, -1.3, -0.62) * A(rad(22), s * rad(-40), s * rad(18)), shade(b.c.main, 0.22))
		b:ell(V(0.75, 0.55, 0.75), CF(s * 1.05, 0.85, 0), shade(b.c.main, 0.12), nil, { fine = true }) -- puffed shoulders
	end
end
function Bodies.armor(b)
	torso(b, b.c.main)
	-- breastplate with chest plates, ribs and a glowing core
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(1.12, 0.95, 0.7), CF(s * 0.48, 0.6, -0.5) * A(0, s * rad(-14), 0), b.c.trim, METAL, { reflect = 0.14 })
	end
	b:ell(V(1.55, 1.1, 0.7), CF(0, -0.1, -0.42), shade(b.c.trim, -0.12), METAL, { reflect = 0.12 })
	b:ell(V(0.48, 0.48, 0.3), CF(0, 0.42, -0.88), b.c.glow, "Neon")
	collar(b, b.c.trim)
	belt(b, -0.75, 1.0, b.c.trim)
	for i = -2, 2 do
		b:box(V(0.5, 1.15, 0.16), CF(i * 0.46, -1.4, -0.78 + math.abs(i) * 0.12) * A(rad(8), 0, 0), if i % 2 == 0 then b.c.main else b.c.trim, nil, { fine = i % 2 ~= 0 })
	end
	b:cyl(CF(0, -1.4, 0), 0.92, 1.1, shade(b.c.main, -0.2))
	for _, x in ipairs({ -0.5, 0.5 }) do
		b:ell(V(0.82, 1.5, 0.86), CF(x, -1.95, 0), b.c.skin, nil, { shadow = true })
		b:ell(V(0.8, 1.15, 0.72), CF(x, -2.4, -0.1), b.c.trim, METAL, { reflect = 0.14 }) -- greaves
		b:ell(V(0.78, 0.5, 1.25), CF(x, -2.85, -0.2), shade(b.c.trim, -0.25))
	end
	for _, s in ipairs({ -1, 1 }) do -- layered shoulder plates
		for i = 0, 2 do
			b:ell(V(1.1 - i * 0.1, 0.6, 1.2 - i * 0.12), CF(s * (1.12 + i * 0.16), 0.98 - i * 0.26, 0) * A(0, 0, s * rad(-14 - i * 10)), if i == 1 then b.c.main else b.c.trim, METAL, { reflect = 0.14, fine = i == 2 })
		end
	end
end
function Bodies.beast(b)
	b:ell(V(2.8, 2.7, 2.1), CF(0, 0, 0), b.c.skin, nil, { shadow = true })
	b:cyl(CF(0, 1.12, 0), 0.55, 0.6, shade(b.c.skin, -0.08))
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(1.25, 0.95, 0.6), CF(s * 0.56, 0.52, -0.78) * A(0, s * rad(-18), 0), shade(b.c.skin, 0.1)) -- chest
		b:ell(V(0.95, 0.85, 1.0), CF(s * 1.2, 0.72, 0), b.c.skin) -- shoulders
	end
	for i = 0, 2 do b:ell(V(1.2 - i * 0.12, 0.42, 0.4), CF(0, -0.02 - i * 0.36, -0.95 + i * 0.04), shade(b.c.skin, 0.06), nil, { fine = i == 1 }) end
	b:cyl(CF(0, -1.05, 0), 1.2, 0.75, b.c.main)
	belt(b, -0.78, 1.27, b.c.trim)
	b:ell(V(0.8, 1.5, 0.3), CF(0, -1.65, -1.05) * A(rad(8), 0, 0), b.c.trim, nil, { fine = true }) -- loincloth
	for _, x in ipairs({ -0.7, 0.7 }) do
		b:ell(V(1.1, 1.55, 1.1), CF(x, -1.7, 0), b.c.main, nil, { shadow = true })
		b:ell(V(0.85, 1.1, 0.85), CF(x * 1.05, -2.35, 0.05), shade(b.c.main, -0.15))
		b:ell(V(0.85, 0.55, 1.25), CF(x * 1.05, -2.8, -0.2), shade(b.c.main, -0.35))
	end
end
function Bodies.serpent(b)
	torso(b, b.c.main)
	b:ell(V(1.4, 1.3, 0.6), CF(0, 0.45, -0.56), b.c.trim)
	for i = 0, 2 do b:ell(V(1.25 - i * 0.12, 0.36, 0.45), CF(0, -0.22 - i * 0.34, -0.52), shade(b.c.trim, -0.08 * i), nil, { fine = i == 1 }) end -- belly scales
	collar(b, b.c.glow)
	-- a coiling tail
	local n = 9
	for i = 1, n do
		local t = i / n
		local ang = t * 5.2
		local r = 0.3 + t * 1.5
		local w = 1.75 * (1 - t * 0.72)
		b:ell(V(w, w * 0.9, w), CF(math.sin(ang) * r, -0.7 - math.sin(t * pi * 0.75) * 2.0, math.cos(ang) * r), if i % 2 == 0 then b.c.trim else b.c.main, nil, { shadow = i < 4 })
	end
	b:wedge(V(0.2, 1.1, 1.3), CF(math.sin(5.6) * 2, -1.7, math.cos(5.6) * 2) * A(0, 5.6, 0), b.c.glow, "Neon")
end
function Bodies.mummy(b)
	torso(b, b.c.main)
	b:ell(V(2.0, 4.4, 1.5), CF(0, -1.1, 0), b.c.main, nil, { shadow = true })
	for i = 0, 4 do
		b:cyl(CF(0, 0.2 - i * 0.68, 0) * A(rad(7 * (if i % 2 == 0 then 1 else -1)), 0, rad(6)), 1.04 - i * 0.05, 0.16, shade(b.c.main, -0.18), nil, { fine = i % 2 == 1 })
	end
	b:cyl(CF(0, 0.85, 0), 1.0, 0.4, b.c.trim)
	b:cyl(CF(0, 0.62, 0), 1.12, 0.2, b.c.glow)
	b:box(V(1.4, 0.5, 1.3), CF(0, -2.8, -0.1), b.c.trim)
end
function Bodies.cloak(b)
	torso(b, b.c.main)
	skirt(b, shade(b.c.main, -0.1), b.c.trim)
	b:ell(V(3.4, 2.0, 2.4), CF(0, 0.45, 0.1), b.c.main, nil, { shadow = true })
	b:ell(V(2.9, 0.75, 2.2), CF(0, 1.02, 0.05), b.c.trim)
	b:ell(V(0.5, 0.5, 0.35), CF(0, 0.75, -1.12), b.c.glow, "Neon")
end
function Bodies.kimono(b)
	torso(b, b.c.main)
	skirt(b, b.c.main, b.c.trim)
	b:cyl(CF(0, -0.45, 0), 1.02, 0.75, b.c.trim)
	b:cyl(CF(0, -0.45, 0), 1.06, 0.16, b.c.glow)
	b:ell(V(1.7, 1.0, 0.5), CF(0, -0.35, 1.05), b.c.trim, nil, { fine = true })
	for _, s in ipairs({ -1, 1 }) do
		b:box(V(0.32, 1.7, 0.16), CF(s * 0.35, 0.5, -0.78) * A(0, 0, rad(s * 24)), b.c.trim)
		b:ell(V(0.62, 1.9, 1.35), CF(s * 1.62, -0.55, -0.35) * A(0, 0, rad(s * 14)), shade(b.c.main, -0.08)) -- hanging sleeves
		b:ell(V(0.66, 0.3, 1.2), CF(s * 1.82, -1.3, -0.35) * A(0, 0, rad(s * 14)), b.c.trim, nil, { fine = true })
	end
end
function Bodies.spirit(b)
	b:ell(V(2.2, 2.2, 1.6), CF(0, 0.1, 0), b.c.main, nil, { alpha = 0.1, shadow = true })
	for i = 1, 5 do
		local t = i / 5
		b:ell(V(1.9 * (1 - t * 0.75), 1.3, 1.6 * (1 - t * 0.75)), CF(math.sin(t * 4) * 0.45, -0.5 - t * 2.6, t * 0.5), b.c.main:Lerp(b.c.glow, t), if i > 3 then "Neon" else nil, { alpha = 0.1 + t * 0.4 })
	end
	b:ell(V(0.6, 0.6, 0.4), CF(0, 0.3, -0.75), b.c.glow, "Neon")
end
function Bodies.void(b)
	b:ell(V(2.7, 2.6, 2), CF(0, 0, 0), b.c.main, "Slate", { shadow = true })
	b:ell(V(1.1, 1.1, 0.8), CF(0, 0.1, -0.8), b.c.glow, "Neon")
	for i = 1, 6 do
		local t = i / 6
		b:ell(V(2.4 * (1 - t * 0.8), 1.4, 1.9 * (1 - t * 0.8)), CF(math.sin(t * 5) * 0.5, -0.8 - t * 2.9, 0), if i % 2 == 0 then b.c.trim else b.c.main, if i % 2 == 0 then "Neon" else "Slate", { alpha = if i % 2 == 0 then 0.25 else 0 })
	end
	for i = 0, 4 do
		local a = i / 5 * 2 * pi
		b:spike(CF(math.sin(a) * 1.1, 0.7, math.cos(a) * 0.8) * A(math.cos(a) * 0.9, 0, -math.sin(a) * 0.9), 1.7, 0.45, b.c.trim, "Neon")
	end
end

-- BOSS BODIES ---------------------------------------------------------------------------------
-- a tapering limb made of overlapping segments; `bend(t)` returns the turn at each joint
local function limb(b, cf, n, len, w0, w1, paint, bend, extra)
	for i = 1, n do
		local t = (i - 1) / math.max(n - 1, 1)
		local w = w0 + (w1 - w0) * t
		local color, mat = paint(i, t)
		b:ell(V(w, len * 1.35, w), cf * CF(0, len / 2, 0), color, mat, extra)
		cf = cf * CF(0, len, 0) * bend(t, i)
	end
	return cf
end
-- four-legged monster, seen from the front three-quarters: Ammit, Fenrir, Cerberus
function Bodies.beast4(b)
	local main, skin, trim = b.c.main, b.c.skin, b.c.trim
	b:ell(V(3.0, 3.0, 3.4), CF(0, -0.35, 0.2), main, nil, { shadow = true }) -- chest
	b:ell(V(2.6, 2.6, 3.6), CF(0, -0.45, 2.3), shade(main, -0.08), nil, { shadow = true }) -- belly
	b:ell(V(2.9, 2.9, 2.8), CF(0, -0.4, 4.2), main, nil, { shadow = true }) -- hips
	b:ell(V(1.9, 1.9, 1.2), CF(0, -0.35, -1.25), shade(skin, 0.12))
	for i = 0, 8 do -- mane
		local a = i / 9 * 2 * pi
		b:ell(V(1.15, 2.0, 1.1), CF(math.sin(a) * 1.35, 0.7 + math.cos(a) * 1.35, -0.55) * A(rad(-24), 0, 0) * A(0, 0, -a), if i % 2 == 0 then trim else shade(trim, -0.18), if b.r.back == "flame" and i % 2 == 0 then "Neon" else nil)
	end
	for _, s in ipairs({ -1, 1 }) do
		for _, leg in ipairs({ { 1.25, -0.2, 1.0 }, { 1.3, 4.3, 1.12 } }) do
			local x, z, k = s * leg[1], leg[2], leg[3]
			b:ell(V(1.3 * k, 2.1 * k, 1.5 * k), CF(x, -1.2, z), main, nil, { shadow = true })
			b:ell(V(0.92, 1.7, 0.95), CF(x * 1.06, -2.2, z - 0.1), skin)
			b:ell(V(1.35, 0.75, 1.7), CF(x * 1.08, -2.85, z - 0.4), skin, nil, { shadow = true })
			for c = -1, 1 do b:spike(CF(x * 1.08 + c * 0.4, -2.95, z - 1.05) * A(rad(-100), 0, 0), 0.6, 0.24, WHITE) end
			b:cyl(CF(x * 1.06, -2.05, z - 0.1), 0.56, 0.3, if b.r.back then STEEL else GOLD, METAL, { reflect = 0.12 })
		end
	end
	limb(b, CF(0, 0.2, 5.3) * A(rad(62), 0, 0), 6, 0.9, 0.95, 0.45, function(i) return if i > 4 then trim else main, if i > 4 and b.r.back then "Neon" else nil end, function() return A(rad(-17), 0, rad(9)) end)
	-- spikes along the back
	if b.r.back then
		for i = 0, 5 do
			b:spike(CF((i % 2 - 0.5) * 0.7, 0.7, 0.6 + i * 0.85) * A(rad(24), 0, rad((i % 2 - 0.5) * -30)), 2.3 - i * 0.18, 0.7, if i % 2 == 0 then b.c.glow else trim, if b.r.back == "ice" then "Ice" else "Neon")
		end
	end
	-- broken chain around the neck
	if b.r.back then
		b:ring(CF(0, 0.55, -0.5) * A(rad(66), 0, 0), 1.75, 14, 0.34, STEEL, METAL, { reflect = 0.12 })
		for i = 0, 3 do b:box(V(0.3, 0.6, 0.45), CF(0.9, -0.9 - i * 0.5, -1.5) * A(0, i % 2 * pi / 2, 0.1), STEEL, METAL, { reflect = 0.12 }) end
	end
end
function Bodies.kraken(b)
	local skin, main, trim, glow = b.c.skin, b.c.main, b.c.trim, b.c.glow
	b:ell(V(4.6, 5.4, 4.4), CF(0, 1.9, 0.7) * A(rad(14), 0, 0), skin, nil, { shadow = true }) -- mantle
	b:ell(V(3.2, 3.4, 3.2), CF(0, 4.1, 1.4) * A(rad(22), 0, 0), shade(skin, 0.08))
	b:ell(V(4.9, 2.6, 4.6), CF(0, -0.5, 0), main, nil, { shadow = true })
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(1.7, 1.9, 0.9), CF(s * 1.15, 0.75, -1.75) * A(0, s * rad(-24), s * rad(12)), shade(skin, 0.15))
		b:ell(V(1.35, 1.5, 0.9), CF(s * 1.18, 0.72, -1.95) * A(0, s * rad(-24), s * rad(12)), glow, "Neon")
		b:ell(V(0.4, 1.25, 0.95), CF(s * 1.12, 0.72, -2.05) * A(0, s * rad(-24), s * rad(12)), BLACK)
		b:ell(V(2.0, 0.7, 1.0), CF(s * 1.2, 1.75, -1.75) * A(0, s * rad(-20), s * rad(20)), main) -- angry brows
		b:ell(V(0.4, 3.0, 2.6), CF(s * 2.3, 3.6, 1.6) * A(rad(20), 0, s * rad(-28)), trim) -- fins
	end
	b:ell(V(1.3, 1.1, 1.2), CF(0, -0.75, -2.1), BLACK) -- beak
	for i = 0, 5 do b:spike(CF(math.sin(i) * 0.5, -0.75 + math.cos(i) * 0.4, -2.55) * A(rad(-90), 0, 0), 0.5, 0.22, WHITE, nil, { fine = true }) end
	for i = 0, 6 do b:ell(V(0.7, 0.7, 0.4), CF(math.sin(i * 1.7) * 1.7, 2.2 + i * 0.42, -1.1 + i * 0.22), glow, "Neon", { alpha = 0.1 }) end
	-- tentacles: the front pair is raised, the rest curl over the floor
	for i = 0, 7 do
		local a = (i + 0.5) / 8 * 2 * pi
		local front = i == 0 or i == 7
		b.group = if front then (if i == 0 then "armL" else "armR") elseif i % 2 == 0 then "wingL" else "wingR"
		local start = A(0, a, 0) * CF(0, -1.4, -1.9)
		local at = CF(start.Position) * A(0, a, 0) * A(rad(if front then -48 else -98), 0, 0)
		limb(b, at, 8, 0.95, 1.25, 0.34, function(k) return if k % 2 == 0 then skin else main, nil end, function(t)
			return A(rad(if front then -4 + t * 34 else 20 - t * 8), 0, rad(math.sin(i * 2.1) * 9))
		end, { shadow = i % 2 == 0 })
		limb(b, at * CF(0, 0, -0.42), 6, 0.95, 0.55, 0.2, function() return trim, nil end, function(t)
			return A(rad(if front then -4 + t * 34 else 20 - t * 8), 0, rad(math.sin(i * 2.1) * 9))
		end)
	end
	b.group = "body"
end
function Bodies.typhon(b)
	torso(b, b.c.skin)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(1.25, 0.95, 0.6), CF(s * 0.56, 0.55, -0.62) * A(0, s * rad(-18), 0), shade(b.c.skin, 0.1))
		b:ell(V(1.15, 0.8, 1.2), CF(s * 1.18, 0.86, 0), b.c.trim, METAL, { reflect = 0.14 })
	end
	belt(b, -0.62, 1.05, b.c.trim)
	-- two great serpents instead of legs
	for i = 0, 3 do
		local s = if i % 2 == 0 then -1 else 1
		local back = i > 1
		local at = CF(s * 0.5, -0.8, if back then 0.4 else 0) * A(pi, 0, 0) * A(rad(if back then -20 else 10), 0, s * rad(if back then 40 else 18))
		local tip = limb(b, at, 7, 0.72, 1.25, 0.6, function(k) return if k % 2 == 0 then b.c.main else shade(b.c.main, 0.14), nil end, function(t) return A(rad(if back then 10 else 17), 0, s * rad(14 - t * 34)) end, { shadow = true })
		b:ell(V(0.95, 1.2, 0.8), tip * CF(0, 0.3, 0), b.c.main)
		for _, e in ipairs({ -1, 1 }) do b:ell(V(0.24, 0.24, 0.24), tip * CF(e * 0.3, 0.45, 0.3), b.c.glow, "Neon") end
	end
	-- snake heads rising from the shoulders
	for i = 0, 5 do
		local s = if i % 2 == 0 then -1 else 1
		local k = i // 2
		b.group = if s > 0 then "wingR" else "wingL"
		local tip = limb(b, CF(s * (0.7 + k * 0.35), 0.9, 0.7) * A(rad(12), 0, -s * rad(24 + k * 26)), 5, 0.62, 0.62, 0.42, function(n) return if n % 2 == 0 then b.c.main else shade(b.c.main, 0.16), nil end, function(t) return A(rad(-16), 0, s * rad(t * 26)) end)
		b:ell(V(0.78, 1.15, 0.7), tip * CF(0, 0.3, 0), b.c.main)
		for _, e in ipairs({ -1, 1 }) do b:ell(V(0.2, 0.2, 0.2), tip * CF(e * 0.26, 0.42, -0.24), b.c.glow, "Neon") end
	end
	b.group = "body"
end
function Bodies.wyrm(b)
	local main, skin, trim, glow = b.c.main, b.c.skin, b.c.trim, b.c.glow
	-- a long body that hangs in a loop behind the head, with the stolen moon in its coils
	local n = 22
	for i = 0, n do
		local t = i / n
		local a = t * 2.35 * pi
		local rr = 1.0 + t * 2.5
		local w = 1.95 * (1 - t * 0.8)
		local at = CF(math.sin(a) * rr, 0.9 - t * 3.6 + math.cos(a) * 0.6, 0.5 + (1 - math.cos(a)) * rr * 0.55) * A(0, a, 0)
		b:ell(V(w, w, w * 1.25), at, if i % 2 == 0 then main else skin, nil, { shadow = i % 3 == 0 })
		b:wedge(V(0.16, w * 0.55, w * 0.7), at * CF(0, w * 0.62, 0), if i % 3 == 0 then glow else trim, if i % 3 == 0 then "Neon" else nil, { fine = i % 2 == 1 })
	end
	b:ell(V(1.5, 1.5, 0.6), CF(0, 0.6, -0.7), trim)
	b:ell(V(2.7, 2.7, 2.7), CF(0, -1.7, -0.6), Color3.fromHex("F7F3FF"), "Neon")
	b:ell(V(0.7, 0.7, 0.4), CF(-0.6, -1.3, -1.72), Color3.fromHex("D2CDEE"))
	b:ell(V(0.5, 0.5, 0.4), CF(0.5, -2.1, -1.75), Color3.fromHex("D2CDEE"))
	for _, s in ipairs({ -1, 1 }) do
		limb(b, CF(s * 0.7, 0.2, -0.3) * A(rad(-150), 0, s * rad(34)), 4, 0.62, 0.62, 0.4, function() return skin, nil end, function() return A(rad(20), 0, s * rad(-8)) end)
		for c = -1, 1 do b:spike(CF(s * 1.35, -1.25 + c * 0.3, -1.35) * A(rad(-70), 0, s * rad(40)), 0.7, 0.24, WHITE) end
	end
end

-- HEADS ---------------------------------------------------------------------------------------
local Heads = {}
-- Eyes with a lid line, white, coloured iris, pupil and two sparkles. `color` + Neon = glowing animal eyes.
local function eyes(b, y, z, gap, color, mat, brow)
	for _, s in ipairs({ -1, 1 }) do
		local face = CF(s * gap, y, z) * A(0, s * rad(-20), 0)
		if mat then
			b:ell(V(0.6, 0.58, 0.2), face * A(0, 0, s * rad(14)), BLACK)
			b:ell(V(0.46, 0.44, 0.24), face * CF(0, -0.01, -0.03) * A(0, 0, s * rad(14)), color, mat)
			b:ell(V(0.13, 0.4, 0.28), face * CF(0, 0, -0.05), BLACK)
		else
			b:ell(V(0.62, 0.72, 0.16), face * CF(0, 0.03, 0.02), Color3.fromHex("2A1B22")) -- lashes
			b:ell(V(0.54, 0.62, 0.18), face * CF(0, -0.02, -0.01), WHITE)
			b:ell(V(0.4, 0.5, 0.2), face * CF(-s * 0.03, -0.02, -0.03), shade(b.c.glow, -0.35))
			b:ell(V(0.22, 0.32, 0.22), face * CF(-s * 0.03, -0.02, -0.045), BLACK)
			b:ell(V(0.17, 0.19, 0.12), face * CF(-0.11, 0.13, -0.12), WHITE, "Neon")
			b:ell(V(0.09, 0.1, 0.1), face * CF(0.08, -0.13, -0.125), WHITE, "Neon", { fine = true })
			b:ell(V(0.58, 0.13, 0.2), face * CF(s * 0.02, 0.53, 0.02) * A(0, 0, s * rad(brow or 8)), shade(b.c.hair or b.c.skin, -0.25))
		end
	end
end
local function skull(b, color)
	b:ell(V(2.4, 2.3, 2.3), CF(0, 2.05, 0), color, nil, { shadow = true })
end
local function snoutHead(b, len, w, h, tipColor)
	b:ell(V(w, h, len), CF(0, 1.8, -0.9 - len * 0.28), b.c.skin)
	b:ell(V(w * 0.42, h * 0.4, 0.3), CF(0, 1.95, -0.92 - len * 0.72), tipColor or BLACK)
end
local function pointEars(b, h, w, spread, inner)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(w, h, 0.4), CF(s * spread, 3.0 + h * 0.18, 0.1) * A(0, 0, rad(-s * 12)), b.c.skin)
		b:ell(V(w * 0.5, h * 0.7, 0.3), CF(s * spread, 2.98 + h * 0.16, -0.08) * A(0, 0, rad(-s * 12)), inner or b.c.trim, nil, { fine = true })
	end
end
function Heads.human(b)
	b:ell(V(2.3, 2.2, 2.2), CF(0, 2.12, 0), b.c.skin, nil, { shadow = true })
	b:ell(V(1.55, 1.05, 1.4), CF(0, 1.42, -0.28), b.c.skin) -- jaw
	-- stern gods frown, gentle ones don't
	eyes(b, 2.12, -1.0, 0.45, nil, nil, if b.r.body == "armor" or b.r.body == "cloak" then 13 else -9)
	b:ell(V(0.22, 0.3, 0.3), CF(0, 1.78, -1.1), shade(b.c.skin, -0.06)) -- nose
	local stern = b.r.body == "armor" or b.r.body == "cloak"
	b:ell(V(0.3, 0.12, 0.12), CF(0, 1.41, -0.99), shade(b.c.skin, -0.5))
	for _, s in ipairs({ -1, 1 }) do -- corners of the mouth: a smile, or a straight face for warriors
		b:ell(V(0.26, 0.11, 0.12), CF(s * 0.2, if stern then 1.41 else 1.46, -0.96) * A(0, 0, s * rad(if stern then -8 else 30)), shade(b.c.skin, -0.5), nil, { fine = true })
	end
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.42, 0.24, 0.12), CF(s * 0.8, 1.72, -0.86) * A(0, s * rad(-30), 0), b.c.skin:Lerp(Color3.fromHex("FF6F7D"), 0.4), nil, { fine = true })
		b:ell(V(0.26, 0.52, 0.4), CF(s * 1.16, 2.0, 0.02), shade(b.c.skin, -0.05)) -- ears
	end
end
-- a giant's face: glowing eyes under heavy brows
function Heads.titan(b)
	b:ell(V(2.3, 2.2, 2.2), CF(0, 2.12, 0), b.c.skin, nil, { shadow = true })
	b:ell(V(1.7, 1.1, 1.5), CF(0, 1.4, -0.28), b.c.skin)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.66, 0.4, 0.24), CF(s * 0.47, 2.12, -1.0) * A(0, s * rad(-20), s * rad(20)), BLACK)
		b:ell(V(0.5, 0.26, 0.28), CF(s * 0.47, 2.11, -1.03) * A(0, s * rad(-20), s * rad(20)), b.c.glow, "Neon")
		b:ell(V(0.95, 0.32, 0.55), CF(s * 0.46, 2.44, -0.96) * A(0, s * rad(-16), s * rad(20)), shade(b.c.skin, -0.25))
	end
	b:ell(V(0.34, 0.55, 0.42), CF(0, 1.85, -1.1), shade(b.c.skin, -0.08))
end
function Heads.jackal(b)
	skull(b, b.c.skin)
	snoutHead(b, 1.9, 0.95, 0.8)
	pointEars(b, 2.0, 0.65, 0.7, b.c.trim)
	eyes(b, 2.2, -1.02, 0.52, b.c.glow, "Neon")
end
function Heads.seth(b)
	skull(b, b.c.skin)
	b:ell(V(0.8, 0.8, 2.3), CF(0, 1.75, -1.5) * A(rad(-16), 0, 0), b.c.skin)
	for _, s in ipairs({ -1, 1 }) do
		b:box(V(0.42, 1.7, 0.3), CF(s * 0.6, 3.7, 0.1) * A(0, 0, rad(-s * 8)), b.c.skin)
		b:box(V(0.7, 0.35, 0.34), CF(s * 0.66, 4.45, 0.1) * A(0, 0, rad(-s * 8)), b.c.trim)
	end
	eyes(b, 2.2, -1.02, 0.52, b.c.glow, "Neon")
end
function Heads.cat(b)
	skull(b, b.c.skin)
	b:ell(V(0.95, 0.6, 0.5), CF(0, 1.62, -1.02), shade(b.c.skin, 0.25))
	b:ell(V(0.24, 0.18, 0.18), CF(0, 1.8, -1.24), Color3.fromHex("FF8FB0"))
	pointEars(b, 1.25, 0.85, 0.75, Color3.fromHex("FF9EC7"))
	eyes(b, 2.15, -1.05, 0.52, b.c.glow, "Neon")
end
function Heads.falcon(b)
	skull(b, b.c.skin)
	b:ell(V(1.7, 1.5, 0.6), CF(0, 1.9, -0.86), WHITE)
	b:ell(V(0.6, 0.6, 1.1), CF(0, 1.85, -1.35) * A(rad(24), 0, 0), GOLD)
	b:spike(CF(0, 1.65, -1.68) * A(pi, 0, 0), 0.5, 0.35, shade(GOLD, -0.25))
	eyes(b, 2.25, -1.08, 0.52)
	for _, s in ipairs({ -1, 1 }) do
		b:box(V(0.14, 0.7, 0.14), CF(s * 0.6, 1.75, -1.06) * A(0, 0, rad(s * 10)), b.c.trim, nil, { fine = true })
	end
end
function Heads.ibis(b)
	skull(b, b.c.skin)
	for i = 0, 4 do
		b:ell(V(0.42 - i * 0.05, 0.42 - i * 0.05, 0.75), CF(0, 1.9 - i * i * 0.075, -1.3 - i * 0.48) * A(rad(-i * 13), 0, 0), BLACK)
	end
	eyes(b, 2.25, -1.03, 0.5)
end
function Heads.croc(b)
	skull(b, b.c.skin)
	b:box(V(1.25, 0.5, 2.3), CF(0, 1.9, -1.75), b.c.skin)
	b:box(V(1.15, 0.35, 2.1), CF(0, 1.45, -1.65) * A(rad(-7), 0, 0), shade(b.c.skin, 0.25))
	for i = 0, 3 do
		for _, s in ipairs({ -1, 1 }) do
			b:ell(V(0.16, 0.36, 0.16), CF(s * 0.52, 1.62, -1.35 - i * 0.42), WHITE, nil, { fine = true })
		end
	end
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.7, 0.7, 0.7), CF(s * 0.55, 2.85, -0.7), b.c.skin)
		b:ell(V(0.3, 0.5, 0.2), CF(s * 0.55, 2.9, -1.03), b.c.glow, "Neon")
	end
end
function Heads.skull(b)
	skull(b, b.c.skin)
	b:box(V(1.3, 0.75, 1.1), CF(0, 1.05, -0.55), b.c.skin)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.72, 0.78, 0.3), CF(s * 0.5, 2.1, -1.02), BLACK)
		b:ell(V(0.32, 0.36, 0.2), CF(s * 0.5, 2.1, -1.17), b.c.glow, "Neon")
	end
	b:wedge(V(0.3, 0.32, 0.2), CF(0, 1.62, -1.1), BLACK)
	for i = -1, 1 do
		b:box(V(0.08, 0.45, 0.12), CF(i * 0.34, 1.05, -1.1), BLACK, nil, { fine = true })
	end
end
function Heads.scarab(b)
	b:ell(V(2.5, 2.1, 2.6), CF(0, 2.05, 0), b.c.skin, nil, { reflect = 0.15, shadow = true })
	b:box(V(0.1, 0.1, 2.3), CF(0, 3.05, 0.1), BLACK, nil, { fine = true })
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.35, 0.4, 1.3), CF(s * 0.6, 1.8, -1.5) * A(0, rad(s * 22), 0), b.c.trim)
		b:ell(V(0.5, 0.55, 0.4), CF(s * 0.85, 2.3, -0.95), b.c.glow, "Neon")
	end
end
function Heads.dragon(b)
	b:ell(V(2.3, 2.1, 2.4), CF(0, 2.05, 0.1), b.c.skin, nil, { shadow = true })
	b:ell(V(1.5, 0.95, 2.4), CF(0, 1.85, -1.35), b.c.skin)
	b:ell(V(1.3, 0.55, 2.0), CF(0, 1.35, -1.2) * A(rad(-8), 0, 0), b.c.trim)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.24, 0.24, 0.3), CF(s * 0.35, 2.15, -2.4), BLACK, nil, { fine = true })
		b:ell(V(0.45, 0.42, 0.3), CF(s * 0.72, 2.45, -0.95) * A(0, 0, rad(s * 20)), b.c.glow, "Neon")
		b:ell(V(0.16, 0.6, 0.16), CF(s * 0.5, 1.45, -2.1), WHITE)
		b:wedge(V(0.18, 1.0, 1.3), CF(s * 1.15, 2.2, 0.6) * A(0, rad(s * 25), 0), b.c.trim)
	end
	for i = 0, 2 do
		b:wedge(V(0.25, 0.7, 0.8), CF(0, 3.1 - i * 0.55, 0.5 + i * 0.5) * A(rad(i * 28), 0, 0), b.c.glow, "Neon", { fine = i == 2 })
	end
end
function Heads.none() end
local function wolfHead(b, at, k)
	b.at = at
	b:ell(V(2.1 * k, 2.0 * k, 2.1 * k), CF(0, 0, 0), b.c.main, nil, { shadow = true })
	b:ell(V(1.05 * k, 0.8 * k, 1.9 * k), CF(0, -0.15 * k, -1.3 * k), b.c.skin)
	b:ell(V(0.85 * k, 0.42 * k, 1.6 * k), CF(0, -0.68 * k, -1.1 * k) * A(rad(14), 0, 0), shade(b.c.skin, -0.15)) -- jaw
	b:ell(V(0.7 * k, 0.24 * k, 1.3 * k), CF(0, -0.48 * k, -1.15 * k) * A(rad(8), 0, 0), Color3.fromHex("B3203A"))
	b:ell(V(0.5 * k, 0.4 * k, 0.4 * k), CF(0, 0.12 * k, -2.15 * k), BLACK)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.62 * k, 0.34 * k, 0.3 * k), CF(s * 0.6 * k, 0.32 * k, -0.86 * k) * A(0, s * rad(-20), s * rad(24)), b.c.glow, "Neon")
		b:ell(V(0.95 * k, 0.36 * k, 0.6 * k), CF(s * 0.58 * k, 0.62 * k, -0.78 * k) * A(0, 0, s * rad(24)), shade(b.c.main, -0.2))
		b:ell(V(0.72 * k, 1.65 * k, 0.45 * k), CF(s * 0.72 * k, 1.2 * k, 0.15 * k) * A(rad(10), 0, s * rad(-14)), b.c.main)
		b:ell(V(0.36 * k, 1.1 * k, 0.4 * k), CF(s * 0.72 * k, 1.15 * k, 0.0) * A(rad(10), 0, s * rad(-14)), b.c.trim)
		b:ell(V(0.9 * k, 1.3 * k, 1.2 * k), CF(s * 0.95 * k, -0.3 * k, 0.1 * k), b.c.trim, nil, { fine = true })
		for i = 0, 2 do
			b:spike(CF(s * (0.36 - i * 0.03) * k, -0.3 * k, (-1.95 + i * 0.42) * k) * A(pi, 0, 0), (0.62 - i * 0.12) * k, 0.2 * k, WHITE)
			if i < 2 then b:spike(CF(s * 0.32 * k, -0.62 * k, (-1.75 + i * 0.45) * k), 0.44 * k, 0.17 * k, WHITE, nil, { fine = true }) end
		end
	end
	b.at = CF()
end
function Heads.wolf(b) wolfHead(b, CF(0, 2.0, -1.0), 1.15) end
function Heads.cerberus(b)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(1.3, 2.0, 1.3), CF(s * 1.1, 1.3, -0.3) * A(rad(-24), 0, s * rad(-38)), b.c.main)
		wolfHead(b, CF(s * 2.15, 2.0, -0.7) * A(0, s * rad(-26), s * rad(-10)), 0.92)
	end
	wolfHead(b, CF(0, 2.75, -1.1), 1.08)
	b:ell(V(1.4, 2.0, 1.4), CF(0, 1.6, -0.5) * A(rad(-20), 0, 0), b.c.main)
end
function Heads.ammit(b)
	b:ell(V(2.3, 2.0, 2.3), CF(0, 1.95, -0.7), b.c.skin, nil, { shadow = true })
	b:box(V(1.45, 0.62, 2.9), CF(0, 1.85, -2.6), b.c.skin, nil, { shadow = true })
	b:ell(V(1.5, 0.8, 1.0), CF(0, 1.95, -3.95), b.c.skin)
	b:box(V(1.3, 0.42, 2.8), CF(0, 1.0, -2.35) * A(rad(-14), 0, 0), shade(b.c.skin, 0.22))
	b:box(V(1.0, 0.14, 2.4), CF(0, 1.28, -2.35) * A(rad(-14), 0, 0), Color3.fromHex("B3203A"))
	for _, s in ipairs({ -1, 1 }) do
		for i = 0, 4 do
			b:spike(CF(s * 0.62, 1.6, -1.6 - i * 0.52) * A(pi, 0, 0), 0.62, 0.24, WHITE)
			b:spike(CF(s * 0.55, 1.1 - i * 0.12, -1.7 - i * 0.48), 0.45, 0.2, WHITE, nil, { fine = true })
		end
		b:ell(V(0.85, 0.85, 0.85), CF(s * 0.68, 2.85, -1.25), b.c.skin)
		b:ell(V(0.5, 0.62, 0.3), CF(s * 0.72, 2.9, -1.6), b.c.glow, "Neon")
		b:ell(V(0.14, 0.56, 0.34), CF(s * 0.72, 2.9, -1.64), BLACK)
		b:ell(V(0.24, 0.2, 0.24), CF(s * 0.34, 2.34, -4.2), BLACK)
		b:box(V(0.42, 2.1, 1.1), CF(s * 1.3, 1.8, 0.1) * A(0, 0, s * rad(9)), Color3.fromHex("2F7FBF")) -- striped headcloth
		b:box(V(0.46, 0.4, 1.14), CF(s * 1.32, 1.5, 0.1) * A(0, 0, s * rad(9)), GOLD)
		b:box(V(0.46, 0.4, 1.14), CF(s * 1.28, 2.3, 0.1) * A(0, 0, s * rad(9)), GOLD)
	end
	b:ell(V(2.5, 1.2, 2.0), CF(0, 2.75, 0.0), Color3.fromHex("2F7FBF"))
	b:cyl(CF(0, 2.72, -0.35), 1.18, 0.3, GOLD, METAL, { reflect = 0.12 })
	b:put("Cylinder", V(0.25, 1.7, 1.7), CF(0, 3.9, 0) * A(0, pi / 2, 0), b.c.glow, "Neon")
end
function Heads.pumpkin(b)
	for i = -1, 1 do
		b:ell(V(1.5, 2.4, 2.4), CF(i * 0.6, 2.1, 0), if i == 0 then b.c.skin else shade(b.c.skin, -0.08), nil, { shadow = i == 0 })
	end
	b:cyl(CF(0, 3.4, 0) * A(0, 0, rad(12)), 0.2, 0.7, Color3.fromHex("4F7A2B"))
	for _, s in ipairs({ -1, 1 }) do
		b:wedge(V(0.3, 0.6, 0.65), CF(s * 0.5, 2.35, -1.16) * A(0, pi / 2, 0), b.c.glow, "Neon")
	end
	b:box(V(1.3, 0.3, 0.3), CF(0, 1.55, -1.1), b.c.glow, "Neon")
	b:box(V(0.25, 0.2, 0.34), CF(0.2, 1.64, -1.12), b.c.skin, nil, { fine = true })
end
function Heads.mask(b)
	b:ell(V(2.4, 2.6, 2.3), CF(0, 2.05, 0), b.c.skin, "Slate", { shadow = true })
	b:ell(V(1.95, 2.5, 0.7), CF(0, 2.05, -0.92), Color3.fromHex("F6F1FF"))
	b:ell(V(0.34, 1.0, 0.24), CF(-0.42, 2.2, -1.2), b.c.glow, "Neon")
	b:ell(V(0.34, 1.0, 0.24), CF(0.42, 2.2, -1.2), b.c.glow, "Neon")
	b:ell(V(0.42, 0.7, 0.2), CF(0, 3.0, -1.02), b.c.trim, "Neon")
end

-- HAIR AND BEARDS -----------------------------------------------------------------------------
local Hair = {}
local function cap(b) b:ell(V(2.55, 1.7, 2.5), CF(0, 2.6, 0.18), b.c.hair) end
function Hair.short(b)
	cap(b)
	b:ell(V(1.6, 0.6, 0.6), CF(0.25, 2.98, -0.88) * A(0, 0, rad(-14)), b.c.hair)
end
function Hair.long(b)
	cap(b)
	b:ell(V(2.6, 3.5, 1.2), CF(0, 1.35, 0.85), b.c.hair)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.6, 2.4, 0.8), CF(s * 1.15, 1.6, -0.25), b.c.hair)
	end
	b:ell(V(1.7, 0.6, 0.6), CF(-0.2, 2.95, -0.88) * A(0, 0, rad(12)), b.c.hair, nil, { fine = true })
end
function Hair.curly(b)
	cap(b)
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		b:ell(V(0.95, 0.95, 0.95), CF(math.sin(a) * 1.05, 2.75 + math.cos(a) * 0.12, 0.1 + math.cos(a) * 0.95), shade(b.c.hair, if i % 2 == 0 then 0.06 else 0), nil, { fine = i % 2 == 1 })
	end
	b:ell(V(1.3, 0.9, 1.3), CF(0, 3.3, 0), b.c.hair)
end
function Hair.bun(b)
	cap(b)
	b:ell(V(1.25, 1.25, 1.25), CF(0, 3.65, 0.45), b.c.hair)
	b:cyl(CF(0, 3.15, 0.4), 0.55, 0.22, b.c.trim)
	b:ell(V(1.7, 0.6, 0.6), CF(0, 2.98, -0.86), b.c.hair)
end
function Hair.flame(b)
	for i = -2, 2 do
		b:spike(CF(i * 0.48, 2.55, 0.1 + math.abs(i) * 0.12) * A(rad(10), 0, rad(-i * 15)), 2.5 - math.abs(i) * 0.45, 0.85, if i % 2 == 0 then b.c.hair else b.c.glow, "Neon")
	end
	b:spike(CF(0, 2.3, 0.85) * A(rad(40), 0, 0), 2, 1, b.c.hair, "Neon")
end
function Hair.spiky(b)
	cap(b)
	for i = -2, 2 do
		b:spike(CF(i * 0.5, 2.85, 0) * A(rad(if i % 2 == 0 then -14 else 18), 0, rad(-i * 20)), 1.5, 0.6, b.c.hair)
	end
	b:spike(CF(0, 2.5, 0.9) * A(rad(65), 0, 0), 1.6, 0.8, b.c.hair, nil, { fine = true })
end
function Hair.braids(b)
	cap(b)
	b:ell(V(1.8, 0.55, 0.6), CF(0, 2.98, -0.86), b.c.hair)
	for _, s in ipairs({ -1, 1 }) do
		for i = 0, 3 do
			b:ell(V(0.58, 0.62, 0.58), CF(s * (1.18 + i * 0.05), 1.85 - i * 0.5, -0.35 - i * 0.12), shade(b.c.hair, if i % 2 == 0 then 0 else -0.12), nil, { fine = i == 2 })
		end
		b:ell(V(0.42, 0.3, 0.42), CF(s * 1.35, -0.08, -0.85), b.c.trim)
	end
end
function Hair.wave(b)
	cap(b)
	for i = 0, 3 do
		b:ell(V(2.4 - i * 0.25, 1.0, 0.95), CF((if i % 2 == 0 then 0.18 else -0.18), 2.2 - i * 0.75, 0.95 + i * 0.12), shade(b.c.hair, -0.04 * i))
	end
	b:ell(V(1.1, 0.75, 0.8), CF(0.55, 3.05, -0.75) * A(0, 0, rad(-20)), b.c.hair)
	b:ell(V(1.1, 0.7, 0.8), CF(-0.5, 3.0, -0.75) * A(0, 0, rad(20)), b.c.hair, nil, { fine = true })
end
local Beards = {}
function Beards.short(b)
	b:ell(V(1.75, 1.0, 0.8), CF(0, 1.3, -0.72), b.c.hair)
	b:ell(V(0.95, 0.24, 0.3), CF(0, 1.72, -1.1), b.c.hair, nil, { fine = true })
end
function Beards.long(b)
	b:ell(V(1.95, 1.3, 0.95), CF(0, 1.22, -0.72), b.c.hair)
	b:ell(V(1.4, 1.7, 0.8), CF(0, 0.45, -0.95), b.c.hair)
	b:ell(V(0.75, 1.2, 0.55), CF(0, -0.35, -1.05), b.c.hair)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.75, 0.28, 0.3), CF(s * 0.32, 1.74, -1.14) * A(0, 0, rad(s * -16)), b.c.hair)
	end
end
function Beards.braided(b)
	b:ell(V(1.7, 1.0, 0.8), CF(0, 1.3, -0.72), b.c.hair)
	for i = 0, 2 do
		b:ell(V(0.6 - i * 0.08, 0.55, 0.55 - i * 0.06), CF(0, 0.75 - i * 0.45, -0.98), shade(b.c.hair, if i % 2 == 0 then 0 else -0.12))
	end
	b:ell(V(0.42, 0.28, 0.42), CF(0, -0.45, -0.98), b.c.trim)
end
function Beards.ice(b)
	for i = -2, 2 do
		b:spike(CF(i * 0.36, 1.55, -0.85) * A(pi, 0, rad(i * 7)), 1.9 - math.abs(i) * 0.4, 0.48, b.c.glow, if i % 2 == 0 then "Neon" else "Ice")
	end
end

-- HEADWEAR ------------------------------------------------------------------------------------
local Crowns = {}
local function band(b, color, y, r) b:cyl(CF(0, y or 2.75, 0.05), r or 1.24, 0.3, color, nil, { reflect = 0.1 }) end
function Crowns.laurel(b)
	for i = 0, 9 do
		local a = rad(-150 + i * 33.3)
		b:ell(V(0.32, 0.75, 0.2), CF(math.sin(a) * 1.28, 2.78, math.cos(a) * 1.25 + 0.05) * A(0, a, 0) * A(rad(-25), 0, rad(if i < 5 then 45 else -45)), b.c.trim, nil, { reflect = 0.1, fine = i % 3 == 1 })
	end
end
function Crowns.spikes(b)
	band(b, b.c.trim, 2.9, 1.18)
	for i = 0, 6 do
		local a = i / 7 * 2 * pi
		b:spike(CF(math.sin(a) * 1.08, 2.95, -math.cos(a) * 1.08) * A(math.cos(a) * -0.18, 0, -math.sin(a) * 0.18), if i % 2 == 0 then 1.35 else 0.95, 0.42, b.c.trim, nil, { reflect = 0.1 })
	end
	b:ell(V(0.4, 0.45, 0.25), CF(0, 2.95, -1.2), b.c.glow, "Neon")
end
local function hornPair(b, segs, len, w, spread, curl, color)
	for _, s in ipairs({ -1, 1 }) do
		local cf = CF(s * spread, 2.75, 0) * A(0, 0, rad(-s * 50))
		for i = 1, segs do
			b:ell(V(w * (1 - i / segs * 0.75), len, w * (1 - i / segs * 0.75)), cf * CF(0, len * 0.4, 0), color, nil, { shadow = i == 1 })
			cf = cf * CF(0, len * 0.72, 0) * A(rad(curl * 0.3), 0, rad(s * curl))
		end
	end
end
function Crowns.horns(b) hornPair(b, 3, 0.7, 0.55, 0.75, 22, shade(b.c.main, 0.45)) end
function Crowns.bighorns(b) hornPair(b, 5, 1.05, 0.85, 0.95, 26, b.c.trim) end
function Crowns.antlers(b)
	for _, s in ipairs({ -1, 1 }) do
		b:cyl(CF(s * 1.0, 3.55, 0.1) * A(0, 0, rad(-s * 28)), 0.13, 1.9, b.c.trim)
		b:cyl(CF(s * 1.65, 4.0, 0.1) * A(0, 0, rad(-s * 72)), 0.1, 1.0, b.c.trim)
		b:cyl(CF(s * 1.35, 4.6, 0.1) * A(0, 0, rad(s * 14)), 0.1, 0.95, b.c.trim)
		b:cyl(CF(s * 0.75, 3.75, -0.25) * A(rad(-35), 0, rad(s * 10)), 0.09, 0.8, b.c.trim, nil, { fine = true })
	end
end
function Crowns.sundisk(b)
	hornPair(b, 3, 0.85, 0.35, 0.55, 26, b.c.trim)
	b:put("Cylinder", V(0.25, 1.7, 1.7), CF(0, 4.05, 0) * A(0, pi / 2, 0), b.c.glow, "Neon")
end
function Crowns.bigsun(b)
	b:put("Cylinder", V(0.3, 2.5, 2.5), CF(0, 4.2, 0.2) * A(0, pi / 2, 0), b.c.glow, "Neon")
	b:put("Cylinder", V(0.22, 2.95, 2.95), CF(0, 4.2, 0.28) * A(0, pi / 2, 0), b.c.trim)
	for i = 0, 7 do
		b:spike(CF(0, 4.2, 0.28) * A(0, 0, i / 8 * 2 * pi) * CF(0, 1.35, 0), 1.0, 0.36, b.c.trim, nil, { fine = i % 2 == 1 })
	end
end
function Crowns.crescent(b)
	band(b, b.c.trim, 2.85, 1.2)
	for i = -3, 3 do
		local a = rad(180 + i * 34)
		local w = 0.62 - math.abs(i) * 0.13
		b:ell(V(0.75, w, 0.28), CF(0, 4.15, -0.2) * A(0, 0, a) * CF(0, 0.85, 0), b.c.glow, "Neon")
	end
end
function Crowns.winged(b)
	b:ell(V(2.65, 1.7, 2.6), CF(0, 2.75, 0.05), b.c.trim, nil, { reflect = 0.12 })
	b:cyl(CF(0, 2.5, 0.02), 1.34, 0.22, shade(b.c.trim, -0.25))
	for _, s in ipairs({ -1, 1 }) do
		for i = 0, 2 do
			b:ell(V(0.28, 1.7 - i * 0.35, 0.6), CF(s * (1.4 + i * 0.12), 3.35 - i * 0.28, 0.15 + i * 0.35) * A(rad(24 + i * 16), 0, rad(-s * 16)), WHITE)
		end
	end
end
function Crowns.viking(b)
	b:ell(V(2.65, 1.7, 2.6), CF(0, 2.75, 0.05), STEEL, nil, { reflect = 0.12 })
	b:cyl(CF(0, 2.5, 0.02), 1.34, 0.24, b.c.trim)
	b:box(V(0.3, 1.0, 0.25), CF(0, 2.35, -1.25), b.c.trim)
	hornPair(b, 3, 0.8, 0.5, 1.15, 30, Color3.fromHex("F2E8D0"))
end
function Crowns.corinthian(b)
	b:ell(V(2.7, 2.2, 2.7), CF(0, 2.55, 0.12), b.c.trim, nil, { reflect = 0.12 })
	for _, s in ipairs({ -1, 1 }) do
		b:box(V(0.5, 1.5, 0.6), CF(s * 0.98, 1.65, -0.72), b.c.trim)
	end
	for i = 0, 5 do
		local a = rad(-50 + i * 36)
		b:ell(V(0.4, 1.35, 0.95), CF(0, 2.7, 0.15) * A(a, 0, 0) * CF(0, 1.4, 0), if i % 2 == 0 then b.c.main else shade(b.c.main, -0.15))
	end
end
function Crowns.atef(b)
	b:ell(V(1.5, 3.0, 1.5), CF(0, 4.0, 0.1), WHITE)
	b:ell(V(0.6, 0.6, 0.6), CF(0, 5.5, 0.1), b.c.trim)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.6, 2.6, 0.35), CF(s * 0.95, 3.95, 0.1) * A(0, 0, rad(-s * 9)), if s == 1 then b.c.trim else b.c.trim)
	end
	band(b, b.c.trim, 2.85, 1.2)
	b:spike(CF(0, 2.9, -1.2), 0.9, 0.25, b.c.glow, "Neon")
end
function Crowns.nemes(b)
	b:ell(V(2.8, 1.9, 2.7), CF(0, 2.65, 0.25), b.c.trim)
	for _, s in ipairs({ -1, 1 }) do
		b:box(V(0.75, 2.2, 0.5), CF(s * 1.2, 1.35, 0.15) * A(0, 0, rad(s * 9)), b.c.trim)
		for i = 0, 2 do
			b:box(V(0.8, 0.2, 0.54), CF(s * (1.12 + i * 0.09), 1.95 - i * 0.55, 0.15) * A(0, 0, rad(s * 9)), Color3.fromHex("2A6FBF"), nil, { fine = true })
		end
	end
	b:spike(CF(0, 2.9, -1.15), 0.95, 0.28, b.c.glow, "Neon")
end
function Crowns.feathers(b)
	band(b, b.c.trim, 2.8, 1.24)
	for i = -4, 4 do
		local col = if i % 3 == 0 then b.c.glow elseif i % 2 == 0 then b.c.trim else b.c.main
		b:ell(V(0.5, 2.5 - math.abs(i) * 0.16, 0.22), CF(0, 2.7, 0.35) * A(rad(10), 0, rad(-i * 17)) * CF(0, 1.65, 0), col, if i % 3 == 0 then "Neon" else nil, { fine = i % 2 ~= 0 })
	end
end
function Crowns.shell(b)
	band(b, b.c.trim, 2.8, 1.22)
	for i = -2, 2 do
		b:ell(V(0.6, 1.5, 0.35), CF(0, 2.75, -0.65) * A(0, 0, rad(-i * 26)) * CF(0, 0.85, 0), if i % 2 == 0 then Color3.fromHex("FFD9E6") else b.c.trim)
	end
	b:ell(V(0.45, 0.45, 0.45), CF(0, 2.95, -1.05), WHITE, "Neon")
end
function Crowns.ice(b)
	for i = 0, 8 do
		local a = i / 9 * 2 * pi
		b:spike(CF(math.sin(a) * 1.05, 2.85, -math.cos(a) * 1.05) * A(-math.cos(a) * 0.2, 0, -math.sin(a) * 0.2), if i % 2 == 0 then 1.7 else 1.05, 0.42, if i % 2 == 0 then b.c.glow else WHITE, "Ice", { fine = i % 2 == 1 })
	end
end
function Crowns.flowers(b)
	local cols = { b.c.trim, Color3.fromHex("FFE27A"), b.c.glow, WHITE }
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		local cf = CF(math.sin(a) * 1.2, 2.9, -math.cos(a) * 1.2)
		b:ell(V(0.72, 0.5, 0.72), cf, cols[i % 4 + 1])
		b:ell(V(0.28, 0.6, 0.28), cf, Color3.fromHex("FFC93C"), nil, { fine = true })
	end
end
function Crowns.eboshi(b)
	b:ell(V(2.0, 0.9, 2.0), CF(0, 3.0, 0.1), BLACK)
	b:box(V(1.3, 1.9, 0.8), CF(0, 3.9, 0.2) * A(rad(10), 0, 0), BLACK)
	b:cyl(CF(0, 2.78, 0.05), 1.2, 0.2, b.c.trim)
end
function Crowns.stars(b)
	for i = -2, 2 do
		local cf = CF(i * 0.75, 3.75 - math.abs(i) * 0.3, -0.35 + math.abs(i) * 0.2)
		local k = 1.1 - math.abs(i) * 0.2
		b:box(V(0.55 * k, 0.55 * k, 0.2), cf * A(0, 0, pi / 4), b.c.glow, "Neon")
		b:box(V(0.55 * k, 0.55 * k, 0.2), cf, b.c.glow, "Neon", { fine = true })
	end
	band(b, b.c.trim, 2.85, 1.2)
end
function Crowns.wheat(b)
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		b:ell(V(0.28, 1.15, 0.28), CF(math.sin(a) * 1.15, 3.1, -math.cos(a) * 1.15) * A(0, 0, -math.sin(a) * 0.5), b.c.trim)
	end
end
function Crowns.ivy(b)
	for i = 0, 8 do
		local a = i / 9 * 2 * pi
		b:ell(V(0.6, 0.45, 0.6), CF(math.sin(a) * 1.22, 2.85 + (i % 2) * 0.18, -math.cos(a) * 1.22), if i % 3 == 0 then Color3.fromHex("8E44AD") else b.c.trim)
	end
end
function Crowns.hood(b)
	b:ell(V(3.0, 2.9, 2.8), CF(0, 2.25, 0.5), b.c.main)
	b:ell(V(2.9, 1.1, 1.6), CF(0, 3.25, -0.25), shade(b.c.main, -0.1))
	b:spike(CF(0, 3.1, 1.2) * A(rad(55), 0, 0), 1.7, 1.2, b.c.main)
end
function Crowns.goggles(b)
	b:cyl(CF(0, 2.75, 0.02), 1.26, 0.35, WOOD)
	for _, s in ipairs({ -1, 1 }) do
		b:put("Cylinder", V(0.4, 0.95, 0.95), CF(s * 0.52, 2.95, -1.1) * A(0, pi / 2, 0), GOLD)
		b:put("Cylinder", V(0.44, 0.65, 0.65), CF(s * 0.52, 2.95, -1.12) * A(0, pi / 2, 0), b.c.glow, "Neon")
	end
end
function Crowns.earrings(b)
	for _, s in ipairs({ -1, 1 }) do
		b:put("Cylinder", V(0.14, 0.6, 0.6), CF(s * 1.32, 2.95, 0.05), GOLD, nil)
	end
	b:cyl(CF(0, 0.95, 0), 0.92, 0.35, b.c.trim)
	b:ell(V(0.5, 0.5, 0.3), CF(0, 2.95, -1.05), b.c.glow, "Neon")
end
function Crowns.santa(b)
	b:cyl(CF(0, 2.85, 0.05), 1.34, 0.55, WHITE)
	b:ell(V(2.3, 1.7, 2.2), CF(0, 3.45, 0.15), Color3.fromHex("D62839"))
	b:ell(V(1.4, 1.4, 1.3), CF(0.65, 4.1, 0.3), Color3.fromHex("D62839"))
	b:ell(V(0.85, 0.85, 0.85), CF(1.35, 3.85, 0.3), WHITE)
end
function Crowns.bunny(b)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.8, 3.0, 0.5), CF(s * 0.65, 4.2, 0.1) * A(0, 0, rad(-s * 10)), WHITE)
		b:ell(V(0.42, 2.2, 0.3), CF(s * 0.65, 4.2, -0.1) * A(0, 0, rad(-s * 10)), Color3.fromHex("FFB3D1"))
	end
end
function Crowns.shades(b)
	b:box(V(2.4, 0.2, 0.2), CF(0, 2.35, -1.12), BLACK)
	for _, s in ipairs({ -1, 1 }) do
		b:box(V(0.98, 0.65, 0.25), CF(s * 0.56, 2.12, -1.18), BLACK, nil, { reflect = 0.3 })
	end
	for i = 0, 8 do
		b:spike(CF(0, 2.6, 0.2) * A(0, 0, rad(-100 + i * 25)) * CF(0, 1.35, 0), 1.2, 0.5, b.c.trim, "Neon", { fine = i % 2 == 1 })
	end
end

-- HAND ITEMS (origin is the hand, +Y is up) -----------------------------------------------------
local Items = {}
local function pole(b, len, r, color, y) b:cyl(CF(0, y or 0.6, 0), r or 0.13, len, color or WOOD) end
function Items.trident(b)
	pole(b, 5, 0.14, b.c.trim)
	b:box(V(1.5, 0.22, 0.22), CF(0, 3.05, 0), b.c.trim)
	for i = -1, 1 do b:spike(CF(i * 0.65, 3.0, 0), if i == 0 then 1.7 else 1.3, 0.32, b.c.glow, "Neon") end
end
function Items.bident(b)
	pole(b, 5, 0.14, BLACK)
	b:box(V(1.3, 0.24, 0.24), CF(0, 3.05, 0), b.c.trim)
	for _, s in ipairs({ -1, 1 }) do b:spike(CF(s * 0.55, 3.0, 0) * A(0, 0, rad(s * 5)), 1.8, 0.34, b.c.glow, "Neon") end
end
function Items.spear(b)
	pole(b, 5.4, 0.12)
	b:cyl(CF(0, 3.2, 0), 0.2, 0.35, b.c.trim)
	b:spike(CF(0, 3.2, 0), 1.5, 0.5, STEEL, nil, { reflect = 0.2 })
end
function Items.runespear(b)
	pole(b, 5.8, 0.15, STEEL)
	b:box(V(1.0, 0.22, 0.22), CF(0, 3.35, 0), b.c.trim)
	b:spike(CF(0, 3.35, 0), 2.0, 0.65, b.c.glow, "Neon")
	for i = 0, 2 do b:box(V(0.4, 0.14, 0.34), CF(0, 2.6 - i * 0.6, 0), b.c.glow, "Neon", { fine = true }) end
end
function Items.bolt(b)
	local n = -1
	for i = 0, 3 do
		n = -n
		b:box(V(0.42, 1.35, 0.3), CF(n * 0.22, -0.9 + i * 0.95, 0) * A(0, 0, rad(-n * 28)), b.c.glow, "Neon")
	end
	b:spike(CF(-0.25, 2.55, 0) * A(0, 0, rad(12)), 1.1, 0.42, b.c.glow, "Neon")
	b:spike(CF(0.1, -1.3, 0) * A(0, 0, pi + rad(12)), 1.1, 0.42, b.c.glow, "Neon")
end
function Items.hammer(b)
	pole(b, 2.6, 0.16, WOOD, 0.7)
	b:box(V(2.1, 1.15, 1.15), CF(0, 2.1, 0), STEEL, nil, { reflect = 0.15, shadow = true })
	b:box(V(0.3, 1.25, 1.25), CF(0.75, 2.1, 0), b.c.trim)
	b:box(V(0.3, 1.25, 1.25), CF(-0.75, 2.1, 0), b.c.trim)
	b:box(V(0.7, 0.35, 1.22), CF(0, 2.1, 0), b.c.glow, "Neon")
end
function Items.staff(b)
	pole(b, 5, 0.14)
	b:ell(V(0.95, 0.95, 0.95), CF(0, 3.5, 0), b.c.glow, "Neon")
	for i = 0, 2 do b:spike(CF(0, 2.9, 0) * A(0, i * 2.09, 0) * CF(0.4, 0, 0) * A(0, 0, rad(-14)), 1.1, 0.24, b.c.trim) end
end
function Items.windorb(b)
	b:ell(V(1.2, 1.2, 1.2), CF(0, 0.95, 0), b.c.glow, "Neon", { alpha = 0.15 })
	b:ring(CF(0, 0.95, 0) * A(rad(70), 0, 0), 0.95, 10, 0.12, WHITE, "Neon", { alpha = 0.2 })
end
function Items.sunorb(b)
	b:ell(V(1.1, 1.1, 1.1), CF(0, 1, 0), b.c.glow, "Neon")
	for i = 0, 7 do b:spike(CF(0, 1, 0) * A(0, 0, i / 8 * 2 * pi) * CF(0, 0.55, 0), 0.6, 0.26, b.c.trim, "Neon", { fine = i % 2 == 1 }) end
end
function Items.moonorb(b)
	b:ell(V(1.35, 1.35, 1.35), CF(0, 1, 0), Color3.fromHex("EDEBFF"), "Neon")
	b:ell(V(0.4, 0.4, 0.2), CF(0.25, 1.15, -0.58), Color3.fromHex("B8B4E8"))
	b:ell(V(0.28, 0.28, 0.2), CF(-0.28, 0.85, -0.58), Color3.fromHex("B8B4E8"))
end
function Items.starorb(b)
	b:ell(V(1.4, 1.4, 1.4), CF(0, 1, 0), b.c.main, nil, { alpha = 0.2 })
	b:box(V(0.6, 0.6, 0.6), CF(0, 1, 0) * A(0.8, 0.8, 0), b.c.glow, "Neon")
	b:ring(CF(0, 1, 0) * A(rad(75), 0, 0), 1.05, 10, 0.12, b.c.trim, "Neon")
end
function Items.ankh(b)
	b:box(V(0.26, 1.7, 0.24), CF(0, 0.6, 0), b.c.trim, nil, { reflect = 0.1 })
	b:box(V(1.25, 0.26, 0.24), CF(0, 1.25, 0), b.c.trim, nil, { reflect = 0.1 })
	b:ring(CF(0, 1.95, 0), 0.48, 8, 0.24, b.c.glow, "Neon")
end
local function scythe(b, k)
	pole(b, 5 * k, 0.14 * k, WOOD, 0.5 * k)
	for i = 0, 4 do
		b:ell(V(0.95 * k, (0.72 - i * 0.1) * k, 0.2), CF((0.35 + i * 0.62) * k, (3.0 - i * i * 0.13) * k, 0) * A(0, 0, -rad(8 + i * 13)), if i == 0 then b.c.trim else b.c.glow, if i == 0 then nil else "Neon")
	end
end
function Items.scythe(b) scythe(b, 1) end
function Items.bigscythe(b) scythe(b, 1.35) end
local function blade(b, len, w, color, guard, mat)
	b:cyl(CF(0, 0, 0), 0.13, 0.8, WOOD)
	b:box(V(1.0, 0.2, 0.34), CF(0, 0.45, 0), guard)
	b:box(V(w, len, 0.14), CF(0, 0.5 + len / 2, 0), color, mat, { reflect = if mat then 0 else 0.2 })
	b:spike(CF(0, 0.4 + len, 0), 0.7, w, color, mat)
end
function Items.sword(b) blade(b, 2.6, 0.42, STEEL, b.c.trim) b:box(V(0.12, 2.3, 0.2), CF(0, 1.75, 0), b.c.glow, "Neon", { fine = true }) end
function Items.katana(b) blade(b, 3.4, 0.26, b.c.glow, b.c.trim, "Neon") end
function Items.dagger(b) blade(b, 1.2, 0.34, b.c.glow, b.c.trim, "Neon") end
function Items.bow(b)
	for i = -3, 3 do
		b:cyl(CF(-0.55 + math.abs(i) ^ 1.6 * 0.12, 0.3 + i * 0.68, 0) * A(0, 0, rad(-i * 13)), 0.13, 0.8, b.c.trim)
	end
	b:box(V(0.05, 4.2, 0.05), CF(0.13, 0.3, 0), b.c.glow, "Neon")
	b:box(V(1.9, 0.1, 0.1), CF(-0.4, 0.3, 0), b.c.glow, "Neon")
end
function Items.lyre(b)
	b:ell(V(1.5, 0.9, 0.45), CF(0, 0.35, 0), b.c.trim)
	for _, s in ipairs({ -1, 1 }) do b:cyl(CF(s * 0.72, 1.3, 0) * A(0, 0, rad(-s * 9)), 0.13, 1.8, b.c.trim) end
	b:cyl(CF(0, 2.15, 0) * A(0, 0, pi / 2), 0.12, 2.0, b.c.trim)
	for i = -1, 1 do b:box(V(0.05, 1.7, 0.05), CF(i * 0.3, 1.3, 0), b.c.glow, "Neon") end
end
function Items.crook(b)
	pole(b, 4.2, 0.13, b.c.trim, 0.6)
	for i = 0, 4 do
		local a = rad(i * 45)
		b:ell(V(0.32, 0.62, 0.32), CF(-0.5 + math.cos(a) * 0.5, 2.7 + math.sin(a) * 0.5, 0) * A(0, 0, a), if i % 2 == 0 then Color3.fromHex("2A6FBF") else b.c.trim)
	end
end
function Items.flail(b)
	pole(b, 2.2, 0.12, b.c.trim, 0.6)
	for i = -1, 1 do b:cyl(CF(i * 0.28 - 0.3, 1.1, 0) * A(0, 0, rad(-20 + i * 12)), 0.1, 1.2, if i == 0 then Color3.fromHex("2A6FBF") else b.c.glow) end
end
function Items.scepter(b)
	pole(b, 3.6, 0.13, b.c.trim)
	b:ell(V(0.7, 0.7, 0.7), CF(0, 2.6, 0), b.c.glow, "Neon")
	b:cyl(CF(0, 2.2, 0), 0.32, 0.2, b.c.trim)
	b:spike(CF(0, 2.85, 0), 0.8, 0.26, b.c.trim)
end
function Items.caduceus(b)
	pole(b, 3.4, 0.11, b.c.trim)
	for i = 0, 5 do b:ell(V(0.34, 0.34, 0.34), CF(math.sin(i * 1.4) * 0.34, -0.4 + i * 0.5, math.cos(i * 1.4) * 0.2), b.c.glow, "Neon", { fine = i % 2 == 1 }) end
	for _, s in ipairs({ -1, 1 }) do b:ell(V(1.1, 0.4, 0.2), CF(s * 0.6, 2.3, 0) * A(0, 0, rad(s * 24)), WHITE) end
end
function Items.torch(b)
	b:cyl(CF(0, 0.3, 0), 0.2, 1.8, WOOD)
	b:cyl(CF(0, 1.2, 0), 0.34, 0.3, b.c.trim)
	b:spike(CF(0, 1.2, 0), 1.6, 0.75, b.c.glow, "Neon")
	b:spike(CF(0.12, 1.2, 0), 1.0, 0.45, WHITE, "Neon")
end
function Items.book(b)
	b:box(V(1.4, 1.7, 0.4), CF(0, 0.6, 0) * A(rad(-20), 0, 0), b.c.main)
	b:box(V(1.25, 1.55, 0.46), CF(0.08, 0.6, 0) * A(rad(-20), 0, 0), Color3.fromHex("FFF6DD"))
	b:ell(V(0.6, 0.6, 0.6), CF(0, 0.62, -0.02) * A(rad(-20), 0, 0), b.c.glow, "Neon")
end
Items.feather = function(b)
	b:ell(V(0.7, 2.7, 0.18), CF(0, 1.3, 0) * A(0, 0, rad(-10)), WHITE)
	b:box(V(0.08, 3, 0.2), CF(0, 1, 0) * A(0, 0, rad(-10)), b.c.trim)
end
function Items.fan(b)
	for i = -2, 2 do
		b:box(V(0.55, 1.5, 0.1), CF(0, 0.1, i * 0.02) * A(0, 0, rad(-i * 21)) * CF(0, 1.0, 0), if i % 2 == 0 then b.c.trim else WHITE)
	end
end
function Items.mirror(b)
	b:cyl(CF(0, 0.2, 0), 0.13, 1.2, b.c.trim)
	b:put("Cylinder", V(0.2, 1.8, 1.8), CF(0, 1.6, 0) * A(0, pi / 2, 0), b.c.trim)
	b:put("Cylinder", V(0.24, 1.45, 1.45), CF(0, 1.6, 0) * A(0, pi / 2, 0), b.c.glow, "Neon")
end
function Items.goblet(b)
	b:cyl(CF(0, 0.55, 0), 0.4, 0.7, b.c.trim, nil, { reflect = 0.15 })
	b:cyl(CF(0, 0.05, 0), 0.1, 0.5, b.c.trim)
	b:cyl(CF(0, 0.9, 0), 0.34, 0.1, b.c.glow, "Neon")
end
function Items.flute(b)
	for i = 0, 3 do b:cyl(CF(-0.4 + i * 0.27, 0.5 + i * 0.12, -0.1), 0.13, 1.0 + i * 0.25, b.c.trim) end
	b:box(V(1.15, 0.16, 0.3), CF(0, 0.6, -0.1), WOOD)
end
function Items.oar(b)
	pole(b, 5.2, 0.13)
	b:ell(V(0.9, 1.9, 0.2), CF(0, -2.3, 0), WOOD)
end
function Items.rod(b)
	b:cyl(CF(0, 1.4, 0) * A(rad(-18), 0, 0), 0.09, 4.4, WOOD)
	b:box(V(0.04, 3.0, 0.04), CF(0, 2.0, -0.78 - 0.55), WHITE)
	b:ell(V(0.4, 0.4, 0.4), CF(0, 0.5, -1.33), Color3.fromHex("FF4D4D"))
end
function Items.fish(b)
	b:ell(V(1.0, 1.9, 0.6), CF(0, 0.6, 0), Color3.fromHex("FF6B6B"))
	b:wedge(V(0.2, 0.7, 0.8), CF(0, 1.75, 0) * A(0, pi / 2, 0), Color3.fromHex("FF9E7A"))
	b:ell(V(0.2, 0.2, 0.7), CF(0.18, 0, 0), BLACK)
end
function Items.basket(b)
	b:cyl(CF(0, 0, 0), 0.65, 0.8, Color3.fromHex("B98A4E"))
	local cols = { b.c.glow, b.c.trim, b.c.main }
	for i = 0, 4 do b:ell(V(0.55, 0.62, 0.55), CF(math.sin(i * 1.26) * 0.35, 0.5, math.cos(i * 1.26) * 0.35), cols[i % 3 + 1]) end
end
function Items.club(b)
	b:cyl(CF(0, 0.3, 0), 0.16, 1.6, WOOD)
	b:ell(V(1.05, 2.4, 1.05), CF(0, 2.0, 0), WOOD, nil, { shadow = true })
	for i = 0, 5 do b:spike(CF(0, 1.5 + (i % 3) * 0.5, 0) * A(0, i * 1.05, 0) * CF(0.42, 0, 0) * A(0, 0, -pi / 2), 0.55, 0.26, b.c.glow, "Neon") end
end
function Items.hourglass(b)
	for _, y in ipairs({ 0.1, 2.1 }) do b:cyl(CF(0, y, 0), 0.72, 0.2, b.c.trim) end
	b:ell(V(1.0, 1.0, 1.0), CF(0, 0.65, 0), b.c.glow, "Neon")
	b:ell(V(1.0, 1.0, 1.0), CF(0, 1.55, 0), WHITE, "Glass", { alpha = 0.45 })
	for i = 0, 2 do b:cyl(CF(math.sin(i * 2.09) * 0.6, 1.1, math.cos(i * 2.09) * 0.6), 0.07, 2, b.c.trim) end
end
function Items.lantern(b)
	b:box(V(0.75, 0.95, 0.75), CF(0, -0.6, 0), b.c.glow, "Neon")
	b:box(V(0.95, 0.18, 0.95), CF(0, -0.05, 0), BLACK)
	b:box(V(0.95, 0.18, 0.95), CF(0, -1.12, 0), BLACK)
end
function Items.shellhorn(b)
	for i = 0, 3 do b:ell(V(1.05 - i * 0.22, 0.6, 1.05 - i * 0.22), CF(0, 0.2 + i * 0.36, 0), if i % 2 == 0 then Color3.fromHex("FFE3D0") else b.c.trim) end
end
function Items.shield(b)
	b:put("Cylinder", V(0.28, 2.6, 2.6), CF(0, 0.2, -0.3) * A(0, pi / 2, 0), b.c.trim, nil, { reflect = 0.08 })
	b:put("Cylinder", V(0.34, 2.1, 2.1), CF(0, 0.2, -0.32) * A(0, pi / 2, 0), b.c.main)
	b:ell(V(0.75, 0.75, 0.4), CF(0, 0.2, -0.5), b.c.glow, "Neon")
end
function Items.aegis(b)
	Items.shield(b)
	for i = 0, 7 do b:spike(CF(0, 0.2, -0.35) * A(0, 0, i / 8 * 2 * pi) * CF(0, 1.25, 0), 0.55, 0.3, b.c.trim, nil, { fine = true }) end
end
function Items.raven(b)
	b:ell(V(0.75, 0.85, 1.4), CF(0, 0.85, 0) * A(rad(20), 0, 0), BLACK)
	b:ell(V(0.65, 0.65, 0.65), CF(0, 1.5, -0.5), BLACK)
	b:spike(CF(0, 1.48, -0.75) * A(rad(-95), 0, 0), 0.5, 0.2, STEEL)
	b:ell(V(0.16, 0.16, 0.7), CF(0, 1.6, -0.5), b.c.glow, "Neon")
end
function Items.scales(b)
	pole(b, 2.6, 0.1, b.c.trim, 0.9)
	b:box(V(2.1, 0.13, 0.13), CF(0, 2.1, 0), b.c.trim)
	for _, s in ipairs({ -1, 1 }) do
		b:box(V(0.05, 0.9, 0.05), CF(s * 0.95, 1.65, 0), b.c.trim, nil, { fine = true })
		b:cyl(CF(s * 0.95, 1.2, 0), 0.5, 0.14, b.c.trim)
	end
	b:ell(V(0.45, 0.45, 0.45), CF(0.95, 1.42, 0), Color3.fromHex("FF4D6D"), "Neon")
end
function Items.pomegranate(b)
	b:ell(V(1.0, 1.0, 1.0), CF(0, 0.6, 0), Color3.fromHex("C2183B"))
	b:spike(CF(0, 1.0, 0), 0.45, 0.35, Color3.fromHex("E8515F"))
	b:ell(V(0.5, 0.5, 0.3), CF(0, 0.65, -0.42), b.c.glow, "Neon")
end
function Items.poppy(b)
	b:cyl(CF(0, 0.6, 0), 0.07, 2.2, Color3.fromHex("5DA04A"))
	b:ell(V(1.1, 0.65, 1.1), CF(0, 1.8, 0), Color3.fromHex("E2412E"))
	b:ell(V(0.4, 0.5, 0.4), CF(0, 1.95, 0), BLACK)
end
function Items.grapes(b)
	for i = 0, 6 do b:ell(V(0.5, 0.5, 0.5), CF(math.sin(i * 2.4) * 0.32 * (1 - i / 9), 0.4 - i * 0.24, math.cos(i * 2.4) * 0.32 * (1 - i / 9)), b.c.main) end
	b:ell(V(0.7, 0.14, 0.5), CF(0, 0.72, 0), b.c.trim)
end
function Items.tongs(b)
	for _, s in ipairs({ -1, 1 }) do b:cyl(CF(s * 0.12, 0.8, 0) * A(0, 0, rad(s * 8)), 0.09, 2.4, STEEL) end
	b:box(V(0.6, 0.5, 0.5), CF(0, 2.0, 0), b.c.glow, "Neon")
end
function Items.drum(b)
	b:cyl(CF(0, 0.2, -0.3), 0.75, 1.1, b.c.trim)
	b:cyl(CF(0, 0.8, -0.3), 0.8, 0.16, Color3.fromHex("FFF1D6"))
	b:cyl(CF(0, -0.4, -0.3), 0.8, 0.16, b.c.main)
end
function Items.mask(b)
	b:ell(V(1.2, 1.5, 0.4), CF(0, 0.7, 0), WHITE)
	for _, s in ipairs({ -1, 1 }) do b:ell(V(0.26, 0.4, 0.2), CF(s * 0.28, 0.85, -0.16), b.c.glow, "Neon") end
end
function Items.cane(b)
	for i = 0, 5 do b:cyl(CF(0, -1 + i * 0.6, 0), 0.17, 0.6, if i % 2 == 0 then WHITE else Color3.fromHex("E23B4E")) end
	for i = 0, 3 do
		local a = rad(i * 50 + 10)
		b:ell(V(0.4, 0.55, 0.4), CF(-0.45 + math.cos(a) * 0.45, 2.45 + math.sin(a) * 0.45, 0) * A(0, 0, a), if i % 2 == 0 then WHITE else Color3.fromHex("E23B4E"))
	end
end
function Items.gift(b)
	b:box(V(1.3, 1.1, 1.3), CF(0, 0.6, 0), Color3.fromHex("2FA84F"))
	b:box(V(1.36, 1.14, 0.3), CF(0, 0.6, 0), GOLD)
	b:box(V(0.3, 1.14, 1.36), CF(0, 0.6, 0), GOLD)
	for _, s in ipairs({ -1, 1 }) do b:ell(V(0.6, 0.35, 0.3), CF(s * 0.28, 1.3, 0) * A(0, 0, rad(s * 25)), GOLD) end
end
function Items.surfboard(b)
	b:ell(V(1.4, 5.6, 0.3), CF(0, 0.6, 0.3), b.c.trim)
	b:box(V(0.3, 4.4, 0.34), CF(0, 0.6, 0.3), b.c.glow)
end

-- WINGS ---------------------------------------------------------------------------------------
local Wings = {}
local function wingSide(b, s, fn)
	b.group = if s > 0 then "wingR" else "wingL"
	fn(s)
	b.group = "body"
end
function Wings.feather(b, k)
	for _, s in ipairs({ -1, 1 }) do
		wingSide(b, s, function()
			for i = 0, 5 do
				local a = rad(18 + i * 21)
				local len = (3.8 - i * 0.38) * (k or 1)
				b:ell(V(0.9, len, 0.28), CF(s * 0.5, 0.6, 0.95 + i * 0.05) * A(0, 0, -s * a) * CF(0, len * 0.46, 0), if i % 2 == 0 then WHITE:Lerp(b.c.trim, 0.25) else b.c.trim, nil, { fine = i % 2 == 1, shadow = i == 0 })
			end
			b:ell(V(1.3, 1.6, 0.5), CF(s * 0.75, 0.95, 0.95) * A(0, 0, -s * rad(40)), b.c.trim)
		end)
	end
end
function Wings.bat(b, k)
	k = k or 1
	for _, s in ipairs({ -1, 1 }) do
		wingSide(b, s, function()
			b:cyl(CF(s * 1.2 * k, 1.5, 0.95) * A(0, 0, -s * rad(48)), 0.14, 2.8 * k, BLACK)
			for i = 0, 2 do
				local a = rad(62 + i * 34)
				b:ell(V(1.35, 3.0 * k, 0.12), CF(s * 1.1, 1.3, 1) * A(0, 0, -s * a) * CF(0, 1.4 * k, 0), if i % 2 == 0 then b.c.main else shade(b.c.trim, -0.25))
				b:spike(CF(s * 1.1, 1.3, 1) * A(0, 0, -s * a) * CF(0, 2.6 * k, 0), 0.7, 0.2, b.c.glow, "Neon", { fine = true })
			end
		end)
	end
end
function Wings.energy(b, k)
	k = k or 1
	for _, s in ipairs({ -1, 1 }) do
		wingSide(b, s, function()
			for i = 0, 3 do
				local a = rad(22 + i * 29)
				local len = (4.6 - i * 0.7) * k
				b:ell(V(0.5, len, 0.16), CF(s * 0.6, 0.6, 1.05) * A(0, 0, -s * a) * CF(0, len * 0.5 + 0.3, 0), if i % 2 == 0 then b.c.glow else b.c.trim, "Neon", { alpha = 0.15 })
			end
		end)
	end
end
function Wings.ice(b)
	for _, s in ipairs({ -1, 1 }) do
		wingSide(b, s, function()
			for i = 0, 3 do
				local a = rad(28 + i * 26)
				b:spike(CF(s * 0.6, 0.6, 1) * A(0, 0, -s * a) * CF(0, 0.4, 0), 3.8 - i * 0.6, 0.6, if i % 2 == 0 then b.c.glow else WHITE, "Ice")
			end
		end)
	end
end
function Wings.butterfly(b)
	for _, s in ipairs({ -1, 1 }) do
		wingSide(b, s, function()
			b:ell(V(2.6, 3.0, 0.15), CF(s * 1.75, 1.7, 1) * A(0, 0, -s * rad(28)), b.c.trim, nil, { alpha = 0.05 })
			b:ell(V(1.6, 1.9, 0.2), CF(s * 1.8, 1.75, 0.98) * A(0, 0, -s * rad(28)), b.c.glow, "Neon", { alpha = 0.1 })
			b:ell(V(1.9, 2.0, 0.15), CF(s * 1.4, -0.4, 1) * A(0, 0, s * rad(30)), b.c.main, nil, { alpha = 0.05 })
			b:ell(V(1.0, 1.1, 0.2), CF(s * 1.4, -0.4, 0.98), b.c.glow, "Neon", { alpha = 0.1 })
		end)
	end
end

-- HALOS (behind the head) -----------------------------------------------------------------------
local Halos = {}
local HC = CF(0, 2.2, 1.35)
function Halos.ring(b) b:ring(HC, 1.9, 16, 0.2, b.c.glow, "Neon") end
function Halos.double(b)
	b:ring(HC, 1.85, 16, 0.18, b.c.glow, "Neon")
	b:ring(HC * CF(0, 0, 0.12), 2.35, 18, 0.14, b.c.trim, "Neon")
end
function Halos.rays(b)
	b:ring(HC, 1.8, 14, 0.2, b.c.glow, "Neon")
	for i = 0, 11 do
		b:spike(HC * A(0, 0, i / 12 * 2 * pi) * CF(0, 1.95, 0), if i % 2 == 0 then 1.5 else 0.9, 0.3, if i % 2 == 0 then b.c.glow else b.c.trim, "Neon", { fine = i % 2 == 1 })
	end
end
function Halos.runes(b)
	b:ring(HC, 2.0, 16, 0.14, b.c.trim, "Neon")
	for i = 0, 5 do
		local cf = HC * A(0, 0, i / 6 * 2 * pi) * CF(0, 2.45, 0)
		b:box(V(0.16, 0.65, 0.12), cf, b.c.glow, "Neon")
		b:box(V(0.42, 0.14, 0.12), cf * CF(0.1, 0.12, 0) * A(0, 0, rad(if i % 2 == 0 then 40 else -40)), b.c.glow, "Neon")
	end
end
function Halos.orbit(b)
	b:ring(HC, 2.1, 18, 0.16, b.c.glow, "Neon")
	for i = 0, 5 do
		b:ell(V(0.6, 0.6, 0.6) * (1 - (i % 3) * 0.2), HC * A(0, 0, i / 6 * 2 * pi) * CF(0, 2.75, 0), if i % 2 == 0 then b.c.trim else b.c.glow, "Neon")
	end
end
function Halos.clock(b)
	b:ring(HC, 2.35, 20, 0.22, b.c.trim)
	for i = 0, 11 do
		b:box(V(0.16, if i % 3 == 0 then 0.6 else 0.3, 0.16), HC * A(0, 0, i / 12 * 2 * pi) * CF(0, 1.95, 0), b.c.glow, "Neon", { fine = i % 3 ~= 0 })
	end
	b:box(V(0.18, 1.8, 0.14), HC * A(0, 0, rad(-50)) * CF(0, 1.4, 0.05), b.c.glow, "Neon")
	b:box(V(0.22, 1.2, 0.14), HC * A(0, 0, rad(60)) * CF(0, 1.4, 0.05), b.c.glow, "Neon")
end
function Halos.rainbow(b)
	for i, hex in ipairs({ "FF5C6B", "FFD23F", "6BE675", "4DB8FF", "B36BFF" }) do
		for k = 0, 6 do
			local r = 2.55 - i * 0.24
			b:box(V(r * 0.48, 0.24, 0.12), HC * CF(0, -0.35, 0) * A(0, 0, rad(-90 + k * 30)) * CF(0, r, 0), Color3.fromHex(hex), "Neon", { fine = i % 2 == 0 })
		end
	end
end
function Halos.moon(b)
	b:put("Cylinder", V(0.2, 4.4, 4.4), HC * CF(0, 0, 0.3) * A(0, pi / 2, 0), Color3.fromHex("F4F1FF"), "Neon", { alpha = 0.1 })
	b:put("Cylinder", V(0.24, 0.9, 0.9), HC * CF(1.1, 0.9, 0.3) * A(0, pi / 2, 0), Color3.fromHex("D2CDEE"))
	b:put("Cylinder", V(0.24, 0.6, 0.6), HC * CF(-1.2, 1.2, 0.3) * A(0, pi / 2, 0), Color3.fromHex("D2CDEE"))
end

-- SEATS (what the god floats on) ------------------------------------------------------------------
local Seats = {}
local function puffs(b, color, color2, mat, alpha, y)
	for i = 0, 6 do
		local a = i / 7 * 2 * pi
		local w = 1.5 + (i % 3) * 0.25
		b:ell(V(w, w * 0.62, w), CF(math.sin(a) * 1.35, (y or -3.1) + (i % 2) * 0.14, math.cos(a) * 1.35), if i % 2 == 0 then color else color2, mat, { alpha = alpha })
	end
	b:ell(V(2.8, 0.9, 2.8), CF(0, (y or -3.1), 0), color, mat, { alpha = alpha })
end
function Seats.cloud(b) puffs(b, WHITE, Color3.fromHex("E6F0FF")) end
function Seats.wave(b)
	puffs(b, Color3.fromHex("38B6E8"), Color3.fromHex("8BE4FF"), nil, 0.12)
	for i = 0, 2 do b:ell(V(0.7, 0.4, 0.7), CF(math.sin(i * 2.1 + 0.5) * 1.8, -2.65, math.cos(i * 2.1 + 0.5) * 1.8), WHITE) end
end
function Seats.sand(b) puffs(b, Color3.fromHex("EBC37E"), Color3.fromHex("D8A557")) end
function Seats.shadow(b) puffs(b, Color3.fromHex("22172F"), b.c.trim:Lerp(BLACK, 0.55), nil, 0.1) end
function Seats.petals(b)
	b:cyl(CF(0, -3.1, 0), 1.3, 0.25, Color3.fromHex("7CC96B"))
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		b:ell(V(1.0, 0.25, 1.7), CF(math.sin(a) * 1.55, -2.95, math.cos(a) * 1.55) * A(0, a, 0) * A(rad(-20), 0, 0), if i % 2 == 0 then b.c.glow else b.c.trim)
	end
end
function Seats.flame(b)
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		b:spike(CF(math.sin(a) * 1.45, -3.2, math.cos(a) * 1.45) * A(math.cos(a) * 0.4, 0, -math.sin(a) * 0.4), 1.6 + (i % 2) * 0.6, 0.8, if i % 2 == 0 then b.c.glow else b.c.trim, "Neon", { alpha = 0.05 })
	end
	b:cyl(CF(0, -3.15, 0), 1.5, 0.3, b.c.glow, "Neon")
end
function Seats.ice(b)
	b:cyl(CF(0, -3.05, 0), 1.7, 0.4, Color3.fromHex("CFF1FF"), "Ice")
	for i = 0, 5 do
		local a = i / 6 * 2 * pi
		b:spike(CF(math.sin(a) * 1.5, -3.1, math.cos(a) * 1.5) * A(pi - math.cos(a) * 0.5, 0, math.sin(a) * 0.5), 1.7, 0.7, if i % 2 == 0 then b.c.glow else WHITE, "Ice")
	end
end
function Seats.lightning(b)
	puffs(b, Color3.fromHex("5A6582"), Color3.fromHex("8A94B0"))
	for i = 0, 2 do
		local a = i * 2.1
		b:box(V(0.2, 1.1, 0.2), CF(math.sin(a) * 1.4, -3.9, math.cos(a) * 1.4) * A(0, 0, rad(24)), b.c.glow, "Neon")
		b:box(V(0.2, 1.0, 0.2), CF(math.sin(a) * 1.4 + 0.1, -4.7, math.cos(a) * 1.4) * A(0, 0, rad(-24)), b.c.glow, "Neon", { fine = true })
	end
end
function Seats.stars(b)
	puffs(b, Color3.fromHex("2B2466"), Color3.fromHex("4A3FA0"), nil, 0.08)
	for i = 0, 5 do
		local a = i / 6 * 2 * pi
		b:box(V(0.34, 0.34, 0.34), CF(math.sin(a) * 2.0, -2.85, math.cos(a) * 2.0) * A(0.7, 0.7, 0), b.c.glow, "Neon")
	end
end

-- EXTRAS ----------------------------------------------------------------------------------------
local Extras = {}
function Extras.cape(b)
	for i = 0, 3 do b:box(V(2.3 + i * 0.35, 1.15, 0.16), CF(0, 0.55 - i * 1.0, 0.95 + i * 0.22) * A(rad(-12), 0, 0), if i % 2 == 0 then b.c.trim else shade(b.c.trim, -0.12)) end
end
function Extras.rings(b)
	b.group = "halo"
	b:ring(CF(0, 0, 0) * A(rad(72), 0, rad(14)), 3.6, 26, 0.2, b.c.glow, "Neon")
	b:ring(CF(0, 0, 0) * A(rad(105), 0, rad(-18)), 4.2, 28, 0.14, b.c.trim, "Neon")
	b.group = "body"
end
function Extras.eyes(b)
	b.group = "halo"
	for i = 0, 5 do
		local a = i / 6 * 2 * pi
		local cf = CF(math.sin(a) * 3.3, 1.2 + math.cos(a * 2) * 1.3, 1.1 + math.cos(a) * 0.6)
		b:ell(V(0.95, 0.62, 0.35), cf, WHITE, "Neon")
		b:ell(V(0.36, 0.5, 0.4), cf * CF(0, 0, -0.06), b.c.glow, "Neon")
		b:ell(V(0.14, 0.4, 0.44), cf * CF(0, 0, -0.08), BLACK)
	end
	b.group = "body"
end
function Extras.tentacles(b)
	for i = 0, 5 do
		local a = i / 6 * 2 * pi + 0.3
		for k = 1, 4 do
			local r, w = 0.9 + k * 0.72, 0.85 - k * 0.15
			b:ell(V(w, w, 1.05), CF(math.sin(a + k * 0.16) * r, -2.3 - math.sin(k * 0.9) * 0.9 + k * 0.32, math.cos(a + k * 0.16) * r) * A(0, a, 0), if k % 2 == 0 then b.c.trim else b.c.skin, if k == 4 then "Neon" else nil)
		end
	end
end
function Extras.shards(b)
	b.group = "halo"
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		b:box(V(0.5, 1.5, 0.35), CF(math.sin(a) * 3.0, 0.4 + math.sin(a * 3) * 1.4, math.cos(a) * 3.0) * A(a, a * 2, 0.6), if i % 2 == 0 then b.c.trim else b.c.skin, if i % 2 == 0 then "Neon" else "Slate")
	end
	b.group = "body"
end
function Extras.arms4(b)
	for _, s in ipairs({ -1, 1 }) do
		b:ell(V(0.6, 2.4, 0.6), CF(s * 1.9, 0.1, 0.35) * A(0, 0, s * rad(62)), b.c.skin, "Slate")
		b:ell(V(0.5, 2.2, 0.5), CF(s * 3.05, 1.2, 0.2) * A(0, 0, -s * rad(14)), b.c.skin, "Slate")
		b:ell(V(0.75, 0.75, 0.75), CF(s * 3.3, 2.3, 0.1), b.c.glow, "Neon")
	end
end
function Extras.wings2(b)
	b.at = CF(0, -0.9, 0.35) * CFrame.identity
	Wings.energy(b, 0.8)
	b.at = CF()
end
function Extras.eclipse(b)
	b:put("Cylinder", V(0.2, 6.6, 6.6), CF(0, 2, 2.3) * A(0, pi / 2, 0), b.c.glow, "Neon")
	b:put("Cylinder", V(0.3, 6.0, 6.0), CF(0, 2, 2.22) * A(0, pi / 2, 0), BLACK)
end
function Extras.chains(b)
	for _, s in ipairs({ -1, 1 }) do
		for i = 0, 5 do b:box(V(0.2, 0.42, 0.34), CF(s * (1.6 + math.sin(i * 0.6) * 0.5), 0.6 - i * 0.5, -0.4) * A(0, i % 2 * pi / 2, 0), STEEL, nil, { reflect = 0.15 }) end
	end
end
function Extras.gears(b)
	b.group = "halo"
	for i, data in ipairs({ { -2.5, 3.0, 0.9 }, { 2.6, 2.4, 0.75 }, { -2.8, 0.2, 0.6 } }) do
		local cf = CF(data[1], data[2], 1.6)
		b:put("Cylinder", V(0.25, data[3] * 2, data[3] * 2), cf * A(0, pi / 2, 0), b.c.trim)
		for k = 0, 5 do b:box(V(0.28, 0.32, 0.25), cf * A(0, 0, k / 6 * 2 * pi) * CF(0, data[3] + 0.1, 0), b.c.trim, nil, { fine = i == 3 }) end
		b:put("Cylinder", V(0.3, data[3] * 0.8, data[3] * 0.8), cf * A(0, pi / 2, 0), b.c.glow, "Neon")
	end
	b.group = "body"
end
function Extras.spires(b)
	for i = 0, 6 do
		local a = rad(-75 + i * 25)
		b:spike(CF(0, 0.4, 0.9) * A(rad(18), 0, a) * CF(0, 0.8, 0), 3.2 - math.abs(i - 3) * 0.35, 0.8, if i % 2 == 0 then b.c.glow else WHITE, "Ice")
	end
end
function Extras.coils(b)
	for i = 0, 11 do
		local a = i / 12 * 2 * pi
		b:ell(V(1.5, 1.3, 1.9), CF(math.sin(a) * 2.7, -2.6 + math.sin(a * 2) * 0.4, math.cos(a) * 2.7) * A(0, a + pi / 2, 0), if i % 3 == 0 then b.c.trim else b.c.main, if i % 3 == 0 then "Neon" else nil)
	end
end
function Extras.featherfan(b)
	for i = -4, 4 do
		local col = if i % 3 == 0 then b.c.trim elseif i % 2 == 0 then b.c.glow else b.c.skin
		b:ell(V(0.8, 4.0, 0.2), CF(0, 0.3, 1.5) * A(rad(-6), 0, rad(-i * 20)) * CF(0, 2.7, 0), col, if i % 2 == 0 then "Neon" else nil, { fine = i % 2 ~= 0 })
	end
end
function Extras.peacock(b)
	for i = -4, 4 do
		local cf = CF(0, -0.4, 1.4) * A(rad(-6), 0, rad(-i * 19)) * CF(0, 3.2, 0)
		b:ell(V(0.9, 3.6, 0.18), cf, if i % 2 == 0 then Color3.fromHex("0F8B8D") else Color3.fromHex("14B8A6"))
		b:ell(V(0.7, 0.85, 0.24), cf * CF(0, 1.35, 0), GOLD)
		b:ell(V(0.4, 0.5, 0.3), cf * CF(0, 1.35, 0), Color3.fromHex("2438C9"), "Neon")
	end
end
function Extras.stormring(b)
	b.group = "halo"
	for i = 0, 9 do
		local a = i / 10 * 2 * pi
		b:box(V(0.16, 1.25, 0.16), CF(math.sin(a) * 3.0, -1.6 + (i % 2) * 0.6, math.cos(a) * 3.0) * A(0, a, rad(if i % 2 == 0 then 52 else -52)), b.c.glow, "Neon")
	end
	b.group = "body"
end
function Extras.ravens(b)
	b.group = "halo"
	for _, s in ipairs({ -1, 1 }) do
		local cf = CF(s * 2.9, 2.6, 0.6)
		b:ell(V(0.5, 0.5, 1.1), cf, BLACK)
		b:ell(V(1.1, 0.12, 0.55), cf * CF(0.55, 0.2, 0) * A(0, 0, rad(25)), BLACK)
		b:ell(V(1.1, 0.12, 0.55), cf * CF(-0.55, 0.2, 0) * A(0, 0, rad(-25)), BLACK)
	end
	b.group = "body"
end
function Extras.owl(b)
	local cf = CF(-1.3, 1.65, 0)
	b:ell(V(0.8, 1.0, 0.75), cf, Color3.fromHex("B08A5B"))
	for _, s in ipairs({ -1, 1 }) do b:ell(V(0.32, 0.32, 0.15), cf * CF(s * 0.19, 0.2, -0.33), GOLD, "Neon") end
end
function Extras.ribbons(b)
	b.group = "halo"
	for i = 0, 13 do
		local t = i / 13
		local a = t * 4.6 - 0.7
		b:box(V(0.95, 0.4, 0.1), CF(math.sin(a) * 2.6, 1.9 - math.abs(t - 0.5) * 4.4, 0.6 + math.cos(a) * 1.9) * A(0, a, rad(18)), if i % 2 == 0 then b.c.trim else b.c.glow, if i % 2 == 0 then nil else "Neon")
	end
	b.group = "body"
end
function Extras.stardust(b)
	b.group = "halo"
	for i = 0, 11 do
		local a = i * 2.4
		b:box(V(0.3, 0.3, 0.3) * (0.7 + (i % 3) * 0.3), CF(math.sin(a) * (2.4 + (i % 4) * 0.3), -2 + i * 0.5, math.cos(a) * 2.2) * A(0.7, a, 0.7), b.c.glow, "Neon")
	end
	b.group = "body"
end
function Extras.gifts(b)
	b.at = CF(-1.5, -2.7, 0.9)
	Items.gift(b)
	b.at = CF(1.5, -2.8, 0.9) * A(0, 0.5, 0)
	Items.gift(b)
	b.at = CF()
end

local HEAD = 0.88
local PIVOTS = { head = V(0, 1.2, 0), armR = V(1.2, 0.7, 0), armL = V(-1.2, 0.7, 0), wingR = V(0.4, 0.8, 0.9), wingL = V(-0.4, 0.8, 0.9), halo = V(0, 0.5, 0), body = V(0, 0, 0), itemR = V(1.9, -0.5, -0.95), itemL = V(-1.9, -0.5, -0.95) }
-- ASSEMBLY --------------------------------------------------------------------------------------
-- detail 2 = full, 1 = reduced (phones, far away)
-- kit = only what goes with a real character (see GodRig): held items, halo and glowing extras
local KIT_EXTRAS = { rings = true, eyes = true, shards = true, eclipse = true, chains = true, gears = true, spires = true, stormring = true, stardust = true, ribbons = true, ravens = true }
local function assembleKit(recipe, detail, energy)
	local b = newBuilder(recipe, detail)
	for _, side in ipairs({ "R", "L" }) do
		local item = recipe[string.lower(side)]
		if item then
			b.group = "item" .. side
			b.at = CF(PIVOTS[b.group])
			Items[item](b)
			b.at = CF()
		end
	end
	b.group = "body"
	if energy then Wings.energy(b) end
	if recipe.halo and HALOS then
		b.group = "halo"
		Halos[recipe.halo](b)
		b.group = "body"
	end
	for _, x in ipairs(recipe.x or {}) do if KIT_EXTRAS[x] then Extras[x](b) end end
	return b
end
local function assemble(recipe, detail)
	local b = newBuilder(recipe, detail)
	Bodies[recipe.body or "robe"](b)
	-- arms; each hand holds its item
	local sleeve = if recipe.body == "beast" or recipe.body == "armor" then b.c.skin else b.c.main
	for _, s in ipairs(if recipe.noarms then {} else { 1, -1 }) do
		b.group = if s > 0 then "armR" else "armL"
		b:ell(V(0.72, 1.25, 0.76), CF(s * 1.34, 0.48, -0.1) * A(rad(-14), 0, rad(s * 24)), sleeve, nil, { shadow = true }) -- upper arm
		b:ell(V(0.58, 1.1, 0.6), CF(s * 1.68, -0.16, -0.52) * A(rad(-46), 0, rad(s * 12)), if recipe.body == "beast" or recipe.body == "armor" or recipe.body == "dress" then b.c.skin else sleeve)
		b:cyl(CF(s * 1.75, -0.32, -0.68) * A(rad(-46), 0, rad(s * 12)), 0.34, 0.3, b.c.trim, METAL, { reflect = 0.14 }) -- bracelet
		b:ell(V(0.6, 0.62, 0.62), CF(s * 1.8, -0.5, -0.86), b.c.skin)
		b:ell(V(0.2, 0.36, 0.24), CF(s * 1.56, -0.4, -1.02) * A(0, 0, s * rad(30)), b.c.skin, nil, { fine = true }) -- thumb
		local item = if s > 0 then recipe.r else recipe.l
		if item then
			b.at = CF(s * 1.9, -0.5, -0.95) * A(0, 0, rad(-s * 7))
			Items[item](b)
			b.at = CF()
		end
	end
	b.group = "head"
	Heads[recipe.head or "human"](b)
	if recipe.hs and Hair[recipe.hs] then Hair[recipe.hs](b) end
	if recipe.beard then Beards[recipe.beard](b) end
	if recipe.crown then Crowns[recipe.crown](b) end
	-- a slightly smaller head makes gods look tall and proud instead of toy-like
	for _, p in ipairs(if recipe.noarms then {} else b.groups.head) do
		p.cf = CF(0, 1.15, 0) * CF((p.cf.Position - V(0, 1.2, 0)) * HEAD) * p.cf.Rotation
		p.size *= HEAD
	end
	b.group = "body"
	if recipe.wings then Wings[recipe.wings](b) end
	if recipe.seat then Seats[recipe.seat](b) end
	if recipe.halo and HALOS then
		b.group = "halo"
		Halos[recipe.halo](b)
		b.group = "body"
	end
	for _, x in ipairs(recipe.x or {}) do Extras[x](b) end
	return b
end
GodForge.assemble = assemble

local TINT = { Gilded = Color3.fromHex("FFC93C"), Astral = Color3.fromHex("7A6BFF") }

-- options: detail, blessing, still (true = no joints, for icons)
function GodForge.build(godId: string, options): Model
	return GodForge.buildRecipe(Registry.Info[godId], options, godId)
end

-- god = { name, recipe, rarity }. Also used for shopkeepers and guides.
-- kit = true leaves out the body, so GodRig can put a real character in its place
function GodForge.buildRecipe(god, options, godId: string?): Model
	options = options or {}
	local scale = (god.recipe.scale or 1) * (options.scale or 1)
	local model = Instance.new("Model")
	model.Name = god.name
	local root = PartKit.part(model, { name = "Root", size = V(1, 1, 1), alpha = 1 })
	model.PrimaryPart = root
	if not options.still then
		local info = Rarities.Info[god.rarity]
		local glow = Color3.fromHex(god.recipe.glow)
		if info.tier >= 3 and (options.detail or 2) >= 2 then
			PartKit.emitter(root, { color = glow, color2 = info.color, rate = 2 + info.tier * 1.3, size = 0.3 + info.tier * 0.05, speed = 1.5 + info.tier * 0.15, life = 1.1 })
		end
		if info.tier >= 5 then
			PartKit.light(root, glow, 10 + info.tier * 2, if options.kit then 0.45 + info.tier * 0.05 else 1 + info.tier * 0.12)
		end
	end
	if godId then model:SetAttribute("GodId", godId) end
	if god.boss then model:SetAttribute("Boss", true) end
	model:SetAttribute("Scale", scale)
	GodForge.fill(model, god, options)
	return model
end

-- Puts the parts of a recipe on a model that has only its root.
function GodForge.fill(model: Model, god, options)
	local b = if options.kit then assembleKit(god.recipe, options.detail or 2, options.energy) else assemble(god.recipe, options.detail or 2)
	local scale, blessing, root = model:GetAttribute("Scale"), options.blessing, model.PrimaryPart
	local origin = root.CFrame
	local hue = 0
	for groupName, parts in pairs(b.groups) do
		local pivot = PIVOTS[groupName] * scale
		local joint = root
		if groupName ~= "body" and not options.still then
			joint = PartKit.part(model, { name = groupName, size = V(0.2, 0.2, 0.2), alpha = 1, anchored = false, cf = origin * CF(pivot) })
			joint.Massless = true
			local weld = Instance.new("Weld")
			weld.Name = "Joint"
			weld.Part0, weld.Part1 = root, joint
			weld.C0 = CF(pivot)
			weld.Parent = joint
		end
		for _, p in ipairs(parts) do
			local pos = p.cf.Position * scale
			local cf = origin * CF(pos) * p.cf.Rotation
			local color = p.color
			local reflect = p.reflect
			if options.kit and p.mat == "Neon" then
				-- deeper glow colours, so the light doesn't wash out the character
				local h, s, v = color:ToHSV()
				color = Color3.fromHSV(h, math.min(1, s * 1.35), v * 0.8)
			end
			if TINT[blessing] then
				color = color:Lerp(TINT[blessing], if p.mat == "Neon" then 0.35 else 0.62)
				reflect = (reflect or 0) + 0.12
			elseif blessing == "Prismatic" then
				hue = (hue + 0.071) % 1
				color = color:Lerp(Color3.fromHSV(hue, 0.55, 1), 0.65)
				reflect = (reflect or 0) + 0.08
			end
			local part = PartKit.part(model, { name = groupName .. "Part", shape = p.shape, size = p.size * scale, cf = cf, color = color, mat = p.mat, alpha = p.alpha, reflect = reflect, shadow = p.shadow and not options.still, anchored = options.still == true })
			if not options.still then
				part.Massless = true
				local weld = Instance.new("Weld")
				weld.Part0, weld.Part1 = joint, part
				weld.C0 = joint.CFrame:Inverse() * cf
				weld.Parent = part
			end
		end
	end
end
-- Takes everything off again except the root and what hangs on it (light, name plate, outline).
function GodForge.clear(model: Model)
	for _, c in ipairs(model:GetChildren()) do
		if c ~= model.PrimaryPart and c.Name ~= "Lamp" and (c:IsA("BasePart") or c:IsA("Model")) then c:Destroy() end
	end
end
GodForge.PIVOTS = PIVOTS

-- Gentle idle animation. Call every frame for models near the camera.
function GodForge.animate(model: Model, t: number)
	local function joint(name)
		local p = model:FindFirstChild(name)
		return p and p:FindFirstChild("Joint")
	end
	local scale = model:GetAttribute("Scale") or 1
	local head, armR, armL, wR, wL, halo = joint("head"), joint("armR"), joint("armL"), joint("wingR"), joint("wingL"), joint("halo")
	if head then head.C0 = CF(PIVOTS.head * scale) * A(math.sin(t * 1.7) * 0.05, math.sin(t * 0.9) * 0.16, math.sin(t * 1.3) * 0.05) end
	if armR then armR.C0 = CF(PIVOTS.armR * scale) * A(math.sin(t * 2.1) * 0.1, 0, math.sin(t * 1.6) * 0.07) end
	if armL then armL.C0 = CF(PIVOTS.armL * scale) * A(math.sin(t * 2.1 + 1) * 0.1, 0, -math.sin(t * 1.6) * 0.07) end
	local flap = math.sin(t * 3.4) * 0.28
	if model:GetAttribute("Boss") then flap *= 0.35 end
	if wR then wR.C0 = CF(PIVOTS.wingR * scale) * A(0, flap, 0) end
	if wL then wL.C0 = CF(PIVOTS.wingL * scale) * A(0, -flap, 0) end
	if halo then halo.C0 = CF(PIVOTS.halo * scale) * A(0, math.sin(t * 0.8) * 0.12, math.sin(t * 0.6) * 0.1) * CF(0, math.sin(t * 1.4) * 0.12, 0) end
end

return GodForge
