--!nonstrict
-- THE LOOM: a dark hall far above the clouds where a catch is revealed. The camera goes there for a few seconds.
-- `grade` (0 to 8) is how rare the result is: 1 in 10 = 1, 1 in 1,000 = 3, 1 in 1,000,000 = 6.
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PartKit = require(Shared.PartKit)
local GodModel = require(Shared.GodModel)
local Registry = require(Shared.GodRegistry)
local Rarities = require(Shared.Config.Rarities)
local Stage = {}
local V, CF, A, rad, pi = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi
local HOME = CF(0, 3000, 0)
local GOLD = Color3.fromHex("E8B23A")
local set: Model, orb: BasePart, orbLight, orbFx, key, rim, rays, rings, dust, floorGlow
local shake, fov, dolly, look = 0, 50, 24, 5
local conn, saved
local god: Model?
local clock = 0
local tint: ColorCorrectionEffect

local function tween(x, t, goal, style, dir) local tw = TweenService:Create(x, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal) tw:Play() return tw end

local function build()
	set = Instance.new("Model")
	set.Name = "Loom"
	local function part(size, cf, color, mat, extra)
		local p = table.clone(extra or {})
		p.size, p.cf, p.color, p.mat = size, HOME * cf, color, mat
		return PartKit.part(set, p)
	end
	local night = Color3.fromHex("0E0B24")
	for _, w in ipairs({ { V(160, 2, 160), CF(0, -2.2, 0) }, { V(160, 2, 160), CF(0, 90, 0) }, { V(2, 100, 160), CF(-80, 40, 0) }, { V(2, 100, 160), CF(80, 40, 0) }, { V(160, 100, 2), CF(0, 40, -80) }, { V(160, 100, 2), CF(0, 40, 80) } }) do part(w[1], w[2], night) end
	-- a round dais
	for i, r in ipairs({ 13, 10.5, 8 }) do
		PartKit.disc(set, HOME * CF(0, -1.2 + i * 0.35, 0), r, 0.5, { color = if i % 2 == 0 then Color3.fromHex("2A2455") else Color3.fromHex("3A3272"), mat = "Marble" })
		PartKit.disc(set, HOME * CF(0, -1.02 + i * 0.35, 0), r - 0.2, 0.2, { color = GOLD, mat = "SmoothPlastic" })
	end
	floorGlow = PartKit.disc(set, HOME * CF(0, 0.12, 0), 6.4, 0.12, { color = GOLD, mat = "Neon", alpha = 0.4 })
	-- columns and distant stars
	for i = 0, 11 do
		local at = A(0, i / 12 * 2 * pi, 0) * CF(0, 0, -34)
		PartKit.disc(set, HOME * at * CF(0, 14, 0), 1.7, 32, { color = Color3.fromHex("4A4185"), mat = "Marble" })
		part(V(5.4, 1.4, 5.4), at * CF(0, 30, 0), GOLD, "SmoothPlastic")
	end
	local rng = Random.new(5)
	for _ = 1, 90 do
		local dir = rng:NextUnitVector()
		part(V(0.35, 0.35, 0.35) * rng:NextNumber(0.6, 1.8), CF(dir.X * 70, 6 + math.abs(dir.Y) * 70, dir.Z * 70), Color3.fromHSV(rng:NextNumber(0.55, 0.8), 0.3, 1), "Neon")
	end
	-- rays of light behind the god, and rings around it
	rays, rings = {}, {}
	for i = 1, 14 do rays[i] = part(V(1.6, 46, 0.2), CF(0, -200, 0), GOLD, "Neon", { alpha = 1 }) end
	for r = 1, 3 do
		rings[r] = {}
		for i = 1, 22 do rings[r][i] = part(V(1.3, 0.22, 0.22), CF(0, -200, 0), GOLD, "Neon", { alpha = 1 }) end
	end
	orb = PartKit.part(set, { name = "Orb", shape = "Ball", size = V(2.4, 2.4, 2.4), cf = HOME * CF(0, 5, 0), color = GOLD, mat = "Neon" })
	orbLight = PartKit.light(orb, GOLD, 40, 3)
	orbFx = PartKit.emitter(orb, { color = GOLD, rate = 30, size = 0.7, speed = 6, life = 0.8 })
	local a = PartKit.part(set, { size = V(1, 1, 1), cf = HOME * CF(9, 13, 15), alpha = 1 })
	key = PartKit.light(a, Color3.fromHex("FFF3DC"), 46, 2.4)
	local b = PartKit.part(set, { size = V(1, 1, 1), cf = HOME * CF(-8, 10, -9), alpha = 1 })
	rim = PartKit.light(b, GOLD, 40, 3)
	local d = PartKit.part(set, { size = V(26, 0.5, 26), cf = HOME * CF(0, 0.4, 0), alpha = 1 })
	dust = PartKit.emitter(d, { color = GOLD, rate = 12, size = 0.35, speed = 2.5, life = 3, spread = 10 })
	tint = Instance.new("ColorCorrectionEffect")
	tint.Name = "Reveal"
	tint.Enabled = false
	tint.Parent = Lighting
