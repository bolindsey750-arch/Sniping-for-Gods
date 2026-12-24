--!nocheck
local M = require("./mock")
local fs, serde = require("@lune/fs"), require("@lune/serde")
local RS = M.service("ReplicatedStorage")
local shared = M.mount(RS, "Shared", "../src/shared")
local runner = M.new("ModuleScript")
M.sources[runner] = "return {Forge=require(script.Parent.Shared.GodForge),Gods=require(script.Parent.Shared.Config.Gods),B=require(script.Parent.Shared.Config.Bosses),SF=require(script.Parent.Shared.SniperForge),Sn=require(script.Parent.Shared.Config.Snipers)}"
runner.Parent = RS
local x = M.run(runner, true)
local out = { gods = {}, snipers = {}, bosses = {} }
local maxp = 0
for _, id in ipairs(x.Gods.Order) do
	local ok, model = pcall(x.Forge.build, id, { still = true })
	if not ok then print("FAIL", id, model) else
		local parts = M.dumpParts(model)
		maxp = math.max(maxp, #parts)
		table.insert(out.gods, { id = id, name = x.Gods.Info[id].name, rarity = x.Gods.Info[id].rarity, scale = x.Gods.Info[id].recipe.scale or 1, parts = parts })
		x.Forge.animate(x.Forge.build(id, { detail = 1 }), 1)
	end
end
for _, id in ipairs(x.B.Order) do
	local parts = M.dumpParts(x.Forge.build(id, { still = true }))
	print("boss", id, #parts)
	table.insert(out.bosses, { id = id, scale = 1.6, parts = parts })
end
for _, id in ipairs(x.Sn.Order) do table.insert(out.snipers, { id = id, parts = M.dumpParts(x.SF.build(id, nil, true)) }) end
for _, id in ipairs({ "frostbite", "tidebreaker", "hexshot", "eggsniper" }) do table.insert(out.snipers, { id = id, parts = M.dumpParts(x.SF.build(id, nil, true)) }) end
print("gods", #out.gods, "max parts", maxp, "snipers", #out.snipers)
fs.writeDir("out")
fs.writeFile("out/gods.json", serde.encode("json", out))
