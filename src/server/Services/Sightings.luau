--!nonstrict
-- Decides which gods appear, where, and for whom.
-- Each player gets personal sightings rolled with THEIR luck. If a roll comes up Divine or better,
-- the god is revealed to the whole server and everybody can try to capture it.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Formulas = require(Shared.Formulas)
local GodPath = require(Shared.GodPath)
local Heightmap = require(Shared.Heightmap)
local Gods = require(Shared.Config.Gods)
local Zones = require(Shared.Config.Zones)
local Rarities = require(Shared.Config.Rarities)
local Economy = require(Shared.Config.Economy)
local Seasons = require(Shared.Config.Seasons)

local Sightings = {}
local S: any
local rng = Random.new()
local shared = {} -- id -> sighting everyone can see
local nextId = 0
-- A new player's first gods are fixed so the first minute always goes well (the odds screen says so).
local FIRST = { "pan", "flora", "ebisu", "triton", "aphrodite" }

function Sightings.now(): number return workspace:GetServerTimeNow() end

function Sightings.zoneAt(p, pos: Vector3): (string?, string?)
	for _, id in ipairs(Zones.Order) do
		local z = Zones.Info[id]
		local flat = Vector3.new(pos.X - z.center.X, 0, pos.Z - z.center.Z).Magnitude
		local heightOk = if z.sky then pos.Y > 230 else pos.Y < 300 or id == "olympus"
		if flat < z.radius + 60 and heightOk then
			if p.data.zones[id] then return id, nil end
			return nil, id
		end
	end
	return "beach", nil
end

local function groundAt(zoneId, x, z)
	if Zones.Info[zoneId] and Zones.Info[zoneId].sky then return 330 end
	return math.max(Heightmap.height(x, z), 0)
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
function Sightings.blocked(from: Vector3, to: Vector3, slack: number): boolean
	local list = {}
	for _, p in pairs(S.Data.all()) do
		if p.player.Character then table.insert(list, p.player.Character) end
	end
	rayParams.FilterDescendantsInstances = list
	local delta = to - from
	local hit = workspace:Raycast(from, delta, rayParams)
	return hit ~= nil and (hit.Position - from).Magnitude < delta.Magnitude - slack
end

local function pickAnchor(p, zoneId, near: boolean?): Vector3?
	local char = p.player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local origin = root.Position + Vector3.new(0, 2, 0)
	local range = S.Data.stats(p).range
	local look = root.CFrame.LookVector
	local facing = math.atan2(look.X, look.Z)
	local z = Zones.Info[zoneId]
	local best
	-- under a roof, gods appear inside the building with you instead of behind its walls
	local indoors = Sightings.blocked(origin, origin + Vector3.new(0, 60, 0), 2)
	for attempt = 1, 12 do
		if indoors and attempt <= 9 then
			local a = facing + rng:NextNumber(-1.6, 1.6)
			local d = rng:NextNumber(20, 52 - attempt * 3)
			local pos = origin + Vector3.new(math.sin(a) * d, rng:NextNumber(4, 13), math.cos(a) * d)
			-- check a little further than the god itself, so it isn't stuck in a wall
			if not Sightings.blocked(origin, pos + (pos - origin).Unit * 5, 0) then return pos end
			continue
		end
		local spread = if near then 0.5 elseif rng:NextNumber() < 0.65 then 1.1 else math.pi
		local a = facing + rng:NextNumber(-spread, spread)
		local d = if near then rng:NextNumber(48, 75) else rng:NextNumber(65, math.min(range * 0.82, 330))
		local x, zz = origin.X + math.sin(a) * d, origin.Z + math.cos(a) * d
		local y = math.max(groundAt(zoneId, x, zz), origin.Y - 40) + rng:NextNumber(z.floatMin, if near then z.floatMin + 6 else z.floatMax)
		local pos = Vector3.new(x, y, zz)
		best = best or pos
		if not Sightings.blocked(origin, pos, 4) then return pos end
		if attempt == 12 then return best + Vector3.new(0, 35, 0) end
	end
	return best
end

local function payload(s, p)
	return {
		id = s.id, god = s.god, kind = s.kind, zone = s.zone, anchor = s.anchor, seed = s.seed, speed = s.speed, t0 = s.t0, style = s.style,
		scale = s.scale, max = s.max, left = if s.shared then math.max(0, s.left) else s.left, ends = s.ends, shared = s.shared, by = s.by, odds = s.odds, chance = if p and s.god then Sightings.bindChance(p, s) else nil, boss = s.boss, lair = s.lair, roam = s.roam, hits = s.hits,
	}
