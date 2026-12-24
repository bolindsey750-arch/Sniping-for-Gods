--!nonstrict
-- Landmarks and decoration for every zone. Everything is made of parts, so nothing needs uploading.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PartKit = require(Shared.PartKit)
local Heightmap = require(Shared.Heightmap)
local GodForge = require(Shared.GodForge)
local Zones = require(Shared.Config.Zones)
local Quests = require(Shared.Config.Quests)

local Scenery = {}
local V, CF, A, rad, pi = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi
local hex = Color3.fromHex
local part, disc = PartKit.part, PartKit.disc
local rng = Random.new(41)
local WHITE, GOLD, DARK = Color3.new(1, 1, 1), hex("FFC93C"), hex("1C1626")
local H = Heightmap.height

local island, zoneFolders
local function model(name, zone)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = if zone then zoneFolders[zone] else island
	return m
end
local function ground(x, z, dy) return CF(x, H(x, z) + (dy or 0), z) end

-- shared pieces -------------------------------------------------------------------------------
local function sign(parent, cf, text, color, w, h)
	local p = part(parent, { size = V(w or 14, h or 4, 0.6), cf = cf, color = color or DARK, collide = true, name = "Sign" })
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local gui = Instance.new("SurfaceGui")
		gui.Face = face
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 30
		gui.LightInfluence = 0
		gui.MaxDistance = 220
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextScaled = true
		label.Font = Enum.Font.FredokaOne
		label.TextColor3 = WHITE
		local stroke = Instance.new("UIStroke")
		stroke.Thickness = 3
		stroke.Color = Color3.fromRGB(20, 14, 30)
		stroke.Parent = label
		label.Parent = gui
		gui.Parent = p
	end
	return p
end
Scenery.sign = sign

local function prompt(parentPart, action, object, attrs)
	local p = Instance.new("ProximityPrompt")
	p.ActionText, p.ObjectText = action, object
	p.MaxActivationDistance = 12
	p.HoldDuration = 0
	p.RequiresLineOfSight = false
	p.KeyboardKeyCode = Enum.KeyCode.E
	for k, v in pairs(attrs) do p:SetAttribute(k, v) end
	p.Parent = parentPart
	return p
end
Scenery.prompt = prompt

local function npc(parent, cf, name, title, recipe, action, attrs)
	local m = GodForge.buildRecipe({ name = name, recipe = recipe, rarity = "Common" }, { still = true, detail = 2 })
	m:PivotTo(cf * CF(0, 3, 0))
	m.Parent = parent
	local root = m.PrimaryPart
	prompt(root, action, name, attrs)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(190, 54)
	bb.StudsOffset = V(0, 5.6, 0)
	bb.MaxDistance = 110
	bb.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.RichText = true
	label.Text = string.format('<font size="24">%s</font>\n<font size="16" color="#FFE27A">%s</font>', name, title)
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = WHITE
	label.TextStrokeTransparency = 0.3
	label.Parent = bb
	bb.Parent = root
	return m
end

local function pillar(parent, cf, h, r, color, mat)
	disc(parent, cf * CF(0, h / 2, 0), r, h, { color = color, mat = mat or "Marble", collide = true, shadow = true })
	part(parent, { size = V(r * 2.8, h * 0.06 + 0.4, r * 2.8), cf = cf * CF(0, h * 0.03, 0), color = color, mat = mat or "Marble", collide = true })
	part(parent, { size = V(r * 2.8, h * 0.06 + 0.4, r * 2.8), cf = cf * CF(0, h * 0.97, 0), color = color, mat = mat or "Marble" })
end

local function brazier(parent, cf, flame)
	disc(parent, cf * CF(0, 1.4, 0), 0.5, 2.8, { color = GOLD, mat = "SmoothPlastic" })
	disc(parent, cf * CF(0, 3, 0), 1.3, 0.7, { color = GOLD, mat = "SmoothPlastic" })
	local f = part(parent, { shape = "Ellipsoid", size = V(1.6, 2.8, 1.6), cf = cf * CF(0, 4.3, 0), color = flame, mat = "Neon" })
	PartKit.light(f, flame, 22, 1.4)
	PartKit.emitter(f, { texture = "rbxasset://textures/particles/fire_main.dds", color = flame, rate = 6, size = 1.8, speed = 3, spread = 12, life = 0.7 })
end

local function tower(zone, x, z, h, wood, roof)
	-- a sniper nest: ladder, deck, rails and a little roof
	local m = model("Sniper Nest", zone)
	local base = ground(x, z)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sz in ipairs({ -1, 1 }) do
			part(m, { size = V(1, h + 8, 1), cf = base * CF(sx * 5, h / 2 - 4 + 4, sz * 5), color = wood, mat = "Wood", collide = true, shadow = true })
			part(m, { size = V(0.7, 8, 0.7), cf = base * CF(sx * 5, h + 4, sz * 5), color = wood, mat = "Wood" })
		end
		part(m, { size = V(0.5, 1, 11), cf = base * CF(sx * 5.3, h + 2.4, 0), color = wood, mat = "Wood", collide = true })
	end
	part(m, { size = V(11, 1, 0.5), cf = base * CF(0, h + 2.4, -5.3), color = wood, mat = "Wood", collide = true })
	part(m, { size = V(12, 1, 12), cf = base * CF(0, h, 0), color = wood, mat = "WoodPlanks", collide = true, shadow = true })
	local truss = Instance.new("TrussPart")
	truss.Size = V(2, math.ceil((h + 2) / 2) * 2, 2)
	truss.CFrame = base * CF(0, h / 2 + 0.5, 7)
	truss.Anchored = true
	truss.Color = wood
	truss.Parent = m
	for i = 0, 2 do part(m, { size = V(14 - i * 4.4, 1.3, 14 - i * 4.4), cf = base * CF(0, h + 8.6 + i * 1.3, 0), color = roof, shadow = i == 0 }) end
end

-- trees and rocks ---------------------------------------------------------------------------------
local Plants = {}
function Plants.palm(m, cf, k)
	local top = cf
	for i = 0, 4 do
		top = top * CF(0, 2.6 * k, 0) * A(rad(5), 0, rad(3))
		disc(m, top * CF(0, -1.3 * k, 0), (0.85 - i * 0.08) * k, 2.9 * k, { color = if i % 2 == 0 then hex("A9764A") else hex("98683F"), mat = "Wood", collide = i < 3, shadow = true })
	end
	for i = 0, 6 do
		local leaf = part(m, { shape = "Ellipsoid", size = V(2 * k, 0.5 * k, 8 * k), cf = top * A(0, i / 7 * 2 * pi, 0) * A(rad(-20), 0, 0) * CF(0, -0.4 * k, -3.4 * k), color = if i % 2 == 0 then hex("4FBF4A") else hex("6FD65A"), shadow = i % 2 == 0, name = "Leaf" })
		leaf:SetAttribute("Leaf", true)
	end
	for i = 0, 2 do part(m, { shape = "Ball", size = V(1, 1, 1) * k, cf = top * CF(math.sin(i * 2.1) * 0.8 * k, -0.6 * k, math.cos(i * 2.1) * 0.8 * k), color = hex("7A4E2B") }) end
end
function Plants.round(m, cf, k)
	disc(m, cf * CF(0, 3 * k, 0), 0.9 * k, 7 * k, { color = hex("7A5233"), mat = "Wood", collide = true, shadow = true })
	for i, d in ipairs({ { 0, 8.4, 0, 8 }, { 2.4, 7, 1.2, 5.6 }, { -2.2, 7.3, -1.4, 5.8 }, { 0.3, 11, 0.3, 5.4 } }) do
		local leaf = part(m, { shape = "Ellipsoid", size = V(d[4], d[4] * 0.86, d[4]) * k, cf = cf * CF(d[1] * k, d[2] * k, d[3] * k), color = if i % 2 == 0 then hex("59B546") else hex("73CC55"), shadow = i == 1, name = "Leaf" })
		leaf:SetAttribute("Leaf", true)
	end
end
function Plants.pine(m, cf, k, snow)
	disc(m, cf * CF(0, 1.8 * k, 0), 0.8 * k, 4.4 * k, { color = hex("5E4630"), mat = "Wood", collide = true })
	for i = 0, 3 do
		local r = (4.6 - i * 1.05) * k
		part(m, { shape = "Ellipsoid", size = V(r * 2, 4.4 * k, r * 2), cf = cf * CF(0, (4.8 + i * 2.6) * k, 0), color = hex("2F7F67"), shadow = i == 0 })
		if snow then part(m, { shape = "Ellipsoid", size = V(r * 1.7, 2.6 * k, r * 1.7), cf = cf * CF(0, (5.9 + i * 2.6) * k, 0), color = hex("F3FBFF") }) end
	end
end
function Plants.dead(m, cf, k)
	local c = hex("2A1E33")
	disc(m, cf * CF(0, 4 * k, 0) * A(0, 0, rad(6)), 0.8 * k, 9 * k, { color = c, mat = "Wood", collide = true, shadow = true })
	for i = 0, 4 do
		local a = i * 1.35
		disc(m, cf * CF(0, (5 + i * 0.9) * k, 0) * A(0, a, rad(52)) * CF(0, 2.1 * k, 0), 0.32 * k, 4.6 * k, { color = c, mat = "Wood" })
	end
	part(m, { shape = "Ball", size = V(0.9, 0.9, 0.9), cf = cf * CF(1.6 * k, 7.4 * k, 1), color = hex("9C5BFF"), mat = "Neon" })
