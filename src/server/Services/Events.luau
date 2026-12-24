--!nonstrict
-- Server-wide events: automatic ones, weekend luck, and everything admins can trigger.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Cfg = require(Shared.Config.Events)
local Store = require(Shared.Config.Store)
local Gods = require(Shared.Config.Gods)
local Zones = require(Shared.Config.Zones)
local Heightmap = require(Shared.Heightmap)
local Events = {}
local S: any
local running = {} -- id -> end time (server time)
local meteors, meteorId = {}, 0
local rng = Random.new()
local nextAuto = 0
local lastGiant: string?

local function now() return workspace:GetServerTimeNow() end
local function weekend(): boolean
	local d = os.date("!*t", os.time())
	return d.wday == 1 or d.wday == 7
end

function Events.has(id: string): boolean return running[id] ~= nil and running[id] > now() end
function Events.multipliers()
	local m = { luck = 1, glory = 1, sightings = 1 }
	if weekend() then m.luck *= Cfg.Weekend.luck end
	if game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0 then m.glory *= Store.PrivateServerGlory end
	for id, ends in pairs(running) do
		if ends > now() then
			local e = Cfg.Info[id]
			m.luck *= e.luck or 1
			m.glory *= e.glory or 1
			m.sightings *= e.sightings or 1
		end
	end
	return m
end
function Events.snapshot()
	local list = {}
	for id, ends in pairs(running) do table.insert(list, { id = id, ends = ends }) end
	local m = Events.multipliers()
	return { list = list, luck = m.luck, glory = m.glory, weekend = weekend(), nextAuto = nextAuto }
end
local function broadcast() Net.Event:FireAllClients("events", Events.snapshot()) end

local function readyPlayers()
	local out = {}
	for _, p in pairs(S.Data.all()) do if p.ready then table.insert(out, p) end end
	return out
