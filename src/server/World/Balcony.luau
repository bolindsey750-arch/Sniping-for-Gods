--!nonstrict
-- The balcony where everybody shoots from, and the avenue behind it with room for eight temples.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Layout = require(Shared.Layout)
local PartKit = require(Shared.PartKit)
local Balance = require(Shared.Config.Balance)
local Props = require(script.Parent.Props)
local Balcony = {}
local V, CF, A, rad, pi = Vector3.new, CFrame.new, CFrame.Angles, math.rad, math.pi
local hex = Color3.fromHex
local Y = Layout.Floor

function Balcony.build()
	local world = Instance.new("Folder")
	world.Name = "Balcony"
	world.Parent = workspace
	local b = Layout.Balcony
	local m = Props.model(world, "Terrace")
	local len = b.back - b.front
	Props.solid(m, V(b.half * 2 + 46, 60, len), CF(0, Y - 30, (b.front + b.back) / 2), hex("E9E2CF"), "Marble")
	-- floor pattern: a sun
	Props.disc(m, CF(0, Y + 0.05, 24), 15, 0.14, hex("2A2550"), "Marble")
	Props.disc(m, CF(0, Y + 0.09, 24), 13.6, 0.14, Props.Gold, "SmoothPlastic")
	Props.disc(m, CF(0, Y + 0.13, 24), 12.8, 0.14, hex("F7F1E1"), "Marble")
	for i = 0, 11 do Props.deco(m, V(1.6, 0.1, 6.5), CF(0, Y + 0.22, 24) * A(0, i / 12 * 2 * pi, 0) * CF(0, 0, -8.4), if i % 2 == 0 then Props.Gold else hex("2A2550"), "SmoothPlastic") end
	-- balustrade: low enough to shoot over
	Props.solid(m, V(b.half * 2 + 12, 0.35, 0.8), CF(0, Y + 2.3, b.front + 1.4), hex("FBF7EA"), "Marble")
	Props.solid(m, V(b.half * 2 + 12, 0.6, 1.8), CF(0, Y + 0.3, b.front + 1.4), hex("FBF7EA"), "Marble")
	Props.deco(m, V(b.half * 2 + 12, 1.7, 0.2), CF(0, Y + 1.4, b.front + 1.4), hex("BFE9FF"), "Glass", { alpha = 0.7 })
	for i = -9, 9 do Props.disc(m, CF(i * 8, Y + 1.4, b.front + 1.4), 0.4, 1.8, Props.Gold, "SmoothPlastic") end
	local stop = Props.solid(m, V(b.half * 2 + 40, 30, 1), CF(0, Y + 15, b.front + 0.4), Props.Ink, nil, { alpha = 1, shadow = false })
	stop.CanQuery = false -- shots pass, people don't
	for _, s in ipairs({ -1, 1 }) do
		Props.solid(m, V(12, 34, len), CF(s * (b.half + 14), Y + 17, (b.front + b.back) / 2), hex("DDD4BD"), "Marble")
		for k = 0, 2 do Props.column(m, CF(s * (b.half + 5), Y, 6 + k * 19), 34, 2.4, hex("FBF7EA")) end
		Props.brazier(m, CF(s * 60, Y, 3), 1.6, hex("FFB02E"), true)
		Props.statue(m, CF(s * 60, Y, 46) * A(0, rad(s * 40), 0), if s < 0 then "zeus" else "athena", 2, hex("F4EFDF"))
	end
	-- people
	local function stall(x, z, turn, who, title, panel, color)
		local s = Props.model(world, title)
		local cf = CF(x, Y, z) * A(0, rad(turn), 0)
		Props.solid(s, V(13, 0.6, 9), cf * CF(0, 0.3, 0), hex("2A2550"), "Marble")
		Props.solid(s, V(12, 3, 1.8), cf * CF(0, 2, -3.2), hex("FBF7EA"), "Marble")
		Props.deco(s, V(12.4, 0.4, 2.2), cf * CF(0, 3.6, -3.2), Props.Gold, "SmoothPlastic", { reflect = 0.08 })
		for _, sx in ipairs({ -1, 1 }) do Props.column(s, cf * CF(sx * 6, 0.6, 2.4), 12, 0.6, hex("FBF7EA")) end
		Props.solid(s, V(15, 0.8, 7), cf * CF(0, 13, 1.4), color, "Fabric")
		Props.solid(s, V(15, 0.5, 4), cf * CF(0, 12.4, -3.4) * A(rad(20), 0, 0), color:Lerp(Color3.new(1, 1, 1), 0.25), "Fabric")
		Props.person(s, cf * CF(0, 0.6, 0.4), who, title, panel)
	end
	stall(-50, 16, -80, "Remy the Gunsmith", "🎯 Rifles", "Snipers", hex("C23B4E"))
	stall(50, 16, 80, "Oracle Pythia", "📖 God Index", "Index", hex("5B3FA8"))
	stall(-34, 43, -50, "Fortuna", "🗺️ Zones", "Zones", hex("2F9A6B"))
	stall(34, 43, 50, "Chiron", "❔ How to play", "Help", hex("D08A2E"))

	-- Hall of Fame
	for i, which in ipairs({ "today", "ever" }) do
		local s = if i == 1 then -1 else 1
		local cf = CF(s * 71, Y, 24) * A(0, s * pi / 2, 0)
		Props.solid(m, V(20, 17, 1.2), cf * CF(0, 11, 0.8), Props.Gold, "SmoothPlastic", { reflect = 0.06 })
		Props.sign(m, cf * CF(0, 17.6, 0), 19, 2.6, if i == 1 then "✨ TODAY'S MIRACLES" else "🏆 HALL OF FAME", hex("FFE27A"), Props.Ink, 24)
		local l = Props.sign(m, cf * CF(0, 9.6, 0), 19, 12.6, "...", Color3.new(1, 1, 1), hex("2A2550"), 24)
		l:SetAttribute("Board", which)
	end

	-- THE AVENUE
	local a = Props.model(world, "Avenue")
	local rows = math.ceil(Balance.Plots / 2)
	local z0, z1 = b.back, 88 + (rows - 1) * 56 + 34
	Props.solid(a, V(190, 60, z1 - z0), CF(0, Y - 30.01, (z0 + z1) / 2), hex("7FB069"), "Grass")
	Props.deco(a, V(30, 0.3, z1 - z0), CF(0, Y + 0.05, (z0 + z1) / 2), hex("E9E2CF"), "Marble")
	for _, s in ipairs({ -1, 1 }) do
		Props.deco(a, V(0.8, 0.4, z1 - z0), CF(s * 15, Y + 0.1, (z0 + z1) / 2), Props.Gold, "SmoothPlastic")
		Props.solid(a, V(6, 14, z1 - z0), CF(s * 92, Y + 7, (z0 + z1) / 2), hex("4E8A4B"), "Grass")
		for k = 0, rows do
			local z = 60 + k * 56
			Props.column(a, CF(s * 18.5, Y, z), 17, 1.3, hex("FBF7EA"))
			Props.brazier(a, CF(s * 18.5, Y + 17, z), 0.9, hex("FFB02E"))
		end
	end
	-- a fountain at the end
	local f = CF(0, Y, z1 - 16)
	Props.disc(a, f * CF(0, 1, 0), 10, 2, hex("FBF7EA"), "Marble", { collide = true })
	Props.disc(a, f * CF(0, 1.3, 0), 9, 1.9, hex("5AD1F2"), "Glass", { alpha = 0.15 })
	Props.statue(a, f * CF(0, 1.5, 0), "nike", 1.9, hex("F4EFDF"))
	Props.solid(a, V(190, 22, 6), CF(0, Y + 11, z1 + 3), hex("DDD4BD"), "Marble")

	local spawn = Instance.new("SpawnLocation")
	spawn.Size, spawn.CFrame, spawn.Transparency = V(16, 1, 10), CF(0, Y - 0.4, 3), 1
	spawn.Anchored, spawn.CanCollide, spawn.Neutral, spawn.Duration = true, false, true, 0
	spawn.Parent = world
end
return Balcony
