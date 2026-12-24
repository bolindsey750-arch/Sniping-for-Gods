--!nocheck
local M = require("./mock")
local fs, serde = require("@lune/fs"), require("@lune/serde")
local RS, SSS = M.service("ReplicatedStorage"), M.service("ServerScriptService")
M.mount(RS, "Shared", "../src/shared")
M.mount(SSS, "World", "../src/server/World")
local runner = M.new("ModuleScript")
M.sources[runner] = "return {S=require(script.Parent.World.Scenery),T=require(script.Parent.World.Terrain),H=require(game.ReplicatedStorage.Shared.Heightmap),P=require(game.ReplicatedStorage.Shared.Config.Places)}"
runner.Parent = SSS
local x = M.run(runner, true)
local root = M.new("Folder") root.Name = "Island" root.Parent = M.game.Workspace
local t0 = os.clock()
M.task.spawn(x.T.build) M.advance(30, 0.1)
print("terrain secs", os.clock() - t0, "voxels", M.terrain.voxels)
M.task.spawn(x.S.build, root) M.advance(3, 0.1)
for _, e in ipairs(M.takeErrors()) do print("ERR", e) end
local parts = M.dumpParts(root)
local by = {}
for _, z in ipairs(root:GetChildren()) do if z.ClassName == "Folder" then by[z.Name] = #M.dumpParts(z) end end
print("parts", #parts, serde.encode("json", by))
local hs, ms, n = {}, {}, 251
for i = 0, n - 1 do for j = 0, n - 1 do local h, m = x.H.sample(-1000 + i * 8, -1000 + j * 8) table.insert(hs, math.floor(h * 10) / 10) table.insert(ms, m) end end
local places = {}
for _, id in ipairs(x.P.Order) do local p = x.P.Info[id] places[id] = { p.x, p.y + x.P.Lift, p.z, p.turn } end
fs.writeFile("out/world.json", serde.encode("json", { parts = parts, h = hs, m = ms, n = n, sky = x.H.SkyIslands, places = places }))
