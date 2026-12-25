--!nonstrict
-- The look of the whole game: colours, buttons, cards, bars, windows and 3D icons.
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GodModel = require(Shared.GodModel)
local GodRig = require(Shared.GodRig)
local SniperForge = require(Shared.SniperForge)
local SniperForgeConfig = require(Shared.Config.Snipers)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local Sounds = require(Client.Controllers.Sounds)

local Kit = {}
local hex = Color3.fromHex
Kit.Font = Enum.Font.FredokaOne
Kit.C = {
	ink = hex("1C1838"), soft = hex("7A6E58"), paper = hex("F7F0DF"), card = hex("FFFBF0"), line = hex("DCCBA0"), gold = hex("E8B23A"), night = hex("241F4D"), white = Color3.new(1, 1, 1),
	green = hex("35D16A"), blue = hex("3FA9FF"), purple = hex("9A5CFF"), pink = hex("FF5FA8"), orange = hex("FF9A2E"), red = hex("FF4F64"), yellow = hex("FFC92E"), teal = hex("20C9C0"), grey = hex("A9A1C4"),
}
local C = Kit.C
function Kit.dark(c: Color3, k: number?) return c:Lerp(hex("1A0F33"), k or 0.32) end
function Kit.lite(c: Color3, k: number?) return c:Lerp(C.white, k or 0.3) end

-- make("Frame", { Size = ..., Parent = ..., [1] = child })
function Kit.make(class: string, props)
	local inst: any = Instance.new(class)
	if inst:IsA("GuiObject") then
		inst.BorderSizePixel = 0
		if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
			inst.Font = Kit.Font
			inst.TextColor3 = C.ink
			inst.TextSize = 18
			inst.Text = ""
			inst.BackgroundTransparency = if inst:IsA("TextLabel") then 1 else 0
		end
		if inst:IsA("GuiButton") then
			inst.AutoButtonColor = false
			inst.Selectable = true
		end
	end
	local parent
	for k, v in pairs(props or {}) do
		if type(k) == "number" then v.Parent = inst elseif k == "Parent" then parent = v else inst[k] = v end
	end
	if parent then inst.Parent = parent end
	return inst
end
local make = Kit.make

function Kit.corner(parent, r: number) return make("UICorner", { CornerRadius = UDim.new(0, r), Parent = parent }) end
function Kit.round(parent) return make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = parent }) end
function Kit.stroke(parent, color: Color3?, t: number?)
	return make("UIStroke", { Color = color or C.ink, Thickness = t or 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent })
end
function Kit.textStroke(parent, t: number?, color: Color3?)
	return make("UIStroke", { Color = color or C.ink, Thickness = t or 2.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = parent })
end
function Kit.gradient(parent, a: Color3, b: Color3, rot: number?)
	return make("UIGradient", { Color = ColorSequence.new(a, b), Rotation = rot or 90, Parent = parent })
end
function Kit.pad(parent, x: number, y: number?)
	return make("UIPadding", { PaddingLeft = UDim.new(0, x), PaddingRight = UDim.new(0, x), PaddingTop = UDim.new(0, y or x), PaddingBottom = UDim.new(0, y or x), Parent = parent })
end
function Kit.list(parent, gap: number, dir: Enum.FillDirection?, align: Enum.HorizontalAlignment?)
	return make("UIListLayout", { Padding = UDim.new(0, gap), FillDirection = dir or Enum.FillDirection.Vertical, HorizontalAlignment = align or Enum.HorizontalAlignment.Left, SortOrder = Enum.SortOrder.LayoutOrder, Parent = parent })
end
function Kit.grid(parent, w: number, h: number, gap: number)
	return make("UIGridLayout", { CellSize = UDim2.fromOffset(w, h), CellPadding = UDim2.fromOffset(gap, gap), SortOrder = Enum.SortOrder.LayoutOrder, Parent = parent })
end
function Kit.tween(inst, t: number, goal, style: Enum.EasingStyle?, dir: Enum.EasingDirection?)
	local tw = TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	tw:Play()
	return tw
