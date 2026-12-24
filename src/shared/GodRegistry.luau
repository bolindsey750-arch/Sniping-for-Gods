--!nonstrict
-- THE GOD REGISTRY. One row per god: id, name, model file in GodModels, hunting zone and rarity.
-- Spawn probability and income are worked out below from Config/Rarities and Config/Zones, so the whole game
-- can be balanced in one place. Every other script reads gods from here.
--
-- To add a god: add its model file to GodModels, then a row here. Never rename or reuse an id: saves refer to it.
local Rarities = require(script.Parent.Config.Rarities)
local Zones = require(script.Parent.Config.Zones)
local Models = script.Parent.GodModels

local ROWS = {
	-- id, name, model, zone, rarity
	-- beach
	{ "pan", "Pan", "Pan", "beach", "Common" },
	{ "flora", "Flora", "Flora", "beach", "Common" },
	{ "triton", "Triton", "Triton", "beach", "Common" },
	{ "galene", "Galene", "Galene", "beach", "Common" },
	{ "palaemon", "Palaemon", "Palaemon", "beach", "Common" },
	{ "iris", "Iris", "Iris", "beach", "Uncommon" },
	{ "ebisu", "Ebisu", "Ebisu", "beach", "Uncommon" },
	{ "nereus", "Nereus", "Nereus", "beach", "Uncommon" },
	{ "ran", "Ran", "Ran", "beach", "Uncommon" },
	{ "njord", "Njord", "Njord", "beach", "Rare" },
	{ "aphrodite", "Aphrodite", "Aphrodite", "beach", "Rare" },
	{ "kupala", "Kupala", "Kupala", "beach", "Rare" },
	{ "manannan", "Manannan", "Manannan", "beach", "Epic" },
	{ "amphitrite", "Amphitrite", "Amphitrite", "beach", "Epic" },
	{ "lono", "Lono", "Lono", "beach", "Epic" },
	{ "poseidon", "Poseidon", "Poseidon", "beach", "Legendary" },
	{ "ryujin", "Ryujin", "Ryujin", "beach", "Legendary" },
	{ "tiamat", "Tiamat", "Tiamat", "beach", "Mythic" },
	{ "solaris", "Sol Invictus", "SolInvictus", "beach", "Divine" },
	{ "pontus", "Pontus, the First Tide", "Pontus", "beach", "Secret" },

	-- desert
	{ "bes", "Bes", "Bes", "desert", "Common" },
	{ "hapi", "Hapi", "Hapi", "desert", "Common" },
	{ "wepwawet", "Wepwawet", "Wepwawet", "desert", "Common" },
	{ "nefertem", "Nefertem", "Nefertem", "desert", "Common" },
	{ "khepri", "Khepri", "Khepri", "desert", "Uncommon" },
	{ "bastet", "Bastet", "Bastet", "desert", "Uncommon" },
	{ "sobek", "Sobek", "Sobek", "desert", "Uncommon" },
	{ "shu", "Shu", "Shu", "desert", "Uncommon" },
	{ "thoth", "Thoth", "Thoth", "desert", "Rare" },
	{ "horus", "Horus", "Horus", "desert", "Rare" },
	{ "set", "Set", "Set", "desert", "Epic" },
	{ "sekhmet", "Sekhmet", "Sekhmet", "desert", "Epic" },
	{ "osiris", "Osiris", "Osiris", "desert", "Legendary" },
	{ "isis", "Isis", "Isis", "desert", "Legendary" },
	{ "ra", "Ra", "Ra", "desert", "Mythic" },
	{ "quetzalcoatl", "Quetzalcoatl", "Quetzalcoatl", "desert", "Divine" },
	{ "apep", "Apep, Sun Eater", "Apep", "desert", "Secret" },

	-- frozen
	{ "boreas", "Boreas", "Boreas", "frozen", "Common" },
	{ "ullr", "Ullr", "Ullr", "frozen", "Common" },
	{ "hodr", "Hodr", "Hodr", "frozen", "Common" },
	{ "idunn", "Idunn", "Idunn", "frozen", "Common" },
	{ "skadi", "Skadi", "Skadi", "frozen", "Uncommon" },
	{ "khione", "Khione", "Khione", "frozen", "Uncommon" },
	{ "vidar", "Vidar", "Vidar", "frozen", "Uncommon" },
	{ "sif", "Sif", "Sif", "frozen", "Uncommon" },
	{ "heimdall", "Heimdall", "Heimdall", "frozen", "Rare" },
	{ "baldur", "Baldur", "Baldur", "frozen", "Rare" },
	{ "freya", "Freya", "Freya", "frozen", "Rare" },
	{ "frost", "Jokul Frosti", "JokulFrosti", "frozen", "Rare" },
	{ "tyr", "Tyr", "Tyr", "frozen", "Epic" },
	{ "freyr", "Freyr", "Freyr", "frozen", "Epic" },
	{ "marzanna", "Marzanna", "Marzanna", "frozen", "Epic" },
	{ "krampling", "Krampling", "Krampling", "frozen", "Epic" },
	{ "loki", "Loki", "Loki", "frozen", "Legendary" },
	{ "jormungandr", "Jormungandr", "Jormungandr", "frozen", "Legendary" },
	{ "thor", "Thor", "Thor", "frozen", "Mythic" },
	{ "morozko", "Morozko", "Morozko", "frozen", "Mythic" },
	{ "odin", "Odin", "Odin", "frozen", "Divine" },
	{ "yulefather", "The Yule Father", "TheYuleFather", "frozen", "Divine" },
	{ "ymir", "Ymir, the World Giant", "Ymir", "frozen", "Secret" },

	-- underworld
	{ "charon", "Charon", "Charon", "underworld", "Common" },
	{ "hypnos", "Hypnos", "Hypnos", "underworld", "Common" },
	{ "morpheus", "Morpheus", "Morpheus", "underworld", "Common" },
	{ "macaria", "Macaria", "Macaria", "underworld", "Common" },
	{ "thanatos", "Thanatos", "Thanatos", "underworld", "Uncommon" },
	{ "melinoe", "Melinoe", "Melinoe", "underworld", "Uncommon" },
	{ "arawn", "Arawn", "Arawn", "underworld", "Uncommon" },
	{ "hecate", "Hecate", "Hecate", "underworld", "Rare" },
	{ "persephone", "Persephone", "Persephone", "underworld", "Rare" },
	{ "samhain", "Samhain", "Samhain", "underworld", "Rare" },
	{ "hel", "Hel", "Hel", "underworld", "Epic" },
	{ "ereshkigal", "Ereshkigal", "Ereshkigal", "underworld", "Epic" },
	{ "banshee", "Clíodhna", "Cliodhna", "underworld", "Epic" },
	{ "anubis", "Anubis", "Anubis", "underworld", "Legendary" },
	{ "mictlan", "Mictlantecuhtli", "Mictlantecuhtli", "underworld", "Legendary" },
	{ "hades", "Hades", "Hades", "underworld", "Mythic" },
	{ "nyx", "Nyx", "Nyx", "underworld", "Divine" },
	{ "gravelord", "The Hollow King", "TheHollowKing", "underworld", "Divine" },
	{ "chaos", "Chaos", "Chaos", "underworld", "Secret" },

	-- olympus
	{ "hestia", "Hestia", "Hestia", "olympus", "Uncommon" },
	{ "hermes", "Hermes", "Hermes", "olympus", "Uncommon" },
	{ "eros", "Eros", "Eros", "olympus", "Uncommon" },
	{ "tyche", "Tyche", "Tyche", "olympus", "Uncommon" },
	{ "hephaestus", "Hephaestus", "Hephaestus", "olympus", "Rare" },
	{ "demeter", "Demeter", "Demeter", "olympus", "Rare" },
	{ "dionysus", "Dionysus", "Dionysus", "olympus", "Rare" },
	{ "nike", "Nike", "Nike", "olympus", "Rare" },
	{ "artemis", "Artemis", "Artemis", "olympus", "Epic" },
	{ "ares", "Ares", "Ares", "olympus", "Epic" },
	{ "apollo", "Apollo", "Apollo", "olympus", "Legendary" },
	{ "athena", "Athena", "Athena", "olympus", "Legendary" },
	{ "hera", "Hera", "Hera", "olympus", "Mythic" },
	{ "zeus", "Zeus", "Zeus", "olympus", "Divine" },
	{ "kronos", "Kronos, Devourer of Time", "Kronos", "olympus", "Secret" },

	-- celestial
	{ "selene", "Selene", "Selene", "celestial", "Rare" },
	{ "aether", "Aether", "Aether", "celestial", "Rare" },
	{ "zephyrus", "Zephyrus", "Zephyrus", "celestial", "Rare" },
	{ "asteria", "Asteria", "Asteria", "celestial", "Rare" },
	{ "eos", "Eos", "Eos", "celestial", "Epic" },
	{ "tsukuyomi", "Tsukuyomi", "Tsukuyomi", "celestial", "Epic" },
	{ "eostre", "Eostre", "Eostre", "celestial", "Epic" },
	{ "helios", "Helios", "Helios", "celestial", "Legendary" },
	{ "susanoo", "Susanoo", "Susanoo", "celestial", "Legendary" },
	{ "ouranos", "Ouranos", "Ouranos", "celestial", "Mythic" },
	{ "amaterasu", "Amaterasu", "Amaterasu", "celestial", "Mythic" },
	{ "moonhare", "The Moon Hare", "TheMoonHare", "celestial", "Mythic" },
	{ "chronos", "Chronos", "Chronos", "celestial", "Divine" },
	{ "nut", "Nut", "Nut", "celestial", "Divine" },
	{ "itzamna", "Itzamna", "Itzamna", "celestial", "Godlike" },
	{ "hemera", "Hemera", "Hemera", "celestial", "Godlike" },
	{ "nameless", "The Nameless One", "TheNamelessOne", "celestial", "Secret" },

	-- MONSTERS from the first version: kept, but they don't walk the passage
	{ "kraken", "The Kraken", "TheKraken", "", "Epic" },
	{ "ammit", "Ammit the Devourer", "AmmitTheDevourer", "", "Legendary" },
	{ "fenrir", "Fenrir", "Fenrir", "", "Legendary" },
	{ "cerberus", "Cerberus", "Cerberus", "", "Mythic" },
	{ "typhon", "Typhon, Father of Monsters", "Typhon", "", "Divine" },
	{ "bakunawa", "Bakunawa, Moon Eater", "Bakunawa", "", "Godlike" },
}

