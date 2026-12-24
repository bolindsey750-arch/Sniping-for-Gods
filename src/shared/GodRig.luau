--!nocheck
-- Loads official Roblox characters for the looks in GodModels, poses them and puts them on a god model.
-- Works on the client (gods) and on the server (statues, shopkeepers). Everything here can fail safely:
-- if a character can't be loaded, the caller gets nil and keeps the part-built model.
local Players = game:GetService("Players")
local GodRig = {}
local CF, A, V = CFrame.new, CFrame.Angles, Vector3.new
local rad, sin = math.rad, math.sin

local HEIGHT = 5.9 -- studs from sole to crown for a god of scale 1
local FEET = -2.95 -- where the soles are, measured from the middle of the god
local WORKERS, TRIES = 4, 3
GodRig.Feet = FEET

-- parents come before children
local JOINTS = {
	{ "Root", "HumanoidRootPart", "LowerTorso", "RootRigAttachment" },
	{ "Waist", "LowerTorso", "UpperTorso", "WaistRigAttachment" },
	{ "Neck", "UpperTorso", "Head", "NeckRigAttachment" },
	{ "RightShoulder", "UpperTorso", "RightUpperArm", "RightShoulderRigAttachment" },
	{ "RightElbow", "RightUpperArm", "RightLowerArm", "RightElbowRigAttachment" },
	{ "RightWrist", "RightLowerArm", "RightHand", "RightWristRigAttachment" },
	{ "LeftShoulder", "UpperTorso", "LeftUpperArm", "LeftShoulderRigAttachment" },
	{ "LeftElbow", "LeftUpperArm", "LeftLowerArm", "LeftElbowRigAttachment" },
	{ "LeftWrist", "LeftLowerArm", "LeftHand", "LeftWristRigAttachment" },
	{ "RightHip", "LowerTorso", "RightUpperLeg", "RightHipRigAttachment" },
	{ "RightKnee", "RightUpperLeg", "RightLowerLeg", "RightKneeRigAttachment" },
	{ "RightAnkle", "RightLowerLeg", "RightFoot", "RightAnkleRigAttachment" },
	{ "LeftHip", "LowerTorso", "LeftUpperLeg", "LeftHipRigAttachment" },
	{ "LeftKnee", "LeftUpperLeg", "LeftLowerLeg", "LeftKneeRigAttachment" },
	{ "LeftAnkle", "LeftLowerLeg", "LeftFoot", "LeftAnkleRigAttachment" },
}
-- degrees: x bends forward, y turns, z leans to the god's left (so + moves the right arm outwards)
local FLOAT = { RightHip = { 8, 0, 4 }, RightKnee = { -18, 0, 0 }, RightAnkle = { -24, 0, 0 }, LeftHip = { 30, 0, -4 }, LeftKnee = { -58, 0, 0 }, LeftAnkle = { -28, 0, 0 } }
local STAND = { RightHip = { 0, 0, 5 }, LeftHip = { 0, 0, -5 }, RightAnkle = { 0, 0, -5 }, LeftAnkle = { 0, 0, 5 } }
local POSES = {
	open = { legs = FLOAT, RightShoulder = { 12, 0, 30 }, RightElbow = { 38, 0, 0 }, LeftShoulder = { 12, 0, -30 }, LeftElbow = { 38, 0, 0 } },
	calm = { legs = FLOAT, Neck = { -8, 0, 0 }, RightShoulder = { 26, 0, 12 }, RightElbow = { 62, 0, -14 }, LeftShoulder = { 26, 0, -12 }, LeftElbow = { 62, 0, 14 } },
	proud = { legs = STAND, Waist = { 5, 0, 0 }, RightShoulder = { -8, 0, 24 }, RightElbow = { 40, 0, -10 }, LeftShoulder = { -8, 0, -24 }, LeftElbow = { 40, 0, 10 } },
	fierce = { legs = FLOAT, Waist = { -8, 0, 0 }, Neck = { 6, 0, 0 }, RightShoulder = { 30, 0, 42 }, RightElbow = { 62, 0, 0 }, LeftShoulder = { 30, 0, -42 }, LeftElbow = { 62, 0, 0 } },
	stand = { legs = STAND, RightShoulder = { 0, 0, 10 }, RightElbow = { 14, 0, 0 }, LeftShoulder = { 0, 0, -10 }, LeftElbow = { 14, 0, 0 } },
}
-- an arm that carries something is held out in front, so the item stands clear of the body
local HOLD = { fierce = { 40, 0, 34, 70 }, other = { 22, 0, 20, 72 } }
local LOOKS = { hat = "HatAccessory", hair = "HairAccessory", face = "FaceAccessory", back = "BackAccessory", neck = "NeckAccessory", shoulder = "ShouldersAccessory", front = "FrontAccessory", waist = "WaistAccessory" }
local SLOTS = { Hat = "HatAccessory", Hair = "HairAccessory", Face = "FaceAccessory", Back = "BackAccessory", Neck = "NeckAccessory", Shoulder = "ShouldersAccessory", Front = "FrontAccessory", Waist = "WaistAccessory" }

