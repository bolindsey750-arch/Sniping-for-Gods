--!nonstrict
-- Seasonal events: which are running, event tokens, and the event shop.
local Lighting = game:GetService("Lighting")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Seasons = require(Shared.Config.Seasons)
local Gods = require(Shared.Config.Gods)
local Snipers = require(Shared.Config.Snipers)
local Charms = require(Shared.Config.Charms)
local Bases = require(Shared.Config.Bases)
local Season = {}
local S: any
local active, forced = {}, nil
local GRASS = Color3.fromHex("6CC24A")

function Season.active() return active end
-- The season whose tokens, quests and shop are in use.
function Season.mainId(): string?
	local first = active[1]
	if not first then return nil end
	return Seasons.Info[first].parent or first
end
-- The season that decides decorations (Christmas wins over winter).
function Season.lookId(): string?
	return active[#active]
end

function Season.evaluate()
	local list = {}
	if forced then
		if forced ~= "none" then
			local parent = Seasons.Info[forced].parent
			if parent then table.insert(list, parent) end
			table.insert(list, forced)
		end
	else
		for _, id in ipairs(Seasons.Order) do
			if Seasons.isActive(id, os.time()) then table.insert(list, id) end
		end
	end
	if table.concat(list, ",") == table.concat(active, ",") and Season.applied then return end
	active = list
	Season.applied = true
	Season.applyLook()
	for _, p in pairs(S.Data.all()) do if p.ready then S.Quests.refresh(p) end end
	Net.Event:FireAllClients("season", Season.snapshot())
end
function Season.force(id: string?)
	forced = id
	Season.evaluate()
end

function Season.snapshot()
	local main = Season.mainId()
	return { active = active, main = main, look = Season.lookId(), ends = if main and not forced then Seasons.endsAt(Season.lookId(), os.time()) else nil }
end

function Season.applyLook()
	local look = Season.lookId()
	local info = look and Seasons.Info[look]
	workspace.Terrain:SetMaterialColor(Enum.Material.Grass, info and info.grass or GRASS)
	workspace.Terrain:SetMaterialColor(Enum.Material.LeafyGrass, info and info.grass or Color3.fromHex("4FA83D"))
	local island = workspace:FindFirstChild("Island")
	if island then
		for _, d in ipairs(island:GetDescendants()) do
			if d:IsA("BasePart") and d:GetAttribute("Leaf") then
				local base = d:GetAttribute("BaseColor")
				if not base then
					base = d.Color
					d:SetAttribute("BaseColor", base)
				end
				d.Color = if info and info.leaf then base:Lerp(info.leaf, 0.72) else base
			end
		end
	end
	Lighting:SetAttribute("Night", info ~= nil and info.night == true)
end

function Season.addTokens(p, amount: number)
	local main = Season.mainId()
	if not main then return end
	p.data.tokens[main] = (p.data.tokens[main] or 0) + amount
	S.Data.touch(p, "tokens")
	S.Quests.report(p, "token", amount)
end
function Season.onCapture(p, tier: number)
	Season.addTokens(p, if tier >= 7 then 25 elseif tier >= 5 then 8 elseif tier >= 3 then 2 else 1)
end

-- Capture every god of a season for a one-time reward.
function Season.checkSet(p)
	for _, id in ipairs(active) do
		if not p.data.sets[id] then
			local all = true
			for _, god in ipairs(Gods.BySeason[id] or {}) do if not p.data.index[god] then all = false end end
			if all then
				p.data.sets[id] = true
				S.Data.touch(p, "sets")
				S.Data.reward(p, Seasons.SetReward)
				S.Data.notify(p, "🏆 " .. Seasons.Info[id].name .. " collection complete! +10 Stars", "rare")
			end
		end
	end
end

function Season.onJoin(p) end
function Season.init(services) S = services end
function Season.start()
	Season.evaluate()
	task.spawn(function()
		while true do
			task.wait(60)
			Season.evaluate()
		end
	end)
	S.Actions.on("seasonBuy", { "id" }, function(p, id)
		local main = Season.mainId()
		if not main then return false, "No event is running" end
		local info = Seasons.Info[main]
		local d = p.data
		local function pay(price)
			if (d.tokens[main] or 0) < price then return false end
			d.tokens[main] -= price
			S.Data.touch(p, "tokens")
			return true
		end
		if id == "sniper" and info.sniper then
			if d.snipers[info.sniper] then return false, "Already yours" end
			if not pay(Seasons.SniperPrice) then return false, "Not enough " .. info.token end
			d.snipers[info.sniper] = true
			S.Data.touch(p, "snipers")
			return true, Snipers.Info[info.sniper].name .. " is yours forever!"
		elseif id == "charm" and info.charm then
			if d.charms[info.charm] then return false, "Already yours" end
			if not pay(Seasons.CharmPrice) then return false, "Not enough " .. info.token end
			d.charms[info.charm] = true
			S.Data.touch(p, "charms")
			return true, Charms.Info[info.charm].name .. " is yours forever!"
		elseif string.sub(id, 1, 6) == "decor_" then
			local decor = string.sub(id, 7)
			local sold = false
			for _, sid in ipairs(active) do if Seasons.Info[sid].decor == decor then sold = true end end
			if not sold then return false, "Not sold right now" end
			if d.decor[decor] then return false, "Already yours" end
			if not pay(Seasons.DecorPrice) then return false, "Not enough " .. info.token end
			d.decor[decor] = true
			S.Data.touch(p, "decor")
			return true, Bases.Decor[decor].name .. " is yours forever!"
		end
		for _, item in ipairs(Seasons.Shop) do
			if item.id == id then
				if not pay(item.price) then return false, "Not enough " .. info.token end
				S.Data.reward(p, item.give)
				return true, "Bought " .. item.name .. "!"
			end
		end
		return false, "Not sold here"
	end, 0.2)
end
return Season
