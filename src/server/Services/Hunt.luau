--!nonstrict
-- THE HUNT. Sends gods through the Passage, judges every shot, rolls every reward. Nothing here trusts the client:
-- it only says "I fired at walker 123 from here, in this direction, at this moment".
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Walk = require(Shared.Walk)
local Odds = require(Shared.Odds)
local Registry = require(Shared.GodRegistry)
local Rarities = require(Shared.Config.Rarities)
local Snipers = require(Shared.Config.Snipers)
local Zones = require(Shared.Config.Zones)
local Balance = require(Shared.Config.Balance)
local Hunt = { walkers = {} :: { [number]: any } }
local S: any
local rng = Random.new()
local nextId = 0

function Hunt.now(): number return workspace:GetServerTimeNow() end

local function wire(w) return { id = w.id, god = w.god, zone = w.zone, z = w.z, t = w.t, v = w.v } end
-- Lets one god out of its portal.
function Hunt.send(zone: string, god: string?): any
	local info = Zones.Info[zone]
	local id = god or Registry.pick(zone, rng:NextNumber())
	local rarity = Rarities.Info[Registry.Info[id].rarity]
	nextId += 1
	local w = { id = nextId, god = id, zone = zone, z = -info.distance + rng:NextNumber(-Zones.Lanes, Zones.Lanes), t = Hunt.now(), v = info.speed * rarity.walk * rng:NextNumber(0.9, 1.12), taken = {} }
	Hunt.walkers[w.id] = w
	Net.Event:FireAllClients("walk", wire(w))
	if rarity.tier >= 7 then Net.Event:FireAllClients("omen", { god = id, zone = zone }) end
	return w
end
-- Everything a player who just joined needs to see. (Gods they already caught stay hidden.)
function Hunt.list(p)
	local out = {}
	for _, w in pairs(Hunt.walkers) do if not w.taken[p.userId] then table.insert(out, wire(w)) end end
	return out
end

-- THE REWARD ---------------------------------------------------------------------------------------
function Hunt.reward(p, god: string, head: boolean, distance: number, walker: number?)
	local data = p.data
	local luck = S.Data.luck(p) * (if head then Balance.HeadLuck else 1)
	local thread, size, variant = Odds.roll(luck, rng:NextNumber(), rng:NextNumber(), rng:NextNumber())
	local odds = 1 / Odds.of(god, size, variant, luck)
	local entry = { g = god, s = size, v = variant, o = odds, t = os.time() }

	local seen = data.index[god]
	local first = seen == nil
	seen = seen or { n = 0, best = 0, s = 1, v = 1 }
	seen.n += 1
	seen.best, seen.s, seen.v = math.max(seen.best, odds), math.max(seen.s, size), math.max(seen.v, variant)
	data.index[god] = seen
	data.stat.catches += 1
	if head then data.stat.heads += 1 end
	data.stat.farthest = math.max(data.stat.farthest, math.floor(distance))
	local record = odds > data.stat.best
	if record then data.stat.best, data.stat.bestName = odds, Odds.name(entry) end

	-- players can let ordinary finds turn into Glory straight away
	local tier = Rarities.Info[Registry.Info[god].rarity].tier
	local sold = if not first and size == 1 and variant == 1 and tier < data.settings.keep then Odds.price(entry) else nil
	local uid
	if sold then S.Data.addGlory(p, sold) else uid = S.Data.addGod(p, entry) end
	S.Data.touch(p, "index", "stat")
	if data.tut == 0 then
		data.tut = 1
		S.Data.touch(p, "tut")
	end
	Net.Event:FireClient(p.player, "reveal", { uid = uid, god = god, size = size, variant = variant, thread = thread, odds = odds, luck = luck, head = head, first = first, record = record, sold = sold, distance = math.floor(distance), walker = walker })
	if record then S.Temple.sign(p) end
	if odds >= Balance.FeatOdds then S.Fame.feat(p, entry) end
	return entry
end

-- A SHOT --------------------------------------------------------------------------------------------
local function finite(v) return typeof(v) == "Vector3" and v.X == v.X and v.Y == v.Y and v.Z == v.Z and v.Magnitude < 1e5 end
function Hunt.shoot(player: Player, id: any, origin: any, dir: any, when: any): string
	local p = S.Data.get(player)
	if not p or not p.ready then return "loading" end
	if type(id) ~= "number" or not finite(origin) or not finite(dir) or type(when) ~= "number" or when ~= when then return "bad" end
	if math.abs(dir.Magnitude - 1) > 0.01 then return "bad" end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root or (root.Position - origin).Magnitude > 14 then return "origin" end
	local sniper = Snipers.Info[p.data.sniper]
	local clock = os.clock()
	if clock < (p.reload or 0) then return "reload" end
	p.reload = clock + sniper.delay * 0.85
	Net.Fx:FireAllClients(player, origin, dir * 60, p.data.sniper)

	local w = Hunt.walkers[id]
	if not w or w.taken[p.userId] then return "gone" end
	if clock < (p.nextCatch or 0) then return "busy" end
	if not p.data.zones[w.zone] then return "locked" end
	local now = Hunt.now()
	local t = math.clamp(when, now - Balance.LagAllowance, now)
	local at = Walk.position(w, t)
	if math.abs(at.X) > Walk.Edge + 2 then return "gone" end
	local distance = (at - root.Position).Magnitude
	if distance > sniper.range + 6 then return "range" end
	local hit, head = Walk.aim(w, t, origin, dir, Balance.AimTolerance, Balance.AimTolerance * 0.4)
	if not hit then return "miss" end
	local count = S.Data.godCount(p)
	if count >= Balance.Inventory then
		S.Data.notify(p, "Your collection is full. Sell a few gods first!", "bad")
		return "full"
	end
	w.taken[p.userId] = true
	p.nextCatch = clock + Balance.RevealSeconds
	Hunt.reward(p, w.god, head, distance, w.id)
	return "hit"
end

function Hunt.onLeave(p)
	for _, w in pairs(Hunt.walkers) do w.taken[p.userId] = nil end
end
function Hunt.init(services) S = services end
function Hunt.start()
	Net.Shot.OnServerEvent:Connect(function(player, ...)
		local result = Hunt.shoot(player, ...)
		if result ~= "hit" and result ~= "loading" then Net.Event:FireClient(player, "shot", result) end
	end)
	local function walking(zone: string?): (number, number)
		local here, all, now = 0, 0, Hunt.now()
		for _, w in pairs(Hunt.walkers) do
			if now <= w.t + Walk.seconds(w) then
				all += 1
				if w.zone == zone then here += 1 end
			end
		end
		return here, all
	end
	for i, id in ipairs(Zones.Order) do
		task.spawn(function()
			task.wait(i * 0.23)
			while true do
				local here, all = walking(id)
				if here < Balance.ZoneWalkers and all < Balance.MaxWalkers then Hunt.send(id) end
				task.wait(Zones.Info[id].every * rng:NextNumber(0.75, 1.25))
			end
		end)
	end
	-- gods that reached the right-hand portal are forgotten
	task.spawn(function()
		while true do
			task.wait(1)
			local now = Hunt.now()
			for id, w in pairs(Hunt.walkers) do if now > w.t + Walk.seconds(w) + 1 then Hunt.walkers[id] = nil end end
		end
	end)
end
return Hunt
