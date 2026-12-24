--!nonstrict
-- Exact live odds. Uses the same function the server rolls with, so it can't drift from the truth.
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
local GodView = require(P.me.PlayerScripts.Client.Controllers.GodView)
return { title = "🍀 Luck & Odds", color = C.green, w = 860, h = 560, build = function(body, ctx)
	local zone
	local left = Kit.card({ parent = body, size = UDim2.fromOffset(300, 474), line = C.green })
	local title = label({ TextSize = 30, Size = UDim2.new(1, -20, 0, 36), Position = UDim2.fromOffset(12, 6), Parent = left })
	local parts = label({ RichText = true, TextSize = 16, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, -24, 0, 236), Position = UDim2.fromOffset(12, 46), Parent = left })
	local place = label({ RichText = true, TextSize = 16, TextColor3 = Kit.dark(C.green, 0.45), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, -24, 0, 62), Position = UDim2.fromOffset(12, 208), Parent = left })
	local destiny = Kit.bar({ parent = left, size = UDim2.new(1, -24, 0, 24), pos = UDim2.fromOffset(12, 290), color = C.yellow, textSize = 14 })
	label({ Text = "Destiny Meter: every " .. P.Economy.DestinyEvery .. " captures, one sighting gets x" .. P.Economy.DestinyLuck .. " luck.\n\nDivine and better gods appear for the whole server, so everyone can try!\n\nYour first 5 sightings are picked for you.", TextSize = 14, TextColor3 = C.soft, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, -24, 0, 150), Position = UDim2.fromOffset(12, 320), Parent = left })
	local tabs = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -312, 0, 46), Position = UDim2.fromOffset(312, 0), Parent = body })
	Kit.list(tabs, 6, Enum.FillDirection.Horizontal)
	local head = label({ RichText = true, TextSize = 15, TextColor3 = C.soft, TextWrapped = true, Size = UDim2.new(1, -316, 0, 36), Position = UDim2.fromOffset(314, 46), Parent = body })
	local area = Kit.scroller({ parent = body, size = UDim2.new(1, -312, 1, -84), pos = UDim2.fromOffset(312, 84) })
	local shown = ""
	local buttons = {}
	local function draw()
		local d, s = State.data, State.stats()
		local up, st, now = P.Upgrades.Info, P.Upgrades.Stars, os.time()
		local charm = 1
		for _, id in ipairs(d.charmsOn) do local x = P.Charms.Info[id] if x.stat == "luck" and x.mult then charm *= x.mult end end
		title.Text = string.format("Luck x%.2f", s.luck)
		parts.Text = string.format("🍀 Upgrade   x%.2f\n⭐ Eternal Luck   x%.2f\n%s Sniper   x%.2f\n📖 Collection   x%.2f\n⭐ Ascensions   x%.2f\n🧿 Charms   x%.2f\n🧪 Luck boost   x%d%s\n🎉 Server events   x%.2f",
			up.luck.value(d.upgrades.luck or 0), st.starLuck.value(d.stars.starLuck or 0), s.sniper.icon, s.sniper.luck, P.F.indexLuck(d), 1 + P.Economy.RebirthLuck * d.rebirths, charm,
			if (d.boosts.luck or 0) > now then 2 else 1, if (d.boosts.luck or 0) > now then "  (" .. P.N.time(d.boosts.luck - now) .. ")" else "", State.events.luck)
		destiny(d.destiny / P.Economy.DestinyEvery, d.destiny .. " / " .. P.Economy.DestinyEvery)
		for id, b in pairs(buttons) do b.setColor(if id == zone then C.green else C.grey) end
		-- gods you can already see here are skipped, so they are part of the exact odds
		local near, names = {}, {}
		for _, v in pairs(GodView.views) do
			if v.s.god and v.s.zone == zone and not v.s.boss and not near[v.s.god] then
				near[v.s.god] = true
				table.insert(names, v.s.god)
			end
		end
		table.sort(names)
		local key = zone .. string.format("%.3f", s.luck) .. table.concat(State.season.active, ",") .. table.concat(names, ",")
		if key == shown then return end
		shown = key
		local bless = P.F.blessingOdds(s.luck)
		local z = P.Zones.Info[zone]
		place.Text = if z.favor > 1 then z.icon .. " " .. z.name .. "   x" .. z.favor .. "\n<font size=\"13\">Extra luck here for Uncommon to Legendary gods, already counted in these odds.</font>" else ""
		head.Text = string.format("Chance for each new sighting right now. Blessings on capture: Gilded x2 %s, Astral x5 %s, Prismatic x15 %s", P.N.percent(bless.Gilded), P.N.percent(bless.Astral), P.N.percent(bless.Prismatic))
		Kit.clear(area)
		local boosted = P.F.sightingOdds(zone, s.luck * 2, State.season.active, near)
		local twice = {}
		for _, o in ipairs(boosted) do twice[o.id] = o.p end
		local list = P.F.sightingOdds(zone, s.luck, State.season.active, near)
		local listed = {}
		for _, o in ipairs(list) do listed[o.id] = true end
		for _, id in ipairs(names) do if not listed[id] then table.insert(list, { id = id, rarity = P.Gods.Info[id].rarity, p = 0, here = true }) end end
		for i, o in ipairs(list) do
			local info = P.Rarities.Info[o.rarity]
			local f = make("Frame", { Size = UDim2.new(1, -8, 0, 32), LayoutOrder = i, BackgroundColor3 = info.color:Lerp(C.white, 0.7), Parent = area })
			Kit.corner(f, 9)
			label({ Text = (if State.data.index[o.id] or o.rarity ~= "SECRET" then P.Gods.Info[o.id].name else "? ? ?"), TextSize = 16, Size = UDim2.fromOffset(170, 32), Position = UDim2.fromOffset(10, 0), Parent = f, TextTruncate = Enum.TextTruncate.AtEnd })
			label({ Text = o.rarity, TextSize = 14, TextColor3 = Kit.dark(info.color2, 0.3), Size = UDim2.fromOffset(90, 32), Position = UDim2.fromOffset(184, 0), Parent = f })
			label({ Text = if o.here then "In view now" else P.N.percent(o.p), TextSize = 16, Size = UDim2.fromOffset(110, 32), Position = UDim2.fromOffset(270, 0), TextXAlignment = P.Right, Parent = f })
			label({ Text = if o.here then "" else "x2: " .. P.N.percent(twice[o.id] or 0), TextSize = 13, TextColor3 = C.soft, Size = UDim2.fromOffset(120, 32), Position = UDim2.fromOffset(388, 0), TextXAlignment = P.Right, Parent = f })
		end
		label({ Text = "The small column shows the odds with a x2 luck boost. A god you can already see is skipped while another of its rarity is free. About " .. math.floor(P.Seasons.TargetChance * 100) .. "% of spawns during events are bonus targets instead of gods. Percentages are rounded, so they may not add up to exactly 100%.", TextSize = 13, TextColor3 = C.soft, TextWrapped = true, Size = UDim2.new(1, -8, 0, 68), LayoutOrder = 999, Parent = area })
	end
	Kit.list(area, 4)
	for i, id in ipairs(P.Zones.Order) do
		buttons[id] = Kit.button({ parent = tabs, text = P.Zones.Info[id].icon, size = UDim2.fromOffset(76, 42), textSize = 24, order = i, color = C.grey, onClick = function() zone = id draw() end })
	end
	ctx.slow = draw
	ctx.onOpen = function() zone = State.zone or "beach" shown = "" draw() end
end }
