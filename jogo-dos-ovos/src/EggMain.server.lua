-- EggMain (Script) -> ServerScriptService
-- Mapa, biomas, guardiões, ovos, bases, chocar, taco, roubo, reset, salvamento.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local C = require(ReplicatedStorage:WaitForChild("EggConfig"))
local rng = Random.new()
local okStore, store = pcall(function()
	return DataStoreService:GetDataStore(C.DATASTORE_NAME)
end)
if not okStore then
	store = nil
end

local BL = C.BIOME_LENGTH
local W = C.TRACK_WIDTH
local NB = #C.Biomes
local PLOT_X = -55
local PLOT_SX, PLOT_SZ = 70, 26

local function now()
	return workspace:GetServerTimeNow()
end

---------------------------------------------------------------- Remotes
local remotes = Instance.new("Folder")
remotes.Name = "EggRemotes"
remotes.Parent = ReplicatedStorage
local function remote(class, name)
	local r = Instance.new(class)
	r.Name = name
	r.Parent = remotes
	return r
end
local UpgradeTread = remote("RemoteFunction", "UpgradeTread")
local TreadStep = remote("RemoteEvent", "TreadStep")
local SetSlow = remote("RemoteEvent", "SetSlow")
local LockBase = remote("RemoteFunction", "LockBase")
local Notify = remote("RemoteEvent", "Notify")
local StateEvent = remote("RemoteEvent", "State")
local BuyWeapon = remote("RemoteFunction", "BuyWeapon")
local EquipWeapon = remote("RemoteFunction", "EquipWeapon")

---------------------------------------------------------------- Helpers
for _, name in ipairs({ "Baseplate", "SpawnLocation" }) do
	local old = workspace:FindFirstChild(name)
	if old then
		old:Destroy()
	end
end
Lighting.ClockTime = 14

local map = Instance.new("Folder")
map.Name = "Map"
map.Parent = workspace
local eggsFolder = Instance.new("Folder")
eggsFolder.Name = "Eggs"
eggsFolder.Parent = workspace
local penFolder = Instance.new("Folder")
penFolder.Name = "PenItems"
penFolder.Parent = workspace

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

local function addLabel(part, text, color, w, h, offY, maxDist)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.new(w, 0, h, 0)
	gui.StudsOffset = Vector3.new(0, offY or 0, 0)
	gui.MaxDistance = maxDist or 150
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
	return l
end

