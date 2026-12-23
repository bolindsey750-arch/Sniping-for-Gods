--!nonstrict
-- Tiny helpers for building things out of parts.
local PartKit = {}

function PartKit.part(parent, props): BasePart
	local shape = props.shape
	local p: any
	if shape == "Wedge" then
		p = Instance.new("WedgePart")
	elseif shape == "Corner" then
		p = Instance.new("CornerWedgePart")
	else
		p = Instance.new("Part")
		if shape == "Ball" then
			p.Shape = Enum.PartType.Ball
		elseif shape == "Cylinder" then
			p.Shape = Enum.PartType.Cylinder
		end
	end
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Anchored = props.anchored ~= false
	p.CanCollide = props.collide == true
	p.CanTouch = false
	p.CanQuery = props.query == true or props.collide == true
	p.CastShadow = props.shadow == true
	p.Size = props.size
	p.Color = props.color or Color3.new(1, 1, 1)
	p.Material = Enum.Material[props.mat or "SmoothPlastic"]
	p.Transparency = props.alpha or 0
	p.Reflectance = props.reflect or 0
	p.Name = props.name or "Part"
	if shape == "Ellipsoid" then
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
	end
	p.CFrame = props.cf or CFrame.new(props.pos or Vector3.zero)
	p.Parent = parent
	return p
end

-- A vertical cylinder (Roblox cylinders lie along X).
function PartKit.disc(parent, cf: CFrame, radius: number, height: number, props)
	props = table.clone(props or {})
	props.shape = "Cylinder"
	props.size = Vector3.new(height, radius * 2, radius * 2)
	props.cf = cf * CFrame.Angles(0, 0, math.pi / 2)
	return PartKit.part(parent, props)
end

function PartKit.light(parent, color: Color3, range: number, brightness: number)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows = color, range, brightness, false
	l.Parent = parent
	return l
end

function PartKit.emitter(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.Texture = props.texture or "rbxasset://textures/particles/sparkles_main.dds"
	e.Color = ColorSequence.new(props.color or Color3.new(1, 1, 1), props.color2 or props.color or Color3.new(1, 1, 1))
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, props.size or 0.6), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, props.alpha or 0.1), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime = NumberRange.new(props.life or 1, (props.life or 1) * 1.6)
	e.Rate = props.rate or 8
	e.Speed = NumberRange.new(props.speed or 1, (props.speed or 1) * 2)
	e.SpreadAngle = Vector2.new(props.spread or 180, props.spread or 180)
	e.Acceleration = props.accel or Vector3.zero
	e.LightEmission = props.glow or 0.8
	e.LightInfluence = 0
	e.Rotation = NumberRange.new(0, 360)
	e.RotSpeed = NumberRange.new(-60, 60)
	e.Enabled = props.enabled ~= false
	e.Parent = parent
	return e
end

return PartKit