-- GEAR: the server puts the weapons in ReplicatedStorage.Gear (see server/World/Gear)
local GEAR_SIZE = 1.25
local function placeGear(rig: Model, look, parts, level: CFrame)
	local store = game:GetService("ReplicatedStorage"):FindFirstChild("Gear")
	for side, name in pairs({ r = "Right", l = "Left" }) do
		local want, hand = look[side], parts[name .. "Hand"]
		if want == false then
			rig:SetAttribute(side, true) -- nothing in this hand
		elseif want and store and hand then
			local shield = type(want) == "table"
			local id = if shield then "shield" .. want.shield else tostring(want)
			local gear = store:FindFirstChild(id)
			local give = os.clock() + 20
			while not gear and not store:GetAttribute("Done") and os.clock() < give do
				task.wait(0.2)
				gear = store:FindFirstChild(id)
			end
			if gear and gear.PrimaryPart then
				local g = gear:Clone()
				g.Name = "Gear" .. name
				g:ScaleTo(g:GetScale() * GEAR_SIZE)
				local handle, s = g.PrimaryPart, if side == "r" then 1 else -1
				local grip = hand:FindFirstChild(name .. "GripAttachment")
				local at = level.Rotation + hand.CFrame:PointToWorldSpace(if grip then grip.CFrame.Position else V())
				if shield then
					-- shields face forward: thinnest side ahead, longest side up
					local z = handle.Size
					local flat = if z.X <= z.Y and z.X <= z.Z then A(0, math.pi / 2, 0) elseif z.Y <= z.X and z.Y <= z.Z then A(math.pi / 2, 0, 0) else CF()
					handle.CFrame = at * CF(-0.1 * s, 0.1, -0.35) * flat
				else
					local hold = gear:GetAttribute("Grip") or CF()
					hold = CF(hold.Position * GEAR_SIZE) * hold.Rotation
					handle.CFrame = at * A(rad(-6), 0, rad(-s * 6)) * hold:Inverse()
				end
				local weld = Instance.new("Weld")
				weld.Name = "Grip"
				weld.Part0, weld.Part1, weld.C0 = hand, handle, hand.CFrame:ToObjectSpace(handle.CFrame)
				weld.Parent = handle
				rig:SetAttribute(side, true)
				g.Parent = rig
			end
		end
	end
end

local function describe(look)
	local d = Players:GetHumanoidDescriptionFromOutfitId(look.outfit)
	if look.strip then
		for slot, prop in pairs(SLOTS) do
			if look.strip == true or table.find(look.strip, slot) then d[prop] = "" end
		end
	end
	for key, prop in pairs(LOOKS) do
		local add = look[key]
		if add then
			local ids = if type(add) == "table" then add else { add }
			if d[prop] ~= "" then table.insert(ids, 1, d[prop]) end
			d[prop] = table.concat(ids, ",")
		end
	end
	if look.skin then
		local c = Color3.fromHex(look.skin)
		for _, k in ipairs({ "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" }) do d[k] = c end
	end
	if look.look then d.Face = look.look end
	return d
