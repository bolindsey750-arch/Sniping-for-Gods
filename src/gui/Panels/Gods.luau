--!nonstrict
-- Everything the player owns: look at a god, put it on display, sell it.
local P = require(script.Parent.Common)
local Kit, C, State, label = P.Kit, P.C, P.State, P.label
return { title = "👑 My Gods", color = C.yellow, w = 860, h = 540, build = function(body, ctx)
	local picked, armed
	local grid = Kit.scroller({ parent = body, size = UDim2.new(1, -262, 1, -44), pos = UDim2.fromOffset(0, 40) })
	Kit.grid(grid, 132, 152, 9)
	local top = label({ TextSize = 18, Size = UDim2.new(1, -262, 0, 30), Position = UDim2.fromOffset(6, 2), Parent = body })
	local side = Kit.card({ parent = body, size = UDim2.new(0, 250, 1, 0), pos = UDim2.new(1, -250, 0, 0) })
	local draw
	local function sideDraw()
		Kit.clear(side)
		local e = picked and State.data.gods[picked]
		if not e then
			label({ Text = "Pick a god to see more", TextSize = 18, TextColor3 = C.soft, Size = UDim2.fromScale(1, 1), TextXAlignment = P.Center, Parent = side })
			return
		end
		local god = P.Registry.Info[e.g]
		local info = P.Rarities.Info[god.rarity]
		Kit.godIcon(side, e.g, UDim2.fromOffset(210, 190), UDim2.fromOffset(20, 2), { blessing = P.Rarities.Variants[e.v].label, detail = 2 })
		local function line(y, size, color, text, h) label({ Text = text, TextSize = size, TextColor3 = color, Size = UDim2.new(1, -20, 0, h or size + 4), Position = UDim2.fromOffset(10, y), TextXAlignment = P.Center, TextWrapped = true, Parent = side }) end
		line(192, 20, C.ink, P.Odds.name(e))
		line(217, 18, Kit.dark(info.color2, 0.2), god.rarity .. "  •  1 in " .. P.N.short(e.o or 1))
		line(240, 14, C.soft, god.pantheon .. ". " .. god.lore, 50)
		line(292, 18, Kit.dark(C.green, 0.4), "+" .. P.price(P.Odds.income(e)) .. " per second")
		local on = false
		for _, uid in pairs(State.data.placed) do if uid == picked then on = true end end
		Kit.button({ parent = side, text = if on then "Take down" else "Put on display", size = UDim2.new(1, -28, 0, 46), pos = UDim2.fromOffset(14, 324), color = if on then C.orange else C.blue, textSize = 18, onClick = function()
			local ok, text = State.act("place", picked)
			if ok then State.toast(text, "good") end
		end })
		local valuable = (e.o or 0) >= 100
		Kit.button({ parent = side, text = if armed == picked then "Really sell it?" else "Sell  " .. P.price(P.Odds.price(e)), size = UDim2.new(1, -28, 0, 46), pos = UDim2.fromOffset(14, 376), color = C.red, textSize = 18, onClick = function()
			if valuable and armed ~= picked then
				armed = picked
				sideDraw()
				return
			end
			local ok, sum = State.act("sell", { picked })
			if ok then P.Sounds.play("coin") State.toast("Sold for " .. P.price(sum), "good") picked = nil end
		end })
	end
	Kit.button({ parent = body, text = "Sell plain duplicates", size = UDim2.fromOffset(210, 36), pos = UDim2.new(1, -478, 0, 0), color = C.grey, textSize = 15, onClick = function()
		-- keeps the best of every god, everything on display and anything with a size or a variant
		local best, placed, sell = {}, {}, {}
		for _, uid in pairs(State.data.placed) do placed[uid] = true end
		for uid, e in pairs(State.data.gods) do
			if not best[e.g] or P.Odds.income(e) > P.Odds.income(State.data.gods[best[e.g]]) then best[e.g] = uid end
		end
		for uid, e in pairs(State.data.gods) do if e.s == 1 and e.v == 1 and not placed[uid] and best[e.g] ~= uid then table.insert(sell, uid) end end
		if #sell == 0 then State.toast("No plain duplicates to sell", "info") return end
		local ok, sum = State.act("sell", sell)
		if ok then State.toast(#sell .. " gods sold for " .. P.price(sum), "good") end
	end })
	draw = function()
		local list, placed = {}, {}
		for _, uid in pairs(State.data.placed) do placed[uid] = true end
		for uid, e in pairs(State.data.gods) do table.insert(list, { uid = uid, e = e, v = P.Odds.income(e) }) end
		table.sort(list, function(a, b) return if a.v == b.v then a.uid < b.uid else a.v > b.v end)
		top.Text = #list .. " / " .. P.Balance.Inventory .. " gods"
		Kit.clear(grid)
		for i, x in ipairs(list) do
			P.godCard(grid, x.e, { w = 132, h = 152, order = i, line2 = "1 in " .. P.N.short(x.e.o or 1), badge = if placed[x.uid] then "🏛️" else nil, onClick = function() picked, armed = x.uid, nil sideDraw() end })
		end
		if #list == 0 then label({ Text = "No gods yet. Go and catch one!", TextSize = 20, TextColor3 = C.soft, Size = UDim2.fromOffset(400, 60), Parent = grid }) end
		sideDraw()
	end
	return P.live(ctx, { "gods", "placed" }, draw)
end }
