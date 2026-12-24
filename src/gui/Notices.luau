--!nonstrict
-- Everything that pops up: toasts, rewards, capture reveals and server-wide announcements.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NumberFormat = require(Shared.NumberFormat)
local Cfg = Shared.Config
local Gods, Rarities, Zones, Events = require(Cfg.Gods), require(Cfg.Rarities), require(Cfg.Zones), require(Cfg.Events)
local Formulas = require(Shared.Formulas)
local Kit = require(script.Parent.Kit)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local State = require(Client.Controllers.State)
local Sounds = require(Client.Controllers.Sounds)
local Effects = require(Client.Controllers.Effects)
local Sniper = require(Client.Controllers.Sniper)
local C, make, label = Kit.C, Kit.make, Kit.label
local short = NumberFormat.short
local Center = Enum.TextXAlignment.Center
local Notices = {}
local gui

local TOAST = { info = C.blue, good = C.green, bad = C.red, rare = C.yellow }
function Notices.rewardText(got): string
	local parts = {}
	if got.glory then table.insert(parts, "💎 " .. short(got.glory)) end
	if got.stars then table.insert(parts, "⭐ " .. got.stars) end
	if got.luckPotions then table.insert(parts, "🍀 " .. got.luckPotions) end
	if got.gloryPotions then table.insert(parts, "🧪 " .. got.gloryPotions) end
	if got.tokens then table.insert(parts, "🎟️ " .. got.tokens) end
	return table.concat(parts, "   ")
end

local function scaler(frame)
	local s = make("UIScale", { Parent = frame })
	local function fit()
		local v = workspace.CurrentCamera.ViewportSize
		s.Scale = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.55, 1.5)
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
	fit()
end

-- a slowly turning star of light behind important reveals
local function rays(parent, color, n, size)
	local holder = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), Parent = parent, Name = "Rays", ZIndex = 0 })
	for i = 1, n do
		local r = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size * 0.09, size), Rotation = i / n * 180, BackgroundColor3 = color, Parent = holder })
		make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.35), NumberSequenceKeypoint.new(1, 1) }), Parent = r })
	end
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		if not holder.Parent then conn:Disconnect() return end
		holder.Rotation += dt * 22
	end)
	return holder
end

local captureQueue, revealing = {}, false
local function smallCard(list, m)
	local god = Gods.Info[m.god]
	local info = Rarities.Info[god.rarity]
	local bless = Rarities.Blessings[m.blessing]
	local f = make("Frame", { Size = UDim2.fromOffset(330, 78), BackgroundColor3 = C.white, Parent = list, LayoutOrder = -math.floor(os.clock() * 10) })
	Kit.corner(f, 16)
	Kit.stroke(f, info.color, 4)
	Kit.gradient(f, C.white, info.color:Lerp(C.white, 0.6), 0)
	Kit.godIcon(f, m.god, UDim2.fromOffset(74, 74), UDim2.fromOffset(4, 2), { blessing = m.blessing })
	label({ Text = (if bless.label ~= "" then bless.label .. " " else "") .. god.short, TextSize = 21, Size = UDim2.new(1, -92, 0, 24), Position = UDim2.fromOffset(84, 6), Parent = f, TextTruncate = Enum.TextTruncate.AtEnd })
	label({ Text = string.upper(god.rarity) .. (if m.odds then "  •  " .. NumberFormat.oneIn(m.odds) else ""), TextSize = 14, TextColor3 = Kit.dark(info.color2, 0.25), Size = UDim2.new(1, -92, 0, 18), Position = UDim2.fromOffset(84, 30), Parent = f })
	label({ Text = "💎 +" .. short(m.reward), TextSize = 17, TextColor3 = Kit.dark(C.teal, 0.35), Size = UDim2.new(1, -92, 0, 20), Position = UDim2.fromOffset(84, 50), Parent = f })
	if m.new then
		local n = make("Frame", { Size = UDim2.fromOffset(58, 26), Position = UDim2.new(1, -52, 0, -10), Rotation = 8, BackgroundColor3 = C.red, Parent = f })
		Kit.corner(n, 8)
		Kit.stroke(n, C.white, 2.5)
		label({ Text = "NEW!", TextSize = 16, TextColor3 = C.white, Size = UDim2.fromScale(1, 1), TextXAlignment = Center, Parent = n })
	end
	Kit.pop(f, 0.5)
	task.delay(2.6, function()
		Kit.tween(f, 0.25, { BackgroundTransparency = 1 })
		task.wait(0.1)
		f:Destroy()
	end)
