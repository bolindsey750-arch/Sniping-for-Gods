--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, State, label = P.Kit, P.C, P.State, P.label
return { title = "🗺️ Hunting Zones", color = C.green, w = 760, h = 540, build = function(body, ctx)
	local list = Kit.scroller({ parent = body, size = UDim2.fromScale(1, 1) })
	Kit.list(list, 10)
	return P.live(ctx, { "zones", "sniper" }, function()
		Kit.clear(list)
		local d, nextOne = State.data, true
		for i, id in ipairs(P.Zones.Order) do
			local z = P.Zones.Info[id]
			local open = d.zones[id]
			local f = Kit.card({ parent = list, size = UDim2.new(1, -10, 0, 104), order = i, line = z.color, thick = 3 })
			label({ Text = z.icon, TextSize = 52, Size = UDim2.fromOffset(84, 100), TextXAlignment = P.Center, Parent = f })
			label({ Text = z.name, TextSize = 24, Size = UDim2.fromOffset(400, 28), Position = UDim2.fromOffset(88, 10), Parent = f })
			local reach = State.sniper().range >= z.distance + P.Zones.Lanes
			label({ Text = string.format("📏 %d studs away%s     💎 x%s income", z.distance, if reach then " ✓" else " (your range: " .. State.sniper().range .. ")", P.N.short(z.income)), TextSize = 16, TextColor3 = if reach then Kit.dark(C.green, 0.45) else Kit.dark(C.red, 0.3), Size = UDim2.fromOffset(460, 22), Position = UDim2.fromOffset(88, 40), Parent = f })
			local best = ""
			for _, r in ipairs({ "Divine", "Godlike", "Secret" }) do
				local p = 0
				for _, g in ipairs(P.Registry.ByZone[id]) do if P.Registry.Info[g].rarity == r then p += P.Registry.Info[g].spawn end end
				if p > 0 then best ..= r .. " " .. P.N.oneIn(p) .. "     " end
			end
			label({ Text = best, TextSize = 14, TextColor3 = C.soft, Size = UDim2.fromOffset(470, 20), Position = UDim2.fromOffset(88, 66), Parent = f })
			local size, pos = UDim2.fromOffset(150, 54), UDim2.new(1, -164, 0, 24)
			if open then
				label({ Text = "✅ Open", TextSize = 20, TextColor3 = Kit.dark(C.green, 0.35), Size = size, Position = pos, TextXAlignment = P.Center, Parent = f })
			elseif nextOne then
				local b = Kit.button({ parent = f, text = P.price(z.price), size = size, pos = pos, color = C.orange, onClick = function()
					local ok, text = State.act("unlockZone", id)
					if ok then State.toast(text, "good") end
				end })
				b.setEnabled(d.glory >= z.price)
			else
				label({ Text = "🔒 " .. P.price(z.price), TextSize = 17, TextColor3 = C.soft, Size = size, Position = pos, TextXAlignment = P.Center, Parent = f })
			end
			if not open then nextOne = false end
		end
	end)
end }
