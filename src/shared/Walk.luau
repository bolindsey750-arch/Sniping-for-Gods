--!strict
-- Where a walking god is at any moment. Server and client use the same formula, so only the start is sent.
-- walker = { id, god, zone, z = lane, t = start time, v = speed }
local Zones = require(script.Parent.Config.Zones)
local Registry = require(script.Parent.GodRegistry)
local Rarities = require(script.Parent.Config.Rarities)
local Walk = {}
export type Walker = { id: number, god: string, zone: string, z: number, t: number, v: number }
Walk.Edge = Zones.HalfWidth

function Walk.scale(w: Walker): number
	-- mighty gods are a little taller, but nothing outgrows its portal
	return Zones.Info[w.zone].scale * (1 + (Rarities.Info[Registry.Info[w.god].rarity].tier - 1) * 0.045)
end
function Walk.seconds(w: Walker): number return 2 * Walk.Edge / w.v end
-- Middle of the body.
function Walk.position(w: Walker, now: number): Vector3
	local x = -Walk.Edge + (now - w.t) * w.v
	return Vector3.new(x, Zones.Info[w.zone].floor + 3.0 * Walk.scale(w), w.z)
end
function Walk.head(w: Walker, now: number): Vector3 return Walk.position(w, now) + Vector3.new(0, 2.35 * Walk.scale(w), 0) end
-- How close does this ray come to a point?
function Walk.miss(origin: Vector3, dir: Vector3, point: Vector3): number
	local along = (point - origin):Dot(dir)
	if along < 0 then return math.huge end
	return (origin + dir * along - point).Magnitude
end
return Walk
