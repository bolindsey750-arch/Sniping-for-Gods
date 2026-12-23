--!nonstrict
-- Player-to-player trading.
-- Safety rules:
--   * Both sides must be ready, then a 5 second countdown runs. Any change cancels it.
--   * Every god is re-checked on the server at the moment of the swap.
--   * The swap is written to a ledger first. If a server dies halfway through saving, the ledger
--     finishes the trade the next time each player joins, so gods can't be lost or duplicated.
local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Formulas = require(Shared.Formulas)
local Economy = require(Shared.Config.Economy)
local Trade = {}
local S: any
local sessions = {} -- profile -> session
local requests = {} -- "from>to" -> expiry
local ledger
local COUNTDOWN, MAX_ITEMS, SETTLE = 5, 8, 2
Trade.Countdown = COUNTDOWN

function Trade.isTrading(p): boolean return sessions[p] ~= nil end
function Trade.isOffered(p, uid: string): boolean
	local s = sessions[p]
	return s ~= nil and table.find(s.offers[p], uid) ~= nil
end

local function offerValue(p, list)
	local v = 0
	for _, uid in ipairs(list) do
		local e = p.data.gods[uid]
		if e then v += Formulas.sellValue(e) end
	end
	return v
end
local function describe(p, list)
	local out = {}
	for _, uid in ipairs(list) do
		local e = p.data.gods[uid]
		if e then table.insert(out, { uid = uid, id = e.id, b = e.b, z = e.z }) end
	end
	return out
end
local function sync(s)
	for _, p in ipairs({ s.a, s.b }) do
		local q = if p == s.a then s.b else s.a
		Net.Event:FireClient(p.player, "trade", {
			with = q.player.DisplayName, withId = q.userId,
			mine = describe(p, s.offers[p]), theirs = describe(q, s.offers[q]),
			myValue = offerValue(p, s.offers[p]), theirValue = offerValue(q, s.offers[q]),
			myReady = s.ready[p] == true, theirReady = s.ready[q] == true,
			ends = s.ends, lockedUntil = s.changed + SETTLE, committing = s.committing == true,
		})
	end
end
local function close(s, reason: string)
	if s.closed then return end
	s.closed = true
	sessions[s.a], sessions[s.b] = nil, nil
	for _, p in ipairs({ s.a, s.b }) do Net.Event:FireClient(p.player, "tradeEnd", reason) end
end
local function changed(s)
	s.ready, s.ends, s.changed = {}, nil, workspace:GetServerTimeNow()
	s.token += 1
	sync(s)
end

local function valid(p, list): boolean
	local seen = {}
	for _, uid in ipairs(list) do
		local e = p.data.gods[uid]
		if not e or e.k or seen[uid] then return false end
		if e.p and not p.canTradePaid then return false end
		seen[uid] = true
	end
	return true
end

-- Move gods between two loaded profiles. Never yields, so nothing can happen in between.
local function swap(a, b, giveA, giveB, id)
	for uid, entry in pairs(giveA) do S.Data.removeGod(a, uid) S.Data.addGod(b, entry, uid) end
	for uid, entry in pairs(giveB) do S.Data.removeGod(b, uid) S.Data.addGod(a, entry, uid) end
	for _, p in ipairs({ a, b }) do
		p.data.trades[id] = os.time()
		-- forget very old trade ids
		for old, t in pairs(p.data.trades) do if os.time() - t > 86400 * 30 then p.data.trades[old] = nil end end
		p.data.stat.trades += 1
		S.Data.touch(p, "stat")
	end
end

local function commit(s)
	local a, b = s.a, s.b
	if not a.ready or not b.ready or not valid(a, s.offers[a]) or not valid(b, s.offers[b]) then
		close(s, "Trade cancelled: something changed.")
		return
	end
	if S.Data.godCount(a) - #s.offers[a] + #s.offers[b] > Economy.MaxGods or S.Data.godCount(b) - #s.offers[b] + #s.offers[a] > Economy.MaxGods then
		close(s, "Trade cancelled: someone's collection is full.")
		return
	end
	s.committing = true
	sync(s)
	a.busy += 1
	b.busy += 1
	local id = string.gsub(HttpService:GenerateGUID(false), "-", "")
	local giveA, giveB = {}, {}
	for _, uid in ipairs(s.offers[a]) do giveA[uid] = table.clone(a.data.gods[uid]) end
	for _, uid in ipairs(s.offers[b]) do giveB[uid] = table.clone(b.data.gods[uid]) end

	local ok = true
	if ledger then
		-- 1. leave a pointer for both players, 2. write the one record that makes the trade real
		ok = pcall(function()
			for _, p in ipairs({ a, b }) do
				ledger:UpdateAsync("p_" .. p.userId, function(old)
					old = old or {}
					old[id] = os.time()
					return old
				end)
			end
			ledger:SetAsync("t_" .. id, { a = a.userId, b = b.userId, giveA = giveA, giveB = giveB, t = os.time() })
		end)
	end
	if not ok then
		a.busy -= 1
		b.busy -= 1
		-- the record may or may not exist, so make sure it does not before saying "cancelled"
		task.spawn(function()
			for _ = 1, 5 do
				if pcall(function() ledger:RemoveAsync("t_" .. id) end) then return end
				task.wait(2)
			end
		end)
		close(s, "Trade cancelled: Roblox's servers are busy. Nobody lost anything.")
		return
	end
	-- offered gods were frozen during the write, so the swap below uses exactly what was recorded
	swap(a, b, giveA, giveB, id)
	close(s, "done")
	for _, p in ipairs({ a, b }) do
		S.Progress.checkUnlocks(p)
		Net.Event:FireClient(p.player, "tradeDone", { got = if p == a then giveB else giveA })
	end
	task.spawn(function()
		local savedA, savedB = S.Data.save(a), S.Data.save(b)
		a.busy -= 1
		b.busy -= 1
		if ledger and savedA and savedB then
			pcall(function()
				for _, p in ipairs({ a, b }) do
					ledger:UpdateAsync("p_" .. p.userId, function(old)
						old = old or {}
						old[id] = nil
						return old
					end)
				end
				ledger:RemoveAsync("t_" .. id)
			end)
		end
	end)