local function fmtTime(sec)
	sec = math.max(0, math.floor(sec))
	return ("%d:%02d"):format(sec // 60, sec % 60)
end

---------------------------------------------------------------- Mapa
-- Área das bases
makePart({
	Name = "BaseArea",
	Size = Vector3.new(100, 2, W),
	Position = Vector3.new(-50, 0, 0),
	Material = Enum.Material.Concrete,
	Color = Color3.fromRGB(180, 180, 175),
})

local spawnPad = Instance.new("SpawnLocation")
spawnPad.Anchored = true
spawnPad.Size = Vector3.new(8, 1, 8)
spawnPad.CFrame = CFrame.new(-10, 1.5, 0) * CFrame.Angles(0, -math.pi / 2, 0)
spawnPad.Neutral = true
spawnPad.Duration = 0
spawnPad.Transparency = 0.5
spawnPad.Parent = map

-- Paredes
local totalLen = NB * BL + 100
for _, side in ipairs({ -1, 1 }) do
	makePart({
		Name = "SideWall",
		Size = Vector3.new(totalLen, 30, 2),
		Position = Vector3.new(totalLen / 2 - 100, 15, side * (W / 2 + 1)),
		Transparency = 0.6,
		Color = Color3.fromRGB(150, 200, 255),
	})
end
for _, x in ipairs({ -101, NB * BL + 1 }) do
	makePart({
		Name = "EndWall",
		Size = Vector3.new(2, 30, W),
		Position = Vector3.new(x, 15, 0),
		Transparency = 0.6,
		Color = Color3.fromRGB(150, 200, 255),
	})
end

-- Bases dos jogadores
local plots = {}
for i = 1, C.PLOT_COUNT do
	local z = -75 + (i - 1) * 30
	makePart({
		Name = "Plot" .. i,
		Size = Vector3.new(PLOT_SX, 0.4, PLOT_SZ),
		Position = Vector3.new(PLOT_X, 1.2, z),
		Material = Enum.Material.WoodPlanks,
		Color = Color3.fromRGB(160, 120, 80),
	})
	local signPart = makePart({
		Name = "PlotSign" .. i,
		Size = Vector3.new(1, 1, 1),
		Position = Vector3.new(PLOT_X - 30, 10, z),
		Transparency = 1,
		CanCollide = false,
	})
	local signLabel = addLabel(signPart, "Base livre", Color3.new(1, 1, 1), 18, 3, 0, 250)
	local barrier = makePart({
		Name = "Lock" .. i,
		Size = Vector3.new(PLOT_SX, 12, PLOT_SZ),
		Position = Vector3.new(PLOT_X, 7.4, z),
		Material = Enum.Material.ForceField,
		Color = Color3.fromRGB(255, 60, 60),
		Transparency = 1,
		CanCollide = false,
		CanTouch = false,
		CanQuery = false,
	})
	local slots = {}
	for row = 1, 2 do
		for col = 1, 6 do
			local p = Vector3.new(PLOT_X - 27.5 + (col - 1) * 11, 1.5, z + (row == 1 and -6 or 6))
			table.insert(slots, p)
			makePart({
				Name = "Pad",
				Size = Vector3.new(6, 0.2, 6),
				Position = p,
				Color = Color3.fromRGB(120, 85, 55),
				CanCollide = false,
			})
		end
	end
	-- Esteira de academia (no corredor em frente à base): a lona empurra para trás e o jogador corre no lugar
	local tz = z + 8
	local belt = makePart({
		Name = "Belt" .. i,
		Size = Vector3.new(10, 0.6, 4),
		Position = Vector3.new(-10, 1.3, tz),
		Material = Enum.Material.Neon,
		Color = Color3.fromRGB(30, 30, 35),
	})
	belt.AssemblyLinearVelocity = Vector3.new(-C.TREAD_BELT_SPEED, 0, 0)
	local frameParts = {}
	for _, side in ipairs({ -1, 1 }) do
		table.insert(frameParts, makePart({
			Name = "TreadRail",
			Size = Vector3.new(10, 3, 0.6),
			Position = Vector3.new(-10, 2.5, tz + side * 2.3),
			Color = C.TreadTiers[1].color,
			Material = Enum.Material.Metal,
		}))
	end
	local console = makePart({
		Name = "TreadConsole",
		Size = Vector3.new(1, 5, 4.6),
		Position = Vector3.new(-4.5, 3.5, tz),
		Color = C.TreadTiers[1].color,
		Material = Enum.Material.Metal,
	})
	table.insert(frameParts, console)
	local treadLabel = addLabel(console, "", Color3.fromRGB(120, 255, 120), 10, 3, 4, 120)
	plots[i] = {
		index = i, z = z, owner = nil, signLabel = signLabel, barrier = barrier, slots = slots,
		belt = belt, treadParts = frameParts, treadLabel = treadLabel,
	}
end

local function insidePlot(plot, pos)
	return math.abs(pos.X - PLOT_X) <= PLOT_SX / 2 and math.abs(pos.Z - plot.z) <= PLOT_SZ / 2
end

-- Biomas, ninhos e guardiões
local nests = {}
local guardians = {}
for b, biome in ipairs(C.Biomes) do
	local x0 = (b - 1) * BL
	makePart({
		Name = "Biome" .. b,
		Size = Vector3.new(BL, 2, W),
		Position = Vector3.new(x0 + BL / 2, 0, 0),
		Material = biome.floor,
		Color = biome.color,
	})
	local sign = makePart({
		Name = "BiomeSign" .. b,
		Size = Vector3.new(1, 1, 1),
		Position = Vector3.new(x0 + BL / 2, 22, 0),
		Transparency = 1,
		CanCollide = false,
	})
	addLabel(sign, ("%s\nVelocidade recomendada: %s"):format(string.upper(biome.name), C.Format(C.RecommendedSpeed(biome.guardSpeed))),
		Color3.new(1, 1, 1), 34, 8, 0, 400)

	-- Um único ninho por fase, no centro do bioma
	local nx = x0 + BL / 2
	makePart({
		Name = "Nest",
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(1, 8, 8),
		CFrame = CFrame.new(nx, 1.5, 0) * CFrame.Angles(0, 0, math.rad(90)),
		Material = Enum.Material.Wood,
		Color = Color3.fromRGB(120, 85, 50),
	})
	table.insert(nests, { biome = b, pos = Vector3.new(nx, 2, 0), egg = nil })

	local home = Vector3.new(x0 + BL / 2 + 22, 5.5, 22)
	local g = makePart({
		Name = "Guardian" .. b,
		Size = Vector3.new(7, 9, 7),
		Position = home,
		Color = Color3.fromRGB(190, 45, 45),
		CanCollide = false,
	})
	local face = Instance.new("Decal")
	face.Texture = "rbxasset://textures/face.png"
	face.Face = Enum.NormalId.Front
	face.Parent = g
	local gLabel = addLabel(g, "💤 GUARDIÃO", Color3.fromRGB(255, 90, 90), 10, 2, 6.5, 200)
	-- Barra de vida (aparece quando o guardião leva dano)
	local hpGui = Instance.new("BillboardGui")
	hpGui.Size = UDim2.new(8, 0, 0.7, 0)
	hpGui.StudsOffset = Vector3.new(0, 5, 0)
	hpGui.AlwaysOnTop = true
	hpGui.MaxDistance = 150
	hpGui.Enabled = false
	hpGui.Parent = g
	local hpBack = Instance.new("Frame")
	hpBack.Size = UDim2.fromScale(1, 1)
	hpBack.BackgroundColor3 = Color3.fromRGB(50, 0, 0)
	hpBack.BorderSizePixel = 0
	hpBack.Parent = hpGui
	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.fromScale(1, 1)
	hpFill.BackgroundColor3 = Color3.fromRGB(80, 220, 80)
	hpFill.BorderSizePixel = 0
	hpFill.Parent = hpBack
	local st = C.GuardStats[b]
	guardians[b] = {
		part = g, home = home, x0 = x0, speed = biome.guardSpeed, label = gLabel, chasing = false,
		hp = st.hp, maxHp = st.hp, damage = st.damage, reward = st.reward,
		hpGui = hpGui, hpFill = hpFill, lastHit = 0,
	}
end

---------------------------------------------------------------- Ovos
local function makeEgg(t, size, cf, parent)
	local info = C.Eggs[t]
	local special = info.rarity == "Legendary" or info.rarity == "Mythic"
	local p = makePart({
		Name = "Egg",
		Size = Vector3.new(2.4, 3.2, 2.4) * size,
		CFrame = cf,
		Color = C.Rarities[info.rarity],
		Material = special and Enum.Material.Neon or Enum.Material.SmoothPlastic,
		CanCollide = false,
		Parent = parent,
	})
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = p
	return p
end

local function eggLabel(p, t, size)
	local info = C.Eggs[t]
	return addLabel(p, ("%s x%.1f\n💰 %s/s"):format(info.name, size, C.Format(C.PetIncome(t, size))),
		C.Rarities[info.rarity], 8, 2.6, 1.6 * size + 2, 90)
end

local function addPrompt(p, action, object, hold)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = action
	prompt.ObjectText = object
	prompt.HoldDuration = hold
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = p
	return prompt
end

local function rollEgg(b)
	local list = C.Biomes[b].eggs
	local total = 0
	for _, e in ipairs(list) do
		total += e.w
	end
	local r = rng:NextNumber() * total
	local pick = list[#list].id
	for _, e in ipairs(list) do
		r -= e.w
		if r <= 0 then
			pick = e.id
			break
		end
	end
	local size = 0.8 + (rng:NextNumber() ^ 3) * 1.4
	return pick, math.floor(size * 10 + 0.5) / 10
end

---------------------------------------------------------------- Sessão
local session = {}

local function notify(plr, msg)
	Notify:FireClient(plr, msg)
end

local function getRoot(plr)
	local c = plr.Character
	return c and c:FindFirstChild("HumanoidRootPart"), c and c:FindFirstChildOfClass("Humanoid")
end

local function moneyMult(s)
	return s.passMoney and 2 or 1
end

local function totalIncome(s)
	local sum = 0
	for _, it in ipairs(s.items) do
		if it.r <= 0 then
			sum += C.PetIncome(it.t, it.s)
		end
	end
	return sum * moneyMult(s)
end

local function refresh(plr)
	local s = session[plr]
	if not s then
		return
	end
	s.moneyValue.Value = math.floor(s.data.Money)
	s.speedValue.Value = math.floor(s.data.Speed)
	plr:SetAttribute("Money", math.floor(s.data.Money))
	plr:SetAttribute("Income", totalIncome(s))
	plr:SetAttribute("Speed", math.floor(s.data.Speed))
	plr:SetAttribute("TreadLvl", s.data.TreadLvl)
	plr:SetAttribute("Plot", s.plot and s.plot.index or 0)
	plr:SetAttribute("Slow", s.slow == true)
	plr:SetAttribute("Carrying", s.carry and ("%s x%.1f"):format(C.Eggs[s.carry.t].name, s.carry.s) or "")
	plr:SetAttribute("LockedUntil", s.lockedUntil)
	plr:SetAttribute("LockCooldown", s.lockCooldown)
	plr:SetAttribute("PenCount", #s.items)
	plr:SetAttribute("Weapons", table.concat(s.data.Weapons, ","))
	plr:SetAttribute("Equipped", s.data.Equipped)
end

local function onBelt(s, root)
	if not s.plot or not root then
		return false
	end
	local rel = s.plot.belt.CFrame:PointToObjectSpace(root.Position)
	local size = s.plot.belt.Size
	return math.abs(rel.X) <= size.X / 2 + 0.5 and math.abs(rel.Z) <= size.Z / 2 + 0.5 and rel.Y > 0 and rel.Y < 7
end

local function desiredWalk(s, root)
	if onBelt(s, root) then
		return C.TREAD_BELT_SPEED
	end
	local walk = C.WalkFromSpeed(s.data.Speed)
	if s.slow then
		walk = math.min(walk, C.SLOW_WALK)
	end
	return walk
end

local function applySpeed(plr)
	local s = session[plr]
	local root, hum = getRoot(plr)
	if s and hum then
		local walk = desiredWalk(s, root)
		if math.abs(hum.WalkSpeed - walk) > 0.05 then
			hum.WalkSpeed = walk
		end
	end
end

local function updateTread(plot, s)
	local lvl = s and s.data.TreadLvl or 1
	local tier = C.TreadTier(lvl)
	for _, p in ipairs(plot.treadParts) do
		p.Color = tier.color
	end
	plot.treadLabel.Text = ("Esteira de %s • Nv %d\n+%s/passo"):format(tier.name, lvl, C.Format(C.TreadGain(lvl)))
end

for _, p in ipairs(plots) do
	updateTread(p, nil)
end

local function clearCarry(s)
	if s.carryPart then
		s.carryPart:Destroy()
		s.carryPart = nil
	end
	s.carry = nil
end

local function setCarry(plr, s, carry)
	clearCarry(s)
	s.carry = carry
	local root = getRoot(plr)
	if root then
		local p = makeEgg(carry.t, carry.s, root.CFrame * CFrame.new(0, 3 + carry.s * 1.6, 0), plr.Character)
		p.Massless = true
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = p
		weld.Parent = p
		p.Anchored = false
		s.carryPart = p
	end
	refresh(plr)
end

local spawnNestEgg -- declarado antes por causa das referências cruzadas

local function returnToNest(carry)
	local nest = carry.nest
	if nest and not nest.egg then
		spawnNestEgg(nest, carry.t, carry.s)
	end
end

local function dropGround(t, size, pos)
	local h = 3.2 * size
	local p = makeEgg(t, size, CFrame.new(pos.X, 1 + h / 2, pos.Z), eggsFolder)
	eggLabel(p, t, size)
	local prompt = addPrompt(p, "Pegar ovo", C.Eggs[t].name, 0.2)
	local taken = false
	prompt.Triggered:Connect(function(plr)
		local s = session[plr]
		if taken or not s then
			return
		end
		if s.carry then
			notify(plr, "Você já está carregando um ovo!")
			return
		end
		taken = true
		p:Destroy()
		setCarry(plr, s, { t = t, s = size })
	end)
	task.delay(30, function()
		if not taken and p.Parent then
			p:Destroy()
		end
	end)
end

spawnNestEgg = function(nest, t, size)
	if nest.egg then
		nest.egg:Destroy()
		nest.egg = nil
	end
	if not t then
		t, size = rollEgg(nest.biome)
	end
	local h = 3.2 * size
	local p = makeEgg(t, size, CFrame.new(nest.pos + Vector3.new(0, h / 2, 0)), eggsFolder)
	eggLabel(p, t, size)
	nest.egg = p
	local prompt = addPrompt(p, "Roubar ovo", C.Eggs[t].name, 0.3)
	prompt.Triggered:Connect(function(plr)
		local s = session[plr]
		if not s or nest.egg ~= p then
			return
		end
		if s.carry then
			notify(plr, "Você já está carregando um ovo!")
			return
		end
		local _, hum = getRoot(plr)
		if not hum or hum.Health <= 0 then
			return
		end
		nest.egg = nil
		p:Destroy()
		setCarry(plr, s, { t = t, s = size, biome = nest.biome, nest = nest })
		notify(plr, "🥚 Ovo roubado! Corra para a sua base!")
		task.delay(C.NEST_RESPAWN, function()
			if not nest.egg then
				spawnNestEgg(nest)
			end
		end)
	end)
end

for _, nest in ipairs(nests) do
	spawnNestEgg(nest)
end

---------------------------------------------------------------- Base: ovos chocando e pets
local createItemVisual -- declarado antes

local function destroyItemVisual(it)
	if it.part then
		it.part:Destroy()
	end
	it.part = nil
	it.label = nil
end

local function updateItemLabel(it)
	if it.label and it.r > 0 then
		it.label.Text = ("%s x%.1f\n⏳ %s"):format(C.Eggs[it.t].name, it.s, fmtTime(it.r))
	end
end

local function freeSlot(s)
	local used = {}
	for _, it in ipairs(s.items) do
		used[it.slot] = true
	end
	for i = 1, C.PEN_SLOTS do
		if not used[i] then
			return i
		end
	end
	return nil
end

local function stealFromPen(thief, owner, it)
	local ts, os2 = session[thief], session[owner]
	if not ts or not os2 or it.r <= 0 then
		return
	end
	if thief == owner then
		notify(thief, "Esse ovo ainda está chocando.")
		return
	end
	if os2.lockedUntil > now() then
		notify(thief, "🔒 Essa base está trancada!")
		return
	end
	if ts.carry then
		notify(thief, "Você já está carregando um ovo!")
		return
	end
	local idx = table.find(os2.items, it)
	if not idx then
		return
	end
	table.remove(os2.items, idx)
	destroyItemVisual(it)
	setCarry(thief, ts, { t = it.t, s = it.s })
	refresh(owner)
	notify(owner, "🚨 " .. thief.DisplayName .. " roubou um ovo da sua base!")
	notify(thief, "🥚 Ovo roubado! Leve para a sua base!")
end

local function sellPet(seller, owner, it)
	local s = session[owner]
	if seller ~= owner then
		notify(seller, "Esse pet não é seu.")
		return
	end
	if not s or it.r > 0 then
		return
	end
	local idx = table.find(s.items, it)
	if not idx then
		return
	end
	table.remove(s.items, idx)
	destroyItemVisual(it)
	local value = C.PetIncome(it.t, it.s) * C.SELL_MULT
	s.data.Money += value
	refresh(owner)
	notify(owner, ("💰 Vendeu %s por $%s"):format(C.Eggs[it.t].name, C.Format(value)))
end

createItemVisual = function(plr, s, it)
	destroyItemVisual(it)
	local plot = s.plot
	if not plot then
		return
	end
	local pos = plot.slots[it.slot]
	local info = C.Eggs[it.t]
	local color = C.Rarities[info.rarity]
	if it.r > 0 then
		local h = 3.2 * it.s
		local p = makeEgg(it.t, it.s, CFrame.new(pos + Vector3.new(0, 0.1 + h / 2, 0)), penFolder)
		it.part = p
		it.label = addLabel(p, "", color, 8, 2.6, h / 2 + 1.6, 70)
		local prompt = addPrompt(p, "Roubar ovo", info.name, 1.5)
		prompt.Triggered:Connect(function(thief)
			stealFromPen(thief, plr, it)
		end)
		updateItemLabel(it)
	else
		local d = math.clamp(2.5 * it.s, 2, 5)
		local p = makePart({
			Name = "Pet",
			Shape = Enum.PartType.Ball,
			Size = Vector3.new(d, d, d),
			Position = pos + Vector3.new(0, 0.1 + d / 2, 0),
			Color = color,
			CanCollide = false,
			Parent = penFolder,
		})
		local face = Instance.new("Decal")
		face.Texture = "rbxasset://textures/face.png"
		face.Face = Enum.NormalId.Right
		face.Parent = p
		it.part = p
		it.label = addLabel(p, ("%s\n💰 %s/s"):format(info.name, C.Format(C.PetIncome(it.t, it.s))),
			color, 8, 2.6, d / 2 + 1.6, 70)
		local value = C.PetIncome(it.t, it.s) * C.SELL_MULT
		local prompt = addPrompt(p, ("Vender ($%s)"):format(C.Format(value)), info.name, 0.6)
		prompt.Triggered:Connect(function(seller)
			sellPet(seller, plr, it)
		end)
	end
end

local function deliver(plr, s)
	local slot = freeSlot(s)
	if not slot then
		if os.clock() - s.lastFull > 3 then
			s.lastFull = os.clock()
			notify(plr, "🏠 Base cheia! Venda um pet para abrir espaço.")
		end
		return
	end
	local c = s.carry
	local it = { t = c.t, s = c.s, r = C.Eggs[c.t].hatch, slot = slot }
	table.insert(s.items, it)
	clearCarry(s)
	createItemVisual(plr, s, it)
	refresh(plr)
	notify(plr, "🥚 Ovo guardado! Chocando...")
end

---------------------------------------------------------------- Guardiões
local function caught(plr, s, root, gpart)
	local c = s.carry
	clearCarry(s)
	if c then
		returnToNest(c)
	end
	local away = root.Position - gpart.Position
	away = Vector3.new(away.X, 0, away.Z)
	if away.Magnitude < 0.1 then
		away = Vector3.new(-1, 0, 0)
	end
	root.AssemblyLinearVelocity = away.Unit * 80 + Vector3.new(0, 40, 0)
	refresh(plr)
	notify(plr, "👹 O guardião pegou o ovo de volta!")
end

local GUARD_COLOR = Color3.fromRGB(190, 45, 45)

local function setGuardHp(g, hp)
	g.hp = math.clamp(hp, 0, g.maxHp)
	g.hpFill.Size = UDim2.fromScale(g.hp / g.maxHp, 1)
	g.hpGui.Enabled = g.hp < g.maxHp and not g.defeatedUntil
end

local function reviveGuardian(g)
	g.defeatedUntil = nil
	g.aggroTarget = nil
	g.chasing = false
	g.part.Color = GUARD_COLOR
	g.label.Text = "💤 GUARDIÃO"
	setGuardHp(g, g.maxHp)
end

local function defeatGuardian(g, killer)
	g.defeatedUntil = os.clock() + C.GUARD_DEFEAT_TIME
	g.aggroTarget = nil
	g.chasing = false
	g.part.Color = Color3.fromRGB(120, 120, 120)
	g.label.Text = "😵 DERROTADO"
	g.hpGui.Enabled = false
	local s = session[killer]
	if s then
		local prize = g.reward * moneyMult(s)
		s.data.Money += prize
		refresh(killer)
		notify(killer, ("🏆 Guardião derrotado! +$%s — pegue o ovo com calma!"):format(C.Format(prize)))
	end
end

RunService.Heartbeat:Connect(function(dt)
	local t = os.clock()
	for b, g in ipairs(guardians) do
		if g.defeatedUntil then
			if t < g.defeatedUntil then
				continue
			end
			reviveGuardian(g)
		end
		local pos = g.part.Position
		local target, troot, thum, best = nil, nil, nil, math.huge
		-- 1) Prioridade: quem está levando o ovo deste bioma
		for plr, s in pairs(session) do
			if s.carry and s.carry.biome == b then
				local root, hum = getRoot(plr)
				if root and hum and hum.Health > 0 then
					local rp = root.Position
					if rp.X > g.x0 - 40 and rp.X < g.x0 + BL + 40 then
						local d = (Vector3.new(rp.X, pos.Y, rp.Z) - pos).Magnitude
						if d < best then
							best, target, troot, thum = d, plr, root, hum
						end
					end
				end
			end
		end
		-- 2) Senão, quem atacou o guardião (modo batalha)
		local fighting = false
		if not troot and g.aggroTarget then
			local root, hum = getRoot(g.aggroTarget)
			local ok = session[g.aggroTarget] and t < (g.aggroUntil or 0) and root and hum and hum.Health > 0
				and root.Position.X > g.x0 - 5 and root.Position.X < g.x0 + BL + 5
			if ok then
				target, troot, thum, fighting = g.aggroTarget, root, hum, true
				best = (Vector3.new(root.Position.X, pos.Y, root.Position.Z) - pos).Magnitude
			else
				g.aggroTarget = nil
			end
		end
		local chasing = troot ~= nil
		if chasing ~= g.chasing then
			g.chasing = chasing
			g.wakeAt = t + ((chasing and not fighting) and C.GUARD_WAKE_TIME or 0)
			g.label.Text = chasing and "😡 GUARDIÃO" or "💤 GUARDIÃO"
		end
		if troot and t < (g.wakeAt or 0) then
			target, troot = nil, nil
		end
		local goal = troot and Vector3.new(troot.Position.X, pos.Y, troot.Position.Z) or g.home
		local delta = goal - pos
		local dist = delta.Magnitude
		if dist > 0.1 then
			local step = math.min(dist, g.speed * dt * (troot and 1 or 0.6))
			local np = pos + delta.Unit * step
			g.part.CFrame = CFrame.lookAt(np, np + Vector3.new(delta.X, 0, delta.Z))
		end
		if target and best < 5.5 then
			if fighting then
				if t - g.lastHit >= C.GUARD_HIT_INTERVAL then
					g.lastHit = t
					thum:TakeDamage(g.damage)
					local away = Vector3.new(troot.Position.X - pos.X, 0, troot.Position.Z - pos.Z)
					if away.Magnitude > 0.1 then
						troot.AssemblyLinearVelocity = away.Unit * 45 + Vector3.new(0, 20, 0)
					end
				end
			else
				caught(target, session[target], troot, g.part)
			end
		end
	end
end)

---------------------------------------------------------------- Taco
local function onBat(plr)
	local s = session[plr]
	if not s or os.clock() - s.lastBat < C.BAT_COOLDOWN then
		return
	end
	s.lastBat = os.clock()
	local root = getRoot(plr)
	if not root then
		return
	end
	for other, os2 in pairs(session) do
		if other ~= plr then
			local r2, h2 = getRoot(other)
			if r2 and h2 and h2.Health > 0 then
				local off = r2.Position - root.Position
				local flat = Vector3.new(off.X, 0, off.Z)
				local m = flat.Magnitude
				if m <= C.BAT_RANGE and m > 0.01 and root.CFrame.LookVector:Dot(flat.Unit) > 0.2 then
					r2.AssemblyLinearVelocity = flat.Unit * 70 + Vector3.new(0, 35, 0)
					if os2.carry then
						local c = os2.carry
						clearCarry(os2)
						refresh(other)
						dropGround(c.t, c.s, r2.Position)
						notify(other, "💥 Você levou uma tacada e derrubou o ovo!")
						notify(plr, "💥 Tacada! O ovo caiu no chão — pegue!")
					end
				end
			end
		end
	end
end

local function giveBat(plr)
	local backpack = plr:FindFirstChildOfClass("Backpack")
	if not backpack or backpack:FindFirstChild("Taco") then
		return
	end
	local tool = Instance.new("Tool")
	tool.Name = "Taco"
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.ToolTip = "Bata em quem carrega um ovo"
	local h = Instance.new("Part")
	h.Name = "Handle"
	h.Size = Vector3.new(0.5, 0.5, 4.5)
	h.Material = Enum.Material.Wood
	h.Color = Color3.fromRGB(170, 120, 70)
	h.CanCollide = false
	h.Massless = true
	h.Parent = tool
	tool.Activated:Connect(function()
		onBat(plr)
	end)
	tool.Parent = backpack
end

---------------------------------------------------------------- Espadas (batalha)
local function onSword(plr, tool)
	local s = session[plr]
	if not s or os.clock() - (s.lastSword or 0) < C.SWORD_COOLDOWN then
		return
	end
	s.lastSword = os.clock()
	local anim = Instance.new("StringValue")
	anim.Name = "toolanim"
	anim.Value = "Slash"
	anim.Parent = tool
	local root = getRoot(plr)
	if not root then
		return
	end
	local w = C.Weapon(s.data.Equipped) or C.Weapons[1]
	for _, g in ipairs(guardians) do
		if not g.defeatedUntil then
			local off = g.part.Position - root.Position
			local flat = Vector3.new(off.X, 0, off.Z)
			local m = flat.Magnitude
			if m <= C.SWORD_RANGE and (m < 4 or root.CFrame.LookVector:Dot(flat.Unit) > 0.1) then
				g.aggroTarget = plr
				g.aggroUntil = os.clock() + C.GUARD_AGGRO_TIME
				setGuardHp(g, g.hp - w.damage)
				g.part.Color = Color3.new(1, 1, 1)
				task.delay(0.1, function()
					if not g.defeatedUntil then
						g.part.Color = GUARD_COLOR
					end
				end)
				if g.hp <= 0 then
					defeatGuardian(g, plr)
				end
			end
		end
	end
end

local function giveSword(plr)
	local s = session[plr]
	local backpack = plr:FindFirstChildOfClass("Backpack")
	if not s or not backpack then
		return
	end
	for _, cont in ipairs({ backpack, plr.Character }) do
		for _, ch in ipairs(cont:GetChildren()) do
			if ch:IsA("Tool") and ch:GetAttribute("Sword") then
				ch:Destroy()
			end
		end
	end
	local w = C.Weapon(s.data.Equipped) or C.Weapons[1]
	local tool = Instance.new("Tool")
	tool.Name = w.name
	tool:SetAttribute("Sword", true)
	tool.CanBeDropped = false
	tool.RequiresHandle = true
	tool.ToolTip = ("Lute com o guardião (%s de dano)"):format(C.Format(w.damage))
	tool.GripPos = Vector3.new(0, 0, -1.6)
	local h = Instance.new("Part")
	h.Name = "Handle"
	h.Size = Vector3.new(0.3, 0.9, 4.5)
	h.Material = w.material
	h.Color = w.color
	h.CanCollide = false
	h.Massless = true
	h.Parent = tool
	local guard = Instance.new("Part")
	guard.Name = "Guard"
	guard.Size = Vector3.new(0.4, 2, 0.4)
	guard.Color = Color3.fromRGB(90, 60, 30)
	guard.Material = Enum.Material.Wood
	guard.CanCollide = false
	guard.Massless = true
	guard.CFrame = h.CFrame * CFrame.new(0, 0, -1.3)
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = h
	weld.Part1 = guard
	weld.Parent = guard
	guard.Parent = tool
	tool.Activated:Connect(function()
		onSword(plr, tool)
	end)
	tool.Parent = backpack
end

---------------------------------------------------------------- Salvamento
local function loadData(plr)
	local ok, result = pcall(function()
		return store:GetAsync("p_" .. plr.UserId)
	end)
	local data = (ok and type(result) == "table") and result or {}
	data.Money = data.Money or C.START_MONEY
	data.Speed = data.Speed or 0
	data.TreadLvl = data.TreadLvl or 1
	data.Items = data.Items or {}
	data.Weapons = data.Weapons or {}
	if not table.find(data.Weapons, "Wood") then
		table.insert(data.Weapons, 1, "Wood")
	end
	if not (data.Equipped and table.find(data.Weapons, data.Equipped)) then
		data.Equipped = "Wood"
	end
	if not ok then
		warn("Dados não carregados (publique o jogo e ative o acesso às APIs):", result)
	end
	return data, ok
end

local function saveData(plr)
	local s = session[plr]
	if not s or not s.loaded then
		return
	end
	local items = {}
	for _, it in ipairs(s.items) do
		table.insert(items, { t = it.t, s = it.s, r = it.r })
	end
	s.data.Items = items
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

---------------------------------------------------------------- Entrada e saída
local function onPlayerAdded(plr)
	local data, loaded = loadData(plr)

	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local moneyValue = Instance.new("IntValue")
	moneyValue.Name = "Dinheiro"
	moneyValue.Parent = ls
	local speedValue = Instance.new("IntValue")
	speedValue.Name = "Velocidade"
	speedValue.Parent = ls
	ls.Parent = plr

	local plot
	for _, p in ipairs(plots) do
		if not p.owner then
			plot = p
			break
		end
	end

	local s = {
		data = data,
		loaded = loaded,
		items = {},
		plot = plot,
		lastBat = 0,
		lastFull = 0,
		lockedUntil = 0,
		lockCooldown = 0,
		moneyValue = moneyValue,
		speedValue = speedValue,
		passMoney = ownsPass(plr, C.GamePasses.DoubleMoney),
		passHatch = ownsPass(plr, C.GamePasses.FastHatch),
	}
	session[plr] = s

	if plot then
		plot.owner = plr
		plot.signLabel.Text = "🏠 Base de " .. plr.DisplayName
		updateTread(plot, s)
		for _, saved in ipairs(data.Items) do
			local slot = freeSlot(s)
			if slot and C.Eggs[saved.t] then
				local it = { t = saved.t, s = saved.s or 1, r = saved.r or 0, slot = slot }
				table.insert(s.items, it)
				createItemVisual(plr, s, it)
			end
		end
	end
	refresh(plr)

	local function onCharacter(char)
		clearCarry(s)
		local hum = char:WaitForChild("Humanoid")
		local root = char:WaitForChild("HumanoidRootPart")
		applySpeed(plr)
		giveBat(plr)
		giveSword(plr)
		refresh(plr)
		if s.plot then
			task.wait(0.1)
			local p = Vector3.new(PLOT_X + 30, 5, s.plot.z)
			root.CFrame = CFrame.lookAt(p, p + Vector3.new(1, 0, 0))
		end
		hum.Died:Connect(function()
			if s.carry then
				local c = s.carry
				clearCarry(s)
				if c.nest then
					returnToNest(c)
				else
					dropGround(c.t, c.s, root.Position)
				end
				refresh(plr)
			end
		end)
	end
	plr.CharacterAdded:Connect(onCharacter)
	if plr.Character then
		task.spawn(onCharacter, plr.Character)
	end
	if not plot then
		notify(plr, "Todas as bases estão ocupadas neste servidor.")
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, p in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayerAdded, p)
end

