--!nonstrict
-- Always-on interface. Left: menus. Right: money, luck, events. Top: zone, goal, announcements. Bottom: rifle.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NumberFormat = require(Shared.NumberFormat)
local Formulas = require(Shared.Formulas)
local Cfg = Shared.Config
local Zones, Events, Seasons, Economy = require(Cfg.Zones), require(Cfg.Events), require(Cfg.Seasons), require(Cfg.Economy)
local Snipers, Quests, Gods, Upgrades, Bases = require(Cfg.Snipers), require(Cfg.Quests), require(Cfg.Gods), require(Cfg.Upgrades), require(Cfg.Bases)
local Kit = require(script.Parent.Kit)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local State = require(Client.Controllers.State)
local Sniper = require(Client.Controllers.Sniper)
local GodView = require(Client.Controllers.GodView)
local Sounds = require(Client.Controllers.Sounds)
local C, make, label = Kit.C, Kit.make, Kit.label
local short = NumberFormat.short
local Hud = {}
local hex = Color3.fromHex

local function pill(parent, order, icon, color, w, onClick)
	local b = make("TextButton", { Size = UDim2.fromOffset(w, 44), BackgroundColor3 = hex("2B1B54"), BackgroundTransparency = 0.12, LayoutOrder = order, Parent = parent, Name = icon })
	Kit.round(b)
	Kit.stroke(b, color, 3)
	label({ Text = icon, TextSize = 27, Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(4, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = b })
	local t = label({ TextSize = 23, TextColor3 = C.white, Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(50, 0), Parent = b, stroke = 2.2 })
	if onClick then b.Activated:Connect(function() Sounds.play("click") onClick() end) end
	return t, b
end

-- the most useful thing to save for right now
local function nextGoal()
	local d = State.data
	local options = {}
	local owned = 1
	for i, id in ipairs(Snipers.Order) do if d.snipers[id] then owned = i end end
	local nextSniper = Snipers.Info[Snipers.Order[owned + 1]]
	if nextSniper then table.insert(options, { icon = nextSniper.icon, text = nextSniper.name, cost = nextSniper.price, panel = "Shop" }) end
	for _, id in ipairs(Zones.Order) do
		local z = Zones.Info[id]
		if not d.zones[id] then
			if d.rebirths >= z.rebirths then table.insert(options, { icon = z.icon, text = "Unlock " .. z.name, cost = z.price, panel = "Map" }) end
			break
		end
	end
	local base = Bases.Levels[d.baseLevel + 1]
	if base then table.insert(options, { icon = "🏠", text = base.slots .. " pedestals", cost = base.price, panel = "Base" }) end
	table.insert(options, { icon = "⭐", text = "Ascend", cost = Formulas.rebirthCost(d.rebirths), panel = "Rebirth" })
	table.sort(options, function(a, b) return a.cost < b.cost end)
	return options[1]
end

function Hud.build(gui, openPanel)
	local touch = UserInputService.TouchEnabled
	local layer = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui, Name = "Hud" })
	local scales = {}
	local function region(anchor, pos, size)
		local f = make("Frame", { BackgroundTransparency = 1, AnchorPoint = anchor, Position = pos, Size = size, Parent = layer })
		table.insert(scales, make("UIScale", { Parent = f }))
		return f
	end

	-- LEFT -----------------------------------------------------------------------------------------
	local left = region(Vector2.new(0, 0.5), UDim2.new(0, 14, 0.52, 0), UDim2.fromOffset(160, 336))
	Kit.grid(left, 74, 74, 11)
	local menu = {}
	for i, m in ipairs({
		{ "Shop", "🛒", "Shop", C.red }, { "Gods", "👑", "Gods", C.yellow }, { "Upgrades", "⚡", "Upgrade", C.green }, { "Quests", "📜", "Quests", C.orange },
		{ "Rebirth", "⭐", "Ascend", C.purple }, { "Map", "🗺️", "Map", C.teal }, { "Base", "🏠", "Base", C.blue }, { "Trade", "🤝", "Trade", C.pink },
	}) do
		menu[m[1]] = Kit.iconButton({ parent = left, icon = m[2], text = m[3], color = m[4], px = 74, order = i, onClick = function() openPanel(m[1]) end })
	end

	-- RIGHT ----------------------------------------------------------------------------------------
	local right = region(Vector2.new(1, 0), UDim2.new(1, -14, 0, 62), UDim2.fromOffset(212, 420))
	Kit.list(right, 8, nil, Enum.HorizontalAlignment.Right)
	local glory = pill(right, 1, "💎", C.teal, 212, function() openPanel("Upgrades") end)
	local income = label({ TextSize = 16, TextColor3 = hex("B8FFE0"), Size = UDim2.fromOffset(200, 16), TextXAlignment = Enum.TextXAlignment.Right, LayoutOrder = 2, Parent = right, stroke = 2 })
	local luck = pill(right, 3, "🍀", C.green, 176, function() openPanel("Odds") end)
	local stars = pill(right, 4, "⭐", C.yellow, 130, function() openPanel("Rebirth") end)
	local eventCards = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(212, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 5, Parent = right })
	Kit.list(eventCards, 6, nil, Enum.HorizontalAlignment.Right)
	local small = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(212, 62), LayoutOrder = 6, Parent = right })
	local row = Kit.list(small, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right)
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	if State.admin then Kit.iconButton({ parent = small, icon = "🛠️", text = "Admin", color = C.ink, px = 58, textSize = 13, order = 1, onClick = function() openPanel("Admin") end }) end
	Kit.iconButton({ parent = small, icon = "⚙️", text = "Settings", color = C.grey, px = 58, textSize = 12, order = 2, onClick = function() openPanel("Settings") end })
	local daily = Kit.iconButton({ parent = small, icon = "🎁", text = "Rewards", color = C.pink, px = 58, textSize = 12, order = 3, onClick = function() openPanel("Rewards") end })

	-- TOP ------------------------------------------------------------------------------------------
	local top = region(Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 10), UDim2.fromOffset(380, 92))
	Kit.list(top, 6, nil, Enum.HorizontalAlignment.Center)
	local zoneTag = label({ TextSize = 24, TextColor3 = C.white, Size = UDim2.fromOffset(380, 28), TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 1, Parent = top, stroke = 2.8 })
	local goalButton = make("TextButton", { Size = UDim2.fromOffset(330, 34), BackgroundColor3 = hex("2B1B54"), BackgroundTransparency = 0.12, LayoutOrder = 2, Parent = top, Name = "Goal" })
	Kit.round(goalButton)
	Kit.stroke(goalButton, C.yellow, 2.5)
	local goalSet = Kit.bar({ parent = goalButton, size = UDim2.new(1, -8, 1, -8), pos = UDim2.fromOffset(4, 4), color = C.orange, back = hex("463473"), textSize = 16 })
	local goalPanel = "Shop"
	goalButton.Activated:Connect(function() Sounds.play("click") openPanel(goalPanel) end)
	local lockButton = Kit.button({ parent = top, text = "", size = UDim2.fromOffset(330, 46), color = C.green, order = 3, onClick = function() openPanel("Map") end })
	lockButton.frame.Visible = false

	-- BOTTOM: rifle card ------------------------------------------------------------------------------
	local bottom = region(Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -12), UDim2.fromOffset(470, 84))
	local card = make("TextButton", { Size = UDim2.fromOffset(300, 74), Position = UDim2.new(0.5, 0, 1, 0), AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = hex("2B1B54"), BackgroundTransparency = 0.1, Parent = bottom, Name = "Rifle" })
	Kit.corner(card, 18)
	Kit.stroke(card, C.blue, 3)
	card.Activated:Connect(function() openPanel("Shop") end)
	local rifleIcon
	local rifleName = label({ TextSize = 19, TextColor3 = C.white, Size = UDim2.new(1, -132, 0, 22), Position = UDim2.fromOffset(124, 8), Parent = card, stroke = 2, TextTruncate = Enum.TextTruncate.AtEnd })
	local rifleStats = label({ TextSize = 15, TextColor3 = hex("CFC4F2"), Size = UDim2.new(1, -132, 0, 18), Position = UDim2.fromOffset(124, 30), Parent = card })
	local reload = Kit.bar({ parent = card, size = UDim2.new(1, -140, 0, 12), pos = UDim2.fromOffset(124, 53), color = C.green, back = hex("463473") })
	local potions = {}
	for i, k in ipairs({ { "luck", "🍀", C.green }, { "glory", "🧪", C.teal } }) do
		local b = make("TextButton", { Size = UDim2.fromOffset(66, 66), Position = UDim2.new(if i == 1 then 0 else 1, if i == 1 then 0 else -66, 1, -70), BackgroundColor3 = C.white, Parent = bottom, Name = k[1] })
		Kit.corner(b, 16)
		Kit.stroke(b, C.ink, 3)
		Kit.gradient(b, Kit.lite(k[3], 0.45), k[3])
		label({ Text = k[2], TextSize = 32, Size = UDim2.new(1, 0, 0.7, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = b })
		potions[k[1]] = label({ TextSize = 15, TextColor3 = C.white, Size = UDim2.new(1, 0, 0.32, 0), Position = UDim2.fromScale(0, 0.66), TextXAlignment = Enum.TextXAlignment.Center, Parent = b, stroke = 2 })
		b.Activated:Connect(function()
			local ok, text = State.act("potion", k[1])
			if ok then
				Sounds.play("buy")
				State.toast(text, "good")
			end
		end)
	end
	local streak = label({ TextSize = 24, TextColor3 = C.yellow, Size = UDim2.fromOffset(300, 28), Position = UDim2.new(0.5, -150, 0, -34), TextXAlignment = Enum.TextXAlignment.Center, Parent = bottom, stroke = 2.8 })

	-- CROSSHAIR AND SCOPE --------------------------------------------------------------------------------
	local cross = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(40, 40), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Parent = layer, Name = "Cross" })
	local crossParts = {}
	for i, d in ipairs({ { 0.5, 0, 4, 12 }, { 0.5, 1, 4, 12 }, { 0, 0.5, 12, 4 }, { 1, 0.5, 12, 4 } }) do
		local f = make("Frame", { Size = UDim2.fromOffset(d[3], d[4]), AnchorPoint = Vector2.new(d[1], d[2]), Position = UDim2.fromScale(d[1], d[2]), BackgroundColor3 = C.white, Parent = cross })
		Kit.round(f)
		Kit.stroke(f, C.ink, 1.5)
		crossParts[i] = f
	end
	local dot = make("Frame", { Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = C.white, Parent = cross })
	Kit.round(dot)
	local hitmark = label({ Text = "X", TextSize = 46, TextColor3 = C.white, Size = UDim2.fromOffset(60, 60), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), TextXAlignment = Enum.TextXAlignment.Center, TextTransparency = 1, Parent = cross })

	local scope = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = layer, Name = "Scope", ZIndex = 0 })
	local lens = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.86, 0.86), Parent = scope })
	make("UIAspectRatioConstraint", { AspectRatio = 1, Parent = lens })
	Kit.round(lens)
	-- a very thick rounded border blacks out everything outside the lens
	Kit.stroke(lens, Color3.fromRGB(10, 6, 20), 1400)
	local rim = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = lens })
	Kit.round(rim)
	local rimStroke = Kit.stroke(rim, C.blue, 5)
	for _, d in ipairs({ { 0.5, 0.2, 2, 0.4 }, { 0.5, 0.8, 2, 0.4 }, { 0.2, 0.5, 0.4, 2 }, { 0.8, 0.5, 0.4, 2 } }) do
		make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(d[1], d[2]), Size = if d[3] == 2 then UDim2.new(0, 2, d[4], 0) else UDim2.new(d[3], 0, 0, 2), BackgroundColor3 = Color3.fromRGB(10, 6, 20), BackgroundTransparency = 0.25, Parent = lens })
	end
	local rangeText = label({ TextSize = 20, TextColor3 = C.white, Size = UDim2.fromOffset(200, 24), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.86), TextXAlignment = Enum.TextXAlignment.Center, Parent = lens, stroke = 2 })

	-- TOUCH CONTROLS ----------------------------------------------------------------------------------------
	local controls
	if touch then
		controls = region(Vector2.new(1, 1), UDim2.new(1, -118, 1, -18), UDim2.fromOffset(230, 200))
		local function round(px, pos, icon, text, color)
			local b = make("TextButton", { Size = UDim2.fromOffset(px, px), Position = pos, BackgroundColor3 = C.white, BackgroundTransparency = 0.1, Parent = controls, Name = text })
			Kit.round(b)
			Kit.stroke(b, C.ink, 4)
			Kit.gradient(b, Kit.lite(color, 0.35), color)
			label({ Text = icon, TextSize = px * 0.42, Size = UDim2.new(1, 0, 0.66, 0), Position = UDim2.fromScale(0, 0.06), TextXAlignment = Enum.TextXAlignment.Center, Parent = b })
			label({ Text = text, TextSize = px * 0.17, TextColor3 = C.white, Size = UDim2.new(1, 0, 0.2, 0), Position = UDim2.fromScale(0, 0.66), TextXAlignment = Enum.TextXAlignment.Center, Parent = b, stroke = 2 })
			return b
		end
		local fire = round(124, UDim2.fromOffset(96, 70), "🎯", "FIRE", C.red)
		fire.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then Sniper.hold(true) end end)
		fire.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then Sniper.hold(false) end end)
		local zoom = round(84, UDim2.fromOffset(0, 104), "🔭", "SCOPE", C.blue)
		zoom.Activated:Connect(Sniper.toggleScope)
	end

	-- pins that point at Legendary-and-better gods off screen
	local pins = {}
	local pinLayer = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = layer, Name = "Pins" })

	-- UPDATES -----------------------------------------------------------------------------------------------
	local shownGlory = State.data.glory
	local function refreshMoney()
		local d = State.data
		stars.Text = short(d.starsLeft)
		local s = State.stats()
		luck.Text = "x" .. short(math.floor(s.luck * 10) / 10) .. " luck"
		income.Text = "+" .. short(State.income()) .. "/s"
		local g = nextGoal()
		goalPanel = g.panel
		goalSet(d.glory / math.max(g.cost, 1), g.icon .. " " .. g.text .. "  💎 " .. short(g.cost))
	end
	State.on({ "glory", "starsLeft", "upgrades", "stars", "events", "boosts", "placed", "index", "sniper", "charmsOn", "snipers", "zones", "baseLevel", "rebirths" }, refreshMoney)
	local function refreshRifle()
		local d = State.data
		local s = State.stats()
		if rifleIcon then rifleIcon:Destroy() end
		rifleIcon = Kit.sniperIcon(card, d.sniper, d.skin, UDim2.fromOffset(112, 60), UDim2.fromOffset(6, 7))
		rifleName.Text = s.sniper.icon .. " " .. s.sniper.name
		rifleStats.Text = string.format("💥%s  🔭%d", short(s.power), s.range)
		rimStroke.Color = s.sniper.style.glow
	end
	State.on({ "sniper", "skin" }, refreshRifle)
	State.on({ "upgrades", "stars", "charmsOn" }, function()
		local s = State.stats()
		rifleStats.Text = string.format("💥%s  🔭%d", short(s.power), s.range)
	end)
	local function refreshPotions()
		for k, l in pairs(potions) do
			local left = (State.data.boosts[k] or 0) - os.time()
			l.Text = if left > 0 then NumberFormat.time(left) else "x" .. State.data.potions[k]
		end
	end
	local function refreshZone()
		local z = Zones.Info[State.zone]
		if not z then return end
		zoneTag.Text = z.icon .. " " .. z.name
		lockButton.frame.Visible = State.zoneLocked == true
		goalButton.Visible = not State.zoneLocked
		if State.zoneLocked then lockButton.setText(if State.data.rebirths < z.rebirths then "🔒 Ascend " .. z.rebirths .. "x to hunt here" else "🔒 Unlock to hunt here: 💎 " .. short(z.price)) end
	end
	State.on({ "zone", "zones" }, refreshZone)

	local function eventCard(icon, name, color, ends, order, click)
		local f = make("TextButton", { Size = UDim2.fromOffset(204, 42), BackgroundColor3 = C.white, LayoutOrder = order, Parent = eventCards, Name = name })
		Kit.corner(f, 14)
		Kit.stroke(f, C.ink, 2.5)
		Kit.gradient(f, Kit.lite(color, 0.2), color, 0)
		label({ Text = icon, TextSize = 24, Size = UDim2.fromOffset(38, 42), TextXAlignment = Enum.TextXAlignment.Center, Parent = f })
		label({ Text = name, TextSize = 15, TextColor3 = C.white, Size = UDim2.new(1, -44, 0, 20), Position = UDim2.fromOffset(40, 3), Parent = f, stroke = 2, TextTruncate = Enum.TextTruncate.AtEnd })
		local timer = label({ TextSize = 14, TextColor3 = C.white, Size = UDim2.new(1, -44, 0, 16), Position = UDim2.fromOffset(40, 22), Parent = f, stroke = 2 })
		f:SetAttribute("Ends", ends)
		f.Activated:Connect(function() openPanel(click) end)
		return timer
	end
	local timers = {}
	local function refreshEvents()
		Kit.clear(eventCards)
		timers = {}
		local main = State.season.main
		if main then
			local look = Seasons.Info[State.season.look]
			timers[#timers + 1] = { l = eventCard(look.icon, look.name, look.color, State.season.ends, 1, "Event"), ends = State.season.ends, unix = true }
		end
		for i, e in ipairs(State.events.list) do
			local info = Events.Info[e.id]
			timers[#timers + 1] = { l = eventCard(info.icon, info.name, info.color, e.ends, 1 + i, "Odds"), ends = e.ends }
		end
		if State.events.weekend then
			local l = eventCard(Events.Weekend.icon, Events.Weekend.name, C.green, nil, 40, "Odds")
			l.Text = "x" .. Events.Weekend.luck .. " luck all weekend"
		end
		if #State.events.list == 0 and State.events.nextAuto then
			timers[#timers + 1] = { l = eventCard("🎉", "Next event", C.purple, State.events.nextAuto, 50, "Event"), ends = State.events.nextAuto }
		end
	end
	State.on({ "events", "season" }, refreshEvents)

	local function refreshDots()
		local d = State.data
		local questReady = false
		local lookup = {}
		for _, g in ipairs({ Quests.Daily, Quests.Weekly, Quests.Season }) do for _, q in ipairs(g) do lookup[q.id] = q.goal end end
		for _, l in ipairs({ d.quests.daily, d.quests.weekly, d.quests.seasonal }) do
			for _, q in ipairs(l) do if not q.done and q.n >= (lookup[q.id] or math.huge) then questReady = true end end
		end
		menu.Quests.dot.Visible = questReady
		menu.Rebirth.dot.Visible = d.glory >= Formulas.rebirthCost(d.rebirths)
		local cheap = false
		for id, u in pairs(Upgrades.Info) do
			local l = d.upgrades[id] or 0
			if l < u.max and d.glory >= Formulas.upgradeCost(id, l) * 1.5 then cheap = true end
		end
		menu.Upgrades.dot.Visible = cheap
		local slots, used = Formulas.slots(d, d.passes), State.count(d.placed)
		menu.Base.dot.Visible = used < slots and State.count(d.gods) > used
		local gift = os.time() // 86400 > d.daily.last
		for i, g in ipairs(Quests.Playtime) do if d.play.seconds >= g.minutes * 60 and not d.play.claimed["g" .. i] then gift = true end end
		daily.dot.Visible = gift
	end

	State.on("streak", function() streak.Text = if Sniper.streak >= 3 then "🔥 " .. Sniper.streak .. " IN A ROW! +" .. math.floor(math.min(Sniper.streak, Economy.StreakMax) * Economy.StreakPer * 100) .. "%" else "" if Sniper.streak >= 3 then Kit.pop(streak, 1.25) end end)
	State.on("scope", function()
		scope.Visible = Sniper.scoped
		cross.Visible = not Sniper.scoped
		top.Visible = not Sniper.scoped
		left.Visible, right.Visible, bottom.Visible = not Sniper.scoped, not Sniper.scoped, not Sniper.scoped or touch
		if Sniper.scoped then Kit.pop(lens, 1.15) end
	end)
	State.on("target", function()
		local v = GodView.target
		local color = if v then v.info.color else C.white
		for _, f in ipairs(crossParts) do f.BackgroundColor3 = color end
		dot.BackgroundColor3 = color
	end)
	State.hitmark = function(color)
		hitmark.TextColor3, hitmark.TextTransparency = color, 0
		Kit.tween(hitmark, 0.3, { TextTransparency = 1 })
	end

	local tick, lastReload = 0, 0
	RunService.RenderStepped:Connect(function(dt)
		tick += dt
		-- numbers roll up instead of jumping
		local goal = State.data.glory
		shownGlory += (goal - shownGlory) * math.min(1, dt * 10)
		if math.abs(goal - shownGlory) < 1 then shownGlory = goal end
		glory.Text = short(shownGlory)
		local left01 = 1 - (Sniper.readyAt - os.clock()) / math.max(Sniper.delay, 0.05)
		if left01 < 1 or lastReload < 1 then reload(left01, nil, true) end
		lastReload = left01
		local kind = Sniper.inputKind()
		if not Sniper.scoped and kind == "mouse" then
			local m = UserInputService:GetMouseLocation()
			cross.Position = UDim2.fromOffset(m.X, m.Y)
		else
			cross.Position = UDim2.fromScale(0.5, 0.5)
		end
		if Sniper.scoped then
			local v = GodView.target
			local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character.PrimaryPart
			rangeText.Text = if v and v.pos and root then math.floor((v.pos - root.Position).Magnitude) .. " studs" else ""
		end
		-- pins
		local cam = workspace.CurrentCamera
		local size = cam.ViewportSize
		local used = {}
		for id, v in pairs(GodView.views) do
			if v.info.tier >= 5 and v.pos and not v.s.lair then
				local p = cam:WorldToViewportPoint(v.pos)
				local off = p.Z < 0 or p.X < 40 or p.X > size.X - 40 or p.Y < 40 or p.Y > size.Y - 40
				if off then
					local pin = pins[id]
					if not pin then
						pin = make("Frame", { Size = UDim2.fromOffset(58, 58), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = v.info.color, Parent = pinLayer })
						Kit.round(pin)
						Kit.stroke(pin, C.ink, 3)
						label({ Text = "👑", TextSize = 28, Size = UDim2.new(1, 0, 0.7, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = pin })
						label({ Name = "Dist", TextSize = 13, TextColor3 = C.white, Size = UDim2.new(1, 0, 0.3, 0), Position = UDim2.fromScale(0, 0.64), TextXAlignment = Enum.TextXAlignment.Center, Parent = pin, stroke = 2 })
						pins[id] = pin
					end
					used[id] = true
					local center = size / 2
					local d = Vector2.new(p.X, p.Y) - center
					if p.Z < 0 then d = -d end
					if d.Magnitude < 1 then d = Vector2.new(0, 1) end
					local k = math.min((size.X / 2 - 210) / math.max(math.abs(d.X), 1), (size.Y / 2 - 110) / math.max(math.abs(d.Y), 1))
					pin.Position = UDim2.fromOffset(center.X + d.X * k, center.Y + d.Y * k)
					pin.Dist.Text = math.floor((v.pos - cam.CFrame.Position).Magnitude)
				end
			end
		end
		for id, pin in pairs(pins) do
			if not used[id] then
				pin:Destroy()
				pins[id] = nil
			end
		end
		if tick > 0.5 then
			tick = 0
			refreshPotions()
			refreshDots()
			for _, t in ipairs(timers) do
				if t.ends then t.l.Text = NumberFormat.time(t.ends - (if t.unix then os.time() else State.now())) else t.l.Text = "On now!" end
			end
		end
	end)

	-- SIZE: one design scaled to fit any screen, bigger on touch
	local function resize()
		local v = workspace.CurrentCamera.ViewportSize
		local k = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.5, 1.5)
		if touch then k = math.clamp(math.min(v.X / 1050, v.Y / 520), 0.55, 1.35) end
		for _, s in ipairs(scales) do s.Scale = k end
		if touch then
			-- keep the rifle card clear of the thumbs
			bottom.UIScale.Scale = k * 0.78
			bottom.Position = UDim2.new(0.5, -84 * k, 1, -8)
			right.Position = UDim2.new(1, -14, 0, 14)
			-- and leave the bottom left corner free for the thumbstick
			left.UIScale.Scale = k * 0.82
			left.Position = UDim2.new(0, 14, 0.42, 0)
		end
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
	resize()
	refreshMoney() refreshRifle() refreshPotions() refreshZone() refreshEvents() refreshDots()
	return layer
end
return Hud
