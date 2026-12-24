--!nocheck
-- A small Roblox engine for tests. Members are checked against Roblox's own API dump, so a typo in a
-- property, event or method name fails here the same way it would in Studio.
local roblox = require("@lune/roblox")
local fs = require("@lune/fs")
local serde = require("@lune/serde")
local luauLib = require("@lune/luau")
local api = serde.decode("json", fs.readFile("api.json"))
local db = roblox.getReflectionDatabase()

local M = { errors = {}, now = 0, epoch = 1798000000, warnings = {} }
local realTypeof = typeof

-- SCHEDULER -----------------------------------------------------------------------------------
local queue = {} -- { time, thread, args }
local function report(err, co)
	table.insert(M.errors, tostring(err) .. "\n" .. debug.traceback(co))
end
local function resume(co, ...)
	local ok, err = coroutine.resume(co, ...)
	if not ok then report(err, co) end
end
local function toThread(f)
	return if type(f) == "thread" then f else coroutine.create(f)
end
local task = {}
function task.spawn(f, ...)
	local co = toThread(f)
	resume(co, ...)
	return co
end
function task.defer(f, ...)
	local co = toThread(f)
	table.insert(queue, { time = M.now, co = co, args = table.pack(...) })
	return co
end
function task.delay(t, f, ...)
	local co = toThread(f)
	table.insert(queue, { time = M.now + (t or 0), co = co, args = table.pack(...) })
	return co
end
function task.wait(t)
	local start = M.now
	table.insert(queue, { time = M.now + math.max(t or 0, 1 / 60), co = coroutine.running(), args = { n = 0 } })
	coroutine.yield()
	return M.now - start
end
function task.cancel(co)
	for i = #queue, 1, -1 do if queue[i].co == co then table.remove(queue, i) end end
	pcall(coroutine.close, co)
end
function task.synchronize() end
function task.desynchronize() end
M.task = task

-- SIGNALS ---------------------------------------------------------------------------------------
local Signal = {}
Signal.__index = Signal
Signal.__type = "RBXScriptSignal"
function M.signal() return setmetatable({ list = {} }, Signal) end
function Signal:Connect(fn)
	assert(type(fn) == "function", "Connect needs a function")
	local conn = { Connected = true, fn = fn }
	local sig = self
	function conn:Disconnect()
		self.Connected = false
		local i = table.find(sig.list, self)
		if i then table.remove(sig.list, i) end
	end
	table.insert(self.list, conn)
	return conn
end
function Signal:Once(fn)
	local conn
	conn = self:Connect(function(...)
		conn:Disconnect()
		fn(...)
	end)
	return conn
end
function Signal:Wait()
	local co = coroutine.running()
	self:Once(function(...) task.defer(co, ...) end)
	return coroutine.yield()
end
function Signal:Fire(...)
	for _, c in ipairs(table.clone(self.list)) do
		if c.Connected then task.spawn(c.fn, ...) end
	end
end

-- INSTANCES ---------------------------------------------------------------------------------------
local memberCache = {}
local function member(class, name)
	local cc = memberCache[class]
	if not cc then cc = {} memberCache[class] = cc end
	local hit = cc[name]
	if hit ~= nil then return hit end
	local c = class
	while c do
		local info = api[c] or (c == "Instance" and api.Instance)
		if not info then break end
		if info.m[name] then cc[name] = info.m[name] return info.m[name] end
		c = info.p
	end
	cc[name] = false
	return false
end
local function isA(class, base)
	local c = class
	while c do
		if c == base then return true end
		c = api[c] and api[c].p
	end
	return base == "Instance"
end
local defaults = {}
local function default(class, name)
	local k = class .. "." .. name
	if defaults[k] ~= nil then return defaults[k] end
	local c = class
	while c do
		local ok, info = pcall(function() return db:GetClass(c) end)
		if ok and info and info.DefaultProperties[name] ~= nil then
			defaults[k] = info.DefaultProperties[name]
			return defaults[k]
		end
		c = api[c] and api[c].p
	end
	return nil
end

local raw = setmetatable({}, { __mode = "k" })
local Methods = {}
local InstMeta = { __type = "Instance" }
M.count = 0

local FALLBACK = { number = 0, boolean = false, string = "", Vector3 = roblox.Vector3.zero, CFrame = roblox.CFrame.new(), Vector2 = roblox.Vector2.new(), UDim2 = roblox.UDim2.new(), Color3 = roblox.Color3.new() }
local function new(class, side)
	if not api[class] and class ~= "Instance" then error("Unable to create an Instance of type \"" .. tostring(class) .. "\"", 3) end
	local self = setmetatable({}, InstMeta)
	raw[self] = { class = class, props = { Name = class }, children = {}, signals = {}, attrs = {}, tags = {}, changed = {} }
	M.count += 1
	return self
end
M.new = new
function M.raw(i) return raw[i] end

local function signalOf(self, name)
	local r = raw[self]
	r.signals[name] = r.signals[name] or M.signal()
	return r.signals[name]
end
M.signalOf = signalOf

InstMeta.__index = function(self, key)
	local r = raw[self]
	if key == "ClassName" then return r.class end
	if key == "Parent" then return r.parent end
	local v = r.props[key]
	if v ~= nil then return v end
	if Methods[r.class] and Methods[r.class][key] then return Methods[r.class][key] end
	if Methods.Instance[key] then return Methods.Instance[key] end
	local kind = member(r.class, key)
	if kind == "E" then return signalOf(self, key) end
	if kind == "M" then
		local c = r.class
		while c do
			if Methods[c] and Methods[c][key] then return Methods[c][key] end
			c = api[c] and api[c].p
		end
		error("mock: method not implemented " .. r.class .. ":" .. key, 2)
	end
	if kind then
		if isA(r.class, "BasePart") then
			if key == "Position" then return self.CFrame.Position end
			if key == "Orientation" then return FALLBACK.Vector3 end
		end
		if key == "AbsoluteSize" or key == "ViewportSize" then return M.viewport or roblox.Vector2.new(1280, 720) end
		local d = default(r.class, key)
		if d ~= nil then return d end
		return FALLBACK[kind:sub(3)]
	end
	for _, c in ipairs(r.children) do
		if raw[c].props.Name == key then return c end
	end
	error(string.format("%s is not a valid member of %s \"%s\"", tostring(key), r.class, r.props.Name), 2)