end
function Kit.pop(inst, from: number?)
	local s = inst:FindFirstChildOfClass("UIScale") or make("UIScale", { Parent = inst })
	s.Scale = from or 0.7
	Kit.tween(s, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
end

function Kit.label(props)
	local stroke, strokeColor = props.stroke, props.strokeColor
	props.stroke, props.strokeColor = nil, nil
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	local l = make("TextLabel", props)
	if stroke then Kit.textStroke(l, stroke, strokeColor) end
	return l
end

-- Chunky button with a darker lip under it. props: text, color, size, pos, anchor, textSize, onClick, order, parent
function Kit.button(props)
	local color = props.color or C.green
	local holder = make("Frame", { BackgroundTransparency = 1, Size = props.size, Position = props.pos or UDim2.new(), AnchorPoint = props.anchor or Vector2.zero, LayoutOrder = props.order or 0, Parent = props.parent, Name = props.name or "Button", ZIndex = props.z or 1 })
	local lip = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Kit.dark(color, 0.4), Parent = holder })
	Kit.corner(lip, props.radius or 12)
	Kit.stroke(lip, C.ink, 2.5)
	local face = make("TextButton", { Size = UDim2.new(1, 0, 1, -5), BackgroundColor3 = C.white, Parent = holder })
	Kit.corner(face, props.radius or 12)
	local grad = Kit.gradient(face, Kit.lite(color, 0.22), color)
	-- the words live in their own label, because a gradient also tints the text of the object it is on
	local words = make("TextLabel", { Size = UDim2.fromScale(1, 1), Text = props.text or "", TextSize = props.textSize or 20, TextColor3 = C.white, TextWrapped = true, Parent = face, Name = "Words" })
	Kit.textStroke(words, 2.2, Kit.dark(color, 0.62))
	local scale = make("UIScale", { Parent = holder })
	local api: any = { frame = holder, face = face, enabled = true }
	function api.setText(t: string) words.Text = t end
	function api.setColor(c: Color3)
		grad.Color = ColorSequence.new(Kit.lite(c, 0.22), c)
		lip.BackgroundColor3 = Kit.dark(c, 0.4)
	end
	function api.setEnabled(on: boolean)
		if api.enabled == on then return end
		api.enabled = on
		api.setColor(if on then color else C.grey)
	end
	face.MouseEnter:Connect(function() Kit.tween(scale, 0.12, { Scale = 1.05 }) end)
	face.MouseLeave:Connect(function()
		Kit.tween(scale, 0.12, { Scale = 1 })
		face.Position = UDim2.new()
	end)
	face.MouseButton1Down:Connect(function() face.Position = UDim2.fromOffset(0, 4) end)
	face.MouseButton1Up:Connect(function() face.Position = UDim2.new() end)
	face.Activated:Connect(function()
		Sounds.play(if api.enabled then "click" else "error")
		scale.Scale = 0.93
		Kit.tween(scale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		if props.onClick then props.onClick(api) end
	end)
	return api
end

-- Square icon button with a label underneath, used by the HUD.
function Kit.iconButton(props)
	local color = props.color
	local size = props.px or 72
	local b = make("TextButton", { Size = UDim2.fromOffset(size, size), Position = props.pos or UDim2.new(), AnchorPoint = props.anchor or Vector2.zero, BackgroundColor3 = C.white, LayoutOrder = props.order or 0, Parent = props.parent, Name = props.text })
	Kit.corner(b, 18)
	Kit.stroke(b, C.ink, 3)
	Kit.gradient(b, Kit.lite(color, 0.35), color)
	Kit.label({ Text = props.icon, TextSize = size * 0.5, Size = UDim2.new(1, 0, 0.68, 0), Position = UDim2.fromScale(0, 0.02), TextXAlignment = Enum.TextXAlignment.Center, Parent = b })
	Kit.label({ Text = props.text, TextSize = props.textSize or 15, TextColor3 = C.white, Size = UDim2.new(1, 6, 0.3, 0), Position = UDim2.new(0, -3, 0.67, 0), TextXAlignment = Enum.TextXAlignment.Center, Parent = b, stroke = 2.2 })
	local dot = make("Frame", { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -14, 0, -8), BackgroundColor3 = C.red, Visible = false, Parent = b, ZIndex = 3 })
	Kit.round(dot)
	Kit.stroke(dot, C.white, 2.5)
	Kit.label({ Text = "!", TextSize = 16, TextColor3 = C.white, Size = UDim2.fromScale(1, 1), TextXAlignment = Enum.TextXAlignment.Center, Parent = dot, ZIndex = 4 })
	local scale = make("UIScale", { Parent = b })
	b.MouseEnter:Connect(function() Kit.tween(scale, 0.12, { Scale = 1.1 }) end)
	b.MouseLeave:Connect(function() Kit.tween(scale, 0.12, { Scale = 1 }) end)
	b.Activated:Connect(function()
		Sounds.play("click")
		scale.Scale = 0.88
		Kit.tween(scale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
		props.onClick()
	end)
	return { frame = b, dot = dot }
end

function Kit.card(props)
	local f = make("Frame", { BackgroundColor3 = props.color or C.card, Size = props.size, Position = props.pos or UDim2.new(), LayoutOrder = props.order or 0, Parent = props.parent, Name = props.name or "Card" })
	Kit.corner(f, props.radius or 14)
	Kit.stroke(f, props.line or C.line, props.thick or 2.5)
	return f
end

function Kit.bar(props)
	local back = make("Frame", { BackgroundColor3 = props.back or hex("E3D7BB"), Size = props.size, Position = props.pos or UDim2.new(), AnchorPoint = props.anchor or Vector2.zero, Parent = props.parent, LayoutOrder = props.order or 0 })
	Kit.round(back)
	if props.outline then Kit.stroke(back, C.ink, 2.5) end
	local fill = make("Frame", { BackgroundColor3 = C.white, Size = UDim2.fromScale(0, 1), Parent = back })
	Kit.round(fill)
	Kit.gradient(fill, Kit.lite(props.color, 0.25), props.color)
	local text = Kit.label({ Size = UDim2.fromScale(1, 1), TextSize = props.textSize or 14, TextColor3 = C.white, TextXAlignment = Enum.TextXAlignment.Center, Parent = back, ZIndex = 3, stroke = 2 })
	return function(v: number, label: string?, instant: boolean?)
		v = math.clamp(v, 0, 1)
		fill.Visible = v > 0.01
		local size = UDim2.fromScale(math.max(v, 0.04), 1)
		if instant then fill.Size = size else Kit.tween(fill, 0.25, { Size = size }) end
		text.Text = label or ""
	end
end

function Kit.scroller(props)
	local s = make("ScrollingFrame", { BackgroundTransparency = 1, Size = props.size, Position = props.pos or UDim2.new(), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 8, ScrollBarImageColor3 = C.gold, ScrollingDirection = Enum.ScrollingDirection.Y, Parent = props.parent, Name = "Scroller" })
	Kit.pad(s, 6, 6)
	return s
end
function Kit.clear(parent)
	for _, c in ipairs(parent:GetChildren()) do
		if c:IsA("GuiObject") then c:Destroy() end
	end
end

-- tabs = { { "id", "Label" }, ... }
function Kit.tabs(parent, tabs, width: number, color: Color3, onPick)
	local row = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), Parent = parent, Name = "Tabs" })
	Kit.list(row, 8, Enum.FillDirection.Horizontal)
	local buttons = {}
	local function pick(id)
		for key, b in pairs(buttons) do b.setColor(if key == id then color else C.grey) end
		onPick(id)
	end
	for i, t in ipairs(tabs) do
		buttons[t[1]] = Kit.button({ parent = row, text = t[2], size = UDim2.fromOffset(t[3] or width, 38), textSize = 17, color = C.grey, order = i, onClick = function() pick(t[1]) end })
	end
	return pick, buttons
