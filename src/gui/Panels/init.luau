--!nonstrict
-- Opens, closes and refreshes windows. Each one is only built the first time it is opened.
local Players = game:GetService("Players")
local Kit = require(script.Parent.Kit)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local State = require(Client.Controllers.State)
local Sounds = require(Client.Controllers.Sounds)
local Sniper = require(Client.Controllers.Sniper)
local Panels = { current = nil :: string? }
local built = {}
local gui

local function fit(win)
	local v = workspace.CurrentCamera.ViewportSize
	win.fitScale = math.clamp(math.min((v.X - 24) / win.w, (v.Y - 54) / win.h), 0.35, 1.35)
	win.scale.Scale = win.fitScale
end

function Panels.close()
	local name = Panels.current
	if not name then return end
	Panels.current = nil
	State.menuOpen = false
	local p = built[name]
	Sounds.play("close")
	if p.ctx.onClose then task.spawn(p.ctx.onClose) end
	local tw = Kit.tween(p.win.scale, 0.12, { Scale = p.win.fitScale * 0.8 })
	tw.Completed:Once(function() if Panels.current ~= name then p.win.frame.Visible = false end end)
	State.emit("panel")
end

function Panels.open(name: string, arg: any)
	local module = script:FindFirstChild(name)
	if not module then warn("No panel called " .. name) return end
	if Panels.current == name and arg == nil then
		Panels.close()
		return
	end
	if Panels.current == "TradeWindow" and name ~= "TradeWindow" then
		State.toast("Finish or cancel your trade first!", "info")
		return
	end
	if Panels.current and Panels.current ~= name then
		built[Panels.current].win.frame.Visible = false
		Panels.current = nil
	end
	Sniper.setScope(false)
	local p = built[name]
	if not p then
		local def = require(module)
		local win = Kit.window(gui, def.title, def.color, def.w, def.h, Panels.close)
		local ctx: any = { open = Panels.open, close = Panels.close, visible = function() return Panels.current == name end }
		p = { win = win, ctx = ctx }
		built[name] = p
		def.build(win.body, ctx)
	end
	Panels.current = name
	State.menuOpen = true
	fit(p.win)
	p.win.frame.Visible = true
	p.win.scale.Scale = p.win.fitScale * 0.7
	Kit.tween(p.win.scale, 0.25, { Scale = p.win.fitScale }, Enum.EasingStyle.Back)
	Sounds.play("open")
	if p.ctx.onOpen then p.ctx.onOpen(arg) end
	State.emit("panel")
end
function Panels.context(name: string) return built[name] and built[name].ctx end

function Panels.start(screen)
	gui = screen
	require(script.Parent.Pad).start(screen, Panels)
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		if Panels.current then fit(built[Panels.current].win) end
	end)
	-- prices light up as you earn; clocks tick
	State.on("glory", function()
		local p = Panels.current and built[Panels.current]
		if p and p.ctx.tick then p.ctx.tick() end
	end)
	task.spawn(function()
		while true do
			task.wait(0.5)
			local p = Panels.current and built[Panels.current]
			if p and p.ctx.slow then p.ctx.slow() end
		end
	end)
	-- trades are opened and closed by the server
	State.message("trade", function(info)
		if Panels.current ~= "TradeWindow" then Panels.open("TradeWindow", true) end
		Panels.context("TradeWindow").update(info)
	end)
	State.message("tradeEnd", function(reason)
		if Panels.current == "TradeWindow" then
			local ctx = Panels.context("TradeWindow")
			local onClose = ctx.onClose
			ctx.onClose = nil
			Panels.close()
			ctx.onClose = onClose
		end
		if reason ~= "done" then State.toast(reason, "info") end
	end)
	State.message("tradeDone", function(m)
		local n = 0
		for _ in pairs(m.got) do n += 1 end
		Sounds.play("epic")
		State.toast("🤝 Trade complete! You got " .. n .. (if n == 1 then " god." else " gods."), "rare")
	end)
	State.message("tradeAsk", function(m)
		local C = Kit.C
		local old = gui:FindFirstChild("TradeAsk")
		if old then old:Destroy() end
		local f = Kit.make("Frame", { Name = "TradeAsk", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 110), Size = UDim2.fromOffset(420, 126), BackgroundColor3 = C.white, Parent = gui, ZIndex = 35 })
		Kit.corner(f, 18)
		Kit.stroke(f, C.pink, 4)
		Kit.label({ Text = "🤝 " .. m.name .. " wants to trade!", TextSize = 21, Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 8), TextXAlignment = Enum.TextXAlignment.Center, Parent = f, ZIndex = 36 })
		local function answer(yes) f:Destroy() State.act("tradeAnswer", m.userId, yes) end
		Kit.button({ parent = f, text = "Accept", size = UDim2.fromOffset(180, 50), pos = UDim2.fromOffset(20, 60), color = C.green, z = 36, onClick = function() answer(true) end })
		Kit.button({ parent = f, text = "No thanks", size = UDim2.fromOffset(180, 50), pos = UDim2.fromOffset(220, 60), color = C.red, z = 36, onClick = function() answer(false) end })
		Sounds.play("capture")
		task.delay(m.seconds, function() if f.Parent then f:Destroy() end end)
	end)
end
return Panels
