--!strict
-- Where a walking god is at any moment. Server and client use the same formula, so only the start is sent.
-- walker = { id, god, zone, z = lane, t = start time, v = speed }
local Zones = require(script.Parent.Config.Zones)
local Registry = require(script.Parent.GodRegistry)
local Rarities = require(script.Parent.Config.Rarities)
local Balance = require(script.Parent.Config.Balance)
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
-- How close does this ray come to the segment from a to b?
function Walk.segmentMiss(origin: Vector3, dir: Vector3, a: Vector3, b: Vector3): number
	local ab = b - a
	local len2 = ab:Dot(ab)
	if len2 < 1e-8 then return Walk.miss(origin, dir, a) end
	local point = a + ab * 0.5
	for _ = 1, 5 do
		local along = math.max(0, (point - origin):Dot(dir))
		local onRay = origin + dir * along
		point = a + ab * math.clamp((onRay - a):Dot(ab) / len2, 0, 1)
	end
	local along = (point - origin):Dot(dir)
	if along < 0 then return (origin - point).Magnitude end
	return (origin + dir * along - point).Magnitude
end
-- Body follows the character: a capsule from the feet to the shoulders, plus a head sphere.
-- GodRig stands a scale-1 god from -2.95 to 2.95 around the middle used by Walk.position.
function Walk.aim(w: Walker, now: number, origin: Vector3, dir: Vector3, bodyPad: number, headPad: number): (boolean, boolean, number, Vector3)
	local scale = Walk.scale(w)
	local pos = Walk.position(w, now)
	local head = Walk.head(w, now)
	local low = pos + Vector3.new(0, -2.7 * scale, 0)
	local high = pos + Vector3.new(0, 1.45 * scale, 0)
	local dBody = Walk.segmentMiss(origin, dir, low, high)
	local dHead = Walk.miss(origin, dir, head)
	local headHit = dHead <= Balance.HeadRadius * scale + headPad
	local bodyHit = dBody <= Balance.BodyRadius * scale + bodyPad
	return headHit or bodyHit, headHit, math.min(dHead, dBody), if headHit then head else pos
end
return Walk
