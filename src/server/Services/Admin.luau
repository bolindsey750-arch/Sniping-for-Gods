--!nonstrict
-- Tools for testing. Open to everyone in Studio; in the live game only to the owner and Balance.Admins.
local RunService = game:GetService("RunService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Registry = require(Shared.GodRegistry)
local Balance = require(Shared.Config.Balance)
local Zones = require(Shared.Config.Zones)
local Snipers = require(Shared.Config.Snipers)
local Admin = {}
local S: any
function Admin.is(player: Player): boolean
	return RunService:IsStudio() or table.find(Balance.Admins, player.UserId) ~= nil or (game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId)
end
function Admin.init(services) S = services end
function Admin.start()
	local function on(name, spec, fn)
		S.Actions.on(name, spec, function(p, ...)
			if not Admin.is(p.player) then return false, "Admins only" end
			return fn(p, ...)
		end)
	end
	-- changes to a save are only for testing, so they need Studio
	local function studio(name, spec, fn)
		on(name, spec, function(p, ...)
			if not RunService:IsStudio() then return false, "Only in Studio" end
			return fn(p, ...)
		end)
	end
	on("adminSend", { "id" }, function(_, god)
		local g = Registry.Info[god]
		if not g or g.zone == "" then return false, "Unknown god" end
		S.Hunt.send(g.zone, god)
		return true, g.name .. " is on the way"
	end)
	studio("adminGlory", {}, function(p)
		S.Data.addGlory(p, math.max(10000, p.data.glory * 99))
		return true, "Glory x100"
	end)
	studio("adminUnlock", {}, function(p)
		for _, id in ipairs(Zones.Order) do p.data.zones[id] = true end
		for _, id in ipairs(Snipers.Order) do p.data.snipers[id] = true end
		S.Data.touch(p, "zones", "snipers")
		return true, "All zones and rifles are yours"
	end)
	studio("adminLuck", {}, function(p)
		p.testLuck = if (p.testLuck or 1) >= 10000 then 1 else (p.testLuck or 1) * 10
		return true, "Test luck x" .. p.testLuck
	end)
	studio("adminCatch", { "id" }, function(p, god)
		if not Registry.Info[god] or Registry.Info[god].zone == "" then return false, "Unknown god" end
		S.Hunt.reward(p, god, false, 100)
		return true
	end)
end
return Admin
