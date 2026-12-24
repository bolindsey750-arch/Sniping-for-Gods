--!nocheck
local H = require("./harness")
local M, ok = H.M, H.ok
local V3 = require("@lune/roblox").Vector3
local CF = require("@lune/roblox").CFrame

H.section("Boot")
local S = H.boot()
H.errors("boot")
ok(M.game.ReplicatedStorage:GetAttribute("ServerReady") == true, "server reaches ready")
ok(#M.game.Workspace.Bases:GetChildren() == 12, "12 plots exist")

H.section("Join and first captures")
local kai = H.join("Kai", 101)
local p = S.Data.get(kai)
ok(p and p.ready, "player loads")
ok(p.plot == 1, "gets a plot")
ok(kai.Character:FindFirstChildOfClass("Tool") ~= nil, "holds a sniper")
local good, hello = H.act(kai, "hello")
ok(good and hello.state.glory == 0 and hello.admin == true, "hello returns state")
ok(hello.state.receipts == nil and hello.state.trades == nil, "private save fields are not sent")
M.advance(3)
local function first(q) for _, s in pairs(q.sights) do return s end end
local s = first(p)
ok(s ~= nil, "a god appears")
ok(s and (s.god == "pan" or s.god == "flora"), "first sighting is scripted")
do
	local seen, twice = {}, false
	for _, x in pairs(p.sights) do if seen[x.god] then twice = true end seen[x.god] = true end
	ok(seen.pan and not twice, "a new player's first two gods are different")
end
local guard = 0
while p.data.stat.captures < 5 and guard < 600 do
	guard += 1
	local x = first(p)
	if x then H.shoot(kai, x, if guard % 2 == 0 then "halo" else nil) end
	M.advance(1.2, 0.1)
end
ok(p.data.stat.captures >= 5, "captures work (" .. p.data.stat.captures .. " in " .. guard .. " tries)")
ok(p.data.glory > 50, "captures pay Glory")
ok(p.data.index.pan == 1, "index records gods")
ok(p.data.tut >= 2, "tutorial advances")
H.errors("captures")

H.section("Shot validation")
p.fire = 0
M.advance(3)
local x = first(p)
local root = kai.Character.HumanoidRootPart
local now = S.Sightings.now()
local pos = S.Sightings.position(x, now)
local dir = (pos - root.Position).Unit
local function why(o, d, t) return (S.Capture.check(p, x, o, d, t or now, now)) end
ok(why(root.Position, dir) == nil, "honest shot accepted")
ok(why(root.Position + V3.new(60, 0, 0), dir) == "origin", "shot from far away rejected")
ok(why(root.Position, -dir) == "miss", "shot in the wrong direction rejected")
ok(why(root.Position, dir * 5) == "direction", "fake direction rejected")
ok(why(root.Position, dir, now - 5) == "time", "old timestamp rejected")
ok(why(root.Position, dir, now + 5) == "time", "future timestamp rejected")
M.raycast = function() return { Position = root.Position + dir * 5 } end
ok(why(root.Position, dir) == "wall", "shot through a wall rejected")
M.raycast = nil
local far = table.clone(x) far.anchor = pos + dir * 5000 far.style = "drift"
local farPos = S.Sightings.position(far, now)
ok((S.Capture.check(p, far, root.Position, (farPos - root.Position).Unit, now, now)) == "range", "shot past sniper range rejected")
S.Capture.Rejects = {}
for _ = 1, 20 do S.Capture.shoot(kai, -1, root.Position, dir, now) end
ok((S.Capture.Rejects.rate or 0) >= 18, "rapid fire rejected")
S.Capture.shoot(kai, "x", root.Position, dir, now)
S.Capture.shoot(kai, x.id, root.Position, dir, 0 / 0)
S.Capture.shoot(kai, x.id, V3.new(0 / 0, 0, 0), dir, now)
S.Capture.shoot(kai, x.id, nil, nil, nil)
H.errors("shot validation")

H.section("Requests are validated")
ok(H.act(kai, "nope") == false, "unknown request refused")
ok(H.act(kai, "upgrade", "luck", 0 / 0) == false, "NaN refused")
ok(H.act(kai, "upgrade", { 1 }, 1) == false, "wrong type refused")
ok(H.act(kai, "upgrade", "luck", 5) == false, "odd amount refused")
ok(H.act(kai, "buySniper", "infinity") == false, "can't skip to the best sniper")
ok(H.act(kai, "buyZone", "celestial") == false, "can't skip zones")
ok(H.act(kai, "travel", "olympus") == false, "can't travel to a locked zone")
ok(H.act(kai, "equipSkin", "galaxy") == false, "can't wear unowned skins")
ok(H.act(kai, "place", "fakeuid") == false, "can't place a god you don't own")
ok(H.act(kai, "setting", "__index", true) == false, "bad setting refused")
ok(H.act(kai, "treasure", 1) == false, "treasure needs you to be there")
ok(H.act(kai, "relic", "beach") == false, "relic needs you to be there")
H.errors("requests")

H.section("Economy")
p.data.glory = 1e9
local before = S.Data.stats(p).luck
ok(H.act(kai, "upgrade", "luck", 10), "buy 10 luck")
ok(p.data.upgrades.luck == 10 and S.Data.stats(p).luck > before, "luck goes up")
for _, id in ipairs({ "power", "glory", "passive", "bind", "speed", "crit", "range", "walk" }) do ok(H.act(kai, "upgrade", id, 1), "buy " .. id) end
ok(kai.Character.Humanoid.WalkSpeed == 19, "walk speed applied")
ok(H.act(kai, "upgrade", "walk", 0), "buy max") ok(H.act(kai, "upgrade", "walk", 1) == false or p.data.upgrades.walk <= 20, "max level respected")
ok(H.act(kai, "buySniper", "basic") and H.act(kai, "buySniper", "military"), "buy snipers in order")
ok(p.data.sniper == "military" and kai.Character:FindFirstChildOfClass("Tool") ~= nil, "new sniper equipped")
ok(H.act(kai, "equipSniper", "wooden") and p.data.sniper == "wooden", "swap back")
H.act(kai, "equipSniper", "military")
ok(H.act(kai, "buyZone", "desert"), "unlock the desert")
ok(H.act(kai, "travel", "desert"), "travel there")
ok((kai.Character.HumanoidRootPart.Position - V3.new(420, 20, 300)).Magnitude < 40, "arrives in the desert")
M.advance(4)
ok(p.zoneNow == "desert", "zone changes")
local allDesert = true
for _, q in pairs(p.sights) do if q.kind == "god" and S.Gods.Info[q.god].zone ~= "desert" and not S.Gods.Info[q.god].season then allDesert = false end end
if not allDesert then for _, q in pairs(p.sights) do print(q.god, q.zone, q.anchor) end end
ok(allDesert, "desert gods appear in the desert")
H.act(kai, "travel", "base")
H.errors("economy")

H.section("Base")
ok(H.act(kai, "placeBest"), "place best")
local n = 0 for _ in pairs(p.data.placed) do n += 1 end
ok(n == 5, "fills the 5 starting slots")
ok(S.Data.income(p) > 0, "gods earn income")
local g0 = p.data.totalGlory M.advance(5) ok(p.data.totalGlory > g0, "income arrives over time")
p.data.glory = 1e12
for lvl, slots in ipairs({ 10, 20, 35, 50 }) do ok(H.act(kai, "upgradeBase") and S.Formulas.slots(p.data, p.passes) == slots, "base level " .. (lvl + 1) .. " = " .. slots .. " slots") end
ok(H.act(kai, "upgradeBase") == false, "base max level")
ok(H.act(kai, "theme", "galaxy") and H.act(kai, "buyDecor", "fountain") and H.act(kai, "setDecor", 1, "fountain"), "theme and decor")
ok(H.act(kai, "setDecor", 1, "portal") == false, "unowned decor refused")
local uid = next(p.data.gods)
local function placedUid() for _, u in pairs(p.data.placed) do return u end end
ok(H.act(kai, "sell", { placedUid() }) == false, "placed gods can't be sold")
H.act(kai, "unplace", placedUid())
local free for u in pairs(p.data.gods) do local isP = false for _, q in pairs(p.data.placed) do if q == u then isP = true end end if not isP then free = u end end
ok(H.act(kai, "lock", free, true) and H.act(kai, "sell", { free }) == false, "locked gods can't be sold")
H.act(kai, "lock", free, false)
ok(H.act(kai, "sell", { free, free }) and p.data.gods[free] == nil, "selling works, and only once")
H.errors("base")

H.section("Rewards, quests, achievements")
ok(H.act(kai, "claimDaily"), "daily reward") ok(H.act(kai, "claimDaily") == false, "only once a day")
ok(H.act(kai, "claimPlay", 6) == false, "playtime gift needs time")
p.data.play.seconds = 4000 ok(H.act(kai, "claimPlay", 1) and H.act(kai, "claimPlay", 1) == false, "playtime gift once")
local q = p.data.quests.daily[1]
ok(#p.data.quests.daily == 3 and #p.data.quests.weekly == 3, "quests assigned")
ok(H.act(kai, "claimQuest", q.id) == false or q.n > 0, "unfinished quest refused")
q.n = 9999 ok(H.act(kai, "claimQuest", q.id) and H.act(kai, "claimQuest", q.id) == false, "quest pays once")
p.data.stat.captures = 12 ok(H.act(kai, "claimAch", "captures") and H.act(kai, "claimAch", "captures") == false, "achievement tier pays once")
H.errors("rewards")

H.section("Ascending")
p.data.glory = 10 ok(H.act(kai, "rebirth") == false, "needs Glory") M.advance(3)
p.data.glory = 1e9
local gods0 = S.Data.godCount(p)
ok(H.act(kai, "rebirth"), "ascends")
ok(p.data.rebirths == 1 and p.data.starsLeft >= 5 and next(p.data.upgrades) == nil and p.data.sniper == "wooden", "resets the right things")
ok(S.Data.godCount(p) == gods0 and p.data.zones.desert, "keeps gods and zones")
ok(H.act(kai, "starUpgrade", "starLuck"), "buy a star perk")
p.data.charms.idol = true ok(H.act(kai, "charm", "idol", true) and #p.data.charmsOn == 1, "equip a charm")
p.data.charms.eagle = true ok(H.act(kai, "charm", "eagle", true) == false, "charm slots respected")
p.data.potions.luck = 1 local l0 = S.Data.stats(p).luck ok(H.act(kai, "potion", "luck") and math.abs(S.Data.stats(p).luck / l0 - 2) < 0.01, "luck potion doubles luck")
ok(H.act(kai, "potion", "luck") == false, "no potion, no boost")
H.errors("ascending")

H.section("Trading")
local mia = H.join("Mia", 202)
local m = S.Data.get(mia)
H.act(mia, "hello")
local ua, ub = S.Data.addGod(p, { id = "zeus", t = 1 }), S.Data.addGod(m, { id = "pan", t = 1 })
ok(H.act(kai, "tradeRequest", 101) == false, "can't trade with yourself") M.advance(1.5)
ok(H.act(kai, "tradeRequest", 202), "request") ok(H.act(mia, "tradeAnswer", 101, true), "accept")
ok(H.act(kai, "tradeOffer", ua, true) and H.act(mia, "tradeOffer", ub, true), "offers")
ok(H.act(kai, "tradeOffer", ub, true) == false, "can't offer someone else's god")
ok(H.act(kai, "sell", { ua }) == false, "offered gods can't be sold")
ok(H.act(mia, "place", ub) == false, "offered gods can't be placed")
ok(H.act(kai, "tradeReady", true) == false, "must wait after a change")
M.advance(2.5)
ok(H.act(kai, "tradeReady", true) and H.act(mia, "tradeReady", true), "both ready")
M.advance(2) ok(p.data.gods[ua] ~= nil, "nothing moves during the countdown")
H.act(mia, "tradeOffer", ub, false) M.advance(8)
ok(p.data.gods[ua] ~= nil and S.Trade.isTrading(p), "changing the offer cancels the countdown (anti-scam)")
H.act(mia, "tradeOffer", ub, true) M.advance(2.5)
H.act(kai, "tradeReady", true) H.act(mia, "tradeReady", true) M.advance(8)
ok(m.data.gods[ua] and p.data.gods[ub] and not p.data.gods[ua] and not m.data.gods[ub], "gods swap")
ok(not S.Trade.isTrading(p), "trade closes")
local ledger = M.raw(M.stores["DataStoreSFG_Trades_v1"]).data
local left = 0 for k, v in pairs(ledger) do if k:sub(1, 2) == "t_" then left += 1 end end
ok(left == 0, "ledger is cleaned up")
H.errors("trading")

H.section("Trade crash safety")
local function setup()
	M.advance(21)
	H.act(kai, "tradeRequest", 202) H.act(mia, "tradeAnswer", 101, true)
	local a, b = S.Data.addGod(p, { id = "hera", t = 1 }), S.Data.addGod(m, { id = "flora", t = 1 })
	S.Data.save(p) S.Data.save(m)
	H.act(kai, "tradeOffer", a, true) H.act(mia, "tradeOffer", b, true) M.advance(2.5)
	H.act(kai, "tradeReady", true) H.act(mia, "tradeReady", true)
	return a, b
end
local a1, b1 = setup()
M.storeDown = true M.advance(8) M.storeDown = false
ok(p.data.gods[a1] and m.data.gods[b1] and not S.Trade.isTrading(p), "store outage cancels cleanly, nobody loses anything")
M.advance(15)
-- crash after the ledger write but before the saves
local a2, b2 = setup()
local realSave = S.Data.save
S.Data.save = function() return false end
M.advance(8)
S.Data.save = realSave
local function reload(id)
	local rec = M.raw(M.stores["DataStoreSFG_Players_v1"]).data["u_" .. id]
	local fake = { userId = id, data = rec.data }
	S.Trade.recover(fake)
	S.Trade.recover(fake)
	return fake.data.gods
end
local ga, gb = reload(101), reload(202)
ok(ga[b2] and not ga[a2] and gb[a2] and not gb[b2], "ledger completes an interrupted trade for both players, once")
H.errors("trade safety")

H.section("Events, seasons, admin")
ok(S.Season.mainId() == nil or type(S.Season.mainId()) == "string", "season evaluated: " .. tostring(S.Season.mainId()))
ok(H.act(kai, "adminSeason", "winter") and S.Season.mainId() == "winter", "admin forces winter")
p.data.tokens.winter = 5000
ok(H.act(kai, "seasonBuy", "sniper") and p.data.snipers.frostbite, "buy winter sniper")
ok(H.act(kai, "seasonBuy", "charm") and H.act(kai, "seasonBuy", "decor_snowman") and H.act(kai, "seasonBuy", "luckPotion"), "buy event items")
ok(H.act(kai, "seasonBuy", "decor_eggs") == false, "wrong-season item refused")
for _, sid in ipairs({ "christmas", "summer", "halloween", "easter", "none", "auto" }) do ok(H.act(kai, "adminSeason", sid), "season " .. sid) end
H.act(kai, "adminSeason", "halloween")
for _, id in ipairs({ "luck10", "massive", "golden", "raining", "meteor", "secrets", "boss" }) do
	ok(H.act(kai, "adminEvent", id, "here"), "event " .. id)
	M.advance(6)
	H.errors("event " .. id)
end
ok(S.Events.multipliers().luck >= 20, "event luck stacks")
local boss for _, s in pairs(S.Sightings.shared()) do if s.boss then boss = s end end
ok(boss ~= nil, "boss appears")
local stars0 = p.data.starsLeft
if boss then
	kai.Character:PivotTo(CF.new(S.Sightings.position(boss, S.Sightings.now()) + V3.new(60, -40, 0)))
	for _ = 1, 300 do
		if not S.Sightings.shared()[boss.id] then break end
		H.shoot(kai, boss) M.advance(1.1, 0.1)
	end
	ok(not S.Sightings.shared()[boss.id], "boss can be beaten")
	ok(p.data.starsLeft > stars0, "boss pays out")
end
ok(H.act(kai, "adminStop"), "stop all") 
do
	local glory, total = p.data.glory, p.data.totalGlory
	ok(H.act(kai, "adminGlory", 2) and p.data.glory >= glory + 1e9, "Studio admin can add test Glory")
	ok(p.data.totalGlory < total + 1e9, "test Glory doesn't count toward lifetime Glory")
	glory = p.data.glory
	for i, id in ipairs(S.BossCfg.Order) do
		ok(H.act(kai, "adminLair", i) and (kai.Character.HumanoidRootPart.Position - S.Bosses.lairs[id].door.Position).Magnitude < 3 and p.data.zones[S.BossCfg.Info[id].zone], "Studio admin can go to " .. id)
	end
	ok(H.act(kai, "adminLair", 7) == false, "unknown lair refused")
	kai.Character:PivotTo(CF.new(0, 30, 700))
	for _, bad in ipairs({ 0, 99, -1 }) do ok(H.act(kai, "adminGlory", bad) == false, "unknown test amount refused: " .. bad) end
	ok(p.data.glory < glory + 1e5, "refused amounts give nothing")
end

H.section("Variety and luck")
do
	H.act(kai, "adminSeason", "none")
	p.data.zones.frozen = true
	local keep = p.data.upgrades
	H.act(kai, "travel", "frozen")
	p.fire = 0
	local dup, most, known, total = 0, 0, {}, 0
	for _ = 1, 160 do
		M.advance(0.5, 0.25)
		local seen, n = {}, 0
		for _, s in pairs(p.sights) do if s.god then n += 1 seen[s.god] = (seen[s.god] or 0) + 1 end end
		for id, s in pairs(p.sights) do if s.god and not known[id] then known[id] = true total += 1 if seen[s.god] > 1 then dup += 1 end end end
		most = math.max(most, n)
	end
	ok(most >= 5, "plenty of gods on screen (" .. most .. ")") print("  repeats", dup, "of", total, "most on screen", most)
	ok(dup / total < 0.1, "the same god is rarely there twice (" .. dup .. " of " .. total .. " sightings)")
	-- a big jump in luck re-rolls the gods nobody has touched
	local touched, before = nil, {}
	for id, s in pairs(p.sights) do if s.god then if not touched then touched = id s.left = s.max * 0.5 else before[id] = true end end end
	p.data.upgrades = table.clone(keep) p.data.upgrades.luck = (keep.luck or 0) + 60 S.Data.touch(p, "upgrades")
	M.advance(0.6, 0.1)
	local left = 0 for id in pairs(before) do if p.sights[id] then left += 1 end end
	ok(next(before) ~= nil and left == 0, "a jump in luck brings new gods right away")
	ok(p.sights[touched] ~= nil, "but a god you already hit stays")
	p.data.upgrades = keep
	H.errors("variety")
end

H.section("Zone bosses")
do
	local B = S.Bosses
	local snap = B.snapshot()
	local zones = 0 for _, b in pairs(snap) do zones += 1 if b.state ~= "asleep" then zones = -99 end end
	ok(zones == 6, "six bosses, all asleep")
	for _, z in ipairs({ "desert", "underworld", "olympus", "celestial" }) do p.data.zones[z] = true end
	local hum = kai.Character:FindFirstChildOfClass("Humanoid")
	local CFGB = S.BossCfg
	p.data.sniper = "wooden"
	for _, id in ipairs(CFGB.Order) do
		local lair = B.lairs[id]
		kai.Character:PivotTo(CF.new(lair.center + V3.new(0, 3, lair.radius - 6)))
		M.advance(1) ok(lair.state == "asleep", id .. " doesn't wake at once")
		M.advance(2) ok(lair.state == "awake" and lair.boss.god == id, id .. " wakes when you step inside")
		local boss = lair.boss
		ok(boss.max == CFGB.HitsBase, id .. " is sized for one player")
		M.advance(4)
		local mine = 0 for _, s in pairs(p.sights) do if s.t0 > boss.t0 + 0.5 then mine += 1 end end
		ok(mine == 0, "normal gods stay away during the fight with " .. id)
		-- stay near the ground of the arena: the boss must be reachable and inside it
		local far = 0 for k = 0, 60 do local at = S.Sightings.position(boss, boss.t0 + k) - lair.center far = math.max(far, V3.new(at.X, 0, at.Z).Magnitude) end
		ok(far < lair.radius, id .. " never leaves its arena")
		local star, win = p.data.starsLeft, p.data.stat.bosses
		for _ = 1, 200 do
			if lair.state ~= "awake" then break end
			hum.Health = 100
			kai.Character:PivotTo(CF.new(lair.center + V3.new(0, 3, lair.radius - 6)))
			H.shoot(kai, boss, "halo") M.advance(1.3, 0.1)
		end
		ok(lair.state == "resting" and p.data.stat.bosses == win + 1 and p.data.bosses[id] == 1, id .. " can be beaten")
		ok(p.data.starsLeft == star + CFGB.FirstReward.stars, "first win of the day pays stars")
		ok(p.data.index[id] == nil and p.data.gods[id] == nil, "bosses are never added to the collection")
	end
	-- resting, then back, and the second win of the day pays less
	local lair = B.lairs.kraken
	M.advance(CFGB.RestAfterWin + 2, 0.5)
	kai.Character:PivotTo(CF.new(lair.center + V3.new(0, 3, 0)))
	M.advance(4)
	ok(lair.state == "awake", "the boss comes back after its rest")
	local boss, star = lair.boss, p.data.starsLeft
	-- a helper makes it tougher once
	local mia2 = M.addPlayer("Zoe", 505) M.advance(1) M.makeCharacter(mia2) M.advance(1)
	mia2.Character:PivotTo(CF.new(lair.center + V3.new(8, 3, 8)))
	M.advance(1.5)
	local max0 = boss.max
	H.shoot(mia2, boss) M.advance(1.5) H.shoot(mia2, boss) M.advance(0.2)
	ok(boss.max == max0 + CFGB.HitsPerExtra, "each helper adds hits once (" .. max0 .. " to " .. boss.max .. ")")
	mia2.Character:PivotTo(CF.new(0, 30, 0))
	-- strikes
	local shape = { circles = { { 0, 10, 0, 5 } }, strips = { { 100, 10, 0, math.rad(90), 4, 20 } }, safe = {}, center = V3.new(0, 10, 0), radius = 20 }
	ok(B.isHit(shape, V3.new(3, 13, 0)) and not B.isHit(shape, V3.new(6, 13, 0)), "circles hit inside only")
	ok(B.isHit(shape, V3.new(109, 13, 1)) and not B.isHit(shape, V3.new(100, 13, 9)), "strips hit along their length only")
	ok(not B.isHit(shape, V3.new(0, 40, 0)), "a floor strike can't hit somebody high above")
	local storm = { all = true, circles = {}, strips = {}, safe = { { 5, 10, 0, 4 } }, center = V3.new(0, 10, 0), radius = 20 }
	ok(B.isHit(storm, V3.new(-5, 13, 0)) and not B.isHit(storm, V3.new(6, 13, 0)) and not B.isHit(storm, V3.new(30, 13, 0)), "the safe circle is safe")
	-- standing still gets you hit, then knocked out to the door with everything kept
	local g0, low = p.data.gods, 100
	local out = false
	for _ = 1, 200 do
		kai.Character:PivotTo(CF.new(lair.center + V3.new(0, 3, 0)))
		if lair.state ~= "awake" then break end
		M.advance(0.4, 0.1)
		low = math.min(low, hum.Health)
		if (kai.Character.HumanoidRootPart.Position - lair.door.Position).Magnitude < 6 then out = true break end
	end
	ok(low < 100, "strikes hurt") ok(out and hum.Health == 100 and low > 0, "a knock-out never kills: full health, back at the door")
	ok(p.data.gods == g0, "nothing is lost")
	local bad = B.lairs.ammit.door.Position
	ok(H.act(kai, "adminStop") and lair.state == "awake", "stopping events leaves zone bosses alone")
	-- walk away
	kai.Character:PivotTo(CF.new(0, 30, 60)) M.advance(CFGB.EmptySeconds + 2)
	ok(lair.state == "resting" and lair.boss == nil, "an empty lair goes quiet again")
	ok(p.data.starsLeft == star, "no win, no stars")
	M.removePlayer(mia2)
	-- a locked zone stays locked
	p.data.zones.celestial = nil
	local sky = B.lairs.bakunawa
	M.advance(CFGB.RestAfterWin, 0.5)
	kai.Character:PivotTo(CF.new(sky.center + V3.new(0, 3, 0))) M.advance(4)
	ok(sky.state == "asleep", "a boss ignores players who haven't unlocked its zone")
	kai.Character:PivotTo(CF.new(0, 30, 700))
	H.errors("bosses")
end
M.studio = false
local bob = H.join("Bob", 404)
do
	local b = S.Data.get(bob)
	local glory = b.data.glory
	ok(H.act(bob, "adminLair", 1) == false and H.act(kai, "adminLair", 6) == false, "outside Studio, nobody can jump to a lair")
	ok(H.act(bob, "adminGlory", 3) == false and b.data.glory < glory + 1e5, "outside Studio, players get no test Glory")
	glory = p.data.glory
	ok(H.act(kai, "adminGlory", 3) == false and p.data.glory < glory + 1e16, "outside Studio, even an admin gets no test Glory")
end
ok(H.act(bob, "adminEvent", "luck10", "here") == false, "outside Studio, normal players are refused")
ok(H.act(bob, "buyRobux", "VIP") == false, "unset products are off in the live game")
M.studio = true
H.errors("events")

H.section("Robux")
ok(H.act(kai, "buyRobux", "VIP") and p.passes.VIP, "Studio test pass")
S.Store._productById[555] = { key = "Luck15", id = 555, name = "x2 Luck", boost = "luck", seconds = 900, luck = true }
local info = { PlayerId = 101, ProductId = 555, PurchaseId = "r1" }
local b0 = p.data.boosts.luck or 0
local d1 = S.Store.receipt(info) local b1x = p.data.boosts.luck
local d2 = S.Store.receipt(info)
ok(d1.Name == "PurchaseGranted" and d2.Name == "PurchaseGranted" and p.data.boosts.luck == b1x and b1x > b0, "receipt granted exactly once")
M.storeDown = true
info.PurchaseId = "r2"
local d3 M.task.spawn(function() d3 = S.Store.receipt(info) end) M.advance(10) M.storeDown = false
ok(d3 and d3.Name == "NotProcessedYet", "unsaved purchase is not confirmed")
local d4 = S.Store.receipt(info) ok(d4.Name == "PurchaseGranted", "and is confirmed on retry")
ok(S.Store.receipt({ PlayerId = 999, ProductId = 555, PurchaseId = "r3" }).Name == "NotProcessedYet", "absent player waits")
p.canBuyLuck = false ok(H.act(kai, "buyRobux", "Luck15") == false, "luck boosts blocked where restricted")
H.errors("robux")

H.section("Saving")
local glory = p.data.glory
M.removePlayer(kai) M.advance(4)
local rec = M.raw(M.stores["DataStoreSFG_Players_v1"]).data.u_101
ok(rec and rec.lock == nil and rec.data.rebirths == 1, "saves and unlocks on leave")
rec.data.last = rec.data.last - 7200
local kai2 = H.join("Kai", 101)
local p2 = S.Data.get(kai2)
ok(p2.ready and p2.data.rebirths == 1 and S.Data.godCount(p2) > 3, "reloads the same save")
ok(p2.offline and p2.offline.amount > 0, "offline income offered")
ok(H.act(kai2, "claimOffline") and H.act(kai2, "claimOffline") == false, "offline income once")
M.removePlayer(kai2) M.advance(3)
rec.lock = nil
M.raw(M.stores["DataStoreSFG_Players_v1"]).data.u_101.lock = { job = "other-server", t = M.epoch + M.now }
local kai3 = M.addPlayer("Kai", 101) M.advance(20)
ok(not (S.Data.get(kai3) and S.Data.get(kai3).ready), "waits while another server holds the save")
M.raw(M.stores["DataStoreSFG_Players_v1"]).data.u_101.lock = nil M.advance(8)
ok(S.Data.get(kai3) and S.Data.get(kai3).ready, "loads once released")
M.storeDown = true
local zed = M.addPlayer("Zed", 303) M.advance(20) M.storeDown = false
ok(M.kicks and M.kicks[#M.kicks][1] == "Zed", "never plays on a blank save when loading fails")
H.errors("saving")
for i = 1, 14 do M.addPlayer("Bot" .. i, 1000 + i) end M.advance(3)
H.errors("full server")
for _, f in ipairs(M.onClose) do M.task.spawn(f) end M.advance(10)
local locks = 0 for _, v in pairs(M.raw(M.stores["DataStoreSFG_Players_v1"]).data) do if v.lock then locks += 1 end end
ok(locks == 0, "shutdown saves everyone and releases every lock (" .. locks .. " left)")
H.errors("shutdown")
local seen = {} for _, w in ipairs(M.warnings) do if not seen[w] then seen[w] = true print("  warn: " .. w:sub(1, 160)) end end
H.finish()
