--!nonstrict
-- Shows the gods standing in every base. Only the ones near the camera are built.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GodModel = require(Shared.GodModel)
local BaseLayout = require(Shared.BaseLayout)
local Formulas = require(Shared.Formulas)
local NumberFormat = require(Shared.NumberFormat)
local Gods = require(Shared.Config.Gods)
local Rarities = require(Shared.Config.Rarities)
local State = require(script.Parent.State)
local BaseView = {}
local plots = {} -- plot -> { userId, gods = { ["1"] = { id, b } } }
local built = {} -- "plot:slot" -> { model, key, cf, dist }
local folder: Folder

local function label(root, entry, scale)
	local god = Gods.Info[entry.id]
	local info = Rarities.Info[god.rarity]
	local bless = Rarities.Blessings[entry.b or "None"]
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(180, 46)
	bb.StudsOffsetWorldSpace = Vector3.new(0, 5.4 * scale, 0)
	bb.MaxDistance = 48
	bb.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.RichText = true
	t.Font = Enum.Font.FredokaOne
	t.TextSize = 17
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Text = string.format('%s%s\n<font color="#%s">%s</font>  💎 %s/s', if bless.label ~= "" then bless.label .. " " else "", god.short, info.color:ToHex(), god.rarity, NumberFormat.short(Formulas.godIncome(entry)))
	local s = Instance.new("UIStroke")
	s.Thickness, s.Color = 2, Color3.fromRGB(28, 16, 48)
	s.Parent = t
	t.Parent = bb
	bb.Parent = root
end

local function refresh()
	local cam = workspace.CurrentCamera.CFrame.Position
	local lowSpec = State.data.settings.low or UserInputService.TouchEnabled
	local reach, limit = if lowSpec then 95 else 170, if lowSpec then 24 else 70
	local want = {}
	for plot, info in pairs(plots) do
		if (BaseLayout.plot(plot).Position - cam).Magnitude < reach + 45 then
			for slot, entry in pairs(info.gods) do
				local cf = BaseLayout.slot(plot, tonumber(slot) or 1)
				local d = (cf.Position - cam).Magnitude
				if d < reach then table.insert(want, { key = plot .. ":" .. slot, entry = entry, cf = cf, d = d }) end
			end
		end
	end
	table.sort(want, function(a, b) return a.d < b.d end)
	local keep = {}
	for i = 1, math.min(limit, #want) do keep[want[i].key] = want[i] end
	for key, b in pairs(built) do
		local w = keep[key]
		if not w or b.id ~= w.entry.id or b.b ~= w.entry.b then
			b.model:Destroy()
			built[key] = nil
		end
	end
	local made = 0
	for i = 1, math.min(limit, #want) do
		local w = want[i]
		local b = built[w.key]
		if b then
			b.d = w.d
		elseif made < 3 then
			made += 1 -- a few per pass keeps the frame rate smooth
			local own = Gods.Info[w.entry.id].recipe.scale or 1
			local scale = math.min(0.78, 1.25 / own)
			local model = GodModel.build(w.entry.id, { detail = if lowSpec or w.d > 80 then 1 else 2, blessing = w.entry.b, scale = scale })
			local cf = w.cf * CFrame.new(0, 3.4 * scale * own, 0)
			model:PivotTo(cf)
			label(model.PrimaryPart, w.entry, scale * own)
			model.Parent = folder
			built[w.key] = { model = model, id = w.entry.id, b = w.entry.b, cf = cf, d = w.d }
		end
	end
end

function BaseView.owner(plot: number) return plots[plot] and plots[plot].userId end
function BaseView.start()
	folder = Instance.new("Folder")
	folder.Name = "BaseGods"
	folder.Parent = workspace
	State.message("base", function(info) plots[info.plot] = info end)
	task.spawn(function()
		while true do
			refresh()
			task.wait(0.25)
		end
	end)
	RunService.RenderStepped:Connect(function()
		local t = os.clock()
		for key, b in pairs(built) do
			if b.d < 75 then
				b.model.PrimaryPart.CFrame = b.cf * CFrame.new(0, math.sin(t * 1.6 + #key + b.cf.X) * 0.25, 0)
				if b.d < 45 then GodModel.animate(b.model, t + b.cf.Z) end
			end
		end
	end)
end
return BaseView