end

function Sightings.bindChance(p, s): number
	if s.bind then return s.bind end
	local base = Formulas.bindChance(s.god, S.Data.stats(p).bind, (s.fails and s.fails[p.userId]) or 0)
	if s.shared and s.owner ~= p.userId then
		-- helpers get a fair share: your part of the work, compared with an equal split
		local count = 0
		for _ in pairs(s.damage) do count += 1 end
		local mine = (s.damage[p.userId] or 0) / s.max
		base *= math.clamp(mine * math.max(count, 1), 0.1, 1)
	end
	return base
end

local function make(godId, zoneId, anchor, extra)
	nextId += 1
	local info = Rarities.Info[Gods.Info[godId].rarity]
	local seed = rng:NextInteger(1, 99999)
	local shield = Formulas.shield(godId, zoneId)
	local s = {
		id = nextId, god = godId, kind = "god", zone = zoneId, anchor = anchor, seed = seed, speed = info.speed, t0 = Sightings.now(),
		style = GodPath.styleFor(info.tier, seed), scale = (Gods.Info[godId].recipe.scale or 1), max = shield, left = shield,
		ends = Sightings.now() + info.flee, damage = {}, fails = {}, tier = info.tier,
	}
	for k, v in pairs(extra or {}) do s[k] = v end
	return s
end

function Sightings.addShared(s, announce: boolean?)
	s.shared = true
	shared[s.id] = s
	for _, p in pairs(S.Data.all()) do
		if p.ready then Net.Event:FireClient(p.player, "sight", payload(s, p)) end
	end
	if announce then
		local god = Gods.Info[s.god]
		Net.Event:FireAllClients("announce", { kind = "spawn", god = s.god, rarity = god.rarity, by = s.byName, zone = s.zone })
	end
end

function Sightings.remove(s, reason: string, p)
	if s.shared then
		shared[s.id] = nil
		Net.Event:FireAllClients("gone", s.id, reason)
	else
		p.sights[s.id] = nil
		Net.Event:FireClient(p.player, "gone", s.id, reason)
	end
end

function Sightings.find(p, id)
	return (p.sights and p.sights[id]) or shared[id]
end
function Sightings.shared() return shared end

function Sightings.radius(s): (number, number)
	return Economy.BodyRadius * s.scale, Economy.HaloRadius * math.sqrt(s.scale)
end
function Sightings.position(s, t: number): Vector3 return GodPath.position(s, t) end

-- gods this player can already see here
function Sightings.near(p, zoneId): { [string]: boolean }
	local near = {}
	for _, s in pairs(p.sights) do if s.god and s.zone == zoneId then near[s.god] = true end end
	for _, s in pairs(shared) do if s.god and s.zone == zoneId and not s.boss then near[s.god] = true end end
	return near
end

-- the first gods are scripted, but anyone who already bought some luck is past needing help
local function novice(p, captures: number): boolean
	return p.data.stat.captures < captures and p.data.rebirths == 0 and (p.data.upgrades.luck or 0) < Economy.NoviceLuckLevel
end

