--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, State, label = P.Kit, P.C, P.State, P.label
return { title = "🎯 Rifles", color = C.red, w = 760, h = 520, build = function(body, ctx)
	local list = Kit.scroller({ parent = body, size = UDim2.fromScale(1, 1) })
	Kit.list(list, 10)
	return P.live(ctx, { "snipers", "sniper" }, function()
		Kit.clear(list)
		local d = State.data
		local nextOne = true
		for i, id in ipairs(P.Snipers.Order) do
			local s = P.Snipers.Info[id]
			local owned, held = d.snipers[id], d.sniper == id
			local open = owned or nextOne
			local f = Kit.card({ parent = list, size = UDim2.new(1, -10, 0, 98), order = i, line = if held then C.green elseif owned then C.gold else nil, thick = if held then 4 else nil })
			Kit.sniperIcon(f, id, nil, UDim2.fromOffset(170, 92), UDim2.fromOffset(4, 2))
			label({ Text = s.icon .. " " .. (if open then s.name else "? ? ?"), TextSize = 22, Size = UDim2.fromOffset(330, 26), Position = UDim2.fromOffset(184, 10), Parent = f })
			label({ Text = string.format("📏 Range %d     🍀 Luck x%s", s.range, tostring(s.luck)), TextSize = 17, TextColor3 = Kit.dark(C.green, 0.45), Size = UDim2.fromOffset(330, 22), Position = UDim2.fromOffset(184, 38), Parent = f })
			local reach = "No zone in reach"
			for _, z in ipairs(P.Zones.Order) do if P.Zones.Info[z].distance + P.Zones.Lanes <= s.range then reach = "Reaches " .. P.Zones.Info[z].name end end
			label({ Text = reach .. "   •   🔭 x" .. s.zoom .. "   •   " .. s.delay .. "s reload", TextSize = 14, TextColor3 = C.soft, Size = UDim2.fromOffset(350, 20), Position = UDim2.fromOffset(184, 62), Parent = f })
			local size, pos = UDim2.fromOffset(150, 52), UDim2.new(1, -164, 0, 22)
			if held then
				Kit.button({ parent = f, text = "In hand", size = size, pos = pos, color = C.green, textSize = 18 })
			elseif owned then
				Kit.button({ parent = f, text = "Equip", size = size, pos = pos, color = C.blue, onClick = function() State.act("equipSniper", id) end })
			elseif nextOne then
				local b = Kit.button({ parent = f, text = P.price(s.price), size = size, pos = pos, color = C.orange, onClick = function()
					local ok, text = State.act("buySniper", id)
					if ok then P.Sounds.play("buy") State.toast(text, "good") end
				end })
				b.setEnabled(d.glory >= s.price)
			else
				label({ Text = "🔒 " .. P.price(s.price), TextSize = 17, TextColor3 = C.soft, Size = size, Position = pos, TextXAlignment = P.Center, Parent = f })
			end
			if not owned then nextOne = false end
		end
	end)
end }
