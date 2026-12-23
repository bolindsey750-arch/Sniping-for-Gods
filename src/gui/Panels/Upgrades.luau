--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
return { title = "⚡ Upgrades", color = C.green, w = 900, h = 560, build = function(body, ctx)
	local amount = 1
	local rows = {}
	local top = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44), Parent = body })
	label({ Text = "Stronger every time. Exact numbers, no surprises.", TextSize = 18, TextColor3 = C.soft, Size = UDim2.new(1, -330, 1, 0), Position = UDim2.fromOffset(6, 0), Parent = top })
	local modes = {}
	for i, m in ipairs({ { 1, "x1" }, { 10, "x10" }, { 0, "MAX" } }) do
		modes[m[1]] = Kit.button({ parent = top, text = m[2], size = UDim2.fromOffset(96, 40), pos = UDim2.new(1, -320 + (i - 1) * 104, 0, 0), color = C.grey, onClick = function()
			amount = m[1]
			ctx.tick()
		end })
	end
	local area = Kit.scroller({ parent = body, size = UDim2.new(1, 0, 1, -50), pos = UDim2.fromOffset(0, 50) })
	Kit.grid(area, 422, 112, 10)
	-- how many levels the chosen button would buy, and for how much
	local function quote(id)
		local u, level, glory = P.Upgrades.Info[id], State.data.upgrades[id] or 0, State.data.glory
		local n, cost = 0, 0
		local limit = if amount == 0 then 100 else amount
		while n < limit and level + n < u.max do
			local c = P.F.upgradeCost(id, level + n)
			if amount == 0 and cost + c > glory then break end
			cost += c
			n += 1
		end
		if n == 0 and level < u.max then n, cost = 1, P.F.upgradeCost(id, level) end
		return n, cost
	end
	for i, id in ipairs(P.Upgrades.Order) do
		local u = P.Upgrades.Info[id]
		local f = Kit.card({ parent = area, size = UDim2.new(), order = i })
		local ic = make("Frame", { Size = UDim2.fromOffset(74, 74), Position = UDim2.fromOffset(10, 10), BackgroundColor3 = C.white, Parent = f })
		Kit.corner(ic, 16)
		Kit.gradient(ic, Kit.lite(C.green, 0.55), Kit.lite(C.green, 0.1))
		local emoji = label({ Text = u.icon, TextSize = 42, Size = UDim2.fromScale(1, 1), TextXAlignment = P.Center, Parent = ic })
		label({ Text = u.name, TextSize = 20, Size = UDim2.fromOffset(200, 22), Position = UDim2.fromOffset(94, 6), Parent = f })
		label({ Text = u.desc, TextSize = 13, TextColor3 = C.soft, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.fromOffset(196, 30), Position = UDim2.fromOffset(94, 28), Parent = f })
		local change = label({ RichText = true, TextSize = 18, Size = UDim2.fromOffset(200, 22), Position = UDim2.fromOffset(94, 60), Parent = f })
		local bar = Kit.bar({ parent = f, size = UDim2.fromOffset(396, 14), pos = UDim2.fromOffset(12, 90), color = C.green, textSize = 12 })
		local buy
		buy = Kit.button({ parent = f, text = "", size = UDim2.fromOffset(112, 58), pos = UDim2.new(1, -122, 0, 14), color = C.green, textSize = 18, onClick = function()
			local ok = P.State.act("upgrade", id, amount)
			if ok then
				P.Sounds.play("buy", 1 + math.random() * 0.15)
				Kit.pop(emoji, 1.5)
				Kit.pop(change, 1.25)
			end
		end })
		rows[id] = function()
			local level = State.data.upgrades[id] or 0
			local now = u.show(u.value(level))
			bar(level / u.max, "Level " .. level .. " / " .. u.max)
			if level >= u.max then
				change.Text = now .. "  ✨ MAX"
				buy.setText("MAX")
				buy.setEnabled(false)
				return
			end
			local n, cost = quote(id)
			change.Text = string.format('%s  <font color="#1FA84F">➜ %s</font>', now, u.show(u.value(level + n)))
			buy.setText("💎 " .. short(cost) .. "\n+" .. n)
			buy.setEnabled(State.data.glory >= cost)
		end
	end
	ctx.tick = function()
		for id, b in pairs(modes) do b.setColor(if id == amount then C.green else C.grey) end
		for _, fn in pairs(rows) do fn() end
	end
	State.on("upgrades", function() if ctx.visible() then ctx.tick() end end)
	ctx.onOpen = ctx.tick
end }
