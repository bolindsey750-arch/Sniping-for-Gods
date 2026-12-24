--!nocheck
-- The real server in the simulated engine: spawning, shots, rewards, economy, cheating, saving.
local H = require("./harness")
local M, ok, act = H.M, H.ok, H.act
local rbx = require("@lune/roblox")
local V = rbx.Vector3.new
H.section("Boot")
local S = H.boot()
H.errors("boot")
local a = H.join("Ada", 101)
local p = S.Data.get(a)
ok(p and p.ready, "player loads")
a.Character:PivotTo(rbx.CFrame.new(0, 42, 4))
M.advance(6)
local n = 0 for _ in pairs(S.Hunt.walkers) do n += 1 end
ok(n >= 4 and n <= S.Balance.MaxWalkers, n .. " gods are crossing, under the cap")
ok(a.Character:FindFirstChildOfClass("Tool") ~= nil, "a rifle in hand")

local function fresh(zone, god) p.reload, p.nextCatch = 0, 0 local w = S.Hunt.send(zone, god) M.advance(2.5) return w end
H.section("Shots")
local w = fresh("beach", "pan")
ok(H.shoot(a, w) == "hit", "a body shot catches the god")
ok(p.data.index.pan and p.data.index.pan.n == 1 and S.Data.godCount(p) == 1, "it lands in the collection and the index")
local e for _, g in pairs(p.data.gods) do e = g end
ok(math.abs(e.o * S.Odds.of("pan", e.s, e.v, 1) - 1) < 1e-6, "the stored odds are the true odds")
p.reload = 0 ok(H.shoot(a, w) == "gone", "the same god can't be caught twice")
w = fresh("beach", "flora")
ok(H.shoot(a, w, nil, V(0, 40, 0)) == "miss", "a miss is a miss")
ok(H.shoot(a, w) == "reload", "no shooting while reloading")
p.reload = 0 ok(H.shoot(a, w, "head") == "hit" and p.data.stat.heads == 1, "head shots are recognised")
w = fresh("desert", "bes") ok(H.shoot(a, w) == "locked", "locked zones are safe")
p.data.zones.desert = true
w = fresh("desert", "bes") ok(H.shoot(a, w) == "range", "the first rifle can't reach the desert")
p.data.sniper = "military" w = fresh("desert", "bes") ok(H.shoot(a, w) == "hit", "a better rifle can")
p.data.sniper = "wooden"
H.section("Cheating")
w = fresh("beach", "pan")
local far = V(0, 42, -120)
ok(S.Hunt.shoot(a, w.id, far, V(0, 0, -1), S.Hunt.now()) == "origin", "shots start at the player")
ok(S.Hunt.shoot(a, w.id, a.Character.HumanoidRootPart.Position, V(0, 0, -3), S.Hunt.now()) == "bad", "directions are unit vectors")
for _, junk in ipairs({ { "x" }, { 1, 2, 3, 4 }, { w.id, V(0 / 0, 0, 0), V(0, 0, 1), 1 }, {} }) do p.reload = 0 S.Hunt.shoot(a, table.unpack(junk)) end
p.reload = 0
local o = a.Character.HumanoidRootPart.Position
ok(S.Hunt.shoot(a, w.id, o, (S.Walk.position(w, w.t + 11.5) - o).Unit, S.Hunt.now() + 9) == "miss", "nobody shoots into the future")
for _, t in ipairs({ { "buySniper", "infinity" }, { "buySniper", "nope" }, { "unlockZone", "celestial" }, { "expand" }, { "sell", { "abc" } }, { "adminNope" }, { "place", "zzz" }, { "setting", "sfx", 0, 5 } }) do
	ok(act(a, table.unpack(t)) == false, "refused: " .. t[1])
end
H.errors("cheating")

