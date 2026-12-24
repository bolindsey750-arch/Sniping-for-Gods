--!nocheck
-- Checks the maths players rely on (odds!) and that every god, zone, quest and shop item is wired up.
local H = require("./harness")
local M, ok = H.M, H.ok
local RS = M.service("ReplicatedStorage")
M.mount(RS, "Shared", "../src/shared")
local r = M.new("ModuleScript") r.Parent = RS
M.sources[r] = "local S=script.Parent.Shared local C=S.Config return {F=require(S.Formulas),N=require(S.NumberFormat),Forge=require(S.GodForge),Map=require(S.Heightmap),L=require(S.BaseLayout),G=require(C.Gods),R=require(C.Rarities),Z=require(C.Zones),Sn=require(C.Snipers),U=require(C.Upgrades),B=require(C.Bases),E=require(C.Economy),Q=require(C.Quests),Ch=require(C.Charms),S=require(C.Seasons),Snd=require(C.Sounds),Bo=require(C.Bosses),Pl=require(C.Places),Lk=require(C.Looks)}"
local x = M.run(r, true)
H.section("Odds")
local seasons = { {}, { "winter" }, { "winter", "christmas" }, { "summer" }, { "halloween" }, { "easter" } }
local sums, pos, better = true, true, true
for _, z in ipairs(x.Z.Order) do for _, luck in ipairs({ 1, 3.7, 50, 900, 1e6 }) do for _, s in ipairs(seasons) do
	local t = 0 for _, o in ipairs(x.F.sightingOdds(z, luck, s)) do t += o.p if o.p <= 0 or o.p > 1 then pos = false end end
	if math.abs(t - 1) > 1e-9 then sums = false end
end end
	local function rare(l) for _, o in ipairs(x.F.sightingOdds(z, l, {})) do if o.rarity == "SECRET" then return o.p end end end
	if not (rare(10) > rare(1) and rare(1000) > rare(10)) then better = false end
end
ok(sums, "odds always add up to exactly 100%") ok(pos, "every listed god can really appear") ok(better, "more luck always means better SECRET odds")
math.randomseed(5)
local want, seen, N = {}, {}, 200000
for _, o in ipairs(x.F.sightingOdds("beach", 2, { "winter" })) do want[o.id] = o.p end
for _ = 1, N do local g = x.F.rollSighting("beach", 2, { "winter" }, math.random()) seen[g] = (seen[g] or 0) + 1 end
local worst = 0 for id, p in pairs(want) do if p > 0.002 then worst = math.max(worst, math.abs((seen[id] or 0) / N - p) / p) end end
ok(worst < 0.08, string.format("200,000 real rolls match the displayed odds (worst off by %.1f%% of its value)", worst * 100))
local bt = 0 for _, p in pairs(x.F.blessingOdds(77)) do bt += p end ok(math.abs(bt - 1) < 1e-9, "blessing odds add up too")
ok(x.N.percent(0.000001236) == "0.0001236%" and x.N.percent(0.5) == "50.00%", "small odds keep 4 significant digits")
ok(x.N.short(999) == "999" and x.N.short(1500) == "1.50K" and x.N.short(2.5e15) == "2.50Qa" and x.N.short(0) == "0", "number formatting")
H.section("No repeats")
do
	local function sums(z, luck, s, near)
		local list, rep = x.F.sightingOdds(z, luck, s, near)
		local by, total = {}, 0
		for _, o in ipairs(list) do by[o.rarity] = (by[o.rarity] or 0) + o.p total += o.p end
		return by, total, list, rep
	end
	local base = sums("frozen", 7, {})
	local by, total, list = sums("frozen", 7, {}, { ullr = true, thor = true, skadi = true })
	local same, shown = math.abs(total - 1) < 1e-9, {}
	for r, p in pairs(base) do if math.abs(p - (by[r] or 0)) > 1e-9 then same = false end end
	for _, o in ipairs(list) do shown[o.id] = o.p end
	ok(same, "gods in view never change the chance of a rarity")
	ok(shown.ullr == nil and shown.skadi == nil and shown.boreas ~= nil, "a god in view is skipped while others of its rarity are free")
	ok(shown.thor ~= nil, "the only god of a rarity can still come up")
	local all = {} for _, id in ipairs(x.G.ByZone.beach.Common) do all[id] = true end
	local _, _, _, rep = sums("beach", 1, {}, all)
	ok(rep > 0.6, "the spawner is told when most rolls would repeat (" .. string.format("%.2f", rep) .. ")")
	local _, t2, l2 = sums("beach", 3, { "winter" }, { frost = true })
	local event = 0 for _, o in ipairs(l2) do if x.G.Info[o.id].season then event += 1 end end
	ok(event == 0 and math.abs(t2 - 1) < 1e-9, "event gods wait while their usual one is in view")
	for _, z in ipairs(x.Z.Order) do
		for _, r in ipairs({ "Common", "Uncommon", "Rare" }) do local n = #(x.G.ByZone[z][r] or {}) ok(n == 0 or n >= 2, z .. " has variety among " .. r .. " gods") end
	end
	local function share(z, r) local b = sums(z, 1, {}) return b[r] or 0 end
	ok(share("olympus", "Uncommon") < 0.6 and share("celestial", "Rare") < 0.9, "later places are not all one rarity at starting luck")
	local rich, plain = sums("celestial", 1, {}), x.R.Info
	ok(math.abs(rich.Mythical - 1 / plain.Mythical.oneIn * (1 - rich.SECRET - rich.Celestial - rich.Divine)) < 1e-9, "zone favor never touches Mythical or rarer odds")
