--!nonstrict
-- Server entry point. Builds the island, then starts every service.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)
local Server = script.Parent

local island = Instance.new("Folder")
island.Name = "Island"
island.Parent = workspace
require(Server.World.Terrain).build()
require(Server.World.Gear).start()
require(Server.World.Scenery).build(island)
workspace:SetAttribute("WorldReady", true)

local ORDER = { "Actions", "Data", "Season", "Events", "Sightings", "Bosses", "Trade", "Store", "Base", "Progress", "Quests", "Rewards", "Capture", "Admin", "Board" }
local S = {}
for _, name in ipairs(ORDER) do S[name] = require(Server.Services[name]) end
for _, name in ipairs(ORDER) do S[name].init(S) end

-- the client asks for this once its interface is ready
S.Actions.on("hello", {}, function(p)
	task.defer(function()
		S.Sightings.sendAll(p)
		S.Base.sendAll(p)
	end)
	local offline = p.offline
	return true, {
		state = S.Data.fullState(p), season = S.Season.snapshot(), events = S.Events.snapshot(), bosses = S.Bosses.snapshot(), admin = S.Admin.isAdmin(p.player),
		offline = offline, memoryOnly = S.Data.MemoryOnly == true, treasures = S.Rewards.treasureList(), studio = game:GetService("RunService"):IsStudio(),
		plot = p.plot,
	}
end, 1)

-- nobody spawns until there is an island to stand on
local Players = game:GetService("Players")
Players.CharacterAutoLoads = true
for _, player in ipairs(Players:GetPlayers()) do
	if not player.Character then
		task.spawn(function() player:LoadCharacterAsync() end)
	end
end

-- Data goes last so players only load once everything else is listening
for _, name in ipairs(ORDER) do
	if name ~= "Data" then S[name].start() end
end
S.Data.start()

_G.SFG = if game:GetService("RunService"):IsStudio() then S else nil
ReplicatedStorage:SetAttribute("ServerReady", true)
print("Sniping for Gods is ready!")
