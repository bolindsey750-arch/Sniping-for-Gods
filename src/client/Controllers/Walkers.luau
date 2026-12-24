--!nonstrict
-- Draws every god that walks through the Passage and answers "what is the player aiming at?".
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GodModel = require(Shared.GodModel)
local PartKit = require(Shared.PartKit)
local Walk = require(Shared.Walk)
local Odds = require(Shared.Odds)
local NumberFormat = require(Shared.NumberFormat)
local Registry = require(Shared.GodRegistry)
local Rarities = require(Shared.Config.Rarities)
local Zones = require(Shared.Config.Zones)
local Balance = require(Shared.Config.Balance)
local State = require(script.Parent.State)
local Effects = require(script.Parent.Effects)
local Sounds = require(script.Parent.Sounds)
local Walkers = { views = {}, target = nil :: any }
local folder: Folder
local INK = Color3.fromRGB(28, 24, 56)

local function plate(view)
	local god, info = view.god, view.info
	local bb = Instance.new("BillboardGui")
	bb.Name = "Plate"
	bb.Size = UDim2.fromOffset(200, 62)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 4.6 * view.scale, 0)
	bb.SizeOffset = Vector2.new(0, 0.5)
	bb.LightInfluence, bb.AlwaysOnTop, bb.MaxDistance = 0, true, 2000
	local function text(y, size, color, value)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Position, l.Size = UDim2.fromOffset(0, y), UDim2.new(1, 0, 0, size + 2)
		l.Font, l.TextSize, l.TextColor3, l.Text = Enum.Font.FredokaOne, size, color, value
		local st = Instance.new("UIStroke")
		st.Thickness, st.Color = 2.5, INK
		st.Parent = l
		l.Parent = bb
		return l
	end
	view.title = text(0, 20, Color3.new(1, 1, 1), god.short)
	view.rarity = text(21, 17, info.color, string.upper(god.rarity))
	view.note = text(40, 15, Color3.new(1, 1, 1), NumberFormat.oneIn(god.spawn))
	bb.Parent = view.root
	view.plate = bb
end

local function add(w)
	if Walkers.views[w.id] or State.now() > w.t + Walk.seconds(w) then return end
	local god = Registry.Info[w.god]
	local info = Rarities.Info[god.rarity]
	local scale = Walk.scale(w)
	local detail = if State.data.settings.low or UserInputService.TouchEnabled then 1 else 2
	local model = GodModel.build(w.god, { detail = detail, scale = scale / (god.recipe.scale or 1) })
	local view = { w = w, god = god, info = info, scale = scale, model = model, root = model.PrimaryPart, born = os.clock() }
	Walkers.views[w.id] = view
	plate(view)
	model:PivotTo(CFrame.new(Walk.position(w, State.now())))
	model.Parent = folder
	if info.tier >= 5 then
		view.beam = PartKit.disc(folder, CFrame.new(0, -500, 0), 0.5 * scale + info.tier * 0.1, 400, { color = info.color, mat = "Neon", alpha = 0.7 })
	end
	if info.tier >= 4 and detail == 2 then
		local h = Instance.new("Highlight")
		h.FillTransparency, h.OutlineColor, h.OutlineTransparency, h.DepthMode = 1, info.color, 0.2, Enum.HighlightDepthMode.Occluded
		h.Parent = model
	end
	if info.tier >= 5 then
		Sounds.play("spawn", 1.3 - info.tier * 0.08)
		Effects.burst(Walk.position(w, State.now()), info.color, 30, 3 * scale, 26)
	end
end
function Walkers.remove(id: number)
	local view = Walkers.views[id]
	if not view then return end
	Walkers.views[id] = nil
	if Walkers.target == view then Walkers.target = nil end
	if view.beam then view.beam:Destroy() end
	view.model:Destroy()
end

-- "ok", or why this god can't be caught right now
function Walkers.status(view): string
	if not State.data.zones[view.w.zone] then return "locked" end
	local char = game:GetService("Players").LocalPlayer.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root and (view.pos - root.Position).Magnitude > State.sniper().range then return "range" end
	return "ok"
end
-- What is under this ray? `assist` widens gods for thumbs and sticks. Returns view, aim point, head?
function Walkers.pick(origin: Vector3, dir: Vector3, assist: number)
	local best, bestScore, bestPoint, bestHead = nil, math.huge, nil, false
	local now = State.now()
	for _, view in pairs(Walkers.views) do
		local pos = Walk.position(view.w, now)
		local bonus = (pos - origin).Magnitude * assist
		local head = Walk.head(view.w, now)
		local dHead, dBody = Walk.miss(origin, dir, head), Walk.miss(origin, dir, pos)
		local isHead = dHead <= Balance.HeadRadius * view.scale + bonus * 0.3
		if isHead or dBody <= Balance.BodyRadius * view.scale + bonus then
			-- the nearest zone wins, then the closest to the crosshair
			local score = (pos - origin).Magnitude + math.min(dHead, dBody)
			if score < bestScore then best, bestScore, bestPoint, bestHead = view, score, if isHead then head else pos, isHead end
		end
	end
	return best, bestPoint, bestHead
end

local NOTE = { locked = "🔒 Zone locked", range = "Out of range" }
function Walkers.start(list)
	folder = Instance.new("Folder")
	folder.Name = "Walkers"
	folder.Parent = workspace
	Walkers.folder = folder
	-- characters of the open zones first, then the rest while the player looks around
	local ids = {}
	for _, z in ipairs(Zones.Order) do for _, id in ipairs(Registry.ByZone[z]) do table.insert(ids, id) end end
	GodModel.preload(ids)
	State.message("walk", add)
	State.message("gone", Walkers.remove)
	for _, w in ipairs(list) do add(w) end
	local frame = 0
	RunService.RenderStepped:Connect(function()
		frame += 1
		local now, clock = State.now(), os.clock()
		for id, view in pairs(Walkers.views) do
			local w = view.w
			local pos = Walk.position(w, now)
			view.pos = pos
			if pos.X > Walk.Edge then
				Walkers.remove(id)
			else
				view.root.CFrame = CFrame.lookAt(pos, pos + Vector3.new(1, 0, 0.55))
				if frame % 2 == id % 2 or w.zone == "beach" then GodModel.walk(view.model, clock + id, (now - w.t) * w.v) end
				if view.beam then view.beam.CFrame = CFrame.new(pos + Vector3.new(0, 200, 0)) * CFrame.Angles(0, 0, math.pi / 2) end
				local aimed = Walkers.target == view
				-- names: the god in the crosshair, good ones in reach, and the great ones from anywhere on the balcony
				local tier = view.info.tier
				view.plate.Enabled = not State.revealing and (aimed or (tier >= (if w.zone == "beach" then 3 elseif Zones.Info[w.zone].distance < 500 then 5 else 6) and Walkers.status(view) == "ok") or (tier >= 6 and workspace.CurrentCamera.CFrame.Z < 40))
				if aimed ~= view.aimed then
					view.aimed = aimed
					view.note.Visible = aimed
				end
				if aimed then
					local st = Walkers.status(view)
					view.note.Text = NOTE[st] or NumberFormat.oneIn(view.god.spawn)
					view.note.TextColor3 = if st == "ok" then Color3.new(1, 1, 1) else Color3.fromHex("FF8A8A")
				end
			end
		end
	end)
end
return Walkers
