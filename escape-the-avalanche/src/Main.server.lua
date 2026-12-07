-- Main (Script) -> coloque em ServerScriptService
-- Constrói o mapa, controla presentes, avalanche, economia, salvamento e compras.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local rng = Random.new()
local okStore, store = pcall(function() return DataStoreService:GetDataStore(Config.DATASTORE_NAME) end)
if not okStore then store = nil end

local BASE = Config.BASE_LENGTH
local LEN = Config.TRACK_LENGTH
local WIDTH = Config.TRACK_WIDTH
local ZONES = #Config.Rarities
local ZONE_LEN = LEN / ZONES

---------------------------------------------------------------- Remotes
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

local BuyUpgrade = Instance.new("RemoteFunction")
BuyUpgrade.Name = "BuyUpgrade"
BuyUpgrade.Parent = remotes

local StateEvent = Instance.new("RemoteEvent")
StateEvent.Name = "State"
StateEvent.Parent = remotes

local Notify = Instance.new("RemoteEvent")
Notify.Name = "Notify"
Notify.Parent = remotes

---------------------------------------------------------------- Mapa
for _, name in ipairs({ "Baseplate", "SpawnLocation" }) do
	local old = workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end

Lighting.ClockTime = 15
Lighting.Ambient = Color3.fromRGB(150, 170, 200)
Lighting.OutdoorAmbient = Color3.fromRGB(170, 190, 220)

local map = Instance.new("Folder")
map.Name = "Map"
map.Parent = workspace

