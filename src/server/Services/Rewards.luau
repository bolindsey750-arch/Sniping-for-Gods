--!nonstrict
-- Daily streak, playtime gifts, offline income and island treasures.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Cfg = require(Shared.Config.Quests)
local Upgrades = require(Shared.Config.Upgrades)
local Economy = require(Shared.Config.Economy)
local Heightmap = require(Shared.Heightmap)
local Places = require(Shared.Config.Places)
local Zones = require(Shared.Config.Zones)
local Rewards = {}
local S: any
local TREASURE_COOLDOWN = 240
local treasures = {}

local function day() return os.time() // 86400 end

function Rewards.onJoin(p)
	local d = p.data
	if d.play.day ~= day() then d.play = { day = day(), seconds = 0, claimed = {} } end
	p.taken = {}
	-- offline income: half rate, up to the player's Night Watch hours
	if d.last > 0 then
		local hours = Upgrades.Stars.starOffline.value(d.stars.starOffline or 0)
		local away = math.clamp(os.time() - d.last, 0, hours * 3600)
		local amount = S.Data.income(p) * away * Economy.OfflineRate
		if away > 120 and amount >= 1 then p.offline = { seconds = away, amount = amount } end
	end
end

-- Day the player can claim next (1..7), and whether it is ready.
function Rewards.dailyState(p): (number, boolean)
	local d = p.data.daily
	local gap = day() - d.last
	if gap <= 0 then return (d.streak - 1) % 7 + 1, false end
	local streak = d.streak
	if d.last > 0 and gap > 1 then streak = math.max(0, streak - 1) end -- a missed day costs one step, not the streak
	return streak % 7 + 1, true
end

function Rewards.treasureList()
	return treasures
end

function Rewards.init(services) S = services end
function Rewards.start()
	local rng = Random.new(77)
	local id = 0
	for _, zid in ipairs(Zones.Order) do
		local z = Zones.Info[zid]
		local placed = 0
		for _ = 1, 200 do
			if placed >= 9 then break end
			local x, y, zz
			if z.sky then
				local isl = Heightmap.SkyIslands[rng:NextInteger(1, #Heightmap.SkyIslands - 1)]
				local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(0.2, 0.85) * isl[4]
				x, y, zz = isl[1] + math.sin(a) * r, isl[2], isl[3] + math.cos(a) * r
			else
				local a, r = rng:NextNumber(0, 6.28), math.sqrt(rng:NextNumber(0.02, 0.8)) * z.radius
				x, zz = z.center.X + math.sin(a) * r, z.center.Z + math.cos(a) * r
				y = Heightmap.height(x, zz)
			end
			-- nothing underwater or up a cliff
			if y > 3 and (z.sky or y < 60) and not Places.near(x, zz) then
				id += 1
				placed += 1
				table.insert(treasures, { id = id, pos = Vector3.new(x, y + 1.6, zz), zone = zid })
			end
		end
	end

	-- and one inside every building, so exploring pays
	for _, pid in ipairs(Places.Order) do
		local at = Places.cframe(pid) * CFrame.new(Places.Info[pid].loot[1], Places.Info[pid].loot[2] + 1.6, Places.Info[pid].loot[3])
		id += 1
		table.insert(treasures, { id = id, pos = at.Position, zone = Places.Info[pid].zone })
	end

	task.spawn(function()
		while true do
			task.wait(10)
			for _, p in pairs(S.Data.all()) do
				if p.ready then
					local d = p.data
					if d.play.day ~= day() then d.play = { day = day(), seconds = 0, claimed = {} } end
					d.play.seconds += 10
					p.minuteTick = (p.minuteTick or 0) + 10
					if p.minuteTick >= 60 then
						p.minuteTick -= 60
						d.stat.minutes += 1
						S.Data.touch(p, "stat")
						S.Progress.checkUnlocks(p)
					end
					S.Data.touch(p, "play")
				end
			end
		end
	end)

	local A = S.Actions
	A.on("claimDaily", {}, function(p)
		local index, ready = Rewards.dailyState(p)
		if not ready then return false, "Come back tomorrow!" end
		local d = p.data.daily
		d.streak, d.last = (if d.last > 0 and day() - d.last > 1 then math.max(0, d.streak - 1) else d.streak) + 1, day()
		S.Data.touch(p, "daily")
		return true, S.Data.reward(p, Cfg.DailyRewards[index])
	end, 0.5)
	A.on("claimPlay", { "int" }, function(p, i)
		local gift = Cfg.Playtime[i]
		local play = p.data.play
		if not gift then return false, "Unknown gift" end
		if play.claimed["g" .. i] then return false, "Already claimed" end
		if play.seconds < gift.minutes * 60 then return false, "Keep playing to open this" end
		play.claimed["g" .. i] = true
		S.Data.touch(p, "play")
		return true, S.Data.reward(p, gift.reward)
	end)
	A.on("claimOffline", {}, function(p)
		if not p.offline then return false, "Nothing to collect" end
		local amount = p.offline.amount
		p.offline = nil
		S.Data.addGlory(p, amount)
		return true, { glory = amount }
	end)
	A.on("treasure", { "int" }, function(p, tid)
		local t = treasures[tid]
		local root = p.player.Character and p.player.Character:FindFirstChild("HumanoidRootPart")
		if not t or not root then return false end
		if (p.taken[tid] or 0) > os.clock() then return false end
		if (root.Position - t.pos).Magnitude > 16 then return false end
		p.taken[tid] = os.clock() + TREASURE_COOLDOWN
		S.Quests.report(p, "treasure", 1)
		S.Season.addTokens(p, 3)
		return true, S.Data.reward(p, { minutes = 0.4 })
	end, 0.1)
end
return Rewards
