--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, label = P.Kit, P.C, P.label
return { title = "❔ How to play", color = C.orange, w = 620, h = 470, build = function(body)
	local list = Kit.scroller({ parent = body, size = UDim2.fromScale(1, 1) })
	Kit.list(list, 9)
	for i, t in ipairs({
		{ "🏹", "Gods step out of the portals on the left and cross the Passage. Shoot one before it leaves on the right." },
		{ "🧵", "Every hit spins a Thread of Fate. It multiplies your luck and decides the god's size and variant." },
		{ "🎯", "A head shot doubles your luck for that catch." },
		{ "🏛️", "Put gods on display in your temple. They earn Glory every second, even a little while you are away." },
		{ "🔭", "The mouse wheel zooms your scope. Better rifles shoot further and bring more luck. Further zones hold stronger gods." },
		{ "📖", "Fill the Index: finished zones bring luck, and every ten gods bring more income." },
		{ "✨", "Very rare finds are announced to everybody and may enter the Hall of Fame on the balcony." },
	}) do
		local f = Kit.card({ parent = list, size = UDim2.new(1, -10, 0, 62), order = i })
		label({ Text = t[1], TextSize = 32, Size = UDim2.fromOffset(60, 62), TextXAlignment = P.Center, Parent = f })
		label({ Text = t[2], TextSize = 16, Size = UDim2.new(1, -76, 1, 0), Position = UDim2.fromOffset(64, 0), TextWrapped = true, Parent = f })
	end
	return nil
end }