end

local function expected(kind) return kind:sub(3) end
local function checkType(class, key, value, kind)
	local want = expected(kind)
	local t = M.typeof(value)
	if want:sub(1, 4) == "Enum" then
		if t ~= "EnumItem" and type(value) ~= "string" and type(value) ~= "number" then error("bad type for " .. class .. "." .. key .. ": got " .. t .. ", want " .. want, 3) end
		return
	end
	if want == "number" or want == "boolean" or want == "string" or FALLBACK[want] ~= nil or want == "Font" or want == "ColorSequence" or want == "NumberSequence" or want == "NumberRange" or want == "UDim" then
		if t ~= want and not (want == "string" and t == "number") then error("bad type for " .. class .. "." .. key .. ": got " .. t .. ", want " .. want, 3) end
		if want == "number" and value ~= value then error("NaN for " .. class .. "." .. key, 3) end
	end
end

local function fireAncestry(self)
	if raw[self].signals.AncestryChanged then raw[self].signals.AncestryChanged:Fire(self, raw[self].parent) end
	for _, c in ipairs(raw[self].children) do fireAncestry(c) end
end
local function setParent(self, parent)
	local r = raw[self]
	if r.destroyed and parent then error("The Parent property of " .. r.props.Name .. " is locked", 3) end
	if r.parent == parent then return end
	if r.parent then
		local list = raw[r.parent].children
		local i = table.find(list, self)
		if i then table.remove(list, i) end
		if raw[r.parent].signals.ChildRemoved then raw[r.parent].signals.ChildRemoved:Fire(self) end
	end
	r.parent = parent
	if parent then
		if not raw[parent] then error("Parent must be an Instance, got " .. realTypeof(parent), 3) end
		table.insert(raw[parent].children, self)
		if raw[parent].signals.ChildAdded then raw[parent].signals.ChildAdded:Fire(self) end
		local a = parent
		while a do
			if raw[a].signals.DescendantAdded then raw[a].signals.DescendantAdded:Fire(self) end
			a = raw[a].parent
		end
	end
	fireAncestry(self)
end
InstMeta.__newindex = function(self, key, value)
	local r = raw[self]
	if key == "Parent" then return setParent(self, value) end
	local kind = member(r.class, key)
	if not kind then error(string.format("%s is not a valid member of %s \"%s\"", tostring(key), r.class, r.props.Name), 2) end
	if kind == "E" or (kind == "M") then error("can't assign " .. key .. " of " .. r.class, 2) end
	if key == "OnServerInvoke" or key == "OnClientInvoke" or key == "ProcessReceipt" or key == "OnIncomingMessage" then r.props[key] = value return end
	if value ~= nil then checkType(r.class, key, value, kind) end
	if key == "Position" and isA(r.class, "BasePart") then
		r.props.CFrame = roblox.CFrame.new(value) * (self.CFrame - self.CFrame.Position)
		return
	end
	local old = r.props[key]
	r.props[key] = value
	if key == "Text" and type(value) == "number" then r.props[key] = tostring(value) end
	if old ~= value then
		if r.changed[key] then r.changed[key]:Fire() end
		if r.signals.Changed then r.signals.Changed:Fire(if isA(r.class, "ValueBase") then value else key) end
	end
end
InstMeta.__tostring = function(self) return raw[self].props.Name end

local I = {}
Methods.Instance = I
function I:IsA(c) return isA(raw[self].class, c) end
function I:GetChildren() return table.clone(raw[self].children) end
function I:GetDescendants()
	local out = {}
	local function walk(x) for _, c in ipairs(raw[x].children) do table.insert(out, c) walk(c) end end
	walk(self)
	return out
end
function I:FindFirstChild(name, rec)
	for _, c in ipairs(raw[self].children) do if raw[c].props.Name == name then return c end end
	if rec then for _, c in ipairs(raw[self].children) do local f = c:FindFirstChild(name, true) if f then return f end end end
	return nil
end
function I:FindFirstChildOfClass(cl) for _, c in ipairs(raw[self].children) do if raw[c].class == cl then return c end end return nil end
function I:FindFirstChildWhichIsA(cl, rec)
	for _, c in ipairs(raw[self].children) do if c:IsA(cl) then return c end end
	if rec then for _, c in ipairs(raw[self].children) do local f = c:FindFirstChildWhichIsA(cl, true) if f then return f end end end
	return nil
end
function I:FindFirstAncestorOfClass(cl) local a = raw[self].parent while a do if raw[a].class == cl then return a end a = raw[a].parent end return nil end
function I:FindFirstAncestorWhichIsA(cl) local a = raw[self].parent while a do if a:IsA(cl) then return a end a = raw[a].parent end return nil end
function I:FindFirstAncestor(n) local a = raw[self].parent while a do if raw[a].props.Name == n then return a end a = raw[a].parent end return nil end
function I:WaitForChild(name, timeout)
	local start = M.now
	while true do
		local c = self:FindFirstChild(name)
		if c then return c end
		if M.now - start > (timeout or 30) then
			if timeout then return nil end
			error("Infinite yield on WaitForChild(\"" .. name .. "\") in " .. raw[self].props.Name)
		end
		task.wait(0.05)
	end
end
function I:Destroy()
	local r = raw[self]
	if r.destroyed then return end
	if r.signals.Destroying then r.signals.Destroying:Fire() end
	setParent(self, nil)
	r.destroyed = true
	for _, c in ipairs(table.clone(r.children)) do c:Destroy() end
	M.count -= 1
end
function I:ClearAllChildren() for _, c in ipairs(table.clone(raw[self].children)) do c:Destroy() end end
function I:Clone()
	local map = {}
	local function copy(x)
		local n = new(raw[x].class)
		raw[n].props = table.clone(raw[x].props)
		raw[n].attrs = table.clone(raw[x].attrs)
		map[x] = n
		for _, c in ipairs(raw[x].children) do setParent(copy(c), n) end
		return n
	end
	local out = copy(self)
	for _, n in pairs(map) do
		for k, v in pairs(raw[n].props) do if M.typeof(v) == "Instance" and map[v] then raw[n].props[k] = map[v] end end
	end
	return out
