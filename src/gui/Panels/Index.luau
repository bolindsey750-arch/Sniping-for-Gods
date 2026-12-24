--!nonstrict
-- The collection book: every god of every zone, found or not, with its true odds.
local P = require(script.Parent.Common)
local Kit, C, State, label = P.Kit, P.C, P.State, P.label
return { title = "📖 God Index", color = C.purple, w = 880, h = 550, build = function(body, ctx)
	local zone = "beach"
	local tabs = Kit.scroller({ parent = body, size = UDim2.new(0, 204, 1, 0) })
	Kit.list(tabs, 7)
	local area = P.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -212, 1, 0), Position = UDim2.fromOffset(212, 0), Parent = body })
	local draw
	draw = function()
		Kit.clear(tabs)
		Kit.clear(area)
		local index = State.data.index
		for i, z in ipairs(P.Zones.Order) do
			local have = 0
			for _, id in ipairs(P.Registry.ByZone[z]) do if index[id] then have += 1 end end
			Kit.button({ parent = tabs, text = P.Zones.Info[z].icon .. " " .. P.Zones.Info[z].name .. "\n" .. have .. " / " .. #P.Registry.ByZone[z], size = UDim2.new(1, -6, 0, 58), textSize = 15, order = i, color = if z == zone then C.purple else C.grey, onClick = function() zone = z draw() end })
		end
		local found, luck, income = P.Odds.collection(index)
		label({ Text = string.format("%d / %d gods found     🍀 x%.2f luck     💎 x%.2f income", found, #P.Registry.Order, luck, income), TextSize = 17, Size = UDim2.new(1, 0, 0, 24), Parent = area })
		label({ Text = string.format("Finish a zone (its Secret doesn't count) for +%d%% luck. Every %d gods bring +%d%% income.", P.Balance.ZoneLuck * 100, P.Balance.IndexStep, P.Balance.IndexIncome * 100), TextSize = 14, TextColor3 = C.soft, Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 24), Parent = area })
		local grid = Kit.scroller({ parent = area, size = UDim2.new(1, 0, 1, -50), pos = UDim2.fromOffset(0, 50) })
		Kit.grid(grid, 122, 152, 8)
		for i, id in ipairs(P.Registry.ByZone[zone]) do
			local god, seen = P.Registry.Info[id], index[id]
			local secret = god.rarity == "Secret" and not seen
			P.godCard(grid, { g = id, s = if seen then seen.s else 1, v = if seen then seen.v else 1 }, {
				w = 122, h = 152, order = i, shadow = not seen, line1 = if secret then "? ? ?" else god.short, line2 = god.rarity .. " • " .. P.N.oneIn(god.spawn), badge = if seen then "x" .. seen.n else nil,
				onClick = function() State.toast(if seen then god.lore .. "  Best: 1 in " .. P.N.short(seen.best) elseif secret then "Nobody will tell you who hides here..." else god.name .. " walks through the " .. string.gsub(P.Zones.Info[zone].name, "^The ", ""), "info") end,
			})
		end
	end
	return P.live(ctx, "index", draw)
end }