end

function Stage.burst(color: Color3, count: number, size: number, speed: number)
	orbFx.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
	orbFx.Size = NumberSequence.new(size, 0)
	orbFx.Speed = NumberRange.new(speed * 0.4, speed)
	orbFx:Emit(count)
end
function Stage.shake(k: number) shake = math.max(shake, k) end
function Stage.flash(color: Color3, strength: number)
	tint.TintColor, tint.Brightness = color, strength
	tween(tint, 0.5, { TintColor = Color3.new(1, 1, 1), Brightness = 0 })
end
function Stage.wave(color: Color3, r: number, seconds: number)
	local p = PartKit.disc(set, HOME * CF(0, 0.6, 0), 1, 0.3, { color = color, mat = "Neon", alpha = 0.15 })
	tween(p, seconds, { Size = V(0.1, r * 2, r * 2), Transparency = 1 })
	task.delay(seconds, function() p:Destroy() end)
end
-- a jagged bolt from the ceiling to the dais
function Stage.bolt(color: Color3)
	local x, z = math.random(-11, 11), math.random(-10, 2)
	local from = V(x + math.random(-9, 9), 46, z)
	for i = 1, 8 do
		local to = V(x + math.random(-4, 4) * (1 - i / 8), 46 - i * 5.7, z)
		local p = PartKit.part(set, { size = V(0.55, 0.55, (to - from).Magnitude), cf = HOME * CFrame.lookAt((from + to) / 2, to), color = color, mat = "Neon" })
		tween(p, 0.35, { Transparency = 1, Size = V(0.05, 0.05, p.Size.Z) })
		task.delay(0.36, function() p:Destroy() end)
		from = to
	end
end
function Stage.fountain(color: Color3, n: number)
	for i = 1, n do
		local at = HOME * A(0, i / n * 2 * pi, 0) * CF(0, 0.4, -11)
		local p = PartKit.part(set, { size = V(1, 0.4, 1), cf = at, alpha = 1 })
		PartKit.emitter(p, { texture = "rbxasset://textures/particles/fire_main.dds", color = color, rate = 34, size = 2.6, speed = 17, spread = 6, life = 0.9 })
		PartKit.light(p, color, 16, 1.5)
		task.delay(9, function() p:Destroy() end)
	end
end