end
H.section("Bosses")
do
	local seen, looks = {}, {}
	for _, z in ipairs(x.Z.Order) do
		local id = x.Bo.ByZone[z]
		local b = x.Bo.Info[id]
		ok(b ~= nil and not seen[id], "zone " .. z .. " has its own boss: " .. tostring(id))
		seen[id] = true
		local place = x.Pl.Info[b.place]
		ok(place and place.zone == z and place.arena ~= nil and place.door ~= nil, id .. " has a lair in its zone")
		ok(b.roam + 3.4 * b.scale * 0.6 < place.arena.r, id .. " fits in its arena")
		ok(x.R.Info[b.rarity].tier >= 4 and #b.strikes >= 2, id .. " looks and fights like a boss")
		local good, model = pcall(x.Forge.build, id, { still = true })
		ok(good and #model:GetChildren() < 200, id .. " builds")
		x.Forge.animate(x.Forge.build(id, { detail = 1 }), 1)
	end
	local listed = false for _, id in ipairs(x.G.Order) do if seen[id] then listed = true end end
	ok(not listed and #x.G.Order == 111, "bosses are not in the collection")
	local clash = false
	for i, a in ipairs(x.Pl.Order) do for j = i + 1, #x.Pl.Order do
		local p, q = x.Pl.Info[a], x.Pl.Info[x.Pl.Order[j]]
		if math.sqrt((p.x - q.x) ^ 2 + (p.z - q.z) ^ 2) < (p.flat or 34) + (q.flat or 34) and math.abs(p.y - q.y) < 60 then clash = a .. " and " .. q.name end
	end end
	ok(not clash, "buildings don't overlap " .. tostring(clash))
end
H.section("Content")
local core, seas, bad = 0, 0, {}
local looks = {}
for _, id in ipairs(x.G.Order) do
	local g = x.G.Info[id]
	if g.season then seas += 1 else core += 1 end
	if not x.R.Info[g.rarity] or not (x.Z.Info[g.zone] or x.S.Info[g.zone]) or #g.lore < 5 then table.insert(bad, id) end
	local sig = require("@lune/serde").encode("json", g.recipe) if looks[sig] then table.insert(bad, id .. " same model as " .. looks[sig]) end looks[sig] = id
	local good, err = pcall(x.Forge.build, id, { still = true }) if not good then table.insert(bad, id .. ": " .. tostring(err)) end
end
local naked, same = {}, {}
for id, look in pairs(x.Lk.Info) do
	if type(look.outfit) ~= "number" then table.insert(naked, id) end
	for _, k in ipairs({ "hat", "hair", "face", "back", "neck", "shoulder", "front", "waist" }) do
		for _, n in ipairs(if type(look[k]) == "table" then look[k] else { look[k] or 1 }) do if type(n) ~= "number" or n % 1 ~= 0 then table.insert(naked, id .. "." .. k) end end
	end
end
for _, id in ipairs(x.G.Order) do
	local look = x.Lk.Info[id]
	if not look then table.insert(naked, id) else
		local sig = require("@lune/serde").encode("json", look) if same[sig] then table.insert(naked, id .. " same look as " .. same[sig]) end same[sig] = id
	end
end
ok(#naked == 0, "every god has its own look " .. table.concat(naked, ", "))
ok(core >= 60, core .. " permanent gods + " .. seas .. " seasonal") ok(#bad == 0, "every god builds and is unique " .. table.concat(bad, ", "))
for _, z in ipairs(x.Z.Order) do ok(x.G.ByZone[z] and x.G.ByZone[z].SECRET and x.Z.Info[z].secret == x.G.ByZone[z].SECRET[1] and x.Q.Relics[z] ~= nil, "zone " .. z .. " has gods, a SECRET and a relic") end
for _, id in ipairs(x.Sn.Order) do ok(x.Snd.shots[id] ~= nil, "sound for " .. id) end
for id, s in pairs(x.S.Info) do ok((not s.sniper or x.Sn.Info[s.sniper]) and (not s.charm or x.Ch.Info[s.charm]) and (not s.decor or x.B.Decor[s.decor]) and #x.G.BySeason[id] > 0, "season " .. id .. " is complete") end
local prev = -1 for _, id in ipairs(x.Sn.Order) do ok(x.Sn.Info[id].price > prev, "price order " .. id) prev = x.Sn.Info[id].price end
for id, u in pairs(x.U.Info) do ok(u.value(5) > u.value(4) and x.F.upgradeCost(id, 5) > x.F.upgradeCost(id, 4) and x.F.upgradeCost(id, u.max - 1) < 1e36, "upgrade " .. id) end
H.section("Dates")
local function on(id, y, m, d) return x.S.isActive(id, os.time({ year = y, month = m, day = d, hour = 12 })) end
ok(on("winter", 2026, 12, 23) and on("christmas", 2026, 12, 23) and on("winter", 2027, 2, 1) and on("christmas", 2027, 1, 2), "winter spans New Year")
ok(not on("winter", 2027, 3, 5) and not on("christmas", 2027, 1, 10) and on("summer", 2027, 7, 4) and on("halloween", 2027, 10, 31) and on("easter", 2027, 4, 1), "other seasons")
ok(x.S.endsAt("winter", os.time({ year = 2026, month = 12, day = 23 })) > os.time({ year = 2027, month = 2, day = 27 }), "winter ends next February")
H.section("Bases")
local spots, clash = {}, false
for plot = 1, 12 do for slot = 1, 65 do local v = x.L.slot(plot, slot).Position for _, w in ipairs(spots) do if (w - v).Magnitude < 8 then clash = true end end table.insert(spots, v) end end
ok(not clash, "780 pedestals, none overlapping")
H.errors("rules")
H.finish()
