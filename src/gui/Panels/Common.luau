--!nonstrict
-- What the windows share: short names, god cards, live redraws.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Kit = require(script.Parent.Parent.Kit)
local Client = Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("Client")
local P: any = { Kit = Kit, C = Kit.C, make = Kit.make, label = Kit.label, Center = Enum.TextXAlignment.Center }
P.State = require(Client.Controllers.State)
P.Sounds = require(Client.Controllers.Sounds)
P.Odds, P.Registry, P.N = require(Shared.Odds), require(Shared.GodRegistry), require(Shared.NumberFormat)
P.Layout = require(Shared.Layout)
P.Rarities, P.Zones, P.Snipers, P.Balance = require(Shared.Config.Rarities), require(Shared.Config.Zones), require(Shared.Config.Snipers), require(Shared.Config.Balance)
local C, label = P.C, P.label

-- e = { g, s, v, o }. opts: w, h, order, shadow, line1, line2, badge, onClick
function P.godCard(parent, e, opts)
	local god = P.Registry.Info[e.g]
	local info = P.Rarities.Info[god.rarity]
	local w, h = opts.w or 124, opts.h or 150
	local b = P.make("TextButton", { Size = UDim2.fromOffset(w, h), BackgroundColor3 = C.white, LayoutOrder = opts.order or 0, Parent = parent, Name = e.g })
	Kit.corner(b, 14)
	Kit.stroke(b, info.color2, 3)
	Kit.gradient(b, C.card, info.color:Lerp(C.white, if opts.shadow then 0.75 else 0.3))
	Kit.godIcon(b, e.g, UDim2.new(1, -8, 0, h - 50), UDim2.fromOffset(4, 2), { blessing = P.Rarities.Variants[e.v or 1].label, shadow = opts.shadow })
	label({ Text = opts.line1 or P.Odds.name(e), TextSize = 15, Size = UDim2.new(1, -8, 0, 18), Position = UDim2.new(0, 4, 1, -46), TextXAlignment = P.Center, TextTruncate = Enum.TextTruncate.AtEnd, Parent = b })
	label({ Text = opts.line2 or "", TextSize = 13, TextColor3 = Kit.dark(info.color2, 0.3), Size = UDim2.new(1, -8, 0, 16), Position = UDim2.new(0, 4, 1, -27), TextXAlignment = P.Center, Parent = b })
	if opts.badge then
		local f = P.make("Frame", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22), Position = UDim2.fromOffset(5, 5), BackgroundColor3 = C.green, Parent = b, ZIndex = 3 })
		Kit.round(f)
		Kit.stroke(f, C.ink, 2)
		Kit.pad(f, 7, 0)
		label({ Text = opts.badge, TextSize = 13, TextColor3 = C.white, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), Parent = f, ZIndex = 4, stroke = 1.8 })
	end
	if opts.onClick then b.Activated:Connect(function() P.Sounds.play("click") opts.onClick() end) end
	return b
end
-- redraws while the window is open and one of these keys changes
function P.live(ctx, keys, draw)
	P.State.on(keys, function() if ctx.visible() then draw() end end)
	return draw
end
function P.price(n: number): string return "💎 " .. P.N.short(n) end
return P