Players.PlayerRemoving:Connect(function(plr)
	local s = session[plr]
	if not s then
		return
	end
	if s.carry and s.carry.nest then
		returnToNest(s.carry)
	end
	clearCarry(s)
	saveData(plr)
	for _, it in ipairs(s.items) do
		destroyItemVisual(it)
	end
	if s.plot then
		s.plot.owner = nil
		s.plot.signLabel.Text = "Base livre"
		updateTread(s.plot, nil)
		s.plot.barrier.Transparency = 1
	end
	session[plr] = nil
end)

game:BindToClose(function()
	for plr in pairs(session) do
		saveData(plr)
	end
end)

---------------------------------------------------------------- Loops
-- Chocar ovos e pagar renda a cada segundo
task.spawn(function()
	while true do
		task.wait(1)
		for plr, s in pairs(session) do
			local step = s.passHatch and 2 or 1
			for _, it in ipairs(s.items) do
				if it.r > 0 then
					it.r = math.max(0, it.r - step)
					if it.r == 0 then
						createItemVisual(plr, s, it)
						notify(plr, "🐣 Nasceu: " .. C.Eggs[it.t].name .. "!")
					else
						updateItemLabel(it)
					end
				end
			end
			s.data.Money += totalIncome(s)
			refresh(plr)
		end
	end
end)

