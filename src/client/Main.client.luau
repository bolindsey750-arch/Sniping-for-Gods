--!nonstrict
-- Client entry point: loading screen, then controllers, then interface.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Interface")
local UI = gui:WaitForChild("UI")
local Controllers = script.Parent:WaitForChild("Controllers")

task.spawn(function()
	for _ = 1, 20 do -- the core scripts may not be ready yet
		if pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false) end) then break end
		task.wait(0.5)
	end
end)

ReplicatedStorage:WaitForChild("Shared")
local cover = Instance.new("Frame")
cover.Name, cover.Size, cover.BackgroundColor3, cover.ZIndex, cover.Parent = "Loading", UDim2.fromScale(1, 1), Color3.new(1, 1, 1), 100, gui
local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new(Color3.fromHex("3A3180"), Color3.fromHex("120E2E"))
grad.Rotation = 90
grad.Parent = cover
local small = workspace.CurrentCamera.ViewportSize.Y < 500
local function text(t, size, y, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.Size, l.AnchorPoint, l.Position = 1, UDim2.new(1, -20, 0, size + 10), Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, y)
	l.Font, l.Text, l.TextSize, l.TextColor3, l.ZIndex = Enum.Font.FredokaOne, t, size, color, 101
	l.Parent = cover
	return l
end
text("🏛️", if small then 60 else 110, 0.3, Color3.new(1, 1, 1))
text("SNIPING FOR GODS", if small then 38 else 72, 0.5, Color3.fromHex("FFD87A"))
local status = text("Raising the pillars...", if small then 18 else 26, 0.64, Color3.new(1, 1, 1))

while not ReplicatedStorage:GetAttribute("ServerReady") do task.wait(0.1) end
status.Text = "Waking the gods..."
local State = require(Controllers.State)
local Net = require(ReplicatedStorage.Shared.Net)
State.listen()
local hello
while not hello do
	local ok, success, result = pcall(function() return Net.Action:InvokeServer("hello") end)
	if ok and success then hello = result else task.wait(1) end
end
State.start(hello)

require(Controllers.Sounds).start()
require(Controllers.Effects).start()
local Panels = require(UI.Panels)
Panels.start(gui)
-- temples may already have been sent, so the interface that listens for them comes first
require(Controllers.TempleView).start()
require(Controllers.Walkers).start(hello.walkers)
require(Controllers.Sniper).start()
require(UI.Reveal).start(gui)
require(UI.Hud).build(gui, Panels.open)
require(Controllers.Veils).start(Panels.open)

task.wait(0.4)
cover:Destroy()
if hello.away then
	local N = require(ReplicatedStorage.Shared.NumberFormat)
	State.toast("Your gods earned 💎 " .. N.short(hello.away.glory) .. " while you were away", "good")
end
