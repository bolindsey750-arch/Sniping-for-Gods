--!nonstrict
-- Only offered to admins, and the server checks again on every press.
local P = require(script.Parent.Common)
local Kit, C, make, label, State = P.Kit, P.C, P.make, P.label, P.State
local Admins = require(game:GetService("ReplicatedStorage").Shared.Config.Admins)
return { title = "🛠️ Admin Events", color = P.hex("4B3A86"), w = 900, h = 570, build = function(body, ctx)
	local scope = "here"
	local top = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), Parent = body })
	Kit.list(top, 8, Enum.FillDirection.Horizontal)
	local here, all
	local function paint() here.setColor(if scope == "here" then C.green else C.grey) all.setColor(if scope == "all" then C.red else C.grey) end
	here = Kit.button({ parent = top, text = "This server", size = UDim2.fromOffset(150, 42), order = 1, color = C.green, textSize = 17, onClick = function() scope = "here" paint() end })
	all = Kit.button({ parent = top, text = "ALL servers", size = UDim2.fromOffset(150, 42), order = 2, color = C.grey, textSize = 17, onClick = function() scope = "all" paint() end })
	Kit.button({ parent = top, text = "Stop events", size = UDim2.fromOffset(140, 42), order = 3, color = C.red, textSize = 17, onClick = function() P.buy("adminStop") end })
	local box = make("TextBox", { Size = UDim2.fromOffset(280, 40), BackgroundColor3 = C.white, PlaceholderText = "Type an announcement...", TextSize = 17, ClearTextOnFocus = false, LayoutOrder = 4, Parent = top, TextXAlignment = Enum.TextXAlignment.Left, ClipsDescendants = true })
	Kit.corner(box, 10)
	Kit.stroke(box, C.line, 2.5)
	Kit.pad(box, 10, 0)
	Kit.button({ parent = top, text = "Say", size = UDim2.fromOffset(80, 42), order = 5, color = C.blue, textSize = 17, onClick = function() if P.buy("adminSay", box.Text) then box.Text = "" end end })
	local grid = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 218), Position = UDim2.fromOffset(2, 54), Parent = body })
	Kit.grid(grid, 208, 66, 10)
	for i, id in ipairs(P.Events.Order) do
		local e = P.Events.Info[id]
		Kit.button({ parent = grid, text = e.icon .. " " .. e.name, size = UDim2.new(), order = i, color = Kit.dark(e.color, 0.12), textSize = 16, onClick = function() P.buy("adminEvent", id, scope) end })
	end
	label({ Text = "Season", TextSize = 18, Size = UDim2.fromOffset(100, 40), Position = UDim2.fromOffset(6, 286), Parent = body })
	local seasons = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -90, 0, 44), Position = UDim2.fromOffset(84, 284), Parent = body })
	Kit.list(seasons, 6, Enum.FillDirection.Horizontal)
	for i, s in ipairs({ { "auto", "By date" }, { "none", "None" }, { "winter", "❄️" }, { "christmas", "🎄" }, { "summer", "🌞" }, { "halloween", "🎃" }, { "easter", "🐣" } }) do
		Kit.button({ parent = seasons, text = s[2], size = UDim2.fromOffset(if i < 3 then 110 else 72, 42), order = i, color = C.teal, textSize = if i < 3 then 16 else 22, onClick = function() P.buy("adminSeason", s[1]) end })
	end
	local logTop = 334
	if State.studio then
		-- free Glory so every zone and rifle can be tested quickly
		label({ Text = "Give Glory", TextSize = 18, Size = UDim2.fromOffset(120, 40), Position = UDim2.fromOffset(6, 338), Parent = body })
		local gifts = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -130, 0, 44), Position = UDim2.fromOffset(124, 336), Parent = body })
		Kit.list(gifts, 6, Enum.FillDirection.Horizontal)
		for i, amount in ipairs(Admins.TestGlory) do
			Kit.button({ parent = gifts, text = "💎 +" .. P.short(amount), size = UDim2.fromOffset(150, 42), order = i, color = C.green, textSize = 18, onClick = function() P.buy("adminGlory", i) end })
		end
		label({ Text = "Studio only", TextSize = 15, TextColor3 = C.soft, Size = UDim2.fromOffset(110, 42), LayoutOrder = 9, Parent = gifts })
		label({ Text = "Go to boss", TextSize = 18, Size = UDim2.fromOffset(120, 40), Position = UDim2.fromOffset(6, 390), Parent = body })
		local lairs = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -130, 0, 44), Position = UDim2.fromOffset(124, 388), Parent = body })
		Kit.list(lairs, 6, Enum.FillDirection.Horizontal)
		for i, id in ipairs(P.Bosses.Order) do
			Kit.button({ parent = lairs, text = P.Bosses.Info[id].icon .. " " .. P.Bosses.Info[id].tag, size = UDim2.fromOffset(116, 42), order = i, color = C.red, textSize = 15, onClick = function()
				ctx.close()
				P.buy("adminLair", i)
			end })
		end
		logTop = 438
	end
	label({ Text = "Log (also saved)", TextSize = 16, TextColor3 = C.soft, Size = UDim2.fromOffset(300, 22), Position = UDim2.fromOffset(6, logTop), Parent = body })
	local logArea = Kit.scroller({ parent = body, size = UDim2.new(1, 0, 1, -logTop - 26), pos = UDim2.fromOffset(0, logTop + 24) })
	local text = label({ TextSize = 14, TextYAlignment = Enum.TextYAlignment.Top, AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, -8, 0, 0), Parent = logArea })
	local n = 0
	local function log()
		local ok, list = State.act("adminLog")
		if not ok then return end
		local out = {}
		for _, l in ipairs(list) do if l.cmd ~= "adminLog" then table.insert(out, os.date("!%H:%M ", l.t) .. l.user .. "  " .. l.cmd .. "  " .. l.detail .. (if l.ok then "" else "  DENIED")) end end
		text.Text = if #out == 0 then "Nothing yet" else table.concat(out, "\n")
	end
	ctx.slow = function() n += 1 if n % 8 == 0 then log() end end
	ctx.onOpen = function() paint() log() end
end }
