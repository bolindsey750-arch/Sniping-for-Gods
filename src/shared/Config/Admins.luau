--!nonstrict
-- The game's owner is always an admin. Add trusted people by UserId (the number in their profile URL).
return {
	UserIds = {
		-- 123456789,
	},
	GroupId = 0, -- optional: a Roblox group whose high ranks are admins
	GroupMinRank = 254,
	StudioIsAdmin = true, -- everyone is an admin while you test in Studio, never in the live game
}
