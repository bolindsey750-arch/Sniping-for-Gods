--!nonstrict
-- The two-sided trade itself. Opened and closed by the server.
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
return { title = "🤝 Trade", color = C.pink, w = 980, h = 600, build = function(body, ctx)
	local info
	local page, warned = 1, false
	local sides = {}
	for i, side in ipairs({ "mine", "theirs" }) do
		local x = if i == 1 then 0 else 482
		local card = Kit.card({ parent = body, size = UDim2.fromOffset(468, 260), pos = UDim2.fromOffset(x, 0), line = if i == 1 then C.blue else C.pink, thick = 3 })
		local name = label({ TextSize = 20, Size = UDim2.fromOffset(280, 28), Position = UDim2.fromOffset(12, 4), Parent = card, TextTruncate = Enum.TextTruncate.AtEnd })
		local value = label({ TextSize = 17, TextColor3 = Kit.dark(C.teal, 0.35), Size = UDim2.fromOffset(170, 28), Position = UDim2.new(1, -182, 0, 4), TextXAlignment = P.Right, Parent = card })
		local grid = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -16, 0, 214), Position = UDim2.fromOffset(9, 36), Parent = card })
		Kit.grid(grid, 106, 102, 8)
		local tag = make("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = C.green, BackgroundTransparency = 0.82, Visible = false, Parent = card, ZIndex = 5 })
		Kit.corner(tag, 14)
		label({ Text = "✔ READY", TextSize = 34, TextColor3 = C.white, Size = UDim2.new(1, 0, 0, 40), Position = UDim2.new(0, 0, 1, -44), TextXAlignment = P.Center, Parent = tag, ZIndex = 6, stroke = 3 })
		sides[side] = { card = card, name = name, value = value, grid = grid, tag = tag }
	end
	local status = label({ TextSize = 20, Size = UDim2.new(1, -370, 0, 44), Position = UDim2.fromOffset(6, 266), Parent = body, TextWrapped = true })
	local ready = Kit.button({ parent = body, text = "Ready", size = UDim2.fromOffset(190, 46), pos = UDim2.new(1, -350, 0, 266), color = C.green, onClick = function()
		if not info then return end
		-- extra warning before giving away much more than you get
		if not info.myReady and info.myValue > info.theirValue * 3 and info.myValue > 0 and not warned then
			warned = true
			State.toast("Careful! You're giving a lot more than you get. Tap Ready again if you're sure.", "rare")
			return
		end
		State.act("tradeReady", not info.myReady)
	end })
	Kit.button({ parent = body, text = "Cancel", size = UDim2.fromOffset(140, 46), pos = UDim2.new(1, -146, 0, 266), color = C.red, onClick = function() State.act("tradeCancel") end })
	local bag = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 200), Position = UDim2.fromOffset(0, 318), Parent = body })
	local function drawBag()
		Kit.clear(bag)
		if not info then return end
		local offered = {}
		for _, x in ipairs(info.mine) do offered[x.uid] = true end
		local list = P.stacks(function(uid, e) return not e.k and not offered[uid] end)
		local per = 14
		local pages = math.max(1, math.ceil(#list / per))
		page = math.clamp(page, 1, pages)
		local grid = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -60, 1, 0), Parent = bag })
		Kit.grid(grid, 118, 94, 8)
		for i = (page - 1) * per + 1, math.min(#list, page * per) do
			local s = list[i]
			P.godCard(grid, s, { h = 94, w = 118, count = #s.uids, order = i, text = P.Gods.Info[s.id].short, line2 = "💰 " .. short(s.value), onClick = function() State.act("tradeOffer", s.uids[1], true) end })
		end
		if #list == 0 then P.empty(grid, "🔒", "No gods to offer. Locked gods stay hidden here so you can't lose them.") end
		Kit.button({ parent = bag, text = "▲", size = UDim2.fromOffset(48, 60), pos = UDim2.new(1, -52, 0, 10), color = C.purple, onClick = function() page -= 1 drawBag() end })
		Kit.button({ parent = bag, text = "▼", size = UDim2.fromOffset(48, 60), pos = UDim2.new(1, -52, 0, 110), color = C.purple, onClick = function() page += 1 drawBag() end })
	end
	local lastMine = ""
	local function draw()
		sides.mine.name.Text, sides.theirs.name.Text = "You give", info.with .. " gives"
		sides.mine.value.Text, sides.theirs.value.Text = "💰 " .. short(info.myValue), "💰 " .. short(info.theirValue)
		sides.mine.tag.Visible, sides.theirs.tag.Visible = info.myReady, info.theirReady
		for side, list in pairs({ mine = info.mine, theirs = info.theirs }) do
			Kit.clear(sides[side].grid)
			for i, x in ipairs(list) do
				P.godCard(sides[side].grid, x, { w = 106, h = 102, order = i, text = P.godName(x), line2 = P.Gods.Info[x.id].rarity, onClick = function()
					if side == "mine" then State.act("tradeOffer", x.uid, false) else State.toast(P.godName(x) .. ": earns 💎 " .. short(P.F.godIncome(x)) .. "/s, worth 💰 " .. short(P.F.sellValue(x)), "info") end
				end })
			end
		end
		ready.setText(if info.myReady then "Not ready" else "Ready")
		ready.setColor(if info.myReady then C.orange else C.green)
		local key = ""
		for _, x in ipairs(info.mine) do key ..= x.uid end
		if key ~= lastMine then lastMine = key warned = false drawBag() end
	end
	ctx.slow = function()
		if not info then return end
		local now = State.now()
		if info.committing then
			status.Text = "Finishing the trade safely..."
		elseif info.ends then
			status.Text = "⏳ Trading in " .. math.max(0, math.ceil(info.ends - now)) .. "... Changing anything cancels it."
		elseif info.lockedUntil > now then
			status.Text = "The offer changed. Take a good look!"
		else
			status.Text = "Tap your gods below to add them. Both players must be ready."
		end
	end
	ctx.update = function(data)
		info = data
		draw()
		ctx.slow()
	end
	ctx.onOpen = function() lastMine = "?" if info then draw() end end
	ctx.onClose = function() State.act("tradeCancel") end
	State.on("gods", function() if ctx.visible() then drawBag() end end)
end }