end
function Plants.cactus(m, cf, k)
	local c = hex("5DA651")
	part(m, { shape = "Ellipsoid", size = V(2.4, 11, 2.4) * k, cf = cf * CF(0, 4 * k, 0), color = c, collide = true, shadow = true })
	for _, s in ipairs({ -1, 1 }) do
		part(m, { shape = "Ellipsoid", size = V(3.4, 1.5, 1.5) * k, cf = cf * CF(s * 1.7 * k, (3.6 + s * 0.6) * k, 0), color = c })
		part(m, { shape = "Ellipsoid", size = V(1.5, 4, 1.5) * k, cf = cf * CF(s * 3 * k, (5 + s * 0.6) * k, 0), color = c })
	end
	part(m, { shape = "Ball", size = V(1.1, 1.1, 1.1) * k, cf = cf * CF(0, 9.6 * k, 0), color = hex("FF7AB8") })
end
function Plants.rock(m, cf, k, color)
	color = color or hex("9A938C")
	part(m, { shape = "Ellipsoid", size = V(5, 3.6, 4.4) * k, cf = cf * CF(0, 0.6 * k, 0) * A(0.2, 0.4, 0.1), color = color, mat = "Slate", collide = true, shadow = true })
	part(m, { shape = "Ellipsoid", size = V(3, 2.6, 3) * k, cf = cf * CF(2.2 * k, 0.3 * k, 1 * k), color = color:Lerp(Color3.new(0, 0, 0), 0.1), mat = "Slate" })
end
function Plants.crystal(m, cf, k, color)
	for i = 0, 3 do
		part(m, { size = V(1.3, 6 - i, 1.3) * k, cf = cf * A(0, i * 1.7, 0) * A(rad(6 + i * 9), 0, 0) * CF(0, (2.4 - i * 0.4) * k, 0), color = color, mat = if i % 2 == 0 then "Neon" else "Glass", alpha = if i % 2 == 0 then 0.1 else 0.25, collide = i == 0 })
	end
end
function Plants.flowers(m, cf)
	local cols = { hex("FF7AB8"), hex("FFE27A"), WHITE, hex("9C8CFF") }
	for i = 0, 3 do
		part(m, { shape = "Ellipsoid", size = V(1, 0.6, 1), cf = cf * CF(math.sin(i * 1.9) * 1.7, 0.7, math.cos(i * 1.9) * 1.7), color = cols[(i + rng:NextInteger(0, 3)) % 4 + 1] })
	end
end
function Plants.bush(m, cf, k, leaf)
	leaf = leaf or hex("4EAE45")
	for i, d in ipairs({ { 0, 1.6, 0, 4.2 }, { 1.5, 1.3, 0.6, 3.1 }, { -1.4, 1.2, -0.5, 3 }, { 0.2, 2.4, -1.1, 2.6 } }) do
		local foliage = part(m, { shape = "Ellipsoid", size = V(d[4], d[4] * 0.72, d[4]) * k, cf = cf * CF(d[1] * k, d[2] * k, d[3] * k), color = if i % 2 == 0 then leaf else leaf:Lerp(WHITE, 0.16), shadow = i == 1, name = "Leaf" })
		foliage:SetAttribute("Leaf", true)
	end
end
function Plants.fern(m, cf, k)
	for i = 0, 5 do
		local leaf = part(m, { shape = "Ellipsoid", size = V(0.45, 0.18, 3.4) * k, cf = cf * A(0, i / 6 * 2 * pi, 0) * A(rad(-28), 0, 0) * CF(0, 0.9 * k, -1.3 * k), color = if i % 2 == 0 then hex("3F9A45") else hex("67C85A"), name = "Leaf" })
		leaf:SetAttribute("Leaf", true)
	end
end
function Plants.reed(m, cf, k)
	for i = 0, 4 do
		disc(m, cf * CF(math.sin(i * 1.7) * 0.7 * k, 2.4 * k, math.cos(i * 1.7) * 0.7 * k) * A(rad(6), i, rad(-4)), 0.12 * k, 4.8 * k, { color = hex("7CB342") })
	end
end
function Plants.mushroom(m, cf, k)
	disc(m, cf * CF(0, 0.9 * k, 0), 0.28 * k, 1.8 * k, { color = hex("F3E6C8") })
	part(m, { shape = "Ellipsoid", size = V(2.2, 1.1, 2.2) * k, cf = cf * CF(0, 1.9 * k, 0), color = hex("E85D4C"), shadow = true })
	part(m, { shape = "Ball", size = V(0.35, 0.35, 0.35) * k, cf = cf * CF(0.4 * k, 2.2 * k, 0.3 * k), color = WHITE })
end
function Plants.tuft(m, cf, k)
	for i = 0, 4 do
		part(m, { shape = "Ellipsoid", size = V(0.28, 1.6, 0.18) * k, cf = cf * CF(math.sin(i * 1.4) * 0.45 * k, 0.8 * k, math.cos(i * 1.4) * 0.45 * k) * A(rad(8), i, 0), color = if i % 2 == 0 then hex("5CB84A") else hex("7ED15C") })
	end
end
function Plants.driftwood(m, cf, k)
	part(m, { size = V(6.4, 0.9, 1.3) * k, cf = cf * CF(0, 0.5 * k, 0) * A(0, 0.4, rad(8)), color = hex("8A6844"), mat = "Wood", collide = true, shadow = true })
	part(m, { size = V(2.2, 0.7, 0.8) * k, cf = cf * CF(1.6 * k, 0.9 * k, 0.4 * k) * A(0.3, 0.8, 0.2), color = hex("7A5233"), mat = "Wood" })
end
Scenery.Plants = Plants

local function lantern(parent, cf, color)
	disc(parent, cf * CF(0, 3.2, 0), 0.18, 6.4, { color = hex("5B4632"), mat = "Wood", collide = true })
	local lamp = part(parent, { shape = "Ellipsoid", size = V(1.3, 1.6, 1.3), cf = cf * CF(0, 6.6, 0), color = color, mat = "Neon" })
	PartKit.light(lamp, color, 16, 1.1)
end

-- points of interest kept clear of scattered foliage
local POI_CLEAR = {
	{ 100, 820, 22 }, { -118, 742, 16 }, { 158, 748, 16 },
	{ 230, 80, 20 }, { -188, 136, 16 }, { 200, 250, 18 },
	{ 420, 400, 26 }, { 760, 400, 24 }, { 486, 412, 14 },
	{ 560, -220, 16 }, { 660, -380, 32 }, { 660, -240, 14 },
	{ -542, -176, 16 }, { -520, -120, 16 }, { -648, -158, 14 },
	{ 180, -320, 24 }, { -180, -300, 16 },
}
local function nearPoi(x, z)
	for _, p in ipairs(POI_CLEAR) do
		local dx, dz = x - p[1], z - p[2]
		if dx * dx + dz * dz < p[3] * p[3] then return true end
	end
	return false
end

-- scatter `n` things in a ring, skipping paths, water and steep places
local function scatter(zone, name, cx, cz, r0, r1, n, fn, keepOut)
	local group, inGroup = nil, 0
	for _ = 1, n do
		for _ = 1, 8 do
			local a, r = rng:NextNumber(0, 2 * pi), math.sqrt(rng:NextNumber(r0 * r0, r1 * r1))
			local x, z = cx + math.sin(a) * r, cz + math.cos(a) * r
			local h = H(x, z)
			local ok = h > 3 and Heightmap.pathDistance(x, z) > 14 and math.abs(H(x + 4, z) - h) < 4 and math.abs(H(x, z + 4) - h) < 4
			ok = ok and not (math.abs(x) < 128 and z > -150 and z < 480) -- plaza and bases
			ok = ok and not nearPoi(x, z)
			if ok and (not keepOut or not keepOut(x, z, h)) then
				if not group or inGroup >= 6 then
					group = model(name, zone)
					inGroup = 0
				end
				inGroup += 1
				fn(group, CF(x, h - 0.3, z) * A(0, rng:NextNumber(0, 6.28), 0), rng:NextNumber(0.8, 1.35))
				break
			end
		end
	end
end

