--!nonstrict
-- Zone bosses. Each one sleeps in its lair and wakes when somebody steps into the arena.
-- The server decides everything: when it wakes, where strikes land, who is hit and who is rewarded.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Cfg = require(Shared.Config.Bosses)
local Places = require(Shared.Config.Places)
local Bosses = {}
local S: any
local rng = Random.new()
local lairs = {} -- boss id -> lair

local function now(): number return workspace:GetServerTimeNow() end
local function day(): number return os.time() // 86400 end
local function rootOf(p)
	local char = p.player.Character
	local root, hum = char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChildOfClass("Humanoid")
	if root and hum and hum.Health > 0 then return root, hum end
	return nil
end

for _, id in ipairs(Cfg.Order) do
	local info = Cfg.Info[id]
	local place = Places.Info[info.place]
	local a = place.arena
	local base = Places.cframe(info.place)
	lairs[id] = {
		id = id, info = info, state = "asleep", at = 0, wake = 0, seen = 0,
		center = (base * CFrame.new(a.x, a.y, a.z)).Position, radius = a.r,
		door = base * CFrame.new(place.door[1], place.door[2], place.door[3]) * CFrame.Angles(0, math.pi, 0),
	}
end
Bosses.lairs = lairs

-- WHO IS HERE ------------------------------------------------------------------------------------
-- "in the lair" includes the balconies above the arena; "on the floor" is what wakes the boss
local function inLair(lair, pos: Vector3): boolean
	local d = pos - lair.center
	return Vector3.new(d.X, 0, d.Z).Magnitude < lair.radius + 18 and d.Y > -6 and d.Y < 42
end
local function onFloor(lair, pos: Vector3): boolean
	local d = pos - lair.center
	return Vector3.new(d.X, 0, d.Z).Magnitude < lair.radius and d.Y > -4 and d.Y < 12
end
local function present(lair, test)
	local out = {}
	for _, p in pairs(S.Data.all()) do
		local root = p.ready and p.data.zones[lair.info.zone] and rootOf(p)
		if root and test(lair, root.Position) then table.insert(out, p) end
	end
	return out
end
-- used by the spawner: normal gods stay away while you fight
function Bosses.fighting(p): boolean
	local root = rootOf(p)
	if not root then return false end
	for _, lair in pairs(lairs) do
		if lair.state == "awake" and inLair(lair, root.Position) then return true end
	end
	return false
end

-- STATE ------------------------------------------------------------------------------------------
-- what every client may know: { zone = { state, at } }. `at` is when a resting boss returns.
function Bosses.snapshot()
	local out = {}
	for _, lair in pairs(lairs) do out[lair.info.zone] = { id = lair.id, state = lair.state, at = lair.at } end
	return out
end
local function setState(lair, state: string, at: number?)
	lair.state, lair.at = state, at or 0
	Net.Event:FireAllClients("bosses", Bosses.snapshot())
end
local function tell(lair, list, text)
	for _, p in ipairs(list) do Net.Event:FireClient(p.player, "announce", { kind = "text", text = lair.info.icon .. " " .. text }) end
end

local function reward(lair, boss)
	for _, p in pairs(S.Data.all()) do
		if p.ready and (boss.damage[p.userId] or 0) >= Cfg.MinHits then
			local d = p.data
			if d.bossDay.day ~= day() then d.bossDay = { day = day(), won = {} } end
			local first = not d.bossDay.won[lair.id]
			d.bossDay.won[lair.id] = true
			d.bosses[lair.id] = (d.bosses[lair.id] or 0) + 1
			d.stat.bosses += 1
			S.Data.touch(p, "bosses", "bossDay", "stat")
			local got = S.Data.reward(p, if first then Cfg.FirstReward else Cfg.Reward)
			S.Quests.report(p, "boss", 1)
			S.Progress.checkUnlocks(p)
			Net.Event:FireClient(p.player, "reward", lair.info.icon .. " " .. lair.info.short .. " defeated!", got)
		end
	end
end

