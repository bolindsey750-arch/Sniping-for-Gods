--!strict
-- All probability maths in one place. The server rolls with it and the interface shows it, so the odds a player
-- sees are exactly the odds that were used.
local Rarities = require(script.Parent.Config.Rarities)
local Registry = require(script.Parent.GodRegistry)
local Balance = require(script.Parent.Config.Balance)
local Odds = {}

export type Entry = { g: string, s: number, v: number, o: number?, t: number? }

-- chance of every step of a ladder (sizes or variants) at a given luck. Adds up to 1.
local function ladder(list: any, luck: number): { number }
	local out, left = {}, 1
	for i = #list, 2, -1 do
		local p = math.min(list[i].cap, list[i].chance * luck)
		out[i] = left * p
		left *= 1 - p
	end
	out[1] = left
	return out
end
function Odds.sizes(luck: number): { number } return ladder(Rarities.Sizes, luck) end
function Odds.variants(luck: number): { number } return ladder(Rarities.Variants, luck) end

-- The chance of this size AND variant, whatever thread of fate comes up.
function Odds.shape(size: number, variant: number, luck: number): number
	local p = 0
	for _, t in ipairs(Rarities.Threads) do
		p += t.chance * Odds.sizes(luck * t.mult)[size] * Odds.variants(luck * t.mult)[variant]
	end
	return p
end
-- The chance that the next god in its zone is this one and that it turns out exactly like this.
function Odds.of(god: string, size: number, variant: number, luck: number): number
	return Registry.Info[god].spawn * Odds.shape(size, variant, luck)
end

local function draw(chances: { number }, r: number): number
	for i = #chances, 2, -1 do
		r -= chances[i]
		if r < 0 then return i end
	end
	return 1
end
-- Three random numbers in, one fate out.
function Odds.roll(luck: number, r1: number, r2: number, r3: number): (number, number, number)
	local thread = 1
	for i = #Rarities.Threads, 1, -1 do
		r1 -= Rarities.Threads[i].chance
		if r1 < 0 then thread = i break end
	end
	local l = luck * Rarities.Threads[thread].mult
	return thread, draw(Odds.sizes(l), r2), draw(Odds.variants(l), r3)
end

-- INCOME
function Odds.income(e: Entry): number
	return Registry.Info[e.g].income * Rarities.Sizes[e.s].mult * Rarities.Variants[e.v].mult
end
function Odds.price(e: Entry): number return math.floor(Odds.income(e) * Balance.SellSeconds) end
function Odds.name(e: Entry): string
	local s, v = Rarities.Sizes[e.s], Rarities.Variants[e.v]
	return (if e.v > 1 then v.label .. " " else "") .. (if e.s > 1 then s.name .. " " else "") .. Registry.Info[e.g].short
end

-- INDEX: what the collection is worth. index = { [god id] = { n, best } }
function Odds.collection(index: any): (number, number, number)
	local found, luck = 0, 1
	for _ in pairs(index) do found += 1 end
	for _, list in pairs(Registry.ByZone) do
		local all = true
		for _, id in ipairs(list) do
			if not index[id] and Registry.Info[id].rarity ~= "Secret" then all = false break end
		end
		if all then luck += Balance.ZoneLuck end
	end
	return found, luck, 1 + found // Balance.IndexStep * Balance.IndexIncome
end
return Odds
