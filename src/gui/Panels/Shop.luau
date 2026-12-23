--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
return { title = "🛒 Shop", color = C.red, w = 900, h = 560, build = function(body, ctx)
	local tab = "snipers"
	local buttons = {} -- live price buttons
	local area = Kit.scroller({ parent = body, size = UDim2.new(1, 0, 1, -48), pos = UDim2.fromOffset(0, 48) })
	local function stat(parent, x, y, icon, name, value, best, color)
		label({ Text = icon .. " " .. name, TextSize = 14, TextColor3 = C.soft, Size = UDim2.fromOffset(90, 16), Position = UDim2.fromOffset(x, y), Parent = parent })
		Kit.bar({ parent = parent, size = UDim2.fromOffset(150, 14), pos = UDim2.fromOffset(x + 88, y + 1), color = color, textSize = 12 })(best, value)
	end
	local function snipers()
		Kit.list(area, 10)
		local d = State.data
		local maxPower = math.log10(P.Snipers.Info.infinity.power)
		local ids = {}
		for id in pairs(d.snipers) do if P.Snipers.Info[id] and P.Snipers.Info[id].attuned then table.insert(ids, id) end end
		for _, id in ipairs(P.Snipers.Order) do table.insert(ids, id) end
		for i, id in ipairs(ids) do
			local info = P.Snipers.Info[id]
			local s = P.F.sniperStats(d, id)
			local owned = d.snipers[id]
			local prev = info.order and P.Snipers.Order[info.order - 1]
			local locked = not owned and prev and not d.snipers[prev]
			local f = Kit.card({ parent = area, size = UDim2.new(1, -8, 0, 122), order = i, line = if d.sniper == id then C.green else nil, thick = if d.sniper == id then 4 else nil })
			local pic = make("Frame", { Size = UDim2.fromOffset(220, 106), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = C.white, Parent = f })
			Kit.corner(pic, 12)
			Kit.gradient(pic, info.style.glow:Lerp(C.white, 0.6), info.style.body:Lerp(C.white, 0.45))
			local icon = Kit.sniperIcon(pic, id, if d.sniper == id then d.skin else nil, UDim2.fromScale(1, 1))
			if locked then icon.Ambient, icon.LightColor, icon.ImageColor3 = Color3.fromRGB(70, 60, 100), Color3.fromRGB(70, 60, 100), Color3.fromRGB(120, 110, 150) end
			label({ Text = info.icon .. " " .. info.name, TextSize = 24, Size = UDim2.fromOffset(380, 28), Position = UDim2.fromOffset(242, 8), Parent = f })
			label({ Text = if info.attuned then "Always matches your best rifle, plus 10% power" else string.format("🍀 x%.2f luck   ⏱️ %.2fs reload   🫧 +%d%% capture", s.luck, s.delay, s.bind * 100), TextSize = 15, TextColor3 = C.soft, Size = UDim2.fromOffset(420, 18), Position = UDim2.fromOffset(242, 36), Parent = f })
			stat(f, 242, 62, "💥", "Power", short(s.power), math.log10(s.power) / maxPower, C.red)
			stat(f, 242, 84, "🔭", "Range", s.range .. " studs", s.range / 740, C.blue)
			label({ Text = "🎯 Aim", TextSize = 14, TextColor3 = C.soft, Size = UDim2.fromOffset(60, 16), Position = UDim2.fromOffset(494, 62), Parent = f })
			Kit.bar({ parent = f, size = UDim2.fromOffset(110, 14), pos = UDim2.fromOffset(556, 63), color = C.green, textSize = 12 })(1 - s.sway / 1.25, math.floor((1 - s.sway / 1.25) * 100) .. "%")
			local b
			if d.sniper == id then
				b = Kit.button({ parent = f, text = "Equipped", size = UDim2.fromOffset(150, 54), pos = UDim2.new(1, -164, 0, 32), color = C.grey })
			elseif owned then
				b = Kit.button({ parent = f, text = "Equip", size = UDim2.fromOffset(150, 54), pos = UDim2.new(1, -164, 0, 32), color = C.blue, onClick = function() P.buy("equipSniper", id) end })
			elseif locked then
				b = Kit.button({ parent = f, text = "🔒 Get the one above", textSize = 15, size = UDim2.fromOffset(150, 54), pos = UDim2.new(1, -164, 0, 32), color = C.grey, onClick = function() State.toast("Buy the " .. P.Snipers.Info[prev].name .. " first!", "info") end })
			else
				b = Kit.button({ parent = f, text = "💎 " .. short(info.price), size = UDim2.fromOffset(150, 54), pos = UDim2.new(1, -164, 0, 32), color = C.green, textSize = 22, onClick = function() P.buy("buySniper", id) end })
				table.insert(buttons, { b = b, price = info.price })
			end
		end
	end
	local function skins()
		Kit.grid(area, 268, 200, 12)
		local d = State.data
		for i, id in ipairs(P.Snipers.SkinOrder) do
			local s = P.Snipers.Skins[id]
			local owned = d.skins[id] or (s.pass and d.passes[s.pass])
			local f = Kit.card({ parent = area, size = UDim2.new(), order = i, line = if d.skin == id then C.green else nil })
			Kit.sniperIcon(f, d.sniper, id, UDim2.new(1, -12, 0, 92), UDim2.fromOffset(6, 6))
			label({ Text = s.icon .. " " .. s.name, TextSize = 21, Size = UDim2.new(1, -16, 0, 24), Position = UDim2.fromOffset(8, 98), TextXAlignment = P.Center, Parent = f })
			label({ Text = if owned then "Looks only, no stats" elseif s.earned then s.earned else "Looks only, no stats", TextSize = 13, TextColor3 = C.soft, TextWrapped = true, Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, 122), TextXAlignment = P.Center, Parent = f })
			if d.skin == id then
				Kit.button({ parent = f, text = "Wearing", size = UDim2.new(1, -40, 0, 42), pos = UDim2.fromOffset(20, 148), color = C.grey })
			elseif owned then
				Kit.button({ parent = f, text = "Wear", size = UDim2.new(1, -40, 0, 42), pos = UDim2.fromOffset(20, 148), color = C.blue, onClick = function() P.buy("equipSkin", id) end })
			elseif s.pass then
				Kit.button({ parent = f, text = "See Robux tab", size = UDim2.new(1, -40, 0, 42), pos = UDim2.fromOffset(20, 148), color = C.yellow, textSize = 17, onClick = function() ctx.pick("robux") end })
			else
				Kit.button({ parent = f, text = "🔒 Earn it", size = UDim2.new(1, -40, 0, 42), pos = UDim2.fromOffset(20, 148), color = C.grey, onClick = function() State.toast(s.earned, "info") end })
			end
		end
	end
	local function robux()
		Kit.grid(area, 412, 104, 12)
		local d = State.data
		local n = 0
		local function item(x, isPass)
			-- hide things that can't be bought: not set up yet, or not allowed in this player's region
			if x.id == 0 and not State.studio then return end
			if x.luck and not d.canBuyLuck then return end
			n += 1
			local f = Kit.card({ parent = area, size = UDim2.new(), order = n })
			local ic = make("Frame", { Size = UDim2.fromOffset(78, 78), Position = UDim2.fromOffset(10, 13), BackgroundColor3 = C.white, Parent = f })
			Kit.corner(ic, 16)
			Kit.gradient(ic, Kit.lite(if isPass then C.yellow else C.teal, 0.4), if isPass then C.yellow else C.teal)
			label({ Text = x.icon, TextSize = 42, Size = UDim2.fromScale(1, 1), TextXAlignment = P.Center, Parent = ic })
			label({ Text = x.name, TextSize = 20, Size = UDim2.fromOffset(200, 24), Position = UDim2.fromOffset(98, 8), Parent = f })
			label({ Text = x.desc, TextSize = 14, TextColor3 = C.soft, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(188, 52), Position = UDim2.fromOffset(98, 33), Parent = f })
			if x.luck then
				local o = make("TextButton", { Text = "See exact odds", TextSize = 14, TextColor3 = C.blue, BackgroundTransparency = 1, Size = UDim2.fromOffset(120, 18), Position = UDim2.fromOffset(98, 80), TextXAlignment = Enum.TextXAlignment.Left, Parent = f })
				o.Activated:Connect(function() ctx.open("Odds") end)
			end
			local owned = isPass and d.passes[x.key]
			Kit.button({ parent = f, text = if owned then "Owned" elseif x.id == 0 then "TEST" else "R$ " .. x.robux, size = UDim2.fromOffset(104, 50), pos = UDim2.new(1, -114, 0, 26), color = if owned then C.grey else C.green, onClick = function() if not owned then P.buy("buyRobux", x.key) end end })
		end
		for _, x in ipairs(P.Store.Passes) do item(x, true) end
		for _, x in ipairs(P.Store.Products) do item(x, false) end
		if n == 0 then P.empty(area, "🛠️", "The Robux shop opens soon!") end
	end
	local function draw()
		area:ClearAllChildren()
		Kit.pad(area, 6)
		buttons = {}
		if tab == "snipers" then snipers() elseif tab == "skins" then skins() else robux() end
		ctx.tick()
	end
	ctx.pick = Kit.tabs(body, { { "snipers", "🎯 Snipers" }, { "skins", "🎨 Skins" }, { "robux", "💖 Robux" } }, 150, C.red, function(id)
		tab = id
		draw()
	end)
	ctx.tick = function() for _, x in ipairs(buttons) do x.b.setEnabled(State.data.glory >= x.price) end end
	State.on({ "snipers", "sniper", "skins", "skin", "passes", "canBuyLuck" }, function() if ctx.visible() then draw() else ctx.stale = true end end)
	ctx.onOpen = function() ctx.pick(tab) end
end }