end

-- 3D ICONS -------------------------------------------------------------------------------------
local function viewport(parent, size, pos, model, camCf, props)
	local v = make("ViewportFrame", { BackgroundTransparency = 1, Size = size, Position = pos or UDim2.new(), Ambient = hex("C9C4DD"), LightColor = hex("FFFFFF"), LightDirection = Vector3.new(0.6, -1, 1), Parent = parent, Name = "Icon" })
	for k, x in pairs(props or {}) do v[k] = x end
	local cam = Instance.new("Camera")
	cam.FieldOfView = 30
	cam.CFrame = camCf
	cam.Parent = v
	v.CurrentCamera = cam
	model.Parent = v
	return v
end
-- blessed gods are lit in their own colour: { light, shade }
local BLESS_LIGHT = { Gilded = { "FFD45E", "D9A02E" }, Astral = { "D6CBFF", "B5A3FF" }, Prismatic = { "FFB8E8", "9BD9F2" }, Primordial = { "FF8A5A", "8A3A2A" } }
function Kit.godIcon(parent, godId: string, size: UDim2, pos: UDim2?, opts)
	opts = opts or {}
	local model = GodModel.build(godId, { still = true, detail = opts.detail or 1, blessing = opts.blessing, onReady = function(m)
		if not opts.shadow then return end
		-- undiscovered: a silhouette
		GodRig.paint(m, { color = hex("4A3F73") })
	end })
	local k = model:GetAttribute("Scale")
	local look = CFrame.lookAt(Vector3.new(-5 * k, 2.6 * k, -19 * k), Vector3.new(0, 0.7 * k, 0))
	local v = viewport(parent, size, pos, model, look)
	v.Name = godId
	local tint = BLESS_LIGHT[opts.blessing]
	if tint then v.LightColor, v.Ambient = hex(tint[1]), hex(tint[2]) end
	if opts.shadow then
		GodRig.paint(model, { color = hex("4A3F73") })
		v.Ambient, v.LightColor = hex("6E6496"), hex("6E6496")
	end
	return v, model
