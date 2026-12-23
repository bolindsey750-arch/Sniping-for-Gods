--!nonstrict
-- Where every plot, floor and pedestal is. Used by the server (building) and clients (showing gods).
local BaseLayout = {}
BaseLayout.FloorHeight = 17
BaseLayout.Ground = 19

function BaseLayout.plot(index: number): CFrame
	local side = if index % 2 == 1 then -1 else 1
	local row = (index - 1) // 2
	-- the front (-Z) of each plot faces the avenue
	return CFrame.new(side * 78, BaseLayout.Ground, 60 + row * 72) * CFrame.Angles(0, side * math.pi / 2, 0)
end

local COLS, ROWS = { -25, -15, -5, 5, 15, 25 }, { -17, -6, 5, 16 }
local SLOTS = {}
for r, z in ipairs(ROWS) do
	for c, x in ipairs(COLS) do
		if not (c == 6 and r >= 3) then table.insert(SLOTS, Vector3.new(x, 0, z)) end
	end
end
-- fill from the front centre outwards so the first gods are the most visible
table.sort(SLOTS, function(a, b)
	if a.Z ~= b.Z then return a.Z < b.Z end
	if math.abs(a.X) ~= math.abs(b.X) then return math.abs(a.X) < math.abs(b.X) end
	return a.X < b.X
end)
BaseLayout.SlotOffsets = SLOTS

-- CFrame of the top of a pedestal
function BaseLayout.slot(plotIndex: number, slot: number): CFrame
	local floor = (slot - 1) // #SLOTS
	local offset = SLOTS[(slot - 1) % #SLOTS + 1]
	return BaseLayout.plot(plotIndex) * CFrame.new(offset.X, 1 + floor * BaseLayout.FloorHeight + 2, offset.Z)
end

return BaseLayout