-- one new sighting for a player
function Sightings.spawnFor(p)
	local char = p.player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local zoneId = Sightings.zoneAt(p, root.Position)
	if not zoneId then return end
	local captures = p.data.stat.captures
	local seasons = S.Season.active()

	if captures >= #FIRST and #seasons > 0 and rng:NextNumber() < Seasons.TargetChance then
		local anchor = pickAnchor(p, zoneId)
		if not anchor then return end
		nextId += 1
		local s = { id = nextId, kind = "target", target = true, zone = zoneId, anchor = anchor, seed = rng:NextInteger(1, 99999), speed = 1.2, t0 = Sightings.now(), style = "orbit", scale = 0.9, max = 1, left = 1, ends = Sightings.now() + 22, damage = {}, fails = {}, tier = 0 }
		p.sights[s.id] = s
		Net.Event:FireClient(p.player, "sight", payload(s, p))
		return
	end

	local luck = S.Data.stats(p).luck
	local godId, odds
	local scripted = novice(p, #FIRST) and zoneId == "beach"
	if scripted then
		-- the next one on the list that isn't already here
		local near = Sightings.near(p, zoneId)
		for i = captures + 1, #FIRST do if not near[FIRST[i]] then godId = FIRST[i] break end end
		godId = godId or FIRST[captures + 1]
	else
		local near = Sightings.near(p, zoneId)
		-- Wait for a free spot when most rolls would repeat a god that is already here.
		-- This is decided before rolling, so it never changes the odds of a roll.
		local _, repeats = Formulas.sightingOdds(zoneId, luck, seasons, near)
		if repeats > Economy.MaxRepeatChance then return end
		if p.data.destiny >= Economy.DestinyEvery then
			luck *= Economy.DestinyLuck
			p.data.destiny = 0
			S.Data.touch(p, "destiny")
			S.Data.notify(p, "🌟 Destiny Meter full! This sighting has x10 luck.", "rare")
		end
		local list = Formulas.sightingOdds(zoneId, luck, seasons, near)
		local roll, acc = rng:NextNumber(), 0
		for _, entry in ipairs(list) do
			acc += entry.p
			godId, odds = entry.id, entry.p
			if roll < acc then break end
		end
	end
	local anchor = pickAnchor(p, zoneId, novice(p, 3))
	if not anchor then return end
	local s = make(godId, zoneId, anchor, { odds = odds })
	if scripted then
		s.style, s.speed = "drift", 0.4
		s.ends = Sightings.now() + 90
	elseif S.Events.has("raining") then
		s.style = "fall"
	end
	if Rarities.Info[Gods.Info[godId].rarity].shared then
		s.owner, s.by, s.byName = p.userId, p.userId, p.player.DisplayName
		s.ends = Sightings.now() + Economy.SharedLifetime
		Sightings.addShared(s, true)
	else
		p.sights[s.id] = s
		Net.Event:FireClient(p.player, "sight", payload(s, p))
	end
end

-- used by events and the admin panel
function Sightings.spawnShared(godId, zoneId, anchor, extra)
	local s = make(godId, zoneId, anchor, extra)
	Sightings.addShared(s, extra and extra.announce)
	return s
end

function Sightings.payload(s, p) return payload(s, p) end
function Sightings.onJoin(p) p.sights, p.nextSpawn, p.luckSeen = {}, 0, nil end
function Sightings.onLeave(p) p.sights = {} end
function Sightings.sendAll(p)
	for _, s in pairs(shared) do Net.Event:FireClient(p.player, "sight", payload(s, p)) end
	for _, s in pairs(p.sights) do Net.Event:FireClient(p.player, "sight", payload(s, p)) end
end

function Sightings.init(services) S = services end
function Sightings.start()
	task.spawn(function()
		while true do
			task.wait(0.25)
			local now, clock = Sightings.now(), os.clock()
			for id, s in pairs(shared) do
				if now > s.ends then
					Sightings.remove(s, "fled")
					if s.onEnd then task.spawn(s.onEnd, false) end
				end
			end
			for _, p in pairs(S.Data.all()) do
				if p.ready and p.clientReady and p.sights then
					local root = p.player.Character and p.player.Character:FindFirstChild("HumanoidRootPart")
					if root then
						local zoneId, lockedZone = Sightings.zoneAt(p, root.Position)
						if p.zoneNow ~= (zoneId or lockedZone) then
							p.zoneNow = zoneId or lockedZone
							-- gods from the last zone would only take up room here
							for _, s in pairs(p.sights) do
								if s.zone ~= p.zoneNow then Sightings.remove(s, "far", p) end
							end
							Net.Event:FireClient(p.player, "zone", p.zoneNow, lockedZone ~= nil)
						end
						local count = 0
						local reach = S.Data.stats(p).range * 1.35 + 40
						for _, s in pairs(p.sights) do
							if now > s.ends then
								Sightings.remove(s, "fled", p)
							elseif (s.anchor - root.Position).Magnitude > reach then
								Sightings.remove(s, "far", p)
							else
								count += 1
							end
						end
						local more = S.Events.multipliers().sightings
						local max = math.floor(Economy.MaxSightings * more)
						if novice(p, 3) then max = 2 end
						-- luck just jumped: let the gods nobody has touched be rolled again
						local luck = S.Data.stats(p).luck
						if p.luckSeen and luck >= p.luckSeen * Economy.LuckRefresh then
							for _, s in pairs(p.sights) do
								if s.kind == "god" and s.left >= s.max then
									Sightings.remove(s, "fled", p)
									count -= 1
								end
							end
						end
						p.luckSeen = luck
						if zoneId and count < max and clock >= p.nextSpawn and not S.Bosses.fighting(p) then
							p.nextSpawn = clock + Economy.SpawnInterval / more
							Sightings.spawnFor(p)
						end
					end
				end
			end
		end
	end)
end

return Sightings
