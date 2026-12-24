--!strict
-- Where things stand around the balcony. The Passage runs towards -Z, the Avenue of Temples towards +Z.
local Zones = require(script.Parent.Config.Zones)
local Balance = require(script.Parent.Config.Balance)
local Layout = {}
local Y = Zones.BalconyHeight
Layout.Floor = Y
Layout.Balcony = { front = -4, back = 52, half = 72 }
Layout.PlotSize = Vector3.new(50, 1, 46)

-- The middle of a temple. Its front (-Z) faces the avenue.
function Layout.plot(i: number): CFrame
	local side = if i % 2 == 1 then -1 else 1
	local row = (i - 1) // 2
	return CFrame.new(side * 48, Y, 88 + row * 56) * CFrame.Angles(0, if side < 0 then -math.pi / 2 else math.pi / 2, 0)
end
-- Pedestals: five across, rising towards the back like a stand. The first one is the place of honour.
function Layout.slot(plot: number, slot: number): CFrame
	local n = slot - 1
	local col, row = n % 5, n // 5
	local x = ({ 0, -9, 9, -18, 18 })[col + 1]
	return Layout.plot(plot) * CFrame.new(x, 1.4 + row * 1.5, -15 + row * 6.6)
end
function Layout.spawn(): CFrame
	return CFrame.lookAt(Vector3.new(math.random(-14, 14), Y + 4, 1.5), Vector3.new(0, Y + 4, -100))
end
assert(Balance.Plots <= 8, "Layout has room for eight temples")
return Layout
