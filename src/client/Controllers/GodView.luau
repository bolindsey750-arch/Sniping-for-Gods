--!nonstrict
-- Draws every sighting, keeps it on its path, and answers "what is the player aiming at?".
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GodModel = require(Shared.GodModel)
local GodPath = require(Shared.GodPath)
local PartKit = require(Shared.PartKit)
local NumberFormat = require(Shared.NumberFormat)
local Gods = require(Shared.Config.Gods)
local Rarities = require(Shared.Config.Rarities)
local Economy = require(Shared.Config.Economy)
local Seasons = require(Shared.Config.Seasons)
local State = require(script.Parent.State)
local Effects = require(script.Parent.Effects)
local Sounds = require(script.Parent.Sounds)

local GodView = { views = {}, target = nil }
local folder: Folder
local hex = Color3.fromHex
local INK = hex("2B1B54")

-- event targets (snowman, beach ball, pumpkin, egg)
local function targetModel(kind)
	local m = Instance.new("Model")
	local root = PartKit.part(m, { name = "Root", size = Vector3.one, alpha = 1 })
	m.PrimaryPart = root
	local function add(props)
		props.anchored = false
		local p = PartKit.part(m, props)
		local w = Instance.new("Weld")
		w.Part0, w.Part1, w.C0 = root, p, p.CFrame
		w.Parent = p
	end
	local V, CF = Vector3.new, CFrame.new
	if kind == "snowman" then
		for i, r in ipairs({ 4.6, 3.4, 2.5 }) do add({ shape = "Ball", size = V(r, r, r), cf = CF(0, ({ -1.8, 1.2, 3.4 })[i], 0), color = Color3.new(1, 1, 1) }) end
		add({ shape = "Ellipsoid", size = V(0.4, 0.4, 1.8), cf = CF(0, 3.4, -1.6), color = hex("FF8A2E") })
		for _, s in ipairs({ -1, 1 }) do add({ shape = "Ball", size = V(0.4, 0.4, 0.4), cf = CF(s * 0.5, 3.9, -1.1), color = Color3.new() }) end
		PartKit.part(m, { name = "Hat", size = V(0.1, 0.1, 0.1), alpha = 1 })
	elseif kind == "beachball" then
		for i, c in ipairs({ "FF5C6B", "FFFFFF", "4DB8FF", "FFD23F" }) do add({ shape = "Ellipsoid", size = V(5.6, 5.6, 2.2), cf = CFrame.Angles(0, i * math.pi / 4, 0), color = hex(c) }) end
	elseif kind == "pumpkin" then
		for k = -1, 1 do add({ shape = "Ellipsoid", size = V(3.4, 4.8, 5.4), cf = CF(k * 1.4, 0, 0), color = hex(if k == 0 then "FF8A2E" else "F2711C") }) end
		add({ size = V(0.6, 1.4, 0.6), cf = CF(0, 2.7, 0), color = hex("4F7A2B") })
		for _, s in ipairs({ -1, 1 }) do add({ size = V(1, 1, 0.5), cf = CF(s * 1.1, 0.6, -2.5) * CFrame.Angles(0, 0, math.pi / 4), color = hex("FFE27A"), mat = "Neon" }) end
	else
		add({ shape = "Ellipsoid", size = V(4.4, 5.8, 4.4), color = hex("FFC4E1") })
		add({ shape = "Ellipsoid", size = V(4.6, 1.2, 4.6), color = hex("9BE8FF") })
		add({ shape = "Ellipsoid", size = V(4.1, 0.9, 4.1), cf = CF(0, 1.5, 0), color = hex("FFF0A0") })
	end
	m:SetAttribute("Scale", 1)
	return m
end

