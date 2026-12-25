--!nonstrict
-- Every other number of the game. Rarities, sizes and variants: Rarities.luau. Zones: Zones.luau. Rifles: Snipers.luau.
return {
	-- shooting
	BodyRadius = 1.55, -- capsule radius of a god of scale 1, from the feet to the shoulders
	HeadRadius = 0.95,
	HeadLuck = 2, -- a head shot doubles the luck of that catch
	LagAllowance = 0.7, -- seconds a shot may be old when it reaches the server
	AimTolerance = 1.6, -- extra studs the server forgives
	RevealSeconds = 1, -- the server's minimum pause between two catches
	ZoneWalkers = 3, -- gods walking in one zone at once
	MaxWalkers = 14, -- gods walking in the whole Passage at once

	-- collection
	Inventory = 200, -- gods a player can own
	SellSeconds = 40, -- a god sells for this many seconds of its income
	OfflineHours = 8, OfflineRate = 0.25, -- income while away
	-- rewards for finding different gods: luck for a finished zone (without its Secret), income for every ten gods
	ZoneLuck = 0.15,
	IndexStep = 10, IndexIncome = 0.05,

	-- results this rare (1 in N) are announced to the whole server, and may enter the Hall of Fame
	FeatOdds = 2500,

	-- bases: gods that can stand in the temple, and what the next level costs
	Bases = {
		{ slots = 5, price = 0 }, { slots = 10, price = 600 }, { slots = 15, price = 60000 }, { slots = 20, price = 9000000 },
		{ slots = 25, price = 1500000000 }, { slots = 30, price = 600000000000 },
	},
	Plots = 8,

	-- people who may open the admin window outside Studio (Roblox user ids). The owner of the game always can.
	Admins = {},
}
