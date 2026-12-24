--!nocheck
-- Boots the real server (and optionally the real client) inside the simulated engine.
local M = require("./mock")
local H = { M = M, passed = 0, failed = 0 }
local ROOT = "../src"
function H.boot(opts)
	opts = opts or {}
	local RS, SSS = M.service("ReplicatedStorage"), M.service("ServerScriptService")
	M.mount(RS, "Shared", ROOT .. "/shared")
	M.mount(SSS, "Server", ROOT .. "/server")
	local main = SSS.Server.Main
	M.task.spawn(function() M.run(main, true) end)
	M.advance(opts.wait or 20, 0.1)
	H.S = nil
	-- reach the services through the same module cache the server uses
	local probe = M.new("ModuleScript")
	M.sources[probe] = "local s={} for _,m in ipairs(game.ServerScriptService.Server.Services:GetChildren()) do s[m.Name]=require(m) end local R=game.ReplicatedStorage.Shared for _,n in ipairs({'Odds','Walk','GodRegistry','Net','Layout'}) do s[n]=require(R[n]) end for _,n in ipairs({'Zones','Rarities','Snipers','Balance'}) do s[n]=require(R.Config[n]) end return s"
	probe.Parent = SSS
	H.S = M.run(probe, true)
	return H.S
end
function H.join(name, id, isLocal)
	local p = M.addPlayer(name, id, isLocal)
	M.advance(1)
	M.makeCharacter(p)
	M.advance(0.5)
	return p
end
function H.act(player, name, ...)
	local out
	local args = table.pack(...)
	M.task.spawn(function() out = table.pack(M.invokeAs(player, H.S.Net.Action, name, table.unpack(args, 1, args.n))) end)
	for _ = 1, 100 do if out then break end M.step(0.1) end
	M.step(0.4)
	if not out then return false, "timeout" end
	return out[1], out[2]
end
function H.ok(cond, name)
	if cond then H.passed += 1 else H.failed += 1 print("  FAIL: " .. name) end
	return cond
end
function H.section(n) print("\n== " .. n) end
function H.errors(where)
	for _, e in ipairs(M.takeErrors()) do H.failed += 1 print("  ERROR in " .. where .. ": " .. e) end
end
-- aim and fire at a walking god the way the client does. how = "head" or nil
function H.shoot(player, w, how, tweak)
	local S = H.S
	local origin = player.Character.HumanoidRootPart.Position
	local t = S.Hunt.now()
	local target = if how == "head" then S.Walk.head(w, t) else S.Walk.position(w, t)
	if tweak then target += tweak end
	return S.Hunt.shoot(player, w.id, origin, (target - origin).Unit, t)
end
function H.finish()
	print(string.format("\n%d passed, %d failed", H.passed, H.failed))
	if H.failed > 0 then require("@lune/process").exit(1) end
end
return H