end
-- a point in the air near the middle of where people are
local function crowdPoint(height: number): (Vector3, string)
	local list = readyPlayers()
	for _ = 1, #list do
		local p = list[rng:NextInteger(1, #list)]
		local root = p.player.Character and p.player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			local a = rng:NextNumber(0, 6.28)
			local x, z = root.Position.X + math.sin(a) * 95, root.Position.Z + math.cos(a) * 95
			local zone = S.Sightings.zoneAt(p, root.Position) or "beach"
			local base = if Zones.Info[zone].sky then 330 else math.max(Heightmap.height(x, z), root.Position.Y - 10)
			return Vector3.new(x, base + height, z), zone
		end
	end
	return Vector3.new(0, 20 + height, 640), "beach"
end

local function runInvasion(ends)
	while now() < ends do
		local secrets = {}
		for _, id in ipairs(Zones.Order) do table.insert(secrets, Zones.Info[id].secret) end
		local anchor, zone = crowdPoint(34)
		local count = #readyPlayers()
		local hits = Cfg.InvasionHits + 8 * math.max(0, count - 1)
		S.Sightings.spawnShared(secrets[rng:NextInteger(1, #secrets)], zone, anchor, { normalized = true, hits = true, max = hits, left = hits, bind = Cfg.InvasionBind, ends = now() + 40, owner = 0, announce = true })
		task.wait(18)
	end
end

local function runBoss(ends)
	local anchor, zone = crowdPoint(60)
	local hits = Cfg.BossHitsPerPlayer * math.max(1, #readyPlayers())
	-- a different giant every time: any Legendary or better god of the zone except the last one
	local choices = {}
	for _, rarity in ipairs({ "Legendary", "Mythical", "Divine", "Celestial", "SECRET" }) do
		for _, id in ipairs(Gods.ByZone[zone][rarity] or {}) do if id ~= lastGiant then table.insert(choices, id) end end
	end
	lastGiant = choices[rng:NextInteger(1, #choices)]
	local boss
	boss = S.Sightings.spawnShared(lastGiant, zone, anchor, {
		normalized = true, hits = true, boss = true, style = "boss", scale = 4.5, max = hits, left = hits, ends = ends, owner = 0,
		onEnd = function(won)
			running.boss = nil
			broadcast()
			if not won then
				Net.Event:FireAllClients("announce", { kind = "text", text = "The boss escaped! Try again next time." })
				return
			end
			for _, p in ipairs(readyPlayers()) do
				if boss.damage[p.userId] then
					local got = S.Data.reward(p, Cfg.BossReward)
					Net.Event:FireClient(p.player, "reward", "👹 Boss defeated!", got)
				end
			end
			Net.Event:FireAllClients("announce", { kind = "text", text = "👹 BOSS DEFEATED! Everyone who helped got a reward." })
		end,
	})
end

local function runMeteors(ends)
	while now() < ends do
		for _, p in ipairs(readyPlayers()) do
			local root = p.player.Character and p.player.Character:FindFirstChild("HumanoidRootPart")
			if root then
				local a, d = rng:NextNumber(0, 6.28), rng:NextNumber(18, 60)
				local x, z = root.Position.X + math.sin(a) * d, root.Position.Z + math.cos(a) * d
				local y = if root.Position.Y > 250 and Zones.Info.celestial.center then root.Position.Y - 3 else math.max(Heightmap.height(x, z), 1)
				meteorId += 1
				local m = { id = meteorId, pos = Vector3.new(x, y + 2, z), lands = now() + 2.2, ends = now() + 30, taken = {} }
				meteors[m.id] = m
				Net.Event:FireAllClients("meteor", { id = m.id, pos = m.pos, lands = m.lands, ends = m.ends })
			end
		end
		task.wait(4)
		for id, m in pairs(meteors) do if now() > m.ends then meteors[id] = nil end end
	end
end

function Events.run(id: string, seconds: number?, by: string?): boolean
	local e = Cfg.Info[id]
	if not e then return false end
	if e.boss and Events.has("boss") then return false end
	local ends = math.max(running[id] or 0, now()) + (seconds or e.seconds)
	local fresh = not Events.has(id)
	running[id] = ends
	Net.Event:FireAllClients("announce", { kind = "event", id = id, by = by })
	broadcast()
	if fresh then
		if e.invasion then task.spawn(runInvasion, ends) end
		if e.boss then task.spawn(runBoss, ends) end
		if e.meteors then task.spawn(runMeteors, ends) end
	end
	return true
end
function Events.stopAll()
	running = {}
	for _, s in pairs(S.Sightings.shared()) do
		if s.normalized and not s.lair then S.Sightings.remove(s, "fled") end
	end
	broadcast()
end

function Events.init(services) S = services end
function Events.start()
	nextAuto = now() + Cfg.AutoEvery
	local auto = {}
	for _, id in ipairs(Cfg.Order) do if Cfg.Info[id].auto then table.insert(auto, id) end end
	task.spawn(function()
		local wasWeekend = weekend()
		while true do
			task.wait(1)
			local changed = false
			for id, ends in pairs(running) do
				if ends <= now() then
					running[id] = nil
					changed = true
				end
			end
			if now() >= nextAuto then
				nextAuto = now() + Cfg.AutoEvery
				Events.run(auto[rng:NextInteger(1, #auto)])
				changed = false
			end
			if weekend() ~= wasWeekend then wasWeekend = weekend() changed = true end
			if changed then broadcast() end
		end
	end)
	S.Actions.on("meteor", { "int" }, function(p, id)
		local m = meteors[id]
		local root = p.player.Character and p.player.Character:FindFirstChild("HumanoidRootPart")
		if not m or not root or m.taken[p.userId] or now() < m.lands or now() > m.ends then return false end
		if (root.Position - m.pos).Magnitude > 18 then return false end
		m.taken[p.userId] = true
		return true, S.Data.reward(p, Cfg.MeteorReward)
	end, 0.1)
end
return Events
