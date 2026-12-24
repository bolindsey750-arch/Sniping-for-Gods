--!nonstrict
-- Everything that is always on screen: Glory, luck, the menu, the rifle, the crosshair, tips and announcements.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Kit = require(script.Parent.Kit)
local NumberFormat = require(Shared.NumberFormat)
local Odds = require(Shared.Odds)
local Registry = require(Shared.GodRegistry)
local Rarities = require(Shared.Config.Rarities)
local Zones = require(Shared.Config.Zones)
local Snipers = require(Shared.Config.Snipers)
local Balance = require(Shared.Config.Balance)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local State = require(Client.Controllers.State)
local Sniper = require(Client.Controllers.Sniper)
local Walkers = require(Client.Controllers.Walkers)
local Sounds = require(Client.Controllers.Sounds)
local Hud = {}
local C, make, label = Kit.C, Kit.make, Kit.label
local CENTER = Enum.TextXAlignment.Center

local function pill(parent, icon, color, order)
	local f = make("Frame", { Size = UDim2.fromOffset(196, 42), BackgroundColor3 = C.night, LayoutOrder = order, Parent = parent })
	Kit.round(f)
	Kit.stroke(f, color, 2.5)
	label({ Text = icon, TextSize = 24, Size = UDim2.fromOffset(40, 40), TextXAlignment = CENTER, Position = UDim2.fromOffset(4, 1), Parent = f })
	local v = label({ TextSize = 23, TextColor3 = C.white, Size = UDim2.new(1, -52, 0, 26), Position = UDim2.fromOffset(46, 1), Parent = f, stroke = 2 })
	local s = label({ TextSize = 13, TextColor3 = color, Size = UDim2.new(1, -52, 0, 14), Position = UDim2.fromOffset(46, 24), Parent = f })
	return v, s
end

