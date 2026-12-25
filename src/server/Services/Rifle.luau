--!nonstrict
-- Rifles and zones: buying them, holding them, and getting around.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local SniperForge = require(Shared.SniperForge)
local Layout = require(Shared.Layout)
local Snipers = require(Shared.Config.Snipers)
local Zones = require(Shared.Config.Zones)
local Rifle = {}
local S: any

function Rifle.give(p)
	local char = p.player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	for _, holder in ipairs({ char, p.player:FindFirstChildOfClass("Backpack") }) do
		for _, t in ipairs(holder:GetChildren()) do if t:IsA("Tool") then t:Destroy() end end
	end
	local model = SniperForge.build(p.data.sniper)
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
local function teleport(p, cf: CFrame)
	local char = p.player.Character
	if char and char.PrimaryPart then char:PivotTo(cf) end
end
local function dress(p, char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	hum.WalkSpeed = 24
	hum.JumpHeight = 8
	task.wait(0.1)
	teleport(p, Layout.spawn())
	Rifle.give(p)
end
function Rifle.onJoin(p)
	p.player.CharacterAdded:Connect(function(char) dress(p, char) end)
	if p.player.Character then task.spawn(dress, p, p.player.Character) end
end

function Rifle.init(services) S = services end
function Rifle.start()
	local A = S.Actions
	A.on("buySniper", { "id" }, function(p, id)
		local info = Snipers.Info[id]
		if not info then return false, "Unknown rifle" end
		if p.data.snipers[id] then return false, "You already own it" end
		local before = Snipers.Order[info.order - 1]
		if before and not p.data.snipers[before] then return false, "Buy the " .. Snipers.Info[before].name .. " first" end
		if not S.Data.spend(p, info.price) then return false, "Not enough Glory" end
		p.data.snipers[id] = true
		p.data.sniper = id
		S.Data.touch(p, "snipers", "sniper")
		Rifle.give(p)
		return true, info.name .. " is yours!"
	end, 0.3)
	A.on("equipSniper", { "id" }, function(p, id)
		if not p.data.snipers[id] then return false, "You don't own it yet" end
		p.data.sniper = id
		S.Data.touch(p, "sniper")
		Rifle.give(p)
		return true
	end, 0.3)
	A.on("unlockZone", { "id" }, function(p, id)
		local z = Zones.Info[id]
		if not z then return false, "Unknown zone" end
		if p.data.zones[id] then return false, "Already open" end
		local before = Zones.Order[z.order - 1]
		if before and not p.data.zones[before] then return false, "Open " .. Zones.Info[before].name .. " first" end
		if not S.Data.spend(p, z.price) then return false, "Not enough Glory" end
		p.data.zones[id] = true
		S.Data.touch(p, "zones")
		return true, z.name .. " is open!"
	end, 0.3)
	A.on("go", { "id" }, function(p, where)
		if where == "temple" then
			if not p.plot then return false, "You have no temple on this server" end
			teleport(p, Layout.plot(p.plot) * CFrame.new(0, 4, -32) * CFrame.Angles(0, math.pi, 0))
		else
			teleport(p, Layout.spawn())
		end
		return true
	end, 0.8)
	A.on("setting", { "id", "int" }, function(p, key, value)
		local now = p.data.settings[key]
		if now == nil then return false end
		if type(now) == "boolean" then p.data.settings[key] = value == 1 else p.data.settings[key] = math.clamp(value, 1, 5) end
		S.Data.touch(p, "settings")
		return true
	end)
	A.on("tutorial", { "int" }, function(p, step)
		if step > p.data.tut and step <= 9 then
			p.data.tut = step
			S.Data.touch(p, "tut")
		end
		return true
	end)
end
return Rifle
