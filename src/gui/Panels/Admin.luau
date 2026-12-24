--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, State = P.Kit, P.C, P.State
return { title = "🛠️ Admin", color = C.ink, w = 700, h = 500, build = function(body)
	local row = P.make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46), Parent = body })
	Kit.list(row, 8, Enum.FillDirection.Horizontal)
	local mode = "adminSend"
	for i, b in ipairs({ { "Glory x100", "adminGlory" }, { "Unlock all", "adminUnlock" }, { "Luck x10", "adminLuck" } }) do
		Kit.button({ parent = row, text = b[1], size = UDim2.fromOffset(130, 42), textSize = 16, order = i, color = C.green, onClick = function() local ok, t = State.act(b[2]) if ok then State.toast(t, "good") end end })
	end
	local toggle
	toggle = Kit.button({ parent = row, text = "Click a god: send it", size = UDim2.fromOffset(230, 42), textSize = 16, order = 9, color = C.purple, onClick = function()
		mode = if mode == "adminSend" then "adminCatch" else "adminSend"
		toggle.setText(if mode == "adminSend" then "Click a god: send it" else "Click a god: catch it")
	end })
	local grid = Kit.scroller({ parent = body, size = UDim2.new(1, 0, 1, -54), pos = UDim2.fromOffset(0, 54) })
	Kit.grid(grid, 124, 34, 6)
	for i, id in ipairs(P.Registry.Order) do
		local god = P.Registry.Info[id]
		Kit.button({ parent = grid, text = god.short, size = UDim2.new(), textSize = 14, order = i, color = Kit.dark(P.Rarities.Info[god.rarity].color2, 0.1), onClick = function() local ok, t = State.act(mode, id) if ok and t then State.toast(t, "good") end end })
	end
	return nil
end }
