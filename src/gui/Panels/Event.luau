--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
return { title = "🔥 Events", color = C.orange, w = 900, h = 560, build = function(body, ctx)
	local area = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = body })
	local function draw()
		area:ClearAllChildren()
		local d, main = State.data, State.season.main
		if not main then
			P.empty(area, "🎉", "No seasonal event right now.\nServer events pop up every 12 minutes, and luck is x1.5 every weekend!")
			return
		end
		local s, look = P.Seasons.Info[main], P.Seasons.Info[State.season.look]
		local tokens = d.tokens[main] or 0
		local top = Kit.card({ parent = area, size = UDim2.new(1, -4, 0, 92), pos = UDim2.fromOffset(2, 2), line = look.color, thick = 4 })
		Kit.gradient(top, C.white, look.color:Lerp(C.white, 0.45), 0)
		label({ Text = look.icon, TextSize = 54, Size = UDim2.fromOffset(90, 92), TextXAlignment = P.Center, Parent = top })
		label({ Text = look.name, TextSize = 27, Size = UDim2.fromOffset(330, 32), Position = UDim2.fromOffset(92, 10), Parent = top })
		label({ Text = "Earn " .. s.token .. " from captures, treasures and quests", TextSize = 15, TextColor3 = C.soft, Size = UDim2.fromOffset(420, 20), Position = UDim2.fromOffset(92, 44), Parent = top })
		label({ Text = if State.season.ends then "Ends in " .. P.N.time(State.season.ends - os.time()) else "On for now!", TextSize = 15, TextColor3 = Kit.dark(C.red, 0.2), Size = UDim2.fromOffset(300, 18), Position = UDim2.fromOffset(92, 64), Parent = top })
		label({ Text = s.tokenIcon .. " " .. short(tokens), TextSize = 34, Size = UDim2.fromOffset(200, 50), Position = UDim2.new(1, -330, 0, 20), TextXAlignment = P.Right, Parent = top })
		Kit.button({ parent = top, text = "Quests", size = UDim2.fromOffset(110, 50), pos = UDim2.new(1, -120, 0, 20), color = C.orange, onClick = function() ctx.open("Quests", "event") end })
		-- event gods
		label({ Text = "Event gods (12% of your sightings, in every zone)", TextSize = 18, Size = UDim2.fromOffset(600, 24), Position = UDim2.fromOffset(6, 98), Parent = area })
		local gods = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 128), Position = UDim2.fromOffset(4, 124), Parent = area })
		Kit.list(gods, 10, Enum.FillDirection.Horizontal)
		local n = 0
		for _, id in ipairs(State.season.active) do
			for _, gid in ipairs(P.Gods.BySeason[id] or {}) do
				n += 1
				P.godCard(gods, { id = gid }, { w = 128, h = 126, order = n, shadow = not d.index[gid], line2 = P.Gods.Info[gid].rarity, onClick = function() State.toast(P.Gods.Info[gid].lore, "info") end })
			end
		end
		-- shop
		local shop = Kit.scroller({ parent = area, size = UDim2.new(1, 0, 1, -262), pos = UDim2.fromOffset(0, 260) })
		Kit.grid(shop, 276, 98, 10)
		local order = 0
		local function item(id, icon, name, desc, price, owned)
			order += 1
			local f = Kit.card({ parent = shop, size = UDim2.new(), order = order })
			label({ Text = icon, TextSize = 40, Size = UDim2.fromOffset(64, 98), TextXAlignment = P.Center, Parent = f })
			label({ Text = name, TextSize = 17, Size = UDim2.new(1, -72, 0, 22), Position = UDim2.fromOffset(66, 6), Parent = f, TextTruncate = Enum.TextTruncate.AtEnd })
			label({ Text = desc, TextSize = 13, TextColor3 = C.soft, TextWrapped = true, Size = UDim2.new(1, -74, 0, 18), Position = UDim2.fromOffset(66, 28), Parent = f, TextTruncate = Enum.TextTruncate.AtEnd })
			Kit.button({ parent = f, text = if owned then "✔ Yours" else s.tokenIcon .. " " .. price, size = UDim2.fromOffset(130, 38), pos = UDim2.fromOffset(66, 52), textSize = 17, color = if owned or tokens < price then C.grey else C.green, onClick = function() if not owned then P.buy("seasonBuy", id) end end })
		end
		if s.sniper then local x = P.Snipers.Info[s.sniper] item("sniper", x.icon, x.name .. " sniper", "10% above your best rifle", P.Seasons.SniperPrice, d.snipers[s.sniper]) end
		if s.charm then local x = P.Charms.Info[s.charm] item("charm", x.icon, x.name, x.desc .. " (charm)", P.Seasons.CharmPrice, d.charms[s.charm]) end
		for _, id in ipairs(State.season.active) do
			local dec = P.Seasons.Info[id].decor
			if dec then item("decor_" .. dec, P.Bases.Decor[dec].icon, P.Bases.Decor[dec].name, "Base decoration", P.Seasons.DecorPrice, d.decor[dec]) end
		end
		for _, x in ipairs(P.Seasons.Shop) do item(x.id, x.icon, x.name, x.desc, x.price, false) end
	end
	State.on({ "season", "tokens", "snipers", "charms", "decor", "index" }, function() if ctx.visible() then draw() end end)
	ctx.onOpen = draw
end }
