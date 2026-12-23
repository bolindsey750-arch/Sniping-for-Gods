--!nonstrict
-- Pooled visual effects: tracers, bursts, beams, damage numbers, meteors, capture bubbles.
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PartKit = require(Shared.PartKit)
local Snipers = require(Shared.Config.Snipers)
local Net = require(Shared.Net)
local State = require(script.Parent.State)
local Sounds = require(script.Parent.Sounds)
local Effects = {}
local folder: Folder
local tracers, bursts, numbers = {}, {}, {}
local FAR = CFrame.new(0, -500, 0)
local function low() return State.data and State.data.settings.low end

local function tween(inst, t, goal, style, dir)
	local tw = TweenService:Create(inst, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	tw:Play()
	return tw
end
Effects.tween = tween

-- a glowing streak from the barrel to the target
function Effects.tracer(from: Vector3, to: Vector3, sniperId: string, small: boolean?)
	local st = (Snipers.Info[sniperId] or Snipers.Info.wooden).style
	local len = (to - from).Magnitude
	if len < 1 then return end
	local p = table.remove(tracers)
	if not p then
		p = PartKit.part(folder, { name = "Tracer", size = Vector3.new(1, 1, 1), mat = "Neon" })
	end
	local w = if small then 0.16 else 0.3
	p.Color = st.glow
	p.Transparency = 0.1
	p.Size = Vector3.new(w, w, len)
	p.CFrame = CFrame.lookAt((from + to) / 2, to)
	tween(p, 0.28, { Transparency = 1, Size = Vector3.new(0.02, 0.02, len) })
	task.delay(0.3, function()
		p.CFrame = FAR
		table.insert(tracers, p)
	end)
end

-- a puff of particles
function Effects.burst(pos: Vector3, color: Color3, count: number, size: number?, speed: number?)
	if low() then count = math.ceil(count / 3) end
	local b = table.remove(bursts)
	if not b then
		local p = PartKit.part(folder, { name = "Burst", size = Vector3.new(0.5, 0.5, 0.5), alpha = 1 })
		b = { part = p, em = PartKit.emitter(p, { rate = 0, speed = 14, size = 1, life = 0.6 }) }
	end
	b.part.CFrame = CFrame.new(pos)
	b.em.Color = ColorSequence.new(color, Color3.new(1, 1, 1))
	b.em.Speed = NumberRange.new((speed or 14) * 0.5, speed or 14)
	b.em.Size = NumberSequence.new(size or 1, 0)
	b.em:Emit(count)
	task.delay(1.4, function()
		b.part.CFrame = FAR
		table.insert(bursts, b)
	end)
end

function Effects.number(pos: Vector3, text: string, color: Color3, size: number)
	local n = table.remove(numbers)
	if not n then
		local p = PartKit.part(folder, { name = "Number", size = Vector3.new(0.2, 0.2, 0.2), alpha = 1 })
		local bb = Instance.new("BillboardGui")
		bb.Size = UDim2.fromOffset(220, 60)
		bb.AlwaysOnTop = true
		bb.LightInfluence = 0
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Size = UDim2.fromScale(1, 1)
		l.Font = Enum.Font.FredokaOne
		local s = Instance.new("UIStroke")
		s.Thickness = 2.5
		s.Color = Color3.fromRGB(30, 16, 50)
		s.Parent = l
		l.Parent = bb
		bb.Parent = p
		n = { part = p, label = l, stroke = s, bb = bb }
	end
	n.part.CFrame = CFrame.new(pos + Vector3.new(math.random() * 4 - 2, 1, 0))
	n.bb.StudsOffset = Vector3.zero
	n.label.Text, n.label.TextColor3, n.label.TextSize = text, color, size
	n.label.TextTransparency, n.stroke.Transparency = 0, 0
	tween(n.bb, 0.8, { StudsOffset = Vector3.new(0, 4.5, 0) })
	task.delay(0.35, function()
		tween(n.label, 0.45, { TextTransparency = 1 })
		tween(n.stroke, 0.45, { Transparency = 1 })
	end)
	task.delay(0.9, function()
		n.part.CFrame = FAR
		table.insert(numbers, n)
	end)
end

-- the god is wrapped in a bubble that flies to the player
function Effects.capture(model: Model, color: Color3, tier: number)
	local pos = model:GetPivot().Position
	local bubble = PartKit.part(folder, { name = "Bubble", shape = "Ball", size = Vector3.new(1, 1, 1), pos = pos, color = color, mat = "ForceField" })
	tween(bubble, 0.22, { Size = Vector3.new(15, 15, 15) }, Enum.EasingStyle.Back)
	Effects.burst(pos, color, 12 + tier * 5, 1 + tier * 0.15, 12 + tier * 2)
	if tier >= 4 then Effects.shockwave(pos, color, 24 + tier * 7) end
	task.spawn(function()
		task.wait(0.26)
		local start = pos
		for i = 1, 14 do
			local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character.PrimaryPart
			local goal = if root then root.Position else start
			local f = (i / 14) ^ 2
			local at = start:Lerp(goal, f) + Vector3.new(0, math.sin(f * math.pi) * 18, 0)
			local k = 15 * (1 - f * 0.9)
			bubble.Size = Vector3.new(k, k, k)
			bubble.CFrame = CFrame.new(at)
			if model.Parent then
				model:ScaleTo(math.max(0.08, 1 - f * 0.92))
				model:PivotTo(CFrame.new(at) * CFrame.Angles(0, i * 0.7, 0))
			end
			task.wait()
		end
		model:Destroy()
		bubble:Destroy()
	end)
end

function Effects.shockwave(pos: Vector3, color: Color3, radius: number)
	local p = PartKit.disc(folder, CFrame.new(pos), 1, 0.5, { color = color, mat = "Neon", alpha = 0.25 })
	tween(p, 0.6, { Size = Vector3.new(0.2, radius * 2, radius * 2), Transparency = 1 })
	task.delay(0.65, function() p:Destroy() end)
end

function Effects.pillar(pos: Vector3, color: Color3, seconds: number, width: number)
	local p = PartKit.disc(folder, CFrame.new(pos + Vector3.new(0, 180, 0)), width, 420, { color = color, mat = "Neon", alpha = 0.35 })
	tween(p, seconds, { Size = Vector3.new(420, 0.2, 0.2), Transparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(seconds, function() p:Destroy() end)
end

-- small camera kick; Sniper reads and applies it
Effects.kick = 0
function Effects.shake(amount: number)
	if State.data and State.data.settings.shake then Effects.kick = math.max(Effects.kick, amount) end
end

-- METEORS
local function meteor(m)
	local color = Color3.fromHex("FF8A3D")
	local rock = PartKit.part(folder, { name = "Meteor", shape = "Ball", size = Vector3.new(6, 6, 6), color = color, mat = "Neon" })
	PartKit.emitter(rock, { texture = "rbxasset://textures/particles/fire_main.dds", color = color, rate = 40, size = 5, speed = 2, life = 0.6 })
	local from = m.pos + Vector3.new(120, 260, -80)
	task.spawn(function()
		while State.now() < m.lands do
			local f = 1 - (m.lands - State.now()) / 2.2
			rock.CFrame = CFrame.new(from:Lerp(m.pos, math.clamp(f, 0, 1)))
			task.wait()
		end
		rock.CFrame = CFrame.new(m.pos)
		rock.Size = Vector3.new(4, 4, 4)
		Effects.burst(m.pos, color, 40, 3, 26)
		Effects.shockwave(m.pos, color, 26)
		local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character.PrimaryPart
		if root and (root.Position - m.pos).Magnitude < 90 then
			Sounds.play("boom")
			Effects.shake(0.6)
		end
		while State.now() < m.ends do
			root = Players.LocalPlayer.Character and Players.LocalPlayer.Character.PrimaryPart
			if root and (root.Position - m.pos).Magnitude < 9 then
				local ok, got = State.act("meteor", m.id)
				if ok then
					Sounds.play("pickup")
					Effects.burst(m.pos, color, 24, 1.4, 18)
					State.emitReward("☄️ Meteor!", got)
				end
				break
			end
			task.wait(0.2)
		end
		rock:Destroy()
	end)
end

function Effects.start()
	folder = Instance.new("Folder")
	folder.Name = "Effects"
	folder.Parent = workspace
	Effects.folder = folder
	State.message("meteor", meteor)
	Net.Fx.OnClientEvent:Connect(function(player, origin, delta, sniper)
		if low() or typeof(origin) ~= "Vector3" or typeof(delta) ~= "Vector3" then return end
		local cam = workspace.CurrentCamera.CFrame.Position
		if (origin - cam).Magnitude > 260 then return end
		Effects.tracer(origin, origin + delta, sniper, true)
		Sounds.shot(sniper, 0.25)
	end)
end
return Effects
