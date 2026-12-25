--!nonstrict
-- Player saves. Session-locked, retried, and never overwritten by a server that lost the lock.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Odds = require(Shared.Odds)
local Registry = require(Shared.GodRegistry)
local Rarities = require(Shared.Config.Rarities)
local Snipers = require(Shared.Config.Snipers)
local Zones = require(Shared.Config.Zones)
local Balance = require(Shared.Config.Balance)

local Data = {}
local S: any
local profiles = {}
local LOCK_SECONDS, AUTOSAVE = 600, 150
local store, memoryOnly = nil, false
local shuttingDown = false

-- gods: uid -> { g = god id, s = size, v = variant, o = 1 in N, t = when }     placed: pedestal -> uid
-- index: god id -> { n = how many, best = rarest result, s = biggest size, v = best variant }
local TEMPLATE = {
	v = 2, glory = 0, totalGlory = 0,
	snipers = { wooden = true }, sniper = "wooden", zones = { beach = true }, baseLevel = 1,
	gods = {}, placed = {}, index = {},
	stat = { catches = 0, heads = 0, best = 0, bestName = "", farthest = 0 },
	settings = { sfx = true, music = true, shake = true, low = false, quick = false, keep = 1 }, tut = 0, last = 0,
}
Data.Template = TEMPLATE

local function clone(v)
	if type(v) ~= "table" then return v end
	local out = {}
	for k, x in pairs(v) do out[k] = clone(x) end
	return out
end
local function reconcile(data, template)
	for k, v in pairs(template) do
		if data[k] == nil then
			data[k] = clone(v)
		elseif type(v) == "table" and type(data[k]) == "table" and next(v) ~= nil and k ~= "snipers" and k ~= "zones" then
			reconcile(data[k], v)
		end
	end
end
-- Drop anything the current config no longer knows, so an old save can never break the game.
local function clean(data)
	for uid, e in pairs(data.gods) do
		if type(e) ~= "table" or not Registry.Info[e.g] or not Rarities.Sizes[e.s] or not Rarities.Variants[e.v] then data.gods[uid] = nil end
	end
	local seen = {}
	for slot, uid in pairs(data.placed) do
		if not data.gods[uid] or seen[uid] then data.placed[slot] = nil end
		seen[uid] = true
	end
	for id in pairs(data.index) do if not Registry.Info[id] then data.index[id] = nil end end
	for id in pairs(data.snipers) do if not Snipers.Info[id] then data.snipers[id] = nil end end
	for id in pairs(data.zones) do if not Zones.Info[id] then data.zones[id] = nil end end
	if not data.snipers[data.sniper] then data.sniper = "wooden" end
	if data.glory ~= data.glory or data.glory < 0 then data.glory = 0 end
end

local function retry(times, fn)
	local ok, result
	for i = 1, times do
		ok, result = pcall(fn)
		if ok then return true, result end
		if i < times then task.wait(0.8 * i) end
	end
	return false, result
end

local function key(userId) return "u_" .. userId end

local function load(userId: number)
	local ok, saved = retry(4, function()
		local blocked = false
		local result = store:UpdateAsync(key(userId), function(old)
			old = old or {}
			local lock = old.lock
			if lock and lock.job ~= game.JobId and os.time() - lock.t < LOCK_SECONDS then
				blocked = true
				return nil
			end
			blocked = false
			old.lock = { job = game.JobId, t = os.time() }
			old.data = old.data or {}
			return old
		end)
		if blocked then return "locked" end
		return result
	end)
	if not ok then return nil, tostring(saved) end
	if saved == "locked" then return nil, "locked" end
	return saved.data or {}
end

