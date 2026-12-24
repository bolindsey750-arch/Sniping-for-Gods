--!nonstrict
-- What every god looks like: an official Roblox character ("body") dressed with official Roblox accessories.
-- GodRig loads them while the game runs, so nothing has to be uploaded. Until one has loaded (or if it can't),
-- the god is built from its recipe in Gods.luau instead.
--   body      a name from BODIES below
--   strip     true = leave out what the character normally wears; or a list like { "Hat", "Back" }
--   hat hair face back neck shoulder front waist     accessory ids to add (one id or a list)
--   skin      hex colour for head, arms and legs, where the character shows bare skin
--   look      classic face id, for characters with a blank head
--   tint      one hex colour for the whole character, like a statue (removes its texture)
--   pose      open (default) | proud | calm | fierce | stand
--   size      a little bigger or smaller than usual
--   energy    true = keep the recipe's glowing energy wings
-- Only use items made by the account "Roblox". Every id here was looked at in Studio.
local Looks = { Info = {} }

local BODIES = {
	-- armour
	SunSlayer = 132923175, LightningGeneral = 444225760, FlameGeneral = 132923237, FrostGeneral = 131929440, GoldenGeneral = 5189817947,
	DivineGuardian = 131929410, DarkAvenger = 131929439, SplinteredKnight = 131929534, SplinteredAscendant = 320988137, AlarKnight = 131929483,
	RedcliffKnight = 131929536, RedcliffPaladin = 320912307, RedcliffWarrior = 615924652, RedcliffRogue = 132923266, EnchantedRedcliff = 131929512, DragonSlayer = 525686986,
	ValorousKnight = 1081842421, SilverMoon = 864459159, Courage = 373550409, Chivalry = 321306241, EmeraldKnight = 132923211, DragonSlayerKnight = 132923235,
	SharkWarrior = 132923219, WoodsWarrior = 131929416, PolarWarrior = 132923241, GrizzlyWarrior = 342210256, ShadowArcher = 132923252, Overlord = 373228104,
	OverseerAssassin = 615920338, OverseerProphet = 864484012, NorthGuardian = 321300926, HorusGuard = 658433947, CyberAngel = 7005704221, Dragonkeeper = 131929476,
	-- creatures
	AncientDragon = 132923216, FrozenDragon = 132923193, BoneDragon = 1553692607, DragonLord = 132923217, IceGolem = 131929516, Steamwork = 132923251,
	LionKnight = 131929374, GuardianLion = 1797217635, FoxRanger = 1482371815, WinterWolf = 131929402, Rex = 525519983, Beetle = 342203958, LavaSerpent = 3299840864,
	Lagoon = 132923272, SeaSerpent = 3101446366, SpaceCat = 342200175, Owl = 895140665, NineTails = 742161851, Pumpkin = 132923201, FestiveTree = 131929444,
	-- the dead
	Deathwalker = 27345009076, LordOfDeath = 131929396, Deathspeaker = 131929437, SavageGeneral = 342183269, Reaper = 132923255, Skeleton = 131929559, HoodedBones = 132923275,
	Ghost = 131929455, Mummy = 131929527, PharaohMummy = 342250150, SilverGhost = 1686942679, BattleWitch = 2036924837,
	-- robes and magic
	HarvestWizard = 146986144, SeaSorcerer = 132923253, EverfrostWizard = 132923243, Windsor = 489947332, Summoner = 132923245, Vizier = 131929498, NavyMage = 132923265,
	AstralApprentice = 131929479, Glorious = 132923264, Witch = 131929451, SpiderWitch = 1566398492, QueenMab = 132923212, SnowQueen = 131929408,
	-- people, spirits and gods
	Pastel = 5787863318, Popstar = 2156408792, BlueStar = 3020335120, Bruin = 132923257, RedWizard = 131929392, Belle = 5556627777, Alice = 4851269442, Aurora = 5556616107, Sakura = 5556760172, Wade = 3111095484, Rockstar = 474277144,
	StarFairy = 703808863, FairlyFaerie = 1081872389, IcicleFairy = 441750181, FireFairy = 342836600, Birdcaller = 723925014, ForestElf = 6286841552, TimberElf = 2126965392, AutumnElf = 132923256, Elf = 131929553,
	FireGod = 1636434594, IceGod = 3020270332, CrystalGod = 786498560, RubyGod = 1572640873, Warlord = 441740226, SnowSamurai = 1746487906, FireSamurai = 2132181005,
}
Looks.Bodies = BODIES

local MAN, WOMAN = 86487700, 86487766 -- classic faces for blank heads

local function l(id: string, body: string, props)
	props = props or {}
	assert(BODIES[body], "unknown body " .. body)
	props.outfit = BODIES[body]
	Looks.Info[id] = props
end

-- 🏖️ SPAWN BEACH
l("pan", "ForestElf", { hat = 511982542 })
l("flora", "Alice", { hat = 150337770, back = 19399896 })
l("triton", "SeaSerpent")
l("iris", "FairlyFaerie", { look = WOMAN, skin = "E8B58C", hair = 451220849 })
l("ebisu", "HarvestWizard", { pose = "calm" })
l("nereus", "SeaSorcerer", { look = MAN, face = 461493477, skin = "9CC9B8", pose = "calm" })
l("njord", "SplinteredKnight", { look = MAN, hat = 1028720, face = 323418594, skin = "EFC4A0", pose = "proud" })
l("aphrodite", "Popstar")
l("manannan", "EmeraldKnight", { look = MAN, skin = "D7E8E4", face = 330294871, pose = "proud" })
l("poseidon", "SharkWarrior", { strip = { "Hat" }, look = MAN, hat = 61895706, face = 3210501276, skin = "8CCFE0", pose = "fierce" })
l("tiamat", "AncientDragon", { pose = "fierce" })
l("galene", "Belle")
l("palaemon", "Lagoon")
l("ran", "OverseerProphet", { strip = { "Hat", "Hair" }, hair = 238902781 })
l("amphitrite", "Pastel", { hat = 472605748 })
l("ryujin", "DragonLord", { pose = "fierce" })
l("pontus", "SavageGeneral", { pose = "fierce" })

-- 🏜️ ANCIENT DESERT
l("bes", "GuardianLion", { pose = "stand" })
l("hapi", "Vizier", { look = MAN, skin = "5FA8C9" })
l("khepri", "Beetle", { pose = "fierce" })
l("bastet", "SpaceCat", { hat = 16745701051 })
l("sobek", "Rex", { hat = 18482412 })
l("thoth", "Owl", { pose = "calm" })
l("horus", "HorusGuard", { back = 2985667295, pose = "proud" })
l("set", "RedcliffRogue", { look = MAN, skin = "9B2D1F", pose = "fierce" })
l("osiris", "Mummy", { strip = { "Hat" }, hat = 177443630, pose = "calm" })
l("isis", "PharaohMummy", { hat = 18482398, back = 2985667295 })
l("ra", "SunSlayer", { hat = 18482398, look = MAN, skin = "D9822B", pose = "proud" })
l("quetzalcoatl", "DragonSlayerKnight", { strip = { "Hat" }, look = MAN, skin = "18A558", hat = 11815008142, back = 1033116801, pose = "proud" })
l("wepwawet", "FoxRanger")
l("nefertem", "NavyMage", { strip = { "Hat" }, look = MAN, skin = "B9774A", hat = 18482412, pose = "calm" })
l("shu", "EnchantedRedcliff", { look = MAN, skin = "8A5A3C", hat = 116776982, pose = "proud" })
l("sekhmet", "LionKnight", { pose = "fierce" })
l("apep", "LavaSerpent", { hat = 116786741, pose = "fierce" })

-- ❄️ FROZEN KINGDOM
l("boreas", "FrostGeneral", { look = MAN, skin = "BFE0F2", face = 330294871, pose = "proud" })
l("ullr", "PolarWarrior")
l("skadi", "SplinteredAscendant")
l("khione", "SnowQueen", { look = WOMAN, skin = "E9F6FF" })
l("heimdall", "RedcliffKnight", { look = MAN, skin = "8A5A3C", hat = 77359753, face = 158066137, pose = "proud" })
l("baldur", "Courage", { hat = 10770304 })
l("freya", "RedcliffWarrior", { back = 2985667295, pose = "proud" })
l("tyr", "ValorousKnight", { pose = "fierce" })
l("loki", "Overlord", { hat = 1060282774 })
l("thor", "AlarKnight", { look = MAN, skin = "F2C3A0", hat = 15967848, face = 323418594, hair = 12519986, pose = "fierce" })
l("odin", "Summoner", { look = MAN, skin = "E3C0A4", face = 461493477, pose = "calm" })
l("hodr", "ShadowArcher", { look = MAN, skin = "D9D3CC" })
l("idunn", "AutumnElf", { look = WOMAN, skin = "F7D3BC", hair = 151313206 })
l("vidar", "GrizzlyWarrior", { pose = "fierce" })
l("sif", "NorthGuardian")
l("freyr", "WoodsWarrior", { pose = "proud" })
l("jormungandr", "FrozenDragon", { pose = "fierce" })
l("ymir", "IceGolem", { skin = "9BD4F5", pose = "stand" })

-- 💀 UNDERWORLD
l("charon", "HoodedBones", { pose = "calm" })
l("hypnos", "Windsor", { size = 1.1, pose = "calm" })
l("thanatos", "Reaper", { back = 10998685236 })
l("hecate", "SpiderWitch")
l("persephone", "Sakura", { hat = 1744234609 })
l("hel", "Deathspeaker", { size = 1.2, pose = "fierce" })
l("ereshkigal", "Dragonkeeper", { look = WOMAN, skin = "B98A6B", pose = "proud" })
l("anubis", "DarkAvenger", { strip = { "Hat" }, skin = "15131C", hat = 1076467469, pose = "proud" })
l("mictlan", "Skeleton", { skin = "F2EAD8", hat = { 60331875, 116776982 }, shoulder = 321570172, pose = "fierce" })
l("hades", "LordOfDeath", { look = MAN, skin = "8FA6C9", pose = "proud" })
l("nyx", "Witch", { strip = { "Hat" }, look = WOMAN, skin = "8F7FD6", hair = 1402444887, back = 1340205609, energy = true })
l("morpheus", "Wade", { pose = "calm" })
l("macaria", "Ghost", { pose = "calm" })
l("melinoe", "SilverGhost", { hair = 1425141074 })
l("arawn", "BattleWitch")
l("chaos", "Deathwalker", { pose = "fierce" })

-- ⚡ OLYMPUS MOUNTAIN
l("hestia", "Glorious", { look = WOMAN, skin = "E8B58C" })
l("hermes", "Chivalry", { hat = 17449403 })
l("hephaestus", "Steamwork", { pose = "stand" })
l("demeter", "Birdcaller")
l("dionysus", "Rockstar", { hat = 226187370 })
l("artemis", "OverseerAssassin", { strip = { "Hat", "Hair" }, hair = 1427415539 })
l("ares", "FlameGeneral", { strip = { "Hat" }, look = MAN, skin = "C98560", hat = 60040395, pose = "fierce" })
l("apollo", "RedcliffPaladin", { hat = 10770304 })
l("athena", "DragonSlayer", { pose = "proud" })
l("hera", "QueenMab", { strip = { "Back" }, look = WOMAN, skin = "F2CDB4", hat = 11453654, pose = "proud" })
l("zeus", "LightningGeneral", { look = MAN, skin = "F2C9A8", hair = 1492205990, pose = "fierce" })
l("eros", "TimberElf", { back = 10467173753 })
l("tyche", "Aurora", { hat = 2956232093 })
l("nike", "DivineGuardian", { look = WOMAN, skin = "EBC19A", pose = "proud" })
l("kronos", "GoldenGeneral", { look = MAN, skin = "4A4238", face = 461493477, pose = "fierce" })

-- 🌌 CELESTIAL ISLAND
l("selene", "IcicleFairy", { pose = "calm" })
l("aether", "EverfrostWizard", { look = MAN, skin = "CFF6FF" })
l("eos", "FireFairy")
l("tsukuyomi", "SnowSamurai", { pose = "calm" })
l("helios", "FireGod", { back = 158068470, pose = "proud" })
l("susanoo", "FireSamurai", { pose = "fierce" })
l("ouranos", "IceGod", { back = 1340205609, pose = "proud" })
l("amaterasu", "NineTails", { pose = "proud" })
l("chronos", "AstralApprentice", { look = MAN, skin = "B8B0D9", face = 461493477, pose = "calm" })
l("nut", "BlueStar", { back = 1340205609, energy = true })
l("itzamna", "CrystalGod", { hat = 116776982, energy = true, pose = "proud" })
l("hemera", "CyberAngel", { back = 192557913, pose = "proud" })
l("zephyrus", "Elf", { look = MAN, skin = "E9F7E4", hat = 49939595, back = 1241151962 })
l("asteria", "StarFairy")
l("nameless", "GoldenGeneral", { tint = "07050D", energy = true, pose = "fierce" })

-- SEASONAL
l("frost", "EverfrostWizard", { look = MAN, skin = "DDF4FF", hat = 1182538943 })
l("marzanna", "SnowQueen", { look = WOMAN, skin = "E4EEF7", hat = 335079402, back = 1213427916 })
l("morozko", "FrostGeneral", { strip = { "Hat" }, look = MAN, skin = "CFE8F7", hat = 19397550, face = 461493477, back = 136758613, pose = "proud" })
l("krampling", "WinterWolf", { hat = 1074741542, pose = "fierce" })
l("yulefather", "RedWizard", { strip = { "Face", "Hat" }, hat = 19398728, look = MAN, skin = "F2C9A8", face = 461493477, pose = "proud" })
l("kupala", "Belle", { hat = 51243504 })
l("lono", "WoodsWarrior", { look = MAN, skin = "9B6239", hat = 11815008142 })
l("solaris", "RubyGod", { back = 439944088, pose = "proud" })
l("samhain", "Pumpkin", { pose = "fierce" })
l("banshee", "SilverGhost", { hair = 187996409, back = 2445072894 })
l("gravelord", "Reaper", { hat = 2506344650, back = 133554007, pose = "fierce" })
l("eostre", "FairlyFaerie", { look = WOMAN, skin = "F7D9C4", hair = 346675520, hat = 3064215952 })
l("moonhare", "EverfrostWizard", { strip = true, skin = "FFFFFF", hat = 6586156961, back = 1340205609, pose = "calm" })

-- 🧙 THE PEOPLE OF THE ISLAND (by name)
l("Chiron", "ForestElf", { hat = 51242738, face = 461493477, pose = "calm" })
l("Merc the Broker", "Chivalry", { hat = 74228847, pose = "stand" })
l("Oracle Pythia", "Windsor", { pose = "calm" })
l("Remy the Gunsmith", "Bruin", { look = MAN, skin = "E3AE80", face = 461491285, pose = "stand" })
l("Fortuna", "Aurora", { hat = 2956232093, pose = "stand" })
l("Hebe", "Alice", { hat = 150337770, pose = "stand" })

-- WHAT THEY CARRY: official Roblox gear in the right and left hand.
--   a number = gear id     { shield = id } = the shield of a sword-and-shield set     false = empty hand
--   not listed = the item from the recipe in Gods.luau
local function carry(id: string, r, l2)
	local look = Looks.Info[id]
	look.r, look.l = r, l2
end
carry("pan", 52180863) -- flute
carry("flora", 382837475)
carry("triton", 236403380) -- summoning horn
carry("iris", 746686384)
carry("ebisu", nil, 58574452)
carry("nereus", 444457864)
carry("njord", 62350846, { shield = 92628079 })
carry("aphrodite", 1402322831)
carry("manannan", 431038614)
carry("poseidon", 54130559) -- Poseidon's Quake Trident
carry("palaemon", nil, 54130543)
carry("ran", 583026228, 230758501)
carry("amphitrite", 845527166, false)
carry("ryujin", 72644629, 72644629)
carry("pontus", 127506105)
carry("bes", 261826406)
carry("hapi", 15470183, 124126528)
carry("khepri", 83021250) -- the sun
carry("bastet", 18482570)
carry("sobek", 220288951)
carry("thoth", nil, 49491736)
carry("horus", 2316760298)
carry("set", 87361806)
carry("osiris", 718234275)
carry("isis", 85150872)
carry("ra", 1829078563, 83021250)
carry("wepwawet", 38326803)
carry("nefertem", 183355732)
carry("shu", 236441643)
carry("sekhmet", 134111541, false)
carry("boreas", 66896601)
carry("ullr", 111518891)
carry("skadi", 2646379006)
carry("khione", 32858662)
carry("heimdall", 1760406591, 114020505)
carry("baldur", 124126528)
carry("freya", 49929767)
carry("tyr", 10831509, { shield = 1492226137 })
carry("loki", 62350856, false)
carry("thor", 71422327)
carry("odin", 395205750, false)
carry("hodr", 467859890)
carry("idunn", 52625744)
carry("vidar", 49929724, false)
carry("sif", 1981813154, false)
carry("freyr", 99797381, false)
carry("ymir", 136213778)
carry("hypnos", 141759818)
carry("thanatos", 134109039)
carry("hecate", 2261167878, false)
carry("persephone", 30847733, false)
carry("hel", 1060280135)
carry("ereshkigal", 32858741)
carry("anubis", 1076467071) -- Anubis Staff
carry("mictlan", 26421972)
carry("hades", 62827106)
carry("nyx", 1340206957)
carry("morpheus", 65079090)
carry("macaria", 123234545)
carry("melinoe", 64220933)
carry("arawn", 2535102249)
carry("hestia", 31839337)
carry("hermes", 82707577)
carry("hephaestus", 478707595, false)
carry("demeter", 11373617, 382837475)
carry("dionysus", 15470183, false)
carry("artemis", 92142841) -- Artemis Bow
carry("ares", 43708943, { shield = 96669943 })
carry("apollo", 109583822) -- harp
carry("athena", 1320966419, { shield = 96669943 })
carry("hera", 114020480)
carry("zeus", 66416616) -- Zeus's Lightning Bolt Staff
carry("eros", 204485737)
carry("tyche", 108153884)
carry("nike", 471830826)
carry("kronos", 431044405)
carry("aether", 561842836)
carry("eos", 168140516)
carry("tsukuyomi", 78665196) -- Katana of the Ninth Moon
carry("helios", 461488745)
carry("susanoo", 2222652960)
carry("ouranos", 236441643)
carry("amaterasu", 67998086) -- Rising Sun Katana
carry("chronos", nil, 89203876)
carry("nut", 27860445)
carry("itzamna", 128162713, 1241586091)
carry("hemera", 77443461)
carry("zephyrus", 18462637) -- Staff of the Winds
carry("asteria", 27860496)
carry("frost", 19704064)
carry("marzanna", 46360870)
carry("morozko", 32858662)
carry("kupala", 31839337)
carry("solaris", 83021250)
carry("samhain", 36913598)
carry("gravelord", 302063713)
carry("eostre", 152173333)
carry("moonhare", 45177979)
carry("Chiron", 65969758)
carry("Oracle Pythia", 38327125)
carry("Hebe", 15470183)
carry("Remy the Gunsmith", 13207169)
carry("Fortuna", 108153884)

return Looks
