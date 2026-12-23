--!nonstrict
local P = require(script.Parent.Common)
local Kit, C, make, label, State, short = P.Kit, P.C, P.make, P.label, P.State, P.short
local LOOK = {}
for _, g in ipairs({ P.Quests.Daily, P.Quests.Weekly, P.Quests.Season }) do for _, q in ipairs(g) do LOOK[q.id] = q end end
local function rewardText(r)
	local out = {}
	if r.minutes then table.insert(out, "💎 " .. r.minutes .. " min of Glory") end
	if r.stars then table.insert(out, "⭐ " .. r.stars) end
	if r.luckPotions then table.insert(out, "🍀 " .. r.luckPotions) end
	if r.gloryPotions then table.insert(out, "🧪 " .. r.gloryPotions) end
	if r.tokens then table.insert(out, "🎟️ " .. r.tokens) end
	return table.concat(out, "  ")
end
return { title = "📜 Quests", color = C.orange, w = 820, h = 560, build = function(body, ctx)
	local tab = "daily"
	local clock = label({ TextSize = 16, TextColor3 = C.soft, Size = UDim2.new(1, -10, 0, 22), Position = UDim2.fromOffset(6, 44), Parent = body })
	local area = Kit.scroller({ parent = body, size = UDim2.new(1, 0, 1, -70), pos = UDim2.fromOffset(0, 68) })
	local function row(order, icon, title, sub, value, goal, done, onClaim)
		local ready = value >= goal and not done
		local f = Kit.card({ parent = area, size = UDim2.new(1, -8, 0, 92), order = order + (if done then 100 else 0), line = if ready then C.green else nil, thick = if ready then 4 else nil, color = if done then P.hex("EAF7EE") else nil })
		label({ Text = icon, TextSize = 44, Size = UDim2.fromOffset(84, 92), TextXAlignment = P.Center, Parent = f })
		label({ Text = title, TextSize = 20, Size = UDim2.new(1, -250, 0, 24), Position = UDim2.fromOffset(86, 8), Parent = f, TextTruncate = Enum.TextTruncate.AtEnd })
		label({ Text = sub, TextSize = 15, TextColor3 = Kit.dark(C.orange, 0.3), Size = UDim2.new(1, -250, 0, 18), Position = UDim2.fromOffset(86, 33), Parent = f })
		Kit.bar({ parent = f, size = UDim2.new(1, -262, 0, 20), pos = UDim2.fromOffset(86, 58), color = C.orange, textSize = 14 })(value / goal, short(math.min(value, goal)) .. " / " .. short(goal))
		Kit.button({ parent = f, text = if done then "✔ Done" elseif ready then "Claim!" else "Not yet", size = UDim2.fromOffset(138, 54), pos = UDim2.new(1, -152, 0, 18), color = if ready then C.green else C.grey, onClick = function() if ready then onClaim() end end })
	end
	local function draw()
		area:ClearAllChildren()
		Kit.pad(area, 6)
		Kit.list(area, 10)
		local d = State.data
		if tab == "ach" then
			clock.Text = "Each one has several tiers. Stars buy permanent perks!"
			local stats = { indexCount = State.count(d.index), totalGlory = d.totalGlory, rebirths = d.rebirths, relicCount = State.count(d.relics) }
			for i, a in ipairs(P.Quests.Achievements) do
				local tier = (d.ach[a.id] or 0) + 1
				local goal = a.tiers[tier]
				local value = stats[a.stat] or d.stat[a.stat] or 0
				if goal then
					row(i, a.icon, a.name .. "  " .. tier .. "/" .. #a.tiers, string.format(a.text, short(goal)) .. "   ⭐ " .. a.stars[tier], value, goal, false, function() P.claim("🏆 " .. a.name, "claimAch", a.id) end)
				else
					row(i, a.icon, a.name, "All tiers complete!", 1, 1, true)
				end
			end
			return
		end
		local list = if tab == "daily" then d.quests.daily elseif tab == "weekly" then d.quests.weekly else d.quests.seasonal
		if #list == 0 then P.empty(area, "🍃", "No event is running right now. Check back soon!") return end
		for i, q in ipairs(list) do
			local def = LOOK[q.id]
			if def then row(i, def.icon, string.format(def.text, def.goal), rewardText(def.reward), q.n, def.goal, q.done, function() P.claim("📜 Quest complete!", "claimQuest", q.id) end) end
		end
	end
	ctx.slow = function()
		local t = os.time()
		if tab == "daily" then clock.Text = "New quests in " .. P.N.time(86400 - t % 86400) elseif tab == "weekly" then clock.Text = "New quests in " .. P.N.time(604800 - (t + 3 * 86400) % 604800) elseif tab == "event" then clock.Text = "Event quests refresh every week" end
	end
	local pick = Kit.tabs(body, { { "daily", "Daily" }, { "weekly", "Weekly" }, { "event", "🎉 Event" }, { "ach", "🏆 Achievements", 190 } }, 130, C.orange, function(id) tab = id draw() ctx.slow() end)
	State.on({ "quests", "ach", "stat", "index", "rebirths" }, function() if ctx.visible() then draw() end end)
	ctx.onOpen = function(arg) pick(arg or tab) end
end }