function Bosses.wake(lair)
	if lair.state == "awake" then return end
	local info = lair.info
	local list = present(lair, inLair)
	local hits = Cfg.HitsBase + Cfg.HitsPerExtra * math.max(0, #list - 1)
	local joined = {}
	for _, p in ipairs(list) do
		joined[p.userId] = true
		-- ordinary gods get out of the way
		for _, s in pairs(p.sights) do S.Sightings.remove(s, "fled", p) end
	end
	local anchor = lair.center + Vector3.new(0, (info.feet or 3.15) * info.scale + 1, 0)
	lair.seen, lair.nextStrike = now(), now() + 4
	local boss
	boss = S.Sightings.spawnShared(lair.id, info.zone, anchor, {
		normalized = true, hits = true, boss = true, lair = lair.id, style = "lair", roam = info.roam, scale = info.scale,
		max = hits, left = hits, ends = now() + Cfg.Seconds, owner = 0,
		-- every new helper makes the boss a little tougher, so a crowd is still a fight
		onHit = function(p, s)
			if joined[p.userId] then return end
			joined[p.userId] = true
			s.max += Cfg.HitsPerExtra
			s.left += Cfg.HitsPerExtra
		end,
		onEnd = function(won)
			lair.boss = nil
			setState(lair, "resting", now() + if won then Cfg.RestAfterWin else Cfg.RestAfterLoss)
			if won then
				reward(lair, boss)
				Net.Event:FireAllClients("announce", { kind = "text", text = info.icon .. " " .. string.upper(info.short) .. " HAS BEEN DEFEATED!" })
			else
				tell(lair, present(lair, inLair), info.short .. " got away. Come back soon!")
			end
		end,
	})
	lair.boss = boss
	setState(lair, "awake", boss.ends)
	tell(lair, list, info.roar)
end

-- STRIKES ----------------------------------------------------------------------------------------
-- Shapes are plain numbers: circles { x, y, z, r } and strips { x, y, z, angle, width, length }.
local function plan(lair, kind)
	local c, r = lair.center, lair.radius
	local circles, strips, safe = {}, {}, {}
	local function spot(reach)
		local a, d = rng:NextNumber(0, 2 * math.pi), math.sqrt(rng:NextNumber()) * reach
		return c.X + math.sin(a) * d, c.Z + math.cos(a) * d
	end
	local at = S.Sightings.position(lair.boss, now() + 1)
	if kind.kind == "rain" then
		for _, p in ipairs(present(lair, inLair)) do
			local pos = rootOf(p).Position
			table.insert(circles, { pos.X, pos.Y - 3, pos.Z, kind.r })
		end
		for _ = 1, kind.extra do
			local x, z = spot(r - 3)
			table.insert(circles, { x, c.Y, z, kind.r })
		end
	elseif kind.kind == "nova" then
		table.insert(circles, { at.X, c.Y, at.Z, kind.r })
	elseif kind.kind == "lines" then
		local a = rng:NextNumber(0, math.pi)
		local gap = (r * 2) / kind.n
		for i = 1, kind.n do
			local off = -r + gap * (i - 0.5) + rng:NextNumber(-2, 2)
			table.insert(strips, { c.X + math.cos(a) * off, c.Y, c.Z - math.sin(a) * off, a, kind.w, r * 2.1 })
		end
	elseif kind.kind == "fan" then
		local a = rng:NextNumber(0, 2 * math.pi)
		local list = present(lair, onFloor)
		if #list > 0 then -- one strip always points at somebody
			local pos = rootOf(list[rng:NextInteger(1, #list)]).Position
			a = math.atan2(pos.X - at.X, pos.Z - at.Z)
		end
		local spread = if kind.n > 4 then 2 * math.pi / kind.n else 0.62
		local len = r * 1.6
		for i = 1, kind.n do
			local b = a + (if kind.n > 4 then i - 1 else i - (kind.n + 1) / 2) * spread
			table.insert(strips, { at.X + math.sin(b) * len / 2, c.Y, at.Z + math.cos(b) * len / 2, b, kind.w, len })
		end
	elseif kind.kind == "shelter" then
		for _ = 1, kind.n do
			local x, z = spot(r - kind.r)
			table.insert(safe, { x, c.Y, z, kind.r })
		end
	end
	return { circles = circles, strips = strips, safe = safe, all = kind.kind == "shelter", center = c, radius = r }
end

-- Is this point inside the danger? The client draws exactly the same numbers.
function Bosses.isHit(shape, pos: Vector3): boolean
	local feet = pos.Y - 3
	if shape.all then
		local d = pos - shape.center
		if Vector3.new(d.X, 0, d.Z).Magnitude > shape.radius or math.abs(feet - shape.center.Y) > 7 then return false end
		for _, s in ipairs(shape.safe) do
			if (pos.X - s[1]) ^ 2 + (pos.Z - s[3]) ^ 2 <= s[4] ^ 2 then return false end
		end
		return true
	end
	for _, s in ipairs(shape.circles) do
		if (pos.X - s[1]) ^ 2 + (pos.Z - s[3]) ^ 2 <= s[4] ^ 2 and math.abs(feet - s[2]) < 7 then return true end
	end
	for _, s in ipairs(shape.strips) do
		local dx, dz = pos.X - s[1], pos.Z - s[3]
		local along, side = dx * math.sin(s[4]) + dz * math.cos(s[4]), dx * math.cos(s[4]) - dz * math.sin(s[4])
		if math.abs(side) <= s[5] / 2 and math.abs(along) <= s[6] / 2 and math.abs(feet - s[2]) < 7 then return true end
	end
	return false
end

local function hurt(lair, p)
	local root, hum = rootOf(p)
	if not root then return end
	if hum.Health <= Cfg.Damage then
		-- knocked out: no death, nothing is lost, you wake up at the door
		hum.Health = hum.MaxHealth
		task.spawn(S.Progress.teleport, p, lair.door)
		Net.Event:FireClient(p.player, "struck")
		S.Data.notify(p, lair.info.icon .. " " .. lair.info.short .. " knocked you out! You didn't lose anything, so go again.", "info")
	else
		hum.Health -= Cfg.Damage
		Net.Event:FireClient(p.player, "struck")
	end
end

function Bosses.strike(lair)
	local boss = lair.boss
	if not boss then return end
	local angry = boss.left / boss.max < Cfg.AngryAt
	local list = lair.info.strikes
	lair.turn = (lair.turn or 0) % #list + 1
	local kind = list[lair.turn]
	local shape = plan(lair, kind)
	local lands = now() + if angry then Cfg.AngryWarning else Cfg.Warning
	lair.nextStrike = now() + if angry then Cfg.AngryEvery else Cfg.StrikeEvery
	for _, p in ipairs(present(lair, inLair)) do
		Net.Event:FireClient(p.player, "strike", { boss = lair.id, name = kind.name, lands = lands, shape = shape })
	end
	task.delay(lands - now(), function()
		if lair.boss ~= boss then return end
		for _, p in ipairs(present(lair, inLair)) do
			if Bosses.isHit(shape, rootOf(p).Position) then hurt(lair, p) end
		end
	end)
end

function Bosses.init(services) S = services end
function Bosses.start()
	task.spawn(function()
		while true do
			task.wait(0.25)
			local t = now()
			for _, lair in pairs(lairs) do
				if lair.state == "resting" and t >= lair.at then setState(lair, "asleep") end
				if lair.state == "asleep" then
					if #present(lair, onFloor) > 0 then
						lair.wake += 0.25
						if lair.wake >= Cfg.WakeSeconds then
							lair.wake = 0
							Bosses.wake(lair)
						end
					else
						lair.wake = 0
					end
				elseif lair.state == "awake" then
					local boss = lair.boss
					if not boss or not S.Sightings.shared()[boss.id] then
						-- it was removed some other way
						if lair.state == "awake" then lair.boss = nil setState(lair, "resting", t + Cfg.RestAfterLoss) end
					elseif #present(lair, inLair) > 0 then
						lair.seen = t
						if t >= lair.nextStrike then Bosses.strike(lair) end
					elseif t - lair.seen > Cfg.EmptySeconds then
						S.Sightings.remove(boss, "fled")
						lair.boss = nil
						setState(lair, "resting", t + Cfg.RestAfterLoss)
					end
				end
			end
		end
	end)
end

return Bosses
