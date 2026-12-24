--!nonstrict
-- What a hit looks like from the player's side. Ordinary finds slide in as a card; anything special goes to the Loom
-- (Controllers/Stage): thread of fate, size, then the god itself with the true odds of exactly this result.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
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

local function run()
	if busy then return end
	busy = true
	while #Reveal.queue > 0 do
		local r = table.remove(Reveal.queue, 1)
		local e = { g = r.god, s = r.size, v = r.variant }
		local special = r.odds >= (if State.data.settings.quick then 2000 else 60) or (r.first and not State.data.settings.quick) or r.size >= 4 or r.variant >= 4
		if special then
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
