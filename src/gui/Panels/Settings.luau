--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State = P.Kit, P.C, P.make, P.label, P.State
return { title = "⚙️ Settings", color = C.grey, w = 640, h = 500, build = function(body, ctx)
	local area = Kit.scroller({ parent = body, size = UDim2.fromScale(1, 1) })
	Kit.list(area, 8)
	local rows = { { "sfx", "🔊", "Sound effects", "Shots, captures and buttons" }, { "shake", "📳", "Camera shake", "Turn off if it bothers you" }, { "trades", "🤝", "Trade requests", "Let other players ask to trade" }, { "low", "🚀", "Low detail mode", "Simpler models and fewer effects, for slower devices" } }
	if P.Sounds.hasMusic then table.insert(rows, 1, { "music", "🎵", "Music", "Background music" }) end
	local function draw()
		Kit.clear(area)
		for i, r in ipairs(rows) do
			local on = State.data.settings[r[1]]
			local f = Kit.card({ parent = area, size = UDim2.new(1, -8, 0, 72), order = i })
			label({ Text = r[2], TextSize = 34, Size = UDim2.fromOffset(66, 72), TextXAlignment = P.Center, Parent = f })
			label({ Text = r[3], TextSize = 20, Size = UDim2.fromOffset(330, 24), Position = UDim2.fromOffset(68, 12), Parent = f })
			label({ Text = r[4], TextSize = 14, TextColor3 = C.soft, Size = UDim2.fromOffset(370, 20), Position = UDim2.fromOffset(68, 38), Parent = f })
			Kit.button({ parent = f, text = if on then "ON" else "OFF", size = UDim2.fromOffset(100, 46), pos = UDim2.new(1, -112, 0, 13), color = if on then C.green else C.grey, onClick = function() State.act("setting", r[1], not on) end })
		end
		label({ Text = "PC: click to shoot, right-click or Q to scope.\nController: right trigger shoots, left trigger scopes. D-pad moves through menus, A selects, B closes.", TextSize = 15, TextColor3 = C.soft, TextWrapped = true, Size = UDim2.new(1, -8, 0, 58), LayoutOrder = 99, Parent = area })
	end
	State.on("settings", function() if ctx.visible() then draw() end end)
	ctx.onOpen = draw
end }
