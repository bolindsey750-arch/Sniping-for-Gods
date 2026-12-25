--!nocheck
-- Pure rules: the registry, the odds and the balance tables.
local H = require("./harness")
local M, ok = H.M, H.ok
local RS = M.service("ReplicatedStorage")
M.mount(RS, "Shared", "../src/shared")
local r = M.new("ModuleScript")
M.sources[r] = "local S=script.Parent.Shared local C=S.Config return {R=require(S.GodRegistry),O=require(S.Odds),W=require(S.Walk),L=require(S.Layout),F=require(S.GodForge),N=require(S.NumberFormat),SF=require(S.SniperForge),Ra=require(C.Rarities),Z=require(C.Zones),Sn=require(C.Snipers),B=require(C.Balance),P=require(C.People),S=S}"
r.Parent = RS
local x = M.run(r, true)
local function near(a, b, e) return math.abs(a - b) <= (e or 1e-9) end

H.section("God registry")
ok(#x.R.Order == 111, "111 gods walk the Passage (" .. #x.R.Order .. ")")
ok(#x.R.Retired == 6, "6 monsters are kept as models")
local files, used = 0, {}
for _, m in ipairs(x.S.GodModels:GetChildren()) do files += 1 end
ok(files == 117, "one model file per god (" .. files .. ")")
local looks, bad = {}, {}
for id, g in pairs(x.R.Info) do
	if used[g.model] then table.insert(bad, id .. " shares a model") end
	used[g.model] = true
	if not x.Ra.Info[g.rarity] or #g.lore < 5 or #g.name < 2 then table.insert(bad, id) end
	if g.zone ~= "" then
		if not g.look or type(g.look.outfit) ~= "number" then table.insert(bad, id .. " has no character") end
		if not (g.spawn > 0 and g.income > 0) then table.insert(bad, id .. " has no odds or income") end
		local sig = require("@lune/serde").encode("json", g.look)
		if looks[sig] then table.insert(bad, id .. " looks like " .. looks[sig]) end
		looks[sig] = id
	end
	local fine, err = pcall(x.F.build, id, { still = true })
	if not fine then table.insert(bad, id .. ": " .. tostring(err)) end
end
ok(#bad == 0, "every god is complete and unique " .. table.concat(bad, ", "))
for _, z in ipairs(x.Z.Order) do
	local sum, secret = 0, 0
	for _, id in ipairs(x.R.ByZone[z]) do sum += x.R.Info[id].spawn if x.R.Info[id].rarity == "Secret" then secret += 1 end end
	ok(near(sum, 1, 1e-9), z .. ": spawn chances add up to 1")
	ok(secret == 1, z .. " hides one Secret god")
	ok(x.R.pick(z, 0.999999999) ~= nil and x.R.Info[x.R.pick(z, 0)].rarity == "Secret", z .. ": the rarest comes first in the draw")
end
do -- the draw really follows the published chances
	local rng, n, count = Random and Random.new(4) or nil, 200000, {}
	for i = 1, n do local id = x.R.pick("beach", (i - 0.5) / n) count[id] = (count[id] or 0) + 1 end
	local worst = 0
	for _, id in ipairs(x.R.ByZone.beach) do worst = math.max(worst, math.abs((count[id] or 0) / n - x.R.Info[id].spawn)) end
	ok(worst < 2 / n, "drawing matches the published spawn chances")
end

H.section("Odds")
for _, luck in ipairs({ 1, 2.8, 50, 1500, 1e6 }) do
	local a, b, all = 0, 0, 0
	for _, p in ipairs(x.O.sizes(luck)) do a += p end
	for _, p in ipairs(x.O.variants(luck)) do b += p end
	for s = 1, 5 do for v = 1, 5 do all += x.O.shape(s, v, luck) end end
	ok(near(a, 1) and near(b, 1) and near(all, 1), "chances add up to 1 at luck x" .. luck)
end
local t = 0 for _, th in ipairs(x.Ra.Threads) do t += th.chance end
ok(near(t, 1), "threads add up to 1")
ok(x.O.shape(5, 5, 50) > x.O.shape(5, 5, 1), "luck makes the best result likelier")
do -- rolling a grid of random numbers gives back the published chance
	local n, hit, big = 60, 0, 0
	for a = 1, n do for b = 1, n do for c = 1, n do
		local _, s, v = x.O.roll(6, (a - 0.5) / n, (b - 0.5) / n, (c - 0.5) / n)
		if s >= 2 then big += 1 end
		if v >= 2 then hit += 1 end
	end end end
	local ps, pv = 0, 0
	for i = 2, 5 do for j = 1, 5 do ps += x.O.shape(i, j, 6) pv += x.O.shape(j, i, 6) end end
	ok(near(big / n ^ 3, ps, 0.02) and near(hit / n ^ 3, pv, 0.02), string.format("rolls match the odds (size %.3f/%.3f, variant %.3f/%.3f)", big / n ^ 3, ps, hit / n ^ 3, pv))
end
ok(x.O.income({ g = "zeus", s = 5, v = 5 }) > x.O.income({ g = "zeus", s = 1, v = 1 }) * 1000, "Titanic Primordial is worth far more")
for i = 2, #x.Ra.Order do ok(x.Ra.Info[x.Ra.Order[i]].weight < x.Ra.Info[x.Ra.Order[i - 1]].weight and x.Ra.Info[x.Ra.Order[i]].income > x.Ra.Info[x.Ra.Order[i - 1]].income, x.Ra.Order[i] .. " is rarer and better") end

H.section("Aim")
do
	local V = require("@lune/roblox").Vector3
	local w = { id = 1, god = x.R.ByZone.beach[1], zone = "beach", z = 0, t = 0, v = 11 }
	local t = 6
	local pos, head = x.W.position(w, t), x.W.head(w, t)
	local origin = pos + V.new(0, 8, 50)
	local bodyHit, bodyHead = x.W.aim(w, t, origin, (pos - origin).Unit, 0, 0)
	local headHit, onHead = x.W.aim(w, t, origin, (head - origin).Unit, 0, 0)
	local side = pos + V.new(x.B.BodyRadius * x.W.scale(w) + 2.5, 0, 0)
	local sideHit = x.W.aim(w, t, origin, (side - origin).Unit, 0, 0)
	ok(bodyHit and not bodyHead, "a shot through the body catches the god")
	ok(headHit and onHead, "a shot through the head is a head shot")
	ok(not sideHit, "a shot beside the body misses")
	ok(x.W.segmentMiss(origin, (pos - origin).Unit, pos + V.new(0, -2, 0), pos + V.new(0, 2, 0)) < 0.05, "a ray through a body segment has almost no miss")
end

H.section("Progression")
for i, id in ipairs(x.Sn.Order) do
	local s, before = x.Sn.Info[id], x.Sn.Info[x.Sn.Order[i - 1]]
	if before then ok(s.price > before.price and s.range > before.range and s.luck > before.luck, s.name .. " is an upgrade") end
	ok(pcall(x.SF.build, id, nil, true), s.name .. " builds")
end
local last = x.Z.Info.celestial
ok(x.Sn.Info.infinity.range >= last.distance + x.Z.Lanes + 60, "the best rifle reaches every zone")
ok(x.Sn.Info.wooden.range >= x.Z.Info.beach.distance + x.Z.Lanes + 20, "the first rifle reaches the first zone")
for i, z in ipairs(x.Z.Order) do
	local info, reach = x.Z.Info[z], nil
	for _, id in ipairs(x.Sn.Order) do if not reach and x.Sn.Info[id].range >= info.distance + x.Z.Lanes + 20 then reach = x.Sn.Info[id] end end
	ok(reach ~= nil and (i == 1 or reach.price <= info.price * 3), z .. " can be reached around the time it opens (" .. tostring(reach and reach.name) .. ")")
end
do
	local seen = {}
	for plot = 1, x.B.Plots do for slot = 1, x.B.Bases[#x.B.Bases].slots do
		local p = x.L.slot(plot, slot).Position
		for _, q in ipairs(seen) do if (p - q).Magnitude < 5 then ok(false, "pedestals overlap") end end
		table.insert(seen, p)
	end end
	local f = x.L.plot(1).LookVector ok(f.X > 0.9, "left temples face the avenue") ok(x.L.plot(2).LookVector.X < -0.9, "right temples face the avenue")
end
H.errors("rules")
H.finish()
