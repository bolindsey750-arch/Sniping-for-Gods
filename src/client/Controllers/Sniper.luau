--!nonstrict
-- Aiming and shooting for mouse, touch and gamepad.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local GodPath = require(Shared.GodPath)
local State = require(script.Parent.State)
local GodView = require(script.Parent.GodView)
local Effects = require(script.Parent.Effects)
local Sounds = require(script.Parent.Sounds)

local Sniper = { scoped = false, streak = 0, readyAt = 0, enabled = true, delay = 1 }
local player = Players.LocalPlayer
local held = false
local offset = CFrame.new() -- sway + kick currently applied to the camera
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.IgnoreWater = true
local BASE_FOV = 70

local function inputKind(): string
	local last = UserInputService:GetLastInputType()
	if last == Enum.UserInputType.Touch then return "touch" end
	if string.find(last.Name, "Gamepad") then return "gamepad" end
	return if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then "touch" else "mouse"
end
Sniper.inputKind = inputKind

local function aimRay(): Ray
	local cam = workspace.CurrentCamera
	if Sniper.scoped or inputKind() ~= "mouse" then
		local v = cam.ViewportSize
		return cam:ViewportPointToRay(v.X / 2, v.Y / 2)
	end
	local m = UserInputService:GetMouseLocation()
	return cam:ViewportPointToRay(m.X, m.Y)
end
local function assist(): number
	local kind = inputKind()
	local a = if kind == "mouse" then 0.008 elseif kind == "touch" then 0.045 else 0.035
	return if Sniper.scoped then a * 0.45 else a
end

-- Anything that needs the pointer adds a check here. While one is true the scope can't open,
-- because the scope locks the pointer to the middle and nothing could be clicked.
local blockers = {}
function Sniper.blockScopeWhile(check: () -> boolean) table.insert(blockers, check) end

