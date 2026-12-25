--!nonstrict
-- Loads the weapons and other gear the gods carry (official Roblox gear, see GodModels) and shares them with
-- every client through ReplicatedStorage.Gear. Scripts and sounds are removed: only the shape and its sparkles are used.
local InsertService = game:GetService("InsertService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Registry = require(ReplicatedStorage.Shared.GodRegistry)
local People = require(ReplicatedStorage.Shared.Config.People)
local Gear = {}
local WORKERS, TRIES = 5, 3

local function clean(part: BasePart, name: string)
	for _, x in ipairs(part:GetDescendants()) do
		if not (x:IsA("SpecialMesh") or x:IsA("SurfaceAppearance") or x:IsA("Decal") or x:IsA("Fire") or x:IsA("ParticleEmitter")) then x:Destroy() end
	end
	part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery, part.Massless = false, false, false, false, true
	local m = Instance.new("Model")
	m.Name = name
	part.Parent = m
	m.PrimaryPart = part
	return m
end
local function load(id: number, wantShield: boolean, folder)
	local box = InsertService:LoadAsset(id)
	local tool = box:FindFirstChildWhichIsA("Tool", true) :: Tool
	local handle = tool:FindFirstChild("Handle") :: BasePart
	if wantShield then
		local best: BasePart? = nil
		for _, p in ipairs(tool:GetDescendants()) do
			if p:IsA("BasePart") and p ~= handle and (not best or p.Size.Magnitude > best.Size.Magnitude) then best = p end
		end
		if best then clean(best, "shield" .. id).Parent = folder end
	end
	local m = clean(handle, tostring(id))
	m:SetAttribute("Grip", tool.Grip)
	m.Parent = folder
	box:Destroy()
end

function Gear.start()
	local folder = Instance.new("Folder")
	folder.Name = "Gear"
	folder.Parent = ReplicatedStorage
	local list, shields = {}, {}
	local looks = {}
	for _, look in pairs(People) do table.insert(looks, look) end
	for _, god in pairs(Registry.Info) do table.insert(looks, god.look) end
	for _, look in ipairs(looks) do
		for _, x in ipairs({ look.r or 0, look.l or 0 }) do
			local id = if type(x) == "table" then x.shield else x
			if type(x) == "table" then shields[id] = true end
			if id ~= 0 and not table.find(list, id) then table.insert(list, id) end
		end
	end
	local busy = WORKERS
	for _ = 1, WORKERS do
		task.spawn(function()
			while #list > 0 do
				local id = table.remove(list) :: number
				for try = 1, TRIES do
					local ok, err = pcall(load, id, shields[id] == true, folder)
					if ok then break end
					if try == TRIES then warn("[Gear] could not load " .. id .. ": " .. tostring(err)) else task.wait(try * 2) end
				end
			end
			busy -= 1
			if busy == 0 then folder:SetAttribute("Done", true) end -- what isn't there now won't come
		end)
	end
end
return Gear