function Data.save(p, release: boolean?): boolean
	if memoryOnly then return true end
	if p.saving then
		while p.saving do task.wait(0.1) end
	end
	p.saving = true
	p.data.last = os.time()
	local snapshot = clone(p.data)
	local lost = false
	local ok, err = retry(if release then 5 else 3, function()
		store:UpdateAsync(key(p.userId), function(old)
			if old and old.lock and old.lock.job ~= game.JobId then
				lost = true
				return nil
			end
			return { data = snapshot, lock = if release then nil else { job = game.JobId, t = os.time() } }
		end)
	end)
	p.saving = false
	if not ok then
		warn("[Data] save failed for", p.userId, err)
		return false
	end
	if lost then
		warn("[Data] lock lost for", p.userId)
		if not release then p.player:Kick("Your data was opened on another server. Please rejoin.") end
		return false
	end
	p.lastSave = os.clock()
	return true
end

-- LOOKUPS -------------------------------------------------------------------------------------
function Data.get(player) return profiles[player] end
function Data.all() return profiles end

function Data.luck(p): number
	local _, luck = Odds.collection(p.data.index)
	return Snipers.Info[p.data.sniper].luck * luck * (p.testLuck or 1)
end
function Data.income(p): number
	local sum = 0
	for _, uid in pairs(p.data.placed) do
		local e = p.data.gods[uid]
		if e then sum += Odds.income(e) end
	end
	local _, _, bonus = Odds.collection(p.data.index)
	return sum * bonus
end

-- CHANGES -------------------------------------------------------------------------------------
-- Tell the client which top-level keys changed. Batched and sent a few times a second.
function Data.touch(p, ...)
	for _, k in ipairs({ ... }) do p.dirty[k] = true end
end

function Data.addGlory(p, amount: number)
	if amount ~= amount or amount <= 0 then return end
	p.data.glory = math.min(p.data.glory + amount, 1e36)
	p.data.totalGlory = math.min(p.data.totalGlory + amount, 1e36)
	Data.touch(p, "glory", "totalGlory")
end
function Data.spend(p, amount: number): boolean
	if amount ~= amount or amount < 0 or p.data.glory < amount then return false end
	p.data.glory -= amount
	Data.touch(p, "glory")
	return true
end

function Data.newUid(): string
	return string.sub(string.gsub(HttpService:GenerateGUID(false), "-", ""), 1, 16)
end
function Data.addGod(p, entry, uid: string?): string
	uid = uid or Data.newUid()
	p.data.gods[uid] = entry
	p.godSet[uid] = entry
	p.godGone[uid] = nil
	return uid
end
function Data.touchGod(p, uid) p.godSet[uid] = p.data.gods[uid] end
function Data.removeGod(p, uid: string)
	p.data.gods[uid] = nil
	p.godSet[uid] = nil
	p.godGone[uid] = true
	for slot, placed in pairs(p.data.placed) do
		if placed == uid then
			p.data.placed[slot] = nil
			Data.touch(p, "placed")
			S.Temple.show(p)
		end
	end
end
function Data.godCount(p): number
	local n = 0
	for _ in pairs(p.data.gods) do n += 1 end
	return n
end

function Data.notify(p, text: string, kind: string?)
	Net.Event:FireClient(p.player, "toast", { text = text, kind = kind or "info" })
end

-- What the client is allowed to see of its own save. 
local HIDDEN = { last = true, v = true }
local function view(p)
	local out = {}
	for k, v in pairs(p.data) do
		if not HIDDEN[k] then out[k] = v end
	end
	return out
end

local function flush()
	for player, p in pairs(profiles) do
		if p.ready and p.clientReady then
			if next(p.dirty) then
				local patch = {}
				for k in pairs(p.dirty) do
					if not HIDDEN[k] then patch[k] = p.data[k] end
				end
				p.dirty = {}
				Net.Event:FireClient(player, "state", patch)
			end
			if next(p.godSet) or next(p.godGone) then
				local gone = {}
				for uid in pairs(p.godGone) do table.insert(gone, uid) end
				Net.Event:FireClient(player, "gods", p.godSet, gone)
				p.godSet, p.godGone = {}, {}
			end
		end
	end
end

function Data.fullState(p)
	p.clientReady = true
	p.dirty, p.godSet, p.godGone = {}, {}, {}
	return view(p)
