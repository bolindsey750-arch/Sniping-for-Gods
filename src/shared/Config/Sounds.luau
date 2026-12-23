--!nonstrict
-- Roblox only ships a handful of built-in sounds, so each effect is one of them at its own pitch.
-- To use your own: upload audio on create.roblox.com and swap the id, e.g. "rbxassetid://123456".
local s = "rbxasset://sounds/"
local tick, land, jump, up, boom, splash = s .. "volume_slider.ogg", s .. "action_jump_land.mp3", s .. "action_jump.mp3", s .. "action_get_up.mp3", s .. "impact_explosion_03.mp3", s .. "impact_water.mp3"
return {
	click = { tick, 0.5, 1.3 }, open = { jump, 0.3, 1.5 }, close = { jump, 0.25, 1.1 },
	buy = { tick, 0.8, 1.8 }, error = { tick, 0.7, 0.55 }, coin = { tick, 0.5, 2.3 },
	hit = { land, 0.7, 1.7 }, halo = { tick, 0.9, 2.6 }, crit = { boom, 0.35, 2.3 }, slip = { jump, 0.6, 0.7 },
	capture = { splash, 0.5, 1.8 }, epic = { splash, 0.7, 1.2 }, big = { boom, 0.7, 0.75 }, boom = { boom, 0.8, 1 },
	spawn = { up, 0.7, 0.7 }, scope = { land, 0.4, 2.2 }, pickup = { jump, 0.7, 1.7 }, flee = { jump, 0.4, 2.1 },
	-- one voice per rifle: main sound, volume, pitch, plus an optional second layer
	shots = {
		wooden = { land, 0.9, 1, boom, 0.12, 2.6 }, basic = { boom, 0.28, 2.3, land, 0.5, 1.3 }, military = { boom, 0.4, 1.8, land, 0.5, 0.9 }, golden = { boom, 0.35, 2, tick, 0.5, 1.7 },
		frostfang = { splash, 0.45, 2.2, boom, 0.25, 2.4 }, inferno = { boom, 0.5, 1.4 }, plasma = { tick, 0.7, 0.7, boom, 0.3, 2.2 },
		storm = { boom, 0.5, 1.6, tick, 0.6, 0.45 }, divine = { boom, 0.35, 1.9, tick, 0.7, 2.4 }, celestial = { tick, 0.7, 1.1, splash, 0.35, 2.4 },
		void = { boom, 0.55, 1.05 }, infinity = { boom, 0.5, 1.25, tick, 0.7, 2 },
		frostbite = { splash, 0.45, 2.5, tick, 0.5, 2.2 }, tidebreaker = { splash, 0.8, 1.3 }, hexshot = { up, 0.7, 0.6, boom, 0.3, 1.5 }, eggsniper = { splash, 0.4, 2.6, jump, 0.6, 1.4 },
	},
	-- Background music is off until you add tracks you have the rights to: { "rbxassetid://..." }
	music = {},
}
