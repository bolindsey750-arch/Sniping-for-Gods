--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
local BossView = require(P.me.PlayerScripts.Client.Controllers.BossView)
return { title = "🗺️ Island Map", color = C.teal, w = 900, h = 560, build = function(body, ctx)
	local quick = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 52), Parent = body })
	Kit.list(quick, 10, Enum.FillDirection.Horizontal)
	local function go(id)
		return function()
			ctx.close()
			State.act("travel", id)
		end
	end
	Kit.button({ parent = quick, text = "🏠 My base", size = UDim2.fromOffset(200, 48), color = C.blue, order = 1, onClick = go("base") })
	Kit.button({ parent = quick, text = "⛲ Trading plaza", size = UDim2.fromOffset(220, 48), color = C.pink, order = 2, onClick = go("plaza") })
	local relics = label({ TextSize = 18, TextColor3 = C.soft, Size = UDim2.fromOffset(400, 48), LayoutOrder = 3, Parent = quick })
	local area = Kit.scroller({ parent = body, size = UDim2.new(1, 0, 1, -58), pos = UDim2.fromOffset(0, 58) })
	Kit.grid(area, 420, 128, 12)
	local bossLines = {}
	local function draw()
		Kit.clear(area)
		local d = State.data
		relics.Text = "🗝️ Hidden relics: " .. State.count(d.relics) .. " / 6"
		for i, id in ipairs(P.Zones.Order) do
			local z = P.Zones.Info[id]
			local open = d.zones[id]
			local f = Kit.card({ parent = area, size = UDim2.new(), order = i, line = z.color, thick = 4 })
			Kit.gradient(f, C.white, z.color:Lerp(C.white, 0.45), 0)
			label({ Text = if open then z.icon else "🔒", TextSize = 50, Size = UDim2.fromOffset(84, 86), TextXAlignment = P.Center, Parent = f })
			label({ Text = "Gods earn x" .. short(z.incomeMult), TextSize = 13, TextColor3 = Kit.dark(C.teal, 0.4), Size = UDim2.fromOffset(110, 16), Position = UDim2.new(1, -118, 0, 7), TextXAlignment = P.Center, Parent = f })
			label({ Text = z.name, TextSize = 22, Size = UDim2.fromOffset(210, 26), Position = UDim2.fromOffset(86, 8), Parent = f })
			label({ Text = z.blurb, TextSize = 14, TextColor3 = C.soft, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(204, 50), Position = UDim2.fromOffset(86, 34), Parent = f })
			local relic = P.Quests.Relics[id]
			label({ Text = if d.relics[id] then relic.icon .. " " .. relic.name .. " found!" else "🗝️ Hint: " .. relic.hint, TextSize = 13, TextColor3 = Kit.dark(z.color, 0.55), Size = UDim2.new(1, -20, 0, 18), Position = UDim2.fromOffset(12, 104), Parent = f, TextTruncate = Enum.TextTruncate.AtEnd })
			local boss = P.Bosses.Info[P.Bosses.ByZone[id]]
			local status = if open then BossView.status(id) else "guards the " .. P.Places.Info[boss.place].name
			bossLines[id] = label({ Text = boss.icon .. " " .. boss.short .. (if open then ": " else " ") .. status, TextSize = 13, TextColor3 = Kit.dark(C.red, 0.3), Size = UDim2.new(1, -24, 0, 16), Position = UDim2.fromOffset(12, 86), Parent = f, TextTruncate = Enum.TextTruncate.AtEnd })
			if open then
				Kit.button({ parent = f, text = "Travel", size = UDim2.fromOffset(106, 52), pos = UDim2.new(1, -116, 0, 24), color = C.green, onClick = go(id) })
			else
				local need = d.rebirths < z.rebirths
				Kit.button({ parent = f, text = if need then "⭐ Ascend " .. z.rebirths .. "x" else "💎 " .. short(z.price), size = UDim2.fromOffset(106, 52), pos = UDim2.new(1, -116, 0, 24), textSize = 17, color = if need or d.glory < z.price then C.grey else C.green, onClick = function()
					if P.buy("buyZone", id) then P.Sounds.play("epic") end
				end })
			end
		end
	end
	State.on({ "zones", "relics", "rebirths" }, function() if ctx.visible() then draw() end end)
	local shown
	ctx.tick = function()
		-- redraw only when something becomes affordable
		local key = ""
		for _, id in ipairs(P.Zones.Order) do key ..= if State.data.glory >= P.Zones.Info[id].price then "1" else "0" end
		if key ~= shown then shown = key draw() end
	end
	ctx.slow = function()
		for id, line in pairs(bossLines) do
			local boss = P.Bosses.Info[P.Bosses.ByZone[id]]
			if State.data.zones[id] then line.Text = boss.icon .. " " .. boss.short .. ": " .. BossView.status(id) end
		end
	end
	ctx.onOpen = draw
end }