function Sniper.setScope(on: boolean)
	if on == Sniper.scoped then return end
	if on then
		for _, check in ipairs(blockers) do if check() then return end end
	end
	if on and (not player.Character or not player.Character:FindFirstChildOfClass("Tool")) then return end
	Sniper.scoped = on
	Sounds.play("scope", if on then 1 else 0.8)
	local stats = State.stats()
	player.CameraMode = if on then Enum.CameraMode.LockFirstPerson else Enum.CameraMode.Classic
	if not on then
		local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
		if tool then
			for _, p in ipairs(tool:GetChildren()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 0 end end
		end
		player.CameraMinZoomDistance = 12
		task.delay(0.1, function() if not Sniper.scoped then player.CameraMinZoomDistance = 5 end end)
	else
		player.CameraMinZoomDistance = 0.5
	end
	UserInputService.MouseDeltaSensitivity = if on then math.clamp(1.3 / stats.zoom, 0.15, 1) else 1
	Effects.tween(workspace.CurrentCamera, 0.16, { FieldOfView = if on then BASE_FOV / stats.zoom else BASE_FOV })
	State.emit("scope")
end
function Sniper.toggleScope() Sniper.setScope(not Sniper.scoped) end

local function muzzle(root): Vector3
	local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
	local handle = tool and tool:FindFirstChild("Handle")
	if handle and not Sniper.scoped then
		return (handle.CFrame * CFrame.new(0, 0.5, tool:GetAttribute("MuzzleZ") or -4)).Position
	end
	local cam = workspace.CurrentCamera.CFrame
	return if Sniper.scoped then (cam * CFrame.new(0.4, -0.5, -2)).Position else root.Position + Vector3.new(0, 1.5, 0)
end

function Sniper.fire()
	if not Sniper.enabled or os.clock() < Sniper.readyAt then return end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or not State.data then return end
	local stats = State.stats()
	Sniper.delay = stats.delay
	Sniper.readyAt = os.clock() + stats.delay

	local ray = aimRay()
	local origin = root.Position + Vector3.new(0, 1.5, 0)
	local view, point, halo = GodView.pick(ray.Origin, ray.Direction, stats.range, assist())
	params.FilterDescendantsInstances = { player.Character, GodView.folder, Effects.folder }
	local from = muzzle(root)
	local sniper = State.data.sniper
	Sounds.shot(sniper)
	Effects.shake(if Sniper.scoped then 0.35 else 0.22)
	Effects.burst(from, stats.sniper.style.glow, 6, 0.8, 9)
	State.emit("fired")

	if view then
		-- keep players of other characters out of the way, like the server does
		local list = { player.Character, GodView.folder, Effects.folder }
		for _, other in ipairs(Players:GetPlayers()) do if other.Character then table.insert(list, other.Character) end end
		params.FilterDescendantsInstances = list
		local delta = point - origin
		if delta.Magnitude > stats.range then
			State.toast("Too far! Move closer or upgrade your range 🔭", "info")
			Effects.tracer(from, from + delta.Unit * stats.range, sniper)
			Net.Shot:FireServer(0, origin, delta.Unit, State.now())
			Sniper.setStreak(0)
			return
		end
		local wall = workspace:Raycast(origin, delta, params)
		if wall and (wall.Position - origin).Magnitude < delta.Magnitude - 6 * view.s.scale - 3 then
			Effects.tracer(from, wall.Position, sniper)
			Effects.burst(wall.Position, Color3.new(1, 1, 1), 8, 0.8, 10)
			Net.Shot:FireServer(0, origin, delta.Unit, State.now())
			Sniper.setStreak(0)
			return
		end
		Effects.tracer(from, point, sniper)
		Effects.burst(point, if halo then Color3.fromHex("FFD23F") else stats.sniper.style.glow, if halo then 18 else 10, 1.2, 16)
		Net.Shot:FireServer(view.s.id, origin, delta.Unit, State.now())
		Sniper.setStreak(Sniper.streak + 1)
	else
		local hit = workspace:Raycast(ray.Origin, ray.Direction * stats.range, params)
		local to = if hit then hit.Position else ray.Origin + ray.Direction * stats.range
		Effects.tracer(from, to, sniper)
		if hit then Effects.burst(to, Color3.new(1, 1, 1), 6, 0.7, 8) end
		Net.Shot:FireServer(0, origin, ray.Direction.Unit, State.now())
		Sniper.setStreak(0)
	end
end
function Sniper.setStreak(n: number)
	Sniper.streak = n
	State.streak = n
	State.emit("streak")
end
function Sniper.hold(on: boolean)
	held = on
	if on then Sniper.fire() end
end

function Sniper.start()
	-- MOUSE: left = shoot, quick right click or Q = scope (dragging with right still turns the camera)
	local rightDown, rightPos = 0, Vector2.zero
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			Sniper.hold(true)
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			rightDown, rightPos = os.clock(), Vector2.new(input.Position.X, input.Position.Y)
		elseif input.KeyCode == Enum.KeyCode.Q then
			Sniper.toggleScope()
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			held = false
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			local moved = (Vector2.new(input.Position.X, input.Position.Y) - rightPos).Magnitude
			if os.clock() - rightDown < 0.25 and moved < 8 then Sniper.toggleScope() end
			rightDown = 0
		end
	end)
	-- GAMEPAD: right trigger = shoot, left trigger = scope
	ContextActionService:BindAction("SFG_Fire", function(_, state)
		Sniper.hold(state == Enum.UserInputState.Begin)
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.ButtonR2)
	ContextActionService:BindAction("SFG_Scope", function(_, state)
		if state == Enum.UserInputState.Begin then Sniper.setScope(true) elseif state == Enum.UserInputState.End then Sniper.setScope(false) end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.ButtonL2)

	-- after travelling, look where the character looks, so W walks toward the place you came to see
	State.message("arrived", function()
		RunService.Heartbeat:Wait()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root or Sniper.scoped then return end
		local look = root.CFrame.LookVector
		offset = CFrame.new()
		workspace.CurrentCamera.CFrame = CFrame.lookAt(root.Position - look * 13 + Vector3.new(0, 6, 0), root.Position + look * 12 + Vector3.new(0, 2, 0))
	end)

	-- Sway and recoil nudge the camera. The nudge is removed before the camera script runs so it never drifts.
	RunService:BindToRenderStep("SFG_Before", Enum.RenderPriority.Camera.Value - 1, function()
		local cam = workspace.CurrentCamera
		cam.CFrame = cam.CFrame * offset:Inverse()
		offset = CFrame.new()
	end)
	RunService:BindToRenderStep("SFG_After", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local cam = workspace.CurrentCamera
		if not State.data then return end
		local t = os.clock()
		local x, y = 0, 0
		if Sniper.scoped then
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			local moving = hum and hum.MoveDirection.Magnitude > 0.1
			local sway = math.rad(State.stats().sway) * (if moving then 2.2 else 1) * 0.55
			x, y = math.sin(t * 0.9) * sway, math.sin(t * 1.7 + 1) * sway * 0.6
		end
		if Effects.kick > 0.01 then
			y += math.rad(Effects.kick * 2.4)
			x += math.rad((math.noise(t * 30, 0) * Effects.kick) * 2)
			Effects.kick *= math.exp(-dt * 11)
		else
			Effects.kick = 0
		end
		-- the scope locks the pointer to the middle; always hand it back afterwards so menus can be clicked
		if not Sniper.scoped and UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
		offset = CFrame.Angles(y, x, 0)
		cam.CFrame = cam.CFrame * offset

		-- what are we pointing at?
		local ray = aimRay()
		local view = GodView.pick(ray.Origin, ray.Direction, State.stats().range, assist())
		if view ~= GodView.target then
			GodView.target = view
			State.emit("target")
		end
		-- hide our own rifle while looking through the scope
		local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
		if tool and Sniper.scoped then
			for _, p in ipairs(tool:GetChildren()) do if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end end
		end
		if held and os.clock() >= Sniper.readyAt then Sniper.fire() end
	end)

	local function onCharacter(char)
		Sniper.setScope(false)
		held = false
		local hum = char:WaitForChild("Humanoid", 10)
		if hum then hum.Died:Connect(function() Sniper.setScope(false) held = false end) end
	end
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then task.spawn(onCharacter, player.Character) end
	State.on("sniper", function() if Sniper.scoped then Sniper.setScope(false) end end)
end
return Sniper
