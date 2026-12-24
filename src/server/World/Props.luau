--!nonstrict
-- Small building blocks shared by the world builders.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PartKit = require(Shared.PartKit)
local GodModel = require(Shared.GodModel)
local GodRig = require(Shared.GodRig)
local Registry = require(Shared.GodRegistry)
local People = require(Shared.Config.People)
local Props = {}
local V, CF, A, rad, pi = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi
local hex = Color3.fromHex
Props.Gold, Props.Marble, Props.Ink = hex("E8B23A"), hex("F1ECDD"), hex("1C1838")

function Props.model(parent, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end
-- solid: stands in the way. deco: only for looks.
function Props.solid(m, size: Vector3, cf: CFrame, color: Color3, mat: string?, extra)
	local p = table.clone(extra or {})
	p.size, p.cf, p.color, p.mat, p.collide = size, cf, color, mat, p.collide ~= false
	if p.shadow == nil then p.shadow = true end
	return PartKit.part(m, p)
end
function Props.deco(m, size: Vector3, cf: CFrame, color: Color3, mat: string?, extra)
	local p = table.clone(extra or {})
	p.size, p.cf, p.color, p.mat = size, cf, color, mat
	return PartKit.part(m, p)
end
function Props.disc(m, cf: CFrame, r: number, h: number, color: Color3, mat: string?, extra)
	local p = table.clone(extra or {})
	p.color, p.mat = color, mat
	return PartKit.disc(m, cf, r, h, p)
end
-- a fluted Greek column standing on cf
function Props.column(m, cf: CFrame, h: number, r: number, color: Color3, trim: Color3?, mat: string?)
	Props.solid(m, V(r * 3, r * 0.6, r * 3), cf * CF(0, r * 0.3, 0), color, mat or "Marble")
	Props.disc(m, cf * CF(0, h / 2, 0), r, h - r, color, mat or "Marble", { collide = true, shadow = true })
	for i = 0, 7 do
		local a = i / 8 * 2 * pi
		Props.disc(m, cf * CF(math.sin(a) * r * 0.86, h / 2, math.cos(a) * r * 0.86), r * 0.24, h - r * 1.4, color:Lerp(Color3.new(), 0.07), mat or "Marble")
	end
	Props.disc(m, cf * CF(0, h - r * 0.75, 0), r * 1.22, r * 0.4, trim or Props.Gold, "SmoothPlastic", { reflect = 0.08 })
	Props.solid(m, V(r * 3.2, r * 0.7, r * 3.2), cf * CF(0, h - r * 0.2, 0), color, mat or "Marble")
end
function Props.brazier(m, cf: CFrame, k: number, color: Color3, light: boolean?)
	Props.disc(m, cf * CF(0, 1.6 * k, 0), 0.4 * k, 3.2 * k, Props.Gold, "SmoothPlastic", { collide = true })
	Props.disc(m, cf * CF(0, 3.4 * k, 0), 1.3 * k, 0.8 * k, Props.Gold, "SmoothPlastic", { reflect = 0.08 })
	local coal = Props.disc(m, cf * CF(0, 3.9 * k, 0), 1 * k, 0.3 * k, color, "Neon")
	PartKit.emitter(coal, { texture = "rbxasset://textures/particles/fire_main.dds", color = color, rate = 9, size = 1.5 * k, speed = 2.6 * k, spread = 10, life = 0.7 })
	if light then PartKit.light(coal, color, 16 * k, 1.1) end
end
function Props.crystal(m, cf: CFrame, k: number, color: Color3, mat: string?)
	for i = 0, 4 do
		local a = i * 1.257
		local h = (if i == 0 then 9 else 5 + i % 3) * k
		Props.deco(m, V(1.7, h, 1.7) * V(k, 1, k), cf * A(math.cos(a) * 0.35, a, math.sin(a) * 0.35) * CF(0, h * 0.38, 0), color:Lerp(Color3.new(1, 1, 1), (i % 3) * 0.16), mat or "Glass", { alpha = 0.12, shadow = true })
	end
end
function Props.palm(m, cf: CFrame, k: number)
	for i = 0, 4 do Props.disc(m, cf * CF(i * i * 0.13 * k, (1.3 + i * 2.5) * k, 0) * A(0, 0, -rad(i * 3.4)), (0.75 - i * 0.07) * k, 2.8 * k, if i % 2 == 0 then hex("8A5E38") else hex("7A5130"), "Wood", { shadow = true }) end
	for i = 0, 6 do
		local leaf = cf * CF(2.2 * k, 13.2 * k, 0) * A(0, i / 7 * 2 * pi, 0)
		for j = 0, 2 do Props.deco(m, V(1.5 - j * 0.35, 0.18, 2.7) * k, leaf * A(-rad(4 + j * 20), 0, 0) * CF(0, (0.2 + j * 0.5) * k, -(1.4 + j * 2.1) * k), if j == 1 then hex("3FA34D") else hex("2F8F46"), nil, { shadow = j == 1 }) end
	end
end
function Props.pine(m, cf: CFrame, k: number)
	Props.disc(m, cf * CF(0, 1.5 * k, 0), 0.6 * k, 3 * k, hex("6B4A32"), "Wood")
	for i = 0, 3 do
		Props.disc(m, cf * CF(0, (3.6 + i * 2.1) * k, 0), (3.2 - i * 0.72) * k, 1.7 * k, hex("2F6B57"), nil, { shadow = true })
		Props.disc(m, cf * CF(0, (4.6 + i * 2.1) * k, 0), (2.75 - i * 0.7) * k, 0.5 * k, hex("F4FBFF"), "Snow")
	end
end
-- a god carved from stone, on a plinth
function Props.statue(m, cf: CFrame, godId: string, k: number, stone: Color3, mat: string?)
	local god = Registry.Info[godId]
	local recipe = table.clone(god.recipe)
	recipe.scale, recipe.seat, recipe.halo, recipe.x = nil, nil, nil, nil
	local paint = { color = stone, color2 = stone:Lerp(Color3.new(), 0.13), material = Enum.Material[mat or "Marble"], reflect = 0 }
	local g = GodModel.dress({ name = "Statue of " .. god.short, recipe = recipe, rarity = "Common", look = god.look }, godId, { still = true, detail = 1, scale = k, onReady = function(x)
		for _, d in ipairs(x:GetDescendants()) do if d:IsA("ParticleEmitter") or d:IsA("Light") or d:IsA("Fire") then d:Destroy() end end
		GodRig.paint(x, paint)
	end })
	GodRig.paint(g, paint)
	g:PivotTo(cf * CF(0, 2.4 * k * 0.5 + 3 * k, 0))
	g.Parent = m
	Props.solid(m, V(6 * k, 1.2 * k, 6 * k), cf * CF(0, 0.6 * k, 0), stone:Lerp(Color3.new(), 0.2), mat or "Marble")
	Props.solid(m, V(6.6 * k, 0.3 * k, 6.6 * k), cf * CF(0, 0.15 * k, 0), Props.Gold, "SmoothPlastic")
end
-- text on a flat board. Returns the label.
function Props.sign(m, cf: CFrame, w: number, h: number, text: string, color: Color3, back: Color3?, px: number?): TextLabel
	local p = Props.deco(m, V(w, h, 0.4), cf, back or Props.Ink, nil, { alpha = if back == nil then 0 else 0 })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = px or 20
	gui.LightInfluence = 0
	gui.MaxDistance = 2500
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(0.94, 0.88)
	l.Position = UDim2.fromScale(0.03, 0.06)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = color
	l.Text = text
	l.Parent = gui
	gui.Parent = p
	return l
end
-- somebody to talk to: opens a window
function Props.person(m, cf: CFrame, who: string, title: string, panel: string)
	local g = GodModel.dress({ name = who, rarity = "Common", look = People[who], recipe = { skin = "E3AE80", main = "5B4FA3", trim = "E8B23A", glow = "FFE79A", hair = "3A2A1E", hs = "short", body = "robe" } }, who, { still = true, detail = 2 })
	g:PivotTo(cf * CF(0, 3, 0))
	g.Parent = m
	local spot = Props.deco(m, V(1, 1, 1), cf * CF(0, 3, 0), Props.Ink, nil, { alpha = 1 })
	local p = Instance.new("ProximityPrompt")
	p.ActionText, p.ObjectText = "Open", title
	p.MaxActivationDistance = 13
	p.RequiresLineOfSight = false
	p:SetAttribute("Panel", panel)
	p.Parent = spot
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.StudsOffset, bb.MaxDistance, bb.LightInfluence = UDim2.fromOffset(220, 54), V(0, 5, 0), 120, 0
	local l = Instance.new("TextLabel")
	l.Size, l.BackgroundTransparency, l.RichText = UDim2.fromScale(1, 1), 1, true
	l.Text = string.format('<font size="24">%s</font>\n<font size="16" color="#FFE27A">%s</font>', title, who)
	l.Font, l.TextColor3, l.TextStrokeTransparency = Enum.Font.FredokaOne, Color3.new(1, 1, 1), 0.3
	l.Parent = bb
	bb.Parent = spot
end
return Props
