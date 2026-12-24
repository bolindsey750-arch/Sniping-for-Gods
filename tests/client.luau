--!nocheck
-- Runs the real client against the real server: HUD, every panel, shooting, reveals, trading, touch.
local process = require("@lune/process")
local fs, serde = require("@lune/fs"), require("@lune/serde")
local H = require("./harness")
local M, ok = H.M, H.ok
local rbx = require("@lune/roblox")
local SHOTS = process.args[1] == "dump"
local TOUCH = process.args[2] == "touch"
M.offline = TOUCH -- the phone run also proves that the game works when Roblox characters cannot be loaded
if TOUCH then M.viewport = rbx.Vector2.new(844, 390) end
M.raw(M.service("UserInputService")).props.TouchEnabled = TOUCH
M.raw(M.service("UserInputService")).props.MouseEnabled = not TOUCH
M.epoch = os.time({ year = 2026, month = 12, day = 23, hour = 18 })
local function dump(name)
	if not SHOTS then return end
	fs.writeDir("out/ui")
	fs.writeFile("out/ui/" .. (if TOUCH then "touch_" else "") .. name .. ".json", serde.encode("json", { w = (M.viewport or { X = 1280 }).X, h = (M.viewport or { Y = 720 }).Y, tree = M.dumpGui(M.localPlayer.PlayerGui.Interface) }))
end
H.section("Boot")
local S = H.boot()
H.errors("server boot")
local me = M.addPlayer("Kai", 101, true)
local screen = M.new("ScreenGui") screen.Name = "Interface" screen.Parent = me.PlayerGui
M.mount(screen, "UI", "../src/gui")
M.mount(me.PlayerScripts, "Client", "../src/client")
M.advance(1)
M.makeCharacter(me)
local cam = M.game.Workspace.CurrentCamera
local function look(at)
	local from = me.Character.HumanoidRootPart.Position + rbx.Vector3.new(0, 4, 0)
	M.raw(cam).props.CFrame = rbx.CFrame.new(from, at or (from + rbx.Vector3.new(0, 0.1, -1)))
end
look()
M.task.spawn(function() M.run(me.PlayerScripts.Client.Main, false) end)
M.advance(5)
H.errors("client boot")
local p = S.Data.get(me)
ok(screen:FindFirstChild("Hud") ~= nil, "HUD is built")
ok(screen:FindFirstChild("Tutorial") ~= nil, "tutorial shows for a new player")
ok(screen:FindFirstChild("Loading") == nil, "loading screen goes away")
dump("hud_new")

-- reach client modules
local probe = M.new("ModuleScript")
M.sources[probe] = "local C=game.Players.LocalPlayer.PlayerScripts.Client.Controllers local U=game.Players.LocalPlayer.PlayerGui.Interface.UI return {State=require(C.State),GodView=require(C.GodView),Sniper=require(C.Sniper),Panels=require(U.Panels),BaseView=require(C.BaseView)}"
probe.Parent = me.PlayerScripts
local G = M.run(probe, false)

H.section("Shooting through the real client")
local fired = 0
while p.data.stat.captures < 6 and fired < 400 do
	local target
	for _, v in pairs(G.GodView.views) do target = target or v end
	if target then
		look(S.Sightings.position(target.s, S.Sightings.now()) + (if fired % 2 == 0 then S.GodPath.HaloOffset * target.s.scale else rbx.Vector3.zero))
		G.Sniper.fire()
		fired += 1
	end
	M.advance(1.15, 0.05)
end
H.errors("shooting")
ok(p.data.stat.captures >= 6, "client shots are accepted (" .. fired .. " shots, " .. p.data.stat.captures .. " captures, " .. p.data.stat.halos .. " halos)")
ok(p.data.stat.halos > 0, "client can land halo shots")
print("  rejected:", serde.encode("json", S.Capture.Rejects))
look() M.advance(0.3) dump("hud_play")
G.Sniper.setScope(true) M.advance(0.5) dump("scope") G.Sniper.setScope(false) M.advance(0.5)
H.errors("scope")
do
	local uis = M.service("UserInputService")
	uis.MouseBehavior = rbx.Enum.MouseBehavior.LockCenter -- what Roblox's camera leaves behind after the scope
	M.advance(0.2)
	H.ok(uis.MouseBehavior ~= rbx.Enum.MouseBehavior.LockCenter, "pointer is free again after scoping")
	-- a menu must never end up behind the scope, because the scope locks the pointer
	local first = rbx.Enum.CameraMode.LockFirstPerson
	G.Sniper.setScope(true) M.advance(0.3)
	H.ok(G.Sniper.scoped and me.CameraMode == first, "the scope opens when no menu is open")
	G.Panels.open("Shop") M.advance(0.5)
	H.ok(not G.Sniper.scoped and me.CameraMode ~= first, "opening a menu closes the scope")
	G.Sniper.toggleScope() M.advance(0.3)
	H.ok(not G.Sniper.scoped and me.CameraMode ~= first, "the scope stays closed while a menu is open")
	G.Panels.close() M.advance(0.5)
	G.Sniper.toggleScope() M.advance(0.3)
	H.ok(G.Sniper.scoped, "the scope works again after the menu closes")
	G.Sniper.setScope(false) M.advance(0.5)
	H.errors("scope and menus")
