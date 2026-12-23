--!nonstrict
-- Robux purchases. Passes are permanent, products are consumables. Everything is verified here.
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local RunService = game:GetService("RunService")
local Cfg = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Config.Store)
local Store = {}
local S: any
local passByKey, passById, productByKey, productById = {}, {}, {}, {}
for _, x in ipairs(Cfg.Passes) do passByKey[x.key] = x if x.id > 0 then passById[x.id] = x end end
for _, x in ipairs(Cfg.Products) do productByKey[x.key] = x if x.id > 0 then productById[x.id] = x end end
Store._productById, Store._passById = productById, passById

local function grantPass(p, key: string)
	if p.passes[key] then return end
	p.passes[key] = true
	S.Data.touch(p, "passes")
	if not p.ready then return end
	if key == "VIP" then
		p.player:SetAttribute("VIP", true)
		local hum = p.player.Character and p.player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.DisplayName = "👑 " .. p.player.DisplayName end
	end
	if key == "Slots10" or key == "VIP" then S.Base.rebuild(p) end
	S.Data.notify(p, "💖 Thank you! " .. passByKey[key].name .. " is active.", "good")
end
function Store.grantProduct(p, item)
	if item.boost then
		p.data.boosts[item.boost] = math.max(p.data.boosts[item.boost] or 0, os.time()) + item.seconds
		if item.luck then p.data.paidLuck = p.data.boosts.luck end
		S.Data.touch(p, "boosts")
	end
	if item.server then S.Events.run(item.server, item.seconds, p.player.DisplayName) end
	S.Data.notify(p, "💖 Thank you! " .. item.name .. " is active.", "good")
end

function Store.onJoin(p)
	for key, x in pairs(passByKey) do
		if x.id > 0 then
			for _ = 1, 3 do
				local ok, owns = pcall(function() return MarketplaceService:UserOwnsGamePassAsync(p.userId, x.id) end)
				if ok then
					if owns then grantPass(p, key) end
					break
				end
				task.wait(0.5)
			end
		end
	end
	local ok, policy = pcall(function() return PolicyService:GetPolicyInfoForPlayerAsync(p.player) end)
	-- if Roblox can't tell us, choose the careful answer
	p.canBuyLuck = ok and policy.ArePaidRandomItemsRestricted == false
	p.canTradePaid = ok and policy.IsPaidItemTradingAllowed == true
	if not ok and RunService:IsStudio() then p.canBuyLuck, p.canTradePaid = true, true end
	S.Data.touch(p, "canBuyLuck")
end

function Store.receipt(info): Enum.ProductPurchaseDecision
	local Decision = Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local p = player and S.Data.get(player)
	if not p or not p.ready then return Decision.NotProcessedYet end
	local item = productById[info.ProductId]
	if not item then
		warn("[Store] unknown product", info.ProductId)
		return Decision.NotProcessedYet
	end
	local receipts = p.data.receipts
	if not receipts[info.PurchaseId] then
		receipts[info.PurchaseId] = os.time()
		for id, t in pairs(receipts) do if os.time() - t > 86400 * 60 then receipts[id] = nil end end
		Store.grantProduct(p, item)
	end
	-- only tell Roblox "done" once the purchase is safely in the save
	return if S.Data.save(p) then Decision.PurchaseGranted else Decision.NotProcessedYet
end

function Store.init(services) S = services end
function Store.start()
	MarketplaceService.ProcessReceipt = Store.receipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, bought)
		local p, x = S.Data.get(player), passById[passId]
		if bought and p and p.ready and x then grantPass(p, x.key) end
	end)
	S.Actions.on("buyRobux", { "id" }, function(p, key)
		local pass, product = passByKey[key], productByKey[key]
		local item = pass or product
		if not item then return false, "Unknown item" end
		if pass and p.passes[key] then return false, "Already yours" end
		if item.luck and not p.canBuyLuck then return false, "Not available in your region" end
		if item.id == 0 then
			if not RunService:IsStudio() then return false, "Not available yet" end
			if pass then grantPass(p, key) else Store.grantProduct(p, item) end
			return true, "TEST purchase (Studio only)"
		end
		if pass then MarketplaceService:PromptGamePassPurchase(p.player, item.id) else MarketplaceService:PromptProductPurchase(p.player, item.id) end
		return true
	end, 0.5)
end
return Store
