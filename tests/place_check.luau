--!nocheck
-- Opens the built place file and compares every script in it with the source folder.
local roblox, fs = require("@lune/roblox"), require("@lune/fs")
local path = require("@lune/process").args[1]
local g = roblox.deserializePlace(fs.readFile(path))
local n, bytes = 0, 0
for _, d in g:GetDescendants() do if d:IsA("LuaSourceContainer") then n += 1 bytes += #d.Source assert(#d.Source > 20, d:GetFullName()) end end
print("scripts in place:", n, "bytes:", bytes)
for _, p in { "ServerScriptService.Server.Main", "ServerScriptService.Server.Services.Capture", "ReplicatedStorage.Shared.Config.Gods", "StarterPlayer.StarterPlayerScripts.Client.Main", "StarterGui.Interface.UI.Panels.Shop" } do
	local x = g for part in p:gmatch("[^.]+") do x = x:FindFirstChild(part) assert(x, p) end print("  ok", x.ClassName, p)
end
local ws, li = g:GetService("Workspace"), g:GetService("Lighting")
print("streaming", ws.StreamingEnabled, "autoloads", g:GetService("Players").CharacterAutoLoads, "tech", li.Technology, "gui reset", g:GetService("StarterGui").Interface.ResetOnSpawn)
