--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
return { title = "⭐ Ascend", color = C.purple, w = 900, h = 560, build = function(body, ctx)
	local left = Kit.card({ parent = body, size = UDim2.fromOffset(330, 470), line = C.purple, thick = 3 })
	Kit.gradient(left, C.white, P.hex("E9DBFF"))
	label({ Text = "⭐", TextSize = 78, Size = UDim2.new(1, 0, 0, 86), Position = UDim2.fromOffset(0, 6), TextXAlignment = P.Center, Parent = left })
	local count = label({ TextSize = 22, Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 92), TextXAlignment = P.Center, Parent = left })
	local gain = label({ RichText = true, TextSize = 17, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, -32, 0, 82), Position = UDim2.fromOffset(16, 126), Parent = left })
	label({ RichText = true, Text = '<font color="#1FA84F">You keep:</font> every god, your base, zones, stars, charms, event snipers\n<font color="#D83A4E">You restart:</font> Glory, Glory upgrades, regular snipers', TextSize = 15, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, -32, 0, 96), Position = UDim2.fromOffset(16, 214), Parent = left })
	local bar = Kit.bar({ parent = left, size = UDim2.new(1, -32, 0, 30), pos = UDim2.fromOffset(16, 326), color = C.purple, textSize = 16 })
	local sure = 0
	local go
	go = Kit.button({ parent = left, text = "Ascend!", size = UDim2.new(1, -32, 0, 70), pos = UDim2.fromOffset(16, 376), color = C.purple, textSize = 28, onClick = function()
		if State.data.glory < P.F.rebirthCost(State.data.rebirths) then State.toast("Keep hunting! You need more Glory.", "info") return end
		if os.clock() - sure > 4 then
			sure = os.clock()
			go.setText("Sure? Tap again!")
			task.delay(4, function() go.setText("Ascend!") end)
			return
		end
		sure = 0
		local ok, stars = State.act("rebirth")
		if ok then
			P.Sounds.play("big")
			P.Effects.shake(1)
			State.emitReward("⭐ You ascended!", { stars = stars })
		end
	end })
	local head = label({ TextSize = 22, Size = UDim2.new(1, -350, 0, 28), Position = UDim2.fromOffset(348, 2), Parent = body })
	local area = Kit.scroller({ parent = body, size = UDim2.new(1, -340, 1, -36), pos = UDim2.fromOffset(340, 34) })
	Kit.list(area, 8)
	local rows = {}
	for i, id in ipairs(P.Upgrades.StarOrder) do
		local u = P.Upgrades.Stars[id]
		local f = Kit.card({ parent = area, size = UDim2.new(1, -8, 0, 76), order = i })
		label({ Text = u.icon, TextSize = 38, Size = UDim2.fromOffset(66, 76), TextXAlignment = P.Center, Parent = f })
		local name = label({ TextSize = 18, Size = UDim2.new(1, -200, 0, 22), Position = UDim2.fromOffset(68, 6), Parent = f })
		label({ Text = u.desc, TextSize = 13, TextColor3 = C.soft, Size = UDim2.new(1, -200, 0, 16), Position = UDim2.fromOffset(68, 28), Parent = f })
		local change = label({ RichText = true, TextSize = 16, Size = UDim2.new(1, -200, 0, 20), Position = UDim2.fromOffset(68, 48), Parent = f })
		local b = Kit.button({ parent = f, text = "", size = UDim2.fromOffset(110, 52), pos = UDim2.new(1, -120, 0, 12), color = C.purple, onClick = function()
			if P.buy("starUpgrade", id) then Kit.pop(change, 1.25) end
		end })
		rows[id] = function()
			local l = State.data.stars[id] or 0
			name.Text = u.name .. "  " .. l .. "/" .. u.max
			if l >= u.max then
				change.Text = u.show(u.value(l)) .. "  ✨ MAX"
				b.setText("MAX")
				b.setEnabled(false)
			else
				change.Text = string.format('%s  <font color="#1FA84F">➜ %s</font>', u.show(u.value(l)), u.show(u.value(l + 1)))
				b.setText("⭐ " .. u.cost(l))
				b.setEnabled(State.data.starsLeft >= u.cost(l))
			end
		end
	end
	ctx.tick = function()
		local d = State.data
		local cost = P.F.rebirthCost(d.rebirths)
		count.Text = "Ascensions: " .. d.rebirths
		gain.Text = string.format("Next one gives you:\n⭐ %d stars\n💎 x%.1f ➜ x%.1f Glory\n🍀 x%.2f ➜ x%.2f luck", P.F.rebirthStars(d.rebirths), 1 + d.rebirths * 0.5, 1.5 + d.rebirths * 0.5, 1 + d.rebirths * 0.25, 1.25 + d.rebirths * 0.25)
		bar(d.glory / cost, "💎 " .. short(math.min(d.glory, cost)) .. " / " .. short(cost))
		go.setEnabled(d.glory >= cost)
		head.Text = "Permanent perks    ⭐ " .. short(d.starsLeft) .. " to spend"
		for _, fn in pairs(rows) do fn() end
	end
	State.on({ "stars", "starsLeft", "rebirths" }, function() if ctx.visible() then ctx.tick() end end)
	ctx.onOpen = ctx.tick
end }