end

local function bigReveal(m)
	local god = Gods.Info[m.god]
	local info = Rarities.Info[god.rarity]
	local bless = Rarities.Blessings[m.blessing]
	local huge = info.tier >= 7
	local secret = info.tier == 9
	if secret then huge = true end
	Sniper.setScope(false)
	local cover = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Kit.dark(info.color2, 0.72), BackgroundTransparency = 1, Parent = gui, Name = "Reveal", ZIndex = 40 })
	Kit.tween(cover, 0.3, { BackgroundTransparency = if huge then 0.12 else 0.25 })
	local center = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(760, 620), Parent = cover })
	scaler(center)
	local done = false
	cover.Activated:Connect(function() done = true end)
	rays(center, info.color, if secret then 20 elseif huge then 14 else 9, if secret then 1500 elseif huge then 1300 else 850)
	if huge then
		-- hold the breath: silhouette first, then the reveal
		local _, silhouette = nil, Kit.godIcon(center, m.god, UDim2.fromOffset(if secret then 440 else 380, if secret then 440 else 380), UDim2.fromOffset(if secret then 160 else 190, if secret then 70 else 90), { shadow = true, detail = 2 })
		local q = label({ Text = if secret then "? ? ?" else "Something divine...", TextSize = if secret then 56 else 46, TextColor3 = C.white, Size = UDim2.new(1, 0, 0, 60), Position = UDim2.fromOffset(0, 480), TextXAlignment = Center, Parent = center, stroke = 4 })
		Sounds.play("spawn", 0.6)
		local waitFor = if secret then 2.8 else 1.4
		local t = 0
		while t < waitFor and not done do
			t += task.wait()
			silhouette.Position = UDim2.fromOffset(190 + math.sin(t * 60) * t * 4, 90)
			Effects.shake(t * 0.15)
		end
		silhouette:Destroy()
		q:Destroy()
		local flash = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.white, BackgroundTransparency = 0.15, Parent = cover, ZIndex = 45 })
		Kit.tween(flash, 0.6, { BackgroundTransparency = 1 })
		Sounds.play("boom")
		done = false
	end
	Sounds.play(if huge then "big" else "epic")
	Effects.shake(if huge then 1 else 0.4)
	local icon = Kit.godIcon(center, m.god, UDim2.fromOffset(if secret then 480 else 420, if secret then 480 else 420), UDim2.fromOffset(if secret then 140 else 170, if secret then 40 else 60), { blessing = m.blessing, detail = 2 })
	Kit.pop(icon, 0.3)
	local ribbon = make("Frame", { Size = UDim2.fromOffset(if secret then 520 else 460, if secret then 68 else 58), Position = UDim2.fromOffset(if secret then 120 else 150, 6), BackgroundColor3 = C.white, Parent = center })
	Kit.corner(ribbon, 18)
	Kit.stroke(ribbon, C.ink, 4)
	Kit.gradient(ribbon, info.color, info.color2)
	label({ Text = (if secret then "💗 " else "") .. string.upper(god.rarity) .. (if secret then " GOD 💗" else " GOD"), TextSize = if secret then 42 else 36, TextColor3 = C.white, Size = UDim2.fromScale(1, 1), TextXAlignment = Center, Parent = ribbon, stroke = 3 })
	Kit.pop(ribbon, 0.4)
	label({ Text = (if bless.label ~= "" then bless.label .. " " else "") .. (if #god.name > 18 then god.short else god.name), TextSize = if secret then 56 else 50, TextColor3 = C.white, Size = UDim2.new(1, 0, 0, 56), Position = UDim2.fromOffset(0, 474), TextXAlignment = Center, Parent = center, stroke = 4.5 })
	label({ Text = (if m.odds then "🍀 " .. NumberFormat.oneIn(m.odds) .. "     " else "") .. "💎 +" .. short(m.reward) .. (if m.new then "     ✨ NEW DISCOVERY" else ""), TextSize = 25, TextColor3 = info.color:Lerp(C.white, 0.4), Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 534), TextXAlignment = Center, Parent = center, stroke = 3 })
	label({ Text = "“" .. god.lore .. "”", TextSize = 20, TextColor3 = C.white, TextWrapped = true, Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 570), TextXAlignment = Center, Parent = center, stroke = 2.5 })
	local t, hold = 0, if secret then 8 elseif huge then 5 else 2.6
	while t < hold and not (done and t > 0.6) do
		t += task.wait()
		icon.Position = UDim2.fromOffset(170, 60 + math.sin(t * 2.4) * 8)
	end
	cover:Destroy()
end
local function pump()
	if revealing then return end
	revealing = true
	while #captureQueue > 0 do
		local ok, err = pcall(bigReveal, table.remove(captureQueue, 1))
		if not ok then warn(err) end
	end
	revealing = false
end

function Notices.start(screen)
	gui = screen
	local toasts = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -136), Size = UDim2.fromOffset(620, 200), Parent = gui, Name = "Toasts", ZIndex = 60 })
	scaler(toasts)
	Kit.list(toasts, 6, nil, Enum.HorizontalAlignment.Center).VerticalAlignment = Enum.VerticalAlignment.Bottom
	local lastText, lastAt = "", 0
	State.toast = function(text, kind)
		if text == lastText and os.clock() - lastAt < 1.2 then return end
		lastText, lastAt = text, os.clock()
		if kind == "bad" then Sounds.play("error") end
		local f = make("Frame", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 40), BackgroundColor3 = TOAST[kind or "info"], Parent = toasts, LayoutOrder = math.floor(os.clock() * 100) % 1e6 })
		Kit.round(f)
		Kit.stroke(f, C.ink, 3)
		Kit.pad(f, 20, 0)
		label({ Text = text, TextSize = 20, TextColor3 = C.white, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), TextXAlignment = Center, Parent = f, stroke = 2.2 })
		Kit.pop(f, 0.6)
		task.delay(2.8, function() f:Destroy() end)
	end
	State.message("toast", function(m) State.toast(m.text, m.kind) if m.kind == "rare" then Sounds.play("epic") end end)

	-- captures stack up on the left of the rifle
	local cards = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -16), Size = UDim2.fromOffset(330, 180), Parent = gui, Name = "Captures", ZIndex = 20 })
	scaler(cards)
	Kit.list(cards, 8).VerticalAlignment = Enum.VerticalAlignment.Bottom
	if game:GetService("UserInputService").TouchEnabled then
		cards.AnchorPoint, cards.Position = Vector2.zero, UDim2.fromOffset(118, 58)
		cards.UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	end
	State.message("captured", function(m)
		local info = Rarities.Info[Gods.Info[m.god].rarity]
		if info.tier >= 5 or m.blessing == "Prismatic" then
			table.insert(captureQueue, m)
			task.spawn(pump)
		else
			Sounds.play("capture", 1 + info.tier * 0.06)
			smallCard(cards, m)
		end
		if m.sold then State.toast("Collection full! Sold for 💎 " .. short(m.sold), "info") end
	end)

	-- rewards fly up in the middle
	State.emitReward = function(title, got)
		local text = Notices.rewardText(got or {})
		if text == "" then return end
		Sounds.play("coin")
		local f = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromOffset(500, 80), Parent = gui, ZIndex = 55 })
		scaler(f)
		label({ Text = title, TextSize = 30, TextColor3 = C.yellow, Size = UDim2.new(1, 0, 0, 36), TextXAlignment = Center, Parent = f, stroke = 3.5 })
		label({ Text = text, TextSize = 28, TextColor3 = C.white, Size = UDim2.new(1, 0, 0, 36), Position = UDim2.fromOffset(0, 36), TextXAlignment = Center, Parent = f, stroke = 3.5 })
		Kit.tween(f, 1.6, { Position = UDim2.fromScale(0.5, 0.28) })
		task.delay(1.6, function() f:Destroy() end)
	end
	State.message("reward", function(title, got) State.emitReward(title, got) end)

	-- announcements: one at a time, big ones for events
	local banner = make("Frame", { BackgroundColor3 = C.white, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 104), Size = UDim2.fromOffset(640, 74), Visible = false, Parent = gui, Name = "Banner", ZIndex = 30 })
	scaler(banner)
	Kit.corner(banner, 20)
	Kit.stroke(banner, C.ink, 4)
	local bGrad = Kit.gradient(banner, C.purple, C.ink, 0)
	local bTitle = label({ TextSize = 27, TextColor3 = C.white, Size = UDim2.new(1, -20, 0, 34), Position = UDim2.fromOffset(10, 6), TextXAlignment = Center, Parent = banner, stroke = 3, ZIndex = 31 })
	local bText = label({ TextSize = 18, TextColor3 = C.white, Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 42), TextXAlignment = Center, Parent = banner, stroke = 2.4, ZIndex = 31 })
	local queue, running = {}, false
	local function huge(e)
		local f = make("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromOffset(1100, 220), Parent = gui, ZIndex = 50 })
		scaler(f)
		rays(f, e.color, 10, 760)
		label({ Text = e.icon .. " " .. e.name .. " " .. e.icon, TextSize = 78, TextColor3 = e.color:Lerp(C.white, 0.25), Size = UDim2.new(1, 0, 0, 100), Position = UDim2.fromOffset(0, 40), TextXAlignment = Center, Parent = f, stroke = 7 })
		label({ Text = e.blurb, TextSize = 32, TextColor3 = C.white, Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 142), TextXAlignment = Center, Parent = f, stroke = 4 })
		Sounds.play("big")
		Effects.shake(0.8)
		task.wait(3.2)
		f:Destroy()
	end
	local function show(m)
		local title, text, color
		if m.kind == "event" then
			huge(Events.Info[m.id])
			return
		elseif m.kind == "spawn" then
			local god = Gods.Info[m.god]
			color = Rarities.Info[m.rarity].color
			title = "👑 " .. string.upper(m.rarity) .. ": " .. god.short .. " has appeared!"
			text = (if m.by then "Summoned by " .. m.by .. "'s luck. " else "") .. "Everyone can try to capture it!"
			Sounds.play("epic", 0.9)
		elseif m.kind == "capture" or m.kind == "global" then
			local god = Gods.Info[m.god]
			local bless = Rarities.Blessings[m.blessing or "None"].label
			color = Rarities.Info[m.rarity].color
			title = (if m.kind == "global" then "🌍 " else "🎉 ") .. m.by .. " captured " .. (if bless ~= "" then bless .. " " else "") .. god.short .. "!"
			text = string.upper(m.rarity) .. (if m.kind == "global" then " god, on another server" else " god")
		elseif m.kind == "rebirth" then
			color, title, text = C.yellow, "⭐ " .. m.by .. " ascended!", "That's Ascension number " .. m.count
		else
			color, title, text = C.purple, m.text, ""
		end
		bTitle.Text, bText.Text = title, text
		bTitle.Size = if text == "" then UDim2.new(1, -20, 1, -8) else UDim2.new(1, -20, 0, 34)
		bGrad.Color = ColorSequence.new(Kit.dark(color, 0.15), Kit.dark(color, 0.5))
		banner.Visible = true
		banner.Position = UDim2.new(0.5, 0, 0, -90)
		Kit.tween(banner, 0.35, { Position = UDim2.new(0.5, 0, 0, 104) }, Enum.EasingStyle.Back)
		task.wait(3.6)
		Kit.tween(banner, 0.25, { Position = UDim2.new(0.5, 0, 0, -90) })
		task.wait(0.3)
		banner.Visible = false
	end
	State.message("announce", function(m)
		if #queue > 6 then table.remove(queue, 1) end
		table.insert(queue, m)
		if running then return end
		running = true
		while #queue > 0 do
			local ok, err = pcall(show, table.remove(queue, 1))
			if not ok then warn(err) end
		end
		running = false
	end)
end
return Notices
