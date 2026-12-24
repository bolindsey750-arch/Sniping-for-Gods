--!nonstrict
-- Admin events. Permission is checked here on the server for every single command, and logged.
local DataStoreService = game:GetService("DataStoreService")
local MessagingService = game:GetService("MessagingService")
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Admins = require(Shared.Config.Admins)
local EventsCfg = require(Shared.Config.Events)
local Bosses = require(Shared.Config.Bosses)
local Seasons = require(Shared.Config.Seasons)
local NumberFormat = require(Shared.NumberFormat)
local Admin = {}
local S: any
local log = {}
local cache = {}

function Admin.isAdmin(player: Player): boolean
	if cache[player] ~= nil then return cache[player] end
	local yes = table.find(Admins.UserIds, player.UserId) ~= nil
	if not yes and RunService:IsStudio() and Admins.StudioIsAdmin then yes = true end
	if not yes and game.CreatorType == Enum.CreatorType.User and game.CreatorId > 0 and player.UserId == game.CreatorId then yes = true end
	local groups = {}
	if game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0 then table.insert(groups, game.CreatorId) end
	if Admins.GroupId > 0 then table.insert(groups, Admins.GroupId) end
	for _, id in ipairs(groups) do
		if not yes then
			local ok, rank = pcall(function() return player:GetRankInGroupAsync(id) end)
			if ok and rank >= Admins.GroupMinRank then yes = true end
		end
	end
	cache[player] = yes
	return yes
end

local function record(p, command, detail, allowed)
	local line = { t = os.time(), user = p.player.Name, id = p.userId, cmd = command, detail = tostring(detail or ""), ok = allowed }
	table.insert(log, 1, line)
	if #log > 60 then table.remove(log) end
	print(string.format("[Admin] %s (%d) %s %s %s", line.user, line.id, command, line.detail, if allowed then "" else "DENIED"))
	if not S.Data.MemoryOnly then
		task.spawn(function()
			pcall(function()
				DataStoreService:GetDataStore("SFG_AdminLog"):UpdateAsync("day_" .. os.time() // 86400, function(old)
					old = old or {}
					table.insert(old, line)
					while #old > 500 do table.remove(old, 1) end
					return old
				end)
			end)
		end)
	end
end

local function guard(name, spec, fn)
	S.Actions.on(name, spec, function(p, ...)
		if not Admin.isAdmin(p.player) then
			record(p, name, "", false)
			return false, "Admins only"
		end
		record(p, name, table.concat({ ... } :: any, " ") , true)
		return fn(p, ...)
	end, 0.3)
end

local function filtered(p, text: string): string?
	local ok, result = pcall(function()
		return game:GetService("TextService"):FilterStringAsync(text, p.userId):GetNonChatStringForBroadcastAsync()
	end)
	if ok then return result end
	return if RunService:IsStudio() then text else nil
end

function Admin.init(services) S = services end
function Admin.start()
	guard("adminEvent", { "id", "string" }, function(p, id, scope)
		local e = EventsCfg.Info[id]
		if not e then return false, "Unknown event" end
		if scope == "all" then
			local ok = pcall(function() MessagingService:PublishAsync("SFG_Admin", { kind = "event", id = id, by = p.player.DisplayName }) end)
			return ok, if ok then "Sent to every server!" else "Couldn't reach other servers"
		end
		if not S.Events.run(id, nil, p.player.DisplayName) then return false, "That's already running" end
		return true, e.name .. " started!"
	end)
	guard("adminSeason", { "id" }, function(_, id)
		if id == "auto" then
			S.Season.force(nil)
		elseif id == "none" or Seasons.Info[id] then
			S.Season.force(id)
		else
			return false, "Unknown season"
		end
		return true, "Season set to " .. id
	end)
	guard("adminStop", {}, function()
		S.Events.stopAll()
		return true, "All events stopped"
	end)
	guard("adminSay", { "string" }, function(p, text)
		if #text < 1 or #text > 120 then return false, "1 to 120 letters please" end
		local clean = filtered(p, text)
		if not clean then return false, "Text filter is busy, try again" end
		Net.Event:FireAllClients("announce", { kind = "text", text = "📣 " .. clean })
		return true
	end)
	-- For testing. `choice` picks an amount from the config, so no client can name its own number.
	-- Lifetime Glory is left alone, so achievements and leaderboards aren't affected.
	guard("adminGlory", { "int" }, function(p, choice)
		if not RunService:IsStudio() then return false, "Only works in Studio" end
		local amount = Admins.TestGlory[choice]
		if not amount then return false, "Unknown amount" end
		p.data.glory = math.min(p.data.glory + amount, 1e36)
		S.Data.touch(p, "glory")
		return true, "+" .. NumberFormat.short(amount) .. " Glory for testing!"
	end)
	-- For testing: go straight to a boss lair, unlocking its zone for this session if needed.
	guard("adminLair", { "int" }, function(p, choice)
		if not RunService:IsStudio() then return false, "Only works in Studio" end
		local lair = S.Bosses.lairs[Bosses.Order[choice]]
		if not lair then return false, "Unknown lair" end
		if not p.data.zones[lair.info.zone] then
			p.data.zones[lair.info.zone] = true
			S.Data.touch(p, "zones")
		end
		S.Progress.teleport(p, lair.door)
		return true, lair.info.icon .. " " .. lair.info.short .. " is right ahead!"
	end)
	guard("adminLog", {}, function() return true, log end)
	task.spawn(function()
		pcall(function()
			MessagingService:SubscribeAsync("SFG_Admin", function(message)
				local d = message.Data
				if type(d) == "table" and d.kind == "event" then S.Events.run(d.id, nil, d.by) end
			end)
		end)
	end)
	game:GetService("Players").PlayerRemoving:Connect(function(player) cache[player] = nil end)
end
return Admin
