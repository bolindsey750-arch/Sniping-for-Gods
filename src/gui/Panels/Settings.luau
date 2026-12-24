--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, State, label = P.Kit, P.C, P.State, P.label
return { title = "⚙️ Settings", color = C.grey, w = 560, h = 440, build = function(body, ctx)
	local list = P.make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = body })
	Kit.list(list, 9)
	return P.live(ctx, "settings", function()
		Kit.clear(list)
		local s = State.data.settings
		for i, x in ipairs({ { "sfx", "🔊 Sound effects" }, { "shake", "📳 Camera shake" }, { "quick", "⏩ Short reveals (only big finds get the full show)" }, { "low", "🐢 Simple graphics for slow devices" } }) do
			local f = Kit.card({ parent = list, size = UDim2.new(1, 0, 0, 58), order = i })
			label({ Text = x[2], TextSize = 17, Size = UDim2.new(1, -130, 1, 0), Position = UDim2.fromOffset(14, 0), TextWrapped = true, Parent = f })
			Kit.button({ parent = f, text = if s[x[1]] then "On" else "Off", size = UDim2.fromOffset(92, 42), pos = UDim2.new(1, -106, 0, 8), color = if s[x[1]] then C.green else C.grey, onClick = function() State.act("setting", x[1], if s[x[1]] then 0 else 1) end })
		end
		local f = Kit.card({ parent = list, size = UDim2.new(1, 0, 0, 66), order = 9 })
		local names = { "Keep everything", "Sell plain Common", "Sell up to Uncommon", "Sell up to Rare", "Sell up to Epic" }
		label({ Text = "💎 Plain duplicates while hunting", TextSize = 17, Size = UDim2.new(1, -230, 1, 0), Position = UDim2.fromOffset(14, 0), TextWrapped = true, Parent = f })
		Kit.button({ parent = f, text = names[s.keep], size = UDim2.fromOffset(200, 46), pos = UDim2.new(1, -214, 0, 9), color = C.blue, textSize = 16, onClick = function() State.act("setting", "keep", s.keep % 5 + 1) end })
	end)
end }
