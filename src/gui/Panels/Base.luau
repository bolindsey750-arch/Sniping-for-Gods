--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
return { title = "🏠 My Base", color = C.blue, w = 900, h = 570, build = function(body, ctx)
	local tab, spot = "gods", 1
	local area = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -48), Position = UDim2.fromOffset(0, 48), Parent = body })
	local draw
	local live = {}
	local function gods()
		local d = State.data
		local slots, used = P.F.slots(d, d.passes), State.count(d.placed)
		local top = Kit.card({ parent = area, size = UDim2.new(1, -4, 0, 84), pos = UDim2.fromOffset(2, 2), line = C.blue })
		label({ Text = string.format("👑 %d / %d on display", used, slots), TextSize = 22, Size = UDim2.fromOffset(260, 28), Position = UDim2.fromOffset(16, 10), Parent = top })
		label({ Text = "💎 " .. short(State.income()) .. " per second    ❤️ " .. d.likes .. " likes", TextSize = 17, TextColor3 = C.soft, Size = UDim2.fromOffset(330, 22), Position = UDim2.fromOffset(16, 44), Parent = top })
		Kit.button({ parent = top, text = "✨ Place best", size = UDim2.fromOffset(160, 54), pos = UDim2.fromOffset(350, 14), color = C.green, onClick = function() P.buy("placeBest") end })
		local nextLevel = P.Bases.Levels[d.baseLevel + 1]
		local b = Kit.button({ parent = top, text = if nextLevel then "⬆ " .. nextLevel.slots .. " slots" .. (if nextLevel.floors > P.Bases.Levels[d.baseLevel].floors then " + floor" else "") .. "\n💎 " .. short(nextLevel.price) else "Max level!", size = UDim2.fromOffset(180, 60), pos = UDim2.fromOffset(520, 11), color = C.orange, textSize = 17, onClick = function() P.buy("upgradeBase") end })
		if nextLevel then live[#live + 1] = function() b.setEnabled(State.data.glory >= nextLevel.price) end else b.setEnabled(false) end
		Kit.button({ parent = top, text = "Go there", size = UDim2.fromOffset(130, 54), pos = UDim2.fromOffset(710, 14), color = C.blue, onClick = function() ctx.close() State.act("travel", "base") end })
		local grid = Kit.scroller({ parent = area, size = UDim2.new(1, 0, 1, -94), pos = UDim2.fromOffset(0, 92) })
		Kit.grid(grid, 128, 142, 9)
		local list = {}
		for slot, uid in pairs(d.placed) do if d.gods[uid] then table.insert(list, { slot = tonumber(slot), uid = uid, e = d.gods[uid] }) end end
		table.sort(list, function(x, y) return x.slot < y.slot end)
		for i, x in ipairs(list) do
			P.godCard(grid, x.e, { w = 128, h = 142, order = i, line2 = "💎 " .. short(P.F.godIncome(x.e)) .. "/s", onClick = function() if P.buy("unplace", x.uid) then State.toast("Back in your collection", "info") end end })
		end
		if used < slots then
			local plus = make("TextButton", { Text = "+\n" .. (slots - used) .. " free", TextSize = 26, TextColor3 = C.blue, BackgroundColor3 = P.hex("E3F1FF"), LayoutOrder = 999, Parent = grid })
			Kit.corner(plus, 14)
			Kit.stroke(plus, C.blue, 3)
			plus.Activated:Connect(function() ctx.open("Gods") end)
		end
	end
	local function themes()
		local grid = Kit.scroller({ parent = area, size = UDim2.fromScale(1, 1) })
		Kit.grid(grid, 278, 176, 12)
		local d = State.data
		for i, id in ipairs(P.Bases.ThemeOrder) do
			local t = P.Bases.Themes[id]
			local f = Kit.card({ parent = grid, size = UDim2.new(), order = i, line = if d.theme == id then C.green else nil, thick = if d.theme == id then 4 else nil })
			-- a little preview made from the theme's own colours
			local pic = make("Frame", { Size = UDim2.new(1, -16, 0, 84), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = t.wall, Parent = f })
			Kit.corner(pic, 12)
			make("Frame", { Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 1, -24), BackgroundColor3 = t.floor, Parent = pic })
			for k = 0, 3 do make("Frame", { Size = UDim2.fromOffset(14, 52), Position = UDim2.new(0.12 + k * 0.23, 0, 0, 10), BackgroundColor3 = t.trim, Parent = pic }) end
			label({ Text = t.icon .. " " .. t.name, TextSize = 20, Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 96), Parent = f })
			local owned = d.themes[id]
			local b = Kit.button({ parent = f, text = if d.theme == id then "In use" elseif owned then "Use" else "💎 " .. short(t.price), size = UDim2.new(1, -20, 0, 44), pos = UDim2.fromOffset(10, 124), color = if d.theme == id then C.grey elseif owned then C.blue else C.green, onClick = function() if d.theme ~= id then P.buy("theme", id) end end })
			if not owned then live[#live + 1] = function() b.setEnabled(State.data.glory >= t.price) end end
		end
	end
	local function decor()
		local d = State.data
		local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 60), Parent = area })
		Kit.list(row, 10, Enum.FillDirection.Horizontal)
		for i = 1, P.Bases.DecorSlots do
			local on = d.decorOn[tostring(i)]
			Kit.button({ parent = row, text = "Garden " .. i .. "\n" .. (if on then P.Bases.Decor[on].icon .. " " .. P.Bases.Decor[on].name else "Empty"), textSize = 15, size = UDim2.fromOffset(170, 56), color = if spot == i then C.blue else C.grey, order = i, onClick = function() spot = i draw() end })
		end
		if d.decorOn[tostring(spot)] then Kit.button({ parent = row, text = "Clear", size = UDim2.fromOffset(110, 56), color = C.red, order = 9, onClick = function() State.act("setDecor", spot) end }) end
		local grid = Kit.scroller({ parent = area, size = UDim2.new(1, 0, 1, -68), pos = UDim2.fromOffset(0, 66) })
		Kit.grid(grid, 206, 148, 10)
		local ids = table.clone(P.Bases.DecorOrder)
		for id, x in pairs(P.Bases.Decor) do if x.season then table.insert(ids, id) end end
		for i, id in ipairs(ids) do
			local x = P.Bases.Decor[id]
			local owned = d.decor[id]
			local f = Kit.card({ parent = grid, size = UDim2.new(), order = i })
			label({ Text = x.icon, TextSize = 46, TextTransparency = if owned or not x.season then 0 else 0.5, Size = UDim2.new(1, 0, 0, 62), TextXAlignment = P.Center, Parent = f })
			label({ Text = x.name, TextSize = 17, Size = UDim2.new(1, 0, 0, 22), Position = UDim2.fromOffset(0, 62), TextXAlignment = P.Center, Parent = f })
			local b = Kit.button({ parent = f, text = if owned then "Put in garden " .. spot elseif x.season then P.Seasons.Info[x.season].icon .. " Event only" else "💎 " .. short(x.price), textSize = 16, size = UDim2.new(1, -20, 0, 44), pos = UDim2.fromOffset(10, 92), color = if owned then C.blue elseif x.season then C.grey else C.green, onClick = function()
				if owned then State.act("setDecor", spot, id) elseif x.season then State.toast("Sold in the event shop during the " .. P.Seasons.Info[x.season].name, "info") else P.buy("buyDecor", id) end
			end })
			if not owned and not x.season then live[#live + 1] = function() b.setEnabled(State.data.glory >= x.price) end end
		end
	end
	draw = function()
		area:ClearAllChildren()
		live = {}
		if tab == "gods" then gods() elseif tab == "themes" then themes() else decor() end
		ctx.tick()
	end
	ctx.tick = function() for _, fn in ipairs(live) do fn() end end
	local pick = Kit.tabs(body, { { "gods", "👑 Display" }, { "themes", "🎨 Themes" }, { "decor", "🌴 Garden" } }, 150, C.blue, function(id) tab = id draw() end)
	State.on({ "placed", "baseLevel", "theme", "themes", "decor", "decorOn", "likes", "passes" }, function() if ctx.visible() then draw() end end)
	ctx.onOpen = function() pick(tab) end
end }
