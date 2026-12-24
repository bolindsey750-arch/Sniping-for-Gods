--!nonstrict
-- Turns Heightmap into Roblox terrain. Runs once when a server starts (about two seconds).
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Heightmap = require(Shared.Heightmap)
local Places = require(Shared.Config.Places)
local M = Enum.Material
local AIR, WATER = M.Air, M.Water
local RES, CHUNK = 4, 32

local Terrain = {}

local function setLook(terrain)
	terrain.WaterColor = Color3.fromHex("1FB5D6")
	terrain.WaterTransparency = 0.45
	terrain.WaterReflectance = 0.5
	terrain.WaterWaveSize = 0.12
	terrain.WaterWaveSpeed = 9
	local colors = {
		Grass = "6CC24A", Sand = "F6DFA0", Rock = "8A7F78", Limestone = "E6DFCB", Pavement = "EFE7D3", Snow = "F4FBFF", Ice = "9FDDF7",
		Glacier = "BFE8FA", Basalt = "2B2230", Slate = "4A3A55", CrackedLava = "FF5A1F", Sandstone = "D9A45B", Cobblestone = "CBB994", WoodPlanks = "B98A56", LeafyGrass = "4FA83D", Ground = "D2AC78",
	}
	for name, hex in pairs(colors) do
		terrain:SetMaterialColor(M[name], Color3.fromHex(hex))
	end
end

function Terrain.build()
	local terrain = workspace.Terrain
	terrain:Clear()
	setLook(terrain)
	local extent = Heightmap.Extent
	local floorY = -48
	local n = extent * 2 // (RES * CHUNK) + 1
	for cx = 0, n - 1 do
		for cz = 0, n - 1 do
			local x0, z0 = -extent + cx * CHUNK * RES, -extent + cz * CHUNK * RES
			local heights, mats = table.create(CHUNK), table.create(CHUNK)
			local top, low = -math.huge, math.huge
			for ix = 1, CHUNK do
				local hRow, mRow = table.create(CHUNK), table.create(CHUNK)
				for iz = 1, CHUNK do
					local x, z = x0 + (ix - 0.5) * RES, z0 + (iz - 0.5) * RES
					local h, m = Heightmap.sample(x, z)
					local dig = Places.digAt(x, z)
					if dig > 0 then h = math.max(1, h - dig) end
					hRow[iz], mRow[iz] = h, M[m]
					if h > top then top = h end
					if h < low then low = h end
				end
				heights[ix], mats[ix] = hRow, mRow
			end
			-- only write the thin band where the surface is; fill the solid part underneath in one go
			local y0 = math.max(floorY, math.floor((low - 12) / RES) * RES)
			local y1 = math.max(math.ceil((top + RES) / RES) * RES, RES)
			local ny = (y1 - y0) // RES
			local vm, vo = table.create(CHUNK), table.create(CHUNK)
			for ix = 1, CHUNK do
				local pm, po = table.create(ny), table.create(ny)
				for iy = 1, ny do
					local yb = y0 + (iy - 1) * RES
					local rm, ro = table.create(CHUNK), table.create(CHUNK)
					for iz = 1, CHUNK do
						local h = heights[ix][iz]
						local f = (h - yb) / RES
						if f >= 1 then
							rm[iz], ro[iz] = mats[ix][iz], 1
						elseif f > 0.05 then
							rm[iz], ro[iz] = mats[ix][iz], f
						elseif yb < Heightmap.SeaLevel then
							rm[iz], ro[iz] = WATER, 1
						else
							rm[iz], ro[iz] = AIR, 0
						end
					end
					pm[iy], po[iy] = rm, ro
				end
				vm[ix], vo[ix] = pm, po
			end
			local size = CHUNK * RES
			terrain:WriteVoxels(Region3.new(Vector3.new(x0, y0, z0), Vector3.new(x0 + size, y1, z0 + size)), RES, vm, vo)
			if y0 > floorY then
				terrain:FillBlock(CFrame.new(x0 + size / 2, (floorY + y0) / 2, z0 + size / 2), Vector3.new(size, y0 - floorY, size), M.Rock)
			end
		end
		task.wait()
	end
	-- ocean beyond the island: four blocks that touch the generated square exactly
	local lo, hi, far = -extent, -extent + n * CHUNK * RES, 2048
	local function ocean(x0, x1, z0, z1)
		terrain:FillBlock(CFrame.new((x0 + x1) / 2, -20, (z0 + z1) / 2), Vector3.new(x1 - x0, 40, z1 - z0), WATER)
	end
	ocean(-far, lo, -far, far)
	ocean(hi, far, -far, far)
	ocean(lo, hi, -far, lo)
	ocean(lo, hi, hi, far)
	-- floating islands
	for _, isl in ipairs(Heightmap.SkyIslands) do
		local x, y, z, r = isl[1], isl[2], isl[3], isl[4]
		for i = 0, 5 do
			local k = i / 5
			terrain:FillCylinder(CFrame.new(x, y - 6 - i * r * 0.14, z), r * 0.16 + 2, r * math.sqrt(1 - k * k * 0.94), if i < 2 then M.Limestone else M.Rock)
		end
		terrain:FillCylinder(CFrame.new(x, y - 3, z), 6, r, M.LeafyGrass)
	end
end

return Terrain
