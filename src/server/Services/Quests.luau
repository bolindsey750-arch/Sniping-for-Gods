--!nonstrict
-- Daily, weekly and seasonal quests plus achievements.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Cfg = require(Shared.Config.Quests)
local Quests = {}
local S: any

local function day() return os.time() // 86400 end
local function week() return (os.time() // 86400 + 3) // 7 end -- weeks start on Monday (UTC)

local function pick(pool, count, seed)
	local rng, list, out = Random.new(seed), table.clone(pool), {}
	for _ = 1, math.min(count, #list) do
		local q = table.remove(list, rng:NextInteger(1, #list))
		table.insert(out, { id = q.id, n = 0, done = false })
	end
	return out
end
local LOOKUP = {}
for _, group in ipairs({ Cfg.Daily, Cfg.Weekly, Cfg.Season }) do
	for _, q in ipairs(group) do LOOKUP[q.id] = q end
end

function Quests.refresh(p)
	local q = p.data.quests
	local changed = false
	if q.day ~= day() then
		q.day, q.daily = day(), pick(Cfg.Daily, Cfg.DailyCount, p.userId % 100000 + day() * 31)
		changed = true
	end
	if q.week ~= week() then
		q.week, q.weekly = week(), pick(Cfg.Weekly, Cfg.WeeklyCount, p.userId % 100000 + week() * 97)
		changed = true
	end
	local season = S.Season.mainId() or ""
	local stamp = if season == "" then "" else season .. week()
	if q.season ~= stamp then
		q.season = stamp
		q.seasonal = if season == "" then {} else pick(Cfg.Season, #Cfg.Season, 1)
		changed = true
	end
	if changed then S.Data.touch(p, "quests") end
end

function Quests.report(p, event: string, amount: number)
	local q = p.data.quests
	local changed = false
	for _, list in ipairs({ q.daily, q.weekly, q.seasonal }) do
		for _, item in ipairs(list) do
			local def = LOOKUP[item.id]
			if def and def.event == event and item.n < def.goal then
				item.n = math.min(def.goal, item.n + amount)
				changed = true
				if item.n >= def.goal then
					S.Data.notify(p, "📜 Quest done: " .. string.format(def.text, def.goal), "good")
				end
			end
		end
	end
	if changed then S.Data.touch(p, "quests") end
end

function Quests.statValue(p, stat: string): number
	local d = p.data
	if stat == "indexCount" then return S.Progress.indexCount(d) end
	if stat == "totalGlory" or stat == "rebirths" then return d[stat] end
	if stat == "relicCount" then
		local n = 0
		for _ in pairs(d.relics) do n += 1 end
		return n
	end
	return d.stat[stat] or 0
end

function Quests.onJoin(p) Quests.refresh(p) end
function Quests.init(services) S = services end
function Quests.start()
	task.spawn(function()
		while true do
			task.wait(20)
			for _, p in pairs(S.Data.all()) do if p.ready then Quests.refresh(p) end end
		end
	end)
	S.Actions.on("claimQuest", { "id" }, function(p, id)
		for name, list in pairs({ daily = p.data.quests.daily, weekly = p.data.quests.weekly, seasonal = p.data.quests.seasonal }) do
			for _, item in ipairs(list) do
				if item.id == id then
					local def = LOOKUP[id]
					if item.done then return false, "Already claimed" end
					if item.n < def.goal then return false, "Not finished yet" end
					item.done = true
					S.Data.touch(p, "quests")
					local got = S.Data.reward(p, def.reward)
					if name == "daily" then Quests.report(p, "dailyDone", 1) end
					return true, got
				end
			end
		end
		return false, "Quest not found"
	end)
	S.Actions.on("claimAch", { "id" }, function(p, id)
		for _, a in ipairs(Cfg.Achievements) do
			if a.id == id then
				local tier = (p.data.ach[id] or 0) + 1
				local goal = a.tiers[tier]
				if not goal then return false, "All tiers complete!" end
				if Quests.statValue(p, a.stat) < goal then return false, "Not finished yet" end
				p.data.ach[id] = tier
				S.Data.touch(p, "ach")
				return true, S.Data.reward(p, { stars = a.stars[tier] })
			end
		end
		return false, "Unknown achievement"
	end)
end
return Quests
