-- Config (ModuleScript) -> coloque em ReplicatedStorage, com o nome "Config"
-- Todos os números de balanceamento do jogo ficam aqui.
local Config = {}

-- Mapa (em studs)
Config.BASE_LENGTH = 50        -- comprimento da base segura
Config.TRACK_LENGTH = 600      -- comprimento da pista de neve
Config.TRACK_WIDTH = 80        -- largura da pista
Config.GIFTS_PER_ZONE = 8      -- presentes ao mesmo tempo em cada zona
Config.RESPAWN_DELAY = 5       -- segundos para um presente reaparecer

-- Avalanche
Config.AVALANCHE_INTERVAL = 60 -- segundos entre uma avalanche e outra
Config.WARNING_TIME = 10       -- segundos de aviso antes de ela descer
Config.AVALANCHE_SPEED = 40    -- velocidade da onda (studs por segundo)

-- Raridades: uma por zona, da base até o fim da pista
Config.Rarities = {
	{ name = "Comum",    color = Color3.fromRGB(235, 235, 235), income = 1 },
	{ name = "Incomum",  color = Color3.fromRGB(80, 200, 120),  income = 3 },
	{ name = "Raro",     color = Color3.fromRGB(70, 140, 255),  income = 8 },
	{ name = "Épico",    color = Color3.fromRGB(170, 80, 255),  income = 20 },
	{ name = "Lendário", color = Color3.fromRGB(255, 190, 40),  income = 50 },
}
Config.UPGRADE_CHANCE = 0.15   -- chance de um presente nascer 1 raridade acima

-- Melhorias compradas com moedas do jogo
Config.Upgrades = {
	Speed    = { label = "Velocidade", base = 16, perLevel = 2, maxLevel = 15, baseCost = 25, costMult = 1.6 },
	Capacity = { label = "Mochila",    base = 1,  perLevel = 1, maxLevel = 10, baseCost = 40, costMult = 1.8 },
}

function Config.UpgradeCost(kind, level)
	local u = Config.Upgrades[kind]
	return math.floor(u.baseCost * (u.costMult ^ level))
end

function Config.UpgradeValue(kind, level)
	local u = Config.Upgrades[kind]
	return u.base + u.perLevel * level
end

-- Monetização: cole aqui os IDs criados no Creator Hub (0 = desativado)
Config.GamePasses = {
	SpeedBoost = 0,   -- passe: +50% de velocidade
	DoubleCoins = 0,  -- passe: 2x moedas
}
Config.Products = {
	Shield = 0,       -- produto: escudo que salva de 1 avalanche
}
Config.SPEED_BOOST_MULT = 1.5

Config.DATASTORE_NAME = "AvalancheGifts_v1"

return Config