end
function I:IsDescendantOf(a) local p = raw[self].parent while p do if p == a then return true end p = raw[p].parent end return false end
function I:IsAncestorOf(d) return d:IsDescendantOf(self) end
function I:GetFullName() local n, p = self.Name, raw[self].parent while p do n = raw[p].props.Name .. "." .. n p = raw[p].parent end return n end
function I:GetAttribute(k) return raw[self].attrs[k] end
function I:SetAttribute(k, v)
	local t = M.typeof(v)
	if t == "table" or t == "Instance" or t == "function" then error("attribute can't hold " .. t, 2) end
	local old = raw[self].attrs[k]
	raw[self].attrs[k] = v
	if old ~= v then
		local s = raw[self].signals["attr_" .. k]
		if s then s:Fire() end
		if raw[self].signals.AttributeChanged then raw[self].signals.AttributeChanged:Fire(k) end
	end
end
function I:GetAttributes() return table.clone(raw[self].attrs) end
function I:GetAttributeChangedSignal(k) return signalOf(self, "attr_" .. k) end
function I:GetPropertyChangedSignal(k)
	if not member(raw[self].class, k) then error("no property " .. k .. " on " .. raw[self].class, 2) end
	raw[self].changed[k] = raw[self].changed[k] or M.signal()
	return raw[self].changed[k]
end
function I:AddTag(t) raw[self].tags[t] = true end
function I:HasTag(t) return raw[self].tags[t] == true end