end

-- JOIN / LEAVE ----------------------------------------------------------------------------------
local function onJoin(player: Player)
	if profiles[player] then return end
	local p = { player = player, userId = player.UserId, ready = false, dirty = {}, godSet = {}, godGone = {}, joined = os.clock(), lastSave = os.clock() }
	profiles[player] = p
	local data, err
	if memoryOnly then
		data = {}
	else
		for attempt = 1, 12 do
			data, err = load(player.UserId)
			if data or err ~= "locked" or not player.Parent then break end
			task.wait(5) -- the last server is probably still saving
		end
	end
	if not player.Parent then
		-- left while loading: give the lock back
		if data and not memoryOnly then
			p.data = data
			reconcile(p.data, TEMPLATE)
			Data.save(p, true)
		end
		profiles[player] = nil
		return
	end
	if not data then
		profiles[player] = nil
		warn("[Data] load failed", player.UserId, err)
		-- never let someone play on an empty save when we could not read the real one
		player:Kick("We couldn't load your save, so nothing was changed. Please rejoin in a minute.")
		return
	end
	reconcile(data, TEMPLATE)
	clean(data)
	p.data = data
	p.ready = true
	-- the gods kept earning a little while their owner was away
	local away = if data.last > 0 then math.clamp(os.time() - data.last, 0, Balance.OfflineHours * 3600) else 0
	local earned = Data.income(p) * away * Balance.OfflineRate
	if away > 60 and earned > 0 then
		Data.addGlory(p, earned)
		p.away = { seconds = away, glory = earned }
	end
	for _, name in ipairs({ "Temple", "Rifle", "Fame" }) do
		if S[name].onJoin then S[name].onJoin(p) end
	end
end

local function onLeave(player: Player)
	local p = profiles[player]
	if not p then return end
	if not p.ready then return end
	p.ready = false
	for _, name in ipairs({ "Hunt", "Temple", "Fame" }) do
		if S[name].onLeave then S[name].onLeave(p) end
	end
	Data.save(p, true)
	profiles[player] = nil
end

function Data.init(services)
	S = services
	local ok, result = pcall(function() return DataStoreService:GetDataStore("SFG_Passage_v1") end)
	if ok then
		store = result
		if RunService:IsStudio() then
			-- Studio needs "Enable Studio Access to API Services". Without it, play without saving.
			local reachable = pcall(function() store:GetAsync("ping") end)
			memoryOnly = not reachable
		end
	elseif RunService:IsStudio() then
		memoryOnly = true
	else
		error("DataStore unavailable: " .. tostring(result))
	end
	Data.MemoryOnly = memoryOnly
	if memoryOnly then warn("[Data] Saving is OFF in this Studio session. Turn on Game Settings > Security > Enable Studio Access to API Services to test saving.") end
end

function Data.start()
	Players.PlayerAdded:Connect(onJoin)
	Players.PlayerRemoving:Connect(onLeave)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(onJoin, player) end
	task.spawn(function()
		while true do
			task.wait(0.2)
			flush()
		end
	end)
	task.spawn(function()
		while true do
			task.wait(5)
			for _, p in pairs(profiles) do
				if p.ready and not shuttingDown and os.clock() - p.lastSave > AUTOSAVE then
					p.lastSave = os.clock()
					task.spawn(Data.save, p)
				end
			end
		end
	end)
	-- passive income, once a second
	task.spawn(function()
		while true do
			local dt = task.wait(1)
			for _, p in pairs(profiles) do
				if p.ready then
					local income = Data.income(p)
					if income > 0 then Data.addGlory(p, income * dt) end
				end
			end
		end
	end)
	game:BindToClose(function()
		shuttingDown = true
		local left = 0
		for player in pairs(profiles) do
			left += 1
			task.spawn(function()
				onLeave(player)
				left -= 1
			end)
		end
		local waited = 0
		while left > 0 and waited < 25 do waited += task.wait(0.1) end
	end)
end

return Data
