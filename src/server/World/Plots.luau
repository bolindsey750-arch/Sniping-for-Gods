--!nonstrict
-- Builds one player's base: floors, stairs, pedestals, garden and name sign.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PartKit = require(Shared.PartKit)
local BaseLayout = require(Shared.BaseLayout)
local Bases = require(Shared.Config.Bases)
local Scenery = require(script.Parent.Scenery)
local V, CF, A, rad, pi = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi
local hex = Color3.fromHex
local part, disc = PartKit.part, PartKit.disc
local Plots = {}
local FH = BaseLayout.FloorHeight

local Decor = {}
function Decor.palm(m, cf) Scenery.Plants.palm(m, cf, 0.8) end
function Decor.lanterns(m, cf)
	for i, c in ipairs({ "FF5C6B", "FFD23F", "4DB8FF" }) do
		disc(m, cf * CF((i - 2) * 2.6, 3 + i % 2, 0), 0.15, 6 + i % 2 * 2, { color = hex("7A5233"), mat = "Wood" })
		part(m, { shape = "Ellipsoid", size = V(2, 2.6, 2), cf = cf * CF((i - 2) * 2.6, 6.6 + i % 2 * 2, 0), color = hex(c), mat = "Neon" })
	end
end
function Decor.fountain(m, cf)
	disc(m, cf * CF(0, 0.8, 0), 4.4, 1.6, { color = Color3.new(1, 1, 1), mat = "Marble", collide = true })
	disc(m, cf * CF(0, 1, 0), 3.8, 1.5, { color = hex("5AD1F2"), mat = "Glass", alpha = 0.15 })
	disc(m, cf * CF(0, 2.6, 0), 0.8, 4, { color = Color3.new(1, 1, 1), mat = "Marble" })
	local top = disc(m, cf * CF(0, 4.7, 0), 2, 0.6, { color = Color3.new(1, 1, 1), mat = "Marble" })
	PartKit.emitter(top, { color = hex("BFF3FF"), rate = 14, size = 0.5, speed = 5, spread = 30, life = 0.8, accel = V(0, -16, 0), glow = 0.3 })
end
function Decor.statue(m, cf)
	part(m, { size = V(4.4, 2, 4.4), cf = cf * CF(0, 1, 0), color = hex("CFC6B4"), mat = "Marble", collide = true })
	part(m, { size = V(2.6, 3.4, 1.6), cf = cf * CF(0, 5.6, 0), color = hex("FFC93C"), mat = "SmoothPlastic" })
	part(m, { size = V(2.4, 2.2, 1.4), cf = cf * CF(0, 3, 0), color = hex("D99A1C"), mat = "SmoothPlastic" })
	part(m, { shape = "Ball", size = V(2, 2, 2), cf = cf * CF(0, 8.3, 0), color = hex("FFC93C"), mat = "SmoothPlastic" })
	disc(m, cf * CF(0.6, 7, -1.4) * A(rad(60), 0, 0), 0.25, 6, { color = hex("D99A1C"), mat = "SmoothPlastic" })
end
function Decor.crystals(m, cf) Scenery.Plants.crystal(m, cf, 1.3, hex("8C7BFF")) end
function Decor.fire(m, cf)
	disc(m, cf * CF(0, 1, 0), 2.6, 2, { color = hex("3A2A2A"), mat = "Basalt", collide = true })
	local f = part(m, { shape = "Ellipsoid", size = V(3.4, 6, 3.4), cf = cf * CF(0, 4.4, 0), color = hex("FF8A2E"), mat = "Neon" })
	PartKit.light(f, hex("FF8A2E"), 22, 1.6)
	PartKit.emitter(f, { texture = "rbxasset://textures/particles/fire_main.dds", color = hex("FFB14A"), rate = 8, size = 2.6, speed = 4, spread = 12, life = 0.8 })
end
function Decor.arch(m, cf)
	for i, c in ipairs({ "FF5C6B", "FFD23F", "6BE675", "4DB8FF", "B36BFF" }) do
		for k = 0, 8 do part(m, { size = V(1.6, 0.7, 0.7), cf = cf * A(0, 0, rad(-90 + k * 22.5)) * CF(0, 5.4 - i * 0.65, 0), color = hex(c), mat = "Neon" }) end
	end
end
function Decor.portal(m, cf)
	for i = 0, 11 do part(m, { size = V(2, 1, 1), cf = cf * CF(0, 4.4, 0) * A(0, 0, i / 12 * 2 * pi) * CF(0, 3.8, 0), color = hex("2B2466"), mat = "Slate" }) end
	local s = part(m, { shape = "Cylinder", size = V(0.4, 6.8, 6.8), cf = cf * CF(0, 4.4, 0) * A(0, pi / 2, 0), color = hex("9C5BFF"), mat = "Neon", alpha = 0.3 })
	PartKit.emitter(s, { color = hex("D9BFFF"), rate = 10, size = 0.6, speed = 2, life = 1.2 })
