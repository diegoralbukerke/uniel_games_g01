-- EggConfig (ModuleScript) -> ReplicatedStorage
local C = {}

-- Mapa
C.BIOME_LENGTH = 120
C.TRACK_WIDTH = 180
C.EGG_RESET_INTERVAL = 300   -- segundos entre "reset de todos os ovos"
C.NEST_RESPAWN = 20          -- segundos para o ninho da fase ganhar ovo novo (1 ovo por fase)

-- Bases
C.PLOT_COUNT = 6
C.PEN_SLOTS = 12
C.LOCK_TIME = 60             -- segundos de base trancada
C.LOCK_COOLDOWN = 120

-- Velocidade: um atributo que cresce na esteira. A velocidade de andar sobe devagar
-- (escala logarítmica), assim números grandes continuam controláveis.
C.BASE_WALK = 16
C.SLOW_WALK = 24             -- teto do "modo lento"
C.START_MONEY = 0
C.START_SPEED = 1           -- todo jogador começa no nível 1 de velocidade

-- Esteira: 100 níveis. Nível 1 = +1 por passo, nível 2 = +5 por passo.
C.TREAD_MAX_LEVEL = 100
C.TREAD_STEP_INTERVAL = 0.3  -- segundos entre passos contados
C.TREAD_BELT_SPEED = 10      -- velocidade da lona (o jogador corre no lugar)
C.TREAD_BASE_COST = 100
C.TREAD_COST_MULT = 1.28
C.TreadTiers = {             -- um visual novo a cada 10 níveis
	{ name = "Wood",   color = Color3.fromRGB(140, 100, 60) },
	{ name = "Iron",     color = Color3.fromRGB(150, 150, 155) },
	{ name = "Bronze",    color = Color3.fromRGB(205, 127, 50) },
	{ name = "Silver",     color = Color3.fromRGB(210, 215, 225) },
	{ name = "Gold",      color = Color3.fromRGB(255, 200, 40) },
	{ name = "Emerald", color = Color3.fromRGB(40, 200, 110) },
	{ name = "Sapphire",    color = Color3.fromRGB(50, 110, 255) },
	{ name = "Ruby",      color = Color3.fromRGB(230, 40, 70) },
	{ name = "Diamond",  color = Color3.fromRGB(150, 240, 255) },
	{ name = "Cosmic",   color = Color3.fromRGB(150, 70, 255) },
}

-- Taco
C.BAT_RANGE = 8
C.BAT_COOLDOWN = 1.5

-- Guardião: dorme longe do ninho e leva um tempo para acordar após o roubo
C.GUARD_WAKE_TIME = 0 -- corre atrás na hora em que o ovo é pego
C.GUARD_CATCH_DAMAGE = 30   -- dano quando o guardião alcança quem leva o ovo
C.GUARD_CATCH_PUSH = 130     -- força do arremesso (horizontal)

