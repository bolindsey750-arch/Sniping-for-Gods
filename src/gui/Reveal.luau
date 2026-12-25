--!nonstrict
-- What a hit looks like from the player's side. Ordinary finds slide in as a card; anything special goes to the Loom
-- (Controllers/Stage): thread of fate, size, then the god itself with the true odds of exactly this result.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Kit = require(script.Parent.Kit)
local Odds = require(Shared.Odds)
local NumberFormat = require(Shared.NumberFormat)
local Registry = require(Shared.GodRegistry)
local Rarities = require(Shared.Config.Rarities)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local State = require(Client.Controllers.State)
local Sounds = require(Client.Controllers.Sounds)
local Stage = require(Client.Controllers.Stage)
local Walkers = require(Client.Controllers.Walkers)
local Effects = require(Client.Controllers.Effects)
local PartKit = require(Shared.PartKit)
local Reveal = { queue = {} }
local C, make, label = Kit.C, Kit.make, Kit.label
local CENTER = Enum.TextXAlignment.Center
local root, layer
local busy = false

function Reveal.grade(odds: number): number return math.clamp(math.floor(math.log10(math.max(1, odds)) + 1e-9), 0, 8) end
local function big(y, size, color, text, z)
	local l = label({ Text = text or "", TextSize = size, TextColor3 = color, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, y), Size = UDim2.new(1, 0, 0, size + 10), TextXAlignment = CENTER, Parent = layer, ZIndex = z or 3, stroke = 4 })
	make("UIScale", { Parent = l })
	return l