end
function Decor.snowman(m, cf)
	local W = Color3.new(1, 1, 1)
	for i, r in ipairs({ 4.4, 3.2, 2.3 }) do part(m, { shape = "Ball", size = V(r, r, r), cf = cf * CF(0, ({ 1.9, 4.8, 7 })[i], 0), color = W, collide = i == 1 }) end
	part(m, { shape = "Ellipsoid", size = V(0.4, 0.4, 1.8), cf = cf * CF(0, 7, -1.6), color = hex("FF8A2E") })
	for _, s in ipairs({ -1, 1 }) do part(m, { shape = "Ball", size = V(0.35, 0.35, 0.35), cf = cf * CF(s * 0.5, 7.5, -1), color = Color3.new() }) end
	disc(m, cf * CF(0, 8, 0), 1.7, 0.3, { color = hex("22222E") })
	disc(m, cf * CF(0, 8.9, 0), 1.1, 1.6, { color = hex("22222E") })
	disc(m, cf * CF(0, 5.9, 0), 1.3, 0.6, { color = hex("E23B4E") })
end
function Decor.pinetree(m, cf)
	Scenery.Plants.pine(m, cf, 0.9, false)
	for i = 0, 11 do
		local y = 4 + i * 0.85
		local r = 3.9 - i * 0.28
		part(m, { shape = "Ball", size = V(0.8, 0.8, 0.8), cf = cf * CF(math.sin(i * 2.4) * r, y, math.cos(i * 2.4) * r), color = hex(({ "FF5C6B", "FFD23F", "4DB8FF" })[i % 3 + 1]), mat = "Neon" })
	end
	part(m, { size = V(1.6, 1.6, 0.6), cf = cf * CF(0, 14.4, 0) * A(0, 0, pi / 4), color = hex("FFE27A"), mat = "Neon" })
end
function Decor.sandcastle(m, cf)
	for _, d in ipairs({ { 0, 0, 3.4, 2.2 }, { -2.4, -2, 4.4, 1.1 }, { 2.4, -2, 4.4, 1.1 }, { -2.4, 2, 4.4, 1.1 }, { 2.4, 2, 4.4, 1.1 } }) do
		disc(m, cf * CF(d[1], d[3] / 2, d[2]), d[4], d[3], { color = hex("F2D08A"), mat = "Sand", collide = true })
		disc(m, cf * CF(d[1], d[3] + 0.5, d[2]), d[4] * 0.6, 1, { color = hex("E3B566"), mat = "Sand" })
	end
	part(m, { shape = "Wedge", size = V(0.2, 1, 1.6), cf = cf * CF(0, 5.6, 0), color = hex("E8505B") })
	disc(m, cf * CF(0, 4.9, -0.8), 0.08, 2.6, { color = hex("7A5233") })
end
function Decor.pumpkins(m, cf)
	for i, d in ipairs({ { 0, 0, 4 }, { 3, -1, 2.6 }, { -2.8, -1.2, 3 } }) do
		for k = -1, 1 do part(m, { shape = "Ellipsoid", size = V(d[3] * 0.6, d[3] * 0.85, d[3]), cf = cf * CF(d[1] + k * d[3] * 0.24, d[3] * 0.4, d[2]), color = hex(if k == 0 then "FF8A2E" else "F2711C") }) end
		disc(m, cf * CF(d[1], d[3] * 0.9, d[2]), 0.22, 0.9, { color = hex("4F7A2B") })
		if i == 1 then for _, s in ipairs({ -1, 1 }) do part(m, { size = V(0.7, 0.7, 0.4), cf = cf * CF(s * 0.8, 2, -1.9) * A(0, 0, pi / 4), color = hex("FFE27A"), mat = "Neon" }) end end
	end
end
function Decor.eggs(m, cf)
	for i, d in ipairs({ { 0, 0, 5, "FFC4E1" }, { 2.9, -1, 3.4, "9BE8FF" }, { -2.7, -1, 3.8, "FFF0A0" } }) do
		part(m, { shape = "Ellipsoid", size = V(d[3] * 0.76, d[3], d[3] * 0.76), cf = cf * CF(d[1], d[3] * 0.44, d[2]), color = hex(d[4]) })
		disc(m, cf * CF(d[1], d[3] * 0.5, d[2]), d[3] * 0.385, 0.4, { color = Color3.new(1, 1, 1) })
	end
end
Plots.DecorSpots = { V(-27, 0, -33), V(-15, 0, -33), V(15, 0, -33), V(27, 0, -33) }

