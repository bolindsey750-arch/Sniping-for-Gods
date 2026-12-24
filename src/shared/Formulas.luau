--!nonstrict
-- Pure game math shared by the server (which decides) and the client (which only displays).
local Config = script.Parent.Config
local Rarities = require(Config.Rarities)
local Zones = require(Config.Zones)
local Gods = require(Config.Gods)
local Snipers = require(Config.Snipers)
local Upgrades = require(Config.Upgrades)
local Bases = require(Config.Bases)
local Charms = require(Config.Charms)
local Quests = require(Config.Quests)
local Economy = require(Config.Economy)
local Seasons = require(Config.Seasons)

local Formulas = {}

-- ODDS ----------------------------------------------------------------------------------------
-- Rolls go from the rarest rarity down. Whatever is left over lands on the pool's lowest rarity.
local function rarityOdds(pool, luck, favor)
	local out, left, lowest = {}, 1, nil
	for _, name in ipairs(Rarities.Order) do
		if pool[name] and #pool[name] > 0 then
			lowest = lowest or name
		end
	end
	for i = #Rarities.Order, 1, -1 do
		local name = Rarities.Order[i]
		if pool[name] and #pool[name] > 0 then
			if name == lowest then
				out[name] = left
				break
			end
			local info = Rarities.Info[name]
			local boosted = if info.tier <= Zones.FavorMaxTier then luck * favor else luck
			local p = math.min(info.cap, boosted / info.oneIn) * left
			out[name] = p
			left -= p
		end
	end
	return out, lowest
end

local function seasonPool(seasons)
	local pool, any = {}, false
	for _, season in ipairs(seasons or {}) do
		for _, id in ipairs(Gods.BySeason[season] or {}) do
			local r = Gods.Info[id].rarity
			pool[r] = pool[r] or {}
			table.insert(pool[r], id)
			any = true
		end
	end
	return if any then pool else nil
end