end
local function pop(l, from: number?)
	local s = l:FindFirstChildOfClass("UIScale")
	s.Scale = from or 1.9
	Kit.tween(s, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
end
local small = false

-- a card at the side for everyday finds
local cards
local function card(r, e)
	local god = Registry.Info[r.god]
	local info = Rarities.Info[god.rarity]
	local f = make("Frame", { Size = UDim2.fromOffset(270, 84), BackgroundColor3 = C.white, Parent = cards, LayoutOrder = -math.floor(os.clock() * 10) })
	Kit.corner(f, 16)
	Kit.stroke(f, info.color2, 3)
	Kit.gradient(f, C.card, info.color:Lerp(C.white, 0.45), 0)
	Kit.godIcon(f, r.god, UDim2.fromOffset(78, 80), UDim2.fromOffset(2, 2), { blessing = Rarities.Variants[r.variant].label })
	label({ Text = Odds.name(e), TextSize = 19, Size = UDim2.new(1, -90, 0, 22), Position = UDim2.fromOffset(84, 8), TextTruncate = Enum.TextTruncate.AtEnd, Parent = f })
	label({ Text = god.rarity .. "  •  1 in " .. NumberFormat.short(r.odds), TextSize = 16, TextColor3 = Kit.dark(info.color2, 0.25), Size = UDim2.new(1, -90, 0, 20), Position = UDim2.fromOffset(84, 31), Parent = f })
	label({ Text = if r.sold then "Sold for 💎 " .. NumberFormat.short(r.sold) else "+💎 " .. NumberFormat.short(Odds.income(e)) .. " per second", TextSize = 15, TextColor3 = C.soft, Size = UDim2.new(1, -90, 0, 20), Position = UDim2.fromOffset(84, 53), Parent = f })
	Kit.pop(f, 0.5)
	Sounds.play("capture", 0.9 + info.tier * 0.06)
	task.delay(3.6, function() f:Destroy() end)
end

local function loom(r, e)
	local god = Registry.Info[r.god]
	local info = Rarities.Info[god.rarity]
	local size, variant, thread = Rarities.Sizes[r.size], Rarities.Variants[r.variant], Rarities.Threads[r.thread]
	local grade = Reveal.grade(r.odds)
	State.revealing = true
	State.emit("revealing")
	layer = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = root, ZIndex = 2 })
	-- a quick fade hides the jump
	local fade = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), Parent = layer, ZIndex = 20 })
	Kit.tween(fade, 0.35, { BackgroundTransparency = 1 })
	for i, y in ipairs({ 0, 1 }) do -- cinema bars
		local b = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), BackgroundColor3 = Color3.new(), Parent = layer })
		Kit.tween(b, 0.4, { Size = UDim2.new(1, 0, 0.09, 0) })
	end
	Stage.enter()
	local k = if small then 0.62 else 1
	local skip = false
	local taps = UserInputService.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then skip = true end
	end)
	local function wait(t)
		local stop = os.clock() + (if skip then t * 0.25 else t)
		while os.clock() < stop do task.wait() end
	end

	-- 1. the thread of fate
	local head = big(0.2, 26 * k, C.white, if r.head then "HEAD SHOT  •  LUCK x2" else "THE FATES SPIN A THREAD")
	local value = big(0.3, 64 * k, C.white)
	local spins = 9 + math.random(0, 2)
	for i = 1, spins do
		local t = if i == spins then thread else Rarities.Threads[math.random(1, math.min(#Rarities.Threads, 2 + i // 3))]
		value.Text, value.TextColor3 = "LUCK x" .. t.mult, t.color
		pop(value, 1.25)
		Stage.thread(t.color)
		Sounds.play("coin", 0.7 + i * 0.06, 0.6)
		wait(0.045 + i * i * 0.0022)
	end
	head.Text, head.TextColor3 = string.upper(thread.name), thread.color
	pop(value, 1.6)
	Sounds.play(if r.thread >= 3 then "epic" else "buy", 0.8 + r.thread * 0.12)
	Stage.shake(0.3 * r.thread)
	wait(0.55)

	-- 2. how big does it grow?
	if r.size > 1 or r.variant > 1 then
		head.Text, head.TextColor3 = "SIZE", C.white
		local chances = Odds.sizes(r.luck * thread.mult)
		for step = 1, r.size do
			local s = Rarities.Sizes[step]
			local atLeast = 0
			for q = step, #chances do atLeast += chances[q] end
			value.Text, value.TextColor3 = string.upper(s.name) .. (if step > 1 then "!" else ""), s.color
			head.Text = if step > 1 then NumberFormat.oneIn(atLeast) else "SIZE"
			pop(value, 1.2 + step * 0.25)
			Stage.grow(step, s.color)
			Sounds.play("spawn", 0.6 + step * 0.22)
			wait(0.34 + step * 0.05)
		end
		wait(0.2)
	end
	-- the orb trembles before it breaks
	head.Text, value.Text = "", ""
	for i = 1, 3 + math.min(grade, 5) do
		Stage.shake(0.25 + i * 0.12)
		Stage.burst(info.color, 10 + i * 4, 0.8, 18)
		Sounds.play("hit", 0.7 + i * 0.12, 0.5)
		wait(0.13)
	end

	-- 3. the god
	skip = false
	Stage.show(r, info.color, info.color2, grade)
	Sounds.play(if grade >= 3 then "big" else "epic", 1.1 - grade * 0.04)
	if grade >= 4 then Sounds.play("boom", 0.8) end
	head:Destroy()
	value:Destroy()
	local title = big(0.13, 50 * k, if r.variant > 1 then variant.color else C.white, string.upper(Odds.name(e)))
	pop(title, 2.4)
	local rarity = big(0.205, 30 * k, info.color, string.upper(god.rarity))
	pop(rarity, 2)
	local tags = {}
	if r.first then table.insert(tags, "✨ NEW GOD") end
	if r.record then table.insert(tags, "🏆 YOUR RAREST EVER") end
	if r.head then table.insert(tags, "🎯 HEAD SHOT") end
	if r.distance >= 300 then table.insert(tags, "📏 " .. r.distance .. " STUDS") end
	big(0.258, 19 * k, C.gold, table.concat(tags, "   "))
	local odds = big(0.79, 62 * k, C.white, "1 in 1")
	local seconds = 0.45 + grade * 0.28
	local t0, lastTick = os.clock(), 0
	while true do
		local f = math.min(1, (os.clock() - t0) / (if skip then seconds * 0.3 else seconds))
		odds.Text = "1 in " .. NumberFormat.short(math.max(1, r.odds ^ (1 - (1 - f) ^ 2)))
		odds.TextColor3 = C.white:Lerp(if grade >= 6 then Color3.fromHSV(os.clock() % 1, 0.5, 1) else info.color, f)
		if os.clock() - lastTick > 0.05 then lastTick = os.clock() Sounds.play("coin", 0.7 + f * 0.9, 0.35) end
		if f >= 1 then break end
		task.wait()
	end
	pop(odds, 1.5)
	Stage.shake(0.3 + grade * 0.2)
	Sounds.play("buy", 1 + grade * 0.05)
	big(0.87, 22 * k, C.gold, if r.sold then "Sold for 💎 " .. NumberFormat.short(r.sold) else "+💎 " .. NumberFormat.short(Odds.income(e)) .. " per second in your temple")
	local hint = big(0.925, 16 * k, C.white, "Click to continue")
	hint.TextTransparency = 0.35
	skip = false
	local stop = os.clock() + 2.6 + grade * 0.7
	task.wait(0.25)
	skip = false
	while os.clock() < stop and not skip do task.wait() end
	taps:Disconnect()
	fade.BackgroundColor3 = Color3.fromHex("0E0B24")
	Kit.tween(fade, 0.16, { BackgroundTransparency = 0 })
	task.wait(0.17)
	Stage.leave()
	layer:Destroy()
	State.revealing = false
	State.emit("revealing")
end

-- Odds only climb. They start at the god's own chance and stop on the result that was rolled.
function Reveal.climb(fromOdds: number, toOdds: number): { number }
	local start = math.max(1, fromOdds)
	local goal = math.max(start, toOdds)
	local steps = { start }
	for _, mark in ipairs({ 10, 25, 50, 100, 250, 500, 1000, 2500, 5000, 10000, 25000, 50000, 1e5, 2.5e5, 5e5, 1e6, 2.5e6, 5e6, 1e7, 2.5e7, 5e7, 1e8, 2.5e8, 5e8, 1e9, 2.5e9, 5e9, 1e10 }) do
		if mark > start + 0.05 and mark < goal - 0.05 then table.insert(steps, mark) end
	end
	if goal > start + 0.05 then table.insert(steps, goal) end
	return steps
end

local function beams(pos: Vector3, color: Color3, scale: number)
	local made = {}
	for i = 1, 7 do
		local a = i / 7 * math.pi * 2
		local at = pos + Vector3.new(math.cos(a) * 4 * scale, 0, math.sin(a) * 4 * scale)
		local p = PartKit.part(workspace, { name = "SkyBeam", size = Vector3.new(1.4 * scale, 90 * scale, 1.4 * scale), cf = CFrame.new(at + Vector3.new(0, 45 * scale, 0)), color = color, mat = "Neon", alpha = 0.15 })
		table.insert(made, p)
	end
	local core = PartKit.part(workspace, { name = "SkyBeam", size = Vector3.new(2.4 * scale, 110 * scale, 2.4 * scale), cf = CFrame.new(pos + Vector3.new(0, 55 * scale, 0)), color = Color3.new(1, 1, 1), mat = "Neon", alpha = 0.05 })
	table.insert(made, core)
	return made
end

local function spotlight(r, e): boolean
	local view = r.walker and Walkers.views[r.walker]
	if not view then return false end
	local god = Registry.Info[r.god]
	local info = Rarities.Info[god.rarity]
	local grade = Reveal.grade(r.odds)
	local startOdds = math.max(1, 1 / math.max(god.spawn, 1e-12))
	local steps = Reveal.climb(startOdds, r.odds)
	State.revealing = true
	State.emit("revealing")
	view = Walkers.alone(r.walker) or view
	local cam = workspace.CurrentCamera
	local saved = { type = cam.CameraType, cf = cam.CFrame, fov = cam.FieldOfView }
	cam.CameraType = Enum.CameraType.Scriptable
	local pos = view.held or view.pos
	local scale = view.scale
	local zoomAt, orbit, punch = os.clock(), 0, 0
	local camConn = RunService.RenderStepped:Connect(function(dt)
		orbit += dt * 0.35
		punch *= math.exp(-dt * 7)
		local f = math.clamp((os.clock() - zoomAt) / 1.15, 0, 1)
		f = f * f * (3 - 2 * f)
		local grow = view.grow or 1
		local dist = (12 + 5 * grow) * scale
		local goal = CFrame.lookAt(pos + Vector3.new(-0.45 * dist + math.sin(orbit) * 1.4 * scale, (2.4 + grow) * scale, dist), pos + Vector3.new(0, 1.5 * scale * grow, 0))
		local shake = CFrame.Angles(punch * 0.01, punch * 0.012, 0)
		cam.CFrame = saved.cf:Lerp(goal, f) * shake
		cam.FieldOfView += ((36 - 2 * grow) - cam.FieldOfView) * math.min(1, dt * 4)
	end)
	Reveal.camConn = camConn

	layer = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = root, ZIndex = 2 })
	local k = if small then 0.62 else 1
	local odds = big(0.16, 54 * k, C.white, "1 in " .. NumberFormat.short(steps[1]))
	local note = big(0.24, 22 * k, info.color, string.upper(god.short))
	local glow = Instance.new("Highlight")
	glow.FillColor, glow.OutlineColor = info.color, info.color2
	glow.FillTransparency, glow.OutlineTransparency = 0.82, 0.35
	glow.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	glow.Parent = view.model
	local lamp = PartKit.light(view.root, info.color, 10 * scale, 0.4)
	local sky = nil
	local skip = false
	local taps = UserInputService.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.ButtonA then skip = true end
	end)
	local function wait(t)
		local stop = os.clock() + (if skip then t * 0.25 else t)
		while os.clock() < stop do task.wait() end
	end
	local grow = 1
	local function showStep(value: number, step: number, total: number)
		odds.Text = "1 in " .. NumberFormat.short(value)
		odds.TextColor3 = C.white:Lerp(info.color, step / math.max(1, total))
		pop(odds, 1.25)
		if step > 1 then
			grow *= 1.12
			Walkers.grow(r.walker, grow)
		end
		local power = step / math.max(1, total)
		glow.FillTransparency = 0.82 - power * 0.55
		glow.OutlineTransparency = 0.35 - power * 0.3
		lamp.Brightness = 0.4 + power * (1.6 + grade * 0.5)
		lamp.Range = (10 + power * 22 + grade * 3) * scale
		punch = 0.4 + power * 1.4
		Effects.shockwave(pos, info.color, (6 + power * 16) * scale * grow)
		Effects.burst(pos + Vector3.new(0, 2 * scale, 0), info.color, 16 + step * 6, 0.8 * scale, 18 + step * 3)
		if power > 0.55 then Effects.pillar(pos, info.color2, 0.45, 1.2 * scale * grow) end
		Sounds.play("coin", 0.75 + power * 0.5, 0.45)
		wait(0.34)
	end
	for i, value in ipairs(steps) do showStep(value, i, #steps) end
	-- size climbs the same way: each step is bigger, and the aura gets stronger
	if r.size > 1 then
		note.Text = "SIZE"
		for step = 2, r.size do
			local s = Rarities.Sizes[step]
			note.Text, note.TextColor3 = string.upper(s.name), s.color
			grow *= s.scale / Rarities.Sizes[step - 1].scale
			Walkers.grow(r.walker, grow)
			lamp.Brightness += 0.55
			lamp.Color = s.color
			glow.FillColor, glow.OutlineColor = s.color, s.color
			punch = 0.8 + step * 0.25
			Effects.shockwave(pos, s.color, (10 + step * 5) * scale * grow)
			Effects.burst(pos, s.color, 24 + step * 8, scale, 22)
			Effects.pillar(pos, s.color, 0.5, 1.6 * scale)
			Sounds.play("spawn", 0.7 + step * 0.15)
			wait(0.42)
		end
	end
	if r.variant > 1 then
		local variant = Rarities.Variants[r.variant]
		note.Text, note.TextColor3 = string.upper(variant.label ~= "" and variant.label or "VARIANT"), variant.color
		grow *= 1.08
		Walkers.grow(r.walker, grow)
		lamp.Brightness += 1
		lamp.Color = variant.color
		glow.FillColor, glow.OutlineColor = variant.color, variant.color
		punch = 1.2
		Effects.burst(pos, variant.color, 40, 1.4 * scale, 28)
		Effects.shockwave(pos, variant.color, 22 * scale * grow)
		wait(0.45)
	end
	if r.odds >= 10000 or grade >= 4 then
		sky = beams(pos, info.color, scale * grow)
		for i = 1, 3 + grade do
			Effects.pillar(pos + Vector3.new(math.cos(i) * 3 * scale, 0, math.sin(i) * 3 * scale), if i % 2 == 0 then info.color else info.color2, 0.8, 2.2 * scale)
		end
		Effects.burst(pos, Color3.new(1, 1, 1), 60, 1.8 * scale, 36)
		punch = 1.8
		Sounds.play("boom", 0.85)
		wait(1.1)
	end
	note.Text = string.upper(Odds.name(e))
	big(0.86, 20 * k, C.gold, if r.sold then "Sold for 💎 " .. NumberFormat.short(r.sold) else "+💎 " .. NumberFormat.short(Odds.income(e)) .. " per second")
	local hint = big(0.93, 16 * k, C.white, "Click to continue")
	hint.TextTransparency = 0.35
	skip = false
	local stop = os.clock() + 1.8 + grade * 0.25
	while os.clock() < stop and not skip do task.wait() end
	taps:Disconnect()
	camConn:Disconnect()
	Reveal.camConn = nil
	if sky then for _, p in ipairs(sky) do p:Destroy() end end
	glow:Destroy()
	lamp:Destroy()
	layer:Destroy()
	layer = nil
	Walkers.release()
	cam.CameraType = saved.type
	cam.CFrame = saved.cf
	cam.FieldOfView = saved.fov
	State.revealing = false
	State.emit("revealing")
	return true
end

local function run()
	if busy then return end
	busy = true
	while #Reveal.queue > 0 do
		local r = table.remove(Reveal.queue, 1)
		local e = { g = r.god, s = r.size, v = r.variant }
		local special = r.odds >= (if State.data.settings.quick then 2000 else 60) or (r.first and not State.data.settings.quick) or r.size >= 4 or r.variant >= 4
		if r.walker and Walkers.views[r.walker] then
			local ok, err = pcall(spotlight, r, e)
			if not ok then
				warn("[Reveal]", err)
				State.revealing = false
				State.emit("revealing")
				pcall(Walkers.release)
				if Reveal.camConn then Reveal.camConn:Disconnect() Reveal.camConn = nil end
				if layer then layer:Destroy() end
				local cam = workspace.CurrentCamera
				cam.CameraType = Enum.CameraType.Custom
			end
		elseif special then
			local ok, err = pcall(loom, r, e)
			if not ok then
				warn("[Reveal]", err)
				State.revealing = false
				State.emit("revealing")
				pcall(Stage.leave)
				if layer then layer:Destroy() end
			end
		else
			card(r, e)
		end
	end
	busy = false
end

function Reveal.start(gui)
	small = workspace.CurrentCamera.ViewportSize.Y < 500
	root = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = gui, Name = "Reveal", ZIndex = 30 })
	cards = make("Frame", { Size = UDim2.fromOffset(270, 300), Position = UDim2.new(1, -286, 0.34, 0), BackgroundTransparency = 1, Parent = gui, Name = "Cards" })
	Kit.list(cards, 8)
	if small then make("UIScale", { Scale = 0.75, Parent = cards }) end
	State.message("reveal", function(r)
		table.insert(Reveal.queue, r)
		run()
	end)
end
return Reveal
