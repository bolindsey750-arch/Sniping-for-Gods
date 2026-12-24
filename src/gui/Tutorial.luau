--!nonstrict
-- Five quick steps, taught by doing. Progress lives on the server.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Kit = require(script.Parent.Kit)
local Panels = require(script.Parent.Panels)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local State = require(Client.Controllers.State)
local GodView = require(Client.Controllers.GodView)
local Sniper = require(Client.Controllers.Sniper)
local C = Kit.C
local Tutorial = {}
local touch = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
local STEPS = {
	[0] = { "🎯 Shoot that god!", if touch then "Point the middle of the screen at it and tap FIRE" else "Point at it and click. Right-click or press Q to use your scope", "god" },
	[1] = { "😇 Aim for the gold halo", "It does double damage. Capture 3 gods!", "god" },
	[2] = { "🏠 Fill your base", "Open Base and tap Place best. Your gods earn Glory for you!", "Base" },
	[3] = { "⚡ Buy an upgrade", "Open Upgrade and spend your Glory", "Upgrades" },
	[4] = { "🛒 Get the Basic Sniper", "Keep capturing until you can afford it, then open the Shop", "Shop" },
}
function Tutorial.start(gui, hud)
	if State.data.tut >= 5 then return end
	local f = Kit.make("Frame", { Name = "Tutorial", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 46), Size = UDim2.fromOffset(470, 66), BackgroundColor3 = C.white, Parent = gui, ZIndex = 8 })
	Kit.corner(f, 18)
	Kit.stroke(f, C.green, 4)
	local scale = Kit.make("UIScale", { Parent = f })
	local title = Kit.label({ TextSize = 21, Size = UDim2.new(1, -90, 0, 26), Position = UDim2.fromOffset(16, 5), Parent = f, ZIndex = 9 })
	local text = Kit.label({ TextSize = 14, TextColor3 = C.soft, TextWrapped = true, Size = UDim2.new(1, -90, 0, 32), Position = UDim2.fromOffset(16, 30), Parent = f, ZIndex = 9 })
	local step = Kit.label({ TextSize = 26, TextColor3 = C.green, Size = UDim2.fromOffset(66, 66), Position = UDim2.new(1, -72, 0, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = f, ZIndex = 9 })
	local arrow = Kit.label({ Text = "👈", TextSize = 46, Size = UDim2.fromOffset(60, 60), Visible = false, Parent = gui, ZIndex = 9, TextXAlignment = Enum.TextXAlignment.Center })
	local goal = hud:FindFirstChild("Goal", true)
	local function draw()
		local s = STEPS[State.data.tut]
		if not s then
			if goal then goal.Visible = true end
			f:Destroy()
			arrow:Destroy()
			return
		end
		title.Text, text.Text, step.Text = s[1], s[2], (State.data.tut + 1) .. "/5"
		Kit.pop(title, 1.2)
	end
	State.on("tut", function() if f.Parent then draw() end end)
	draw()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not f.Parent then conn:Disconnect() return end
		local v = workspace.CurrentCamera.ViewportSize
		scale.Scale = math.clamp(math.min(v.X / 1280, v.Y / 720), 0.6, 1.4)
		if goal then goal.Visible = false end
		local fight = gui:FindFirstChild("BossBar")
		f.Visible = Panels.current == nil and not Sniper.scoped and not (fight and fight.Visible)
		local s = STEPS[State.data.tut]
		if not s then return end
		if fight and fight.Visible then arrow.Visible = false return end
		local bob = math.sin(os.clock() * 6) * 8
		if s[3] == "god" then
			-- hover the pointer over the nearest god
			local best, bestD = nil, math.huge
			local cam = workspace.CurrentCamera
			for _, view in pairs(GodView.views) do
				local d = (view.pos - cam.CFrame.Position).Magnitude
				if d < bestD then best, bestD = view, d end
			end
			local p = best and cam:WorldToViewportPoint(best.pos + Vector3.new(0, 9, 0))
			arrow.Visible = p ~= nil and p.Z > 0 and Panels.current == nil
			arrow.Text = "👇"
			if p then arrow.Position = UDim2.fromOffset(p.X - 30, math.max(p.Y - 74, 116 * scale.Scale) + bob) end
		else
			-- menu buttons are named after their labels
			local button = hud:FindFirstChild(({ Base = "Base", Upgrades = "Upgrade", Shop = "Shop" })[s[3]], true)
			arrow.Visible = button ~= nil and Panels.current == nil and not Sniper.scoped and (s[3] ~= "Shop" or State.data.glory >= 350)
			arrow.Text = "👈"
			if button then arrow.Position = UDim2.fromOffset(button.AbsolutePosition.X + button.AbsoluteSize.X + 6 + bob, button.AbsolutePosition.Y + button.AbsoluteSize.Y / 2 + 28) end
		end
	end)
end
return Tutorial
