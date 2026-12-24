--!nonstrict
-- Client entry point: loading screen, then controllers, then interface.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui"):WaitForChild("Interface")
local UI = gui:WaitForChild("UI")
local Controllers = script.Parent:WaitForChild("Controllers")

-- we bring our own backpack and player list (retry: the core scripts may not be ready yet)
task.spawn(function()
	for _ = 1, 20 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
		end)
		if ok then break end
		task.wait(0.5)
	end
end)

ReplicatedStorage:WaitForChild("Shared")
local cover = Instance.new("Frame")
cover.Name = "Loading"
cover.Size = UDim2.fromScale(1, 1)
cover.BackgroundColor3 = Color3.fromHex("5B3FD6")
cover.ZIndex = 100
cover.Parent = gui
local grad = Instance.new("UIGradient")
grad.Color = ColorSequence.new(Color3.fromHex("8FD3FF"), Color3.fromHex("8B5CFF"))
grad.Rotation = 90
grad.Parent = cover
local function coverText(text, size, y, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, -20, 0, size + 10)
	l.AnchorPoint = Vector2.new(0.5, 0.5)
	l.Position = UDim2.fromScale(0.5, y)
	l.Font = Enum.Font.FredokaOne
	l.Text, l.TextSize, l.TextColor3 = text, size, color
	l.ZIndex = 101
	local s = Instance.new("UIStroke")
	s.Thickness, s.Color = 4, Color3.fromHex("2B1B54")
	s.Parent = l
	l.Parent = cover
	return l
end
local small = workspace.CurrentCamera.ViewportSize.Y < 500
coverText("🎯", if small then 60 else 110, 0.3, Color3.new(1, 1, 1))
coverText("SNIPING FOR GODS", if small then 38 else 72, 0.5, Color3.fromHex("FFE27A"))
local status = coverText("Raising the island...", if small then 18 else 26, 0.64, Color3.new(1, 1, 1))

while not ReplicatedStorage:GetAttribute("ServerReady") do task.wait(0.1) end
status.Text = "Waking the gods..."
local State = require(Controllers.State)
local Net = require(ReplicatedStorage.Shared.Net)
local hello
while not hello do
	local ok, success, result = pcall(function() return Net.Action:InvokeServer("hello") end)
	if ok and success then hello = result else task.wait(1) end
end
State.start(hello)

local Sounds, Effects, GodView, Sniper, BaseView, Ambience = require(Controllers.Sounds), require(Controllers.Effects), require(Controllers.GodView), require(Controllers.Sniper), require(Controllers.BaseView), require(Controllers.Ambience)
local BossView = require(Controllers.BossView)
local Notices, Panels, Hud, Tutorial = require(UI.Notices), require(UI.Panels), require(UI.Hud), require(UI.Tutorial)
State.emitReward = function() end
Sounds.start()
Effects.start()
Notices.start(gui)
Panels.start(gui)
GodView.start()
BossView.start()
Sniper.start()
BaseView.start()
local hud = Hud.build(gui, Panels.open)
Ambience.start(Panels.open)
Tutorial.start(gui, hud)
require(UI.BossBar).start(gui)
-- everything that listens is ready, so start receiving
State.listen()

-- a little hit marker when a shot lands
local Kit = require(UI.Kit)
Net.Event.OnClientEvent:Connect(function(name, m)
	if name == "hit" and State.hitmark then State.hitmark(Color3.fromHex(if m.crit then "FF7AE0" elseif m.halo then "FFD23F" else "FFFFFF")) end
end)

-- keep the chat window clear of our menu, and tag VIPs
local TextChatService = game:GetService("TextChatService")
local chat = TextChatService:FindFirstChildOfClass("ChatWindowConfiguration")
if chat then
	chat.HeightScale, chat.WidthScale = 0.6, 0.75
	-- on PC the free corner is bottom left, under the menu; on phones the thumbstick lives there
	if not game:GetService("UserInputService").TouchEnabled then chat.VerticalAlignment = Enum.VerticalAlignment.Bottom end
end
TextChatService.OnIncomingMessage = function(message: TextChatMessage)
	local speaker = message.TextSource and Players:GetPlayerByUserId(message.TextSource.UserId)
	if speaker and speaker:GetAttribute("VIP") then
		local props = Instance.new("TextChatMessageProperties")
		props.PrefixText = '<font color="#FFC93C">[👑 VIP]</font> ' .. message.PrefixText
		return props
	end
	return nil
end

Kit.tween(cover, 0.5, { BackgroundTransparency = 1 })
for _, l in ipairs(cover:GetChildren()) do
	if l:IsA("TextLabel") then Kit.tween(l, 0.3, { TextTransparency = 1 }) l.UIStroke.Enabled = false end
end
task.delay(0.6, function() cover:Destroy() end)

if State.memoryOnly then
	State.toast("Studio test: saving is off, so progress resets when you stop.", "info")
end
if State.offline then
	-- welcome back!
	local NumberFormat = require(ReplicatedStorage.Shared.NumberFormat)
	local C = Kit.C
	local win
	win = Kit.window(gui, "🌙 Welcome back!", C.purple, 460, 300, function() win.frame:Destroy() State.act("claimOffline") end)
	win.frame.Visible = true
	Sniper.blockScopeWhile(function() return win.frame.Parent ~= nil end)
	Kit.label({ Text = "Your gods worked for " .. NumberFormat.time(State.offline.seconds), TextSize = 21, Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 10), TextXAlignment = Enum.TextXAlignment.Center, Parent = win.body })
	Kit.label({ Text = "💎 " .. NumberFormat.short(State.offline.amount), TextSize = 52, Size = UDim2.new(1, 0, 0, 70), Position = UDim2.fromOffset(0, 54), TextXAlignment = Enum.TextXAlignment.Center, Parent = win.body })
	Kit.button({ parent = win.body, text = "Collect!", size = UDim2.new(1, -80, 0, 62), pos = UDim2.fromOffset(40, 142), color = C.green, textSize = 28, onClick = function()
		win.frame:Destroy()
		local ok, got = State.act("claimOffline")
		if ok then State.emitReward("🌙 Welcome back!", got) end
	end })
	local v = workspace.CurrentCamera.ViewportSize
	win.scale.Scale = math.clamp(v.Y / 720, 0.6, 1.3)
end
