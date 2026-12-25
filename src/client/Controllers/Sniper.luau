--!nonstrict
-- Aiming and shooting for mouse, touch and gamepad.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Net = require(Shared.Net)
local State = require(script.Parent.State)
local Walkers = require(script.Parent.Walkers)
local Effects = require(script.Parent.Effects)
local Sounds = require(script.Parent.Sounds)

local Sniper = { scoped = false, readyAt = 0, enabled = true, delay = 1 }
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

-- The cursor stays free until the sniper is scoped or a shot is held.
function Sniper.pointerFree(): boolean
	if State.menuOpen or State.revealing or inputKind() ~= "mouse" then return true end
	return not Sniper.scoped and not held
end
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

-- the mouse wheel zooms between a third and all of the rifle's magnification; the choice is remembered
local wheel = 1
local function look(on: boolean)
	local zoom = if on then math.max(1.8, State.sniper().zoom * wheel) else 1
	Effects.tween(workspace.CurrentCamera, 0.16, { FieldOfView = BASE_FOV / zoom })
end
local function syncPointer()
	local free = Sniper.pointerFree()
	UserInputService.MouseIconEnabled = free
	if free then
		if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
		local zoom = if Sniper.scoped then math.max(1.8, State.sniper().zoom * wheel) else 1
		UserInputService.MouseDeltaSensitivity = if Sniper.scoped then math.clamp(0.55 / zoom, 0.05, 0.28) else 1
	else
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
		local zoom = if Sniper.scoped then math.max(1.8, State.sniper().zoom * wheel) else 1
		UserInputService.MouseDeltaSensitivity = if Sniper.scoped then math.clamp(0.55 / zoom, 0.05, 0.28) else 0.42
	end
end

function Sniper.setScope(on: boolean)
	if on == Sniper.scoped then return end
	if on then
		for _, check in ipairs(blockers) do if check() then return end end
	end
	if on and (not player.Character or not player.Character:FindFirstChildOfClass("Tool")) then return end
	Sniper.scoped = on
	Sounds.play("scope", if on then 1 else 0.8)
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
	look(on)
	syncPointer()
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
	if State.revealing or State.menuOpen or os.clock() < Sniper.readyAt then return end
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root or not State.data then return end
	local info = State.sniper()
	Sniper.delay = info.delay
	Sniper.readyAt = os.clock() + info.delay

	local ray = aimRay()
	local view, point, head = Walkers.pick(ray.Origin, ray.Direction, assist())
	params.FilterDescendantsInstances = { player.Character, Walkers.folder, Effects.folder }
	local from = muzzle(root)
	Sounds.shot(info.id)
	Effects.shake(if Sniper.scoped then 0.35 else 0.22)
	Effects.burst(from, info.style.glow, 6, 0.8, 9)
	State.emit("fired")

	local origin = root.Position + Vector3.new(0, 1.5, 0)
	local status = view and Walkers.status(view)
	if view and status == "ok" then
		Effects.tracer(from, point, info.id)
		Effects.burst(point, if head then Color3.fromHex("FFD23F") else view.info.color, if head then 26 else 16, 1.4 * view.scale, 22)
		Sounds.play(if head then "crit" else "hit")
		if head then Effects.number(point, "HEAD SHOT!  LUCK x2", Color3.fromHex("FFD23F"), 30) end
		Net.Shot:FireServer(view.w.id, origin, (point - origin).Unit, State.now())
	else
		local hit = workspace:Raycast(ray.Origin, ray.Direction * info.range, params)
		local to = if hit then hit.Position else ray.Origin + ray.Direction * info.range
		Effects.tracer(from, to, info.id)
		if hit then Effects.burst(to, Color3.new(1, 1, 1), 6, 0.7, 8) end
		if view then
			Effects.number(to, if status == "range" then "Too far for this rifle" else "That zone is still locked", Color3.fromHex("FF9A9A"), 24)
			Sounds.play("error")
		end
	end
end
function Sniper.hold(on: boolean)
	held = on
	syncPointer()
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
			syncPointer()
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			local moved = (Vector2.new(input.Position.X, input.Position.Y) - rightPos).Magnitude
			if os.clock() - rightDown < 0.25 and moved < 8 then Sniper.toggleScope() end
			rightDown = 0
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if Sniper.scoped and input.UserInputType == Enum.UserInputType.MouseWheel then
			wheel = math.clamp(wheel * 1.18 ^ input.Position.Z, 0.33, 1)
			look(true)
		end
	end)
	-- GAMEPAD: right trigger = shoot, left trigger = scope
	ContextActionService:BindAction("SFG_Fire", function(_, state)
		if State.menuOpen then return Enum.ContextActionResult.Pass end
		Sniper.hold(state == Enum.UserInputState.Begin)
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.ButtonR2)
	ContextActionService:BindAction("SFG_Scope", function(_, state)
		if State.menuOpen then return Enum.ContextActionResult.Pass end
		if state == Enum.UserInputState.Begin then Sniper.setScope(true) elseif state == Enum.UserInputState.End then Sniper.setScope(false) end
		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.ButtonL2)

	-- Sway and recoil nudge the camera. The nudge is removed before the camera script runs so it never drifts.
	RunService:BindToRenderStep("SFG_Before", Enum.RenderPriority.Camera.Value - 1, function()
		if State.revealing then return end
		local cam = workspace.CurrentCamera
		cam.CFrame = cam.CFrame * offset:Inverse()
		offset = CFrame.new()
	end)
	RunService:BindToRenderStep("SFG_After", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local cam = workspace.CurrentCamera
		if not State.data or State.revealing then return end
		local t = os.clock()
		local x, y = 0, 0
		if Sniper.scoped then
			local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
			local moving = hum and hum.MoveDirection.Magnitude > 0.1
			local sway = math.rad(State.sniper().sway) * (if moving then 2.2 else 1) * 0.55
			x, y = math.sin(t * 0.9) * sway, math.sin(t * 1.7 + 1) * sway * 0.6
		end
		if Effects.kick > 0.01 then
			y += math.rad(Effects.kick * 2.4)
			x += math.rad((math.noise(t * 30, 0) * Effects.kick) * 2)
			Effects.kick *= math.exp(-dt * 11)
		else
			Effects.kick = 0
		end
		syncPointer()
		offset = CFrame.Angles(y, x, 0)
		cam.CFrame = cam.CFrame * offset

		-- what are we pointing at?
		local ray = aimRay()
		local view = Walkers.pick(ray.Origin, ray.Direction, assist())
		if view ~= Walkers.target then
			Walkers.target = view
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
	-- after the camera scripts, so a scoped sniper keeps the cursor locked
	RunService:BindToRenderStep("SFG_Pointer", Enum.RenderPriority.Last.Value, function()
		if State.data then syncPointer() end
	end)
end
return Sniper
