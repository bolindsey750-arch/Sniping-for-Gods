--!nonstrict
-- Shots and captures. The client says "I fired from here, this way, at this god".
-- The server re-checks the timing, distance, aim and walls, then does all the rolling itself.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Formulas = require(Shared.Formulas)
local GodPath = require(Shared.GodPath)
local Gods = require(Shared.Config.Gods)
local Rarities = require(Shared.Config.Rarities)
local Economy = require(Shared.Config.Economy)
local MessagingService = game:GetService("MessagingService")

local Capture = {}
local S: any
local rng = Random.new()
Capture.Rejects = {} -- reason -> count, handy when testing

local function finite(v)
	return typeof(v) == "Vector3" and v.X == v.X and v.Y == v.Y and v.Z == v.Z and math.abs(v.X) < 1e5 and math.abs(v.Y) < 1e5 and math.abs(v.Z) < 1e5
end

local function reject(reason)
	Capture.Rejects[reason] = (Capture.Rejects[reason] or 0) + 1
	return reason
end

-- Returns nil when the shot is legal, or a reason.
function Capture.check(p, s, origin, dir, t, now): (string?, number?, boolean?)
	local root = p.player.Character and p.player.Character:FindFirstChild("HumanoidRootPart")
	if not root then return reject("dead") end
	if (origin - root.Position).Magnitude > 14 then return reject("origin") end
	if math.abs(dir.Magnitude - 1) > 0.02 then return reject("direction") end
	if t > now + 0.15 or t < now - 0.9 then return reject("time") end
	local pos = S.Sightings.position(s, t)
	local bodyR, haloR = S.Sightings.radius(s)
	local dist = (pos - origin).Magnitude
	if dist > S.Data.stats(p).range * 1.06 + 4 then return reject("range") end
	local halo = GodPath.rayDistance(origin, dir, pos + GodPath.HaloOffset * s.scale) <= haloR + 0.5
	local body = GodPath.rayDistance(origin, dir, pos) <= bodyR + 1.2
	if not halo and not body then return reject("miss") end
	if S.Sightings.blocked(origin, pos, bodyR + 3) then return reject("wall") end
	return nil, dist, halo
end

local function onCaptured(p, s, dist, crit)
	local data = p.data
	local god = Gods.Info[s.god]
	local info = Rarities.Info[god.rarity]
	local stats = S.Data.stats(p)
	local blessing = Formulas.rollBlessing(stats.luck, rng:NextNumber())
	if blessing == "None" and S.Events.has("golden") then blessing = "Gilded" end
	local entry = { id = s.god, t = os.time() }
	if blessing ~= "None" then entry.b = blessing end
	if god.season then entry.z = s.zone end
	-- gods caught while a paid luck boost is running are marked, so trading can follow Roblox's rules
	if data.paidLuck > os.time() then entry.p = true end

	local isNew = data.index[s.god] == nil
	data.index[s.god] = (data.index[s.god] or 0) + 1
	local st = data.stat
	st.captures += 1
	if info.tier >= 5 then st.legendaryPlus += 1 end
	if info.tier >= 7 then st.divinePlus += 1 end
	if info.tier >= 9 then st.secrets += 1 end
	st.bestShot = math.max(st.bestShot, math.floor(dist))

	local bonus = 1 + math.clamp((dist - Economy.LongshotStart) * Economy.LongshotPerStud, 0, Economy.LongshotMax)
	local streak = 1 + math.min(p.streak or 0, Economy.StreakMax) * Economy.StreakPer
	local reward = Formulas.godIncome(entry) * Economy.CaptureSeconds * stats.glory * bonus * streak
	S.Data.addGlory(p, reward)

	local uid, sold
	if S.Data.godCount(p) >= Economy.MaxGods then
		sold = Formulas.sellValue(entry)
		S.Data.addGlory(p, sold)
	else
		uid = S.Data.addGod(p, entry)
	end
	data.destiny = math.min(data.destiny + 1, Economy.DestinyEvery)
	S.Data.touch(p, "index", "stat", "destiny")

	local Q = S.Quests
	Q.report(p, "capture", 1)
	if info.tier >= 3 then Q.report(p, "rarePlus", 1) end
	if info.tier >= 4 then Q.report(p, "epicPlus", 1) end
	if info.tier >= 5 then Q.report(p, "legendaryPlus", 1) end
	if dist >= 180 then Q.report(p, "longshot", 1) end
	if isNew then Q.report(p, "discover", 1) end
	if god.season then
		Q.report(p, "seasonal", 1)
		S.Season.checkSet(p)
	end
	S.Season.onCapture(p, info.tier)
	S.Progress.checkUnlocks(p)

	Net.Event:FireClient(p.player, "captured", {
		sid = s.id, god = s.god, blessing = blessing, uid = uid, new = isNew, reward = reward, sold = sold, odds = s.odds, dist = math.floor(dist), crit = crit, streak = p.streak or 0,
	})
	if info.tier >= 7 or (info.tier >= 5 and blessing == "Prismatic") then
		Net.Event:FireAllClients("announce", { kind = "capture", god = s.god, rarity = god.rarity, blessing = blessing, by = p.player.DisplayName })
	end
	if info.tier >= 9 then
		task.spawn(function()
			pcall(function()
				MessagingService:PublishAsync("SFG_Secret", { by = p.player.DisplayName, god = s.god, job = game.JobId })
			end)
		end)
	end
	p.player:SetAttribute("Captures", st.captures)
