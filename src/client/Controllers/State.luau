--!nonstrict
-- The client's read-only copy of its save. Everything the interface shows comes from here.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Odds = require(Shared.Odds)
local Snipers = require(Shared.Config.Snipers)
local State = { data = nil :: any, admin = false, studio = false, plot = nil :: number?, menuOpen = false, revealing = false }
local listeners, messages = {}, {}

-- State.on("glory", fn) runs fn whenever that key changes. "*" means any change.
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
local early = {} -- messages that came in before their controller was ready
function State.message(name: string, fn)
	messages[name] = fn
	for _, m in ipairs(early) do if m.name == name then task.spawn(fn, table.unpack(m, 1, m.n)) end end
end
function State.now(): number return workspace:GetServerTimeNow() end
function State.sniper() return Snipers.Info[State.data.sniper] end
function State.luck(): number
	local _, luck = Odds.collection(State.data.index)
	return State.sniper().luck * luck
end
function State.income(): number
	local sum = 0
	for _, uid in pairs(State.data.placed) do
		local e = State.data.gods[uid]
		if e then sum += Odds.income(e) end
	end
	local _, _, bonus = Odds.collection(State.data.index)
	return sum * bonus
end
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
	State.data, State.admin, State.studio, State.plot, State.memoryOnly = hello.state, hello.admin, hello.studio, hello.plot, hello.memoryOnly
end
function State.listen()
	Net.Event.OnClientEvent:Connect(function(name, ...)
		if not State.data and (name == "state" or name == "gods") then return end -- the greeting brings everything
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
		elseif messages[name] then
			messages[name](...)
		elseif #early < 300 then
			local m: any = table.pack(...)
			m.name = name
			table.insert(early, m)
		end
	end)
end
return State
