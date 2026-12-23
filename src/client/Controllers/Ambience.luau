--!nonstrict
-- Zone moods, seasonal weather, island treasures and world prompts.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local PartKit = require(Shared.PartKit)
local Seasons = require(Shared.Config.Seasons)
local State = require(script.Parent.State)
local Effects = require(script.Parent.Effects)
local Sounds = require(script.Parent.Sounds)
local Ambience = {}
local hex = Color3.fromHex
local MOOD = {
	beach = { clock = 14.2, haze = 1.1, density = 0.26, color = "C8E4FF", decay = "8CB8F2", ambient = "8C90A8", bright = 2.1 },
	desert = { clock = 15.6, haze = 2.6, density = 0.34, color = "FFE0B0", decay = "E8A860", ambient = "A8937C", bright = 2.2 },
	frozen = { clock = 11, haze = 2, density = 0.36, color = "E3F4FF", decay = "A9D4F2", ambient = "9AA8C0", bright = 1.9 },
	underworld = { clock = 0.4, haze = 3, density = 0.42, color = "7A3BB0", decay = "FF5A2E", ambient = "6A4A80", bright = 1.3 },
	olympus = { clock = 8, haze = 1.4, density = 0.28, color = "FFF0CC", decay = "FFC96B", ambient = "A09A94", bright = 2.2 },
	celestial = { clock = 21, haze = 1.6, density = 0.22, color = "B8A7FF", decay = "5B4BD6", ambient = "7F78B8", bright = 1.6 },
}
local WEATHER = {
	snow = { color = "FFFFFF", rate = 70, size = 0.55, accel = Vector3.new(1, -7, 0), life = 5 },
	bats = { color = "FF9A3D", rate = 14, size = 0.5, accel = Vector3.new(0, 1.5, 0), life = 5 },
	petals = { color = "FFC4E1", rate = 24, size = 0.6, accel = Vector3.new(2, -4, 0), life = 6 },
	sun = { color = "FFF3A6", rate = 10, size = 0.4, accel = Vector3.new(0, 0.6, 0), life = 5 },
}

local function mood()
	local m = MOOD[State.zone] or MOOD.beach
	local night = Lighting:GetAttribute("Night") == true and State.zone ~= "celestial"
	local info = { ClockTime = if night then 19.2 else m.clock, Ambient = hex(m.ambient), OutdoorAmbient = hex(m.ambient), Brightness = if night then 1.3 else m.bright }
	Effects.tween(Lighting, 2, info)
	local a = Lighting:FindFirstChildOfClass("Atmosphere")
	if a then Effects.tween(a, 2, { Haze = m.haze, Density = m.density, Color = if night then hex("B06A3A") else hex(m.color), Decay = hex(m.decay) }) end
end

local weatherPart, weatherKind
local function weather()
	local look = State.season.look
	local kind = look and Seasons.Info[look].particles
	if State.data.settings.low then kind = nil end
	if kind == weatherKind then return end
	weatherKind = kind
	if weatherPart then weatherPart:Destroy() weatherPart = nil end
	local w = kind and WEATHER[kind]
	if not w then return end
	weatherPart = PartKit.part(Effects.folder, { name = "Weather", size = Vector3.new(110, 1, 110), alpha = 1 })
	PartKit.emitter(weatherPart, { color = hex(w.color), rate = w.rate, size = w.size, speed = 1, spread = 40, life = w.life, accel = w.accel, glow = 0.3 })
end