end

local function strip(part, color, material, reflect)
	for _, c in ipairs(part:GetChildren()) do
		if c:IsA("SurfaceAppearance") then c:Destroy() elseif c:IsA("SpecialMesh") then c.TextureId = "" end
	end
	if part:IsA("MeshPart") then part.TextureID = "" end
	part.Color, part.Material, part.Reflectance = color, material or Enum.Material.SmoothPlastic, reflect or 0
end
-- Turns a whole character into one colour, like a statue. style = { color, color2, material, reflect }
function GodRig.paint(rig: Instance, style)
	for _, p in ipairs(rig:GetDescendants()) do
		if p:IsA("Humanoid") or p:IsA("BodyColors") or p:IsA("Clothing") then
			p:Destroy() -- would put the old skin back
		elseif p:IsA("BasePart") and p.Transparency < 1 then
			strip(p, if p.Parent ~= rig and style.color2 then style.color2 else style.color, style.material, style.reflect)
		elseif p:IsA("Decal") then
			p.Transparency = 1
		end
	end
end
-- Blessed gods keep their look and get a shimmering shell of light. Gilded ones also wear and carry pure gold.
local AURA = { Gilded = { "FFB31A" }, Astral = { "8A5BFF", "4DB8FF" }, Prismatic = { "FF4D6D", "FFB02E", "F7F13B", "4DFF88", "3DC8FF", "A45BFF" }, Primordial = { "FF5A1E", "FF2E1E" } }
function GodRig.bless(rig: Model, blessing: string, still: boolean?)
	local colors = AURA[blessing]
	if not colors then return end
	if blessing == "Primordial" then
		-- older than colour: black stone with fire in the cracks
		for _, x in ipairs(rig:GetChildren()) do if x:IsA("Humanoid") or x:IsA("BodyColors") or x:IsA("Clothing") then x:Destroy() end end
	end
	local shell = Instance.new("Model")
	shell.Name = "Aura"
	local n = 0
	for _, p in ipairs(rig:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 1 then
			if p.Parent ~= rig then
				if blessing == "Gilded" then
					strip(p, Color3.fromHex("F2A007"), nil, 0.06)
				elseif blessing == "Primordial" then
					strip(p, Color3.fromHex("2A0E0A"), Enum.Material.CrackedLava)
				end
			elseif blessing == "Primordial" then
				strip(p, Color3.fromHex("1A0B0A"), Enum.Material.CrackedLava)
			end
			if p.Parent == rig and not still then
				n += 1
				local s = p:Clone()
				s:ClearAllChildren()
				strip(s, Color3.fromHex(colors[(n - 1) % #colors + 1]), Enum.Material.ForceField)
				s.Transparency = if blessing == "Gilded" then 0.3 else 0.55
				s.Size = p.Size * 1.07
				s.CastShadow = false
				local w = Instance.new("Weld")
				w.Part0, w.Part1 = p, s
				w.Parent = s
				s.Parent = shell
			end
		end
	end
	shell.Parent = rig
end

-- Turns a fresh Roblox character into a light, posed template.
local SKIN = { Head = "HeadColor", UpperTorso = "TorsoColor", LowerTorso = "TorsoColor" }
for _, side in ipairs({ "Left", "Right" }) do
	for _, n in ipairs({ "UpperArm", "LowerArm", "Hand" }) do SKIN[side .. n] = side .. "ArmColor" end
	for _, n in ipairs({ "UpperLeg", "LowerLeg", "Foot" }) do SKIN[side .. n] = side .. "LegColor" end
end
local function prepare(rig: Model, look, hands, d)
	local parts = {}
	for _, x in ipairs(rig:GetDescendants()) do
		if x:IsA("BasePart") then
			x.Anchored, x.CanCollide, x.CanTouch, x.CanQuery, x.Massless = false, false, false, false, true
			if x.Parent == rig then
				parts[x.Name] = x
				if SKIN[x.Name] then x.Color = d[SKIN[x.Name]] end
			end
		elseif x:IsA("LuaSourceContainer") or x:IsA("Sound") or x:IsA("Motor6D") or x:IsA("AnimationConstraint") or x:IsA("BallSocketConstraint") or x:IsA("NoCollisionConstraint") then
			x:Destroy()
		end
	end
	local hrp = assert(parts.HumanoidRootPart, "no root part")
	hrp.Transparency = 1
	rig.PrimaryPart = hrp
	-- The Humanoid only stays to blend skin colour, face and clothes into the textures. It must not do anything else.
	local human = rig:FindFirstChildOfClass("Humanoid")
	if human then
		human.EvaluateStateMachine = false
		human.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		human.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	end
	-- size: every character ends up equally tall, whatever its proportions
	local foot = parts.LeftFoot.Position.Y - parts.LeftFoot.Size.Y / 2
	local top = parts.Head.Position.Y + parts.Head.Size.Y / 2
	local tall = math.max(1, top - foot)
	-- slim characters get a little extra, so they don't look small next to broad ones
	local slim = math.clamp((0.42 * tall / math.max(0.5, parts.UpperTorso.Size.X)) ^ 0.45, 1, 1.2)
	local k = HEIGHT / tall * slim * (look.size or 1)
	local lift = (hrp.Position.Y - foot) * k + FEET
	rig:ScaleTo(rig:GetScale() * k)
	-- joints, built from the attachments every body part has
	local pose = POSES[look.pose or "open"]
	local moved = {} -- part -> how far it moved, for the accessories on it
	for _, j in ipairs(JOINTS) do
		local p0, p1 = parts[j[2]], parts[j[3]]
		local a0, a1 = p0 and p0:FindFirstChild(j[4]), p1 and p1:FindFirstChild(j[4])
		if a0 and a1 then
			local bend = pose[j[1]] or pose.legs[j[1]] or { 0, 0, 0 }
			for side, name in pairs({ R = "Right", L = "Left" }) do
				if hands[side] then
					local hold = HOLD[look.pose] or HOLD.other
					local s = if side == "R" then 1 else -1
					if j[1] == name .. "Shoulder" then bend = { hold[1], 0, hold[3] * s } elseif j[1] == name .. "Elbow" then bend = { hold[4], 0, 0 } end
				end
			end
			local m = Instance.new("Motor6D")
			m.Name = j[1]
			m.C0 = a0.CFrame * A(rad(bend[1]), rad(bend[2]), rad(bend[3]))
			m.C1 = a1.CFrame
			local was = p1.CFrame
			p1.CFrame = p0.CFrame * m.C0 * m.C1:Inverse()
			moved[p1] = p1.CFrame * was:Inverse()
			m.Part0, m.Part1 = p0, p1
			m.Parent = p1
		end
	end
	-- accessories follow the part they sit on
	for _, acc in ipairs(rig:GetChildren()) do
		if acc:IsA("Accessory") then
			local handle = acc:FindFirstChild("Handle")
			local weld = handle and handle:FindFirstChildWhichIsA("JointInstance")
			local on = weld and (if weld.Part0 == handle then weld.Part1 else weld.Part0)
			if on and moved[on] then handle.CFrame = moved[on] * handle.CFrame end
		end
	end
	placeGear(rig, look, parts, hrp.CFrame)
	if look.tint then GodRig.paint(rig, { color = Color3.fromHex(look.tint), reflect = 0.12 }) end
	rig.Name = "Rig"
	rig:SetAttribute("Lift", lift)
	rig:SetAttribute("armR", hands.R or nil)
	rig:SetAttribute("armL", hands.L or nil)
	return rig
end

-- LOADING -----------------------------------------------------------------------------------------
local cache, queue, busy = {}, {}, 0 -- key -> { state, rig, waiting }
local function work()
	busy += 1
	while #queue > 0 do
		local e = table.remove(queue, 1)
		for try = 1, TRIES do
			local ok, result = pcall(function()
				local d = describe(e.look)
				local rig = Players:CreateHumanoidModelFromDescription(d, Enum.HumanoidRigType.R15)
				return prepare(rig, e.look, e.hands, d)
			end)
			if ok then
				e.rig = result
				break
			end
			if try == TRIES then
				warn("[Looks] " .. e.key .. " uses its simple model: " .. tostring(result))
			else
				task.wait(try * 2)
			end
		end
		e.state = if e.rig then "ready" else "failed"
		local waiting = e.waiting
		e.waiting = {}
		for _, fn in ipairs(waiting) do task.spawn(fn, e.rig) end
	end
	busy -= 1
end
-- Calls back with the template, or nil if it can't be loaded. Straight away if it is already known.
function GodRig.request(key: string, look, recipe, callback, later: boolean?)
	local e = cache[key]
	if e and e.state ~= "loading" then return callback(e.rig) end
	if not e then
		e = { key = key, state = "loading", look = look, hands = { R = look.r ~= false and (look.r or recipe.r) ~= nil, L = look.l ~= false and (look.l or recipe.l) ~= nil }, waiting = {} }
		cache[key] = e
		if later then table.insert(queue, e) else table.insert(queue, 1, e) end
		if busy < WORKERS then task.spawn(work) end
	elseif not later then
		-- somebody is looking at this one now: move it to the front
		local i = table.find(queue, e)
		if i then table.remove(queue, i) table.insert(queue, 1, e) end
	end
	if e.state ~= "loading" then return callback(e.rig) end
	table.insert(e.waiting, callback)
end
function GodRig.ready(key: string): boolean return cache[key] ~= nil and cache[key].state == "ready" end

-- ATTACHING ---------------------------------------------------------------------------------------
local moving = setmetatable({}, { __mode = "k" }) -- model -> { { motor, c0, name } }
-- options: still (no joints), blessing, paint
function GodRig.attach(model: Model, template: Model, options)
	local root, scale = model.PrimaryPart, model:GetAttribute("Scale") or 1
	local rig = template:Clone()
	rig:ScaleTo(rig:GetScale() * scale)
	local mount = CF(0, template:GetAttribute("Lift") * scale, 0)
	rig:PivotTo(root.CFrame * mount)
	if options.blessing then GodRig.bless(rig, options.blessing, options.still) end
	if options.paint then GodRig.paint(rig, options.paint) end
	-- hands take over the items
	for side, hand in pairs({ itemR = rig:FindFirstChild("RightHand"), itemL = rig:FindFirstChild("LeftHand") }) do
		local s = if side == "itemR" then 1 else -1
		if template:GetAttribute(if s == 1 then "r" else "l") then
			-- real gear (or an empty hand) replaces the recipe's item
			for _, p in ipairs(model:GetChildren()) do
				if p.Name == side or p.Name == side .. "Part" then p:Destroy() end
			end
			continue
		end
		local grip = root.CFrame.Rotation * A(rad(-6), 0, rad(-s * 6)) + hand.Position
		if options.still then
			local from = root.CFrame * CF(options.pivots[side] * scale)
			local delta = grip * from:Inverse()
			for _, p in ipairs(model:GetChildren()) do
				if p.Name == side .. "Part" then p.CFrame = delta * p.CFrame end
			end
		else
			local joint = model:FindFirstChild(side)
			local weld = joint and joint:FindFirstChild("Joint")
			if weld then
				weld.Part0 = hand
				weld.C0 = hand.CFrame:Inverse() * grip
			end
		end
	end
	local hrp = rig.PrimaryPart
	if options.still then
		for _, p in ipairs(rig:GetDescendants()) do
			if p:IsA("BasePart") then p.Anchored = true elseif p:IsA("JointInstance") then p:Destroy() end
		end
	else
		local weld = Instance.new("Weld")
		weld.Name = "Mount"
		weld.Part0, weld.Part1, weld.C0 = root, hrp, mount
		weld.Parent = hrp
		local list = {}
		for _, p in ipairs(rig:GetChildren()) do
			local m = p:FindFirstChildOfClass("Motor6D")
			if m then
				local rest = m.Part0:FindFirstChild(m.Name .. "RigAttachment")
				table.insert(list, { m, m.C0, m.Name, if rest then rest.CFrame else m.C0 })
			end
		end
		moving[model] = list
	end
	rig.Parent = model
	return rig
end

-- Gentle breathing and floating, layered on the pose.
local SWAY = {
	Waist = function(t) return A(sin(t * 1.5) * 0.035, sin(t * 0.7) * 0.05, 0) end,
	Neck = function(t) return A(sin(t * 1.7) * 0.05, sin(t * 0.9) * 0.16, sin(t * 1.3) * 0.04) end,
	RightShoulder = function(t) return A(sin(t * 1.9) * 0.07, 0, 0.03 + sin(t * 1.5) * 0.05) end,
	LeftShoulder = function(t) return A(sin(t * 1.9 + 1) * 0.07, 0, -0.03 - sin(t * 1.5) * 0.05) end,
	RightElbow = function(t) return A(sin(t * 1.9 - 0.6) * 0.06, 0, 0) end,
	LeftElbow = function(t) return A(sin(t * 1.9 + 0.4) * 0.06, 0, 0) end,
	RightHip = function(t) return A(sin(t * 1.4) * 0.07, 0, 0) end,
	LeftHip = function(t) return A(sin(t * 1.4 + 1.8) * 0.08, 0, 0) end,
	RightKnee = function(t) return A(-math.abs(sin(t * 1.4 + 0.6)) * 0.09, 0, 0) end,
	LeftKnee = function(t) return A(-math.abs(sin(t * 1.4 + 2.2)) * 0.09, 0, 0) end,
}
function GodRig.animate(model: Model, t: number)
	for _, j in ipairs(moving[model] or {}) do
		local f = SWAY[j[3]]
		if f then j[1].C0 = j[2] * f(t) end
	end
end

-- A proud stride. Legs and free arms swing from the straight pose; an arm that carries something keeps still.
function GodRig.walk(model: Model, t: number, step: number)
	local scale = model:GetAttribute("Scale") or 1
	local phase = step / (1.15 * scale)
	local s, c = sin(phase), math.cos(phase)
	local rig = model:FindFirstChild("Rig")
	for _, j in ipairs(moving[model] or {}) do
		local name, rest = j[3], j[4]
		if name == "RightHip" then
			j[1].C0 = rest * A(s * 0.62, 0, 0.03)
		elseif name == "LeftHip" then
			j[1].C0 = rest * A(-s * 0.62, 0, -0.03)
		elseif name == "RightKnee" then
			j[1].C0 = rest * A(-math.max(0, c) * 0.95 - 0.06, 0, 0)
		elseif name == "LeftKnee" then
			j[1].C0 = rest * A(-math.max(0, -c) * 0.95 - 0.06, 0, 0)
		elseif name == "RightAnkle" or name == "LeftAnkle" then
			j[1].C0 = rest
		elseif name == "RightShoulder" and rig and not rig:GetAttribute("armR") then
			j[1].C0 = rest * A(-s * 0.5, 0, 0.12)
		elseif name == "LeftShoulder" and rig and not rig:GetAttribute("armL") then
			j[1].C0 = rest * A(s * 0.5, 0, -0.12)
		elseif name == "Root" then
			j[1].C0 = CF(0, math.abs(s) * 0.13 * scale, 0) * rest * A(-0.04, s * 0.07, 0)
		else
			local f = SWAY[name]
			if f then j[1].C0 = j[2] * f(t) end
		end
	end
end

return GodRig
