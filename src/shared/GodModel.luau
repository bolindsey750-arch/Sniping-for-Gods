--!nonstrict
-- The model of a god, ready to use: the real Roblox character described in its GodModels file, dressed with the
-- weapon and glow of its recipe. The model is returned at once and the character appears in it as soon as it has loaded.
-- If it can't load, the part-built GodForge model takes its place.
local Shared = script.Parent
local GodForge = require(Shared.GodForge)
local GodRig = require(Shared.GodRig)
local PartKit = require(Shared.PartKit)
local Registry = require(Shared.GodRegistry)
local GodModel = {}
local hex = Color3.fromHex
local PATIENCE = 12 -- seconds before the simple model fills in for a slow character

-- what drifts around the feet: { texture, colours, size, rate, light }
local SMOKE, FIRE, SPARK = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/fire_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
local FEET = {
	cloud = { SMOKE, "FFFFFF", "DCE9FF", 2.0, 8, 0.1 },
	wave = { SMOKE, "8BE4FF", "2E9FE0", 1.8, 10, 0.15 },
	sand = { SMOKE, "F2D49A", "C99A52", 1.9, 10, 0.1 },
	flame = { FIRE, "FFD23F", "FF5A1E", 1.9, 14, 0.9 },
	ice = { SMOKE, "E6FBFF", "8FD8FF", 1.7, 7, 0.15 },
	shadow = { SMOKE, "3A2450", "120A1C", 2.3, 12, 0 },
	lightning = { SMOKE, "8A94B0", "3E4866", 2.2, 10, 0.1 },
	petals = { SPARK, "FFB3D9", "FFE0EF", 0.7, 10, 0.5 },
	stars = { SPARK, "FFFFFF", "A99CFF", 0.7, 14, 1 },
}
local function feet(model, seat, detail)
	local f = FEET[seat]
	if not f then return end
	local scale = model:GetAttribute("Scale")
	local p = PartKit.part(model, { name = "Feet", size = Vector3.new(3, 0.3, 3) * scale, alpha = 1, anchored = false, cf = model.PrimaryPart.CFrame * CFrame.new(0, GodRig.Feet * scale, 0) })
	p.Massless = true
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = model.PrimaryPart, p, CFrame.new(0, GodRig.Feet * scale, 0)
	w.Parent = p
	-- mostly the smoke's own colour: strong glow would drown the character
	local e = PartKit.emitter(p, { texture = f[1], color = hex(f[2]), color2 = hex(f[3]), size = f[4] * scale, rate = if detail >= 2 then f[5] else f[5] / 3, speed = 0.5, life = 0.9, alpha = 0.35, glow = f[6] })
	e.LightInfluence = if f[6] < 0.3 then 0.8 else 0
	if seat == "lightning" then PartKit.emitter(p, { color = hex("FFF27A"), size = 0.6 * scale, rate = 8, speed = 2, life = 0.4 }) end
end

-- god = { name, recipe, rarity, look }; key = a name that is unique to this look.
-- options: detail, scale, blessing, still (for icons), paint (one colour), onReady
function GodModel.dress(god, key: string, options, godId: string?): Model
	options = table.clone(options or {})
	local look = god.look
	if not look then return GodForge.buildRecipe(god, options, godId) end
	local kit = table.clone(options)
	kit.kit, kit.energy, kit.pivots = true, look.energy, GodForge.PIVOTS
	local state = "waiting"
	local model = GodForge.buildRecipe(god, kit, godId)
	local root = model.PrimaryPart :: BasePart
	if not options.still then feet(model, god.recipe.seat, options.detail or 2) end
	local function ready() if options.onReady then options.onReady(model, state) end end
	GodRig.request(key, look, god.recipe, function(template)
		if root.Parent ~= model or state == "character" then return end
		if template then
			if state == "simple" then
				GodForge.clear(model)
				GodForge.fill(model, god, kit)
				if not options.still then feet(model, god.recipe.seat, options.detail or 2) end
			end
			state = "character"
			GodRig.attach(model, template, kit)
		elseif state == "waiting" then
			state = "simple"
			GodForge.clear(model)
			GodForge.fill(model, god, options)
		end
		ready()
	end)
	if state == "waiting" then
		task.delay(PATIENCE, function()
			if state ~= "waiting" or root.Parent ~= model then return end
			state = "simple"
			GodForge.clear(model)
			GodForge.fill(model, god, options)
			ready()
		end)
	end
	return model
end
function GodModel.build(godId: string, options): Model return GodModel.dress(Registry.Info[godId], godId, options, godId) end

function GodModel.animate(model: Model, t: number)
	GodForge.animate(model, t) -- halo and wings of the recipe
	GodRig.animate(model, t)
end
-- Same, but striding along. `step` is how far it has walked, in studs.
function GodModel.walk(model: Model, t: number, step: number)
	GodForge.animate(model, t)
	GodRig.walk(model, t, step)
end

-- Loads characters before they are needed.
function GodModel.preload(ids: { string })
	for _, id in ipairs(ids) do
		local god = Registry.Info[id]
		if god.look then GodRig.request(id, god.look, god.recipe, function() end, true) end
	end
end
return GodModel
