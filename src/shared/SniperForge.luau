--!nonstrict
-- Builds each sniper rifle from its style. The barrel points along -Z, the grip is at the origin.
local PartKit = require(script.Parent.PartKit)
local Snipers = require(script.Parent.Config.Snipers)
local SniperForge = {}
local V, CF, A, rad, pi = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi

function SniperForge.build(id: string, skin: string?, still: boolean?): Model
	local info = Snipers.Info[id]
	local st = info.style
	local sk = Snipers.Skins[skin or "default"]
	local body, trim, glow = st.body, st.trim, st.glow
	if sk and sk.body then body, trim, glow = sk.body, sk.trim, sk.glow end
	local L = st.barrel

	local model = Instance.new("Model")
	model.Name = info.name
	local root = PartKit.part(model, { name = "Handle", size = V(0.3, 0.8, 0.4), cf = CF(0, -0.15, 0.1) * A(rad(18), 0, 0), color = trim, anchored = still == true })
	root.CanQuery = false
	model.PrimaryPart = root
	local function add(shape, size, cf, color, mat, alpha)
		local p = PartKit.part(model, { shape = shape, size = size, cf = cf, color = color, mat = mat, alpha = alpha, anchored = still == true, reflect = if mat == "Metal" then 0.12 else 0 })
		if not still then
			p.Massless = true
			local w = Instance.new("Weld")
			w.Part0, w.Part1 = root, p
			w.C0 = root.CFrame:Inverse() * cf
			w.Parent = p
		end
		return p
	end
	-- cylinder along the barrel
	local function tube(z, len, r, color, mat, y) return add("Cylinder", V(len, r * 2, r * 2), CF(0, y or 0.32, z) * A(0, pi / 2, 0), color, mat) end
	local mat = st.mat

	-- shared frame
	add("Block", V(0.36, 0.5, 1.9), CF(0, 0.3, -0.25), body, mat)
	add("Block", V(0.32, 0.34, 1.3), CF(0, 0.2, 1.05), body, mat)
	add("Block", V(0.34, 0.8, 0.4), CF(0, 0.05, 1.75), trim)
	tube(-1.2 - L / 2, L, 0.13, trim, "Metal")
	tube(-1.15 - L * 0.22, L * 0.45, 0.2, body, mat)
	-- scope
	tube(-0.35, 1.4, 0.17, trim, "Metal", 0.86)
	tube(-1.1, 0.3, 0.24, trim, "Metal", 0.86)
	tube(0.35, 0.3, 0.22, trim, "Metal", 0.86)
	tube(-1.24, 0.08, 0.2, glow, "Neon", 0.86)
	add("Block", V(0.14, 0.24, 0.2), CF(0, 0.62, -0.35), trim)
	local tip = -1.2 - L
	local muzzle = tube(tip, 0.45, 0.2, body, mat)
	muzzle.Name = "Muzzle"

	local s = st.shape
	if s == "plain" then
		add("Block", V(0.4, 0.12, 0.5), CF(0, 0.3, 0.3), trim)
		tube(-1.6, 0.14, 0.24, glow)
	elseif s == "tactical" then
		add("Block", V(0.26, 0.75, 0.42), CF(0, -0.18, -0.55) * A(rad(-10), 0, 0), trim, "Metal")
		for _, x in ipairs({ -1, 1 }) do add("Cylinder", V(1.1, 0.1, 0.1), CF(x * 0.22, -0.2, -2.6) * A(0, 0, pi / 2 + x * rad(18)), trim, "Metal") end
		add("Block", V(0.4, 0.14, 1.2), CF(0, 0.58, -0.2), trim)
		tube(tip - 0.35, 0.5, 0.26, trim, "Metal")
	elseif s == "royal" then
		for i = 0, 3 do tube(-1.5 - i * 0.55, 0.14, 0.27, glow, "Neon") end
		for i = 0, 4 do add("Ellipsoid", V(0.16, 0.42, 0.16), CF(0, 1.2, -0.35) * A(0, i * 1.26, 0) * CF(0.16, 0, 0), trim, "Metal") end
		add("Ellipsoid", V(0.5, 0.5, 0.5), CF(0, 0.05, 1.75), glow, "Neon")
	elseif s == "crystal" then
		for i = 0, 5 do add("Ellipsoid", V(0.2, 0.95, 0.24), CF(0, 0.4, -1 - i * 0.52) * A(0, 0, rad((i % 3 - 1) * 48)) * CF(0, 0.36, 0), if i % 2 == 0 then glow else body, "Ice") end
		add("Ellipsoid", V(0.5, 0.5, 1.1), CF(0, 0.32, tip - 0.2), glow, "Neon")
	elseif s == "jagged" then
		for i = 0, 4 do add("Wedge", V(0.14, 0.55, 0.6), CF(0, 0.72, -1.3 - i * 0.6), trim, "Neon") end
		add("Wedge", V(0.2, 0.7, 0.9), CF(0, -0.15, -1.3) * A(pi, 0, 0), body, mat)
		tube(tip - 0.1, 0.4, 0.27, trim, "Neon")
	elseif s == "coil" then
		for i = 0, 5 do tube(-1.5 - i * 0.55, 0.16, 0.36, if i % 2 == 0 then trim else glow, "Neon") end
		add("Ellipsoid", V(0.55, 0.55, 0.9), CF(0, 0.3, 0.2), glow, "Neon", 0.1)
	elseif s == "fork" then
		for _, x in ipairs({ -1, 1 }) do
			add("Block", V(0.12, 0.3, 1.9), CF(x * 0.34, 0.32, tip + 0.1), trim, "Metal")
			add("Block", V(0.1, 0.5, 0.7), CF(x * 0.34, 0.62, tip - 0.5) * A(rad(28), 0, 0), glow, "Neon")
		end
		for i = 0, 2 do tube(-1.7 - i * 0.7, 0.14, 0.32, glow, "Neon") end
	elseif s == "winged" then
		for _, x in ipairs({ -1, 1 }) do
			for i = 0, 3 do add("Ellipsoid", V(0.1, 1.5 - i * 0.24, 0.42), CF(x * 0.25, 0.4, -0.6 + i * 0.3) * A(rad(38), 0, -x * rad(38 + i * 12)) * CF(0, 0.6, 0), if i % 2 == 0 then Color3.new(1, 1, 1) else trim) end
		end
		for i = 0, 3 do tube(-1.6 - i * 0.8, 0.12, 0.26, trim, "Metal") end
		tube(tip - 0.25, 0.2, 0.34, glow, "Neon")
	elseif s == "orbital" then
		for i = 0, 7 do
			local a = i / 8 * 2 * pi
			add("Ellipsoid", V(0.2, 0.2, 0.2), CF(math.cos(a) * 0.62, 0.32 + math.sin(a) * 0.62, -2.6), if i % 2 == 0 then glow else trim, "Neon")
			add("Ellipsoid", V(0.16, 0.16, 0.16), CF(math.cos(a) * 0.45, 0.32 + math.sin(a) * 0.45, tip + 0.6), trim, "Neon")
		end
		add("Ellipsoid", V(0.62, 0.62, 0.62), CF(0, 0.3, 0.35), glow, "Neon")
	elseif s == "void" then
		for i = 0, 6 do add("Block", V(0.2, 0.2, 0.7), CF(math.sin(i * 2) * 0.32, 0.32 + math.cos(i * 2) * 0.32, -1.2 - i * 0.62) * A(0, 0, i), if i % 2 == 0 then trim else glow, "Neon") end
		add("Ellipsoid", V(0.85, 0.85, 0.85), CF(0, 0.32, tip - 0.35), Color3.new(0, 0, 0))
		tube(tip - 0.35, 0.08, 0.6, trim, "Neon")
	elseif s == "infinity" then
		for i = 0, 15 do
			local a = i / 16 * 2 * pi
			local d = 1 + math.sin(a) ^ 2
			add("Ellipsoid", V(0.22, 0.22, 0.3), CF(math.cos(a) * 1.0 / d, 1.55 + math.sin(a) * math.cos(a) * 1.0 / d, -0.35), Color3.fromHSV(i / 16, 0.6, 1), "Neon")
			if i < 7 then tube(-1.4 - i * 0.68, 0.14, 0.32, Color3.fromHSV(i / 7, 0.55, 1), "Neon") end
		end
		tube(tip - 0.2, 0.3, 0.32, glow, "Neon")
	elseif s == "candy" then
		for i = 0, 8 do tube(-1.35 - i * 0.55, 0.28, 0.21, if i % 2 == 0 then trim else Color3.new(1, 1, 1)) end
		add("Ellipsoid", V(0.55, 0.55, 0.55), CF(0, 0.35, 1.85), Color3.new(1, 1, 1))
	elseif s == "wave" then
		add("Ellipsoid", V(0.2, 0.95, 5.4), CF(0, 0.05, -1.6), trim)
		add("Ellipsoid", V(0.24, 0.35, 4.2), CF(0, 0.05, -1.6), glow)
		add("Wedge", V(0.12, 0.6, 0.8), CF(0, -0.55, 0.6) * A(pi, 0, 0), body)
	end
	model:SetAttribute("MuzzleZ", tip - 0.3)
	return model
end

return SniperForge