-- ZONES ------------------------------------------------------------------------------------------------
local function buildBeach()
	local zone = "beach"
	-- pier
	local m = model("Pier", zone)
	for i = 0, 13 do
		part(m, { size = V(16, 1, 9.6), cf = CF(-60, 5, 800 + i * 10), color = if i % 2 == 0 then hex("C49A6C") else hex("B58A5C"), mat = "WoodPlanks", collide = true, shadow = true })
		if i % 2 == 0 then
			for _, s in ipairs({ -1, 1 }) do disc(m, CF(-60 + s * 7, -4, 800 + i * 10), 0.8, 22, { color = hex("7A5233"), mat = "Wood", collide = true }) end
		end
	end
	part(m, { size = V(34, 1, 26), cf = CF(-60, 5, 950), color = hex("C49A6C"), mat = "WoodPlanks", collide = true, shadow = true })
	for _, s in ipairs({ -1, 1 }) do brazier(m, CF(-60 + s * 14, 5.5, 960), hex("FFB14A")) end
	Scenery.relic(zone, CF(-60, 1.6, 958), hex("7DF9FF"))
	part(m, { size = V(10, 0.8, 8), cf = CF(-60, 0.4, 960), color = hex("7A5233"), mat = "Wood", collide = true }) -- little raft under the pier

	-- lighthouse
	m = model("Lighthouse", zone)
	local b = ground(205, 770)
	for i = 0, 6 do disc(m, b * CF(0, 5 + i * 9, 0), 9 - i * 0.7, 9.2, { color = if i % 2 == 0 then WHITE else hex("E8505B"), collide = true, shadow = true }) end
	disc(m, b * CF(0, 64, 0), 7, 1.4, { color = hex("3B4252"), collide = true })
	disc(m, b * CF(0, 68.5, 0), 3.6, 8, { color = hex("FFF3B0"), mat = "Neon" })
	for i = 0, 2 do disc(m, b * CF(0, 73.5 + i * 1.6, 0), 5.4 - i * 1.7, 1.7, { color = hex("E8505B") }) end
	local lamp = part(m, { size = V(1, 1, 1), cf = b * CF(0, 68, 0), alpha = 1 })
	PartKit.light(lamp, hex("FFF3B0"), 60, 2)

	-- giant shell statue
	m = model("Great Conch", zone)
	b = ground(-190, 720)
	for i = 0, 7 do part(m, { shape = "Ellipsoid", size = V(26 - i * 3, 8, 26 - i * 3), cf = b * CF(i * 0.7, 3 + i * 4.4, 0) * A(rad(10), 0, rad(-9)), color = if i % 2 == 0 then hex("FFD9C7") else hex("FF9E8A"), collide = i < 4, shadow = true }) end

	-- umbrellas and towels
	for i = 0, 8 do
		local x, z = -150 + i * 36 + (if i > 3 then 34 else 0), 792 + (i % 3) * 14
		m = model("Umbrella", zone)
		b = ground(x, z)
		disc(m, b * CF(0, 5, 0) * A(0, 0, rad(7)), 0.3, 11, { color = WHITE })
		local cols = { hex("FF5C6B"), hex("FFD23F"), hex("4DB8FF") }
		for k = 0, 2 do disc(m, b * CF(-1.2 - k * 0.1, 10.4 + k * 0.75, 0) * A(0, 0, rad(7)), 6.4 - k * 2, 0.8, { color = if k % 2 == 0 then cols[i % 3 + 1] else WHITE, shadow = k == 0 }) end
		part(m, { size = V(5, 0.3, 9), cf = b * CF(6, 0.3, 0), color = cols[(i + 1) % 3 + 1], mat = "Fabric" })
	end
	-- boats
	for i, d in ipairs({ { -95, 905, 0.4 }, { -22, 920, -0.5 }, { 110, 900, 1 } }) do
		m = model("Boat", zone)
		b = CF(d[1], 0.6, d[2]) * A(0, d[3], 0)
		part(m, { shape = "Ellipsoid", size = V(9, 6, 22), cf = b, color = ({ hex("E8505B"), hex("2F80ED"), hex("F2C94C") })[i], collide = true, shadow = true })
		part(m, { size = V(6, 1, 15), cf = b * CF(0, 2.4, 0), color = hex("C49A6C"), mat = "WoodPlanks", collide = true })
		disc(m, b * CF(0, 11, -2), 0.4, 18, { color = hex("7A5233"), mat = "Wood" })
		part(m, { shape = "Wedge", size = V(0.4, 13, 9), cf = b * CF(0, 12, 3.5) * A(0, pi, 0), color = WHITE, mat = "Fabric" })
	end
	scatter(zone, "Palms", 0, 720, 60, 260, 58, Plants.palm, function(x, z) return z > 815 or (math.abs(x) < 46 and z > 600) end)
	scatter(zone, "Rocks", 0, 740, 120, 280, 18, function(g, cf, k) Plants.rock(g, cf, k * 0.9, hex("C9B79A")) end)
	scatter(zone, "Beach Bushes", 0, 720, 70, 250, 16, function(g, cf, k) Plants.bush(g, cf, k * 0.85, hex("5FBF55")) end, function(x, z) return z > 800 or (math.abs(x) < 50 and z > 620) end)
	scatter(zone, "Dune Grass", 0, 760, 90, 250, 18, Plants.tuft, function(_, z) return z > 830 end)
	scatter(zone, "Driftwood", 0, 860, 80, 180, 8, Plants.driftwood, function(_, z) return z < 820 end)
	tower(zone, -118, 690, 24, hex("B58A5C"), hex("E8505B"))
	tower(zone, 128, 700, 24, hex("B58A5C"), hex("2F80ED"))

	-- spawn platform and guide
	m = model("Spawn", zone)
	b = ground(0, 705)
	disc(m, b * CF(0, 0.2, 0), 17, 1.6, { color = hex("F3EFE6"), mat = "Marble", collide = true, shadow = true })
	disc(m, b * CF(0, 0.45, 0), 13.5, 1.3, { color = hex("FFD98A"), mat = "Marble", collide = true })
	disc(m, b * CF(0, 0.6, 0), 4, 1.2, { color = GOLD, mat = "Neon", collide = true })
	local spawn = Instance.new("SpawnLocation")
	spawn.Size = V(16, 1, 16)
	spawn.CFrame = b * CF(0, 0.8, 0)
	spawn.Transparency = 1
	spawn.Anchored = true
	spawn.CanCollide = false
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Parent = m
	for i = 0, 5 do pillar(m, b * A(0, i / 6 * 2 * pi + 0.52, 0) * CF(0, 0, 15.5), 11, 0.9, WHITE) end

	npc(m, ground(-14, 684, 0.6) * A(0, rad(205), 0), "Chiron", "Your guide", { skin = "D9A878", main = "6B4A2B", trim = "8BC34A", glow = "FFE79A", hair = "E9E2D0", hs = "long", beard = "long", body = "beast", crown = "laurel", r = "bow" }, "Talk", { Panel = "Help" })
	sign(m, ground(18, 686, 6) * A(0, rad(200), 0), "🎯 SHOOT GODS\n👑 FILL YOUR BASE\n💎 GET STRONGER", hex("2B2350"), 16, 9)
	for _, x in ipairs({ -7, 7 }) do disc(m, ground(18, 686, 1) * A(0, rad(200), 0) * CF(x, 0, 0), 0.5, 10, { color = hex("7A5233"), mat = "Wood" }) end

	-- first shops
	local function stall(x, z, rot, name, title, color, recipe, action, attrs)
		local s = model(name, zone)
		local c = ground(x, z) * A(0, rad(rot), 0)
		part(s, { size = V(16, 1, 12), cf = c * CF(0, 0.2, 0), color = hex("C49A6C"), mat = "WoodPlanks", collide = true, shadow = true })
		part(s, { size = V(16, 3.4, 2), cf = c * CF(0, 2.2, -5), color = hex("A9764A"), mat = "Wood", collide = true })
		for _, sx in ipairs({ -1, 1 }) do for _, sz in ipairs({ -1, 1 }) do disc(s, c * CF(sx * 7.4, 6, sz * 5.4), 0.4, 11, { color = hex("7A5233"), mat = "Wood", collide = true }) end end
		for i = -4, 4 do part(s, { size = V(1.95, 0.6, 15), cf = c * CF(i * 1.95, 12 - math.abs(i) * 0.12, 0) * A(rad(-8), 0, 0), color = if i % 2 == 0 then color else WHITE, mat = "Fabric", shadow = true }) end
		sign(s, c * CF(0, 14.6, -6.4), title, color:Lerp(Color3.new(0, 0, 0), 0.35), 15, 3.6)
		npc(s, c * CF(0, 0.7, 0.5), name, "Tap to open", recipe, action, attrs)
	end
	stall(56, 668, 155, "Remy the Gunsmith", "🎯 SNIPER SHOP", hex("E8505B"), { skin = "E3AE80", main = "5B3A29", trim = "F2C14E", glow = "FFB14A", hair = "2A1A12", hs = "short", beard = "long", body = "beast", crown = "goggles", r = "hammer" }, "Shop", { Panel = "Shop" })
	stall(-56, 668, 205, "Fortuna", "🍀 UPGRADES", hex("3DB86B"), { skin = "F2C9A1", main = "2FA84F", trim = "FFD45E", glow = "9CFF7A", hair = "E07B39", hs = "long", body = "dress", crown = "ivy", r = "goblet", halo = "ring" }, "Upgrade", { Panel = "Upgrades" })
	Scenery.board(zone, ground(-30, 636, 10) * A(0, rad(195), 0), "glory", "💎 MOST GLORY")
	Scenery.board(zone, ground(30, 636, 10) * A(0, rad(165), 0), "captures", "👑 MOST CAPTURES")
end