-- Entregar o ovo ao pisar na própria base
task.spawn(function()
	while true do
		task.wait(0.2)
		for plr, s in pairs(session) do
			applySpeed(plr)
			if s.carry and s.plot then
				local root, hum = getRoot(plr)
				if root and hum and hum.Health > 0 and insidePlot(s.plot, root.Position) then
					deliver(plr, s)
				end
			end
		end
	end
end)

-- Reset de todos os ovos
task.spawn(function()
	while true do
		for t = C.EGG_RESET_INTERVAL, 1, -1 do
			StateEvent:FireAllClients("reset", t)
			task.wait(1)
		end
		for _, nest in ipairs(nests) do
			spawnNestEgg(nest)
		end
		for plr in pairs(session) do
			notify(plr, "🥚 TODOS OS OVOS FORAM RESETADOS! Corra para os ninhos!")
		end
	end
end)

-- Salvamento automático
task.spawn(function()
	while true do
		task.wait(60)
		for plr in pairs(session) do
			task.spawn(saveData, plr)
		end
	end
end)

---------------------------------------------------------------- Loja
BuyWeapon.OnServerInvoke = function(plr, id)
	local s = session[plr]
	local w = C.Weapon(id)
	if not s or not w then
		return false, "Arma inválida"
	end
	if table.find(s.data.Weapons, id) then
		return false, "Você já tem essa arma"
	end
	if s.data.Money < w.price then
		return false, "💰 Falta $" .. C.Format(w.price - s.data.Money)
	end
	s.data.Money -= w.price
	table.insert(s.data.Weapons, id)
	s.data.Equipped = id
	giveSword(plr)
	refresh(plr)
	return true, "⚔️ Você comprou a " .. w.name .. "!"