local function ringGui(parent, scale)
	-- the halo: a perfect circle drawn with a rounded frame
	local bb = Instance.new("BillboardGui")
	bb.Name = "Halo"
	bb.Size = UDim2.fromScale(2.6 * math.sqrt(scale), 2.6 * math.sqrt(scale))
	bb.StudsOffsetWorldSpace = GodPath.HaloOffset * scale
	bb.LightInfluence = 0
	bb.AlwaysOnTop = false
	bb.MaxDistance = 900
	local f = Instance.new("Frame")
	f.AnchorPoint, f.Position, f.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.72, 0.72)
	f.BackgroundTransparency = 0.75
	f.BackgroundColor3 = hex("FFF3A6")
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = f
	local s = Instance.new("UIStroke")
	s.Thickness, s.Color = 4, hex("FFD23F")
	s.Parent = f
	f.Parent = bb
	bb.Parent = parent
	return bb, s
end

local function plate(parent, s, info, name)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Plate"
	bb.Size = UDim2.fromOffset(180, 58)
	local shrink = Instance.new("UIScale")
	shrink.Scale = 0.78
	shrink.Parent = bb
	bb.StudsOffsetWorldSpace = Vector3.new(0, 7.2 * s.scale, 0)
	bb.LightInfluence = 0
	bb.AlwaysOnTop = true
	bb.MaxDistance = 1200
	local function text(y, h, size, color, value)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position, l.Size = UDim2.new(0, 0, 0, y), UDim2.new(1, 0, 0, h)
		l.Font, l.TextSize, l.TextColor3, l.Text = Enum.Font.FredokaOne, size, color, value
		local st = Instance.new("UIStroke")
		st.Thickness, st.Color = 2.5, Color3.fromRGB(28, 16, 48)
		st.Parent = l
		l.Parent = bb
		return l
	end
	local title = text(0, 24, 22, Color3.new(1, 1, 1), name)
	local rarity = text(22, 18, 17, info.color, if s.kind == "target" then "EVENT TARGET" else if s.lair then "BOSS" else string.upper(Gods.Info[s.god].rarity))
	local bar = Instance.new("Frame")
	bar.Position, bar.Size = UDim2.new(0.5, -70, 0, 44), UDim2.fromOffset(140, 12)
	bar.BackgroundColor3 = Color3.fromRGB(28, 16, 48)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = info.color
	for _, x in ipairs({ bar, fill }) do
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(1, 0)
		c.Parent = x
	end
	fill.Parent = bar
	bar.Parent = bb
	bar.Visible = s.kind ~= "target"
	local chance = text(56, 18, 15, Color3.new(1, 1, 1), "")
	bb.Parent = parent
	return { gui = bb, fill = fill, chance = chance, title = title, rarity = rarity }
end

local TARGET_INFO = { color = hex("FFD23F"), tier = 0 }
function GodView.info(s) return if s.kind == "target" then TARGET_INFO else Rarities.Info[Gods.Info[s.god].rarity] end

local function chanceText(s)
	if s.boss then return "Everyone shoot!" end
	if s.kind == "target" then return "Pop it for bonus tokens!" end
	return string.format("🎯 %d%% capture", math.floor((s.chance or 1) * 100 + 0.5))
end

