--!nocheck
-- Plays the economy with the real formulas and a sensible (not perfect) player, to check pacing.
local M = require("./mock")
local RS = M.service("ReplicatedStorage")
M.mount(RS, "Shared", "../src/shared")
local r = M.new("ModuleScript") r.Parent = RS
M.sources[r] = "local S=script.Parent.Shared local C=S.Config return {F=require(S.Formulas),N=require(S.NumberFormat),G=require(C.Gods),R=require(C.Rarities),Z=require(C.Zones),Sn=require(C.Snipers),U=require(C.Upgrades),B=require(C.Bases),E=require(C.Economy),Q=require(C.Quests)}"
local x = M.run(r, true)
local F, E = x.F, x.E
math.randomseed(tonumber(require("@lune/process").args[1]) or 7)
local HOURS = tonumber(require("@lune/process").args[2]) or 30
local function fresh() return { glory = 0, totalGlory = 0, rebirths = 0, starsLeft = 0, stars = {}, upgrades = {}, snipers = { wooden = true }, sniper = "wooden", gods = {}, placed = {}, baseLevel = 1, zones = { beach = true }, index = {}, charmsOn = {}, boosts = {}, destiny = 0 } end
local d, t, captures, n = fresh(), 0, 0, 0
local log, counts, longest, lastBuy = {}, {}, 0, 0
local seenNote = {}
local function note(s) if seenNote[s] then return end seenNote[s] = true table.insert(log, string.format("%8s  %s", x.N.time(t), s)) longest = math.max(longest, t - lastBuy) lastBuy = t end
local function best(zone) -- replace the weakest placed gods
	local list = {} for uid, e in pairs(d.gods) do table.insert(list, { uid = uid, v = F.godIncome(e) }) end
	table.sort(list, function(a, b) return a.v > b.v end)
	d.placed = {} local slots = F.slots(d, {}) for i = 1, math.min(slots, #list) do d.placed[tostring(i)] = list[i].uid end
	for i = slots + 1, #list do d.glory += F.sellValue(d.gods[list[i].uid]) d.gods[list[i].uid] = nil end
end
local income, lastPlace = 0, 0
while t < HOURS * 3600 do
	local s = F.stats(d, { now = 0 })
	-- hunt in the best zone where Commons still fall in a couple of shots
	local zone = "beach"
	for _, z in ipairs(x.Z.Order) do if d.zones[z] and x.Z.Info[z].resolveBase / (s.power * 1.35) < 4 then zone = z end end
	local L = s.luck if d.destiny >= E.DestinyEvery then L *= E.DestinyLuck d.destiny = 0 end
	local gid = F.rollSighting(zone, L, {}, math.random())
	local rarity = x.G.Info[gid].rarity
	-- 75% of shots hit, 35% of those are halos; about 2.2 s to find and aim at the next god
	local shots, shield, fails, caught = 0, F.shield(gid, zone), 0, false
	local flee = x.R.Info[rarity].flee * (if x.R.Info[rarity].shared then 2.4 else 1)
	while shots * s.delay < flee do
		shots += 1
		local crit = math.random() < s.crit
		if math.random() < 0.75 then shield -= s.power * (if math.random() < 0.35 then 2 else 1) * (if crit then 5 else 1) end
		if shield <= 0 then
			if crit or math.random() < F.bindChance(gid, s.bind, fails) then caught = true break end
			fails += 1 shield = F.shield(gid, zone) * E.FailedBindShield
		end
	end
	local dt = 2.2 + shots * s.delay
	t += dt d.glory += income * dt d.totalGlory += income * dt
	if caught then
		n += 1 captures += 1 d.destiny += 1
		local b = F.rollBlessing(s.luck, math.random())
		local e = { id = gid, b = if b ~= "None" then b else nil }
		d.gods["g" .. n] = e counts[rarity] = (counts[rarity] or 0) + 1
		if not d.index[gid] then d.index[gid] = 1 local tier = x.R.Info[rarity].tier if tier >= 5 then note("first " .. rarity .. ": " .. x.G.Info[gid].name) end end
		local got = F.godIncome(e) * E.CaptureSeconds * s.glory * 1.2 d.glory += got d.totalGlory += got
	end
	if t - lastPlace > 45 then lastPlace = t best() end
	income = F.rawIncome(d) * s.passive
	-- spend: big goals first when affordable, then the best-value upgrade under 25% of cash
	local bought = true
	while bought do
		bought = false
		for _, id in ipairs(x.Sn.Order) do if not d.snipers[id] then if d.glory >= x.Sn.Info[id].price then d.glory -= x.Sn.Info[id].price d.snipers[id] = true d.sniper = id note("🔫 " .. x.Sn.Info[id].name) bought = true end break end end
		for _, id in ipairs(x.Z.Order) do local z = x.Z.Info[id] if not d.zones[id] then if d.glory >= z.price and d.rebirths >= z.rebirths then d.glory -= z.price d.zones[id] = true note("🗺️  " .. z.name) bought = true end break end end
		local nb = x.B.Levels[d.baseLevel + 1] if nb and d.glory >= nb.price then d.glory -= nb.price d.baseLevel += 1 note("🏠 " .. nb.slots .. " slots") bought = true end
		for _, id in ipairs({ "luck", "power", "glory", "passive", "bind", "speed", "crit" }) do local l = d.upgrades[id] or 0 local c = F.upgradeCost(id, l) if l < x.U.Info[id].max and c <= d.glory * 0.25 then d.glory -= c d.upgrades[id] = l + 1 bought = true end end
		local cost = F.rebirthCost(d.rebirths)
		if d.glory >= cost * 1.0 and d.rebirths < 40 then
			d.starsLeft += F.rebirthStars(d.rebirths) d.rebirths += 1 d.glory = 0 d.upgrades = {} d.snipers = { wooden = true } d.sniper = "wooden"
			for _ = 1, 200 do local id = ({ "starLuck", "starGlory", "starPower" })[math.random(3)] local u = x.U.Stars[id] local l = d.stars[id] or 0 if l < u.max and d.starsLeft >= u.cost(l) then d.starsLeft -= u.cost(l) d.stars[id] = l + 1 end end
			note("⭐ Ascension " .. d.rebirths) bought = true
		end
	end
end
for i, l in ipairs(log) do print(l) end
local c = {} for k, v in pairs(counts) do table.insert(c, k .. "=" .. v) end
local found = 0 for _ in pairs(d.index) do found += 1 end
print(string.format("\n%d captures (%.1f/min), index %d/98, luck x%.1f, income %s/s, longest gap between milestones %s", captures, captures / (t / 60), found, F.stats(d, { now = 0 }).luck, x.N.short(income), x.N.time(longest)))
print(table.concat(c, "  "))
