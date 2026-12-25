--!nocheck
-- The real client against the real server: HUD, windows, shooting, both kinds of reveal.
local process = require("@lune/process")
local H = require("./harness")
local M, ok = H.M, H.ok
local rbx = require("@lune/roblox")
local TOUCH = process.args[1] == "touch"
M.offline = TOUCH -- the phone run also proves that the game works when Roblox characters can't be loaded
if TOUCH then M.viewport = rbx.Vector2.new(844, 390) end
M.raw(M.service("UserInputService")).props.TouchEnabled = TOUCH
M.raw(M.service("UserInputService")).props.MouseEnabled = not TOUCH
H.section("Boot")
local S = H.boot()
local me = M.addPlayer("Kai", 101, true)
local screen = M.new("ScreenGui") screen.Name = "Interface" screen.Parent = me.PlayerGui
M.mount(screen, "UI", "../src/gui")
M.mount(me.PlayerScripts, "Client", "../src/client")
M.advance(1) M.makeCharacter(me) M.advance(0.5)
me.Character:PivotTo(rbx.CFrame.new(0, 42, 4))
local cam = M.game.Workspace.CurrentCamera
M.task.spawn(function() M.run(me.PlayerScripts.Client.Main, false) end)
M.advance(5) H.errors("client boot")
local p = S.Data.get(me)
ok(screen:FindFirstChild("Hud") ~= nil and screen:FindFirstChild("Loading") == nil, "HUD is up")
local probe = M.new("ModuleScript")
M.sources[probe] = "local C=game.Players.LocalPlayer.PlayerScripts.Client.Controllers local U=game.Players.LocalPlayer.PlayerGui.Interface.UI return {State=require(C.State),Walkers=require(C.Walkers),Sniper=require(C.Sniper),Panels=require(U.Panels),Reveal=require(U.Reveal)}"
probe.Parent = me.PlayerScripts
local G = M.run(probe, false)
local function count(t) local n = 0 for _ in pairs(t) do n += 1 end return n end
ok(count(G.Walkers.views) > 5, count(G.Walkers.views) .. " gods are drawn")

H.section("Catching")
local shots = 0
while p.data.stat.catches < 5 and shots < 150 do
	local target
	for _, v in pairs(G.Walkers.views) do if v.w.zone == "beach" and v.pos and math.abs(v.pos.X) < 55 then target = v end end
	if target and not G.State.revealing then
		local from = me.Character.HumanoidRootPart.Position + rbx.Vector3.new(0, 4, 8)
		M.raw(cam).props.CFrame = rbx.CFrame.new(from, S.Walk.position(target.w, S.Hunt.now()))
		G.Sniper.fire() shots += 1
	end
	M.advance(0.4, 0.05)
end
ok(p.data.stat.catches >= 5, "caught " .. p.data.stat.catches .. " gods with " .. shots .. " shots")
M.advance(25, 0.05) H.errors("reveals")
ok(not G.State.revealing and screen.Hud.Visible, "the reveal hands the screen back")
M.advance(3)
ok(count(G.State.data.gods) == count(p.data.gods), "the client's copy matches the save")
if TOUCH then ok(true, "offline") else
	local real, simple = 0, 0
	for _, v in pairs(G.Walkers.views) do if v.model:FindFirstChild("Rig") then real += 1 elseif v.model:FindFirstChild("head") then simple += 1 end end
	ok(real > 5 and simple == 0, real .. " real characters, " .. simple .. " simple ones")
end

H.section("The rarest reveal")
S.Net.Event:FireClient(me, "reveal", { uid = "x", god = "zeus", size = 5, variant = 5, thread = 5, odds = 3.2e8, luck = 100, head = true, first = true, record = true, distance = 760 })
M.advance(1, 0.05) ok(G.State.revealing and not screen.Hud.Visible, "the Loom takes over")
M.advance(28, 0.05) H.errors("rarest reveal") ok(not G.State.revealing, "and ends")
S.Fame.feat(p, { g = "zeus", s = 5, v = 5, o = 3.2e8 }) S.Hunt.send("olympus", "zeus") M.advance(2) H.errors("announcements")

H.section("Windows")
S.Data.addGlory(p, 1e9)
for _, name in ipairs({ "Snipers", "Gods", "Index", "Zones", "Temple", "Odds", "Settings", "Help", "Admin" }) do
	G.Panels.open(name) M.advance(0.6) H.errors("window " .. name)
	ok(G.Panels.current == name, name .. " opens")
	-- press everything in it once
	local win for _, f in ipairs(screen:GetChildren()) do if f:FindFirstChild("Body") and f.Visible then win = f end end
	local pressed = 0
	for _, b in ipairs(win and win.Body:GetDescendants() or {}) do
		if b:IsA("TextButton") and M.raw(b).parent and pressed < 60 then pressed += 1 M.signalOf(b, "Activated"):Fire() M.advance(0.15) end
	end
	H.errors("buttons in " .. name) M.advance(12, 0.1)
	if G.Panels.current == name then G.Panels.close() end M.advance(0.3)
end
ok(p.data.zones.desert and p.data.snipers.basic, "buttons reach the server")
H.section("A quiet minute")
local c0 = M.count M.advance(60) print("  instances", c0, "->", M.count)
ok(M.count < c0 + 4000, "nothing piles up")
H.errors("idle")
local seen = {} for _, w in ipairs(M.warnings) do if not seen[w] and not w:find("Looks") and not w:find("Gear") then seen[w] = true print("  warn: " .. w:sub(1, 200)) end end
H.finish()