local Registry = { Order = {}, Info = {}, ByZone = {}, Retired = {} }
for _, row in ipairs(ROWS) do
	local id, name, file, zone, rarity = row[1], row[2], row[3], row[4], row[5]
	local model = require(Models[file])
	local god = {
		id = id, name = name, short = string.match(name, "^[^,]+"), model = Models[file], zone = zone, rarity = rarity,
		pantheon = model.pantheon, lore = model.lore, look = model.look, recipe = model.recipe,
		spawn = 0, income = 0,
	}
	assert(model.id == id and not Registry.Info[id], "GodRegistry: bad row " .. id)
	Registry.Info[id] = god
	if zone == "" then
		table.insert(Registry.Retired, id)
	else
		god.order = #Registry.Order + 1
		table.insert(Registry.Order, id)
		Registry.ByZone[zone] = Registry.ByZone[zone] or {}
		table.insert(Registry.ByZone[zone], id)
	end
end

-- spawn: the chance that the next god to walk through a zone is this one. A rarity shares its weight between its gods.
for _, zone in ipairs(Zones.Order) do
	local info, count, total = Zones.Info[zone], {}, 0
	for _, id in ipairs(Registry.ByZone[zone]) do
		local r = Registry.Info[id].rarity
		count[r] = (count[r] or 0) + 1
	end
	local function weight(r) return Rarities.Info[r].weight * (if Rarities.Info[r].tier > 2 then info.fortune else 1) end
	for r in pairs(count) do total += weight(r) end
	for _, id in ipairs(Registry.ByZone[zone]) do
		local god = Registry.Info[id]
		god.spawn = weight(god.rarity) / total / count[god.rarity]
		god.income = Rarities.Info[god.rarity].income * info.income
	end
end

-- Picks the next god of a zone. r is a random number from 0 to 1.
function Registry.pick(zone: string, r: number): string
	local list = Registry.ByZone[zone]
	for i = #list, 1, -1 do -- rarest first, so rounding can never hide them
		r -= Registry.Info[list[i]].spawn
		if r < 0 then return list[i] end
	end
	return list[1]
end
return Registry
