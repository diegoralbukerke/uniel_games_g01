-- EggUI (LocalScript) -> StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")

local C = require(ReplicatedStorage:WaitForChild("EggConfig"))
local remotes = ReplicatedStorage:WaitForChild("EggRemotes")
local UpgradeTread = remotes:WaitForChild("UpgradeTread")
local TreadStep = remotes:WaitForChild("TreadStep")
local SetSlow = remotes:WaitForChild("SetSlow")
local LockBase = remotes:WaitForChild("LockBase")
local Notify = remotes:WaitForChild("Notify")
local StateEvent = remotes:WaitForChild("State")

local player = Players.LocalPlayer
local fmt = C.Format

local gui = Instance.new("ScreenGui")
gui.Name = "EggUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = o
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

local banner = label(gui, {
	Size = UDim2.new(0.42, 0, 0, 42),
	Position = UDim2.new(0.29, 0, 0, 8),
	BackgroundTransparency = 0.15,
	BackgroundColor3 = Color3.fromRGB(60, 40, 110),
	Text = "🥚 Roube ovos e leve para a sua base!",
})
corner(banner, 12)

local toast = label(gui, {
	Size = UDim2.new(0.5, 0, 0, 30),
	Position = UDim2.new(0.25, 0, 0, 56),
	TextColor3 = Color3.fromRGB(255, 240, 150),
	Text = "",
})
local toastId = 0
local function showToast(msg)
	toastId += 1
	local my = toastId
	toast.Text = msg or ""
	task.delay(3.5, function()
		if toastId == my then
			toast.Text = ""
		end
	end)
end
Notify.OnClientEvent:Connect(showToast)

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0, 230, 0, 140)
panel.Position = UDim2.new(0, 10, 0.3, 0)
panel.BackgroundColor3 = Color3.fromRGB(25, 20, 45)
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

local function line(order)
	return label(panel, {
		Size = UDim2.new(1, 0, 0, 26),
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = order,
		Text = "",
	})
end
local moneyL, incomeL, speedL, carryL = line(1), line(2), line(3), line(4)

local bar = Instance.new("Frame")
bar.Size = UDim2.new(0.9, 0, 0, 60)
bar.Position = UDim2.new(0.05, 0, 1, -135)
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
local slowB = button("🐢 Modo lento: OFF", Color3.fromRGB(90, 110, 90), 5)
local lockB = button("🔒 Trancar base", Color3.fromRGB(200, 60, 60), 2)
local moneyB = button("💰 2x Dinheiro", Color3.fromRGB(220, 170, 20), 3)
local hatchB = button("🐣 Chocar 2x", Color3.fromRGB(120, 90, 200), 4)
moneyB.Visible = C.GamePasses.DoubleMoney ~= 0
hatchB.Visible = C.GamePasses.FastHatch ~= 0

local function update()
	moneyL.Text = "💰 $" .. fmt(player:GetAttribute("Money"))
	incomeL.Text = "📈 $" .. fmt(player:GetAttribute("Income")) .. "/s"
	local lvl = player:GetAttribute("TreadLvl") or 1
	speedL.Text = "⚡ Velocidade " .. fmt(player:GetAttribute("Speed"))
	local carry = player:GetAttribute("Carrying") or ""
	carryL.Text = carry ~= "" and ("🥚 " .. carry) or "🥚 Sem ovo"
	if lvl >= C.TREAD_MAX_LEVEL then
		speedB.Text = "🏃 Esteira MÁX"
	else
		speedB.Text = ("🏃 Esteira Nv %d (+%s/passo)\n💰 $%s"):format(lvl + 1, fmt(C.TreadGain(lvl + 1)), fmt(C.TreadCost(lvl)))
	end
	local slow = player:GetAttribute("Slow") == true
	slowB.Text = slow and "🐢 Modo lento: ON" or "🐢 Modo lento: OFF"
	slowB.BackgroundColor3 = slow and Color3.fromRGB(60, 170, 90) or Color3.fromRGB(90, 110, 90)
end
player.AttributeChanged:Connect(update)
update()

task.spawn(function()
	while true do
		local t = workspace:GetServerTimeNow()
		local lockedUntil = player:GetAttribute("LockedUntil") or 0
		local cd = player:GetAttribute("LockCooldown") or 0
		if lockedUntil > t then
			lockB.Text = ("🔒 Trancada %ds"):format(math.ceil(lockedUntil - t))
		elseif cd > t then
			lockB.Text = ("🔒 Recarga %ds"):format(math.ceil(cd - t))
		else
			lockB.Text = "🔒 Trancar base"
		end
		task.wait(0.5)
	end
end)

speedB.MouseButton1Click:Connect(function()
	local _, msg = UpgradeTread:InvokeServer()
	showToast(msg)
end)
slowB.MouseButton1Click:Connect(function()
	SetSlow:FireServer(player:GetAttribute("Slow") ~= true)
end)

-- Esteira: enquanto o jogador corre em cima da lona da própria base, conta passos
task.spawn(function()
	while true do
		task.wait(C.TREAD_STEP_INTERVAL)
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local map = workspace:FindFirstChild("Map")
		local belt = map and map:FindFirstChild("Belt" .. tostring(player:GetAttribute("Plot") or 0))
		if root and hum and belt and hum.MoveDirection.Magnitude > 0.1 then
			local rel = belt.CFrame:PointToObjectSpace(root.Position)
			if math.abs(rel.X) <= belt.Size.X / 2 + 0.5 and math.abs(rel.Z) <= belt.Size.Z / 2 + 0.5 and rel.Y > 0 and rel.Y < 7 then
				TreadStep:FireServer()
			end
		end
	end
end)
lockB.MouseButton1Click:Connect(function()
	local _, msg = LockBase:InvokeServer()
	showToast(msg)
end)
moneyB.MouseButton1Click:Connect(function()
	MarketplaceService:PromptGamePassPurchase(player, C.GamePasses.DoubleMoney)
end)
hatchB.MouseButton1Click:Connect(function()
	MarketplaceService:PromptGamePassPurchase(player, C.GamePasses.FastHatch)
end)

StateEvent.OnClientEvent:Connect(function(state, t)
	if state == "reset" then
		banner.Text = ("🥚 Reset de todos os ovos em %d:%02d"):format(t // 60, t % 60)
		banner.BackgroundColor3 = t <= 10 and Color3.fromRGB(200, 60, 40) or Color3.fromRGB(60, 40, 110)
	end
end)
