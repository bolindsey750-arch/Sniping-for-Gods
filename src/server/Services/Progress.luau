--!nonstrict
-- Everything a player spends Glory or Stars on, plus selling, travel, ascending and charms.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local Formulas = require(Shared.Formulas)
local NumberFormat = require(Shared.NumberFormat)
local Heightmap = require(Shared.Heightmap)
local SniperForge = require(Shared.SniperForge)
local Cfg = Shared.Config
local Upgrades, Snipers, Zones, Charms = require(Cfg.Upgrades), require(Cfg.Snipers), require(Cfg.Zones), require(Cfg.Charms)
local Economy, Quests = require(Cfg.Economy), require(Cfg.Quests)
local Scenery = require(script.Parent.Parent.World.Scenery)

local Progress = {}
local S: any

-- RIFLE IN HAND -----------------------------------------------------------------------------------
function Progress.giveSniper(p)
	local char = p.player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	for _, holder in ipairs({ char, p.player:FindFirstChildOfClass("Backpack") }) do
		for _, t in ipairs(holder:GetChildren()) do
			if t:IsA("Tool") then t:Destroy() end
		end
	end
	local model = SniperForge.build(p.data.sniper, p.data.skin)
	model:ScaleTo(0.8)
	local tool = Instance.new("Tool")
	tool.Name = "Sniper"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.ManualActivationOnly = true
	tool.ToolTip = Snipers.Info[p.data.sniper].name
	tool.Grip = CFrame.new(0, -0.1, 0.1) * CFrame.Angles(math.rad(-18), 0, 0)
	for _, part in ipairs(model:GetChildren()) do part.Parent = tool end
	tool:SetAttribute("MuzzleZ", model:GetAttribute("MuzzleZ") * 0.8)
	model:Destroy()
	tool.Parent = p.player:FindFirstChildOfClass("Backpack")
	hum:EquipTool(tool)
end

local function dress(p, char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	hum.WalkSpeed = S.Data.stats(p).walk
	hum.JumpHeight = 9
	if p.passes.VIP then hum.DisplayName = "👑 " .. p.player.DisplayName end
	Progress.giveSniper(p)
	if p.passes.Trail then
		local root = char:WaitForChild("HumanoidRootPart", 10)
		if root then
			local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
			a0.Position, a1.Position = Vector3.new(0, 1.4, 0.4), Vector3.new(0, -1.8, 0.4)
			a0.Parent, a1.Parent = root, root
			local trail = Instance.new("Trail")
			trail.Attachment0, trail.Attachment1 = a0, a1
			local keys = {}
			for i = 0, 6 do keys[i + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 7, 0.7, 1)) end
			trail.Color = ColorSequence.new(keys)
			trail.Transparency = NumberSequence.new(0.2, 1)
			trail.Lifetime = 0.8
			trail.LightEmission = 0.5
			trail.Parent = root
		end
	end
end

function Progress.teleport(p, cf: CFrame)
	local char = p.player.Character
	if not char then return end
	pcall(function() p.player:RequestStreamAroundAsync(cf.Position, 3) end)
	if p.player.Character == char then
		char:PivotTo(cf)
		Net.Event:FireClient(p.player, "arrived")
	end
end

-- TUTORIAL (steps 0..5; 5 = finished) -----------------------------------------------------------------
local STEP = { capture = 0, capture3 = 1, place = 2, upgrade = 3, sniper = 4 }
function Progress.tutorial(p, what: string)
	if STEP[what] ~= p.data.tut then return end
	p.data.tut += 1
	S.Data.touch(p, "tut")
	if p.data.tut == 5 then
		S.Data.reward(p, { glory = 500, luckPotions = 1 })
		S.Data.notify(p, "🎓 Training complete! +500 Glory and a Luck Potion.", "good")
	end
end

-- CHARMS, SKINS ------------------------------------------------------------------------------------------
local function indexCount(data)
	local n = 0
	for _ in pairs(data.index) do n += 1 end
	return n