end

local function hitTarget(p, s)
	S.Sightings.remove(s, "hit", p)
	S.Season.addTokens(p, 6)
	S.Data.addGlory(p, S.Data.minuteValue(p) * 0.4)
	S.Quests.report(p, "target", 1)
	Net.Event:FireClient(p.player, "hit", { id = s.id, dmg = 1, left = 0, max = 1, target = true })
end

local function onBreak(p, s, dist, crit)
	if s.boss then
		S.Sightings.remove(s, "captured")
		if s.onEnd then task.spawn(s.onEnd, true) end
		return
	end
	-- who rolls: just the shooter for a personal god, everyone who helped for a shared one
	local rollers = { p }
	if s.shared then
		rollers = {}
		for _, q in pairs(S.Data.all()) do
			if q.ready and s.damage[q.userId] then table.insert(rollers, q) end
		end
	end
	local anyone = false
	for _, q in ipairs(rollers) do
		local chance = S.Sightings.bindChance(q, s)
		local sure = crit and q == p and not s.shared
		if sure or rng:NextNumber() < chance then
			anyone = true
			onCaptured(q, s, if q == p then dist else 0, crit and q == p)
		else
			s.fails[q.userId] = (s.fails[q.userId] or 0) + 1
			Net.Event:FireClient(q.player, "slipped", { id = s.id, chance = chance, next = if s.shared then nil else S.Sightings.bindChance(q, s) })
		end
	end
	if s.shared or anyone then
		S.Sightings.remove(s, "captured", p)
	else
		-- it slipped free: part of its shield returns and the next try is easier
		s.left = s.max * Economy.FailedBindShield
		s.ends = math.max(s.ends, S.Sightings.now() + 14)
		Net.Event:FireClient(p.player, "shield", s.id, s.left, s.ends)
	end
end

function Capture.shoot(player, id, origin, dir, t)
	local p = S.Data.get(player)
	if not p or not p.ready then return end
	if type(id) ~= "number" or type(t) ~= "number" or t ~= t or not finite(origin) or not finite(dir) then return end
	local clock, now = os.clock(), S.Sightings.now()
	local stats = S.Data.stats(p)
	-- a small allowance covers network jitter; sustained fire can never beat the real reload time
	p.fire = math.max(p.fire or 0, clock - 0.25)
	if p.fire > clock then
		reject("rate")
		return
	end
	p.fire += stats.delay
	-- cosmetic tracer for everybody else
	local reach = math.min(stats.range, 400)
	for _, q in pairs(S.Data.all()) do
		if q ~= p and q.ready then Net.Fx:FireClient(q.player, player, origin, dir * reach, p.data.sniper) end
	end

	local s = if id > 0 then S.Sightings.find(p, id) else nil
	if not s then
		p.streak = 0
		return
	end
	local why, dist, halo = Capture.check(p, s, origin, dir, t, now)
	if why then
		p.streak = 0
		return
	end
	p.streak = (p.streak or 0) + 1
	local st = p.data.stat
	if p.streak > st.bestStreak then st.bestStreak = p.streak S.Data.touch(p, "stat") end
	if halo then
		st.halos += 1
		S.Data.touch(p, "stat")
		S.Quests.report(p, "halo", 1)
		S.Progress.checkUnlocks(p)
	end
	if s.kind == "target" then
		hitTarget(p, s)
		return
	end
	local crit = rng:NextNumber() < stats.crit
	if s.onHit then s.onHit(p, s) end
	local dmg
	if s.normalized then
		-- event gods count hits, not power, so everyone can help equally
		dmg = (if halo then 2 else 1) * (if crit then 2 else 1)
	else
		dmg = stats.power * (if halo then Economy.HaloMultiplier else 1) * (if crit then Economy.CritMultiplier else 1)
	end
	dmg = math.min(dmg, s.left)
	s.left -= dmg
	s.damage[p.userId] = (s.damage[p.userId] or 0) + dmg
	local msg = { id = s.id, dmg = dmg, left = s.left, max = s.max, halo = halo, crit = crit, chance = if s.boss then nil else S.Sightings.bindChance(p, s) }
	Net.Event:FireClient(player, "hit", msg)
	if s.shared then
		for _, q in pairs(S.Data.all()) do
			if q ~= p and q.ready then Net.Event:FireClient(q.player, "shield", s.id, s.left, s.ends, s.max) end
		end
	end
	if s.left <= 1e-6 then
		onBreak(p, s, dist, crit)
	end
end

function Capture.init(services)
	S = services
end
function Capture.start()
	Net.Shot.OnServerEvent:Connect(Capture.shoot)
	task.spawn(function()
		pcall(function()
			MessagingService:SubscribeAsync("SFG_Secret", function(message)
				local d = message.Data
				if type(d) == "table" and d.job ~= game.JobId and Gods.Info[d.god] then
					Net.Event:FireAllClients("announce", { kind = "global", god = d.god, rarity = Gods.Info[d.god].rarity, by = d.by })
				end
			end)
		end)
	end)
end

return Capture