local function add(s)
	if GodView.views[s.id] then return end
	local info = GodView.info(s)
	local detail = if State.data.settings.low or (UserInputService.TouchEnabled and info.tier < 7) then 1 else 2
	local model, name
	if s.kind == "target" then
		local main = State.season.active[#State.season.active]
		model = targetModel(main and Seasons.Info[main].target or "egg")
		name = "Event Target"
	else
		-- the recipe already has its own scale; bosses are stretched further
		local own = Gods.Info[s.god].recipe.scale or 1
		model = GodModel.build(s.god, { detail = detail, scale = s.scale / own })
		-- in the dark zones a soft light of their own keeps them easy to see
		if State.zone == "underworld" or State.zone == "celestial" then
			local lamp = PartKit.part(model, { name = "Lamp", size = Vector3.one, alpha = 1, anchored = false, cf = model.PrimaryPart.CFrame * CFrame.new(0, 1.5 * s.scale, -5 * s.scale) })
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0 = model.PrimaryPart, lamp, CFrame.new(0, 1.5 * s.scale, -5 * s.scale)
			w.Parent = lamp
			PartKit.light(lamp, Color3.new(1, 1, 1), 12 * s.scale, 1.5)
		end
		name = if s.lair then string.upper(Gods.Info[s.god].short) elseif s.boss then "👹 GIANT " .. string.upper(Gods.Info[s.god].short) else Gods.Info[s.god].short
	end
	local view = { s = s, model = model, root = model.PrimaryPart, info = info, scale = s.scale, born = os.clock() }
	view.halo, view.haloStroke = ringGui(view.root, s.scale)
	view.halo.Enabled = s.kind ~= "target"
	view.plate = plate(view.root, s, info, name)
	view.plate.chance.Text = chanceText(s)
	view.plate.fill.Size = UDim2.fromScale(math.clamp(s.left / s.max, 0, 1), 1)
	if info.tier >= 4 and not s.lair then
		view.beam = PartKit.disc(folder, CFrame.new(s.anchor), 0.6 + info.tier * 0.22, 500, { color = info.color, mat = "Neon", alpha = 0.72 })
	end
	-- rarer gods (and bosses) get a glowing outline, so they stand out from across the map
	if (info.tier >= 5 or s.boss) and detail == 2 then
		local h = Instance.new("Highlight")
		h.FillTransparency = 1
		h.OutlineColor = info.color
		h.OutlineTransparency = 0.25
		h.DepthMode = Enum.HighlightDepthMode.Occluded
		h.Parent = model
	end
	view.pos = GodPath.position(s, State.now())
	model:PivotTo(CFrame.new(view.pos))
	model.Parent = folder
	GodView.views[s.id] = view
	if info.tier >= 5 and not s.lair then
		Sounds.play("spawn", 1.3 - info.tier * 0.08)
		Effects.pillar(s.anchor, info.color, 1.6, 4 + info.tier)
	end
	Effects.burst(view.pos, info.color, 8 + info.tier * 3, 1.2, 10)
	State.emit("sightings")
end

local function drop(id, reason)
	local view = GodView.views[id]
	if not view then return end
	GodView.views[id] = nil
	if GodView.target == view then GodView.target = nil end
	if view.beam then view.beam:Destroy() end
	view.halo.Enabled, view.plate.gui.Enabled = false, false
	if reason == "captured" and not view.lost then
		Effects.capture(view.model, view.info.color, view.info.tier)
	else
		if reason == "fled" then
			Effects.burst(view.pos, Color3.new(1, 1, 1), 14, 1.4, 16)
			if view.touched then Sounds.play("flee") end
		elseif reason == "hit" then
			Effects.burst(view.pos, hex("FFD23F"), 30, 1.6, 22)
			Sounds.play("pickup")
		end
		view.model:Destroy()
	end
	State.emit("sightings")
end

local function setShield(view, left)
	view.s.left = left
	view.plate.fill.Size = UDim2.fromScale(math.clamp(left / view.s.max, 0, 1), 1)
end

-- What is under this ray? `assist` widens the target for thumbs and sticks.
-- Returns view, aim point, hit the halo?
function GodView.pick(origin: Vector3, dir: Vector3, range: number, assist: number)
	local best, bestScore, bestPoint, bestHalo = nil, math.huge, nil, false
	local now = State.now()
	for _, view in pairs(GodView.views) do
		local s = view.s
		local pos = GodPath.position(s, now)
		local dist = (pos - origin).Magnitude
		if dist <= range + 30 then
			local bodyR = Economy.BodyRadius * s.scale
			local haloR = Economy.HaloRadius * math.sqrt(s.scale)
			local haloPos = pos + GodPath.HaloOffset * s.scale
			local bonus = dist * assist
			local dHalo = GodPath.rayDistance(origin, dir, haloPos)
			local dBody = GodPath.rayDistance(origin, dir, pos)
			local score, point, halo
			if s.kind ~= "target" and dHalo <= haloR + bonus * 0.35 then
				score, point, halo = dHalo, haloPos, true
			elseif dBody <= bodyR + bonus then
				score, point, halo = dBody, pos, false
			end
			if score and score < bestScore then best, bestScore, bestPoint, bestHalo = view, score, point, halo end
		end
	end
	return best, bestPoint, bestHalo
end

function GodView.start()
	folder = Instance.new("Folder")
	folder.Name = "Gods"
	folder.Parent = workspace
	GodView.folder = folder
	-- load the characters of this zone before the first one appears
	local function preload()
		local list = {}
		for _, ids in pairs(Gods.ByZone[State.zone] or {}) do table.move(ids, 1, #ids, #list + 1, list) end
		table.sort(list, function(a, b) return Rarities.Info[Gods.Info[a].rarity].tier < Rarities.Info[Gods.Info[b].rarity].tier end)
		GodModel.preload(list)
	end
	State.on("zone", preload)
	preload()

	State.message("sight", add)
	State.message("gone", drop)
	State.message("shield", function(id, left, ends, max)
		local view = GodView.views[id]
		if view then
			view.s.max = max or view.s.max
			setShield(view, left)
			view.s.ends = ends
		end
	end)
	State.message("hit", function(m)
		local view = GodView.views[m.id]
		if view then
			view.touched = true
			view.s.max = m.max
			setShield(view, m.left)
			if m.chance then
				view.s.chance = m.chance
				view.plate.chance.Text = chanceText(view.s)
			end
			local text = if view.s.hits or m.target then "HIT!" else NumberFormat.short(m.dmg)
			if m.crit then
				Effects.number(view.pos, "CRIT " .. text, hex("FF7AE0"), 40)
				Sounds.play("crit")
			elseif m.halo then
				Effects.number(view.pos, "HALO " .. text, hex("FFD23F"), 34)
			else
				Effects.number(view.pos, text, Color3.new(1, 1, 1), 26)
			end
			view.flash = os.clock()
		end
		if m.halo then Sounds.play("halo", 1 + math.min(State.streak or 0, 10) * 0.03) else Sounds.play("hit") end
	end)
	State.message("slipped", function(m)
		local view = GodView.views[m.id]
		Sounds.play("slip")
		if view then
			view.lost = view.s.shared
			Effects.number(view.pos, "SLIPPED FREE!", hex("9BE7FF"), 30)
			if m.next then
				view.s.chance = m.next
				view.plate.chance.Text = chanceText(view.s) .. " ⬆"
			end
		end
		if m.next then State.toast(string.format("So close! Next try: %d%%", math.floor(m.next * 100 + 0.5)), "info") end
	end)

	local frame = 0
	RunService.RenderStepped:Connect(function()
		frame += 1
		local now, clock = State.now(), os.clock()
		local cam = workspace.CurrentCamera.CFrame.Position
		for id, view in pairs(GodView.views) do
			local s = view.s
			local pos = GodPath.position(s, now)
			view.pos = pos
			local dist = (pos - cam).Magnitude
			-- far gods update less often
			if dist < 260 or (frame + id) % 3 == 0 then
				local face = Vector3.new(cam.X, pos.Y, cam.Z)
				local cf = if (face - pos).Magnitude > 1 then CFrame.lookAt(pos, face) else CFrame.new(pos)
				local pop = math.clamp((clock - view.born) / 0.35, 0, 1)
				if view.flash and clock - view.flash < 0.18 then cf *= CFrame.Angles(math.sin(clock * 70) * 0.12, 0, math.cos(clock * 60) * 0.12) end
				view.root.CFrame = cf * CFrame.new(0, (1 - pop) * 14, 0)
				if dist < 260 and s.kind ~= "target" and (frame + id) % 2 == 0 then GodModel.animate(view.model, clock + id) end
				if view.beam then view.beam.CFrame = CFrame.new(pos.X, pos.Y + 245, pos.Z) * CFrame.Angles(0, 0, math.pi / 2) end
			end
			local aimed = GodView.target == view
			view.plate.gui.Enabled = aimed or view.touched or view.info.tier >= 5 or dist < 140
			view.plate.chance.Visible = aimed or view.touched == true
			view.haloStroke.Thickness = if aimed then 6 else 4
			-- blink when about to leave
			local left = s.ends - now
			if left < 4 and left > 0 then view.plate.gui.Enabled = math.floor(clock * 6) % 2 == 0 end
		end
	end)
end
return GodView