-- Presentes por tempo de jogo (contados a partir da entrada no servidor) e sequência diária
C.GIFT_TIMES = { 60, 180, 300, 600, 900, 1200, 1800, 2700, 3600 } -- segundos online
C.GIFT_BOOST_TIME = 300   -- duração do boost de esteira (s)
C.STREAK_BONUS = 0.1      -- +10% de ganho na esteira por dia seguido (máx. +100%)
C.STREAK_MAX = 10
-- Recompensa do presente n: dinheiro (múltiplo da renda) ou boost de esteira
function C.Gift(n)
	local boosts = { [2] = 2, [4] = 2, [6] = 3, [8] = 3, [9] = 5 }
	return { boost = boosts[n], money = boosts[n] == nil and (60 + n * 30) or nil, last = n == #C.GIFT_TIMES }
end
C.SWORDS_ENABLED = false     -- nesta versão os guardiões não podem ser derrotados (sem espadas)

-- Batalha: o guardião tem vida. Derrotado, fica atordoado e o ovo fica livre.
C.GUARD_HIT_INTERVAL = 1.5 -- segundos entre os golpes do guardião
C.GUARD_AGGRO_TIME = 8     -- segundos que ele persegue quem o atacou
C.GUARD_DEFEAT_TIME = 25   -- segundos atordoado após derrotado

-- Animações dos guardiões (IDs publicados na Roblox). idle = postura de boxe.
-- Tocadas no cliente (GuardianAnim) para não piscar a pose em T.
C.GuardAnims = {
	Kenzuro = { idle = 81564974143962, walk = 82498610425351, run = 133162440787594, attack = 81564974143962, defeat = 76041876638224 },
	Gorvath = { idle = 98628322841151, run = 85611359837780 },
	Torgash = { idle = 113367880434634, run = 100743839311497 },
	Yukari = { idle = 109973716373268, run = 139527668321710 },
}
C.GuardStats = { -- vida, dano por golpe e recompensa por fase
	{ hp = 100,      damage = 8,  reward = 100 },
	{ hp = 350,      damage = 10, reward = 1000 },
	{ hp = 1200,     damage = 12, reward = 3000 },
	{ hp = 4000,     damage = 14, reward = 10000 },
	{ hp = 13000,    damage = 16, reward = 30000 },
	{ hp = 45000,    damage = 19, reward = 100000 },
	{ hp = 150000,   damage = 22, reward = 300000 },
	{ hp = 500000,   damage = 25, reward = 1000000 },
	{ hp = 1700000,  damage = 28, reward = 3000000 },
	{ hp = 6000000,  damage = 32, reward = 10000000 },
	{ hp = 20000000, damage = 36, reward = 30000000 },
}

-- Armas (só se luta com armas). A primeira é grátis.
C.SWORD_COOLDOWN = 0.5
C.SWORD_RANGE = 10
C.Weapons = { -- uma espada para cada fase (mata o chefe da fase em ~10 golpes)
	{ id = "Wood",     name = "Wooden Sword",   damage = 10,      price = 0,         color = Color3.fromRGB(170, 120, 70),  material = Enum.Material.Wood },
	{ id = "Stone",    name = "Stone Sword",     damage = 35,      price = 500,       color = Color3.fromRGB(130, 130, 130), material = Enum.Material.Slate },
	{ id = "Bronze",   name = "Bronze Sword",    damage = 120,     price = 3000,      color = Color3.fromRGB(205, 127, 50),  material = Enum.Material.Metal },
	{ id = "Iron",     name = "Iron Sword",     damage = 400,     price = 15000,     color = Color3.fromRGB(200, 205, 215), material = Enum.Material.Metal },
	{ id = "Silver",   name = "Silver Sword",     damage = 1300,    price = 60000,     color = Color3.fromRGB(230, 235, 245), material = Enum.Material.Metal },
	{ id = "Gold",     name = "Golden Sword",      damage = 4500,    price = 250000,    color = Color3.fromRGB(255, 200, 40),  material = Enum.Material.Metal },
	{ id = "Emerald",  name = "Emerald Sword", damage = 15000,   price = 1000000,   color = Color3.fromRGB(40, 200, 110),  material = Enum.Material.Glass },
	{ id = "Ruby",     name = "Ruby Sword",      damage = 50000,   price = 4000000,   color = Color3.fromRGB(230, 40, 70),   material = Enum.Material.Glass },
	{ id = "Diamond",  name = "Diamond Sword",  damage = 170000,  price = 15000000,  color = Color3.fromRGB(120, 230, 255), material = Enum.Material.Glass },
	{ id = "Celestial",name = "Celestial Sword",    damage = 600000,  price = 60000000,  color = Color3.fromRGB(255, 245, 200), material = Enum.Material.Neon },
	{ id = "Cosmic",   name = "Cosmic Sword",      damage = 2000000, price = 250000000, color = Color3.fromRGB(160, 70, 255),  material = Enum.Material.Neon },
}
function C.Weapon(id)
	for _, w in ipairs(C.Weapons) do
		if w.id == id then
			return w
		end
	end
	return nil
end

C.Rarities = {
	Common    = Color3.fromRGB(220, 220, 220),
	Uncommon  = Color3.fromRGB(90, 210, 110),
	Rare      = Color3.fromRGB(70, 150, 255),
	Epic      = Color3.fromRGB(175, 90, 255),
	Legendary = Color3.fromRGB(255, 190, 40),
	Mythic    = Color3.fromRGB(255, 70, 120),
}

-- Biomas, do mais perto ao mais longe. guardLevel = velocidade do guardião na mesma escala do
-- jogador (precisa de guardLevel+1 para fugir). Calibrado por simulação (sim/guardioes.py) com 5 fases
-- ativas: ~15 s, 20 min, 75 min, 200 min e 480 min (8 h) até o último guardião.
-- guardSpeed só é usado se guardLevel faltar.
C.Biomes = {
	{ name = "Meadow",      floor = Enum.Material.Grass,   color = Color3.fromRGB(110, 190, 90),  guardSpeed = 14, guardLevel = 50,
	  eggs = { { id = "Chick", w = 60 }, { id = "Bunny", w = 30 }, { id = "Fox", w = 10 } } },
	{ name = "Desert",    floor = Enum.Material.Sand,    color = Color3.fromRGB(230, 200, 130), guardSpeed = 20, guardLevel = 110000,
	  eggs = { { id = "Lizard", w = 60 }, { id = "Camel", w = 30 }, { id = "Scorpion", w = 10 } } },
	{ name = "Jungle",      floor = Enum.Material.Grass,   color = Color3.fromRGB(40, 120, 45),   guardSpeed = 26, guardLevel = 2300000,
	  eggs = { { id = "Parrot", w = 60 }, { id = "Monkey", w = 30 }, { id = "Jaguar", w = 10 } } },
	{ name = "Swamp",    floor = Enum.Material.Mud,     color = Color3.fromRGB(90, 85, 50),    guardSpeed = 32, guardLevel = 20000000,
	  eggs = { { id = "Frog", w = 60 }, { id = "Croc", w = 30 }, { id = "SwampSerpent", w = 10 } } },
	{ name = "Ice",       floor = Enum.Material.Snow,    color = Color3.fromRGB(235, 245, 255), guardSpeed = 38, guardLevel = 150000000,
	  eggs = { { id = "Seal", w = 60 }, { id = "ArcticFox", w = 30 }, { id = "SnowOwl", w = 10 } } },
	{ name = "Crystal",    floor = Enum.Material.Glacier, color = Color3.fromRGB(175, 130, 235), guardSpeed = 44, guardLevel = 4500000,
	  eggs = { { id = "CrystalBat", w = 60 }, { id = "CrystalGolem", w = 30 }, { id = "PrismFox", w = 10 } } },
	{ name = "Volcano",     floor = Enum.Material.Basalt,  color = Color3.fromRGB(70, 50, 50),    guardSpeed = 50, guardLevel = 18000000,
	  eggs = { { id = "MagmaTurtle", w = 60 }, { id = "EmberWolf", w = 30 }, { id = "FlameGriffin", w = 10 } } },
	{ name = "Storm", floor = Enum.Material.Slate,   color = Color3.fromRGB(85, 90, 115),   guardSpeed = 57, guardLevel = 60000000,
	  eggs = { { id = "ThunderBird", w = 60 }, { id = "ShockTiger", w = 30 }, { id = "StormDragon", w = 10 } } },
	{ name = "Abyss",     floor = Enum.Material.Basalt,  color = Color3.fromRGB(25, 20, 40),    guardSpeed = 64, guardLevel = 200000000,
	  eggs = { { id = "ShadowSquid", w = 60 }, { id = "VoidSpider", w = 30 }, { id = "Leviathan", w = 10 } } },
	{ name = "Celestial",  floor = Enum.Material.Marble,  color = Color3.fromRGB(255, 240, 200), guardSpeed = 72, guardLevel = 780000000,
	  eggs = { { id = "Pegasus", w = 60 }, { id = "Unicorn", w = 30 }, { id = "Phoenix", w = 10 } } },
	{ name = "Cosmic",    floor = Enum.Material.Slate,   color = Color3.fromRGB(40, 30, 80),    guardSpeed = 80, guardLevel = 4900000000,
	  eggs = { { id = "StarJelly", w = 60 }, { id = "NebulaCat", w = 32 }, { id = "GalaxyWhale", w = 8 } } },
}

-- Tipos de ovo/pet: renda por segundo e tempo para chocar
-- Fases ativas = guardiões com modelo pronto (12/12/2026: Kenzuro, Gorvath, Yukari, Torgash, Zaryon).
-- As fases seguintes ficam na lista para quando os próximos guardiões ficarem prontos.
C.ACTIVE_BIOMES = 5
while #C.Biomes > C.ACTIVE_BIOMES do
	table.remove(C.Biomes)
end

-- Tamanho dos guardiões: cresce a cada fase até o último ter ~5 m (1 stud ≈ 0,28 m)
C.GUARD_MIN_HEIGHT = 8   -- fase 1 ≈ 2,2 m
C.GUARD_MAX_HEIGHT = 18  -- última fase ≈ 5 m
function C.GuardHeight(b)
	local n = math.max(1, C.ACTIVE_BIOMES - 1)
	return C.GUARD_MIN_HEIGHT * (C.GUARD_MAX_HEIGHT / C.GUARD_MIN_HEIGHT) ^ ((b - 1) / n)
end

C.Eggs = {
	Chick        = { name = "Chick",             rarity = "Common",    income = 2,       hatch = 15 },
	Bunny        = { name = "Bunny",               rarity = "Uncommon",  income = 5,       hatch = 30 },
	Fox          = { name = "Fox",               rarity = "Rare",      income = 12,      hatch = 60 },
	Lizard       = { name = "Lizard",              rarity = "Uncommon",  income = 18,      hatch = 45 },
	Camel        = { name = "Camel",               rarity = "Rare",      income = 40,      hatch = 90 },
	Scorpion     = { name = "Scorpion",            rarity = "Epic",      income = 90,      hatch = 150 },
	Parrot       = { name = "Parrot",             rarity = "Uncommon",  income = 60,      hatch = 75 },
	Monkey       = { name = "Monkey",               rarity = "Rare",      income = 140,     hatch = 120 },
	Jaguar       = { name = "Jaguar",                 rarity = "Epic",      income = 320,     hatch = 200 },
	Frog         = { name = "Frog",                 rarity = "Rare",      income = 200,     hatch = 100 },
	Croc         = { name = "Crocodile",            rarity = "Epic",      income = 450,     hatch = 180 },
	SwampSerpent = { name = "Swamp Serpent",  rarity = "Legendary", income = 1000,    hatch = 280 },
	Seal         = { name = "Seal",                 rarity = "Rare",      income = 600,     hatch = 130 },
	ArcticFox    = { name = "Arctic Fox",     rarity = "Epic",      income = 1400,    hatch = 220 },
	SnowOwl      = { name = "Snowy Owl",     rarity = "Legendary", income = 3200,    hatch = 320 },
	CrystalBat   = { name = "Crystal Bat",   rarity = "Rare",      income = 2000,    hatch = 160 },
	CrystalGolem = { name = "Crystal Golem",     rarity = "Epic",      income = 4500,    hatch = 260 },
	PrismFox     = { name = "Prism Fox",        rarity = "Legendary", income = 10000,   hatch = 360 },
	MagmaTurtle  = { name = "Magma Turtle",   rarity = "Epic",      income = 6000,    hatch = 240 },
	EmberWolf    = { name = "Ember Wolf",        rarity = "Legendary", income = 14000,   hatch = 360 },
	FlameGriffin = { name = "Fire Griffin",        rarity = "Mythic",    income = 32000,   hatch = 480 },
	ThunderBird  = { name = "Thunderbird",       rarity = "Epic",      income = 20000,   hatch = 280 },
	ShockTiger   = { name = "Shock Tiger",       rarity = "Legendary", income = 45000,   hatch = 400 },
	StormDragon  = { name = "Storm Dragon", rarity = "Mythic",    income = 100000,  hatch = 540 },
	ShadowSquid  = { name = "Shadow Squid",         rarity = "Epic",      income = 60000,   hatch = 320 },
	VoidSpider   = { name = "Void Spider",      rarity = "Legendary", income = 140000,  hatch = 440 },
	Leviathan    = { name = "Abyss Leviathan",    rarity = "Mythic",    income = 320000,  hatch = 600 },
	Pegasus      = { name = "Pegasus",               rarity = "Legendary", income = 200000,  hatch = 380 },
	Unicorn      = { name = "Unicorn",            rarity = "Legendary", income = 450000,  hatch = 500 },
	Phoenix      = { name = "Celestial Phoenix",      rarity = "Mythic",    income = 1000000, hatch = 660 },
	StarJelly    = { name = "Star Jelly",    rarity = "Legendary", income = 600000,  hatch = 420 },
	NebulaCat    = { name = "Nebula Cat",        rarity = "Mythic",    income = 1400000, hatch = 600 },
	GalaxyWhale  = { name = "Galaxy Whale",     rarity = "Mythic",    income = 4000000, hatch = 780 },
}

C.SELL_MULT = 30 -- vender um pet rende renda/s x 30

-- Monetização (IDs do Creator Hub; 0 = desativado)
C.GamePasses = { DoubleMoney = 0, FastHatch = 0 }
C.Products = { LockBase = 0 }

C.DATASTORE_NAME = "EggHeist_v2"

-- Velocidade de andar a partir do atributo Velocidade
function C.WalkFromSpeed(speed)
	return C.BASE_WALK + 4 * math.log(1 + (speed or 0) / 10, 2)
end

-- Velocidade de andar do guardião: usa o nível (mesma escala do jogador) quando definido
function C.GuardWalk(biome)
	if biome.guardLevel then
		return C.WalkFromSpeed(biome.guardLevel)
	end
	return biome.guardSpeed
end

-- Velocidade (atributo) recomendada para escapar de um guardião
function C.RecommendedSpeed(guardSpeed)
	local walk = guardSpeed + 6
	return math.max(0, math.floor(10 * (2 ^ ((walk - C.BASE_WALK) / 4) - 1)))
end

-- Ganho por passo de cada nível da esteira
function C.TreadGain(level)
	if level <= 1 then
		return 1
	end
	return math.floor(5 * (1.15 ^ (level - 2)))
end

-- Preço para subir do nível atual para o próximo
function C.TreadCost(level)
	return math.floor(C.TREAD_BASE_COST * (C.TREAD_COST_MULT ^ (level - 1)))
end

function C.TreadTier(level)
	return C.TreadTiers[math.clamp(math.ceil(level / 10), 1, #C.TreadTiers)]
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