end

EquipWeapon.OnServerInvoke = function(plr, id)
	local s = session[plr]
	local w = C.Weapon(id)
	if not s or not w or not table.find(s.data.Weapons, id) then
		return false, "Você não tem essa arma"
	end
	s.data.Equipped = id
	giveSword(plr)
	refresh(plr)
	return true, "⚔️ Equipada: " .. w.name
end

UpgradeTread.OnServerInvoke = function(plr)
	local s = session[plr]
	if not s or not s.plot then
		return false, "Você não tem base"
	end
	local lvl = s.data.TreadLvl
	if lvl >= C.TREAD_MAX_LEVEL then
		return false, "Esteira no nível máximo!"
	end
	local cost = C.TreadCost(lvl)
	if s.data.Money < cost then
		return false, "Dinheiro insuficiente"
	end
	s.data.Money -= cost
	s.data.TreadLvl = lvl + 1
	updateTread(s.plot, s)
	refresh(plr)
	return true, ("🏃 Esteira nível %d: +%s por passo!"):format(lvl + 1, C.Format(C.TreadGain(lvl + 1)))
end

TreadStep.OnServerEvent:Connect(function(plr)
	local s = session[plr]
	if not s then
		return
	end
	local t = os.clock()
	if t - (s.lastStep or 0) < C.TREAD_STEP_INTERVAL * 0.9 then
		return
	end
	local root, hum = getRoot(plr)
	if not hum or hum.Health <= 0 or not onBelt(s, root) then
		return
	end
	s.lastStep = t
	s.data.Speed += C.TreadGain(s.data.TreadLvl)
	refresh(plr)
end)

