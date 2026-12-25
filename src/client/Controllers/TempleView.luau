--!nonstrict
-- Shows the gods that stand in every temple, as big as they really are.
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GodModel = require(Shared.GodModel)
local Layout = require(Shared.Layout)
local Odds = require(Shared.Odds)
local NumberFormat = require(Shared.NumberFormat)
local Registry = require(Shared.GodRegistry)
local Rarities = require(Shared.Config.Rarities)
local State = require(script.Parent.State)
local TempleView = {}
local plots, built = {}, {}
local folder: Folder

function TempleView.scale(e): number return 0.62 * Rarities.Sizes[e.s].scale end
local function label(root, e, scale)
	local god = Registry.Info[e.g]
	local bb = Instance.new("BillboardGui")
	bb.Size, bb.StudsOffsetWorldSpace, bb.MaxDistance, bb.LightInfluence = UDim2.fromOffset(210, 64), Vector3.new(0, 4.3 * scale, 0), 62, 0
	bb.SizeOffset = Vector2.new(0, 0.5)
	local t = Instance.new("TextLabel")
	t.Size, t.BackgroundTransparency, t.RichText = UDim2.fromScale(1, 1), 1, true
	t.Font, t.TextSize, t.TextColor3 = Enum.Font.FredokaOne, 16, Color3.new(1, 1, 1)
	t.Text = string.format('%s\n<font color="#%s">%s</font>  1 in %s\n<font color="#FFE27A">+%s/s</font>', Odds.name(e), Rarities.Info[god.rarity].color:ToHex(), god.rarity, NumberFormat.short(e.o or 1), NumberFormat.short(Odds.income(e)))
	local s = Instance.new("UIStroke")
	s.Thickness, s.Color = 2, Color3.fromRGB(28, 24, 56)
	s.Parent = t
	t.Parent = bb
	bb.Parent = root
end
local function refresh()
	local cam = workspace.CurrentCamera.CFrame.Position
	local low = State.data.settings.low or UserInputService.TouchEnabled
	local reach, limit = if low then 80 else 150, if low then 20 else 60
	local want = {}
	for plot, info in pairs(plots) do
		for slot, e in pairs(info.gods) do
			local cf = Layout.slot(plot, tonumber(slot) or 1)
			local d = (cf.Position - cam).Magnitude
			if d < reach then table.insert(want, { key = plot .. ":" .. slot, e = e, cf = cf, d = d }) end
		end
	end
	table.sort(want, function(a, b) return a.d < b.d end)
	local keep = {}
	for i = 1, math.min(limit, #want) do keep[want[i].key] = want[i] end
	for key, b in pairs(built) do
		local w = keep[key]
		if not w or w.e.g ~= b.e.g or w.e.s ~= b.e.s or w.e.v ~= b.e.v then
			b.model:Destroy()
			built[key] = nil
		end
	end
	local made = 0
	for i = 1, math.min(limit, #want) do
		local w = want[i]
		if built[w.key] then
			built[w.key].d = w.d
		elseif made < 3 then
			made += 1
			local scale = TempleView.scale(w.e)
			local variant = Rarities.Variants[w.e.v].label
			local model = GodModel.build(w.e.g, { detail = if low or w.d > 70 then 1 else 2, blessing = if variant ~= "" then variant else nil, scale = scale / (Registry.Info[w.e.g].recipe.scale or 1) })
			local cf = w.cf * CFrame.new(0, 3.1 * scale, 0)
			model:PivotTo(cf)
			label(model.PrimaryPart, w.e, scale)
			model.Parent = folder
			built[w.key] = { model = model, e = w.e, cf = cf, d = w.d }
		end
	end
end
function TempleView.owner(plot: number) return plots[plot] and plots[plot].userId end
function TempleView.start()
	folder = Instance.new("Folder")
	folder.Name = "TempleGods"
	folder.Parent = workspace
	State.message("temple", function(info) plots[info.plot] = info end)
	task.spawn(function()
		while true do
			if not State.revealing then refresh() end
			task.wait(0.25)
		end
	end)
	RunService.RenderStepped:Connect(function()
		if State.revealing then return end
		local t = os.clock()
		for key, b in pairs(built) do
			if b.d < 70 then
				b.model.PrimaryPart.CFrame = b.cf * CFrame.new(0, math.sin(t * 1.4 + #key + b.cf.X) * 0.12, 0)
				GodModel.animate(b.model, t + b.cf.Z)
			end
		end
	end)
end
return TempleView
