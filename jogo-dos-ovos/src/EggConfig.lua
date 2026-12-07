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

-- Esteira: 100 níveis. Nível 1 = +1 por passo, nível 2 = +5 por passo.
C.TREAD_MAX_LEVEL = 100
C.TREAD_STEP_INTERVAL = 0.3  -- segundos entre passos contados
C.TREAD_BELT_SPEED = 10      -- velocidade da lona (o jogador corre no lugar)
C.TREAD_BASE_COST = 100
C.TREAD_COST_MULT = 1.28
C.TreadTiers = {             -- um visual novo a cada 10 níveis
	{ name = "Madeira",   color = Color3.fromRGB(140, 100, 60) },
	{ name = "Ferro",     color = Color3.fromRGB(150, 150, 155) },
	{ name = "Bronze",    color = Color3.fromRGB(205, 127, 50) },
	{ name = "Prata",     color = Color3.fromRGB(210, 215, 225) },
	{ name = "Ouro",      color = Color3.fromRGB(255, 200, 40) },
	{ name = "Esmeralda", color = Color3.fromRGB(40, 200, 110) },
	{ name = "Safira",    color = Color3.fromRGB(50, 110, 255) },
	{ name = "Rubi",      color = Color3.fromRGB(230, 40, 70) },
	{ name = "Diamante",  color = Color3.fromRGB(150, 240, 255) },
	{ name = "Cósmica",   color = Color3.fromRGB(150, 70, 255) },
}

-- Taco
C.BAT_RANGE = 8
C.BAT_COOLDOWN = 1.5

-- Guardião: dorme longe do ninho e leva um tempo para acordar após o roubo
C.GUARD_WAKE_TIME = 1.5

-- Batalha: o guardião tem vida. Derrotado, fica atordoado e o ovo fica livre.
C.GUARD_HIT_INTERVAL = 1.5 -- segundos entre os golpes do guardião
C.GUARD_AGGRO_TIME = 8     -- segundos que ele persegue quem o atacou
C.GUARD_DEFEAT_TIME = 25   -- segundos atordoado após derrotado
C.GuardStats = { -- vida, dano por golpe e recompensa por bioma
	{ hp = 100,   damage = 8,  reward = 100 },
	{ hp = 350,   damage = 12, reward = 1000 },
	{ hp = 1200,  damage = 16, reward = 8000 },
	{ hp = 4000,  damage = 22, reward = 60000 },
	{ hp = 15000, damage = 30, reward = 400000 },
}

-- Armas (só se luta com armas). A primeira é grátis.
C.SWORD_COOLDOWN = 0.5
C.SWORD_RANGE = 10
C.Weapons = {
	{ id = "Wood",    name = "Espada de Madeira",  damage = 10,   price = 0,       color = Color3.fromRGB(170, 120, 70),  material = Enum.Material.Wood },
	{ id = "Stone",   name = "Espada de Pedra",    damage = 35,   price = 500,     color = Color3.fromRGB(130, 130, 130), material = Enum.Material.Slate },
	{ id = "Iron",    name = "Espada de Ferro",    damage = 120,  price = 5000,    color = Color3.fromRGB(200, 205, 215), material = Enum.Material.Metal },
	{ id = "Gold",    name = "Espada de Ouro",     damage = 400,  price = 50000,   color = Color3.fromRGB(255, 200, 40),  material = Enum.Material.Metal },
	{ id = "Diamond", name = "Espada de Diamante", damage = 1500, price = 500000,  color = Color3.fromRGB(120, 230, 255), material = Enum.Material.Glass },
	{ id = "Cosmic",  name = "Espada Cósmica",     damage = 5000, price = 5000000, color = Color3.fromRGB(160, 70, 255),  material = Enum.Material.Neon },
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

-- Biomas, do mais perto ao mais longe. guardSpeed define o desafio.
C.Biomes = {
	{ name = "Prado",    floor = Enum.Material.Grass,  color = Color3.fromRGB(110, 190, 90),  guardSpeed = 14,
	  eggs = { { id = "Chick", w = 60 }, { id = "Bunny", w = 30 }, { id = "Fox", w = 10 } } },
	{ name = "Deserto",  floor = Enum.Material.Sand,   color = Color3.fromRGB(230, 200, 130), guardSpeed = 22,
	  eggs = { { id = "Lizard", w = 60 }, { id = "Camel", w = 30 }, { id = "Scorpion", w = 10 } } },
	{ name = "Gelo",     floor = Enum.Material.Snow,   color = Color3.fromRGB(235, 245, 255), guardSpeed = 30,
	  eggs = { { id = "Seal", w = 60 }, { id = "ArcticFox", w = 30 }, { id = "SnowOwl", w = 10 } } },
	{ name = "Vulcão",   floor = Enum.Material.Basalt, color = Color3.fromRGB(70, 50, 50),    guardSpeed = 38,
	  eggs = { { id = "MagmaTurtle", w = 60 }, { id = "EmberWolf", w = 30 }, { id = "FlameGriffin", w = 10 } } },
	{ name = "Cósmico",  floor = Enum.Material.Slate,  color = Color3.fromRGB(40, 30, 80),    guardSpeed = 48,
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

C.DATASTORE_NAME = "EggHeist_v2"

-- Velocidade de andar a partir do atributo Velocidade
function C.WalkFromSpeed(speed)
	return C.BASE_WALK + 4 * math.log(1 + (speed or 0) / 10, 2)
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