local function buildPlaza()
	local m = model("Trading Plaza")
	local c = CF(0, 19, -60)
	disc(m, c * CF(0, -0.4, 0), 66, 1.6, { color = hex("E9E1CF"), mat = "Marble", collide = true })
	disc(m, c * CF(0, -0.25, 0), 58, 1.6, { color = hex("CFE3F2"), mat = "Marble", collide = true })
	disc(m, c * CF(0, -0.1, 0), 22, 1.6, { color = hex("F7D98B"), mat = "Marble", collide = true })
	-- fountain with a golden sniper pointing at the sky
	disc(m, c * CF(0, 1, 0), 14, 3, { color = WHITE, mat = "Marble", collide = true, shadow = true })
	disc(m, c * CF(0, 1.4, 0), 12.6, 2.6, { color = hex("5AD1F2"), mat = "Glass", alpha = 0.15 })
	disc(m, c * CF(0, 5, 0), 3.4, 9, { color = WHITE, mat = "Marble", collide = true, shadow = true })
	disc(m, c * CF(0, 9.6, 0), 6.5, 1.2, { color = WHITE, mat = "Marble", collide = true })
	local g = c * CF(0, 21, 0) * A(rad(38), 0, 0)
	disc(m, g * CF(0, 4, 0), 0.9, 22, { color = GOLD, mat = "SmoothPlastic", shadow = true })
	disc(m, g * CF(0, -4, 0), 1.5, 8, { color = GOLD, mat = "SmoothPlastic", shadow = true })
	part(m, { size = V(2.4, 6, 4), cf = g * CF(0, -9, 0.8), color = hex("D99A1C"), mat = "SmoothPlastic", shadow = true })
	disc(m, g * CF(0, -2, -2.6), 0.9, 6, { color = hex("D99A1C"), mat = "SmoothPlastic" })
	disc(m, g * CF(0, 1.1, -2.6), 0.95, 0.3, { color = hex("7DF9FF"), mat = "Neon" })
	local spray = part(m, { size = V(1, 1, 1), cf = c * CF(0, 11, 0), alpha = 1 })
	PartKit.emitter(spray, { color = hex("BFF3FF"), rate = 30, size = 0.8, speed = 9, spread = 35, life = 1.1, accel = V(0, -22, 0), glow = 0.3 })

	-- portals: one per zone in a half circle behind the fountain
	for i, id in ipairs(Zones.Order) do
		local z = Zones.Info[id]
		local a = rad(-75 + (i - 1) * 30)
		local pcf = c * A(0, a, 0) * CF(0, 0.7, -50)
		local pm = model("Portal " .. z.name)
		for _, s in ipairs({ -1, 1 }) do disc(pm, pcf * CF(s * 6, 6.5, 0), 1.1, 13, { color = WHITE, mat = "Marble", collide = true, shadow = true }) end
		part(pm, { size = V(16, 2, 3), cf = pcf * CF(0, 13.6, 0), color = WHITE, mat = "Marble", shadow = true })
		local sheet = part(pm, { size = V(10.5, 12, 0.5), cf = pcf * CF(0, 6.6, 0), color = z.color, mat = "Neon", alpha = 0.35, name = "PortalSheet" })
		PartKit.emitter(sheet, { color = z.color, rate = 6, size = 0.8, speed = 1, life = 1.4 })
		PartKit.light(sheet, z.color, 14, 1)
		sign(pm, pcf * CF(0, 17, 0), z.icon .. " " .. z.name, z.color:Lerp(Color3.new(0, 0, 0), 0.45), 17, 3.4)
		prompt(sheet, "Travel", z.name, { Travel = id })
	end

	-- trading tables
	for i = 0, 5 do
		local a = rad(125 + i * 22)
		local tcf = c * A(0, a, 0) * CF(0, 0.7, -38)
		disc(m, tcf * CF(0, 2.6, 0), 3.4, 0.6, { color = hex("C49A6C"), mat = "WoodPlanks", collide = true, shadow = true })
		disc(m, tcf * CF(0, 1.2, 0), 0.7, 2.6, { color = hex("7A5233"), mat = "Wood", collide = true })
		for _, s in ipairs({ -1, 1 }) do disc(m, tcf * CF(s * 5.4, 1, 0), 1.3, 2, { color = hex("E8505B"), collide = true }) end
		part(m, { shape = "Ellipsoid", size = V(9, 2.4, 9), cf = tcf * CF(0, 11, 0), color = if i % 2 == 0 then hex("E8505B") else hex("2F80ED"), shadow = true })
		disc(m, tcf * CF(0, 7, 0), 0.25, 8, { color = WHITE })
	end
	npc(m, c * CF(40, 0.7, 16) * A(0, rad(70), 0), "Merc the Broker", "Trading plaza", { skin = "F0C09A", main = "4DA8DA", trim = "FFE08A", glow = "BFF0FF", hair = "9A6A3A", hs = "short", body = "robe", crown = "winged", r = "scales" }, "Trade", { Panel = "Trade" })
	npc(m, c * CF(-40, 0.7, 16) * A(0, rad(-70), 0), "Oracle Pythia", "Quests", { skin = "E8C7A8", main = "7B4FC9", trim = "FFD45E", glow = "C9A6FF", hair = "3A1F5C", hs = "long", body = "robe", crown = "hood", r = "moonorb" }, "Quests", { Panel = "Quests" })
	npc(m, c * CF(-30, 0.7, 34) * A(0, rad(-30), 0), "Hebe", "Events", { skin = "F7D3BC", main = "FF8FA3", trim = "FFE27A", glow = "FFD6EA", hair = "F2B84B", hs = "bun", body = "dress", crown = "flowers", r = "goblet" }, "Event", { Panel = "Event" })

	-- ascension altar
	m = model("Ascension Altar")
	local b = c * CF(32, 0.6, 34) * A(0, rad(30), 0)
	for i = 0, 2 do disc(m, b * CF(0, 0.4 + i * 0.8, 0), 8 - i * 2, 0.9, { color = if i == 1 then GOLD else WHITE, mat = "Marble", collide = true }) end
	local star = part(m, { size = V(3, 3, 3), cf = b * CF(0, 7, 0) * A(0.8, 0.8, 0), color = hex("FFF27A"), mat = "Neon" })
	PartKit.light(star, hex("FFF27A"), 24, 1.6)
	PartKit.emitter(star, { color = hex("FFF27A"), rate = 10, size = 0.8, speed = 3, life = 1.2 })
	prompt(star, "Ascend", "Ascension Altar", { Panel = "Rebirth" })
	Scenery.board(nil, c * CF(0, 9, 52) * A(0, 0, 0), "rebirths", "⭐ MOST ASCENSIONS")
end

local function buildDesert()
	local zone = "desert"
	local function pyramid(x, z, w, layers, gold)
		local m = model("Pyramid", zone)
		local b = CF(x, H(x, z) - 2, z)
		local step = w / 2 / layers
		for i = 0, layers - 1 do
			local s = w - i * step * 2
			part(m, { size = V(s, step * 1.24 + 0.1, s), cf = b * CF(0, (i + 0.5) * step * 1.24, 0), color = if i % 2 == 0 then hex("E3B566") else hex("D9A652"), mat = "Sandstone", collide = true, shadow = true })
		end
		part(m, { size = V(step * 1.5, step * 1.5, step * 1.5), cf = b * CF(0, layers * step * 1.24 + step * 0.5, 0) * A(0, pi / 4, 0), color = GOLD, mat = "Neon" })
		if gold then
			part(m, { size = V(14, 18, 6), cf = b * CF(-w / 2 + 2, 9, 0) * A(0, pi / 2, 0), color = hex("C98F3E"), mat = "Sandstone", collide = true, shadow = true })
			part(m, { size = V(8, 12, 1), cf = b * CF(-w / 2 - 1.2, 7, 0) * A(0, pi / 2, 0), color = DARK })
			for _, s in ipairs({ -1, 1 }) do brazier(m, b * CF(-w / 2 - 8, 1.8, s * 10), hex("FFB14A")) end
		end
	end
	pyramid(655, 345, 150, 13, true)
	pyramid(560, 470, 72, 9)
	pyramid(735, 215, 64, 8)
	Scenery.relic(zone, ground(742, 345, 2), GOLD)
	for i = 0, 3 do
		for _, s in ipairs({ -1, 1 }) do
			local m = model("Obelisk", zone)
			local b = ground(450 + i * 28, 318 + s * 20 + i * 5)
			part(m, { size = V(5, 26, 5), cf = b * CF(0, 12, 0), color = hex("E8C27A"), mat = "Sandstone", collide = true, shadow = true })
			part(m, { size = V(4, 4, 4), cf = b * CF(0, 26.5, 0) * A(0, pi / 4, 0), color = GOLD, mat = "Neon" })
			part(m, { size = V(5.3, 1, 5.3), cf = b * CF(0, 6, 0), color = hex("2FA7A0"), mat = "Sandstone" })
		end
	end
	-- cat sphinx
	local m = model("Great Sphinx", zone)
	local b = ground(545, 250) * A(0, rad(70), 0)
	part(m, { size = V(20, 14, 46), cf = b * CF(0, 6, 8), color = hex("DDAE5E"), mat = "Sandstone", collide = true, shadow = true })
	for _, s in ipairs({ -1, 1 }) do part(m, { size = V(6, 5, 24), cf = b * CF(s * 7, 2, -24), color = hex("DDAE5E"), mat = "Sandstone", collide = true }) end
	part(m, { shape = "Ellipsoid", size = V(20, 20, 18), cf = b * CF(0, 22, -14), color = hex("E8BD70"), mat = "Sandstone", collide = true, shadow = true })
	for i = -2, 2 do part(m, { size = V(4.6, 22 - math.abs(i) * 3, 4), cf = b * CF(i * 5.4, 19 - math.abs(i), -8), color = if i % 2 == 0 then hex("2F7FBF") else GOLD, mat = "Sandstone" }) end
	for _, s in ipairs({ -1, 1 }) do
		part(m, { shape = "Ellipsoid", size = V(3.4, 2.2, 1.4), cf = b * CF(s * 4, 23, -22.4), color = hex("7DF9FF"), mat = "Neon" })
		part(m, { shape = "Ellipsoid", size = V(4, 8, 3), cf = b * CF(s * 6.5, 32, -13), color = hex("DDAE5E"), mat = "Sandstone" })
	end
	-- ruins
	for i = 0, 15 do
		local a = i / 16 * 2 * pi
		local x, z = 640 + math.sin(a) * 178, 330 + math.cos(a) * 178
		if H(x, z) > 6 then pillar(model("Ruin", zone), ground(x, z, -1), 9 + (i * 7 % 11), 1.8, hex("E2C48D"), "Sandstone") end
	end
	scatter(zone, "Cacti", 610, 330, 90, 240, 40, Plants.cactus, function(x, z) return math.abs(x - 655) < 92 and math.abs(z - 345) < 92 end)
	scatter(zone, "Oasis", 480, 400, 0, 46, 16, Plants.palm)
	scatter(zone, "Oasis Reeds", 480, 400, 18, 52, 10, Plants.reed)
	scatter(zone, "Rocks", 610, 330, 100, 260, 18, function(g, cf, k) Plants.rock(g, cf, k * 1.3, hex("C98F4E")) end)
	scatter(zone, "Desert Shrubs", 610, 330, 100, 250, 12, function(g, cf, k) Plants.bush(g, cf, k * 0.7, hex("C4A15A")) end, function(x, z) return math.abs(x - 655) < 92 and math.abs(z - 345) < 92 end)
	tower(zone, 470, 255, 28, hex("C98F3E"), hex("2FA7A0"))
	tower(zone, 600, 175, 28, hex("C98F3E"), hex("2FA7A0"))