-- Exact chance of every god for the next sighting. Always sums to 1.
-- `near` (id -> true) lists gods already in view. They are skipped while another god of the same
-- rarity is free, so the chance of each RARITY never changes, only which god fills it.
-- The second result is the chance that the next god repeats one already in view.
function Formulas.sightingOdds(zoneId: string, luck: number, seasons, near)
	near = near or {}
	local list, favor, repeats = {}, Zones.Info[zoneId].favor, 0
	local function free(ids)
		local out = {}
		for _, id in ipairs(ids) do if not near[id] then table.insert(out, id) end end
		return out
	end
	local sPool = seasonPool(seasons)
	if sPool then
		-- event gods sit this one out while all the usual ones are already here
		local _, lowest = rarityOdds(sPool, luck, favor)
		if #free(sPool[lowest]) == 0 then sPool = nil end
	end
	local seasonShare = if sPool then Seasons.GodChance else 0
	local function add(pool, share)
		for rarity, p in pairs((rarityOdds(pool, luck, favor))) do
			local open = free(pool[rarity])
			if #open == 0 then
				repeats += share * p
				open = pool[rarity]
			end
			for _, id in ipairs(open) do
				table.insert(list, { id = id, rarity = rarity, p = share * p / #open })
			end
		end
	end
	add(Gods.ByZone[zoneId], 1 - seasonShare)
	if sPool then
		add(sPool, seasonShare)
	end
	table.sort(list, function(a, b)
		if a.p == b.p then return a.id < b.id end
		return a.p < b.p
	end)
	return list, repeats
end

function Formulas.rollSighting(zoneId: string, luck: number, seasons, roll: number): string
	local list = Formulas.sightingOdds(zoneId, luck, seasons)
	local acc = 0
	for _, entry in ipairs(list) do
		acc += entry.p
		if roll < acc then
			return entry.id
		end
	end
	return list[#list].id
end

function Formulas.blessingOdds(luck: number)
	local s = math.sqrt(math.max(1, luck))
	local out, left = {}, 1
	for i = #Rarities.BlessingOrder, 2, -1 do
		local name = Rarities.BlessingOrder[i]
		local b = Rarities.Blessings[name]
		local p = math.min(b.cap, s / b.oneIn) * left
		out[name] = p
		left -= p
	end
	out.None = left
	return out
end

function Formulas.rollBlessing(luck: number, roll: number): string
	local odds, acc = Formulas.blessingOdds(luck), 0
	for i = #Rarities.BlessingOrder, 1, -1 do
		local name = Rarities.BlessingOrder[i]
		acc += odds[name]
		if roll < acc then return name end
	end
	return "None"
end

-- GODS ----------------------------------------------------------------------------------------
-- entry = { id, b = blessing?, z = zone it was caught in (seasonal gods only) }
function Formulas.godIncome(entry): number
	local god = Gods.Info[entry.id]
	if not god then return 0 end
	local zone = Zones.Info[if god.season then (entry.z or "beach") else god.zone]
	return Economy.BaseIncome * Rarities.Info[god.rarity].income * zone.incomeMult * Rarities.Blessings[entry.b or "None"].mult
end

function Formulas.sellValue(entry): number
	return math.floor(Formulas.godIncome(entry) * Economy.SellSeconds)
end

function Formulas.shield(godId: string, zoneId: string): number
	return Zones.Info[zoneId].resolveBase * Rarities.Info[Gods.Info[godId].rarity].resolve
end

function Formulas.bindChance(godId: string, bindBonus: number, fails: number): number
	return math.clamp(Rarities.Info[Gods.Info[godId].rarity].bind + bindBonus + fails * Economy.FailedBindBonus, 0.05, 1)
end

-- COSTS ---------------------------------------------------------------------------------------
function Formulas.upgradeCost(id: string, level: number): number
	local u = Upgrades.Info[id]
	return math.floor(u.base * u.growth ^ level)
end

function Formulas.rebirthCost(rebirths: number): number
	return Economy.RebirthBase * Economy.RebirthGrowth ^ rebirths
end

function Formulas.rebirthStars(rebirths: number): number
	return 5 + rebirths * 2
end

-- STATS ---------------------------------------------------------------------------------------
-- `data` is a player's saved data (or the client's copy of it).
-- `ctx` carries server-wide state: { luck, glory, passes, now }
local function countKeys(t)
	local n = 0
	for _ in pairs(t or {}) do n += 1 end
	return n
end

function Formulas.indexLuck(data): number
	local n, total = countKeys(data.index), 0
	for _, m in ipairs(Quests.Milestones) do
		if n >= m.count then total += m.luck end
	end
	return 1 + total
end

function Formulas.zoneComplete(data, zoneId: string): boolean
	for _, ids in pairs(Gods.ByZone[zoneId]) do
		for _, id in ipairs(ids) do
			if not data.index[id] and Gods.Info[id].rarity ~= "SECRET" then return false end
		end
	end
	return true
end

-- Attuned rifles copy the best regular rifle the player owns.
function Formulas.sniperStats(data, id: string?)
	id = id or data.sniper
	local info = Snipers.Info[id] or Snipers.Info.wooden
	if not info.attuned then return info end
	local best = Snipers.Info.wooden
	for _, sid in ipairs(Snipers.Order) do
		if data.snipers[sid] then best = Snipers.Info[sid] end
	end
	local out = table.clone(best)
	out.id, out.name, out.icon, out.style = info.id, info.name, info.icon, info.style
	out.power = best.power * info.attuned
	out.attuned = true
	return out
end

function Formulas.stats(data, ctx)
	ctx = ctx or {}
	local now, passes = ctx.now or 0, ctx.passes or {}
	local up, star = Upgrades.Info, Upgrades.Stars
	local function u(id) return up[id].value(data.upgrades[id] or 0) end
	local function st(id) return star[id].value(data.stars[id] or 0) end

	local charm = { luck = 1, power = 1, speed = 1, glory = 1, passive = 1, crit = 0 }
	for _, id in ipairs(data.charmsOn) do
		local ch = Charms.Info[id]
		if ch then
			if ch.mult then charm[ch.stat] *= ch.mult else charm[ch.stat] += ch.add end
		end
	end

	local sniper = Formulas.sniperStats(data)
	local luckBoost = if (data.boosts.luck or 0) > now then Economy.BoostLuck else 1
	local gloryBoost = if (data.boosts.glory or 0) > now then Economy.BoostGlory else 1
	local rebirthGlory = 1 + Economy.RebirthGlory * data.rebirths
	local common = st("starGlory") * rebirthGlory * gloryBoost * (if passes.VIP then Economy.VipGlory else 1) * (ctx.glory or 1)

	return {
		sniper = sniper,
		luck = u("luck") * st("starLuck") * sniper.luck * charm.luck * Formulas.indexLuck(data) * (1 + Economy.RebirthLuck * data.rebirths) * luckBoost * (ctx.luck or 1),
		power = sniper.power * u("power") * st("starPower") * charm.power,
		range = sniper.range * u("range"),
		delay = sniper.delay / (u("speed") * charm.speed),
		crit = u("crit") + charm.crit,
		bind = u("bind") + sniper.bind,
		glory = u("glory") * charm.glory * common,
		passive = u("passive") * charm.passive * common,
		walk = u("walk"),
		zoom = sniper.zoom,
		sway = sniper.sway,
	}
end

function Formulas.slots(data, passes): number
	return Bases.Levels[data.baseLevel].slots + Upgrades.Stars.starSlots.value(data.stars.starSlots or 0) + (if passes and passes.Slots10 then 10 else 0)
end

function Formulas.charmSlots(data, passes): number
	local base = if data.rebirths >= 1 then Upgrades.Stars.starCharm.value(data.stars.starCharm or 0) else 0
	return base + (if passes and passes.CharmSlot then 1 else 0)
end

-- Glory per second from every god on a pedestal, before multipliers from stats.passive.
function Formulas.rawIncome(data): number
	local total, done = 0, {}
	for _, uid in pairs(data.placed) do
		local entry = data.gods[uid]
		if entry then
			local income = Formulas.godIncome(entry)
			local zone = Gods.Info[entry.id].zone
			if Zones.Info[zone] then
				if done[zone] == nil then done[zone] = Formulas.zoneComplete(data, zone) end
				if done[zone] then income *= 1 + Quests.ZoneSetBonus end
			end
			total += income
		end
	end
	return total
end

return Formulas