-- info = { name, userId, level, theme, slots, decor, likes, vip } or nil for an empty plot
function Plots.build(parent, index: number, info)
	local old = parent:FindFirstChild("Plot" .. index)
	if old then old:Destroy() end
	local m = Instance.new("Model")
	m.Name = "Plot" .. index
	local cf = BaseLayout.plot(index)
	local theme = Bases.Themes[info and info.theme or "marble"]
	local floorC, wallC, trimC, mat = theme.floor, theme.wall, theme.trim, theme.mat
	if not info then
		part(m, { size = V(62, 1, 52), cf = cf * CF(0, 0.5, 0), color = hex("D8CFB8"), mat = "Marble", collide = true })
		Scenery.sign(m, cf * CF(0, 6, -24), "🏠 Empty base", hex("6B6480"), 18, 5)
		m:SetAttribute("OwnerId", 0)
		m.Parent = parent
		return m
	end

	local floors = math.max(Bases.Levels[info.level].floors, math.ceil(info.slots / #BaseLayout.SlotOffsets))
	for f = 0, floors - 1 do
		local y = f * FH
		if f == 0 then
			part(m, { size = V(64, 1.2, 54), cf = cf * CF(0, 0.4, 0), color = floorC, mat = mat, collide = true, shadow = true })
		else
			-- slab with a stair opening on the right-hand side
			part(m, { size = V(52, 1.2, 54), cf = cf * CF(-6, y + 0.4, 0), color = floorC, mat = mat, collide = true, shadow = true })
			part(m, { size = V(12, 1.2, 28), cf = cf * CF(26, y + 0.4, -13), color = floorC, mat = mat, collide = true, shadow = true })
			for _, x in ipairs({ -30.5, 30.5 }) do
				for _, z in ipairs({ -25.5, 25.5 }) do disc(m, cf * CF(x, y - FH / 2, z), 1.1, FH, { color = trimC, mat = "Marble", collide = true, shadow = true }) end
			end
		end
		part(m, { size = V(64, 0.6, 0.8), cf = cf * CF(0, y + 0.6, -27), color = trimC, mat = "Neon" })
		-- low walls so the gods stay visible from outside
		part(m, { size = V(64, 5, 1), cf = cf * CF(0, y + 3.4, 26.6), color = wallC, mat = mat, collide = true, shadow = true })
		for _, s in ipairs({ -1, 1 }) do
			part(m, { size = V(1, 3, 54), cf = cf * CF(s * 31.6, y + 2.4, 0), color = wallC, mat = mat, collide = true })
			part(m, { size = V(1.3, 0.5, 54), cf = cf * CF(s * 31.6, y + 4.1, 0), color = trimC, mat = "SmoothPlastic" })
		end
		if f > 0 then
			for _, x in ipairs({ -1, 1 }) do part(m, { size = V(30, 2.4, 0.8), cf = cf * CF(x * 17, y + 2.2, -26.6), color = wallC, mat = mat, collide = true }) end
			part(m, { size = V(0.6, 3, 26), cf = cf * CF(20.3, y + 2.5, 14), color = trimC, mat = "SmoothPlastic", collide = true })
		end
		if f < floors - 1 then
			for i = 0, 11 do
				part(m, { size = V(10, FH / 12 + 0.05, 2.4), cf = cf * CF(25.6, y + 1 + (i + 0.5) * FH / 12, 25 - i * 2.15), color = if i % 2 == 0 then floorC else trimC, mat = mat, collide = true })
			end
		end
	end
	for slot = 1, info.slots do
		local top = BaseLayout.slot(index, slot)
		disc(m, top * CF(0, -1, 0), 2.2, 2, { color = wallC, mat = mat, collide = true })
		disc(m, top * CF(0, -0.12, 0), 2.5, 0.35, { color = trimC, mat = "Neon", name = "PedestalRing" })
	end

	-- sign and console
	Scenery.sign(m, cf * CF(0, 13.4, -27), (if info.vip then "👑 " else "") .. info.name .. "'s Temple", trimC:Lerp(Color3.new(), 0.45), 30, 5)
	for _, s in ipairs({ -1, 1 }) do disc(m, cf * CF(s * 14, 6, -27), 0.8, 12, { color = trimC, mat = "SmoothPlastic", collide = true }) end
	local console = part(m, { size = V(3, 4, 1.4), cf = cf * CF(9, 3, -29) * A(rad(-14), 0, 0), color = hex("2B2350"), collide = true, name = "Console" })
	part(m, { size = V(2.4, 2.4, 0.2), cf = cf * CF(9, 3.4, -29.7) * A(rad(-14), 0, 0), color = hex("7DF9FF"), mat = "Neon" })
	Scenery.prompt(console, "Manage base", info.name .. "'s Temple", { Panel = "Base", OwnerId = info.userId })
	local heart = part(m, { shape = "Ball", size = V(2.2, 2.2, 2.2), cf = cf * CF(-9, 4.4, -29), color = hex("FF5C8A"), mat = "Neon", name = "LikeOrb" })
	disc(m, cf * CF(-9, 1.7, -29), 0.7, 3.4, { color = trimC, mat = "SmoothPlastic", collide = true })
	Scenery.prompt(heart, "Like", "❤️ " .. tostring(info.likes) .. " likes", { Like = info.userId })

	for i, spot in ipairs(Plots.DecorSpots) do
		local id = info.decor[tostring(i)]
		if id and Decor[id] then Decor[id](m, cf * CF(spot)) end
	end
	m:SetAttribute("OwnerId", info.userId)
	m.Parent = parent
	return m
end

return Plots