H.section("Economy")
local g0 = p.data.glory
ok(act(a, "placeBest"), "gods go on display") M.advance(3)
ok(p.data.glory > g0 and S.Data.income(p) > 0, "they earn Glory")
p.data.glory = 1e6
ok(act(a, "buySniper", "basic") and p.data.sniper == "basic" and p.data.glory < 1e6, "buying a rifle equips it")
ok(act(a, "buySniper", "golden") == false, "rifles are bought in order")
ok(act(a, "equipSniper", "wooden") and p.data.sniper == "wooden", "owned rifles can be swapped")
ok(act(a, "unlockZone", "frozen") and p.data.zones.frozen, "a zone opens")
ok(act(a, "expand") and p.data.baseLevel == 2, "the temple grows")
local uid for k in pairs(p.data.gods) do uid = k end
local before, worth = p.data.glory, S.Odds.price(p.data.gods[uid])
local sold, sum = act(a, "sell", { uid, uid })
ok(sold and sum == worth and p.data.gods[uid] == nil, "selling pays once") M.advance(0.5)
local still = false for _, u in pairs(p.data.placed) do if u == uid then still = true end end ok(not still, "sold gods leave the temple")
ok(act(a, "go", "temple") and act(a, "setting", "keep", 3) and p.data.settings.keep == 3, "travel and settings")
a.Character:PivotTo(rbx.CFrame.new(0, 42, 4))
p.testLuck = 0.000001 -- plain results only
local had = S.Data.godCount(p) p.data.index.galene = { n = 1, best = 1, s = 1, v = 1 }
w = fresh("beach", "galene") H.shoot(a, w) ok(S.Data.godCount(p) == had, "plain duplicates can be sold automatically")
p.testLuck = nil p.data.settings.keep = 1

H.section("Rare finds and other players")
local b = H.join("Bo", 102) local q = S.Data.get(b) b.Character:PivotTo(rbx.CFrame.new(20, 42, 4))
ok(q.plot ~= p.plot, "everyone gets a temple")
w = fresh("beach", "pontus") M.sent = {}
ok(H.shoot(a, w) == "hit", "a Secret god is caught")
q.reload = 0 ok(H.shoot(b, w) == "hit", "and a friend can still catch the same one")
local feats = 0 for _, m in ipairs(M.sent or {}) do if m.args[1] == "feat" then feats += 1 end end
ok(feats >= 2 and #S.Fame.today >= 1, "the server hears about it")
p.testLuck = 1e5 for _ = 1, 12 do S.Hunt.reward(p, "zeus", true, 700) end p.testLuck = nil
local top = 1 for _, x in pairs(p.data.gods) do top = math.max(top, x.s) end ok(top >= 4, "luck brings giants (size " .. top .. ")")
for i = 1, 210 do S.Data.addGod(p, { g = "pan", s = 1, v = 1, o = 5, t = 0 }) end
w = fresh("beach", "pan") ok(H.shoot(a, w) == "full", "a full collection stops the hunt")
H.errors("rewards")

H.section("Saving")
for u, x in pairs(p.data.gods) do if x.o == 5 then S.Data.removeGod(p, u) end end
local gods, glory, best = S.Data.godCount(p), p.data.glory, p.data.stat.best
M.removePlayer(a) M.advance(6)
M.epoch += 7200
local a2 = H.join("Ada", 101) M.advance(2) local p2 = S.Data.get(a2)
ok(p2 and S.Data.godCount(p2) == gods and p2.data.stat.best == best and p2.data.zones.frozen, "everything is still there after rejoining")
ok(p2.data.glory > glory and p2.away ~= nil, "gods earned Glory while their owner was away")
M.advance(60) H.errors("a minute of play")
local live, kept, now = 0, 0, S.Hunt.now()
for _, w in pairs(S.Hunt.walkers) do
	kept += 1
	if now <= w.t + S.Walk.seconds(w) then live += 1 end
end
ok(live <= S.Balance.MaxWalkers and kept < 30, "old gods are forgotten and the hall stays under the cap (" .. live .. " walking)")
H.finish()