-- MODELS, PARTS -------------------------------------------------------------------------------------
Methods.Model = {
	PivotTo = function(self, cf)
		local pp = self.PrimaryPart
		local from = if pp then pp.CFrame else (raw[self].props.WorldPivot or roblox.CFrame.new())
		local delta = cf * from:Inverse()
		for _, d in ipairs(self:GetDescendants()) do if d:IsA("BasePart") then raw[d].props.CFrame = delta * d.CFrame end end
		raw[self].props.WorldPivot = cf
	end,
	GetPivot = function(self) return if self.PrimaryPart then self.PrimaryPart.CFrame else (raw[self].props.WorldPivot or roblox.CFrame.new()) end,
	GetExtentsSize = function() return roblox.Vector3.new(6, 9, 6) end,
	GetBoundingBox = function(self) return self:GetPivot(), roblox.Vector3.new(6, 9, 6) end,
	GetScale = function(self) return raw[self].scale or 1 end,
	ScaleTo = function(self, to)
		local k = to / (raw[self].scale or 1)
		raw[self].scale = to
		local origin = self:GetPivot().Position
		for _, d in ipairs(self:GetDescendants()) do
			if d:IsA("BasePart") then
				raw[d].props.Size = d.Size * k
				raw[d].props.CFrame = roblox.CFrame.new(origin + (d.Position - origin) * k) * (d.CFrame - d.Position)
			elseif d:IsA("Attachment") then
				raw[d].props.CFrame = roblox.CFrame.new(d.CFrame.Position * k) * (d.CFrame - d.CFrame.Position)
			elseif d:IsA("JointInstance") then
				for _, c in ipairs({ "C0", "C1" }) do raw[d].props[c] = roblox.CFrame.new(d[c].Position * k) * (d[c] - d[c].Position) end
			end
		end
	end,
	MoveTo = function(self, p) self:PivotTo(roblox.CFrame.new(p)) end,
}
Methods.PVInstance = { PivotTo = function(self, cf) if self:IsA("BasePart") then self.CFrame = cf else Methods.Model.PivotTo(self, cf) end end, GetPivot = function(self) return if self:IsA("BasePart") then self.CFrame else Methods.Model.GetPivot(self) end }
Methods.WorldRoot = { Raycast = function(self, o, d, params) return if M.raycast then M.raycast(o, d, params) else nil end, BulkMoveTo = function(_, parts, cfs) for i, p in ipairs(parts) do raw[p].props.CFrame = cfs[i] end end }
Methods.BasePart = { SetNetworkOwner = function() end, ApplyImpulse = function() end, GetMass = function() return 1 end }
Methods.Terrain = {}
M.terrain = { voxels = 0, writes = {} }
for _, n in ipairs({ "FillBlock", "FillBall", "FillCylinder", "Clear", "SetMaterialColor", "FillWedge" }) do Methods.Terrain[n] = function(_, ...) table.insert(M.terrain.writes, { n, ... }) end end
Methods.Terrain.WriteVoxels = function(_, region, res, mats, occ)
	assert(res == 4, "resolution must be 4")
	local s = region.Size / 4
	assert(#mats == math.round(s.X) and #mats[1] == math.round(s.Y) and #mats[1][1] == math.round(s.Z), "WriteVoxels size mismatch")
	M.terrain.voxels += #mats * #mats[1] * #mats[1][1]
end
Methods.Humanoid = {
	EquipTool = function(self, tool) tool.Parent = self.Parent signalOf(tool, "Equipped"):Fire() end, UnequipTools = function() end,
	Move = function() end, ChangeState = function() end, LoadAnimation = function() return {} end, GetState = function() return roblox.Enum.HumanoidStateType.Running end,
}
Methods.ParticleEmitter = { Emit = function() end, Clear = function() end }
Methods.Sound = { Play = function() M.sounds = (M.sounds or 0) + 1 end, Stop = function() end, Resume = function() end, Pause = function() end }
Methods.Camera = {
	WorldToViewportPoint = function(self, p) local rel = self.CFrame:PointToObjectSpace(p) return roblox.Vector3.new(640 + rel.X * 5, 360 - rel.Y * 5, -rel.Z), rel.Z < 0 end,
	WorldToScreenPoint = function(self, p) return self:WorldToViewportPoint(p) end,
	ViewportPointToRay = function(self) return roblox.Ray.new(self.CFrame.Position, self.CFrame.LookVector) end,
	ScreenPointToRay = function(self) return roblox.Ray.new(self.CFrame.Position, self.CFrame.LookVector) end,
}
Methods.GuiObject = { TweenPosition = function() end }
Methods.TextBox = { CaptureFocus = function() end, ReleaseFocus = function() end, IsFocused = function() return false end }
Methods.Tween = { Play = function(self) task.delay(raw[self].time, function() for k, v in pairs(raw[self].goal) do pcall(function() if raw[raw[self].target] and not raw[raw[self].target].destroyed then raw[self].target[k] = v end end) end signalOf(self, "Completed"):Fire(roblox.Enum.PlaybackState.Completed) end) end, Cancel = function() end, Pause = function() end }

-- REMOTES (arguments are copied like the real network does it) ----------------------------------------
local function wire(v, path, depth)
	depth = depth or 0
	if depth > 40 then error("table too deep / cyclic at " .. path) end
	local t = M.typeof(v)
	if t == "function" or t == "thread" then error("can't send " .. t .. " at " .. path) end
	if t ~= "table" then return v end
	local out, nums, strs = {}, 0, 0
	for k, x in pairs(v) do
		if type(k) == "number" then nums += 1 elseif type(k) == "string" then strs += 1 else error("bad key type " .. type(k) .. " at " .. path) end
		out[k] = wire(x, path .. "." .. tostring(k), depth + 1)
	end
	if nums > 0 and strs > 0 then error("mixed table at " .. path) end
	if nums > 0 and #v ~= nums then error("sparse array at " .. path) end
	return out
end
M.wire = wire
local function wireAll(name, ...)
	local a = table.pack(...)
	for i = 1, a.n do a[i] = wire(a[i], name .. "#" .. i) end
	return table.unpack(a, 1, a.n)
end
M.clients = {} -- player -> true when a client runs for them
local R = {}
Methods.RemoteEvent = R
function R:FireServer(...) signalOf(self, "OnServerEvent"):Fire(M.localPlayer, wireAll(self.Name, ...)) end
function R:FireClient(player, ...)
	assert(M.typeof(player) == "Instance", "FireClient needs a player")
	local args = table.pack(wireAll(self.Name, ...))
	M.sent = M.sent or {}
	table.insert(M.sent, { player = player, args = args })
	if player == M.localPlayer then signalOf(self, "OnClientEvent"):Fire(table.unpack(args, 1, args.n)) end
end
function R:FireAllClients(...) for _, p in ipairs(M.services.Players:GetPlayers()) do self:FireClient(p, ...) end end
Methods.UnreliableRemoteEvent = R
Methods.RemoteFunction = { InvokeServer = function(self, ...) return wireAll("ret", raw[self].props.OnServerInvoke(M.localPlayer, wireAll(self.Name, ...))) end }
function M.invokeAs(player, remote, ...) return wireAll("ret", raw[remote].props.OnServerInvoke(player, wireAll(remote.Name, ...))) end
Methods.BindableEvent = { Fire = function(self, ...) signalOf(self, "Event"):Fire(...) end }

-- SERVICES --------------------------------------------------------------------------------------------
local game = new("DataModel")
raw[game].props.Name = "game"
M.game, M.services = game, {}
raw[game].props.JobId, raw[game].props.PlaceId, raw[game].props.CreatorId = "job-1", 1, 1
raw[game].props.CreatorType = roblox.Enum.CreatorType.User
raw[game].props.PrivateServerId, raw[game].props.PrivateServerOwnerId = "", 0
local SERVICE_OK = {}
local function service(name)
	if not M.services[name] then
		assert(api[name], "unknown service " .. name)
		local s = new(name)
		raw[s].props.Name = name
		M.services[name] = s
		setParent(s, game)
	end
	return M.services[name]
end
M.service = service
Methods.DataModel = { GetService = function(_, n) return service(n) end, BindToClose = function(_, f) M.onClose = M.onClose or {} table.insert(M.onClose, f) end, FindService = function(_, n) return M.services[n] end, IsLoaded = function() return true end }
Methods.ServiceProvider = Methods.DataModel
local workspace = service("Workspace")
raw[game].props.Workspace = workspace
local terrain = new("Terrain")
terrain.Parent = workspace
raw[workspace].props.Terrain = terrain
local camera = new("Camera")
camera.Parent = workspace
raw[workspace].props.CurrentCamera = camera
raw[workspace].props.GetServerTimeNow = function() return M.epoch + M.now end
for _, s in ipairs({ "Lighting", "ReplicatedStorage", "ServerScriptService", "ServerStorage", "StarterGui", "StarterPlayer", "SoundService", "TextChatService", "Teams" }) do service(s) end

Methods.Players = {
	GetPlayers = function(self) local out = {} for _, c in ipairs(raw[self].children) do if raw[c].class == "Player" then table.insert(out, c) end end return out end,
	GetPlayerByUserId = function(self, id) for _, p in ipairs(self:GetPlayers()) do if p.UserId == id then return p end end return nil end,
	GetPlayerFromCharacter = function(self, ch) for _, p in ipairs(self:GetPlayers()) do if p.Character == ch then return p end end return nil end,
	GetNameFromUserIdAsync = function(_, id) return "User" .. id end,
	GetUserThumbnailAsync = function(_, id) return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=100&h=100", true end,
}
-- Roblox's own characters and gear. M.offline = true makes them fail, like an outage or a wrong id.
local LIMBS = { -- name, parent, attachment, joint position, size
	{ "LowerTorso", "HumanoidRootPart", "Root", { 0, -1, 0 }, { 2, 0.4, 1 } }, { "UpperTorso", "LowerTorso", "Waist", { 0, 0.2, 0 }, { 2, 1.6, 1 } }, { "Head", "UpperTorso", "Neck", { 0, 0.8, 0 }, { 1.2, 1.2, 1.2 } },
}
for _, s in ipairs({ { "Right", 1 }, { "Left", -1 } }) do
	for _, x in ipairs({ { "UpperArm", "UpperTorso", "Shoulder", { s[2] * 1.5, 0.6, 0 } }, { "LowerArm", "UpperArm", "Elbow", { 0, -0.6, 0 } }, { "Hand", "LowerArm", "Wrist", { 0, -0.5, 0 } }, { "UpperLeg", "LowerTorso", "Hip", { s[2] * 0.5, -0.2, 0 } }, { "LowerLeg", "UpperLeg", "Knee", { 0, -0.7, 0 } }, { "Foot", "LowerLeg", "Ankle", { 0, -0.7, 0 } } }) do
		table.insert(LIMBS, { s[1] .. x[1], if x[2]:find("Torso") then x[2] else s[1] .. x[2], s[1] .. x[3], x[4], if x[1] == "Hand" or x[1] == "Foot" then { 1, 0.3, 1 } else { 1, 1.2, 1 } })
	end
end
local function character()
	local m, parts = new("Model"), {}
	local function part(name, size, cf)
		local p = new("MeshPart")
		p.Name, p.Size, p.CFrame, p.Parent = name, roblox.Vector3.new(table.unpack(size)), cf, m
		parts[name] = p
		return p
	end
	part("HumanoidRootPart", { 2, 2, 1 }, roblox.CFrame.new())
	for _, l in ipairs(LIMBS) do
		local up = parts[l[2]]
		local at = roblox.CFrame.new(table.unpack(l[4]))
		local down = if l[1]:find("Torso") or l[1] == "Head" then 1 else -1
		local p = part(l[1], l[5], up.CFrame * at * roblox.CFrame.new(0, down * l[5][2] / 2, 0))
		for i, o in ipairs({ up, p }) do
			local a = new("Attachment")
			a.Name, a.CFrame, a.Parent = l[3] .. "RigAttachment", if i == 1 then at else roblox.CFrame.new(0, -down * l[5][2] / 2, 0), o
		end
		local j = new("Motor6D")
		j.Name, j.Part0, j.Part1, j.Parent = l[3], up, p, p
	end
	new("Humanoid").Parent = m
	local hat, handle, weld = new("Accessory"), new("MeshPart"), new("Weld")
	handle.Name, handle.Size, handle.CFrame, handle.Parent = "Handle", roblox.Vector3.new(1, 1, 1), parts.Head.CFrame * roblox.CFrame.new(0, 0.8, 0), hat
	weld.Part0, weld.Part1, weld.Parent = handle, parts.Head, handle
	hat.Parent = m
	raw[m].props.PrimaryPart = parts.HumanoidRootPart
	return m
end
function Methods.Players.GetHumanoidDescriptionFromOutfitId(_, id)
	task.wait(0.2)
	if M.offline then error("HTTP 503") end
	assert(type(id) == "number", "outfit id must be a number")
	return new("HumanoidDescription")
end
function Methods.Players.CreateHumanoidModelFromDescription(_, d, rig)
	assert(M.typeof(d) == "Instance" and rig == roblox.Enum.HumanoidRigType.R15, "bad arguments")
	task.wait(0.2)
	return character()
end
Methods.InsertService = {
	LoadAsset = function(_, id)
		task.wait(0.05)
		if M.offline then error("HTTP 503") end
		local box, tool = new("Model"), new("Tool")
		for _, n in ipairs({ "Handle", "Shield" }) do
			local p = new("MeshPart")
			p.Name, p.Size, p.Parent = n, roblox.Vector3.new(0.4, 4, 0.4), tool
		end
		new("Script").Parent = tool.Handle
		tool.Parent = box
		return box
	end,
}
Methods.Player = {
	Kick = function(self, why) M.kicks = M.kicks or {} table.insert(M.kicks, { self.Name, why }) M.removePlayer(self) end,
	GetRankInGroup = function() return 0 end, GetRankInGroupAsync = function() return 0 end, IsInGroup = function() return false end, LoadCharacter = function() end, LoadCharacterAsync = function() end, RequestStreamAroundAsync = function() end,
	IsFriendsWith = function() return false end, IsFriendsWithAsync = function() return false end, GetMouse = function() return nil end, DistanceFromCharacter = function(self, p) return (self.Character.PrimaryPart.Position - p).Magnitude end, HasAppearanceLoaded = function() return true end,
}
-- data stores with JSON-like restrictions and failure injection
M.stores = {}
M.storeFail = 0
local function deep(v) if type(v) ~= "table" then return v end local o = {} for k, x in pairs(v) do o[k] = deep(x) end return o end
local function storeCheck(v, path)
	local t = M.typeof(v)
	if t == "number" and (v ~= v or v == math.huge or v == -math.huge) then error("DataStore can't hold " .. tostring(v) .. " at " .. path) end
	if t == "table" then
		local n, s = 0, 0
		for k, x in pairs(v) do if type(k) == "number" then n += 1 else s += 1 end storeCheck(x, path .. "." .. tostring(k)) end
		if n > 0 and (s > 0 or #v ~= n) then error("DataStore: mixed or sparse table at " .. path) end
	elseif t ~= "number" and t ~= "string" and t ~= "boolean" and t ~= "nil" then error("DataStore can't hold " .. t .. " at " .. path) end
end
local function mayFail() if M.storeDown or M.storeFail > 0 then M.storeFail = math.max(0, M.storeFail - 1) error("502: API Services rejected request") end end
local function makeStore(name, class)
	local key = class .. name
	if M.stores[key] then return M.stores[key] end
	local s = new(class)
	raw[s].data = {}
	M.stores[key] = s
	return s
end
local G = {}
function G:GetAsync(k) mayFail() if M.yieldStores then task.wait(0.1) end return deep(raw[self].data[k]) end
function G:SetAsync(k, v) mayFail() storeCheck(v, k) raw[self].data[k] = deep(v) return "v1" end
function G:RemoveAsync(k) mayFail() local o = raw[self].data[k] raw[self].data[k] = nil return o end
function G:UpdateAsync(k, f)
	mayFail()
	if M.yieldStores then task.wait(0.1) end
	local v = f(deep(raw[self].data[k]), nil)
	if v == nil then return nil end
	storeCheck(v, k)
	raw[self].data[k] = deep(v)
	return deep(v)
end
function G:IncrementAsync(k, n) raw[self].data[k] = (raw[self].data[k] or 0) + n return raw[self].data[k] end
Methods.GlobalDataStore, Methods.DataStore = G, G
Methods.OrderedDataStore = setmetatable({
	SetAsync = function(self, k, v) mayFail() assert(type(v) == "number" and v == math.floor(v) and v >= 0 and v < 2 ^ 63, "ordered store needs a whole number") raw[self].data[k] = v end,
	GetSortedAsync = function(self, asc, n)
		mayFail()
		local list = {}
		for k, v in pairs(raw[self].data) do table.insert(list, { key = k, value = v }) end
		table.sort(list, function(a, b) return if asc then a.value < b.value else a.value > b.value end)
		return { GetCurrentPage = function() local o = {} for i = 1, math.min(n, #list) do o[i] = list[i] end return o end, IsFinished = true }
	end,
}, { __index = G })
Methods.DataStoreService = {
	GetDataStore = function(_, n) if M.noStores then error("You must publish this place to the web to access DataStore.") end return makeStore(n, "DataStore") end,
	GetOrderedDataStore = function(_, n) if M.noStores then error("You must publish this place to the web to access DataStore.") end return makeStore(n, "OrderedDataStore") end,
	GetRequestBudgetForRequestType = function() return 100 end,
}
Methods.MarketplaceService = {
	UserOwnsGamePassAsync = function(_, uid, id) return M.owned and M.owned[id] == true end,
	PromptProductPurchase = function(_, p, id) M.prompt = { p, id } end, PromptGamePassPurchase = function(_, p, id) M.prompt = { p, id } end,
	GetProductInfo = function(_, id) return { PriceInRobux = 99 } end, GetProductInfoAsync = function(_, id) return { PriceInRobux = 99 } end,
}
Methods.PolicyService = { GetPolicyInfoForPlayerAsync = function(_, p) return M.policy or { ArePaidRandomItemsRestricted = false, IsPaidItemTradingAllowed = true } end }
M.subs = {}
Methods.MessagingService = {
	PublishAsync = function(_, topic, data) for _, f in ipairs(M.subs[topic] or {}) do task.spawn(f, { Data = wire(data, topic), Sent = M.epoch + M.now }) end end,
	SubscribeAsync = function(_, topic, f) M.subs[topic] = M.subs[topic] or {} table.insert(M.subs[topic], f) return { Disconnect = function() end } end,
}
local guid = 0
Methods.HttpService = { GenerateGUID = function() guid += 1 return string.format("%08X-%04X-4000-8000-%012X", guid * 7919 % 0xFFFFFFFF, guid, guid) end, JSONEncode = function(_, t) return serde.encode("json", t) end, JSONDecode = function(_, s) return serde.decode("json", s) end }
Methods.TweenService = { Create = function(_, inst, info, goal)
	for k, v in pairs(goal) do local kind = member(raw[inst].class, k) if not kind then error("tween: " .. k .. " is not a property of " .. raw[inst].class, 2) end checkType(raw[inst].class, k, v, kind) end
	local t = new("Tween") raw[t].target, raw[t].goal, raw[t].time = inst, goal, info.Time return t end, GetValue = function(_, a) return a end }
Methods.CollectionService = {
	GetTagged = function(_, tag) local o = {} for _, d in ipairs(game:GetDescendants()) do if raw[d].tags[tag] then table.insert(o, d) end end return o end, AddTag = function(_, i, t) raw[i].tags[t] = true end, HasTag = function(_, i, t) return raw[i].tags[t] == true end,
	GetInstanceAddedSignal = function(self, t) return signalOf(self, "added_" .. t) end, GetInstanceRemovedSignal = function(self, t) return signalOf(self, "removed_" .. t) end }
Methods.Debris = { AddItem = function(_, i, t) task.delay(t or 10, function() i:Destroy() end) end }
Methods.ContextActionService = { BindAction = function(_, n, f) M.actions = M.actions or {} M.actions[n] = f end, UnbindAction = function(_, n) if M.actions then M.actions[n] = nil end end, BindActionAtPriority = function(_, n, f) M.actions = M.actions or {} M.actions[n] = f end, SetTitle = function() end, SetPosition = function() end }
Methods.UserInputService = { IsKeyDown = function() return false end, GetMouseLocation = function() return roblox.Vector2.new(640, 360) end, GetLastInputType = function() return roblox.Enum.UserInputType.MouseMovement end, IsMouseButtonPressed = function() return false end, GetGamepadConnected = function() return false end, IsGamepadButtonDown = function() return false end }
Methods.GuiService = { IsTenFootInterface = function() return false end, GetGuiInset = function() return roblox.Vector2.new(0, 58), roblox.Vector2.new() end }
Methods.StarterGui = { SetCore = function() end, SetCoreGuiEnabled = function() end }
Methods.SoundService = { PlayLocalSound = function() end }
Methods.ContentProvider = { PreloadAsync = function() end }
Methods.TextService = { GetTextSize = function(_, s, size) return roblox.Vector2.new(#s * size * 0.5, size) end }
Methods.TextChatService = { DisplaySystemMessage = function() end }
Methods.TextChannel = { DisplaySystemMessage = function() end }
Methods.AnalyticsService = { LogOnboardingFunnelStepEvent = function() end, LogEconomyEvent = function() end, LogCustomEvent = function() end, LogFunnelStepEvent = function() end, LogProgressionEvent = function() end }
Methods.VRService, Methods.HapticService = {}, { SetMotor = function() end, IsVibrationSupported = function() return false end }
Methods.BadgeService = {}
Methods.ReplicatedFirst = { RemoveDefaultLoadingScreen = function() end }

local runShared = { Heartbeat = M.signal(), Stepped = M.signal(), RenderStepped = M.signal(), PreRender = M.signal(), PreSimulation = M.signal(), PostSimulation = M.signal() }
M.binds = {}
local function runService(isServer)
	local s = new("RunService")
	local p = raw[s].props
	for k, v in pairs(runShared) do p[k] = v end
	p.IsServer = function() return isServer end
	p.IsClient = function() return not isServer end
	p.IsStudio = function() return M.studio ~= false end
	p.IsRunning = function() return true end
	p.BindToRenderStep = function(_, n, _, f) M.binds[n] = f end
	p.UnbindFromRenderStep = function(_, n) M.binds[n] = nil end
	return s
end
local serverRun, clientRun = runService(true), runService(false)

-- PLAYERS -----------------------------------------------------------------------------------------------
function M.makeCharacter(player, pos)
	local ch = new("Model")
	ch.Name = player.Name
	local hum = new("Humanoid") hum.Parent = ch
	raw[hum].props.Health, raw[hum].props.MaxHealth = 100, 100
	raw[hum].props.RigType = roblox.Enum.HumanoidRigType.R15
	for _, n in ipairs({ "HumanoidRootPart", "Head", "RightHand", "UpperTorso", "LowerTorso", "LeftFoot" }) do
		local p = new("Part") p.Name = n p.Size = roblox.Vector3.new(2, 2, 1) p.CFrame = roblox.CFrame.new(pos or roblox.Vector3.new(0, 12, 700)) p.Parent = ch
	end
	ch.PrimaryPart = ch:FindFirstChild("HumanoidRootPart")
	ch.Parent = workspace
	raw[player].props.Character = ch
	signalOf(player, "CharacterAdded"):Fire(ch)
	return ch
end
function M.addPlayer(name, userId, isLocal)
	local p = new("Player")
	raw[p].props.Name, raw[p].props.DisplayName, raw[p].props.UserId = name, name, userId
	raw[p].props.AccountAge = 400
	raw[p].props.MembershipType = roblox.Enum.MembershipType.None
	for _, f in ipairs({ { "PlayerGui", "PlayerGui" }, { "Backpack", "Backpack" }, { "PlayerScripts", "PlayerScripts" } }) do local x = new(f[1]) x.Name = f[2] x.Parent = p end
	if isLocal then M.localPlayer = p raw[service("Players")].props.LocalPlayer = p end
	p.Parent = service("Players")
	signalOf(service("Players"), "PlayerAdded"):Fire(p)
	return p
end
function M.removePlayer(p)
	signalOf(service("Players"), "PlayerRemoving"):Fire(p)
	p.Parent = nil
end

-- LOADING SCRIPTS -------------------------------------------------------------------------------------------
function M.typeof(v)
	if type(v) == "table" then
		local mt = getmetatable(v)
		if mt == InstMeta then return "Instance" end
		if mt == Signal then return "RBXScriptSignal" end
	end
	return realTypeof(v)
end
local osShim = { clock = function() return M.now end, time = function(t) return if t then os.time(t) else math.floor(M.epoch + M.now) end, date = function(f, t) return os.date(f, t or math.floor(M.epoch + M.now)) end }
local function env(isServer)
	local run = if isServer then serverRun else clientRun
	local g = setmetatable({ GetService = function(_, n) return if n == "RunService" then run else service(n) end }, { __index = game, __type = "Instance" })
	raw[g] = raw[game]
	local e = {
		game = g, workspace = workspace, task = task, typeof = M.typeof, os = osShim, tick = function() return M.epoch + M.now end, time = function() return M.now end,
		Instance = { new = function(class, parent) if parent ~= nil then error("don't use the parent argument") end if class == "RunService" or class == "Player" then error("can't create " .. class) end return new(class) end },
		print = function(...) if M.verbose then print("[" .. (if isServer then "S" else "C") .. "]", ...) end end,
		warn = function(...) table.insert(M.warnings, table.concat({ ... }, " ")) if M.verbose then print("WARN", ...) end end,
		TweenInfo = { new = function(t, s, d, r, rev, dl) return { Time = t or 1 } end },
		RaycastParams = { new = function() return {} end }, OverlapParams = { new = function() return {} end },
		Random = { new = function(seed) local s = (seed or 7) % 2147483647 + 1 local r = {} function r:NextNumber(a, b) s = s * 48271 % 2147483647 local x = s / 2147483647 return if a then a + (b - a) * x else x end function r:NextInteger(a, b) return math.floor(self:NextNumber() * (b - a + 1)) + a end function r:NextUnitVector() return roblox.Vector3.new(self:NextNumber(-1, 1), self:NextNumber(-1, 1), self:NextNumber(-1, 1)).Unit end return r end },
		Font = roblox.Font or { new = function() return {} end, fromEnum = function() return {} end, fromName = function() return {} end },
		DateTime = { now = function() return { UnixTimestamp = math.floor(M.epoch + M.now) } end },
	}
	for _, k in ipairs({ "Vector3", "Vector2", "CFrame", "Color3", "UDim2", "UDim", "Enum", "ColorSequence", "ColorSequenceKeypoint", "NumberSequence", "NumberSequenceKeypoint", "NumberRange", "Rect", "Region3", "Ray", "BrickColor", "PhysicalProperties" }) do e[k] = roblox[k] end
	for _, k in ipairs({ "math", "table", "string", "coroutine", "bit32", "utf8", "buffer", "debug", "vector", "assert", "error", "ipairs", "pairs", "next", "pcall", "xpcall", "select", "tostring", "tonumber", "type", "unpack", "setmetatable", "getmetatable", "rawget", "rawset", "rawequal", "rawlen" }) do e[k] = getfenv(1)[k] end
	e._G, e.shared = {}, {}
	return e
end
M.sources = {}
local loaded = { [true] = {}, [false] = {} }
function M.run(script, isServer)
	local e = env(isServer)
	e.script = script
	e.require = function(m)
		if not raw[m] or raw[m].class ~= "ModuleScript" then error("require needs a ModuleScript, got " .. M.typeof(m) .. " " .. tostring(m), 2) end
		local cache = loaded[isServer]
		if cache[m] == nil then
			cache[m] = "loading"
			local r = M.run(m, isServer)
			if r == nil then error("Module " .. m:GetFullName() .. " did not return a value") end
			cache[m] = r
		elseif cache[m] == "loading" then
			error("cyclic require of " .. m:GetFullName(), 2)
		end
		return cache[m]
	end
	setmetatable(e, { __index = function(_, k) error("undefined global " .. tostring(k), 2) end })
	local fn = luauLib.load(M.sources[script], { debugName = script:GetFullName(), environment = e, injectGlobals = false })
	return fn()
end

-- project tree: mirrors default.project.json rules (init files, .server / .client suffixes)
function M.mount(parent, name, path)
	local function leaf(p, n, file)
		local class, nm = "ModuleScript", n:gsub("%.luau$", "")
		if nm:match("%.server$") then class, nm = "Script", nm:gsub("%.server$", "") elseif nm:match("%.client$") then class, nm = "LocalScript", nm:gsub("%.client$", "") end
		local s = new(class)
		s.Name = nm
		M.sources[s] = fs.readFile(file)
		s.Parent = p
		return s
	end
	if fs.isFile(path) then return leaf(parent, name, path) end
	local hasInit = fs.isFile(path .. "/init.luau")
	local folder = new(if hasInit then "ModuleScript" else "Folder")
	folder.Name = name
	if hasInit then M.sources[folder] = fs.readFile(path .. "/init.luau") end
	for _, entry in ipairs(fs.readDir(path)) do if entry ~= "init.luau" then M.mount(folder, entry, path .. "/" .. entry) end end
	folder.Parent = parent
	return folder
end

-- TIME ------------------------------------------------------------------------------------------------------
function M.step(dt)
	M.now += dt
	local due = {}
	for i = #queue, 1, -1 do if queue[i].time <= M.now then table.insert(due, table.remove(queue, i)) end end
	table.sort(due, function(a, b) return a.time < b.time end)
	for _, q in ipairs(due) do if coroutine.status(q.co) == "suspended" then resume(q.co, table.unpack(q.args, 1, q.args.n)) end end
	runShared.Stepped:Fire(M.now, dt)
	runShared.Heartbeat:Fire(dt)
	if M.localPlayer then
		for _, f in pairs(table.clone(M.binds)) do task.spawn(f, dt) end
		runShared.RenderStepped:Fire(dt)
	end
end
function M.advance(seconds, dt)
	dt = dt or 1 / 10
	for _ = 1, math.ceil(seconds / dt) do M.step(dt) end
end
function M.takeErrors() local e = M.errors M.errors = {} return e end

-- EXPORT ------------------------------------------------------------------------------------------------------
function M.dumpParts(rootInst)
	local out = {}
	for _, d in ipairs(rootInst:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 0.99 and raw[d].class ~= "Terrain" then
			local cf, s, c = d.CFrame, d.Size, d.Color
			local shape = if raw[d].class == "WedgePart" then "Wedge" elseif raw[d].class == "CornerWedgePart" then "Corner" else (raw[d].props.Shape or roblox.Enum.PartType.Block).Name
			if d:FindFirstChildOfClass("SpecialMesh") then shape = "Ellipsoid" end
			local comps = { cf:GetComponents() }
			table.insert(out, { s = shape, z = { s.X, s.Y, s.Z }, c = { c.R, c.G, c.B }, k = if d.CanCollide then 1 else nil, m = if d.Material then d.Material.Name else "Plastic", a = d.Transparency, f = comps })
		end
	end
	return out
end
local GUI_PROPS = { "Name", "Visible", "BackgroundTransparency", "ZIndex", "LayoutOrder", "Rotation", "Text", "TextSize", "TextTransparency", "TextWrapped", "RichText", "ClipsDescendants" }
function M.dumpGui(root)
	local function num2(u) return { u.X.Scale, u.X.Offset, u.Y.Scale, u.Y.Offset } end
	local function col(c) return { c.R, c.G, c.B } end
	local function walk(i)
		local r = raw[i]
		local o = { c = r.class, k = {} }
		if i:IsA("GuiObject") then
			for _, p in ipairs(GUI_PROPS) do if member(r.class, p) then o[p] = i[p] end end
			o.size, o.pos, o.anchor, o.bg = num2(i.Size), num2(i.Position), { i.AnchorPoint.X, i.AnchorPoint.Y }, col(i.BackgroundColor3)
			o.auto = i.AutomaticSize and i.AutomaticSize.Name or "None"
			if member(r.class, "TextColor3") then o.tc, o.xa, o.ya = col(i.TextColor3), i.TextXAlignment and i.TextXAlignment.Name or "Center", i.TextYAlignment and i.TextYAlignment.Name or "Center" end
			if r.class == "ScrollingFrame" then o.scroll = true end
			if r.class == "ViewportFrame" then
				local cam = i.CurrentCamera
				o.parts = M.dumpParts(i)
				o.cam = { cam.CFrame:GetComponents() }
				o.dark = i.Ambient.R < 0.5
				return o
			end
		elseif r.class == "UICorner" then o.r = { i.CornerRadius.Scale, i.CornerRadius.Offset }
		elseif r.class == "UIStroke" then o.t, o.col, o.mode, o.a, o.en = i.Thickness, col(i.Color), i.ApplyStrokeMode.Name, i.Transparency, i.Enabled
		elseif r.class == "UIGradient" then
			o.rot, o.stops, o.tr = i.Rotation, {}, {}
			for _, k in ipairs(i.Color.Keypoints) do table.insert(o.stops, { k.Time, k.Value.R, k.Value.G, k.Value.B }) end
			if r.props.Transparency then for _, k in ipairs(i.Transparency.Keypoints) do table.insert(o.tr, { k.Time, k.Value }) end end
		elseif r.class == "UIPadding" then o.p = { i.PaddingLeft.Offset, i.PaddingRight.Offset, i.PaddingTop.Offset, i.PaddingBottom.Offset }
		elseif r.class == "UIListLayout" then o.gap, o.dir, o.ha, o.va = i.Padding.Offset, i.FillDirection.Name, i.HorizontalAlignment.Name, i.VerticalAlignment and i.VerticalAlignment.Name or "Top"
		elseif r.class == "UIGridLayout" then o.cell, o.gap = num2(i.CellSize), num2(i.CellPadding)
		elseif r.class == "UIScale" then o.s = i.Scale
		elseif r.class == "UIAspectRatioConstraint" then o.ar = i.AspectRatio
		end
		for _, c in ipairs(r.children) do if c:IsA("GuiObject") or c.ClassName:sub(1, 2) == "UI" then table.insert(o.k, walk(c)) end end
		return o
	end
	local out = { c = "ScreenGui", k = {} }
	for _, c in ipairs(raw[root].children) do if c:IsA("GuiObject") then table.insert(out.k, walk(c)) end end
	return out
end
return M
