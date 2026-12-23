--!nonstrict
-- Personal bases: plots, pedestals, themes, decorations, likes.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Formulas = require(Shared.Formulas)
local BaseLayout = require(Shared.BaseLayout)
local Bases = require(Shared.Config.Bases)
local Plots = require(script.Parent.Parent.World.Plots)

local Base = {}
local S: any
local owners = {} -- plot index -> profile
local folder

local function describe(p)
	return {
		name = p.player.DisplayName, userId = p.userId, level = p.data.baseLevel, theme = p.data.theme,
		slots = Formulas.slots(p.data, p.passes), decor = p.data.decorOn, likes = p.data.likes, vip = p.passes.VIP == true,
	}
end
-- What everyone's client needs to draw the gods in a base.
local function displayOf(p)
	local gods = {}
	for slot, uid in pairs(p.data.placed) do
		local e = p.data.gods[uid]
		if e then gods[slot] = { id = e.id, b = e.b } end
	end
	return { plot = p.plot, userId = p.userId, gods = gods }
end

function Base.rebuild(p)
	if not p.plot then return end
	Plots.build(folder, p.plot, describe(p))
	Net.Event:FireAllClients("base", displayOf(p))
end
function Base.refreshGods(p)
	if p.plot then Net.Event:FireAllClients("base", displayOf(p)) end
end
function Base.sendAll(p)
	for _, q in pairs(S.Data.all()) do
		if q.ready and q.plot then Net.Event:FireClient(p.player, "base", displayOf(q)) end
	end
end
function Base.spawnCFrame(p): CFrame
	return BaseLayout.plot(p.plot or 1) * CFrame.new(0, 4, -40) * CFrame.Angles(0, math.pi, 0)
end

function Base.onJoin(p)
	for i = 1, Bases.PlotCount do
		if not owners[i] then
			owners[i] = p
			p.plot = i
			break
		end
	end
	p.player:SetAttribute("Plot", p.plot)
	if not p.plot then
		warn("[Base] No free plot. Set this place's server size to " .. Bases.PlotCount .. " players.")
		S.Data.notify(p, "This server has no free bases. Your gods still earn Glory!", "info")
	end
	Base.fixSlots(p)
	Base.rebuild(p)
end
function Base.onLeave(p)
	if p.plot then
		owners[p.plot] = nil
		Plots.build(folder, p.plot, nil)
		Net.Event:FireAllClients("base", { plot = p.plot, userId = 0, gods = {} })
		p.plot = nil
	end
end

-- keep every placed god on a slot that exists
function Base.fixSlots(p)
	local max = Formulas.slots(p.data, p.passes)
	for slot in pairs(p.data.placed) do
		local n = tonumber(slot)
		if not n or n < 1 or n > max or n ~= math.floor(n) then p.data.placed[slot] = nil end
	end
end

function Base.place(p, uid: string, slot: number?): (boolean, string?)
	local entry = p.data.gods[uid]
	if not entry then return false, "You don't have that god" end
	if S.Trade.isOffered(p, uid) then return false, "That god is in a trade" end
	local max = Formulas.slots(p.data, p.passes)
	for _, placed in pairs(p.data.placed) do
		if placed == uid then return false, "Already on a pedestal" end
	end
	if not slot then
		for i = 1, max do
			if not p.data.placed[tostring(i)] then slot = i break end
		end
		if not slot then return false, "Your base is full. Upgrade it or remove a god." end
	end
	if slot < 1 or slot > max then return false, "That pedestal is locked" end
	p.data.placed[tostring(slot)] = uid
	S.Data.touch(p, "placed")
	Base.refreshGods(p)
	S.Progress.tutorial(p, "place")
	return true
end

