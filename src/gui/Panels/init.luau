--!nonstrict
-- Opens and closes the windows. Every window is a module in this folder: { title, color, w, h, build(body, ctx) }.
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Kit = require(script.Parent.Kit)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local State = require(Client.Controllers.State)
local Sounds = require(Client.Controllers.Sounds)
local Sniper = require(Client.Controllers.Sniper)
local Panels = { current = nil :: string? }
local windows = {}
local gui, blocker

local function fit(win)
	local v = workspace.CurrentCamera.ViewportSize
	win.scale.Scale = math.min(1, (v.X - 20) / win.w, (v.Y - 24) / win.h)
end
function Panels.close()
	local win = Panels.current and windows[Panels.current]
	if not win then return end
	Panels.current = nil
	State.menuOpen = false
	win.frame.Visible, blocker.Visible = false, false
	Sounds.play("close")
end
function Panels.open(name: string)
	if State.revealing then return end
	if Panels.current == name then return Panels.close() end
	if Panels.current then Panels.close() end
	local def = require(script:FindFirstChild(name))
	if Sniper.scoped then Sniper.setScope(false) end
	local win = windows[name]
	if not win then
		win = Kit.window(gui, def.title, def.color, def.w, def.h, Panels.close)
		windows[name] = win
		win.draw = def.build(win.body, { visible = function() return Panels.current == name end, close = Panels.close, open = Panels.open })
	end
	Panels.current = name
	State.menuOpen = true
	if win.draw then win.draw() end
	fit(win)
	win.frame.Visible, blocker.Visible = true, true
	win.frame.Position = UDim2.fromScale(0.5, 0.55)
	Kit.tween(win.frame, 0.2, { Position = UDim2.fromScale(0.5, 0.51) }, Enum.EasingStyle.Back)
	Sounds.play("open")
end
function Panels.start(parent)
	gui = parent
	-- keeps clicks beside a window from firing the rifle, and closes the window
	blocker = Kit.make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Kit.C.ink, BackgroundTransparency = 0.55, Visible = false, Parent = gui, Name = "Blocker", ZIndex = 9 })
	blocker.Activated:Connect(Panels.close)
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() for _, w in pairs(windows) do fit(w) end end)
	UserInputService.InputBegan:Connect(function(input) if input.KeyCode == Enum.KeyCode.ButtonB then Panels.close() end end)
	State.on("revealing", function() if State.revealing then Panels.close() end end)
end
return Panels
