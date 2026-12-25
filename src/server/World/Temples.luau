--!nonstrict
-- One temple per player: a terrace that gains another row of pedestals with every level.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Layout = require(Shared.Layout)
local Balance = require(Shared.Config.Balance)
local Props = require(script.Parent.Props)
local Temples = {}
local V, CF = Vector3.new, CFrame.new
local hex = Color3.fromHex
local built = {} :: { [number]: Model }
local folder: Folder

function Temples.build(plot: number, level: number)
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "Temples"
		folder.Parent = workspace
	end
	if built[plot] then built[plot]:Destroy() end
	local m = Props.model(folder, "Temple" .. plot)
	built[plot] = m
	local cf = Layout.plot(plot)
	local size = Layout.PlotSize
	local lively = level > 0
	Props.solid(m, V(size.X, 0.8, size.Z), cf * CF(0, 0.2, 0), if lively then hex("F4EFDF") else hex("B9B3A2"), "Marble")
	if lively then
		local rows = math.ceil(Balance.Bases[level].slots / 5)
		for r = 1, rows - 1 do
			local z0 = -15 + r * 6.6 - 3.3
			Props.solid(m, V(size.X - 3, r * 1.5, 21.6 - z0), cf * CF(0, 0.6 + r * 0.75, (21.6 + z0) / 2), if r % 2 == 0 then hex("F4EFDF") else hex("E6DEC8"), "Marble")
		end
		for slot = 1, Balance.Bases[level].slots do
			local at = Layout.slot(plot, slot)
			Props.disc(m, at * CF(0, -0.4, 0), if slot == 1 then 3.3 else 2.7, 0.8, hex("2A2550"), "Marble", { collide = true })
			Props.disc(m, at * CF(0, -0.06, 0), if slot == 1 then 2.9 else 2.3, 0.2, Props.Gold, "Neon", { alpha = 0.25 })
		end
	end
	for _, s in ipairs({ -1, 1 }) do
		for k = 0, (if lively then 3 else 0) do Props.column(m, cf * CF(s * 23.2, 0.6, -20 + k * 13.6), 17 + (if k > 0 then k * 1.6 else 0), 1.2, hex("FBF7EA")) end
		if lively then Props.brazier(m, cf * CF(s * 12, 0.6, -21.5), 1, hex("FFB02E"), true) end
	end
	Props.solid(m, V(50, 2, 3.4), cf * CF(0, 18.4, -20), hex("FBF7EA"), "Marble")
	Props.deco(m, V(50.6, 0.6, 3.8), cf * CF(0, 19.7, -20), Props.Gold, "SmoothPlastic", { reflect = 0.08 })
	local title = Props.sign(m, cf * CF(0, 22, -20.6), 34, 3.4, if lively then "" else "Waiting for a hero", hex("FFE27A"), Props.Ink, 20)
	title.Name = "Title"
	local best = Props.sign(m, cf * CF(0, 18.4, -21.9), 40, 1.7, "", Color3.new(1, 1, 1), hex("2A2550"), 26)
	best.Name = "Best"
end
function Temples.sign(plot: number, title: string, best: string)
	local m = built[plot]
	if not m then return end
	for _, l in ipairs(m:GetDescendants()) do
		if l:IsA("TextLabel") then if l.Name == "Title" then l.Text = title elseif l.Name == "Best" then l.Text = best end end
	end
end
return Temples
