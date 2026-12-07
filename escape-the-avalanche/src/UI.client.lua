-- UI (LocalScript) -> coloque em StarterPlayer > StarterPlayerScripts
-- Mostra o aviso da avalanche, os status do jogador e os botões da loja.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local Config = require(ReplicatedStorage:WaitForChild("Config"))
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local BuyUpgrade = remotes:WaitForChild("BuyUpgrade")
local StateEvent = remotes:WaitForChild("State")
local Notify = remotes:WaitForChild("Notify")

local player = Players.LocalPlayer

local function fmt(n)
	n = n or 0
	if n >= 1e9 then
		return ("%.1fB"):format(n / 1e9)
	elseif n >= 1e6 then
		return ("%.1fM"):format(n / 1e6)
	elseif n >= 1e3 then
		return ("%.1fK"):format(n / 1e3)
	end
	return tostring(math.floor(n))
end

local gui = Instance.new("ScreenGui")
gui.Name = "AvalancheUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = obj
end

local function label(parent, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextScaled = true
	l.TextStrokeTransparency = 0.5
	for k, v in pairs(props) do
		l[k] = v
	end
	l.Parent = parent
	return l
end

-- Faixa da avalanche (topo)
local banner = label(gui, {
	Size = UDim2.new(0.5, 0, 0, 46),
	Position = UDim2.new(0.25, 0, 0, 8),
	BackgroundTransparency = 0.15,
	BackgroundColor3 = Color3.fromRGB(40, 90, 160),
	Text = "❄️ Pegue presentes e volte antes da avalanche!",
})
corner(banner, 12)

-- Mensagens rápidas
local toast = label(gui, {
	Size = UDim2.new(0.5, 0, 0, 32),
	Position = UDim2.new(0.25, 0, 0, 60),
	TextColor3 = Color3.fromRGB(255, 240, 150),
	Text = "",
})
local toastId = 0
local function showToast(msg)
	toastId += 1
	local myId = toastId
	toast.Text = msg or ""
	task.delay(3, function()
		if toastId == myId then
			toast.Text = ""
		end
	end)
end
Notify.OnClientEvent:Connect(showToast)

-- Painel de status (esquerda)
local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 190, 0, 136)
panel.Position = UDim2.new(0, 10, 0.3, 0)
panel.BackgroundColor3 = Color3.fromRGB(20, 30, 50)
panel.BackgroundTransparency = 0.3
panel.Parent = gui
corner(panel, 12)
local pad = Instance.new("UIPadding")
pad.PaddingTop = UDim.new(0, 6)
pad.PaddingLeft = UDim.new(0, 10)
pad.PaddingRight = UDim.new(0, 10)
pad.Parent = panel
local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 4)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = panel

local function statLine(order)
	return label(panel, {
		Size = UDim2.new(1, 0, 0, 27),
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = order,
		Text = "",
	})
end
local coinsL = statLine(1)
local incomeL = statLine(2)
local bagL = statLine(3)
local shieldL = statLine(4)

-- Barra de botões (embaixo)
local bar = Instance.new("Frame")
bar.Size = UDim2.new(0.96, 0, 0, 62)
bar.Position = UDim2.new(0.02, 0, 1, -72)
bar.BackgroundTransparency = 1
bar.Parent = gui
local barList = Instance.new("UIListLayout")
barList.FillDirection = Enum.FillDirection.Horizontal
barList.HorizontalAlignment = Enum.HorizontalAlignment.Center
barList.Padding = UDim.new(0.01, 0)
barList.SortOrder = Enum.SortOrder.LayoutOrder
barList.Parent = bar

local function button(text, color, order)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.19, 0, 1, 0)
	b.BackgroundColor3 = color
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = text
	b.LayoutOrder = order
	corner(b, 12)
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, 6)
	p.PaddingRight = UDim.new(0, 6)
	p.PaddingTop = UDim.new(0, 4)
	p.PaddingBottom = UDim.new(0, 4)
	p.Parent = b
	b.Parent = bar
	return b
end

local speedB = button("", Color3.fromRGB(40, 150, 220), 1)
local bagB = button("", Color3.fromRGB(60, 170, 90), 2)
local shieldB = button("🛡️ Escudo", Color3.fromRGB(120, 90, 200), 3)
local boostB = button("🚀 +50% Velocidade", Color3.fromRGB(230, 120, 30), 4)
local doubleB = button("💰 2x Moedas", Color3.fromRGB(220, 170, 20), 5)

shieldB.Visible = Config.Products.Shield ~= 0
boostB.Visible = Config.GamePasses.SpeedBoost ~= 0
doubleB.Visible = Config.GamePasses.DoubleCoins ~= 0

local function upgradeText(kind, icon, level)
	local u = Config.Upgrades[kind]
	if level >= u.maxLevel then
		return ("%s %s MÁX"):format(icon, u.label)
	end
	return ("%s %s Nv%d\n💰 %s"):format(icon, u.label, level + 1, fmt(Config.UpgradeCost(kind, level)))
end

local function update()
	coinsL.Text = "💰 " .. fmt(player:GetAttribute("Coins"))
	incomeL.Text = "📈 " .. fmt(player:GetAttribute("Income")) .. "/s"
	bagL.Text = ("🎒 %d/%d"):format(player:GetAttribute("Carried") or 0, player:GetAttribute("Capacity") or 1)
	shieldL.Text = "🛡️ " .. tostring(player:GetAttribute("Shields") or 0)
	speedB.Text = upgradeText("Speed", "⚡", player:GetAttribute("SpeedLvl") or 0)
	bagB.Text = upgradeText("Capacity", "🎒", player:GetAttribute("CapLvl") or 0)
end
player.AttributeChanged:Connect(update)
update()

speedB.MouseButton1Click:Connect(function()
	local _, msg = BuyUpgrade:InvokeServer("Speed")
	showToast(msg)
end)
bagB.MouseButton1Click:Connect(function()
	local _, msg = BuyUpgrade:InvokeServer("Capacity")
	showToast(msg)
end)
shieldB.MouseButton1Click:Connect(function()
	MarketplaceService:PromptProductPurchase(player, Config.Products.Shield)
end)
boostB.MouseButton1Click:Connect(function()
	MarketplaceService:PromptGamePassPurchase(player, Config.GamePasses.SpeedBoost)
end)
doubleB.MouseButton1Click:Connect(function()
	MarketplaceService:PromptGamePassPurchase(player, Config.GamePasses.DoubleCoins)
end)

-- Estado da avalanche vindo do servidor
StateEvent.OnClientEvent:Connect(function(state, t)
	if state == "calm" then
		banner.Text = ("❄️ Próxima avalanche em %ds"):format(t)
		banner.BackgroundColor3 = Color3.fromRGB(40, 90, 160)
	elseif state == "warning" then
		banner.Text = ("⚠️ AVALANCHE EM %ds! CORRA PARA A BASE!"):format(t)
		banner.BackgroundColor3 = Color3.fromRGB(200, 50, 40)
	else
		banner.Text = "🌨️ AVALANCHE DESCENDO!"
		banner.BackgroundColor3 = Color3.fromRGB(120, 130, 150)
	end
end)