end

H.section("Panels")
do
	-- Roblox's font has no fancy cross, so the close button showed up blank
	G.Panels.open("Shop") M.advance(0.5)
	local found = false
	for _, d in ipairs(me.PlayerGui.Interface:GetDescendants()) do
		if d.Name == "Words" and d.Text == "X" then found = true end
	end
	H.ok(found, "windows have a readable close button")
	G.Panels.close() M.advance(0.5)
end
p.data.tut = 5 S.Data.touch(p, "tut")
p.data.glory = 38500 p.data.starsLeft = 14 p.data.rebirths = 1 p.data.totalGlory = 5e6
for i, id in ipairs({ "zeus", "poseidon", "pan", "pan", "flora", "ra", "thor", "anubis", "iris", "hades", "triton", "ebisu", "aphrodite", "bastet", "horus", "kronos" }) do
	S.Data.addGod(p, { id = id, b = ({ nil, "Gilded", nil, nil, nil, "Astral", nil, nil, "Prismatic" })[i], t = i, z = nil })
	p.data.index[id] = (p.data.index[id] or 0) + 1
end
p.data.charms = { clover = true, eagle = true } p.data.charmsOn = { "clover" } p.data.tokens.winter = 480 p.data.upgrades = { luck = 12, power = 9, glory = 4 }
S.Data.touch(p, "glory", "starsLeft", "rebirths", "index", "charms", "charmsOn", "tokens", "upgrades")
H.act(me, "placeBest") M.advance(1)
local tour = { { "Shop" }, { "Gods", "mine" }, { "Gods", "index" }, { "Gods", "charms" }, { "Upgrades" }, { "Quests", "daily" }, { "Quests", "ach" }, { "Rebirth" }, { "Map" }, { "Base" }, { "Trade" }, { "Event" }, { "Odds" }, { "Rewards" }, { "Settings" }, { "Help" }, { "Admin" }, { "Inspect", 101 } }
local function buttons(root, text)
	for _, d in ipairs(root:GetDescendants()) do if d.ClassName == "TextLabel" and d.Name == "Words" and d.Text == text then return d.Parent end end
end
for _, t in ipairs(tour) do
	if G.Panels.current then G.Panels.close() end
	G.Panels.open(t[1], t[2]) M.advance(1.2)
	ok(G.Panels.current == t[1], "panel " .. t[1] .. (if t[2] then " / " .. tostring(t[2]) else ""))
	H.errors("panel " .. t[1])
	dump("panel_" .. t[1] .. (if type(t[2]) == "string" then "_" .. t[2] else ""))
