--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
local PER_PAGE = 20
return { title = "👑 Gods", color = C.yellow, w = 940, h = 580, build = function(body, ctx)
	local tab, page, chosen, zone = "mine", 1, nil, "beach"
	local query, rarityFilter = "", "All"
	local area = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, -48), Position = UDim2.fromOffset(0, 48), Parent = body })
	local draw
	local search = make("TextBox", {
		Size = UDim2.fromOffset(220, 34),
		Position = UDim2.fromOffset(450, 4),
		BackgroundColor3 = C.white,
		PlaceholderText = "Search gods",
		Text = "",
		TextSize = 16,
		ClearTextOnFocus = false,
		Parent = body,
		Name = "Search",
		ZIndex = 3,
	})
	Kit.corner(search, 10)
	Kit.stroke(search, C.line, 2)
	local filterBtn
	filterBtn = Kit.button({
		parent = body,
		text = "All rarities",
		size = UDim2.fromOffset(150, 34),
		pos = UDim2.fromOffset(676, 4),
		color = C.grey,
		textSize = 14,
		z = 3,
		onClick = function()
			local order = { "All" }
			for _, rarity in ipairs(P.Rarities.Order) do table.insert(order, rarity) end
			local i = table.find(order, rarityFilter) or 1
			rarityFilter = order[i % #order + 1]
			page = 1
			filterBtn.setText(if rarityFilter == "All" then "All rarities" else rarityFilter)
			draw()
		end,
	})

	local function matchesGod(id)
		local god = P.Gods.Info[id]
		if rarityFilter ~= "All" and god.rarity ~= rarityFilter then return false end
		if query == "" then return true end
		local q = string.lower(query)
		return string.find(string.lower(god.name), q, 1, true) ~= nil or string.find(string.lower(god.short), q, 1, true) ~= nil
	end

	local function mine()
		local owned = P.stacks()
		local list = P.stacks(function(_, e) return matchesGod(e.id) end)
		local pages = math.max(1, math.ceil(#list / PER_PAGE))
		page = math.clamp(page, 1, pages)
		local grid = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(640, 400), Parent = area })
		Kit.grid(grid, 120, 92, 8)
		if #owned == 0 then P.empty(area, "🎯", "No gods yet. Go shoot one!") return end
		if #list == 0 then P.empty(area, "🔎", "No gods match that search.") return end
		local selected
		for i = (page - 1) * PER_PAGE + 1, math.min(#list, page * PER_PAGE) do
			local s = list[i]
			if chosen == s.key then selected = s end
			local _, stroke = P.godCard(grid, s, { count = #s.uids, h = 92, text = P.Gods.Info[s.id].short, line2 = "💎 " .. short(s.income) .. "/s", order = i, onClick = function()
				chosen = s.key
				draw()
			end })
			if chosen == s.key then stroke.Color, stroke.Thickness = C.green, 5 end
		end
		selected = selected or list[(page - 1) * PER_PAGE + 1]
		-- footer: pages and bulk selling
		local foot = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(640, 44), Position = UDim2.new(0, 0, 1, -46), Parent = area })
		Kit.button({ parent = foot, text = "◀", size = UDim2.fromOffset(46, 42), color = C.purple, onClick = function() page -= 1 draw() end })
		label({ Text = page .. " / " .. pages, TextSize = 19, Size = UDim2.fromOffset(80, 42), Position = UDim2.fromOffset(50, 0), TextXAlignment = P.Center, Parent = foot })
		Kit.button({ parent = foot, text = "▶", size = UDim2.fromOffset(46, 42), pos = UDim2.fromOffset(134, 0), color = C.purple, onClick = function() page += 1 draw() end })
		label({ Text = State.count(State.data.gods) .. " / " .. P.Economy.MaxGods .. " gods", TextSize = 16, TextColor3 = C.soft, Size = UDim2.fromOffset(120, 42), Position = UDim2.fromOffset(192, 0), Parent = foot })
		for i, t in ipairs({ { "Sell Commons", 1 }, { "Sell up to Rare", 3 } }) do
			local confirm = 0
			Kit.button({ parent = foot, text = t[1], size = UDim2.fromOffset(154, 42), pos = UDim2.fromOffset(318 + (i - 1) * 162, 0), color = C.orange, textSize = 16, onClick = function(b)
				local uids = {}
				for _, s in ipairs(P.stacks(function(_, e, placed) return not e.k and not placed and not e.b end)) do
					if s.tier <= t[2] then for _, uid in ipairs(s.uids) do table.insert(uids, uid) end end
				end
				if #uids == 0 then State.toast("Nothing to sell. Locked, placed and blessed gods are safe.", "info") return end
				if os.clock() - confirm > 3 then
					confirm = os.clock()
					b.setText("Sell " .. #uids .. "? Tap again")
					task.delay(3, function() b.setText(t[1]) end)
					return
				end
				local ok, got = State.act("sell", uids)
				if ok then State.emitReward("💰 Sold " .. got.count .. " gods", { glory = got.glory }) end
			end })
		end
		-- detail
		local s = selected
		local god, info = P.Gods.Info[s.id], P.Rarities.Info[P.Gods.Info[s.id].rarity]
		local side = Kit.card({ parent = area, size = UDim2.fromOffset(256, 440), pos = UDim2.new(1, -258, 0, 2), line = info.color2, thick = 3 })
		Kit.gradient(side, C.white, info.color:Lerp(C.white, 0.55))
		Kit.godIcon(side, s.id, UDim2.fromOffset(180, 170), UDim2.fromOffset(38, 4), { blessing = s.b, detail = 2 })
		label({ Text = P.godName(s), TextSize = 22, TextWrapped = true, Size = UDim2.new(1, -16, 0, 26), Position = UDim2.fromOffset(8, 172), TextXAlignment = P.Center, TextTruncate = Enum.TextTruncate.AtEnd, Parent = side })
		label({ Text = string.upper(god.rarity) .. " • " .. god.pantheon, TextSize = 14, TextColor3 = Kit.dark(info.color2, 0.3), Size = UDim2.new(1, -16, 0, 16), Position = UDim2.fromOffset(8, 198), TextXAlignment = P.Center, Parent = side })
		label({ Text = god.lore, TextSize = 14, TextColor3 = C.soft, TextWrapped = true, Size = UDim2.new(1, -24, 0, 36), Position = UDim2.fromOffset(12, 216), TextXAlignment = P.Center, Parent = side })
		label({ Text = "💎 " .. short(s.income) .. "/s     💰 " .. short(s.value), TextSize = 17, Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(8, 256), TextXAlignment = P.Center, Parent = side })
		local uid = s.uids[1]
		Kit.button({ parent = side, text = if s.placed then "Take down" else "🏠 Place in base", size = UDim2.fromOffset(232, 44), pos = UDim2.fromOffset(12, 284), color = if s.placed then C.orange else C.blue, textSize = 18, onClick = function() P.buy(if s.placed then "unplace" else "place", uid) end })
		Kit.button({ parent = side, text = if s.k then "🔓 Unlock" else "🔒 Lock", size = UDim2.fromOffset(112, 44), pos = UDim2.fromOffset(12, 334), color = C.purple, textSize = 17, onClick = function() State.act("lock", uid, not s.k) end })
		Kit.button({ parent = side, text = "Sell 1", size = UDim2.fromOffset(112, 44), pos = UDim2.fromOffset(132, 334), color = C.red, textSize = 17, onClick = function()
			if s.tier >= 5 and ctx.sellGuard ~= uid then
				ctx.sellGuard = uid
				State.toast("That one is " .. god.rarity .. "! Tap Sell again to confirm.", "rare")
				return
			end
			local ok, got = State.act("sell", { uid })
			if ok then State.emitReward("💰 Sold", { glory = got.glory }) end
		end })
		Kit.button({ parent = side, text = "✨ Place my best gods", size = UDim2.fromOffset(232, 46), pos = UDim2.fromOffset(12, 386), color = C.green, textSize = 18, onClick = function() P.buy("placeBest") end })
	end

	local function index()
		local d = State.data
		local found, total = State.count(d.index), #P.Gods.Order
		local side = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(200, 450), Parent = area })
		Kit.list(side, 6)
		local order = table.clone(P.Zones.Order)
		for _, id in ipairs(P.Seasons.Order) do table.insert(order, id) end
		local scroll = Kit.scroller({ parent = side, size = UDim2.fromOffset(200, 448) })
		Kit.list(scroll, 6)
		for i, id in ipairs(order) do
			local z = P.Zones.Info[id] or P.Seasons.Info[id]
			local have, all = 0, 0
			for _, ids in pairs(P.Gods.ByZone[id] or {}) do for _, gid in ipairs(ids) do all += 1 if d.index[gid] then have += 1 end end end
			Kit.button({ parent = scroll, text = z.icon .. " " .. string.gsub(z.name, " Event", "") .. "  " .. have .. "/" .. all, size = UDim2.fromOffset(176, 42), textSize = 14, order = i, color = if id == zone then C.yellow elseif have == all then C.green else C.grey, onClick = function() zone = id draw() end })
		end
		local right = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -212, 1, 0), Position = UDim2.fromOffset(212, 0), Parent = area })
		-- next milestone
		local nextM
		for _, m in ipairs(P.Quests.Milestones) do if found < m.count then nextM = m break end end
		label({ Text = string.format("📖 %d / %d gods discovered", found, total), TextSize = 19, Size = UDim2.fromOffset(300, 24), Parent = right })
		Kit.bar({ parent = right, size = UDim2.new(1, -312, 0, 24), pos = UDim2.fromOffset(304, 0), color = C.green, textSize = 14 })(if nextM then found / nextM.count else 1, if nextM then string.format("%d gods: +%d%% luck forever", nextM.count, nextM.luck * 100) else "All milestones reached!")
		local z = P.Zones.Info[zone]
		label({ Text = if z then "Finish this set (SECRET not needed): its gods earn 25% more" else "Capture all event gods: +10 ⭐ and 5 Luck Potions", TextSize = 15, TextColor3 = C.soft, Size = UDim2.new(1, 0, 0, 18), Position = UDim2.fromOffset(0, 28), Parent = right })
		local grid = Kit.scroller({ parent = right, size = UDim2.new(1, 0, 1, -50), pos = UDim2.fromOffset(0, 50) })
		Kit.grid(grid, 128, 142, 9)
		local i = 0
		for _, rarity in ipairs(P.Rarities.Order) do
			for _, gid in ipairs((P.Gods.ByZone[zone] or {})[rarity] or {}) do
				if matchesGod(gid) then
					i += 1
					local n = d.index[gid]
					P.godCard(grid, { id = gid }, { w = 128, h = 142, order = i, shadow = not n, text = if n then nil elseif rarity == "SECRET" then "? ? ?" else P.Gods.Info[gid].short, line2 = rarity .. (if n then " • x" .. n else ""), onClick = function()
						State.toast(if n then P.Gods.Info[gid].lore elseif rarity == "SECRET" then "A SECRET god hides here..." else "Find " .. P.Gods.Info[gid].name .. " in " .. (P.Zones.Info[zone] or P.Seasons.Info[zone]).name, "info")
					end })
				end
			end
		end
		if i == 0 then P.empty(right, "🔎", "No gods match that search.") end
	end

	local function charms()
		local d = State.data
		local slots = P.F.charmSlots(d, d.passes)
		label({ Text = if slots == 0 then "🧿 Ascend once to unlock your first charm slot!" else string.format("🧿 %d / %d charm slots used", #d.charmsOn, slots), TextSize = 20, Size = UDim2.new(1, 0, 0, 26), Parent = area })
		local grid = Kit.scroller({ parent = area, size = UDim2.new(1, 0, 1, -30), pos = UDim2.fromOffset(0, 30) })
		Kit.grid(grid, 288, 104, 10)
		for i, id in ipairs(P.Charms.Order) do
			local ch = P.Charms.Info[id]
			local owned, on = d.charms[id], table.find(d.charmsOn, id) ~= nil
			local f = Kit.card({ parent = grid, size = UDim2.new(), order = i, line = if on then C.green else nil, thick = if on then 4 else nil })
			label({ Text = ch.icon, TextSize = 46, TextTransparency = if owned then 0 else 0.6, Size = UDim2.fromOffset(74, 104), TextXAlignment = P.Center, Parent = f })
			label({ Text = ch.name, TextSize = 17, Size = UDim2.new(1, -84, 0, 22), Position = UDim2.fromOffset(76, 6), Parent = f })
			label({ Text = ch.desc, TextSize = 15, TextColor3 = Kit.dark(C.green, 0.35), Size = UDim2.new(1, -84, 0, 18), Position = UDim2.fromOffset(76, 28), Parent = f })
			if owned then
				Kit.button({ parent = f, text = if on then "Take off" else "Equip", size = UDim2.fromOffset(120, 40), pos = UDim2.fromOffset(76, 54), color = if on then C.orange else C.blue, textSize = 17, onClick = function() State.act("charm", id, not on) end })
			else
				label({ Text = "🔒 " .. ch.how, TextSize = 14, TextColor3 = C.soft, TextWrapped = true, Size = UDim2.new(1, -84, 0, 36), Position = UDim2.fromOffset(76, 56), Parent = f })
			end
		end
	end

	local function refreshFilters()
		local show = tab == "mine" or tab == "index"
		search.Visible = show
		filterBtn.frame.Visible = show
		filterBtn.setText(if rarityFilter == "All" then "All rarities" else rarityFilter)
		filterBtn.setColor(if rarityFilter == "All" then C.grey else C.yellow)
	end
	search:GetPropertyChangedSignal("Text"):Connect(function()
		query = search.Text
		page = 1
		if tab == "mine" or tab == "index" then draw() end
	end)
	draw = function()
		area:ClearAllChildren()
		refreshFilters()
		if tab == "mine" then mine() elseif tab == "index" then index() else charms() end
	end
	local pick = Kit.tabs(body, { { "mine", "My gods" }, { "index", "📖 Index" }, { "charms", "🧿 Charms" } }, 140, C.yellow, function(id) tab = id draw() end)
	State.on({ "gods", "placed", "index", "charms", "charmsOn" }, function() if ctx.visible() then draw() end end)
	ctx.onOpen = function(arg)
		if arg then tab = arg end
		pick(tab)
	end
end }
