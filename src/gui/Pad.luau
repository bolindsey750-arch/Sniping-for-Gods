--!nonstrict
-- Controller menus: D-pad moves between buttons, A activates, B closes or leaves the menu.
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local State = require(Client.Controllers.State)
local Sniper = require(Client.Controllers.Sniper)

local Pad = {}
local gui
local panels
local hudFocus = false

local function gamepadEvent(input)
	return string.find(input.UserInputType.Name, "Gamepad") ~= nil
end

local function visibleChain(obj)
	local node = obj
	while node and node ~= gui do
		if node:IsA("GuiObject") and not node.Visible then return false end
		node = node.Parent
	end
	return true
end

local function collect(root)
	local list = {}
	if not root then return list end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("GuiButton") and d.Selectable and visibleChain(d) then
			table.insert(list, d)
		end
	end
	return list
end

local function currentRoot()
	if panels.current then
		for _, child in ipairs(gui:GetChildren()) do
			if child:FindFirstChild("Body") and child.Visible then return child end
		end
	end
	return gui:FindFirstChild("Hud")
end

local function selectFirst()
	local list = collect(currentRoot())
	if list[1] then
		GuiService.SelectedObject = list[1]
	end
end

local function move(dx, dy)
	local list = collect(currentRoot())
	if #list == 0 then return end
	local current = GuiService.SelectedObject
	local index = table.find(list, current) or 1
	if dx ~= 0 then
		index = ((index - 1 + dx) % #list) + 1
	elseif dy ~= 0 then
		index = math.clamp(index + dy, 1, #list)
	end
	GuiService.SelectedObject = list[index]
end

function Pad.start(screen, panelApi)
	gui, panels = screen, panelApi
	GuiService.AutoSelectGuiEnabled = true
	GuiService.GuiNavigationEnabled = true

	local function refresh()
		if panels.current then
			hudFocus = false
			task.defer(selectFirst)
		elseif not hudFocus then
			GuiService.SelectedObject = nil
		end
	end
	State.on("panel", refresh)

	UserInputService.InputBegan:Connect(function(input, processed)
		if processed or not gamepadEvent(input) then return end
		local key = input.KeyCode
		if key == Enum.KeyCode.ButtonB then
			if panels.current then
				panels.close()
			else
				hudFocus = false
				GuiService.SelectedObject = nil
			end
			return
		end
		if key == Enum.KeyCode.ButtonA and GuiService.SelectedObject then
			return
		end
		local dirs = {
			[Enum.KeyCode.DPadLeft] = { -1, 0 },
			[Enum.KeyCode.DPadRight] = { 1, 0 },
			[Enum.KeyCode.DPadUp] = { 0, -1 },
			[Enum.KeyCode.DPadDown] = { 0, 1 },
		}
		local dir = dirs[key]
		if not dir then return end
		if not panels.current and not hudFocus then
			hudFocus = true
			selectFirst()
			return
		end
		move(dir[1], dir[2])
	end)

	-- Keep shooting from firing while a menu is open.
	ContextActionService:BindAction("SFG_PadMenu", function(_, state, input)
		if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
		if panels.current and (input.KeyCode == Enum.KeyCode.ButtonR2 or input.KeyCode == Enum.KeyCode.ButtonL2) then
			return Enum.ContextActionResult.Sink
		end
		return Enum.ContextActionResult.Pass
	end, false, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonL2)

	State.on("scope", function()
		if Sniper.scoped then
			hudFocus = false
			GuiService.SelectedObject = nil
		end
	end)
end

return Pad