local function makePart(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	local parent = props.Parent or map
	props.Parent = nil
	if props.Shape then
		p.Shape = props.Shape
		props.Shape = nil
	end
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = parent
	return p
end

local function addLabel(part, text, color, width, height, offsetY)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.new(width, 0, height, 0)
	gui.StudsOffset = Vector3.new(0, offsetY or 0, 0)
	gui.MaxDistance = 250
	gui.Parent = part
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBlack
	l.TextScaled = true
	l.TextColor3 = color
	l.TextStrokeTransparency = 0
	l.Text = text
	l.Parent = gui
	return gui
end

-- Base segura (topo do chão em y = 1)
makePart({
	Name = "Base",
	Size = Vector3.new(BASE, 2, WIDTH),
	Position = Vector3.new(BASE / 2, 0, 0),
	Material = Enum.Material.WoodPlanks,
	Color = Color3.fromRGB(150, 105, 70),
})

local spawnPad = Instance.new("SpawnLocation")
spawnPad.Anchored = true
spawnPad.Size = Vector3.new(12, 1, 12)
spawnPad.CFrame = CFrame.new(15, 1.5, 0) * CFrame.Angles(0, -math.pi / 2, 0)
spawnPad.Neutral = true
spawnPad.Duration = 0
spawnPad.Material = Enum.Material.Neon
spawnPad.Color = Color3.fromRGB(120, 200, 255)
spawnPad.Parent = map

local baseSign = makePart({
	Name = "BaseSign",
	Size = Vector3.new(1, 1, 1),
	Position = Vector3.new(BASE / 2, 14, 0),
	Transparency = 1,
	CanCollide = false,
})
addLabel(baseSign, "🏠 BASE SEGURA", Color3.fromRGB(255, 255, 255), 30, 6)

-- Pista de neve
makePart({
	Name = "Track",
	Size = Vector3.new(LEN, 2, WIDTH),
	Position = Vector3.new(BASE + LEN / 2, 0, 0),
	Material = Enum.Material.Snow,
	Color = Color3.fromRGB(245, 250, 255),
})

-- Paredes de gelo
for _, side in ipairs({ -1, 1 }) do
	makePart({
		Name = "SideWall",
		Size = Vector3.new(BASE + LEN, 30, 2),
		Position = Vector3.new((BASE + LEN) / 2, 15, side * (WIDTH / 2 + 1)),
		Material = Enum.Material.Ice,
		Color = Color3.fromRGB(180, 220, 255),
		Transparency = 0.4,
	})
end
for _, x in ipairs({ -1, BASE + LEN + 1 }) do
	makePart({
		Name = "EndWall",
		Size = Vector3.new(2, 30, WIDTH),
		Position = Vector3.new(x, 15, 0),
		Material = Enum.Material.Ice,
		Color = Color3.fromRGB(180, 220, 255),
		Transparency = 0.4,
	})
end

local function zoneStartX(i)
	return BASE + (i - 1) * ZONE_LEN
end

-- Zonas, placas e obstáculos (a parte "obby" da pista)
for i, r in ipairs(Config.Rarities) do
	local x0 = zoneStartX(i)
	makePart({
		Name = "ZoneLine" .. i,
		Size = Vector3.new(1, 0.2, WIDTH),
		Position = Vector3.new(x0 + 0.5, 1.1, 0),
		Material = Enum.Material.Neon,
		Color = r.color,
		CanCollide = false,
	})
	local sign = makePart({
		Name = "ZoneSign" .. i,
		Size = Vector3.new(1, 1, 1),
		Position = Vector3.new(x0 + ZONE_LEN / 2, 18, 0),
		Transparency = 1,
		CanCollide = false,
	})
	addLabel(sign, "ZONA " .. string.upper(r.name), r.color, 30, 6)

	-- Barreiras de gelo para pular (a partir da zona 2, mais em zonas distantes)
	if i > 1 then
		for _ = 1, 2 + i do
			local w = rng:NextNumber(12, 28)
			makePart({
				Name = "Barrier",
				Size = Vector3.new(2, 3, w),
				Position = Vector3.new(
					rng:NextNumber(x0 + 8, x0 + ZONE_LEN - 8),
					2.5,
					rng:NextNumber(-WIDTH / 2 + w / 2, WIDTH / 2 - w / 2)
				),
				Material = Enum.Material.Ice,
				Color = Color3.fromRGB(160, 210, 255),
			})
		end
	end

	-- Pinheiros
	for _ = 1, 3 do
		local tx = rng:NextNumber(x0 + 5, x0 + ZONE_LEN - 5)
		local tz = rng:NextNumber(-WIDTH / 2 + 5, WIDTH / 2 - 5)
		makePart({
			Name = "Trunk",
			Shape = Enum.PartType.Cylinder,
			Size = Vector3.new(10, 2, 2),
			CFrame = CFrame.new(tx, 6, tz) * CFrame.Angles(0, 0, math.rad(90)),
			Material = Enum.Material.Wood,
			Color = Color3.fromRGB(100, 70, 45),
		})
		makePart({
			Name = "Leaves",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(9, 9, 9),
			Position = Vector3.new(tx, 13, tz),
			Material = Enum.Material.Grass,
			Color = Color3.fromRGB(40, 110, 60),
		})
	end
end

---------------------------------------------------------------- Jogadores
local session = {} -- [Player] = { data, carried, ... }
local DEFAULT = { Coins = 0, Income = 0, SpeedLvl = 0, CapLvl = 0, Shields = 0, Gifts = 0, Best = 0 }

local function capacity(s)
	return Config.UpgradeValue("Capacity", s.data.CapLvl)
end

local function coinMult(s)
	return s.passCoins and 2 or 1
end

local function notify(plr, msg)
	Notify:FireClient(plr, msg)
end

local function applySpeed(plr)
	local s = session[plr]
	if not s then
		return
	end
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		local speed = Config.UpgradeValue("Speed", s.data.SpeedLvl)
		if s.passSpeed then
			speed *= Config.SPEED_BOOST_MULT
		end
		hum.WalkSpeed = speed
	end
end

local function refresh(plr)
	local s = session[plr]
	if not s then
		return
	end
	local d = s.data
	local income = d.Income * coinMult(s)
	s.coinsValue.Value = math.floor(d.Coins)
	s.incomeValue.Value = income
	plr:SetAttribute("Coins", math.floor(d.Coins))
	plr:SetAttribute("Income", income)
	plr:SetAttribute("SpeedLvl", d.SpeedLvl)
	plr:SetAttribute("CapLvl", d.CapLvl)
	plr:SetAttribute("Shields", d.Shields)
	plr:SetAttribute("Carried", #s.carried)
	plr:SetAttribute("Capacity", capacity(s))
end

---------------------------------------------------------------- Presentes
local giftsFolder = Instance.new("Folder")
giftsFolder.Name = "Gifts"
giftsFolder.Parent = workspace

local spawnGift -- declarado antes para o respawn

local function onGiftTouched(gift, hit)
	if gift:GetAttribute("Taken") then
		return
	end
	local char = hit:FindFirstAncestorOfClass("Model")
	local plr = char and Players:GetPlayerFromCharacter(char)
	if not plr then
		return
	end
	local s = session[plr]
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not s or not hum or hum.Health <= 0 then
		return
	end
	if #s.carried >= capacity(s) then
		if os.clock() - s.lastFull > 3 then
			s.lastFull = os.clock()
			notify(plr, "🎒 Mochila cheia! Volte para a base.")
		end
		return
	end
	gift:SetAttribute("Taken", true)
	local zone = gift:GetAttribute("Zone")
	table.insert(s.carried, gift:GetAttribute("Rarity"))
	gift:Destroy()
	refresh(plr)
	task.delay(Config.RESPAWN_DELAY, spawnGift, zone)
end

spawnGift = function(zone)
	local rarity = zone
	if zone < ZONES and rng:NextNumber() < Config.UPGRADE_CHANCE then
		rarity = zone + 1
	end
	local r = Config.Rarities[rarity]
	local x0 = zoneStartX(zone)
	local pos = Vector3.new(
		rng:NextNumber(x0 + 4, x0 + ZONE_LEN - 4),
		2.5,
		rng:NextNumber(-WIDTH / 2 + 5, WIDTH / 2 - 5)
	)
	local gift = makePart({
		Name = "Gift",
		Size = Vector3.new(3, 3, 3),
		Position = pos,
		Color = r.color,
		Material = rarity >= 4 and Enum.Material.Neon or Enum.Material.SmoothPlastic,
		CanCollide = false,
		Parent = giftsFolder,
	})
	gift:SetAttribute("Rarity", rarity)
	gift:SetAttribute("Zone", zone)

	-- Fita do presente (decorativa)
	for _, size in ipairs({ Vector3.new(3.2, 3.2, 0.6), Vector3.new(0.6, 3.2, 3.2) }) do
		makePart({
			Name = "Ribbon",
			Size = size,
			Position = pos,
			Color = Color3.fromRGB(220, 40, 40),
			CanCollide = false,
			CanTouch = false,
			Parent = gift,
		})
	end
	if rarity >= 3 then
		addLabel(gift, r.name, r.color, 6, 1.5, 3)
	end

	gift.Touched:Connect(function(hit)
		onGiftTouched(gift, hit)
	end)
end

for zone = 1, ZONES do
	for _ = 1, Config.GIFTS_PER_ZONE do
		spawnGift(zone)
	end
end

local function deposit(plr, s)
	if #s.carried == 0 then
		return
	end
	local gained = 0
	for _, rarity in ipairs(s.carried) do
		gained += Config.Rarities[rarity].income
		s.data.Gifts += 1
		if rarity > s.data.Best then
			s.data.Best = rarity
		end
	end
	s.data.Income += gained
	s.carried = {}
	refresh(plr)
	notify(plr, ("🎁 Presentes guardados! +%d moedas/s"):format(gained * coinMult(s)))
end

---------------------------------------------------------------- Salvamento
local function loadData(plr)
	local ok, result = pcall(function()
		return store:GetAsync("p_" .. plr.UserId)
	end)
	local data = (ok and type(result) == "table") and result or {}
	for k, v in pairs(DEFAULT) do
		if data[k] == nil then
			data[k] = v
		end
	end
	if not ok then
		warn("Não foi possível carregar os dados (no Studio, ative o acesso às APIs):", result)
	end
	return data, ok
end

local function saveData(plr)
	local s = session[plr]
	if not s or not s.loaded then
		return
	end
	local ok, err = pcall(function()
		store:SetAsync("p_" .. plr.UserId, s.data)
	end)
	if not ok then
		warn("Falha ao salvar", plr.Name, err)
	end
end

local function ownsPass(plr, id)
	if id == 0 then
		return false
	end
	local ok, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(plr.UserId, id)
	end)
	return ok and owns
end

local function onPlayerAdded(plr)
	local data, loaded = loadData(plr)

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local coinsValue = Instance.new("IntValue")
	coinsValue.Name = "Moedas"
	coinsValue.Parent = ls
	local incomeValue = Instance.new("IntValue")
	incomeValue.Name = "Renda/s"
	incomeValue.Parent = ls
	ls.Parent = plr

	local s = {
		data = data,
		loaded = loaded,
		carried = {},
		lastFull = 0,
		hitWave = 0,
		coinsValue = coinsValue,
		incomeValue = incomeValue,
		passSpeed = ownsPass(plr, Config.GamePasses.SpeedBoost),
		passCoins = ownsPass(plr, Config.GamePasses.DoubleCoins),
	}
	session[plr] = s
	refresh(plr)

	local function onCharacter(char)
		s.carried = {}
		local hum = char:WaitForChild("Humanoid")
		applySpeed(plr)
		refresh(plr)
		hum.Died:Connect(function()
			if #s.carried > 0 then
				notify(plr, "❄️ Você perdeu os presentes que carregava!")
			end
			s.carried = {}
			refresh(plr)
		end)
	end
	plr.CharacterAdded:Connect(onCharacter)
	if plr.Character then
		task.spawn(onCharacter, plr.Character)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, p)
