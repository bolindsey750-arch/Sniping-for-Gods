--!nonstrict
-- Every balance knob that is not tied to one item. tests/simulate.luau reads this file too.
return {
	BaseIncome = 1, -- Glory per second from a Common beach god
	CaptureSeconds = 14, -- a capture pays this many seconds of that god's income
	SellSeconds = 60, -- selling pays this many seconds of income

	-- shooting
	HaloMultiplier = 2, -- hitting the halo
	CritMultiplier = 5,
	LongshotStart = 110, -- studs; past this, captures pay extra
	LongshotPerStud = 0.0012,
	LongshotMax = 0.5,
	StreakPer = 0.02, -- each hit in a row without missing
	StreakMax = 15,
	BodyRadius = 3.4,
	HaloRadius = 2,
	FailedBindBonus = 0.12, -- added to the next try on the same god
	FailedBindShield = 0.35, -- shield a god gets back when it slips free

	-- sightings
	MaxSightings = 8,
	SpawnInterval = 1.1,
	MaxRepeatChance = 0.2, -- no new god appears while a repeat would be likelier than this
	NoviceLuckLevel = 5, -- luck upgrades that end the gentle, scripted start early
	LuckRefresh = 1.4, -- a jump in luck this big re-rolls the untouched gods around you
	SharedLifetime = 150,
	DestinyEvery = 60, -- captures to fill the Destiny Meter
	DestinyLuck = 10, -- luck multiplier on the one sighting it buys

	-- inventory
	MaxGods = 400,
	OfflineRate = 0.5,

	-- rebirth
	RebirthBase = 250000000,
	RebirthGrowth = 20,
	RebirthLuck = 0.2,
	RebirthGlory = 0.4,

	VipGlory = 1.25,
	BoostLuck = 2,
	BoostGlory = 2,
	BoostSeconds = 900,
}