function Hud.build(gui, open)
	local hud = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = gui, Name = "Hud" })
	local short = workspace.CurrentCamera.ViewportSize.Y < 500
	local k = if short then 0.68 else 1

	-- money and luck, top right
	local right = make("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, if short then 8 else 56), Size = UDim2.fromOffset(196, 150), BackgroundTransparency = 1, Parent = hud })
	Kit.list(right, 8)
	make("UIScale", { Scale = k, Parent = right })
	local glory, income = pill(right, "💎", C.teal, 1)
	local luck, luckNote = pill(right, "🍀", C.green, 2)
	local found, foundNote = pill(right, "👑", C.gold, 3)
	local shown = State.data.glory
	local function money() income.Text = "+" .. NumberFormat.short(State.income()) .. " per second" end
	local function lucky()
		luck.Text = "x" .. NumberFormat.short(State.luck()) .. " luck"
		luckNote.Text = "bigger, rarer variants"
	end
	local function gods()
		found.Text = Odds.collection(State.data.index) .. " / " .. #Registry.Order
		foundNote.Text = "gods discovered"
	end
	State.on({ "placed", "gods", "index" }, money)
	State.on({ "sniper", "index" }, lucky)
	State.on("index", gods)
	money() lucky() gods()

	-- menu, left
	local left = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(160, 330), BackgroundTransparency = 1, Parent = hud, Name = "Menu" })
	Kit.grid(left, 72, 72, 10)
	make("UIScale", { Scale = k, Parent = left })
	local buttons = {}
	for i, b in ipairs({ { "Snipers", "🎯", "Rifles", C.red }, { "Gods", "👑", "My Gods", C.yellow }, { "Index", "📖", "Index", C.purple }, { "Zones", "🗺️", "Zones", C.green }, { "Temple", "🏛️", "Temple", C.blue }, { "Odds", "🎲", "Odds", C.teal }, { "Settings", "⚙️", "Settings", C.grey } }) do
		buttons[b[1]] = Kit.iconButton({ parent = left, icon = b[2], text = b[3], color = b[4], order = i, onClick = function() open(b[1]) end })
	end
	if State.admin then Kit.iconButton({ parent = left, icon = "🛠️", text = "Admin", color = C.ink, order = 9, onClick = function() open("Admin") end }) end
	local function dots()
		local d = State.data
		local nextRifle, nextZone, nextBase
		for _, id in ipairs(Snipers.Order) do if not d.snipers[id] then nextRifle = Snipers.Info[id].price break end end
		for _, id in ipairs(Zones.Order) do if not d.zones[id] then nextZone = Zones.Info[id].price break end end
		nextBase = Balance.Bases[d.baseLevel + 1]
		buttons.Snipers.dot.Visible = nextRifle ~= nil and d.glory >= nextRifle
		buttons.Zones.dot.Visible = nextZone ~= nil and d.glory >= nextZone
		local placed, all = State.count(d.placed), State.count(d.gods)
		buttons.Temple.dot.Visible = (nextBase ~= nil and d.glory >= nextBase.price) or (all > placed and placed < Balance.Bases[d.baseLevel].slots)
	end

	-- the rifle, bottom middle
	local rifle = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(300, 70), BackgroundColor3 = C.night, Parent = hud })
	Kit.corner(rifle, 18)
	Kit.stroke(rifle, C.gold, 3)
	make("UIScale", { Scale = k, Parent = rifle })
	local holder = make("Frame", { Size = UDim2.fromOffset(112, 62), Position = UDim2.fromOffset(6, 4), BackgroundTransparency = 1, Parent = rifle })
	local name = label({ TextSize = 18, TextColor3 = C.white, Size = UDim2.new(1, -128, 0, 22), Position = UDim2.fromOffset(122, 5), TextTruncate = Enum.TextTruncate.AtEnd, Parent = rifle, stroke = 2 })
	local stats = label({ TextSize = 14, TextColor3 = C.gold, Size = UDim2.new(1, -128, 0, 18), Position = UDim2.fromOffset(122, 26), Parent = rifle })
	local reload = Kit.bar({ parent = rifle, size = UDim2.new(1, -136, 0, 11), pos = UDim2.fromOffset(122, 49), color = C.green, back = C.ink })
	local function drawRifle()
		local info = State.sniper()
		Kit.clear(holder)
		Kit.sniperIcon(holder, info.id, nil, UDim2.fromScale(1, 1))
		name.Text = info.name
		stats.Text = "📏 " .. info.range .. "   🍀 x" .. info.luck
	end
	State.on("sniper", drawRifle)
	drawRifle()

	-- crosshair and scope
	local cross = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(34, 34), BackgroundTransparency = 1, Parent = hud, Name = "Crosshair" })
	for i = 0, 3 do
		local bar = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = if i % 2 == 0 then UDim2.fromOffset(3, 10) else UDim2.fromOffset(10, 3), Position = UDim2.fromScale(({ 0.5, 0.98, 0.5, 0.02 })[i + 1], ({ 0.02, 0.5, 0.98, 0.5 })[i + 1]), BackgroundColor3 = C.white, Parent = cross })
		Kit.stroke(bar, C.ink, 1.5)
	end
	local scope = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = gui, Name = "Scope", ZIndex = 0 })
	local glass = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.94, 0.94), BackgroundTransparency = 1, Parent = scope })
	make("UIAspectRatioConstraint", { AspectRatio = 1, Parent = glass })
	Kit.round(glass)
	make("UIStroke", { Thickness = 900, Color = Color3.fromHex("0A0818"), Parent = glass })
	local rim = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = glass })
	Kit.round(rim)
	Kit.stroke(rim, C.gold, 5)
	for _, s in ipairs({ { UDim2.new(0.42, 0, 0, 2), 0, 0.5 }, { UDim2.new(0.42, 0, 0, 2), 0.58, 0.5 }, { UDim2.new(0, 2, 0.42, 0), 0.5, 0 }, { UDim2.new(0, 2, 0.42, 0), 0.5, 0.58 } }) do
		make("Frame", { Size = s[1], Position = UDim2.fromScale(s[2], s[3]), BackgroundColor3 = C.ink, Parent = glass })
	end
	local aim = label({ TextSize = 20, TextColor3 = C.white, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 30), Size = UDim2.fromOffset(420, 24), TextXAlignment = CENTER, Parent = gui, stroke = 2.5, Name = "Aim" })

	-- tip of the day / tutorial, top middle
	local tip = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, if short then 6 else 14), Size = UDim2.fromOffset(430, 50), BackgroundColor3 = C.night, Parent = hud, Visible = false })
	Kit.corner(tip, 16)
	Kit.stroke(tip, C.gold, 3)
	make("UIScale", { Scale = k, Parent = tip })
	local tipText = label({ TextSize = 18, TextColor3 = C.white, Size = UDim2.new(1, -20, 1, 0), Position = UDim2.fromOffset(10, 0), TextXAlignment = CENTER, TextWrapped = true, Parent = tip })
	local how = if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then "Tap 🎯 to shoot, 🔭 to use your scope" else "Click to shoot. Right-click or Q uses your scope"
	local function guide()
		local d = State.data
		local text
		if d.tut == 0 then
			text = "🏹 Gods are crossing the Passage. " .. how .. "!"
		elseif d.tut == 1 then
			text = "🏛️ Open Temple and press Place best. Gods on display earn Glory!"
		elseif d.tut == 2 then
			if d.snipers.basic then State.act("tutorial", 3) return end
			text = "🎯 Save 💎 " .. Snipers.Info.basic.price .. " for the Bronze Longshot. Better rifles bring luck and range"
		elseif d.tut == 3 then
			if d.zones.desert then State.act("tutorial", 9) return end
			text = "🗺️ Save 💎 " .. NumberFormat.short(Zones.Info.desert.price) .. " to open the " .. Zones.Info.desert.name
		end
		tip.Visible = text ~= nil
		tipText.Text = text or ""
	end
	State.on({ "tut", "snipers", "zones" }, guide)
	guide()

	-- phones: big buttons for the right thumb
	if UserInputService.TouchEnabled then
		local function round(text, size, pos, color)
			local b = make("TextButton", { Text = text, TextSize = size * 0.5, AnchorPoint = Vector2.new(1, 1), Position = pos, Size = UDim2.fromOffset(size, size), BackgroundColor3 = color, BackgroundTransparency = 0.15, Parent = hud })
			Kit.round(b)
			Kit.stroke(b, C.white, 3)
			return b
		end
		local fire = round("🎯", 92, UDim2.new(1, -26, 1, -92), C.red)
		fire.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then Sniper.hold(true) end end)
		fire.InputEnded:Connect(function() Sniper.hold(false) end)
		round("🔭", 66, UDim2.new(1, -132, 1, -74), C.blue).Activated:Connect(Sniper.toggleScope)
	end

	-- announcements
	local news = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, if short then 58 else 78), Size = UDim2.fromOffset(620, 200), BackgroundTransparency = 1, Parent = gui, Name = "News", ZIndex = 5 })
	Kit.list(news, 6, nil, Enum.HorizontalAlignment.Center)
	make("UIScale", { Scale = k, Parent = news })
	local function announce(text: string, color: Color3, seconds: number)
		local f = make("Frame", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 40), BackgroundColor3 = C.night, Parent = news })
		Kit.round(f)
		Kit.pad(f, 20, 0)
		Kit.stroke(f, color, 3)
		label({ Text = text, TextSize = 19, TextColor3 = C.white, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), TextXAlignment = CENTER, Parent = f, stroke = 2 })
		Kit.pop(f, 0.6)
		task.delay(seconds, function() f:Destroy() end)
	end
	Hud.announce = announce
	State.toast = function(text, kind)
		announce(text, if kind == "bad" then C.red elseif kind == "good" then C.green else C.blue, 2.6)
		Sounds.play(if kind == "bad" then "error" else "pickup")
	end
	State.message("toast", function(m) State.toast(m.text, m.kind) end)
	State.message("feat", function(f)
		local info = Rarities.Info[Registry.Info[f.god].rarity]
		if f.userId == Players.LocalPlayer.UserId then
			while State.revealing do task.wait(0.1) end
		end
		announce("✨ " .. f.who .. " found " .. f.name .. "!  1 in " .. NumberFormat.short(f.odds), info.color, 7)
		Sounds.play("epic")
	end)
	State.message("omen", function(o)
		local god = Registry.Info[o.god]
		announce("⚡ " .. string.upper(god.rarity) .. "! " .. god.short .. " walks through the " .. string.gsub(Zones.Info[o.zone].name, "^The ", "") .. "!", Rarities.Info[god.rarity].color, 8)
		Sounds.play("boom", 0.7)
	end)
	local WHY = { range = "Too far away for this rifle", full = nil, locked = "That zone is still locked" }
	State.message("shot", function(why) if WHY[why] then State.toast(WHY[why], "bad") end end)

	State.on("revealing", function()
		hud.Visible = not State.revealing
		news.Visible = not State.revealing
	end)
	local player = Players.LocalPlayer
	RunService.RenderStepped:Connect(function(dt)
		local d = State.data
		shown += (d.glory - shown) * math.min(1, dt * 8)
		if math.abs(d.glory - shown) < 1 then shown = d.glory end
		glory.Text = NumberFormat.short(shown)
		scope.Visible = Sniper.scoped and not State.revealing
		cross.Visible = not Sniper.scoped and not State.menuOpen
		if Sniper.inputKind() == "mouse" and Sniper.pointerFree() then
			local m = UserInputService:GetMouseLocation()
			cross.Position = UDim2.fromOffset(m.X, m.Y)
		else
			cross.Position = UDim2.fromScale(0.5, 0.5)
		end
		local left = Sniper.readyAt - os.clock()
		reload(if left <= 0 then 1 else 1 - left / Sniper.delay, nil, true)
		local view = Walkers.target
		aim.Visible = Sniper.scoped and view ~= nil and not State.revealing
		if aim.Visible then
			local st = Walkers.status(view)
			local char = player.Character
			local far = if char and char.PrimaryPart and view.pos then math.floor((view.pos - char.PrimaryPart.Position).Magnitude) else 0
			aim.Text = view.god.short .. "  •  " .. view.god.rarity .. "  •  " .. far .. " studs" .. (if st == "range" then "  (range " .. State.sniper().range .. ")" elseif st == "locked" then "  🔒" else "")
			aim.TextColor3 = if st == "ok" then view.info.color else C.red
		end
	end)
	task.spawn(function()
		while true do
			dots()
			task.wait(1)
		end
	end)
	return hud
end
return Hud