function Stage.enter()
	if not set then build() end
	set.Parent = workspace
	tint.Enabled = true
	local cam = workspace.CurrentCamera
	saved = { type = cam.CameraType, cf = cam.CFrame, fov = cam.FieldOfView, clock = Lighting.ClockTime }
	cam.CameraType = Enum.CameraType.Scriptable
	shake, dolly, look, clock = 0, 24, 5, 0
	fov = 50
	orb.Transparency, orb.Size, orb.CFrame = 0, V(2.4, 2.4, 2.4), HOME * CF(0, 5, 0)
	orbFx.Enabled, orbLight.Enabled = true, true
	for _, r in ipairs(rays) do r.Transparency = 1 end
	for _, ring in ipairs(rings) do for _, p in ipairs(ring) do p.Transparency = 1 end end
	conn = RunService.RenderStepped:Connect(function(dt)
		clock += dt
		shake *= math.exp(-dt * 6)
		local j = A((math.noise(clock * 22, 0) * shake) * 0.09, (math.noise(0, clock * 22) * shake) * 0.09, math.noise(clock * 18, 9) * shake * 0.05)
		local orbit = math.sin(clock * 0.35) * 0.16
		cam.CFrame = HOME * CFrame.lookAt(V(math.sin(orbit) * dolly, look + 0.8, math.cos(orbit) * dolly), V(0, look, 0)) * j
		cam.FieldOfView += (fov - cam.FieldOfView) * math.min(1, dt * 7)
		if orb.Transparency < 1 then orb.CFrame = HOME * CF(0, 5 + math.sin(clock * 3) * 0.25, 0) * A(clock, clock * 1.4, 0) end
		for i, r in ipairs(rays) do if r.Transparency < 1 then r.CFrame = HOME * CF(0, look, -9) * A(0, 0, i / #rays * 2 * pi + clock * 0.22) * CF(0, 27, 0) end end
		for k, ring in ipairs(rings) do
			if ring[1].Transparency < 1 then
				local rr = 6.5 + k * 1.7
				for i, p in ipairs(ring) do p.CFrame = HOME * CF(0, look, 0) * A(rad(66 + k * 16) + math.sin(clock * 0.6 + k) * 0.25, 0, rad(k * 30)) * A(0, 0, i / #ring * 2 * pi + clock * (0.7 - k * 0.12)) * CF(0, rr, 0) end
			end
		end
		if god and god.PrimaryPart then GodModel.animate(god, clock) end
	end)
end
-- the orb glows in the colour of the thread that was drawn
function Stage.thread(color: Color3)
	tween(orb, 0.2, { Color = color })
	orbLight.Color = color
	Stage.burst(color, 26, 0.9, 16)
end
function Stage.grow(step: number, color: Color3)
	local k = 2.4 * Rarities.Sizes[step].scale ^ 1.25
	tween(orb, 0.28, { Size = V(k, k, k), Color = color }, Enum.EasingStyle.Back)
	orbLight.Color = color
	Stage.burst(color, 20 + step * 12, 0.8 + step * 0.3, 14 + step * 6)
	Stage.shake(0.35 * step)
	fov = 50 + step * 2
end
-- the orb breaks open and the god stands there
function Stage.show(r, color: Color3, color2: Color3, grade: number)
	orb.Transparency = 1
	orbFx.Enabled = false
	local size = Rarities.Sizes[r.size]
	local variant = Rarities.Variants[r.variant]
	local scale = 1.35 * size.scale
	local own = Registry.Info[r.god].recipe.scale or 1
	local m = GodModel.build(r.god, { detail = 2, scale = scale / own, blessing = if variant.label ~= "" then variant.label else nil })
	m:PivotTo(HOME * CF(0, 3 * scale + 0.3, 0) * A(0, pi, 0))
	m.Parent = set
	god = m
	look = 3.2 * scale + 0.4
	dolly = 13 + 8.5 * scale
	fov = 44
	key.Color = Color3.fromHex("FFF3DC")
	key.Range, rim.Range = 60, 60
	rim.Color, orbLight.Color = color, color
	floorGlow.Color = color
	dust.Color = ColorSequence.new(color, color2)
	dust.Rate = 10 + grade * 10
	Stage.burst(color, 40 + grade * 35, 1 + grade * 0.25, 22 + grade * 7)
	Stage.flash(color, 0.15 + grade * 0.09)
	Stage.shake(0.6 + grade * 0.45)
	if grade >= 2 then Stage.wave(color, 26, 0.8) end
	if grade >= 3 then for i, p in ipairs(rays) do p.Color = if i % 2 == 0 then color else color2 tween(p, 0.6, { Transparency = 0.72 }) end end
	if grade >= 4 then for _, p in ipairs(rings[1]) do p.Color = color tween(p, 0.5, { Transparency = 0.15 }) end end
	if grade >= 5 then
		Stage.fountain(color, 8)
		for _, p in ipairs(rings[2]) do p.Color = color2 tween(p, 0.5, { Transparency = 0.15 }) end
	end
	-- the rarest finds keep the storm going
	if grade >= 4 then
		task.spawn(function()
			for i = 1, 3 + (grade - 4) * 3 do
				if god ~= m then return end
				Stage.bolt(if i % 2 == 0 then color else Color3.new(1, 1, 1))
				Stage.shake(0.5 + grade * 0.12)
				if i % 3 == 0 then Stage.wave(if i % 2 == 0 then color2 else color, 30, 0.9) Stage.burst(color2, 60, 1.6, 34) end
				task.wait(math.random() * 0.25 + 0.16)
			end
		end)
	end
	if grade >= 6 then
		task.spawn(function()
			for _, p in ipairs(rings[3]) do tween(p, 0.5, { Transparency = 0.1 }) end
			while god == m do
				local c = Color3.fromHSV(clock * 0.25 % 1, 0.65, 1)
				for i, p in ipairs(rays) do p.Color = Color3.fromHSV((clock * 0.25 + i * 0.07) % 1, 0.7, 1) end
				for _, p in ipairs(rings[3]) do p.Color = c end
				rim.Color, floorGlow.Color = c, c
				task.wait()
			end
		end)
	end
end
function Stage.leave()
	if conn then conn:Disconnect() conn = nil end
	if god then god:Destroy() god = nil end
	set.Parent = nil
	tint.Enabled = false
	local cam = workspace.CurrentCamera
	cam.CameraType = Enum.CameraType.Custom
	cam.CFrame = saved.cf
	cam.FieldOfView = saved.fov
end
return Stage
