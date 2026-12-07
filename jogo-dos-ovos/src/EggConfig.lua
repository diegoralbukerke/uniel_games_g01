-- EggConfig (ModuleScript) -> ReplicatedStorage
local C = {}

-- Mapa
C.BIOME_LENGTH = 120
C.TRACK_WIDTH = 180
C.NESTS_PER_BIOME = 6
C.EGG_RESET_INTERVAL = 300   -- segundos entre "reset de todos os ovos"
C.NEST_RESPAWN = 20          -- segundos para um ninho ganhar ovo novo

-- Bases
C.PLOT_COUNT = 6
C.PEN_SLOTS = 12
C.LOCK_TIME = 60             -- segundos de base trancada
C.LOCK_COOLDOWN = 120

-- Jogador
C.BASE_SPEED = 16
C.SPEED_PER_LEVEL = 2
C.SPEED_MAX_LEVEL = 40
C.SPEED_BASE_COST = 50
C.SPEED_COST_MULT = 1.35
C.START_MONEY = 0

-- Taco
C.BAT_RANGE = 8
C.BAT_COOLDOWN = 1.5

C.Rarities = {
	Common    = Color3.fromRGB(220, 220, 220),
	Uncommon  = Color3.fromRGB(90, 210, 110),
	Rare      = Color3.fromRGB(70, 150, 255),
	Epic      = Color3.fromRGB(175, 90, 255),
	Legendary = Color3.fromRGB(255, 190, 40),
	Mythic    = Color3.fromRGB(255, 70, 120),
}

-- Biomas, do mais perto ao mais longe. guardSpeed define o desafio.
C.Biomes = {
	{ name = "Prado",    floor = Enum.Material.Grass,  color = Color3.fromRGB(110, 190, 90),  guardSpeed = 14,
	  eggs = { { id = "Chick", w = 60 }, { id = "Bunny", w = 30 }, { id = "Fox", w = 10 } } },
	{ name = "Deserto",  floor = Enum.Material.Sand,   color = Color3.fromRGB(230, 200, 130), guardSpeed = 21,
	  eggs = { { id = "Lizard", w = 60 }, { id = "Camel", w = 30 }, { id = "Scorpion", w = 10 } } },
	{ name = "Gelo",     floor = Enum.Material.Snow,   color = Color3.fromRGB(235, 245, 255), guardSpeed = 29,
	  eggs = { { id = "Seal", w = 60 }, { id = "ArcticFox", w = 30 }, { id = "SnowOwl", w = 10 } } },
	{ name = "Vulcão",   floor = Enum.Material.Basalt, color = Color3.fromRGB(70, 50, 50),    guardSpeed = 38,
	  eggs = { { id = "MagmaTurtle", w = 60 }, { id = "EmberWolf", w = 30 }, { id = "FlameGriffin", w = 10 } } },
	{ name = "Cósmico",  floor = Enum.Material.Slate,  color = Color3.fromRGB(40, 30, 80),    guardSpeed = 50,
	  eggs = { { id = "StarJelly", w = 60 }, { id = "NebulaCat", w = 32 }, { id = "GalaxyWhale", w = 8 } } },
}

-- Tipos de ovo/pet: renda por segundo e tempo para chocar
C.Eggs = {
	Chick        = { name = "Pintinho",          rarity = "Common",    income = 2,    hatch = 15 },
	Bunny        = { name = "Coelho",            rarity = "Uncommon",  income = 5,    hatch = 30 },
	Fox          = { name = "Raposa",            rarity = "Rare",      income = 12,   hatch = 60 },
	Lizard       = { name = "Lagarto",           rarity = "Uncommon",  income = 18,   hatch = 45 },
	Camel        = { name = "Camelo",            rarity = "Rare",      income = 40,   hatch = 90 },
	Scorpion     = { name = "Escorpião",         rarity = "Epic",      income = 90,   hatch = 150 },
	Seal         = { name = "Foca",              rarity = "Rare",      income = 120,  hatch = 120 },
	ArcticFox    = { name = "Raposa do Ártico",  rarity = "Epic",      income = 280,  hatch = 200 },
	SnowOwl      = { name = "Coruja das Neves",  rarity = "Legendary", income = 650,  hatch = 300 },
	MagmaTurtle  = { name = "Tartaruga de Magma",rarity = "Epic",      income = 900,  hatch = 240 },
	EmberWolf    = { name = "Lobo de Brasa",     rarity = "Legendary", income = 2200, hatch = 360 },
	FlameGriffin = { name = "Grifo de Fogo",     rarity = "Mythic",    income = 5000, hatch = 480 },
	StarJelly    = { name = "Água-viva Estelar", rarity = "Legendary", income = 6000, hatch = 420 },
	NebulaCat    = { name = "Gato Nebulosa",     rarity = "Mythic",    income = 14000,hatch = 540 },
	GalaxyWhale  = { name = "Baleia Galáctica",  rarity = "Mythic",    income = 40000,hatch = 720 },
}

C.SELL_MULT = 30 -- vender um pet rende renda/s x 30

-- Monetização (IDs do Creator Hub; 0 = desativado)
C.GamePasses = { DoubleMoney = 0, FastHatch = 0 }
C.Products = { LockBase = 0 }

C.DATASTORE_NAME = "EggHeist_v1"

function C.SpeedCost(level)
	return math.floor(C.SPEED_BASE_COST * (C.SPEED_COST_MULT ^ level))
end

function C.SpeedValue(level)
	return C.BASE_SPEED + C.SPEED_PER_LEVEL * level
end

function C.PetIncome(id, size)
	return math.floor(C.Eggs[id].income * size + 0.5)
end

function C.Format(n)
	n = n or 0
	local units = { { 1e12, "T" }, { 1e9, "B" }, { 1e6, "M" }, { 1e3, "K" } }
	for _, u in ipairs(units) do
		if n >= u[1] then
			return ("%.1f%s"):format(n / u[1], u[2])
		end
	end
	return tostring(math.floor(n))
end

return C