end

Players.PlayerRemoving:Connect(function(plr)
	saveData(plr)
	session[plr] = nil
end)

game:BindToClose(function()
	for plr in pairs(session) do
		saveData(plr)
	end
end)

-- Salvamento automático a cada 60 s
task.spawn(function()
	while true do
		task.wait(60)
		for plr in pairs(session) do
			task.spawn(saveData, plr)
		end
	end
end)

-- Renda passiva: a base paga moedas por segundo
task.spawn(function()
	while true do
		task.wait(1)
		for plr, s in pairs(session) do
			s.data.Coins += s.data.Income * coinMult(s)
			refresh(plr)
		end
	end
end)

-- Ao entrar na base, os presentes carregados são guardados
task.spawn(function()
	while true do
		task.wait(0.2)
		for plr, s in pairs(session) do
			local char = plr.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if root and hum and hum.Health > 0 and root.Position.X < BASE then
				deposit(plr, s)
			end
		end
	end
end)

---------------------------------------------------------------- Avalanche
local waveId = 0

local function runAvalanche()
	waveId += 1
	local x = BASE + LEN
	local wall = makePart({
		Name = "Avalanche",
		Size = Vector3.new(10, 40, WIDTH),
		Position = Vector3.new(x, 20, 0),
		Material = Enum.Material.Snow,
		Color = Color3.fromRGB(255, 255, 255),
		CanCollide = false,
	})
	while x > BASE + 5 do
		local dt = RunService.Heartbeat:Wait()
		x -= Config.AVALANCHE_SPEED * dt
		wall.Position = Vector3.new(x, 20, 0)
		for plr, s in pairs(session) do
			if s.hitWave ~= waveId then
				local char = plr.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if root and hum and hum.Health > 0 and root.Position.X >= BASE and root.Position.X >= x - 5 then
					s.hitWave = waveId
					if s.data.Shields > 0 then
						s.data.Shields -= 1
						refresh(plr)
						notify(plr, "🛡️ Escudo usado! Você sobreviveu à avalanche.")
					else
						hum.Health = 0
					end
				end
			end
		end
	end
	wall:Destroy()
