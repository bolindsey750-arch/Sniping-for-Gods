--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
return { title = "🔍 Collection", color = C.purple, w = 860, h = 540, build = function(body, ctx)
	local area = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = body })
	ctx.onOpen = function(userId)
		area:ClearAllChildren()
		if not userId then return end
		local ok, d = State.act("inspect", userId)
		if not ok then ctx.close() return end
		local top = Kit.card({ parent = area, size = UDim2.new(1, -4, 0, 84), pos = UDim2.fromOffset(2, 2), line = C.purple })
		label({ Text = d.name, TextSize = 26, Size = UDim2.fromOffset(300, 32), Position = UDim2.fromOffset(16, 8), Parent = top })
		label({ Text = string.format("👑 %s captures   📖 %d discovered   ⭐ %d   ❤️ %d   💗 %d SECRET", short(d.captures), d.found, d.rebirths, d.likes, d.secrets), TextSize = 16, TextColor3 = C.soft, Size = UDim2.fromOffset(560, 22), Position = UDim2.fromOffset(16, 46), Parent = top })
		if userId ~= P.me.UserId then
			Kit.button({ parent = top, text = "🤝 Trade", size = UDim2.fromOffset(118, 50), pos = UDim2.new(1, -254, 0, 14), color = C.green, onClick = function() P.buy("tradeRequest", userId) end })
			Kit.button({ parent = top, text = "🏠 Visit", size = UDim2.fromOffset(118, 50), pos = UDim2.new(1, -130, 0, 14), color = C.blue, onClick = function() ctx.close() State.act("visit", userId) end })
		end
		local grid = Kit.scroller({ parent = area, size = UDim2.new(1, 0, 1, -94), pos = UDim2.fromOffset(0, 92) })
		Kit.grid(grid, 128, 142, 9)
		local map, list = {}, {}
		for _, e in ipairs(d.gods) do
			local key = e.id .. (e.b or "") .. (e.z or "")
			if not map[key] then map[key] = { e = e, n = 0, v = P.F.godIncome(e) } table.insert(list, map[key]) end
			map[key].n += 1
		end
		table.sort(list, function(a, b) return a.v > b.v end)
		for i = 1, math.min(36, #list) do P.godCard(grid, list[i].e, { w = 128, h = 142, count = list[i].n, order = i, line2 = "💰 " .. short(P.F.sellValue(list[i].e)) }) end
		if #list == 0 then P.empty(grid, "🍃", "No gods yet!") end
	end
end }
