--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, State, label = P.Kit, P.C, P.State, P.label
-- turns the camera towards the pedestals once the character has arrived
local function faceTemple()
	task.wait(0.25)
	local root = game:GetService("Players").LocalPlayer.Character and game:GetService("Players").LocalPlayer.Character.PrimaryPart
	if not root or not State.plot then return end
	local middle = P.Layout.plot(State.plot).Position
	local away = (root.Position - middle).Unit
	workspace.CurrentCamera.CFrame = CFrame.lookAt(root.Position + away * 12 + Vector3.new(0, 6, 0), middle)
end
return { title = "🏛️ My Temple", color = C.blue, w = 780, h = 520, build = function(body, ctx)
	local top = Kit.card({ parent = body, size = UDim2.new(1, 0, 0, 76) })
	local grid = Kit.scroller({ parent = body, size = UDim2.new(1, 0, 1, -86), pos = UDim2.fromOffset(0, 86) })
	Kit.grid(grid, 134, 152, 9)
	return P.live(ctx, { "placed", "baseLevel", "gods" }, function()
		Kit.clear(top)
		Kit.clear(grid)
		local d = State.data
		local level, nextLevel = P.Balance.Bases[d.baseLevel], P.Balance.Bases[d.baseLevel + 1]
		local n = State.count(d.placed)
		label({ Text = "👑 " .. n .. " / " .. level.slots .. " on display", TextSize = 21, Size = UDim2.fromOffset(240, 28), Position = UDim2.fromOffset(16, 10), Parent = top })
		label({ Text = "+" .. P.price(State.income()) .. " per second", TextSize = 17, TextColor3 = Kit.dark(C.green, 0.4), Size = UDim2.fromOffset(240, 22), Position = UDim2.fromOffset(16, 40), Parent = top })
		Kit.button({ parent = top, text = "✨ Place best", size = UDim2.fromOffset(150, 52), pos = UDim2.new(1, -492, 0, 12), color = C.green, textSize = 18, onClick = function()
			local ok, text = State.act("placeBest")
			if ok then State.toast(text, "good") end
		end })
		if nextLevel then
			local b = Kit.button({ parent = top, text = "⬆ " .. nextLevel.slots .. " places\n" .. P.price(nextLevel.price), size = UDim2.fromOffset(170, 52), pos = UDim2.new(1, -332, 0, 12), color = C.orange, textSize = 16, onClick = function()
				local ok, text = State.act("expand")
				if ok then P.Sounds.play("buy") State.toast(text, "good") end
			end })
			b.setEnabled(d.glory >= nextLevel.price)
		end
		Kit.button({ parent = top, text = "Go there", size = UDim2.fromOffset(136, 52), pos = UDim2.new(1, -150, 0, 12), color = C.blue, textSize = 18, onClick = function() if State.act("go", "temple") then ctx.close() faceTemple() end end })
		for i = 1, level.slots do
			local uid = d.placed[tostring(i)]
			local e = uid and d.gods[uid]
			if e then
				P.godCard(grid, e, { w = 134, h = 152, order = i, line2 = "+" .. P.N.short(P.Odds.income(e)) .. "/s", badge = if i == 1 then "⭐" else nil, onClick = function() State.act("place", uid) end })
			else
				local f = Kit.card({ parent = grid, size = UDim2.new(), order = 100 + i, color = C.paper })
				label({ Text = "Empty", TextSize = 16, TextColor3 = C.soft, Size = UDim2.fromScale(1, 1), TextXAlignment = P.Center, Parent = f })
			end
		end
	end)
end }
