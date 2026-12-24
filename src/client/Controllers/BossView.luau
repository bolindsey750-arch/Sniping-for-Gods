--!nonstrict
-- Boss fights as the player sees them: red warnings on the floor, impacts, and signs over every lair.
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PartKit = require(Shared.PartKit)
local NumberFormat = require(Shared.NumberFormat)
local Cfg = require(Shared.Config.Bosses)
local Places = require(Shared.Config.Places)
local GodView = require(script.Parent.GodView)
local State = require(script.Parent.State)
local Effects = require(script.Parent.Effects)
local Sounds = require(script.Parent.Sounds)
local BossView = {}
local RED, GREEN = Color3.fromHex("FF2E4C"), Color3.fromHex("5CFF8A")
local folder: Folder

-- the boss you are fighting right now, if any
function BossView.current()
	local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character.PrimaryPart
	if not root then return nil end
	for _, v in pairs(GodView.views) do
		if v.s.boss and v.pos and (v.pos - root.Position).Magnitude < 95 then return v end
	end
	return nil
end

local function disc(x, y, z, r, color, alpha, lift)
	return PartKit.disc(folder, CFrame.new(x, y + (lift or 0.25), z), r, 0.3, { color = color, mat = "Neon", alpha = alpha, name = "Warning" })
end

local function strike(m)
	local info = Cfg.Info[m.boss]
	if not info then return end
	local total = math.max(0.1, m.lands - State.now())
	local shape = m.shape
	local fills, all = {}, {}
	-- a faint shape shows the danger; a bright one grows inside it and lands when it is full
	for _, s in ipairs(shape.circles) do
		table.insert(all, disc(s[1], s[2], s[3], s[4], RED, 0.72))
		local f = disc(s[1], s[2], s[3], 0.5, RED, 0.35, 0.4)
		table.insert(all, f)
		table.insert(fills, { f, Vector3.new(0.3, s[4] * 2, s[4] * 2) })
	end
	for _, s in ipairs(shape.strips) do
		local cf = CFrame.new(s[1], s[2] + 0.25, s[3]) * CFrame.Angles(0, s[4], 0)
		table.insert(all, PartKit.part(folder, { size = Vector3.new(s[5], 0.3, s[6]), cf = cf, color = RED, mat = "Neon", alpha = 0.72, name = "Warning" }))
		local f = PartKit.part(folder, { size = Vector3.new(0.4, 0.3, s[6]), cf = cf * CFrame.new(0, 0.15, 0), color = RED, mat = "Neon", alpha = 0.35, name = "Warning" })
		table.insert(all, f)
		table.insert(fills, { f, Vector3.new(s[5], 0.3, s[6]) })
	end
	if shape.all then
		local c = shape.center
		table.insert(all, disc(c.X, c.Y, c.Z, shape.radius, RED, 0.72))
		local f = disc(c.X, c.Y, c.Z, 0.5, RED, 0.5, 0.35)
		table.insert(all, f)
		table.insert(fills, { f, Vector3.new(0.3, shape.radius * 2, shape.radius * 2) })
		for _, s in ipairs(shape.safe) do
			table.insert(all, disc(s[1], s[2], s[3], s[4], GREEN, 0.15, 0.6))
			table.insert(all, PartKit.disc(folder, CFrame.new(s[1], s[2] + 9, s[3]), s[4], 18, { color = GREEN, mat = "ForceField", alpha = 0.4, name = "Warning" }))
		end
	end
	for _, f in ipairs(fills) do Effects.tween(f[1], total, { Size = f[2] }, Enum.EasingStyle.Linear) end
	State.emit("strike")
	BossView.move = { name = m.name, ends = m.lands, safe = shape.all }
	Sounds.play("spawn", 1.5, 0.6)
	task.delay(total, function()
		local glow = Color3.fromHex(info.recipe.glow)
		local shown = 0
		for _, s in ipairs(shape.circles) do
			if shown < 6 then
				shown += 1
				Effects.burst(Vector3.new(s[1], s[2] + 2, s[3]), glow, 16, 1.8, 26)
				Effects.shockwave(Vector3.new(s[1], s[2] + 0.6, s[3]), glow, s[4])
			end
		end
		for _, s in ipairs(shape.strips) do
			for k = -1, 1 do Effects.burst(Vector3.new(s[1] + math.sin(s[4]) * k * s[6] * 0.3, s[2] + 2, s[3] + math.cos(s[4]) * k * s[6] * 0.3), glow, 8, 1.8, 24) end
		end
		if shape.all then Effects.shockwave(shape.center + Vector3.new(0, 0.6, 0), glow, shape.radius) end
		Effects.shake(0.5)
		Sounds.play("boom", 1.1, 0.7)
		for _, p in ipairs(all) do p:Destroy() end
	end)
end

-- a sign over each lair, so you can see from outside whether the boss is home
local signs = {}
local function buildSign(id)
	local info = Cfg.Info[id]
	local place = Places.Info[info.place]
	local at = Places.cframe(info.place) * CFrame.new(place.door[1], place.door[2] + 13, place.door[3] + 6)
	local p = PartKit.part(folder, { name = "LairSign", size = Vector3.new(1, 1, 1), cf = at, alpha = 1 })
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(260, 62)
	bb.MaxDistance = 260
	bb.LightInfluence = 0
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.fromScale(1, 1)
	l.Font = Enum.Font.FredokaOne
	l.RichText = true
	l.TextSize = 22
	l.TextColor3 = Color3.new(1, 1, 1)
	local s = Instance.new("UIStroke")
	s.Thickness = 2.5
	s.Color = Color3.fromRGB(28, 16, 48)
	s.Parent = l
	l.Parent = bb
	bb.Parent = p
	signs[id] = l
end
-- short text for signs and the map
function BossView.status(zone: string): (string, Color3)
	local b = State.bosses and State.bosses[zone]
	if not b or b.state == "asleep" then return "Sleeping. Step inside to wake it!", Color3.fromHex("9CFF7A") end
	if b.state == "awake" then return "Awake! Join the fight!", Color3.fromHex("FF7A8C") end
	return "Back in " .. NumberFormat.time(math.max(0, b.at - State.now())), Color3.fromHex("D9D0F5")
end

function BossView.start()
	folder = Instance.new("Folder")
	folder.Name = "BossEffects"
	folder.Parent = workspace
	BossView.folder = folder
	for _, id in ipairs(Cfg.Order) do buildSign(id) end
	State.message("strike", strike)
	State.message("bosses", function(list)
		State.bosses = list
		State.emit("bosses")
	end)
	State.message("struck", function()
		Effects.shake(1)
		Sounds.play("slip", 0.7)
		State.emit("struck")
	end)
	local n = 0
	RunService.Heartbeat:Connect(function()
		n += 1
		if n % 20 ~= 0 then return end
		for id, l in pairs(signs) do
			local info = Cfg.Info[id]
			local text, color = BossView.status(info.zone)
			l.Text = string.format('%s %s\n<font size="17" color="#%s">%s</font>', info.icon, info.short, color:ToHex(), text)
		end
	end)
end
return BossView