end
Progress.indexCount = indexCount
local UNLOCK = {
	clover = function(d) local n = 0 for _ in pairs(d.relics) do n += 1 end return n >= 6 end,
	eagle = function(d) return d.stat.halos >= 500 end,
	hourglass = function(d) return d.stat.minutes >= 300 end,
	idol = function(d) return indexCount(d) >= 25 end,
	comet = function(d)
		if d.stat.divinePlus > 0 then return true end
		local Gods = require(Cfg.Gods)
		for id in pairs(d.index) do if Gods.Info[id].rarity == "Mythical" then return true end end
		return false
	end,
	crown = function(d) return d.rebirths >= 5 end,
}
function Progress.checkUnlocks(p)
	local d = p.data
	for id, test in pairs(UNLOCK) do
		if not d.charms[id] and test(d) then
			d.charms[id] = true
			S.Data.touch(p, "charms")
			S.Data.notify(p, Charms.Info[id].icon .. " Charm unlocked: " .. Charms.Info[id].name, "rare")
		end
	end
	if not d.skins.phantom and d.stat.legendaryPlus >= 25 then
		d.skins.phantom = true
		S.Data.touch(p, "skins")
		S.Data.notify(p, "👻 Phantom skin unlocked!", "rare")
	end
	if not d.skins.trophy and indexCount(d) >= 40 then
		d.skins.trophy = true
		S.Data.touch(p, "skins")
		S.Data.notify(p, "🏆 Trophy skin unlocked!", "rare")
	end
	if d.stat.captures >= 1 then Progress.tutorial(p, "capture") end
	if d.stat.captures >= 3 then Progress.tutorial(p, "capture3") end
end

function Progress.refreshWalk(p)
	local char = p.player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = S.Data.stats(p).walk end
end

function Progress.onJoin(p)
	local player = p.player
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	for _, name in ipairs({ "Glory", "Captures" }) do
		local v = Instance.new("StringValue")
		v.Name = name
		v.Parent = ls
	end
	ls.Parent = player
	p.leaderstats = ls
	player:SetAttribute("Captures", p.data.stat.captures)
	player:SetAttribute("Rebirths", p.data.rebirths)
	player:SetAttribute("VIP", p.passes.VIP == true)
	player.CharacterAdded:Connect(function(char) dress(p, char) end)
	if player.Character then task.spawn(dress, p, player.Character) end
	Progress.checkUnlocks(p)
end

local LIFTS = { summit = "olympus", foot = false, sky = "celestial", shore = false }

