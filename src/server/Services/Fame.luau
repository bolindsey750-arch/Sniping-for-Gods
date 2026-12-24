--!nonstrict
-- Showing off: announces rare finds to everyone and keeps the Hall of Fame on the balcony.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Odds = require(Shared.Odds)
local NumberFormat = require(Shared.NumberFormat)
local Fame = { today = {} }
local S: any
local store
local boards = {}

local function write(which: string, lines) for _, l in ipairs(boards[which] or {}) do l.Text = table.concat(lines, "\n") end end
local function drawToday()
	local lines = {}
	for i, f in ipairs(Fame.today) do lines[i] = string.format("%d. %s  1 in %s\n%s", i, f.who, NumberFormat.short(f.odds), f.name) end
	write("today", if #lines > 0 then lines else { "The next legend\ncould be yours!" })
end
function Fame.feat(p, entry)
	local f = { who = p.player.DisplayName, userId = p.userId, name = Odds.name(entry), god = entry.g, size = entry.s, variant = entry.v, odds = entry.o }
	Net.Event:FireAllClients("feat", f)
	table.insert(Fame.today, f)
	table.sort(Fame.today, function(a, b) return a.odds > b.odds end)
	Fame.today[7] = nil
	drawToday()
end
function Fame.onJoin(p)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	for _, x in ipairs({ { "Rarest", "1 in" }, { "Gods", "" } }) do
		local v = Instance.new("StringValue")
		v.Name = x[1]
		v.Value = "-"
		v.Parent = ls
	end
	ls.Parent = p.player
end
local function publish(p)
	if store and p.data.stat.best >= 1 then
		pcall(function() store:SetAsync(tostring(p.userId), math.floor(math.min(p.data.stat.best, 9e15))) end)
	end
end
function Fame.onLeave(p) publish(p) end
function Fame.init(services) S = services end
function Fame.board(which: string, label: TextLabel)
	boards[which] = boards[which] or {}
	table.insert(boards[which], label)
end
function Fame.start()
	for _, l in ipairs(workspace:GetDescendants()) do
		if l:IsA("TextLabel") and l:GetAttribute("Board") then Fame.board(l:GetAttribute("Board"), l) end
	end
	drawToday()
	if not S.Data.MemoryOnly then pcall(function() store = DataStoreService:GetOrderedDataStore("SFG_Rarest_v1") end) end
	task.spawn(function()
		while true do
			for _, p in pairs(S.Data.all()) do
				local ls = p.player:FindFirstChild("leaderstats")
				if p.ready and ls then
					ls.Rarest.Value = if p.data.stat.best > 0 then "1 in " .. NumberFormat.short(p.data.stat.best) else "-"
					ls.Gods.Value = tostring((Odds.collection(p.data.index)))
				end
			end
			task.wait(3)
		end
	end)
	task.spawn(function()
		while true do
			local lines = {}
			if store then
				for _, p in pairs(S.Data.all()) do if p.ready then publish(p) end end
				pcall(function()
					for i, row in ipairs(store:GetSortedAsync(false, 8):GetCurrentPage()) do
						local ok, name = pcall(function() return Players:GetNameFromUserIdAsync(tonumber(row.key) :: number) end)
						table.insert(lines, string.format("%d. %s  1 in %s", i, if ok then name else "?", NumberFormat.short(row.value)))
					end
				end)
			end
			write("ever", if #lines > 0 then lines else { "Written in the stars\nonce the game is live" })
			task.wait(90)
		end
	end)
end
return Fame