end
for _, x in ipairs({ { "Shop", "🎨 Skins" }, { "Shop", "💖 Robux" }, { "Base", "🎨 Themes" }, { "Base", "🌴 Garden" }, { "Quests", "Weekly" }, { "Quests", "🎉 Event" } }) do
	if G.Panels.current ~= x[1] then G.Panels.open(x[1]) M.advance(0.6) end
	local b = buttons(screen[({ Shop = "🛒 Shop", Base = "🏠 My Base", Quests = "📜 Quests" })[x[1]]], x[2])
	ok(b ~= nil, "tab " .. x[2])
	if b then M.signalOf(b, "Activated"):Fire() M.advance(0.8) end
	H.errors("tab " .. x[2])
	dump("tab_" .. x[1] .. "_" .. #x[2])
end

H.section("Every button does something")
-- press every button in every panel once; nothing may error
p.data.glory = 1e7 S.Data.touch(p, "glory")
local pressed = 0
for _, t in ipairs(tour) do
	if t[1] ~= "Admin" then
		if G.Panels.current ~= t[1] then G.Panels.open(t[1], t[2]) else G.Panels.close() M.advance(0.3) G.Panels.open(t[1], t[2]) end
		M.advance(0.5)
		local frame
		for _, f in ipairs(screen:GetChildren()) do if f:FindFirstChild("Body") and f.Visible then frame = f end end
		if frame then
			for _, d in ipairs(frame.Body:GetDescendants()) do
				if d.ClassName == "TextButton" and d.Parent and M.raw(d).signals.Activated then
					pressed += 1
					M.signalOf(d, "Activated"):Fire()
					M.advance(0.1, 0.05)
					if not G.Panels.current then G.Panels.open(t[1], t[2]) end
				end
			end
		end
		M.advance(1.2)
		H.errors("buttons in " .. t[1])
	end
end
for _, d in ipairs(screen.Hud:GetDescendants()) do
	if d.ClassName == "TextButton" and M.raw(d).signals.Activated then pressed += 1 M.signalOf(d, "Activated"):Fire() M.advance(0.4) end
end
H.errors("hud buttons")
local dead = {}
for _, d in ipairs(screen:GetDescendants()) do
	if d.ClassName == "TextButton" then local s = M.raw(d).signals if not (s.Activated and #s.Activated.list > 0) and not (s.InputBegan and #s.InputBegan.list > 0) then table.insert(dead, d:GetFullName()) end end
end
ok(#dead == 0, "no dead buttons" .. (if #dead > 0 then ": " .. table.concat(dead, ", ") else "")) print("  pressed " .. pressed .. " buttons")
if G.Panels.current then G.Panels.close() end M.advance(1)

for k in pairs(p.data.settings) do p.data.settings[k] = k ~= "low" end S.Data.touch(p, "settings") M.advance(1)
do
	G.Panels.open("Admin") M.advance(0.5)
	local before = p.data.glory
	for _, d in ipairs(screen:GetDescendants()) do
		if d.Name == "Words" and string.find(d.Text, "+1.00B", 1, true) then M.signalOf(d:FindFirstAncestorWhichIsA("TextButton"), "Activated"):Fire() M.advance(1) break end
	end
	ok(p.data.glory >= before + 1e9, "the Give Glory button works")
	G.Panels.close() M.advance(0.5)
	H.errors("give glory")
end
H.section("Reveals and announcements")
local Net = S.Net
for _, g in ipairs({ { "poseidon", "Gilded" }, { "zeus", "None" }, { "kronos", "Astral" } }) do
	Net.Event:FireClient(me, "captured", { sid = 1, god = g[1], blessing = g[2], new = true, reward = 123456, odds = 1 / 15000, dist = 200, streak = 3 })
	M.advance(if g[1] == "poseidon" then 1 elseif g[1] == "kronos" then 3.4 else 2.4) dump("reveal_" .. g[1]) M.advance(9)
	H.errors("reveal " .. g[1])
end
Net.Event:FireClient(me, "captured", { sid = 1, god = "iris", blessing = "None", new = true, reward = 40, odds = 0.05, dist = 100, streak = 3 })
Net.Event:FireClient(me, "captured", { sid = 1, god = "njord", blessing = "Gilded", new = false, reward = 220, odds = 0.02, dist = 100, streak = 3 })
H.act(me, "adminEvent", "golden", "here") M.advance(1.2) dump("event") M.advance(3) 
Net.Event:FireClient(me, "announce", { kind = "spawn", god = "zeus", rarity = "Divine", by = "Kai" }) M.advance(1) dump("announce") M.advance(5)
for _, id in ipairs({ "meteor", "raining", "secrets", "boss" }) do H.act(me, "adminEvent", id, "here") M.advance(5) H.errors("client event " .. id) end
H.act(me, "adminStop") M.advance(6)
for _, s in ipairs({ "summer", "halloween", "easter", "none", "auto" }) do H.act(me, "adminSeason", s) M.advance(2) H.errors("client season " .. s) end

H.section("Trading window")
local mia = H.join("Mia", 202) H.act(mia, "hello")
local m = S.Data.get(mia) local mg = S.Data.addGod(m, { id = "athena", t = 1 }) S.Data.addGod(m, { id = "hera", t = 1 })
ok(H.act(mia, "tradeRequest", 101), "Mia asks") M.advance(0.5)
ok(screen:FindFirstChild("TradeAsk") ~= nil, "request pops up") dump("tradeask")
M.signalOf(buttons(screen.TradeAsk, "Accept"), "Activated"):Fire() M.advance(1)
ok(G.Panels.current == "TradeWindow", "trade window opens")
H.act(mia, "tradeOffer", mg, true) local give for uid, e in pairs(p.data.gods) do if e.id == "zeus" then give = uid end end
if give then H.act(me, "tradeOffer", give, true) end M.advance(2.6) dump("trade")
H.act(mia, "tradeReady", true) H.act(me, "tradeReady", true) M.advance(8)
ok(p.data.gods[mg] ~= nil and G.State.data.gods[mg] ~= nil, "god arrives on the client too") ok(G.Panels.current ~= "TradeWindow", "window closes")
H.errors("trade window")

H.section("Travel, bases, relics")
p.data.zones = { beach = true, desert = true, frozen = true, underworld = true, olympus = true, celestial = true } S.Data.touch(p, "zones")
for _, z in ipairs({ "desert", "frozen", "underworld", "olympus", "celestial", "base", "plaza", "beach" }) do H.act(me, "travel", z) look() M.advance(3) H.errors("travel " .. z) end
H.act(me, "travel", "base") look() H.act(me, "placeBest") M.advance(6)
local shown = #M.game.Workspace.BaseGods:GetChildren() ok(shown > 3, "gods stand in the base (" .. shown .. ")") H.errors("base view")
if SHOTS and not TOUCH then
	local parts = M.dumpParts(M.game.Workspace.Bases) for _, x in ipairs(M.dumpParts(M.game.Workspace.BaseGods)) do table.insert(parts, x) end
	fs.writeFile("out/base.json", serde.encode("json", parts))
end
H.section("Boss fights on screen")
do
	local bar = screen.BossBar
	ok(not bar.Visible, "no boss bar when nothing is fighting")
	for _, id in ipairs(S.BossCfg.Order) do
		local lair = S.Bosses.lairs[id]
		me.Character:PivotTo(rbx.CFrame.new(lair.center + rbx.Vector3.new(0, 3, lair.radius - 6)))
		local zone = G.State.bosses[lair.info.zone]
		ok(zone and zone.state == "asleep", id .. " is shown as sleeping")
		look() M.advance(3.2)
		ok(lair.state == "awake" and bar.Visible, id .. " gets a health bar")
		local view for _, v in pairs(G.GodView.views) do if v.s.lair == id then view = v end end
		ok(view ~= nil and view.model:GetAttribute("Boss") == true, id .. " is drawn")
		local warned = 0
		for _ = 1, 90 do
			me.Character:FindFirstChildOfClass("Humanoid").Health = 100
			me.Character:PivotTo(rbx.CFrame.new(lair.center + rbx.Vector3.new(0, 3, lair.radius - 6)))
			look(S.Sightings.position(lair.boss, S.Sightings.now()))
			M.advance(0.2, 0.1)
			warned = math.max(warned, #M.game.Workspace.BossEffects:GetChildren() - 6)
			if id == "fenrir" and warned > 0 and not view.dumped then view.dumped = true M.advance(0.3) dump("boss") end
		end
		ok(warned > 0, id .. " shows its strikes on the floor (" .. warned .. " pieces)")
		G.Sniper.fire() M.advance(1)
		me.Character:PivotTo(rbx.CFrame.new(0, 30, 60)) M.advance(20)
		ok(lair.state ~= "awake" and not bar.Visible, "the bar goes away after leaving " .. id)
		ok(#M.game.Workspace.BossEffects:GetChildren() == 6, "no warnings are left behind")
		H.errors("boss view " .. id)
	end
end
H.section("God characters")
do
	local real, simple, armed, low = 0, 0, 0, 0
	M.advance(20)
	for _, v in pairs(G.GodView.views) do
		if v.s.kind ~= "target" and not v.s.lair then
			local rig = v.model:FindFirstChild("Rig")
			if rig then
				real += 1
				if rig:FindFirstChild("GearRight") then armed += 1 end
				-- the test engine doesn't move jointed parts, so follow the joints by hand
				local cf = rig.HumanoidRootPart.Mount.C0
				for _, name in ipairs({ "LowerTorso", "RightUpperLeg", "RightLowerLeg", "RightFoot" }) do
					local m = rig[name]:FindFirstChildOfClass("Motor6D")
					cf = cf * m.C0 * m.C1:Inverse()
				end
				local foot = cf.Position.Y
				local k = v.model:GetAttribute("Scale")
				if foot < -3.6 * k or foot > -1 * k then low += 1 print("  feet", v.s.god, foot / k, k) end
				if v.model:FindFirstChild("head") then real = -999 end
			elseif v.model:FindFirstChild("head") then
				simple += 1
			end
		end
	end
	print("  characters", real, "simple", simple, "armed", armed)
	if TOUCH then
		ok(real == 0 and simple > 0, "gods still have a body when characters can't load")
	else
		ok(real > 0 and simple == 0, "every god is a real character")
		ok(armed > 0, "gods carry real weapons")
		ok(low == 0, "their feet are where they should be")
	end
	H.errors("characters")
end
local mirror = true
for k, v in pairs(p.data) do if type(v) == "number" and G.State.data[k] ~= nil and k ~= "glory" and k ~= "totalGlory" and G.State.data[k] ~= v then mirror = false print("  mismatch", k, v, G.State.data[k]) end end
local gc, gs = 0, 0 for _ in pairs(G.State.data.gods) do gc += 1 end for _ in pairs(p.data.gods) do gs += 1 end
ok(mirror and gc == gs, "client copy matches the server save (" .. gc .. " gods)")
local c0 = M.count M.advance(60) print("  instances", c0, "->", M.count)
ok(M.count < c0 + 2500, "no runaway instance growth in a minute")
H.errors("idle")
local seen = {} for _, w in ipairs(M.warnings) do if not seen[w] then seen[w] = true print("  warn: " .. w:sub(1, 200)) end end
H.finish()