end

local function buildFrozen()
	local zone = "frozen"
	local m = model("Ice Castle", zone)
	local b = CF(612, 22, -318) * A(0, rad(62), 0)
	local ICE, DEEP = hex("BFEBFF"), hex("6FB9EA")
	disc(m, b * CF(0, 1, 0), 46, 4, { color = hex("E4F7FF"), mat = "Ice", collide = true })
	part(m, { size = V(48, 34, 34), cf = b * CF(0, 19, 6), color = ICE, mat = "Ice", collide = true, shadow = true })
	part(m, { size = V(14, 18, 2), cf = b * CF(0, 11, -11.6), color = DEEP, mat = "Neon" })
	for i = -1, 1 do part(m, { shape = "Ellipsoid", size = V(5, 9, 1.4), cf = b * CF(i * 15, 27, -11.4), color = hex("FFF3B0"), mat = "Neon" }) end
	local function spire(x, z, h, r)
		disc(m, b * CF(x, h / 2 + 2, z), r, h, { color = ICE, mat = "Ice", collide = true, shadow = true })
		disc(m, b * CF(x, h + 2, z), r * 1.22, 2, { color = DEEP, mat = "Ice" })
		for i = 0, 5 do disc(m, b * CF(x, h + 4 + i * r * 0.62, z), r * (1.1 - i * 0.19), r * 0.66, { color = if i % 2 == 0 then DEEP else hex("8CCBF2"), mat = "Ice", shadow = i == 0 }) end
		part(m, { shape = "Ball", size = V(2, 2, 2), cf = b * CF(x, h + 5 + 6 * r * 0.62, z), color = WHITE, mat = "Neon" })
	end
	spire(-26, -12, 44, 7) spire(26, -12, 44, 7) spire(-26, 24, 56, 8) spire(26, 24, 56, 8) spire(0, 10, 78, 10)
	Scenery.relic(zone, b * CF(0, 4.6, 29), hex("6FE3FF"))
	for i = 0, 17 do
		local a = i / 18 * 2 * pi
		local x, z = 590 + math.sin(a) * 104, -300 + math.cos(a) * 104
		Plants.crystal(model("Ice Spikes", zone), ground(x, z, -1), 1.1 + (i % 4) * 0.35, hex("9FE6FF"))
	end
	scatter(zone, "Snowy Pines", 590, -300, 112, 285, 80, function(g, cf, k) Plants.pine(g, cf, k * 1.15, true) end, function(_, _, h) return h > 95 end)
	scatter(zone, "Frost Bushes", 590, -300, 120, 270, 14, function(g, cf, k) Plants.bush(g, cf, k * 0.75, hex("D7EEF8")) end, function(_, _, h) return h > 90 end)
	for i, d in ipairs({ { 520, -250 }, { 545, -365 }, { 500, -300 } }) do
		m = model("Igloo", zone)
		b = ground(d[1], d[2])
		part(m, { shape = "Ellipsoid", size = V(18, 18, 18), cf = b, color = hex("F0FAFF"), mat = "Ice", collide = true, shadow = true })
		disc(m, b * A(0, i * 1.4, 0) * CF(0, 2, -9) * A(pi / 2, 0, 0), 4, 7, { color = hex("D9F2FF"), mat = "Ice", collide = true })
	end
	tower(zone, 455, -215, 30, hex("7D95A8"), hex("5EA9FF"))
	tower(zone, 520, -190, 30, hex("7D95A8"), hex("5EA9FF"))
end

local function buildUnderworld()
	local zone = "underworld"
	local BONE = hex("EDE3CF")
	-- giant skull
	local m = model("Great Skull", zone)
	local b = CF(-690, 12, -262) * A(0, rad(-112), 0)
	part(m, { shape = "Ellipsoid", size = V(74, 66, 70), cf = b * CF(0, 36, 0), color = BONE, mat = "Slate", collide = true, shadow = true })
	part(m, { size = V(42, 22, 34), cf = b * CF(0, 10, -16), color = BONE, mat = "Slate", collide = true, shadow = true })
	for _, s in ipairs({ -1, 1 }) do
		part(m, { shape = "Ellipsoid", size = V(21, 22, 14), cf = b * CF(s * 15, 36, -28), color = DARK })
		local eye = part(m, { shape = "Ellipsoid", size = V(8, 9, 6), cf = b * CF(s * 15, 36, -33), color = hex("FF4D3D"), mat = "Neon" })
		PartKit.light(eye, hex("FF4D3D"), 40, 2)
	end
	part(m, { shape = "Ellipsoid", size = V(8, 11, 8), cf = b * CF(0, 24, -32), color = DARK })
	for i = -3, 3 do part(m, { size = V(4.6, 9, 3), cf = b * CF(i * 5.6, 5, -33.2), color = WHITE, mat = "Slate" }) end
	Scenery.relic(zone, b * CF(0, 4, 40), hex("FFD75E"))
	-- rib arches along the entrance path
	for i = 0, 4 do
		m = model("Rib Arch", zone)
		b = ground(-400 - i * 24, -150 - i * 9) * A(0, rad(70), 0)
		for _, s in ipairs({ -1, 1 }) do
			for k = 0, 5 do
				local t = k / 5
				part(m, { shape = "Ellipsoid", size = V(3.4 - t * 1.4, 8, 3.4 - t * 1.4), cf = b * CF(s * (15 * math.cos(t * 1.45) + 1), 20 * math.sin(t * 1.5), 0) * A(0, 0, s * (0.15 + t * 1.25)), color = BONE, mat = "Slate", collide = k < 2, shadow = k % 2 == 0 })
			end
		end
	end
	-- soul lamps and dark spikes
	for i = 0, 13 do
		local a = i / 14 * 2 * pi
		local x, z = -610 + math.sin(a) * (95 + i % 3 * 22), -230 + math.cos(a) * (95 + i % 3 * 22)
		m = model("Soul Lamp", zone)
		b = ground(x, z)
		disc(m, b * CF(0, 4, 0), 0.5, 9, { color = DARK, mat = "SmoothPlastic", collide = true })
		local col = if i % 2 == 0 then hex("6BFFCF") else hex("B45CFF")
		local soul = part(m, { shape = "Ellipsoid", size = V(2.4, 3.2, 2.4), cf = b * CF(0, 9.6, 0), color = col, mat = "Neon" })
		if i % 2 == 0 then PartKit.light(soul, col, 22, 1.3) end
		PartKit.emitter(soul, { color = col, rate = 4, size = 0.9, speed = 2, spread = 20, life = 1.6 })
	end
	scatter(zone, "Obsidian", -610, -230, 60, 185, 26, function(g, cf, k)
		for i = 0, 2 do part(g, { size = V(3, 15 - i * 4, 3) * k, cf = cf * A(0, i * 2, 0) * A(rad(10 + i * 8), 0, 0) * CF(i * 1.4, 5 - i, 0), color = hex("241830"), mat = "Glass", reflect = 0.15, collide = true, shadow = i == 0 }) end
	end, function(x, z) return math.abs(x + 690) < 52 and math.abs(z + 262) < 52 end)
	scatter(zone, "Dead Trees", -610, -230, 70, 280, 40, Plants.dead, function(x, z) return math.abs(x + 690) < 52 and math.abs(z + 262) < 52 end)
	scatter(zone, "Ash Rocks", -610, -230, 80, 250, 12, function(g, cf, k) Plants.rock(g, cf, k * 1.1, hex("3A2A44")) end, function(x, z) return math.abs(x + 690) < 52 and math.abs(z + 262) < 52 end)
	for i = 0, 7 do
		local a = i / 8 * 2 * pi + 0.3
		local x, z = -610 + math.sin(a) * 120, -230 + math.cos(a) * 120
		local ember = part(model("Embers", zone), { size = V(30, 1, 30), cf = ground(x, z, 2), alpha = 1 })
		PartKit.emitter(ember, { color = hex("FF7A3D"), color2 = hex("FF2E2E"), rate = 6, size = 0.6, speed = 5, spread = 15, life = 2.4 })
		PartKit.light(ember, hex("FF5A1F"), 38, 1.2)
	end
	tower(zone, -455, -205, 30, hex("3A2A44"), hex("B03BFF"))
	tower(zone, -520, -95, 30, hex("3A2A44"), hex("FF4D3D"))
