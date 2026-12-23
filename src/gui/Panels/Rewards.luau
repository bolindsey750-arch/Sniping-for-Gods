--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State = P.Kit, P.C, P.make, P.label, P.State
return { title = "🎁 Rewards", color = C.pink, w = 880, h = 540, build = function(body, ctx)
	local area = make("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = body })
	local function draw()
		area:ClearAllChildren()
		local d = State.data
		local today = os.time() // 86400
		local gap = today - d.daily.last
		local ready = gap >= 1
		local streak = if ready and d.daily.last > 0 and gap > 1 then math.max(0, d.daily.streak - 1) else d.daily.streak
		local current = if ready then streak % 7 + 1 else (streak - 1) % 7 + 1
		label({ Text = "Daily rewards   🔥 " .. d.daily.streak .. " day streak", TextSize = 22, Size = UDim2.fromOffset(500, 28), Position = UDim2.fromOffset(6, 0), Parent = area })
		label({ Text = "Miss a day? You only go back one step.", TextSize = 15, TextColor3 = C.soft, Size = UDim2.new(1, -512, 0, 28), Position = UDim2.fromOffset(506, 0), TextXAlignment = P.Right, Parent = area })
		local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 180), Position = UDim2.fromOffset(2, 34), Parent = area })
		Kit.list(row, 8, Enum.FillDirection.Horizontal)
		for i, r in ipairs(P.Quests.DailyRewards) do
			local got = if ready then i < current else i <= current
			local isNow = ready and i == current
			local f = Kit.card({ parent = row, size = UDim2.fromOffset(113, 176), order = i, line = if isNow then C.green else nil, thick = if isNow then 5 else nil, color = if got then P.hex("E2F6E8") elseif i == 7 then P.hex("FFF2C9") else nil })
			label({ Text = "Day " .. i, TextSize = 17, TextColor3 = C.soft, Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 4), TextXAlignment = P.Center, Parent = f })
			label({ Text = if got then "✅" else r.icon, TextSize = 46, Size = UDim2.new(1, 0, 0, 58), Position = UDim2.fromOffset(0, 28), TextXAlignment = P.Center, Parent = f })
			label({ Text = r.text, TextSize = 14, TextWrapped = true, Size = UDim2.new(1, -12, 0, 36), Position = UDim2.fromOffset(6, 88), TextXAlignment = P.Center, Parent = f })
			if isNow then Kit.button({ parent = f, text = "Claim!", size = UDim2.new(1, -14, 0, 42), pos = UDim2.fromOffset(7, 128), color = C.green, textSize = 18, onClick = function() P.claim("🎁 Day " .. i .. " reward", "claimDaily") end }) end
		end
		label({ Text = "Playtime gifts", TextSize = 22, Size = UDim2.fromOffset(300, 28), Position = UDim2.fromOffset(6, 226), Parent = area })
		label({ Text = "Resets every day", TextSize = 15, TextColor3 = C.soft, Size = UDim2.new(1, -312, 0, 28), Position = UDim2.fromOffset(306, 226), TextXAlignment = P.Right, Parent = area })
		local grid = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 200), Position = UDim2.fromOffset(2, 258), Parent = area })
		Kit.grid(grid, 278, 88, 9)
		for i, g in ipairs(P.Quests.Playtime) do
			local got = d.play.claimed["g" .. i]
			local left = g.minutes * 60 - d.play.seconds
			local f = Kit.card({ parent = grid, size = UDim2.new(), order = i, line = if not got and left <= 0 then C.green else nil })
			label({ Text = if got then "✅" else g.icon, TextSize = 40, Size = UDim2.fromOffset(68, 88), TextXAlignment = P.Center, Parent = f })
			label({ Text = g.text, TextSize = 14, TextWrapped = true, Size = UDim2.new(1, -76, 0, 34), Position = UDim2.fromOffset(68, 4), Parent = f })
			Kit.button({ parent = f, text = if got then "Claimed" elseif left <= 0 then "Open!" else P.N.time(left), size = UDim2.fromOffset(130, 38), pos = UDim2.fromOffset(68, 42), textSize = 17, color = if not got and left <= 0 then C.green else C.grey, onClick = function() if not got and left <= 0 then P.claim("🎁 Gift opened!", "claimPlay", i) end end })
		end
	end
	State.on({ "daily", "play" }, function() if ctx.visible() then draw() end end)
	ctx.onOpen = draw
end }
