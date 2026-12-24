--!nonstrict
-- Shared requires and small widgets for every panel.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Kit = require(script.Parent.Parent.Kit)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local Cfg = Shared.Config
local P = {
	Kit = Kit, C = Kit.C, make = Kit.make, label = Kit.label, Center = Enum.TextXAlignment.Center, Right = Enum.TextXAlignment.Right, hex = Color3.fromHex,
	State = require(Client.Controllers.State), Sounds = require(Client.Controllers.Sounds), Effects = require(Client.Controllers.Effects),
	F = require(Shared.Formulas), N = require(Shared.NumberFormat), short = require(Shared.NumberFormat).short,
	Gods = require(Cfg.Gods), Rarities = require(Cfg.Rarities), Zones = require(Cfg.Zones), Snipers = require(Cfg.Snipers), Upgrades = require(Cfg.Upgrades), Bases = require(Cfg.Bases),
	Charms = require(Cfg.Charms), Quests = require(Cfg.Quests), Events = require(Cfg.Events), Seasons = require(Cfg.Seasons), Store = require(Cfg.Store), Bosses = require(Cfg.Bosses), Places = require(Cfg.Places), Economy = require(Cfg.Economy),
	me = Players.LocalPlayer, Players = Players,
}
local make, label, C = Kit.make, Kit.label, Kit.C

-- purchase feedback: sound, sparkle, toast
function P.buy(name, ...)
	local ok, result = P.State.act(name, ...)
	if ok then
		P.Sounds.play("buy")
		if type(result) == "string" then P.State.toast(result, "good") end
	end
	return ok, result
end
function P.claim(title, name, ...)
	local ok, got = P.State.act(name, ...)
	if ok and type(got) == "table" then P.State.emitReward(title, got) end
	return ok
end

-- Collapse identical gods into stacks, best first.
function P.stacks(filter)
	local d = P.State.data
	local placed = {}
	for _, uid in pairs(d.placed) do placed[uid] = true end
	local map, list = {}, {}
	for uid, e in pairs(d.gods) do
		if not filter or filter(uid, e, placed[uid]) then
			local key = table.concat({ e.id, e.b or "", e.z or "", if e.k then "k" else "", if placed[uid] then "p" else "", if e.p then "r" else "" }, "|")
			local s = map[key]
			if not s then
				s = { key = key, id = e.id, b = e.b, z = e.z, k = e.k, p = e.p, placed = placed[uid] == true, uids = {}, income = P.F.godIncome(e), value = P.F.sellValue(e), tier = P.Rarities.Info[P.Gods.Info[e.id].rarity].tier }
				map[key] = s
				table.insert(list, s)
			end
			table.insert(s.uids, uid)
		end
	end
	table.sort(list, function(a, b)
		if a.income ~= b.income then return a.income > b.income end
		return a.key < b.key
	end)
	return list
end

function P.godName(s): string
	local b = P.Rarities.Blessings[s.b or "None"]
	return (if b.label ~= "" then b.label .. " " else "") .. P.Gods.Info[s.id].short
end

-- square card with a 3D icon. opts: count, shadow, text, line2, onClick, order, w, h
function P.godCard(parent, s, opts)
	local god = P.Gods.Info[s.id]
	local info = P.Rarities.Info[god.rarity]
	local w, h = opts.w or 118, opts.h or 140
	local b = make("TextButton", { Size = UDim2.fromOffset(w, h), BackgroundColor3 = C.white, LayoutOrder = opts.order or 0, Parent = parent, Name = s.id })
	Kit.corner(b, 14)
	local stroke = Kit.stroke(b, info.color2, 3)
	Kit.gradient(b, C.white, info.color:Lerp(C.white, if opts.shadow then 0.75 else 0.35))
	Kit.godIcon(b, s.id, UDim2.new(1, -8, 0, h - 48), UDim2.fromOffset(4, 2), { blessing = s.b, shadow = opts.shadow })
	label({ Text = opts.text or P.godName(s), TextSize = 15, Size = UDim2.new(1, -8, 0, 18), Position = UDim2.new(0, 4, 1, -44), TextXAlignment = P.Center, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
	label({ Text = opts.line2 or "", TextSize = 13, TextColor3 = Kit.dark(info.color2, 0.3), Size = UDim2.new(1, -8, 0, 16), Position = UDim2.new(0, 4, 1, -25), TextXAlignment = P.Center, Parent = b })
	local function badge(text, color, pos)
		local f = make("Frame", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 24), Position = pos, BackgroundColor3 = color, Parent = b, ZIndex = 3 })
		Kit.round(f)
		Kit.stroke(f, C.ink, 2)
		Kit.pad(f, 7, 0)
		label({ Text = text, TextSize = 14, TextColor3 = C.white, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), Parent = f, ZIndex = 4, stroke = 1.8 })
	end
	if (opts.count or 1) > 1 then badge("x" .. opts.count, C.purple, UDim2.fromOffset(6, 6)) end
	if s.k then badge("🔒", C.orange, UDim2.new(1, -38, 0, 6)) elseif s.placed then badge("🏠", C.blue, UDim2.new(1, -38, 0, 6)) end
	b.Activated:Connect(function()
		P.Sounds.play("click")
		if opts.onClick then opts.onClick() end
	end)
	return b, stroke
end

function P.empty(parent, icon, text)
	label({ Text = icon .. "\n" .. text, TextSize = 24, TextColor3 = C.soft, TextWrapped = true, Size = UDim2.new(1, -40, 0, 200), TextXAlignment = P.Center, Parent = parent })
end
return P