end

local function buildOlympus()
	local zone = "olympus"
	local m = model("Temple of Olympus", zone)
	local top = H(0, -560)
	local b = CF(0, top, -565)
	for i = 0, 3 do part(m, { size = V(108 - i * 6, 2, 74 - i * 6), cf = b * CF(0, i * 2, 0), color = if i % 2 == 0 then WHITE else hex("F1E8D2"), mat = "Marble", collide = true, shadow = true }) end
	part(m, { size = V(106, 16, 72), cf = b * CF(0, -8.5, 0), color = hex("EDE3CF"), mat = "Marble", collide = true })
	local floor = b * CF(0, 7, 0)
	for i = 0, 7 do for _, s in ipairs({ -1, 1 }) do pillar(m, floor * CF(-38.5 + i * 11, 0, s * 23), 30, 2.1, WHITE) end end
	for i = 1, 3 do for _, s in ipairs({ -1, 1 }) do pillar(m, floor * CF(s * 38.5, 0, -23 + i * 11.5), 30, 2.1, WHITE) end end
	part(m, { size = V(88, 3, 56), cf = floor * CF(0, 31.5, 0), color = hex("F7F1E1"), mat = "Marble", shadow = true })
	part(m, { size = V(90, 1.4, 58), cf = floor * CF(0, 33.6, 0), color = GOLD, mat = "SmoothPlastic" })
	for _, s in ipairs({ -1, 1 }) do
		part(m, { shape = "Wedge", size = V(56, 15, 45), cf = floor * CF(s * 22.5, 41.8, 0) * A(0, -s * pi / 2, 0), color = hex("EADFC4"), mat = "Marble", shadow = true })
	end
	part(m, { size = V(5, 5, 5), cf = floor * CF(0, 51, 28) * A(0, 0, pi / 4), color = GOLD, mat = "Neon" })
	-- throne and lightning
	part(m, { size = V(14, 4, 12), cf = floor * CF(0, 1.4, -12), color = GOLD, mat = "SmoothPlastic", collide = true })
	part(m, { size = V(12, 20, 3), cf = floor * CF(0, 12, -17), color = WHITE, mat = "Marble", collide = true, shadow = true })
	for _, s in ipairs({ -1, 1 }) do part(m, { size = V(2.4, 6, 9), cf = floor * CF(s * 6, 5, -12), color = GOLD, mat = "SmoothPlastic", collide = true }) end
	for i = 0, 2 do part(m, { size = V(2.2, 8, 1.6), cf = floor * CF((i % 2) * 2.6 - 1.3, 26 + i * 6 - 4, -17) * A(0, 0, rad(if i % 2 == 0 then -28 else 28)), color = hex("FFF27A"), mat = "Neon" }) end
	local glow = part(m, { size = V(1, 1, 1), cf = floor * CF(0, 24, 0), alpha = 1 })
	PartKit.light(glow, hex("FFE79A"), 60, 2)
	Scenery.relic(zone, floor * CF(0, 2.4, -21.4), hex("FFE27A"))
	for i = 0, 7 do
		local a = i / 8 * 2 * pi + 0.39
		local x, z = math.sin(a) * 66, -560 + math.cos(a) * 66
		brazier(model("Brazier", zone), CF(x, top, z), hex("FFD45E"))
	end
	for i = 0, 15 do
		local a = i / 16 * 2 * pi
		local r, y = 118 + (i % 3) * 26, 205 - (i % 4) * 26
		local cm = model("Mountain Clouds", zone)
		for k = 0, 2 do part(cm, { shape = "Ellipsoid", size = V(52 - k * 9, 13, 32), cf = CF(math.sin(a + k * 0.16) * r, y + k * 3, -560 + math.cos(a + k * 0.16) * r), color = WHITE, alpha = 0.12 }) end
	end
	-- cloud lift: base <-> summit
	local function lift(cf, to, name)
		local lm = model("Cloud Lift", zone)
		for i = 0, 4 do part(lm, { shape = "Ellipsoid", size = V(9, 4, 9), cf = cf * A(0, i * 1.26, 0) * CF(0, 0.4, -4), color = WHITE }) end
		local core = part(lm, { shape = "Ellipsoid", size = V(9, 3, 9), cf = cf * CF(0, 1, 0), color = hex("BFE9FF"), mat = "Neon", collide = true })
		PartKit.emitter(core, { color = WHITE, rate = 12, size = 1.2, speed = 8, spread = 14, life = 1.2 })
		prompt(core, name, "Cloud Lift", { Lift = to })
	end
	Scenery.Lifts = { summit = CF(0, top + 5, -506), foot = ground(26, -338, 5) }
	lift(ground(26, -338), "summit", "Fly to the summit")
	lift(CF(40, top, -504), "foot", "Fly down")
	scatter(zone, "Olive Trees", 0, -560, 232, 345, 44, Plants.round)
	scatter(zone, "Olive Bushes", 0, -560, 220, 340, 14, function(g, cf, k) Plants.bush(g, cf, k * 0.8, hex("6B8F3A")) end)
	scatter(zone, "Rocks", 0, -560, 210, 340, 22, function(g, cf, k) Plants.rock(g, cf, k * 1.5, hex("B9B0A2")) end)
	for i = 0, 5 do pillar(model("Gate Column", zone), ground(if i % 2 == 0 then -16 else 16, -290 - (i // 2) * 24, -1), 22, 2, WHITE) end
	tower(zone, -60, -318, 32, hex("EDE3CF"), GOLD)
	tower(zone, 84, -322, 32, hex("EDE3CF"), GOLD)
end

local function buildCelestial()
	local zone = "celestial"
	local isl = Heightmap.SkyIslands
	local main = isl[1]
	local m = model("Star Gate", zone)
	local b = CF(main[1], main[2], main[3] - 30)
	for i = 0, 23 do
		local a = i / 24 * 2 * pi
		part(m, { size = V(8, 4.4, 5), cf = b * CF(math.sin(a) * 27, 27 + math.cos(a) * 27, 0) * A(0, 0, -a), color = if i % 3 == 0 then GOLD else hex("F4EFFF"), mat = if i % 3 == 0 then "Neon" else "Marble", collide = true, shadow = true })
	end
	local sheet = part(m, { shape = "Cylinder", size = V(0.6, 50, 50), cf = b * CF(0, 27, 0) * A(0, pi / 2, 0), color = hex("8C7BFF"), mat = "Neon", alpha = 0.55 })
	PartKit.emitter(sheet, { color = hex("C9BFFF"), rate = 14, size = 1.2, speed = 3, life = 2 })
	disc(m, b * CF(0, 0.5, 30), 26, 2, { color = hex("F4EFFF"), mat = "Marble", collide = true })
	disc(m, b * CF(0, 0.7, 30), 20, 2, { color = hex("B8A7FF"), mat = "Marble", collide = true })
	-- light bridges from the main island to the others
	for i = 2, #isl do
		local a, c = V(main[1], main[2], main[3]), V(isl[i][1], isl[i][2], isl[i][3])
		local flat = V(c.X - a.X, 0, c.Z - a.Z).Unit
		local p0, p1 = a + flat * (main[4] - 4), c - flat * (isl[i][4] - 3)
		local n = math.ceil((p1 - p0).Magnitude / 7)
		local bm = model("Light Bridge", zone)
		for k = 0, n do
			local p = p0:Lerp(p1, k / n)
			part(bm, { size = V(10, 0.8, 7.6), cf = CFrame.lookAt(p, p + (p1 - p0)), color = if k % 2 == 0 then hex("7DF9FF") else hex("E3DBFF"), mat = "Neon", alpha = 0.25, collide = true })
		end
	end
	-- golden clouds and star trees
	for i = 0, 25 do
		local a, r = i * 2.4, 120 + (i * 37 % 130)
		local cm = model("Golden Clouds", zone)
		local y = 296 + (i * 23 % 60)
		for k = 0, 2 do part(cm, { shape = "Ellipsoid", size = V(44 - k * 8, 12, 28 - k * 3), cf = CF(-560 + math.sin(a) * r + k * 13, y + k * 2.4, 380 + math.cos(a) * r), color = if k == 1 then hex("FFE9B0") else hex("FFF7E3"), alpha = 0.08 }) end
	end
	for i, d in ipairs(isl) do
		for k = 0, math.floor(d[4] / 9) do
			local a, r = k * 2.4 + i, d[4] * (0.45 + (k % 4) * 0.13)
			local x, z = d[1] + math.sin(a) * r, d[3] + math.cos(a) * r
			if (i > 1 or math.abs(x - main[1]) > 26) and i < #isl then
				local g = model("Star Tree", zone)
				local c = CF(x, d[2] - 0.4, z)
				disc(g, c * CF(0, 3.6, 0), 0.6, 7.6, { color = hex("F4EFFF"), mat = "Marble", collide = true })
				part(g, { shape = "Ellipsoid", size = V(8, 7, 8), cf = c * CF(0, 9, 0), color = if k % 2 == 0 then hex("FFC4F0") else hex("BFB0FF"), shadow = true })
				part(g, { size = V(1.6, 1.6, 1.6), cf = c * CF(0, 13.4, 0) * A(0.8, 0.8, 0), color = hex("FFF3A6"), mat = "Neon" })
			end
		end
	end
	local small = isl[#isl]
	Scenery.relic(zone, CF(small[1], small[2] + 1.8, small[3]), hex("FFF3A6"))
	Scenery.Lifts.sky = CF(main[1], main[2] + 5, main[3] + 40)
	Scenery.Lifts.shore = ground(-330, 420, 5)
	local function star(cf, to, text)
		local sm = model("Star Lift", zone)
		disc(sm, cf * CF(0, 0.6, 0), 7, 1.6, { color = hex("F4EFFF"), mat = "Marble", collide = true })
		local core = part(sm, { size = V(4, 4, 4), cf = cf * CF(0, 5, 0) * A(0.8, 0.8, 0), color = hex("B8A7FF"), mat = "Neon" })
		PartKit.light(core, hex("B8A7FF"), 26, 1.4)
		PartKit.emitter(core, { color = hex("E3DBFF"), rate = 14, size = 1, speed = 9, spread = 10, life = 1.5 })
		prompt(core, text, "Star Lift", { Lift = to })
	end
	star(ground(-330, 420) * CF(0, 0, 14), "sky", "Fly to the Celestial Island")
	star(CF(main[1] + 34, main[2], main[3] + 44), "shore", "Fly down")
end

local function buildMeadow()
	local function wildKeep(x, z)
		return z > 560 or (Vector3.new(x - 610, 0, z - 330)).Magnitude < 270 or (Vector3.new(x - 590, 0, z + 300)).Magnitude < 290 or (Vector3.new(x + 610, 0, z + 230)).Magnitude < 290 or Vector3.new(x, 0, z + 560).Magnitude < 330
	end
	scatter(nil, "Trees", 0, 150, 190, 620, 150, Plants.round, wildKeep)
	scatter(nil, "Meadow Bushes", 0, 180, 170, 580, 32, function(g, cf, k) Plants.bush(g, cf, k) end, wildKeep)
	scatter(nil, "Ferns", 0, 180, 170, 560, 24, Plants.fern, wildKeep)
	scatter(nil, "Mushrooms", 0, 180, 180, 540, 14, Plants.mushroom, wildKeep)
	scatter(nil, "Flowers", 0, 200, 150, 560, 88, Plants.flowers, function(_, z, h) return z > 560 or h > 40 end)
	scatter(nil, "Meadow Grass", 0, 200, 160, 560, 36, Plants.tuft, function(_, z, h) return z > 560 or h > 40 end)
	scatter(nil, "Rocks", 0, 200, 200, 620, 32, Plants.rock, function(_, z) return z > 580 end)
end

-- extra points of interest and denser dressing, still built only from parts
local function poiSign(parent, cf, text, color)
	sign(parent, cf * CF(0, 7.2, 0), text, color, 16, 3.4)
	for _, x in ipairs({ -6.4, 6.4 }) do
		disc(parent, cf * CF(x, 3.2, 0), 0.28, 6.4, { color = hex("6B4A2B"), mat = "Wood", collide = true })
	end
end

local function buildMapLife()
	-- Spawn Beach
	local m = model("Tide Pools", "beach")
	local b = ground(100, 820)
	poiSign(m, b * A(0, rad(200), 0), "🌊 TIDE POOLS", hex("1E6F8C"))
	for i = 0, 4 do
		local pool = part(m, { shape = "Ellipsoid", size = V(10 - i, 1.2, 8 - i * 0.6), cf = b * CF((i - 2) * 7, 0.4, (i % 2) * 5), color = hex("4EC6E0"), mat = "Glass", alpha = 0.25, collide = true })
		Plants.rock(m, b * CF((i - 2) * 7 + 4, 0.2, 4), 0.55, hex("C9B79A"))
		if i % 2 == 0 then PartKit.emitter(pool, { color = hex("BFF3FF"), rate = 3, size = 0.4, speed = 1, life = 1.2 }) end
	end
	m = model("Campfire Circle", "beach")
	b = ground(-118, 742)
	poiSign(m, b, "🔥 CAMPFIRE", hex("8A3B1E"))
	for i = 0, 6 do
		local a = i / 7 * 2 * pi
		Plants.rock(m, b * CF(math.sin(a) * 6, 0, math.cos(a) * 6), 0.45, hex("8A7F78"))
	end
	disc(m, b * CF(0, 0.4, 0), 2.2, 0.6, { color = hex("3A2A22"), mat = "Slate", collide = true })
	local fire = part(m, { shape = "Ellipsoid", size = V(2.2, 3.2, 2.2), cf = b * CF(0, 2.2, 0), color = hex("FF8A3D"), mat = "Neon" })
	PartKit.light(fire, hex("FF8A3D"), 24, 1.6)
	PartKit.emitter(fire, { texture = "rbxasset://textures/particles/fire_main.dds", color = hex("FFB14A"), rate = 10, size = 1.6, speed = 3, life = 0.7 })
	m = model("Shell Garden", "beach")
	b = ground(158, 748)
	poiSign(m, b * A(0, rad(160), 0), "🐚 SHELL GARDEN", hex("C46B7A"))
	for i = 0, 8 do
		part(m, { shape = "Ellipsoid", size = V(2.4, 1.1, 1.8), cf = b * CF(math.sin(i * 1.3) * 6, 0.7, math.cos(i * 1.3) * 6) * A(0.2, i, 0.1), color = if i % 2 == 0 then hex("FFD9C7") else hex("FF9E8A"), shadow = true })
	end

	-- meadow secrets between the plaza and the outer zones
	m = model("Standing Stones")
	b = ground(230, 80)
	poiSign(m, b, "🗿 STANDING STONES", hex("4A5568"))
	for i = 0, 6 do
		local a = i / 7 * 2 * pi
		part(m, { size = V(3.2, 11 + (i % 3) * 2, 1.8), cf = b * CF(math.sin(a) * 12, 5.5, math.cos(a) * 12) * A(0, a, rad(4)), color = hex("9A938C"), mat = "Slate", collide = true, shadow = true })
	end
	m = model("Hunter Shrine")
	b = ground(-188, 136)
	poiSign(m, b * A(0, rad(-20), 0), "🏹 HUNTER SHRINE", hex("3E5C3A"))
	part(m, { size = V(10, 1.2, 10), cf = b * CF(0, 0.6, 0), color = hex("C9B79A"), mat = "Limestone", collide = true, shadow = true })
	pillar(m, b * CF(0, 1.2, 0), 9, 1.1, hex("EDE3CF"), "Limestone")
	part(m, { size = V(1.2, 6, 0.4), cf = b * CF(0, 8, 0) * A(0, 0, rad(35)), color = hex("7A5233"), mat = "Wood" })
	m = model("Moss Grotto")
	b = ground(200, 250)
	poiSign(m, b, "🪨 MOSS GROTTO", hex("2F6B45"))
	Plants.rock(m, b * CF(-4, 0, 0), 1.8, hex("7D8A72"))
	Plants.rock(m, b * CF(5, 0, 2), 1.5, hex("6E7A64"))
	part(m, { size = V(12, 7, 3), cf = b * CF(0, 3.4, -5), color = hex("6E7A64"), mat = "Slate", collide = true, shadow = true })
	for i = 0, 5 do Plants.fern(m, b * CF(-5 + i * 2, 0.2, 3), 1) end
	local glow = part(m, { shape = "Ball", size = V(1.4, 1.4, 1.4), cf = b * CF(0, 2.2, -2), color = hex("9CFF7A"), mat = "Neon" })
	PartKit.light(glow, hex("9CFF7A"), 18, 1.2)

	-- plaza lanterns, kept outside the walking ring
	m = model("Plaza Lanterns")
	for i = 0, 7 do
		local a = i / 8 * 2 * pi + pi / 8
		lantern(m, CF(math.sin(a) * 74, 19, -60 + math.cos(a) * 74), if i % 2 == 0 then hex("FFE27A") else hex("FFD6EA"))
	end

	-- Ancient Desert
	m = model("Caravan Camp", "desert")
	b = ground(420, 400)
	poiSign(m, b, "🐪 CARAVAN CAMP", hex("A56A2A"))
	for i = 0, 2 do
		local tent = b * CF((i - 1) * 12, 0, 0)
		part(m, { shape = "Wedge", size = V(8, 6, 10), cf = tent * CF(-4, 3, 0) * A(0, pi / 2, 0), color = hex("D9A45B"), mat = "Fabric", collide = true, shadow = true })
		part(m, { shape = "Wedge", size = V(8, 6, 10), cf = tent * CF(4, 3, 0) * A(0, -pi / 2, 0), color = hex("C46B3A"), mat = "Fabric", collide = true })
	end
	m = model("Fallen Colossus", "desert")
	b = ground(760, 400) * A(0, rad(40), 0)
	poiSign(m, b * CF(0, 0, 14), "🗿 FALLEN COLOSSUS", hex("8A5A28"))
	part(m, { size = V(10, 8, 28), cf = b * CF(0, 4, 0) * A(0, 0, rad(78)), color = hex("D9A45B"), mat = "Sandstone", collide = true, shadow = true })
	part(m, { shape = "Ellipsoid", size = V(12, 12, 11), cf = b * CF(14, 5, -4), color = hex("E3B566"), mat = "Sandstone", collide = true, shadow = true })
	part(m, { size = V(4, 4, 16), cf = b * CF(-8, 3, 6) * A(0, 0.4, rad(70)), color = hex("D9A45B"), mat = "Sandstone", collide = true })
	part(m, { size = V(5, 5, 14), cf = b * CF(6, 3, 10) * A(0, -0.3, rad(20)), color = hex("E3B566"), mat = "Sandstone", collide = true })
	m = model("Oasis Well", "desert")
	b = ground(486, 412)
	disc(m, b * CF(0, 1.4, 0), 4.2, 2.6, { color = hex("C9B079"), mat = "Sandstone", collide = true, shadow = true })
	disc(m, b * CF(0, 1.6, 0), 3.2, 2.2, { color = hex("3AA7C9"), mat = "Glass", alpha = 0.2 })
	for _, s in ipairs({ -1, 1 }) do disc(m, b * CF(s * 3.4, 5, 0), 0.3, 8, { color = hex("7A5233"), mat = "Wood", collide = true }) end
	part(m, { size = V(8, 0.6, 1.2), cf = b * CF(0, 9.2, 0), color = hex("7A5233"), mat = "Wood" })

	-- Frozen Kingdom
	m = model("Ice Fishing Hut", "frozen")
	b = ground(560, -220)
	poiSign(m, b, "🎣 ICE HUT", hex("3E6F8C"))
	part(m, { size = V(12, 8, 10), cf = b * CF(0, 4, 0), color = hex("D9F2FF"), mat = "Ice", collide = true, shadow = true })
	part(m, { size = V(13, 1.2, 11), cf = b * CF(0, 8.4, 0), color = hex("8CCBF2"), mat = "Ice", shadow = true })
	part(m, { size = V(3.2, 5, 0.4), cf = b * CF(0, 2.6, -5.1), color = hex("3B4252") })
	m = model("Frozen Falls", "frozen")
	b = ground(660, -380)
	poiSign(m, ground(640, -360), "🧊 FROZEN FALLS", hex("4F8FB0"))
	for i = 0, 4 do
		part(m, { size = V(10 - i, 8, 2.2), cf = b * CF(0, 4 + i * 5, -i * 1.4), color = hex("BFEBFF"), mat = "Ice", alpha = 0.15, collide = true, shadow = true })
	end
	m = model("Aurora Shrine", "frozen")
	b = ground(660, -240)
	poiSign(m, b, "🌌 AURORA SHRINE", hex("4C6FA8"))
	disc(m, b * CF(0, 0.6, 0), 7, 1.2, { color = hex("E4F7FF"), mat = "Ice", collide = true })
	for i = 0, 3 do
		local crystal = part(m, { size = V(1.4, 8 - i, 1.4), cf = b * A(0, i * 1.5, 0) * CF(0, 4, -3), color = if i % 2 == 0 then hex("9FE6FF") else hex("C9A6FF"), mat = "Neon" })
		if i == 0 then PartKit.light(crystal, hex("9FE6FF"), 22, 1.3) end
	end

	-- Underworld
	m = model("Bone Garden", "underworld")
	b = ground(-542, -176)
	poiSign(m, b, "🦴 BONE GARDEN", hex("5A4638"))
	for i = 0, 7 do
		disc(m, b * CF(math.sin(i) * 6, 2.4, math.cos(i * 1.3) * 6) * A(rad(20), i, 0), 0.35, 5.2, { color = hex("EDE3CF"), mat = "Slate", collide = true })
	end
	m = model("Broken Gate", "underworld")
	b = ground(-520, -120) * A(0, rad(20), 0)
	poiSign(m, b * CF(0, 0, 12), "🚪 BROKEN GATE", hex("4A2A55"))
	for _, s in ipairs({ -1, 1 }) do
		part(m, { size = V(3, 16, 3), cf = b * CF(s * 7, 8, 0), color = hex("2B2230"), mat = "Basalt", collide = true, shadow = true })
	end
	part(m, { size = V(16, 2.4, 2.4), cf = b * CF(0, 16.4, 0) * A(0, 0, rad(12)), color = hex("3A2A44"), mat = "Basalt", collide = true })
	m = model("Lost Altar", "underworld")
	b = ground(-648, -158)
	poiSign(m, b, "🕯️ LOST ALTAR", hex("6B2A3A"))
	part(m, { size = V(8, 2, 5), cf = b * CF(0, 1.2, 0), color = hex("3A2A44"), mat = "Basalt", collide = true, shadow = true })
	local ember = part(m, { shape = "Ellipsoid", size = V(1.6, 2.4, 1.6), cf = b * CF(0, 3.4, 0), color = hex("FF5A1F"), mat = "Neon" })
	PartKit.light(ember, hex("FF5A1F"), 20, 1.3)

	-- Olympus
	m = model("Fallen Titan", "olympus")
	b = ground(180, -320) * A(0, rad(-30), 0)
	poiSign(m, b * CF(0, 0, 12), "⚡ FALLEN TITAN", hex("8A7340"))
	part(m, { size = V(8, 7, 26), cf = b * CF(0, 3.6, 0) * A(0, 0, rad(82)), color = hex("EDE3CF"), mat = "Marble", collide = true, shadow = true })
	part(m, { shape = "Ellipsoid", size = V(10, 10, 9), cf = b * CF(13, 4.5, 2), color = WHITE, mat = "Marble", collide = true, shadow = true })
	part(m, { size = V(3.4, 3.4, 14), cf = b * CF(-7, 2.6, 4) * A(0, 0.5, rad(75)), color = hex("EDE3CF"), mat = "Marble", collide = true })
	part(m, { size = V(4, 4, 12), cf = b * CF(5, 2.8, 9) * A(0, -0.35, rad(15)), color = WHITE, mat = "Marble", collide = true })
	m = model("Olive Shrine", "olympus")
	b = ground(-180, -300)
	poiSign(m, b, "🫒 OLIVE SHRINE", hex("6B8F3A"))
	disc(m, b * CF(0, 0.5, 0), 6, 1, { color = WHITE, mat = "Marble", collide = true })
	Plants.round(m, b, 1.1)
	brazier(m, b * CF(5, 0, 0), hex("FFD45E"))

	-- Celestial
	local moon = Heightmap.SkyIslands[2]
	m = model("Moon Garden", "celestial")
	b = CF(moon[1], moon[2], moon[3])
	poiSign(m, b * CF(0, 0, 12), "🌙 MOON GARDEN", hex("6A5A9A"))
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		Plants.crystal(m, b * CF(math.sin(a) * 10, 0, math.cos(a) * 10), 0.8, hex("C9BFFF"))
	end
	disc(m, b * CF(0, 0.5, 0), 5, 1, { color = hex("F4EFFF"), mat = "Marble", collide = true })
end

-- hidden relic: a glowing pickup, one per zone
function Scenery.relic(zone, cf, color)
	local info = Quests.Relics[zone]
	local m = model("Relic", zone)
	local core = part(m, { shape = "Ellipsoid", size = V(1.6, 2, 1.6), cf = cf, color = color, mat = "Neon", name = "Relic" })
	PartKit.light(core, color, 10, 1.4)
	PartKit.emitter(core, { color = color, rate = 5, size = 0.5, speed = 1, life = 1 })
	prompt(core, "Take", info.name, { Relic = zone })
end

-- leaderboard stand; LeaderboardService fills in the rows
Scenery.Boards = {}
function Scenery.board(zone, cf, key, title)
	local m = model("Leaderboard", zone)
	local p = part(m, { size = V(18, 22, 1), cf = cf * CF(0, 3, 0), color = hex("2B2350"), collide = true, shadow = true })
	part(m, { size = V(19.4, 23.4, 0.7), cf = cf * CF(0, 3, 0.2), color = GOLD, mat = "SmoothPlastic" })
	for _, s in ipairs({ -1, 1 }) do disc(m, cf * CF(s * 7, -9, 0.2), 0.8, 8, { color = GOLD, mat = "SmoothPlastic", collide = true }) end
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 28
	gui.LightInfluence = 0
	gui.MaxDistance = 160
	local head = Instance.new("TextLabel")
	head.Size = UDim2.new(1, 0, 0.13, 0)
	head.BackgroundColor3 = hex("FFC93C")
	head.Text = title
	head.TextScaled = true
	head.Font = Enum.Font.FredokaOne
	head.TextColor3 = hex("2B2350")
	head.Parent = gui
	local rows = Instance.new("TextLabel")
	rows.Name = "Rows"
	rows.Size = UDim2.new(1, -30, 0.85, 0)
	rows.Position = UDim2.new(0, 15, 0.14, 0)
	rows.BackgroundTransparency = 1
	rows.RichText = true
	rows.Text = "Loading..."
	rows.TextSize = 40
	rows.Font = Enum.Font.FredokaOne
	rows.TextColor3 = WHITE
	rows.TextXAlignment = Enum.TextXAlignment.Left
	rows.TextYAlignment = Enum.TextYAlignment.Top
	rows.Parent = gui
	gui.Parent = p
	Scenery.Boards[key] = Scenery.Boards[key] or {}
	table.insert(Scenery.Boards[key], rows)
end

function Scenery.build(root: Folder)
	island, zoneFolders = root, {}
	for _, id in ipairs(Zones.Order) do
		local f = Instance.new("Folder")
		f.Name = id
		f.Parent = root
		zoneFolders[id] = f
	end
	for _, step in ipairs({ buildBeach, buildPlaza, buildDesert, buildFrozen, buildUnderworld, buildOlympus, buildCelestial, buildMeadow, buildMapLife }) do
		step()
		task.wait()
	end
end

return Scenery
