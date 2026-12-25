--!nonstrict
-- The collection and the personal temple: which gods stand on the pedestals, selling, temple levels.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Odds = require(Shared.Odds)
local NumberFormat = require(Shared.NumberFormat)
local Balance = require(Shared.Config.Balance)
local Build = require(script.Parent.Parent.World.Temples)
local Temple = {}
local S: any
local owners = {}

local function display(p)
	local gods = {}
	for slot, uid in pairs(p.data.placed) do
		local e = p.data.gods[uid]
		if e then gods[slot] = { g = e.g, s = e.s, v = e.v, o = e.o } end
	end
	return { plot = p.plot, userId = p.userId, gods = gods }
end
function Temple.show(p) if p.plot then Net.Event:FireAllClients("temple", display(p)) end end
function Temple.sendAll(p)
	for _, q in pairs(S.Data.all()) do if q.ready and q.plot then Net.Event:FireClient(p.player, "temple", display(q)) end end
end
function Temple.sign(p)
	if not p.plot then return end
	local st = p.data.stat
	Build.sign(p.plot, p.player.DisplayName .. "'s Temple", if st.best > 0 then "Rarest: " .. st.bestName .. "  •  1 in " .. NumberFormat.short(st.best) else "No gods yet")
end
local function slots(p): number return Balance.Bases[p.data.baseLevel].slots end
local function rebuild(p)
	if not p.plot then return end
	Build.build(p.plot, p.data.baseLevel)
	Temple.sign(p)
	Temple.show(p)
end

function Temple.onJoin(p)
	for i = 1, Balance.Plots do
		if not owners[i] then
			owners[i], p.plot = p, i
			break
		end
	end
	p.player:SetAttribute("Plot", p.plot)
	if not p.plot then S.Data.notify(p, "Every temple here is taken, but your gods still earn Glory.", "info") end
	for slot in pairs(p.data.placed) do
		local n = tonumber(slot)
		if not n or n < 1 or n > slots(p) or n % 1 ~= 0 then p.data.placed[slot] = nil end
	end
	rebuild(p)
end
function Temple.onLeave(p)
	if not p.plot then return end
	owners[p.plot] = nil
	Build.build(p.plot, 0)
	Net.Event:FireAllClients("temple", { plot = p.plot, userId = 0, gods = {} })
	p.plot = nil
end

function Temple.init(services) S = services end
function Temple.start()
	for i = 1, Balance.Plots do if not owners[i] then Build.build(i, 0) end end
	local A = S.Actions
	A.on("place", { "id" }, function(p, uid)
		if not p.data.gods[uid] then return false, "You don't have that god" end
		for slot, placed in pairs(p.data.placed) do
			if placed == uid then
				p.data.placed[slot] = nil
				S.Data.touch(p, "placed")
				Temple.show(p)
				return true, "Taken off its pedestal"
			end
		end
		for i = 1, slots(p) do
			if not p.data.placed[tostring(i)] then
				p.data.placed[tostring(i)] = uid
				S.Data.touch(p, "placed")
				Temple.show(p)
				return true, "On display!"
			end
		end
		return false, "Your temple is full. Expand it, or take a god down."
	end)
	A.on("placeBest", {}, function(p)
		local list = {}
		for uid, e in pairs(p.data.gods) do table.insert(list, { uid = uid, v = Odds.income(e) }) end
		if #list == 0 then return false, "Catch a god first!" end
		table.sort(list, function(a, b) return if a.v == b.v then a.uid < b.uid else a.v > b.v end)
		p.data.placed = {}
		for i = 1, math.min(#list, slots(p)) do p.data.placed[tostring(i)] = list[i].uid end
		if p.data.tut < 2 then p.data.tut = 2 S.Data.touch(p, "tut") end
		S.Data.touch(p, "placed")
		Temple.show(p)
		return true, "Your best gods are on display!"
	end, 0.4)
	A.on("sell", { "ids" }, function(p, ids)
		local sum, n = 0, 0
		for _, uid in ipairs(ids) do
			local e = p.data.gods[uid]
			if e then
				sum += Odds.price(e)
				n += 1
				S.Data.removeGod(p, uid)
			end
		end
		if n == 0 then return false, "Nothing to sell" end
		S.Data.addGlory(p, sum)
		return true, sum
	end, 0.3)
	A.on("expand", {}, function(p)
		local nextLevel = Balance.Bases[p.data.baseLevel + 1]
		if not nextLevel then return false, "Your temple can't grow any further" end
		if not S.Data.spend(p, nextLevel.price) then return false, "Not enough Glory" end
		p.data.baseLevel += 1
		S.Data.touch(p, "baseLevel")
		rebuild(p)
		return true, "Your temple now holds " .. nextLevel.slots .. " gods!"
	end, 0.4)
end
return Temple