SetSlow.OnServerEvent:Connect(function(plr, on)
	local s = session[plr]
	if s then
		s.slow = on == true
		applySpeed(plr)
		refresh(plr)
	end
end)

LockBase.OnServerInvoke = function(plr)
	local s = session[plr]
	if not s or not s.plot then
		return false, "Você não tem base"
	end
	local t = now()
	if s.lockedUntil > t then
		return false, "A base já está trancada"
	end
	if s.lockCooldown > t then
		return false, ("Aguarde %ds"):format(math.ceil(s.lockCooldown - t))
	end
	s.lockedUntil = t + C.LOCK_TIME
	s.lockCooldown = t + C.LOCK_COOLDOWN
	local plot = s.plot
	plot.barrier.Transparency = 0.6
	task.delay(C.LOCK_TIME, function()
		if plot.owner == plr then
			plot.barrier.Transparency = 1
		end
	end)
	refresh(plr)
	return true, "🔒 Base trancada por " .. C.LOCK_TIME .. "s"
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(plr, passId, purchased)
	local s = session[plr]
	if not purchased or not s then
		return
	end
	if passId == C.GamePasses.DoubleMoney then
		s.passMoney = true
	elseif passId == C.GamePasses.FastHatch then
		s.passHatch = true
	end
	refresh(plr)
	notify(plr, "✅ Obrigado pela compra!")
end)
