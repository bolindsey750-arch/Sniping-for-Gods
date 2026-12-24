--!nonstrict
-- The big health bar during a boss fight, the name of the next attack, and a red flash when you are hit.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Kit = require(script.Parent.Kit)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local State = require(Client.Controllers.State)
local BossView = require(Client.Controllers.BossView)
local NumberFormat = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").NumberFormat)
local Gods = require(game:GetService("ReplicatedStorage").Shared.Config.Gods)
local C, make, label = Kit.C, Kit.make, Kit.label
local Center = Enum.TextXAlignment.Center
local BossBar = {}

function BossBar.start(gui)
	local box = make("Frame", { Name = "BossBar", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 108), Size = UDim2.fromOffset(560, 112), Visible = false, Parent = gui })
	local scale = make("UIScale", { Parent = box })
	local name = label({ TextSize = 27, TextColor3 = C.white, Size = UDim2.new(1, 0, 0, 30), TextXAlignment = Center, Parent = box, stroke = 3 })
	local bar = Kit.bar({ parent = box, size = UDim2.new(1, 0, 0, 26), pos = UDim2.fromOffset(0, 32), color = C.red, back = Color3.fromHex("3A1430"), textSize = 17 })
	local you = Kit.bar({ parent = box, size = UDim2.fromOffset(220, 16), pos = UDim2.new(0.5, -110, 0, 63), color = C.green, back = Color3.fromHex("463473"), textSize = 13 })
	local move = label({ TextSize = 23, TextColor3 = C.yellow, Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 82), TextXAlignment = Center, Parent = box, stroke = 3 })
	local flash = make("Frame", { Name = "Hurt", BackgroundColor3 = C.red, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = gui, ZIndex = 0 })
	State.on("struck", function()
		flash.BackgroundTransparency = 0.45
		Kit.tween(flash, 0.5, { BackgroundTransparency = 1 })
	end)
	local shown
	local n = 0
	RunService.Heartbeat:Connect(function()
		n += 1
		if n % 8 ~= 0 then return end
		local v = BossView.current()
		box.Visible = v ~= nil
		if not v then shown = nil return end
		local size = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.clamp(size.Y / 760, 0.55, 1.2)
		box.Position = UDim2.new(0.5, 0, 0, 108 * scale.Scale)
		if shown ~= v.s.id then
			shown = v.s.id
			name.Text = if v.s.lair then Gods.Info[v.s.god].icon .. " " .. Gods.Info[v.s.god].name else "👹 GIANT " .. string.upper(Gods.Info[v.s.god].short)
			Kit.pop(name, 1.3)
		end
		bar(v.s.left / v.s.max, math.ceil(v.s.left) .. " hits left   " .. NumberFormat.time(math.max(0, v.s.ends - State.now())), true)
		local hum = Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then you(hum.Health / hum.MaxHealth, "❤️ " .. math.ceil(hum.Health), true) end
		local m = BossView.move
		if m and m.ends > State.now() then
			move.Text = m.name .. (if m.safe then "! Run to the GREEN circle!" else "! Get out of the red!")
		else
			move.Text = ""
		end
	end)
end
return BossBar
