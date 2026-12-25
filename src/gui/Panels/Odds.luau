--!nonstrict
-- Every chance in the game, worked out with the same code the server rolls with.
local P = require(script.Parent.Common)
local Kit, C, State, label = P.Kit, P.C, P.State, P.label
return { title = "🎲 Odds", color = C.teal, w = 800, h = 540, build = function(body, ctx)
	local zone = "beach"
	local list = Kit.scroller({ parent = body, size = UDim2.new(1, 0, 1, -46), pos = UDim2.fromOffset(0, 46) })
	Kit.list(list, 4)
	local pick
	local function draw()
		Kit.clear(list)
		local n = 0
		local function row(a, b, color, head)
			n += 1
			local f = P.make("Frame", { Size = UDim2.new(1, -10, 0, if head then 30 else 24), BackgroundColor3 = if n % 2 == 0 then C.card else C.paper, BackgroundTransparency = if head then 1 else 0, LayoutOrder = n, Parent = list })
			label({ Text = a, TextSize = if head then 19 else 16, TextColor3 = color or C.ink, Size = UDim2.new(0.55, 0, 1, 0), Position = UDim2.fromOffset(10, 0), Parent = f })
			label({ Text = b, TextSize = 16, Size = UDim2.new(0.44, 0, 1, 0), Position = UDim2.fromScale(0.55, 0), Parent = f })
		end
		local function chance(p) return P.N.oneIn(p) .. "   (" .. P.N.percent(p) .. ")" end
		local luck = State.luck()
		row("Who walks out of the portals of the " .. string.gsub(P.Zones.Info[zone].name, "^The ", ""), "", nil, true)
		for _, id in ipairs(P.Registry.ByZone[zone]) do
			local god = P.Registry.Info[id]
			row((if god.rarity == "Secret" and not State.data.index[id] then "? ? ?" else god.short) .. "  •  " .. god.rarity, chance(god.spawn), Kit.dark(P.Rarities.Info[god.rarity].color2, 0.25))
		end
		row("The Thread of Fate multiplies your luck for one catch", "", nil, true)
		for _, t in ipairs(P.Rarities.Threads) do row(t.name .. "  •  luck x" .. t.mult, chance(t.chance)) end
		row("Size, with your luck of x" .. P.N.short(luck), "", nil, true)
		for i, s in ipairs(P.Rarities.Sizes) do
			local p = 0
			for v = 1, #P.Rarities.Variants do p += P.Odds.shape(i, v, luck) end
			row(s.name .. "  •  income x" .. s.mult, chance(p))
		end
		row("Variant, with your luck of x" .. P.N.short(luck), "", nil, true)
		for i, v in ipairs(P.Rarities.Variants) do
			local p = 0
			for s = 1, #P.Rarities.Sizes do p += P.Odds.shape(s, i, luck) end
			row((if v.label == "" then "None" else v.label) .. "  •  income x" .. v.mult, chance(p))
		end
		row("The odds shown on a catch = this god x this size x this variant. A head shot doubles your luck.", "", C.soft)
	end
	local tabs = {}
	for _, z in ipairs(P.Zones.Order) do table.insert(tabs, { z, P.Zones.Info[z].icon, 70 }) end
	pick = Kit.tabs(body, tabs, 70, C.teal, function(id) zone = id if ctx.visible() then draw() end end)
	return function() pick(zone) end
end }