-- TREASURES: little pickups with a skin for each season
local SKIN = { gift = { "2FA84F", "FFD23F" }, shell = { "FFD9C7", "FF9E8A" }, candy = { "FF7A18", "9CFF3B" }, egg = { "FFC4E1", "9BE8FF" }, chest = { "B5763A", "FFD23F" } }
local shown, taken = {}, {}
local function buildTreasure(t)
	local main = State.season.active[1]
	local kind = main and Seasons.Info[main].treasure or "chest"
	local c1, c2 = hex(SKIN[kind][1]), hex(SKIN[kind][2])
	local m = Instance.new("Model")
	local cf = CFrame.new(t.pos)
	local core
	if kind == "gift" or kind == "chest" then
		core = PartKit.part(m, { size = Vector3.new(2.4, 1.9, 2), cf = cf, color = c1, mat = if kind == "chest" then "Wood" else "SmoothPlastic", shadow = true })
		PartKit.part(m, { size = Vector3.new(0.5, 2, 2.1), cf = cf, color = c2 })
		PartKit.part(m, { size = Vector3.new(2.5, 0.4, 2.1), cf = cf * CFrame.new(0, 0.5, 0), color = c2 })
	else
		core = PartKit.part(m, { shape = "Ellipsoid", size = Vector3.new(2, if kind == "egg" then 2.6 else 1.6, 2), cf = cf, color = c1, shadow = true })
		PartKit.part(m, { shape = "Ellipsoid", size = Vector3.new(2.1, 0.6, 2.1), cf = cf, color = c2 })
	end
	PartKit.emitter(core, { color = c2, rate = 4, size = 0.5, speed = 2, life = 1.2 })
	m.PrimaryPart = core
	m.Parent = Effects.folder
	return m
end
local function treasures()
	local root = Players.LocalPlayer.Character and Players.LocalPlayer.Character.PrimaryPart
	if not root then return end
	for _, t in ipairs(State.treasures) do
		local d = (t.pos - root.Position).Magnitude
		local away = (taken[t.id] or 0) > os.clock()
		if d < 160 and not away then
			if not shown[t.id] then shown[t.id] = buildTreasure(t) end
			if d < 9 then
				taken[t.id] = os.clock() + 241
				shown[t.id]:Destroy()
				shown[t.id] = nil
				task.spawn(function()
					local ok, got = State.act("treasure", t.id)
					if ok then
						Sounds.play("pickup")
						Effects.burst(t.pos, hex("FFD23F"), 20, 1.1, 14)
						State.emitReward("🎁 Treasure!", got)
					end
				end)
			end
		elseif shown[t.id] then
			shown[t.id]:Destroy()
			shown[t.id] = nil
		end
	end
end

function Ambience.start(openPanel)
	State.on({ "zone" }, mood)
	State.on({ "season" }, function() mood() weather() end)
	State.on("settings", weather)
	Lighting:GetAttributeChangedSignal("Night"):Connect(mood)
	mood()
	weather()
	RunService.Heartbeat:Connect(function()
		if weatherPart then weatherPart.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position + Vector3.new(0, 26, 0)) end
	end)
	task.spawn(function()
		local n = 0
		while true do
			treasures()
			n += 1
			if n % 40 == 0 then Ambience.hideRelics() end -- the relic may only just have streamed in
			task.wait(0.2)
		end
	end)
	ProximityPromptService.PromptTriggered:Connect(function(prompt)
		local panel, travel, relic, like, lift = prompt:GetAttribute("Panel"), prompt:GetAttribute("Travel"), prompt:GetAttribute("Relic"), prompt:GetAttribute("Like"), prompt:GetAttribute("Lift")
		if panel then
			local owner = prompt:GetAttribute("OwnerId")
			if panel == "Base" and owner ~= Players.LocalPlayer.UserId then openPanel("Inspect", owner) else openPanel(panel) end
		elseif travel then
			if State.data.zones[travel] then State.act("travel", travel) else openPanel("Map") end
		elseif relic then
			local ok, text = State.act("relic", relic)
			if ok then
				State.toast(text, "rare")
				Sounds.play("epic")
			end
		elseif like then
			local ok, text = State.act("like", like)
			if ok then State.toast(text, "good") end
		elseif lift then
			State.act("lift", lift)
		end
	end)
	-- a found relic disappears for the player who found it
	State.on("relics", function() Ambience.hideRelics() end)
	Ambience.hideRelics()
end
function Ambience.hideRelics()
	task.spawn(function()
		local island = workspace:WaitForChild("Island")
		for zone in pairs(State.data.relics) do
			local f = island:FindFirstChild(zone)
			local m = f and f:FindFirstChild("Relic")
			if m then
				for _, d in ipairs(m:GetDescendants()) do
					if d:IsA("BasePart") then d.Transparency = 0.85 elseif d:IsA("ProximityPrompt") or d:IsA("ParticleEmitter") then d.Enabled = false end
				end
			end
		end
	end)
end
return Ambience
