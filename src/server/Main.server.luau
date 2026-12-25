--!nonstrict
-- Server entry point. Builds the world, then starts every service.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage:WaitForChild("Shared")
require(Shared.Net)
local Server = script.Parent

require(Server.World.Gear).start()
require(Server.World.Passage).build()
require(Server.World.Balcony).build()
workspace:SetAttribute("WorldReady", true)

local ORDER = { "Actions", "Data", "Hunt", "Temple", "Rifle", "Fame", "Admin" }
local S = {}
for _, name in ipairs(ORDER) do S[name] = require(Server.Services[name]) end
for _, name in ipairs(ORDER) do S[name].init(S) end

-- the client asks for this once its interface is ready
S.Actions.on("hello", {}, function(p)
	local away = p.away
	p.away = nil
	task.defer(function() S.Temple.sendAll(p) end)
	return true, { state = S.Data.fullState(p), walkers = S.Hunt.list(p), admin = S.Admin.is(p.player), studio = RunService:IsStudio(), away = away, plot = p.plot, memoryOnly = S.Data.MemoryOnly == true }
end, 1)

Players.CharacterAutoLoads = true
for _, player in ipairs(Players:GetPlayers()) do
	if not player.Character then task.spawn(function() player:LoadCharacterAsync() end) end
end
-- Data goes last, so players only load once everything else is listening
for _, name in ipairs(ORDER) do if name ~= "Data" then S[name].start() end end
S.Data.start()
ReplicatedStorage:SetAttribute("ServerReady", true)
print("Sniping for Gods is ready!")
