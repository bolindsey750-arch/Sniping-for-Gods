--!nonstrict
-- The client's read-only copy of its save, plus server-wide state. Everything the UI shows comes from here.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Formulas = require(Shared.Formulas)
local State = { data = nil :: any, events = { list = {}, luck = 1, glory = 1 }, season = { active = {} }, admin = false, studio = false, zone = "beach", zoneLocked = false }
local listeners, messages = {}, {}

-- State.on("glory", fn) runs fn now-and-later whenever that key changes. "*" means any change.
function State.on(keys, fn)
	if type(keys) == "string" then keys = { keys } end
	for _, k in ipairs(keys) do
		listeners[k] = listeners[k] or {}
		table.insert(listeners[k], fn)
	end
end
function State.emit(...)
	local ran = {}
	for _, k in ipairs({ ... }) do
		for _, fn in ipairs(listeners[k] or {}) do
			if not ran[fn] then
				ran[fn] = true
				task.spawn(fn)
			end
		end
	end
end
function State.message(name: string, fn) messages[name] = fn end

function State.now(): number return workspace:GetServerTimeNow() end
function State.ctx()
	return { luck = State.events.luck, glory = State.events.glory, passes = State.data.passes, now = os.time() }
end
function State.stats() return Formulas.stats(State.data, State.ctx()) end
function State.income(): number return Formulas.rawIncome(State.data) * State.stats().passive end
function State.count(t): number
	local n = 0
	for _ in pairs(t) do n += 1 end
	return n
end

-- Ask the server to do something. Returns ok, result. Failure reasons are shown as a toast.
State.toast = function(_: string, _: string?) end
function State.act(name: string, ...): (boolean, any)
	local args = table.pack(...)
	local called, ok, result = pcall(function() return Net.Action:InvokeServer(name, table.unpack(args, 1, args.n)) end)
	if not called then
		State.toast("Connection hiccup. Try again!", "bad")
		return false, nil
	end
	if not ok and type(result) == "string" then State.toast(result, "bad") end
	return ok, result
end

function State.start(hello)
	State.data, State.season, State.events = hello.state, hello.season, hello.events
	State.bosses = hello.bosses
	State.admin, State.studio, State.treasures, State.offline, State.memoryOnly, State.plot = hello.admin, hello.studio, hello.treasures, hello.offline, hello.memoryOnly, hello.plot
end
function State.listen()
	Net.Event.OnClientEvent:Connect(function(name, ...)
		if name == "state" then
			local patch = ...
			local keys = {}
			for k, v in pairs(patch) do
				State.data[k] = v
				table.insert(keys, k)
			end
			table.insert(keys, "*")
			State.emit(table.unpack(keys))
		elseif name == "gods" then
			local set, gone = ...
			for uid, e in pairs(set) do State.data.gods[uid] = e end
			for _, uid in ipairs(gone) do State.data.gods[uid] = nil end
			State.emit("gods", "*")
		elseif name == "events" then
			State.events = ...
			State.emit("events", "*")
		elseif name == "season" then
			State.season = ...
			State.emit("season", "*")
		elseif name == "zone" then
			State.zone, State.zoneLocked = ...
			State.emit("zone")
		elseif messages[name] then
			messages[name](...)
		end
	end)
end
return State
