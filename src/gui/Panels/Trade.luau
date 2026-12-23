--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
return { title = "🤝 Players", color = C.pink, w = 860, h = 540, build = function(body, ctx)
	label({ Text = "Trade gods, look at collections, or visit a base.", TextSize = 18, TextColor3 = C.soft, Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(6, 0), Parent = body })
	local area = Kit.scroller({ parent = body, size = UDim2.new(1, 0, 1, -32), pos = UDim2.fromOffset(0, 32) })
	Kit.list(area, 8)
	local function draw()
		Kit.clear(area)
		local list = P.Players:GetPlayers()
		table.sort(list, function(a, b) return (a:GetAttribute("Captures") or 0) > (b:GetAttribute("Captures") or 0) end)
		for i, plr in ipairs(list) do
			local mine = plr == P.me
			local f = Kit.card({ parent = area, size = UDim2.new(1, -8, 0, 76), order = i, line = if mine then C.pink else nil })
			label({ Text = ({ "🥇", "🥈", "🥉" })[i] or tostring(i), TextSize = 28, Size = UDim2.fromOffset(50, 76), TextXAlignment = P.Center, Parent = f })
			local face = make("ImageLabel", { Size = UDim2.fromOffset(60, 60), Position = UDim2.fromOffset(50, 8), BackgroundColor3 = P.hex("FFE3F0"), Image = "rbxthumb://type=AvatarHeadShot&id=" .. math.max(1, plr.UserId) .. "&w=100&h=100", Parent = f })
			Kit.round(face)
			label({ Text = (if plr:GetAttribute("VIP") then "👑 " else "") .. plr.DisplayName .. (if mine then " (you)" else ""), TextSize = 20, Size = UDim2.fromOffset(260, 24), Position = UDim2.fromOffset(122, 12), Parent = f, TextTruncate = Enum.TextTruncate.AtEnd })
			label({ Text = "👑 " .. short(plr:GetAttribute("Captures") or 0) .. " captures   ⭐ " .. (plr:GetAttribute("Rebirths") or 0), TextSize = 15, TextColor3 = C.soft, Size = UDim2.fromOffset(280, 20), Position = UDim2.fromOffset(122, 40), Parent = f })
			if not mine then
				Kit.button({ parent = f, text = "🤝 Trade", size = UDim2.fromOffset(116, 48), pos = UDim2.new(1, -372, 0, 14), color = C.green, textSize = 17, onClick = function() P.buy("tradeRequest", plr.UserId) end })
				Kit.button({ parent = f, text = "🔍 Look", size = UDim2.fromOffset(112, 48), pos = UDim2.new(1, -248, 0, 14), color = C.purple, textSize = 17, onClick = function() ctx.open("Inspect", plr.UserId) end })
				Kit.button({ parent = f, text = "🏠 Visit", size = UDim2.fromOffset(112, 48), pos = UDim2.new(1, -128, 0, 14), color = C.blue, textSize = 17, onClick = function() ctx.close() State.act("visit", plr.UserId) end })
			end
		end
		if #list == 1 then
			local f = Kit.card({ parent = area, size = UDim2.new(1, -8, 0, 90), order = 99 })
			label({ Text = "You're the only one here. Invite a friend to trade!", TextSize = 19, TextColor3 = C.soft, Size = UDim2.fromScale(1, 1), TextXAlignment = P.Center, Parent = f })
		end
	end
	local n = 0
	ctx.slow = function() n += 1 if n % 6 == 0 then draw() end end
	P.Players.PlayerAdded:Connect(function() if ctx.visible() then draw() end end)
	P.Players.PlayerRemoving:Connect(function() if ctx.visible() then task.defer(draw) end end)
	ctx.onOpen = draw
end }
