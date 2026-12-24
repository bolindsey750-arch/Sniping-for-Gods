--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, label = P.Kit, P.C, P.label
return { title = "🎓 Chiron's Guide", color = C.teal, w = 780, h = 520, build = function(body, ctx)
	local area = Kit.scroller({ parent = body, size = UDim2.fromScale(1, 1) })
	Kit.list(area, 8)
	for i, r in ipairs({
		{ "🎯", "Shoot gods", "Every hit breaks some of their shield. Break it all and you get a chance to capture them. Your chance is shown under the god." },
		{ "😇", "Aim for the halo", "Hit the gold ring above a god's head for double damage. Hits in a row and long shots pay extra Glory." },
		{ "🏠", "Fill your base", "Gods on pedestals earn Glory every second, even while you're away." },
		{ "🍀", "Get luckier", "Luck decides which gods show up for you. Tap the luck counter to see your exact odds." },
		{ "👑", "Share the big ones", "Divine and better gods appear for everyone on the server. Work together!" },
		{ "🐺", "Fight the bosses", "Every place has its own boss in its own lair. Step out of the red marks, aim for the halo, and bring friends. The first win of the day pays extra." },
		{ "⭐", "Ascend", "Start over with your gods, plus stars for permanent perks." },
		{ "🗝️", "Explore", "Castles, tombs, towers and wrecks can all be entered. Each zone also hides one relic, with a hint on the map." },
	}) do
		local f = Kit.card({ parent = area, size = UDim2.new(1, -8, 0, 84), order = i })
		label({ Text = r[1], TextSize = 42, Size = UDim2.fromOffset(80, 84), TextXAlignment = P.Center, Parent = f })
		label({ Text = r[2], TextSize = 21, Size = UDim2.new(1, -96, 0, 26), Position = UDim2.fromOffset(84, 6), Parent = f })
		label({ Text = r[3], TextSize = 15, TextColor3 = C.soft, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, -96, 0, 46), Position = UDim2.fromOffset(84, 33), Parent = f })
	end
end }
