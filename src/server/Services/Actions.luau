--!nonstrict
-- Every request a client can make goes through here. Arguments are type-checked, rate limited
-- and only ever name WHAT the player wants; prices, odds and results come from the server.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Actions = {}
local S: any
local handlers = {}
local MAX_STRING = 200

local CHECK = {
	string = function(v) return type(v) == "string" and #v <= MAX_STRING and utf8.len(v) ~= nil end,
	id = function(v) return type(v) == "string" and #v <= 40 and string.match(v, "^[%w_%-]+$") ~= nil end,
	int = function(v) return type(v) == "number" and v == v and math.abs(v) < 2 ^ 53 and v == math.floor(v) end,
	bool = function(v) return type(v) == "boolean" end,
	ids = function(v)
		if type(v) ~= "table" or #v > 400 then return false end
		local n = 0
		for k, x in pairs(v) do
			n += 1
			if type(k) ~= "number" or type(x) ~= "string" or #x > 40 then return false end
		end
		return n == #v
	end,
}

-- spec: list of type names; a trailing ? makes an argument optional
function Actions.on(name: string, spec, fn, cooldown: number?)
	assert(not handlers[name], "duplicate action " .. name)
	handlers[name] = { spec = spec, fn = fn, cooldown = cooldown or 0.08 }
end

function Actions.init(services) S = services end
function Actions.start()
	Net.Action.OnServerInvoke = function(player, name, ...)
		local h = type(name) == "string" and handlers[name]
		if not h then return false, "Unknown request" end
		local p = S.Data.get(player)
		if not p or not p.ready then return false, "Still loading..." end
		local args = table.pack(...)
		if args.n > #h.spec then return false, "Bad request" end
		for i, kind in ipairs(h.spec) do
			local optional = string.sub(kind, -1) == "?"
			if optional then kind = string.sub(kind, 1, -2) end
			local v = args[i]
			if v == nil then
				if not optional then return false, "Bad request" end
			elseif not CHECK[kind](v) then
				return false, "Bad request"
			end
		end
		local now = os.clock()
		p.cool = p.cool or {}
		if (p.cool[name] or 0) > now then return false, "Slow down a little!" end
		p.cool[name] = now + h.cooldown
		local ok, a, b = pcall(h.fn, p, table.unpack(args, 1, #h.spec))
		if not ok then
			warn("[Action]", name, player.UserId, a)
			return false, "Something went wrong. Try again."
		end
		return a, b
	end
end

return Actions
