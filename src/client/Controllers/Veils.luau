--!nonstrict
-- The shimmering veil in front of every zone this player hasn't opened yet, and the player's doors (prompts).
local ProximityPromptService = game:GetService("ProximityPromptService")
local TweenService = game:GetService("TweenService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PartKit = require(Shared.PartKit)
local NumberFormat = require(Shared.NumberFormat)
local Zones = require(Shared.Config.Zones)
local State = require(script.Parent.State)
local Sounds = require(script.Parent.Sounds)
local Veils = {}
local veils = {}

local function refresh()
	local nextOne = true
	for i, id in ipairs(Zones.Order) do
		local v = veils[id]
		if v and State.data.zones[id] then
			veils[id] = nil
			v.label:Destroy()
			Sounds.play("big")
			TweenService:Create(v.part, TweenInfo.new(1.4, Enum.EasingStyle.Quad), { Transparency = 1, CFrame = v.part.CFrame + Vector3.new(0, 60, 0) }):Play()
			task.delay(1.5, function() v.part:Destroy() end)
		elseif v then
			v.label.Enabled = nextOne -- only the next zone shows its price
			nextOne = false
		end
	end
end
function Veils.start(open)
	local folder = Instance.new("Folder")
	folder.Name = "Veils"
	folder.Parent = workspace
	for i, id in ipairs(Zones.Order) do
		if not State.data.zones[id] then
			local z = Zones.Info[id]
			local h = 13 * z.scale + 14
			local part = PartKit.part(folder, { size = Vector3.new(2 * Zones.HalfWidth, h, 1), cf = CFrame.new(0, z.floor + h / 2, -z.distance + Zones.Lanes + 9 + z.scale * 3), color = z.color, mat = "ForceField", alpha = 0.1 })
			local bb = Instance.new("BillboardGui")
			bb.Size, bb.LightInfluence, bb.AlwaysOnTop, bb.MaxDistance = UDim2.fromOffset(260, 60), 0, true, 1500
			bb.StudsOffsetWorldSpace = Vector3.new(0, h * 0.62, 0)
			local l = Instance.new("TextLabel")
			l.Size, l.BackgroundTransparency, l.Font, l.TextSize, l.TextColor3 = UDim2.fromScale(1, 1), 1, Enum.Font.FredokaOne, 18, Color3.new(1, 1, 1)
			l.Text = "🔒 " .. z.name .. "\n💎 " .. NumberFormat.short(z.price)
			l.TextStrokeTransparency = 0.2
			l.Parent = bb
			bb.Parent = part
			veils[id] = { part = part, label = bb }
		end
	end
	refresh()
	State.on("zones", refresh)
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local panel = prompt:GetAttribute("Panel")
		if panel then open(panel) end
	end)
end
return Veils
