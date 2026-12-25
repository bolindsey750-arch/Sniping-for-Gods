--!nocheck
-- How long does the game last? Plays a tireless average hunter and prints when each step is reached.
local H = require("./harness")
local M = H.M
local RS = M.service("ReplicatedStorage")
M.mount(RS, "Shared", "../src/shared")
local r = M.new("ModuleScript")
M.sources[r] = "local S=script.Parent.Shared local C=S.Config return {R=require(S.GodRegistry),O=require(S.Odds),N=require(S.NumberFormat),Z=require(C.Zones),Sn=require(C.Snipers),B=require(C.Balance)}"
r.Parent = RS
local x = M.run(r, true)
local SECONDS_PER_CATCH = 6
local function run(seed)
	math.randomseed(seed)
	local t, glory, own, index = 0, 0, {}, {}
	local rifle, zone, base = 1, 1, 1
	local log = {}
	local function income() table.sort(own, function(a, b) return a > b end) local s = 0 for i = 1, math.min(#own, x.B.Bases[base].slots) do s += own[i] end local _, _, k = x.O.collection(index) return s * k end
	while t < 3600 * 60 and not (rifle == 12 and zone == 6) do
		local s = x.Sn.Info[x.Sn.Order[rifle]]
		local at = 1 for i = 1, zone do if x.Z.Info[x.Z.Order[i]].distance + 20 <= s.range then at = i end end
		local id = x.R.pick(x.Z.Order[at], math.random())
		local _, luck = x.O.collection(index)
		local _, size, variant = x.O.roll(s.luck * luck, math.random(), math.random(), math.random())
		index[id] = { n = 1 }
		local inc = x.O.income({ g = id, s = size, v = variant })
		table.insert(own, inc) if #own > 60 then income() glory += own[#own] * x.B.SellSeconds own[#own] = nil end
		t += SECONDS_PER_CATCH glory += income() * SECONDS_PER_CATCH
		local n = x.Sn.Info[x.Sn.Order[rifle + 1] or ""]
		local z = x.Z.Info[x.Z.Order[zone + 1] or ""]
		local b = x.B.Bases[base + 1]
		local options = {}
		if n then table.insert(options, { n.price, function() rifle += 1 table.insert(log, { t, n.name }) end }) end
		if z then table.insert(options, { z.price, function() zone += 1 table.insert(log, { t, "ZONE " .. z.name }) end }) end
		if b then table.insert(options, { b.price, function() base += 1 table.insert(log, { t, "temple " .. b.slots }) end }) end
		table.sort(options, function(p, q) return p[1] < q[1] end)
		if options[1] and glory >= options[1][1] then glory -= options[1][1] options[1][2]() end
	end
	return log, income()
end
local log, inc = run(tonumber(require("@lune/process").args[1]) or 1)
for _, l in ipairs(log) do print(string.format("%7.1f min  %s", l[1] / 60, l[2])) end
print("income at the end", x.N.short(inc) .. "/s")