function Base.init(services) S = services end
function Base.start()
	folder = Instance.new("Folder")
	folder.Name = "Bases"
	folder.Parent = workspace
	for i = 1, Bases.PlotCount do
		if not owners[i] then Plots.build(folder, i, nil) end
	end
	local A = S.Actions
	A.on("place", { "id", "int?" }, Base.place)
	A.on("unplace", { "id" }, function(p, uid)
		for slot, placed in pairs(p.data.placed) do
			if placed == uid then
				p.data.placed[slot] = nil
				S.Data.touch(p, "placed")
				Base.refreshGods(p)
				return true
			end
		end
		return false, "That god isn't placed"
	end)
	A.on("placeBest", {}, function(p)
		local list = {}
		for uid, e in pairs(p.data.gods) do
			if not S.Trade.isOffered(p, uid) then table.insert(list, { uid = uid, v = Formulas.godIncome(e) }) end
		end
		if #list == 0 then return false, "Capture a god first!" end
		table.sort(list, function(a, b) return if a.v == b.v then a.uid < b.uid else a.v > b.v end)
		local placed = {}
		for i = 1, math.min(#list, Formulas.slots(p.data, p.passes)) do placed[tostring(i)] = list[i].uid end
		p.data.placed = placed
		S.Data.touch(p, "placed")
		Base.refreshGods(p)
		S.Progress.tutorial(p, "place")
		return true, "Your best gods are on display!"
	end, 0.5)
	A.on("upgradeBase", {}, function(p)
		local nextLevel = Bases.Levels[p.data.baseLevel + 1]
		if not nextLevel then return false, "Your base is at max level!" end
		if not S.Data.spend(p, nextLevel.price) then return false, "Not enough Glory" end
		p.data.baseLevel += 1
		S.Data.touch(p, "baseLevel")
		Base.rebuild(p)
		S.Quests.report(p, "upgrade", 1)
		return true, "Base upgraded! " .. Formulas.slots(p.data, p.passes) .. " pedestals."
	end, 0.4)
	A.on("theme", { "id" }, function(p, id)
		local theme = Bases.Themes[id]
		if not theme then return false, "Unknown theme" end
		if not p.data.themes[id] then
			if not S.Data.spend(p, theme.price) then return false, "Not enough Glory" end
			p.data.themes[id] = true
		end
		p.data.theme = id
		S.Data.touch(p, "theme", "themes")
		Base.rebuild(p)
		return true, theme.name .. " theme on!"
	end, 0.4)
	A.on("buyDecor", { "id" }, function(p, id)
		local d = Bases.Decor[id]
		if not d or d.season then return false, "Not for sale here" end
		if p.data.decor[id] then return false, "Already yours" end
		if not S.Data.spend(p, d.price) then return false, "Not enough Glory" end
		p.data.decor[id] = true
		S.Data.touch(p, "decor")
		return true, d.name .. " unlocked!"
	end)
	A.on("setDecor", { "int", "id?" }, function(p, spot, id)
		if spot < 1 or spot > Bases.DecorSlots then return false, "Bad spot" end
		if id and not p.data.decor[id] then return false, "You don't own that" end
		p.data.decorOn[tostring(spot)] = id
		S.Data.touch(p, "decorOn")
		Base.rebuild(p)
		return true
	end, 0.4)
	A.on("like", { "int" }, function(p, userId)
		if userId == p.userId then return false, "You can't like your own base, sorry!" end
		local day = os.time() // 86400
		local liked = p.data.liked
		if liked.day ~= day then liked.day, liked.who = day, {} end
		if liked.who["u" .. userId] then return false, "You already liked this base today" end
		for _, q in pairs(S.Data.all()) do
			if q.userId == userId and q.ready then
				liked.who["u" .. userId] = true
				q.data.likes += 1
				S.Data.touch(q, "likes")
				S.Data.reward(q, { minutes = 0.5 })
				S.Data.reward(p, { minutes = 0.5 })
				S.Data.notify(q, "❤️ " .. p.player.DisplayName .. " liked your base!", "good")
				S.Quests.report(p, "like", 1)
				Base.rebuild(q)
				return true, "Liked! You both got a little Glory."
			end
		end
		return false, "That player left"
	end, 1)
	A.on("inspect", { "int" }, function(_, userId)
		for _, q in pairs(S.Data.all()) do
			if q.userId == userId and q.ready then
				local gods = {}
				for _, e in pairs(q.data.gods) do table.insert(gods, { id = e.id, b = e.b, z = e.z }) end
				local found = 0
				for _ in pairs(q.data.index) do found += 1 end
				return true, { name = q.player.DisplayName, userId = userId, gods = gods, found = found, rebirths = q.data.rebirths, captures = q.data.stat.captures, likes = q.data.likes, totalGlory = q.data.totalGlory, secrets = q.data.stat.secrets }
			end
		end
		return false, "That player left"
	end, 0.5)
end

return Base
