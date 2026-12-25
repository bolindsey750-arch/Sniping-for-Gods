--!nocheck
-- Opens the built place file and checks that the important scripts are where they belong.
local roblox, fs = require("@lune/roblox"), require("@lune/fs")
local g = roblox.deserializePlace(fs.readFile(require("@lune/process").args[1]))
local n = 0
for _, d in g:GetDescendants() do if d:IsA("LuaSourceContainer") then n += 1 assert(#d.Source > 20, d:GetFullName()) end end
print("scripts in place:", n)
for _, p in { "ServerScriptService.Server.Main", "ServerScriptService.Server.Services.Hunt", "ReplicatedStorage.Shared.GodRegistry", "ReplicatedStorage.Shared.GodModels.Zeus", "StarterPlayer.StarterPlayerScripts.Client.Main", "StarterGui.Interface.UI.Reveal" } do
	local x = g for part in p:gmatch("[^.]+") do x = x:FindFirstChild(part) assert(x, p) end print("  ok", x.ClassName, p)
end