function Progress.init(services) S = services end
function Progress.start()
	task.spawn(function()
		while true do
			task.wait(2)
			for _, p in pairs(S.Data.all()) do
				if p.ready and p.leaderstats then
					p.leaderstats.Glory.Value = NumberFormat.short(p.data.glory)
					p.leaderstats.Captures.Value = NumberFormat.short(p.data.stat.captures)
				end
			end
		end
	end)

	local A = S.Actions
	-- count: 1, 10, or 0 for "as many as I can afford"
	A.on("upgrade", { "id", "int" }, function(p, id, count)
		local u = Upgrades.Info[id]
		if not u or (count ~= 0 and count ~= 1 and count ~= 10) then return false, "Unknown upgrade" end
		local bought = 0
		local limit = if count == 0 then 100 else count
		while bought < limit do
			local level = p.data.upgrades[id] or 0
			if level >= u.max or not S.Data.spend(p, Formulas.upgradeCost(id, level)) then break end
			p.data.upgrades[id] = level + 1
			bought += 1
		end
		if bought == 0 then
			return false, if (p.data.upgrades[id] or 0) >= u.max then "Already maxed!" else "Not enough Glory"
		end
		S.Data.touch(p, "upgrades")
		S.Quests.report(p, "upgrade", bought)
		if id == "walk" then Progress.refreshWalk(p) end
		Progress.tutorial(p, "upgrade")
		return true, bought
	end, 0.05)
	A.on("starUpgrade", { "id" }, function(p, id)
		local u = Upgrades.Stars[id]
		if not u then return false, "Unknown perk" end
		local level = p.data.stars[id] or 0
		if level >= u.max then return false, "Already maxed!" end
		local cost = u.cost(level)
		if p.data.starsLeft < cost then return false, "Not enough Stars" end
		p.data.starsLeft -= cost
		p.data.stars[id] = level + 1
		S.Data.touch(p, "stars", "starsLeft")
		if id == "starSlots" then S.Base.rebuild(p) end
		return true, 1
	end)
	A.on("buySniper", { "id" }, function(p, id)
		local info = Snipers.Info[id]
		if not info or info.attuned then return false, "Not sold here" end
		if p.data.snipers[id] then return false, "Already yours" end
		local previous = Snipers.Order[info.order - 1]
		if previous and not p.data.snipers[previous] then return false, "Buy the " .. Snipers.Info[previous].name .. " first" end
		if not S.Data.spend(p, info.price) then return false, "Not enough Glory" end
		p.data.snipers[id] = true
		p.data.sniper = id
		S.Data.touch(p, "snipers", "sniper")
		Progress.giveSniper(p)
		Progress.tutorial(p, "sniper")
		return true, info.name .. " is yours!"
	end, 0.3)
	A.on("equipSniper", { "id" }, function(p, id)
		if not p.data.snipers[id] then return false, "You don't own that" end
		p.data.sniper = id
		S.Data.touch(p, "sniper")
		Progress.giveSniper(p)
		return true
	end, 0.3)
	A.on("equipSkin", { "id" }, function(p, id)
		local skin = Snipers.Skins[id]
		if not skin then return false, "Unknown skin" end
		if not (p.data.skins[id] or (skin.pass and p.passes[skin.pass])) then return false, "You don't own that skin" end
		p.data.skin = id
		S.Data.touch(p, "skin")
		Progress.giveSniper(p)
		return true
	end, 0.3)
	A.on("buyZone", { "id" }, function(p, id)
		local z = Zones.Info[id]
		if not z then return false, "Unknown place" end
		if p.data.zones[id] then return false, "Already unlocked" end
		local previous = Zones.Order[z.order - 1]
		if previous and not p.data.zones[previous] then return false, "Unlock " .. Zones.Info[previous].name .. " first" end
		if p.data.rebirths < z.rebirths then return false, "Ascend " .. z.rebirths .. "x to enter" end
		if not S.Data.spend(p, z.price) then return false, "Not enough Glory" end
		p.data.zones[id] = true
		S.Data.touch(p, "zones")
		return true, z.name .. " unlocked!"
	end, 0.3)
	A.on("travel", { "id" }, function(p, id)
		if id == "base" then
			Progress.teleport(p, S.Base.spawnCFrame(p))
			return true
		elseif id == "plaza" then
			Progress.teleport(p, CFrame.new(0, 24, -14))
			return true
		end
		local z = Zones.Info[id]
		if not z then return false, "Unknown place" end
		if not p.data.zones[id] then return false, "Unlock " .. z.name .. " first" end
		local a = z.arrive
		local y = if z.sky then 336 else Heightmap.height(a.X, a.Z) + 5
		Progress.teleport(p, CFrame.lookAt(Vector3.new(a.X, y, a.Z), Vector3.new(z.center.X, y, z.center.Z)))
		return true
	end, 1)
	A.on("visit", { "int" }, function(p, userId)
		for _, q in pairs(S.Data.all()) do
			if q.userId == userId and q.ready then
				Progress.teleport(p, S.Base.spawnCFrame(q))
				return true
			end
		end
		return false, "That player left"
	end, 1)
	A.on("lift", { "id" }, function(p, id)
		if LIFTS[id] == nil then return false, "Unknown lift" end
		if LIFTS[id] and not p.data.zones[LIFTS[id]] then return false, "Unlock " .. Zones.Info[LIFTS[id]].name .. " first" end
		-- lifts only work when you are standing at one
		local root = p.player.Character and p.player.Character:FindFirstChild("HumanoidRootPart")
		local other = ({ summit = "foot", foot = "summit", sky = "shore", shore = "sky" })[id]
		if not root or (root.Position - Scenery.Lifts[other].Position).Magnitude > 60 then return false, "Stand on the lift" end
		Progress.teleport(p, Scenery.Lifts[id])
		return true
	end, 1)

	A.on("sell", { "ids" }, function(p, uids)
		local total, n = 0, 0
		for _, uid in ipairs(uids) do
			local e = p.data.gods[uid]
			local placed = false
			for _, x in pairs(p.data.placed) do if x == uid then placed = true end end
			if e and not e.k and not placed and not S.Trade.isOffered(p, uid) then
				total += Formulas.sellValue(e)
				n += 1
				S.Data.removeGod(p, uid)
			end
		end
		if n == 0 then return false, "Nothing to sell. Locked and placed gods are safe." end
		S.Data.addGlory(p, total)
		S.Quests.report(p, "sell", n)
		return true, { count = n, glory = total }
	end, 0.3)
	A.on("lock", { "id", "bool" }, function(p, uid, on)
		local e = p.data.gods[uid]
		if not e then return false, "You don't have that god" end
		if S.Trade.isOffered(p, uid) then return false, "That god is in a trade" end
		e.k = if on then true else nil
		S.Data.touchGod(p, uid)
		return true
	end)

	A.on("rebirth", {}, function(p)
		local d = p.data
		local cost = Formulas.rebirthCost(d.rebirths)
		if d.glory < cost then return false, "You need " .. NumberFormat.short(cost) .. " Glory" end
		if S.Trade.isTrading(p) then return false, "Finish your trade first" end
		local stars = Formulas.rebirthStars(d.rebirths)
		-- resets: Glory, Glory upgrades and regular snipers. Keeps: gods, base, zones, perks, seasonal snipers.
		d.glory = Upgrades.Stars.starHead.value(d.stars.starHead or 0)
		d.upgrades = {}
		local kept = { wooden = true }
		for id in pairs(d.snipers) do
			if Snipers.Info[id] and Snipers.Info[id].attuned then kept[id] = true end
		end
		d.snipers, d.sniper = kept, "wooden"
		d.rebirths += 1
		d.starsLeft += stars
		S.Data.touch(p, "glory", "upgrades", "snipers", "sniper", "rebirths", "starsLeft")
		p.player:SetAttribute("Rebirths", d.rebirths)
		Progress.giveSniper(p)
		Progress.refreshWalk(p)
		Progress.checkUnlocks(p)
		Net.Event:FireAllClients("announce", { kind = "rebirth", by = p.player.DisplayName, count = d.rebirths })
		return true, stars
	end, 2)

	A.on("charm", { "id", "bool" }, function(p, id, on)
		local d = p.data
		if not Charms.Info[id] or not d.charms[id] then return false, "You don't have that charm" end
		local at = table.find(d.charmsOn, id)
		if on then
			if at then return true end
			if #d.charmsOn >= Formulas.charmSlots(d, p.passes) then
				return false, if Formulas.charmSlots(d, p.passes) == 0 then "Ascend once to unlock charms" else "All charm slots are full"
			end
			table.insert(d.charmsOn, id)
		elseif at then
			table.remove(d.charmsOn, at)
		end
		S.Data.touch(p, "charmsOn")
		return true
	end)
	A.on("potion", { "id" }, function(p, kind)
		if kind ~= "luck" and kind ~= "glory" then return false, "Unknown potion" end
		if p.data.potions[kind] < 1 then return false, "You're out of those" end
		p.data.potions[kind] -= 1
		p.data.boosts[kind] = math.max(p.data.boosts[kind] or 0, os.time()) + Economy.BoostSeconds
		S.Data.touch(p, "potions", "boosts")
		return true, if kind == "luck" then "🍀 x2 luck for 15 minutes!" else "🧪 x2 Glory for 15 minutes!"
	end, 0.3)
	A.on("setting", { "id", "bool" }, function(p, key, on)
		if type(p.data.settings[key]) ~= "boolean" then return false, "Unknown setting" end
		p.data.settings[key] = on
		S.Data.touch(p, "settings")
		return true
	end)
	A.on("relic", { "id" }, function(p, zone)
		local info = Quests.Relics[zone]
		if not info then return false, "Unknown relic" end
		if p.data.relics[zone] then return false, "You already found this one" end
		local island = workspace:FindFirstChild("Island")
		local folder = island and island:FindFirstChild(zone)
		local model = folder and folder:FindFirstChild("Relic")
		local core = model and model:FindFirstChild("Relic")
		local root = p.player.Character and p.player.Character:FindFirstChild("HumanoidRootPart")
		if not core or not root or (core.Position - root.Position).Magnitude > 22 then return false, "Get closer" end
		p.data.relics[zone] = true
		S.Data.touch(p, "relics")
		S.Data.reward(p, { minutes = 10, stars = 1 })
		Progress.checkUnlocks(p)
		return true, info.icon .. " You found the " .. info.name .. "! +1 Star"
	end, 0.5)
end

return Progress
