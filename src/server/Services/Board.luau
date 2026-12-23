--!nonstrict
-- Global leaderboards shown on the boards around the island.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NumberFormat = require(Shared.NumberFormat)
local Scenery = require(script.Parent.Parent.World.Scenery)
local Board = {}
local S: any
local stores, names = {}, {}
local MEDAL = { "🥇", "🥈", "🥉" }
-- Glory can be far bigger than the whole numbers these stores hold, so its logarithm is stored.
local KEYS = {
	glory = { get = function(d) return math.floor(math.log10(d.totalGlory + 1) * 1e10) end, show = function(v) return NumberFormat.short(10 ^ (v / 1e10) - 1) end },
	captures = { get = function(d) return d.stat.captures end, show = NumberFormat.short },
	rebirths = { get = function(d) return d.rebirths end, show = NumberFormat.short },
}
local function nameOf(userId: number): string
	if not names[userId] then
		local ok, n = pcall(function() return Players:GetNameFromUserIdAsync(userId) end)
		names[userId] = if ok then n else "Player"
	end
	return names[userId]
end
local function write(key, rows)
	local lines = {}
	for i, r in ipairs(rows) do table.insert(lines, string.format("%s  %s  <font color=\"#FFD23F\">%s</font>", MEDAL[i] or (i .. "."), r.name, r.text)) end
	if #lines == 0 then lines = { "Be the first!" } end
	for _, label in ipairs(Scenery.Boards[key] or {}) do label.Text = table.concat(lines, "\n") end
end
local function publish(p)
	for key, k in pairs(KEYS) do
		local v = k.get(p.data)
		if stores[key] and v > 0 then pcall(function() stores[key]:SetAsync(tostring(p.userId), v) end) end
	end
end
function Board.refresh()
	for key, k in pairs(KEYS) do
		local rows = {}
		if stores[key] then
			local ok, page = pcall(function() return stores[key]:GetSortedAsync(false, 10):GetCurrentPage() end)
			if ok then for _, e in ipairs(page) do table.insert(rows, { name = nameOf(tonumber(e.key) or 0), text = k.show(e.value) }) end end
		end
		if #rows == 0 then -- no saved scores yet: show who is here
			local list = {}
			for _, p in pairs(S.Data.all()) do if p.ready and k.get(p.data) > 0 then table.insert(list, { v = k.get(p.data), name = p.player.DisplayName }) end end
			table.sort(list, function(a, b) return a.v > b.v end)
			for i = 1, math.min(10, #list) do table.insert(rows, { name = list[i].name, text = k.show(list[i].v) }) end
		end
		write(key, rows)
	end
end
function Board.onLeave(p) if not S.Data.MemoryOnly then task.spawn(publish, p) end end
function Board.init(services) S = services end
function Board.start()
	if not S.Data.MemoryOnly then
		for key in pairs(KEYS) do
			local ok, st = pcall(function() return DataStoreService:GetOrderedDataStore("SFG_Top_" .. key) end)
			if ok then stores[key] = st end
		end
	end
	task.spawn(function()
		task.wait(8)
		while true do
			if not S.Data.MemoryOnly then for _, p in pairs(S.Data.all()) do if p.ready then publish(p) end end end
			Board.refresh()
			task.wait(120)
		end
	end)
end
return Board