end

-- On join: finish any trade that was recorded but never reached this player's save.
function Trade.recover(p)
	if not ledger then return end
	local ok, pending = pcall(function() return ledger:GetAsync("p_" .. p.userId) end)
	if not ok or type(pending) ~= "table" then return end
	for id in pairs(pending) do
		if not p.data.trades[id] then
			local got, record = pcall(function() return ledger:GetAsync("t_" .. id) end)
			if got and type(record) == "table" then
				local mine, theirs
				if record.a == p.userId then mine, theirs = record.giveA, record.giveB elseif record.b == p.userId then mine, theirs = record.giveB, record.giveA end
				if mine then
					for uid in pairs(mine) do
						p.data.gods[uid] = nil
						for slot, placed in pairs(p.data.placed) do if placed == uid then p.data.placed[slot] = nil end end
					end
					for uid, entry in pairs(theirs) do p.data.gods[uid] = entry end
					p.data.trades[id] = os.time()
				end
			end
		end
	end
end

local function start(a, b)
	local s = { a = a, b = b, offers = { [a] = {}, [b] = {} }, ready = {}, changed = 0, token = 0 }
	sessions[a], sessions[b] = s, s
	sync(s)
end

function Trade.onLeave(p)
	local s = sessions[p]
	if s and not s.committing then close(s, "The other player left.") end
end

function Trade.init(services)
	S = services
	local ok, store = pcall(function() return DataStoreService:GetDataStore("SFG_Trades_v1") end)
	Trade.store = if ok then store else nil
end
function Trade.start()
	ledger = if S.Data.MemoryOnly then nil else Trade.store
	local A = S.Actions
	A.on("tradeRequest", { "int" }, function(p, userId)
		if userId == p.userId then return false, "You can't trade with yourself" end
		if sessions[p] then return false, "You're already trading" end
		for _, q in pairs(S.Data.all()) do
			if q.userId == userId and q.ready then
				if not q.data.settings.trades then return false, "They have trades turned off" end
				if sessions[q] then return false, "They're busy trading" end
				local now = os.clock()
				-- both asked each other: just start
				if (requests[userId .. ">" .. p.userId] or 0) > now then
					requests[userId .. ">" .. p.userId] = nil
					start(p, q)
					return true
				end
				local k = p.userId .. ">" .. userId
				if (requests[k] or 0) > now then return false, "Already asked. Give them a moment!" end
				requests[k] = now + 20
				Net.Event:FireClient(q.player, "tradeAsk", { name = p.player.DisplayName, userId = p.userId, seconds = 20 })
				return true, "Trade request sent!"
			end
		end
		return false, "That player left"
	end, 1)
	A.on("tradeAnswer", { "int", "bool" }, function(p, userId, yes)
		local k = userId .. ">" .. p.userId
		if (requests[k] or 0) < os.clock() then return false, "That request expired" end
		requests[k] = nil
		for _, q in pairs(S.Data.all()) do
			if q.userId == userId and q.ready then
				if not yes then
					S.Data.notify(q, p.player.DisplayName .. " said no thanks.", "info")
					return true
				end
				if sessions[p] or sessions[q] then return false, "Someone is already trading" end
				start(q, p)
				return true
			end
		end
		return false, "That player left"
	end)
	A.on("tradeOffer", { "id", "bool" }, function(p, uid, add)
		local s = sessions[p]
		if not s or s.committing then return false, "Not right now" end
		local list = s.offers[p]
		local at = table.find(list, uid)
		if add then
			local e = p.data.gods[uid]
			if not e then return false, "You don't have that god" end
			if e.k then return false, "Unlock that god first 🔒" end
			if at then return false, "Already in the trade" end
			if #list >= MAX_ITEMS then return false, "Up to " .. MAX_ITEMS .. " gods per side" end
			if e.p and not p.canTradePaid then return false, "Gods caught with a paid boost can't be traded in your region" end
			table.insert(list, uid)
		else
			if not at then return false, "Not in the trade" end
			table.remove(list, at)
		end
		changed(s)
		return true
	end, 0.1)
	A.on("tradeReady", { "bool" }, function(p, on)
		local s = sessions[p]
		if not s or s.committing then return false, "Not right now" end
		local now = workspace:GetServerTimeNow()
		if on and now < s.changed + SETTLE then return false, "The offer just changed. Look again!" end
		if on and #s.offers[s.a] + #s.offers[s.b] == 0 then return false, "Add a god first" end
		s.ready[p] = if on then true else nil
		s.token += 1
		s.ends = nil
		if s.ready[s.a] and s.ready[s.b] then
			s.ends = now + COUNTDOWN
			local token = s.token
			task.delay(COUNTDOWN, function()
				if not s.closed and s.token == token and s.ready[s.a] and s.ready[s.b] then commit(s) end
			end)
		end
		sync(s)
		return true
	end, 0.2)
	A.on("tradeCancel", {}, function(p)
		local s = sessions[p]
		if not s then return true end
		if s.committing then return false, "Too late, it's finishing" end
		close(s, "Trade cancelled.")
		return true
	end)
end
Trade._sessions, Trade._commit = sessions, commit
return Trade