end
function Kit.sniperIcon(parent, id: string, skin: string?, size: UDim2, pos: UDim2?)
	local model = SniperForge.build(id, skin, true)
	local barrel = SniperForgeConfig.Info[id].style.barrel
	local mid = 0.35 - barrel / 2
	local look = CFrame.lookAt(Vector3.new(-6.2 - barrel * 0.95, 2.2, mid - 1.6), Vector3.new(0, 0.3, mid))
	return viewport(parent, size, pos, model, look)
end

-- WINDOWS ---------------------------------------------------------------------------------------
-- Every panel shares this frame: coloured title bar, big close button, paper body.
function Kit.window(gui, title: string, color: Color3, w: number, h: number, onClose)
	local frame = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(w, h), BackgroundColor3 = C.paper, Visible = false, Parent = gui, Name = title, ZIndex = 10, Active = true })
	Kit.corner(frame, 22)
	Kit.stroke(frame, C.ink, 4)
	local scale = make("UIScale", { Parent = frame })
	local head = make("Frame", { Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = C.white, Parent = frame, Name = "Head" })
	Kit.corner(head, 22)
	Kit.gradient(head, Kit.lite(color, 0.25), color)
	local square = make("Frame", { Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 1, -24), BackgroundColor3 = color, Parent = head })
	make("Frame", { Size = UDim2.new(1, 0, 0, 4), Position = UDim2.new(0, 0, 1, -4), BackgroundColor3 = C.ink, Parent = square })
	local name = Kit.label({ Text = title, TextSize = 32, TextColor3 = C.white, Size = UDim2.new(1, -150, 1, -6), Position = UDim2.fromOffset(22, 0), Parent = head, ZIndex = 2, stroke = 3 })
	Kit.button({ parent = head, text = "X", size = UDim2.fromOffset(46, 44), pos = UDim2.new(1, -56, 0, 6), color = C.red, textSize = 24, onClick = onClose, z = 3 })
	local body = make("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -28, 1, -78), Position = UDim2.fromOffset(14, 66), Parent = frame, Name = "Body" })
	return { frame = frame, body = body, title = name, scale = scale, w = w, h = h, head = head }
end

return Kit