end

task.spawn(function()
	while true do
		for t = Config.AVALANCHE_INTERVAL - Config.WARNING_TIME, 1, -1 do
			StateEvent:FireAllClients("calm", t)
			task.wait(1)
		end
		for t = Config.WARNING_TIME, 1, -1 do
			StateEvent:FireAllClients("warning", t)
			task.wait(1)
		end
		StateEvent:FireAllClients("avalanche", 0)
		runAvalanche()
	end
end)

---------------------------------------------------------------- Melhorias e compras
BuyUpgrade.OnServerInvoke = function(plr, kind)
	local s = session[plr]
	local u = type(kind) == "string" and Config.Upgrades[kind]
	if not s or not u then
		return false, "Opção inválida"
	end
	local field = kind == "Speed" and "SpeedLvl" or "CapLvl"
	local level = s.data[field]
	if level >= u.maxLevel then
		return false, "Nível máximo!"
	end
	local cost = Config.UpgradeCost(kind, level)
	if s.data.Coins < cost then
		return false, "Moedas insuficientes"
	end
	s.data.Coins -= cost
	s.data[field] = level + 1
	applySpeed(plr)
	refresh(plr)
	return true, ("%s nível %d!"):format(u.label, level + 1)
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(plr, passId, purchased)
	local s = session[plr]
	if not purchased or not s then
		return
	end
	if passId == Config.GamePasses.SpeedBoost then
		s.passSpeed = true
		applySpeed(plr)
	elseif passId == Config.GamePasses.DoubleCoins then
		s.passCoins = true
	end
	refresh(plr)
	notify(plr, "✅ Obrigado pela compra!")
end)

MarketplaceService.ProcessReceipt = function(info)
	local plr = Players:GetPlayerByUserId(info.PlayerId)
	local s = plr and session[plr]
	if not s then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if info.ProductId == Config.Products.Shield then
		s.data.Shields += 1
		refresh(plr)
		saveData(plr)
		notify(plr, "🛡️ Escudo adicionado!")
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
