--!nonstrict
-- Where a god is at any moment. It is a pure function of time, so the server and every client
-- agree on it without sending positions over the network.
local GodPath = {}

local function hash(seed, n)
	local x = math.sin(seed * 12.9898 + n * 78.233) * 43758.5453
	return x - math.floor(x)
end

-- s = { seed, anchor, speed, t0, style, scale, roam (lair only) }
function GodPath.position(s, now: number): Vector3
	local t = now - s.t0
	local a, seed, w = s.anchor, s.seed, s.speed
	local h1, h2, h3 = hash(seed, 1), hash(seed, 2), hash(seed, 3)
	local style = s.style
	if style == "fall" then
		local y = math.max(0, 160 - t * 14)
		return a + Vector3.new(math.sin(t * w + h1 * 6) * 8, y, math.cos(t * w * 0.8 + h2 * 6) * 8)
	elseif style == "boss" then
		return a + Vector3.new(math.sin(t * 0.25) * 30, math.sin(t * 0.6) * 5, math.cos(t * 0.25) * 30)
	elseif style == "lair" then
		-- a zone boss prowls around its arena in a lazy figure of eight
		return a + Vector3.new(math.sin(t * 0.42) * s.roam, math.sin(t * 1.3) * 0.7, math.sin(t * 0.84) * s.roam * 0.55)
	elseif style == "orbit" then
		local r = 9 + h1 * 8
		local ang = t * w * 0.9 + h2 * 6.28
		return a + Vector3.new(math.cos(ang) * r, math.sin(t * w * 1.3 + h3 * 6) * 3, math.sin(ang) * r)
	elseif style == "blink" then
		-- dashes between points and hovers at each one
		local period = 4.2 - math.min(1.6, w)
		local k = math.floor(t / period)
		local f = math.clamp((t / period - k) / 0.18, 0, 1)
		f = f * f * (3 - 2 * f)
		local function point(i)
			return Vector3.new((hash(seed, i * 3 + 5) - 0.5) * 46, (hash(seed, i * 3 + 6) - 0.4) * 18, (hash(seed, i * 3 + 7) - 0.5) * 46)
		end
		return a + point(k):Lerp(point(k + 1), f) + Vector3.new(0, math.sin(t * 2.2) * 0.9, 0)
	end
	-- drift
	return a + Vector3.new(math.sin(t * w * 0.5 + h1 * 6.28) * (6 + h2 * 8), math.sin(t * w * 1.1 + h2 * 6.28) * 2.2, math.cos(t * w * 0.42 + h3 * 6.28) * (6 + h1 * 8))
end

function GodPath.styleFor(rarityTier: number, seed: number): string
	if rarityTier >= 6 then return "blink" end
	if rarityTier >= 4 then return if hash(seed, 9) < 0.5 then "blink" else "orbit" end
	if rarityTier >= 2 then return if hash(seed, 9) < 0.5 then "orbit" else "drift" end
	return "drift"
end

-- Closest distance from a ray to a point, and how far along the ray that is.
function GodPath.rayDistance(origin: Vector3, dir: Vector3, point: Vector3): (number, number)
	local along = (point - origin):Dot(dir)
	if along <= 0 then return math.huge, along end
	return (origin + dir * along - point).Magnitude, along
end

-- Halo (weak spot) sits above the head.
GodPath.HaloOffset = Vector3.new(0, 4.1, 0)

return GodPath
