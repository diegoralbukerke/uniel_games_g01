-- EggUI (LocalScript) -> StarterPlayer > StarterPlayerScripts
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local C = require(ReplicatedStorage:WaitForChild("EggConfig"))
local remotes = ReplicatedStorage:WaitForChild("EggRemotes")
local UpgradeTread = remotes:WaitForChild("UpgradeTread")
local TreadStep = remotes:WaitForChild("TreadStep")
local SetSlow = remotes:WaitForChild("SetSlow")
local ClaimGift = remotes:WaitForChild("ClaimGift")
local LockBase = remotes:WaitForChild("LockBase")
local Notify = remotes:WaitForChild("Notify")
local StateEvent = remotes:WaitForChild("State")
local BuyWeapon = remotes:WaitForChild("BuyWeapon")
local EquipWeapon = remotes:WaitForChild("EquipWeapon")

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
	Text = "🥚 Steal eggs and bring them to your base!",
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
panel.Size = UDim2.new(0, 230, 0, 172)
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
local moneyL, incomeL, speedL, carryL, boostL = line(1), line(2), line(3), line(4), line(5)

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
local slowB = button("🐢 Slow mode: OFF", Color3.fromRGB(90, 110, 90), 5)
slowB.Visible = false -- modo lento removido (12/12/2026)
local giftB = button("🎁 Gift", Color3.fromRGB(230, 90, 160), 5)
local lockB = button("🔒 Lock base", Color3.fromRGB(200, 60, 60), 2)
local moneyB = button("💰 2x Money", Color3.fromRGB(220, 170, 20), 3)
local hatchB = button("🐣 2x Hatch", Color3.fromRGB(120, 90, 200), 4)
moneyB.Visible = C.GamePasses.DoubleMoney ~= 0
hatchB.Visible = C.GamePasses.FastHatch ~= 0
local weaponsB = button("⚔️ Weapons", Color3.fromRGB(150, 80, 40), 6)
weaponsB.Visible = C.SWORDS_ENABLED == true

-- Menu de armas
local wPanel = Instance.new("Frame")
wPanel.Size = UDim2.new(0, 380, 0, 340)
wPanel.Position = UDim2.new(0.5, -190, 0.5, -200)
wPanel.BackgroundColor3 = Color3.fromRGB(35, 25, 20)
wPanel.BackgroundTransparency = 0.1
wPanel.Visible = false
wPanel.Parent = gui
corner(wPanel, 14)
label(wPanel, {
	Size = UDim2.new(1, -50, 0, 34),
	Position = UDim2.new(0, 12, 0, 6),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "⚔️ Weapons — fight the guardian",
})
local closeW = Instance.new("TextButton")
closeW.Size = UDim2.new(0, 34, 0, 34)
closeW.Position = UDim2.new(1, -40, 0, 6)
closeW.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeW.Font = Enum.Font.GothamBold
closeW.TextScaled = true
closeW.TextColor3 = Color3.new(1, 1, 1)
closeW.Text = "X"
closeW.Parent = wPanel
corner(closeW, 8)
local wList = Instance.new("ScrollingFrame")
wList.BorderSizePixel = 0
wList.ScrollBarThickness = 6
wList.CanvasSize = UDim2.new()
wList.AutomaticCanvasSize = Enum.AutomaticSize.Y
wList.Size = UDim2.new(1, -20, 1, -50)
wList.Position = UDim2.new(0, 10, 0, 44)
wList.BackgroundTransparency = 1
wList.Parent = wPanel
local wLayout = Instance.new("UIListLayout")
wLayout.Padding = UDim.new(0, 5)
wLayout.SortOrder = Enum.SortOrder.LayoutOrder
wLayout.Parent = wList

local wRows = {}
for i, w in ipairs(C.Weapons) do
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -10, 0, 42)
	row.BackgroundColor3 = Color3.fromRGB(60, 45, 35)
	row.LayoutOrder = i
	row.Parent = wList
	corner(row, 8)
	local sw = Instance.new("Frame")
	sw.Size = UDim2.new(0, 10, 1, -12)
	sw.Position = UDim2.new(0, 6, 0, 6)
	sw.BackgroundColor3 = w.color
	sw.Parent = row
	corner(sw, 4)
	label(row, {
		Size = UDim2.new(0.6, -24, 1, -8),
		Position = UDim2.new(0, 22, 0, 4),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = ("%s\n💥 %s damage"):format(w.name, fmt(w.damage)),
	})
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.38, 0, 1, -10)
	b.Position = UDim2.new(0.6, 0, 0, 5)
	b.Font = Enum.Font.GothamBold
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Parent = row
	corner(b, 8)
	b.MouseButton1Click:Connect(function()
		local owned = table.find(string.split(player:GetAttribute("Weapons") or "", ","), w.id)
		local _, msg
		if owned then
			_, msg = EquipWeapon:InvokeServer(w.id)
		else
			_, msg = BuyWeapon:InvokeServer(w.id)
		end
		showToast(msg)
	end)
	wRows[i] = b
end

local function updateWeapons()
	local owned = string.split(player:GetAttribute("Weapons") or "", ",")
	local eq = player:GetAttribute("Equipped")
	for i, w in ipairs(C.Weapons) do
		local b = wRows[i]
		if w.id == eq then
			b.Text = "✅ Equipped"
			b.BackgroundColor3 = Color3.fromRGB(60, 160, 80)
		elseif table.find(owned, w.id) then
			b.Text = "Equip"
			b.BackgroundColor3 = Color3.fromRGB(70, 120, 200)
		else
			b.Text = "💰 $" .. fmt(w.price)
			b.BackgroundColor3 = Color3.fromRGB(200, 140, 30)
		end
	end
end
weaponsB.MouseButton1Click:Connect(function()
	wPanel.Visible = not wPanel.Visible
end)
closeW.MouseButton1Click:Connect(function()
	wPanel.Visible = false
end)

local function update()
	moneyL.Text = "💰 $" .. fmt(player:GetAttribute("Money"))
	incomeL.Text = "📈 $" .. fmt(player:GetAttribute("Income")) .. "/s"
	local lvl = player:GetAttribute("TreadLvl") or 1
	speedL.Text = "⚡ Speed " .. fmt(player:GetAttribute("Speed"))
	local carry = player:GetAttribute("Carrying") or ""
	carryL.Text = carry ~= "" and ("🥚 " .. carry) or "🥚 No egg"
	if lvl >= C.TREAD_MAX_LEVEL then
		speedB.Text = "🏃 Treadmill MAX"
	else
		speedB.Text = ("🏃 Treadmill Lv %d (+%s/step)\n💰 $%s"):format(lvl + 1, fmt(C.TreadGain(lvl + 1)), fmt(C.TreadCost(lvl)))
	end
	local slow = player:GetAttribute("Slow") == true
	slowB.Text = slow and "🐢 Slow mode: ON" or "🐢 Slow mode: OFF"
	slowB.BackgroundColor3 = slow and Color3.fromRGB(60, 170, 90) or Color3.fromRGB(90, 110, 90)
end
player.AttributeChanged:Connect(function()
	update()
	updateWeapons()
end)

-- Esteira: cada ganho de velocidade solta um "+N 👟" subindo da cabeça
local TweenService = game:GetService("TweenService")
local lastSpeed = player:GetAttribute("Speed") or 0
player:GetAttributeChangedSignal("Speed"):Connect(function()
	local sp = player:GetAttribute("Speed") or 0
	local gain = sp - lastSpeed
	lastSpeed = sp
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	if gain <= 0 or not head then
		return
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.new(0, 170, 0, 60)
	bb.StudsOffset = Vector3.new(math.random(-15, 15) / 10, 2, 0)
	bb.AlwaysOnTop = true
	bb.Adornee = head
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBlack
	l.TextScaled = true
	l.Text = "+" .. fmt(gain) .. " 👟"
	l.TextColor3 = Color3.fromRGB(90, 230, 255)
	l.TextStrokeTransparency = 0.2
	l.Parent = bb
	bb.Parent = gui
	TweenService:Create(bb, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { StudsOffset = bb.StudsOffset + Vector3.new(0, 4, 0) }):Play()
	TweenService:Create(l, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.7), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(1.3, function()
		bb:Destroy()
	end)
end)
update()
updateWeapons()

task.spawn(function()
	while true do
		local t = workspace:GetServerTimeNow()
		local lockedUntil = player:GetAttribute("LockedUntil") or 0
		local cd = player:GetAttribute("LockCooldown") or 0
		if lockedUntil > t then
			lockB.Text = ("🔒 Locked %ds"):format(math.ceil(lockedUntil - t))
		elseif cd > t then
			lockB.Text = ("🔒 Cooldown %ds"):format(math.ceil(cd - t))
		else
			lockB.Text = "🔒 Lock base"
		end
		task.wait(0.5)
	end
end)

speedB.MouseButton1Click:Connect(function()
	local _, msg = UpgradeTread:InvokeServer()
	showToast(msg)
end)
giftB.MouseButton1Click:Connect(function()
	local _, msg = ClaimGift:InvokeServer()
	showToast(msg)
end)

-- Presentes por tempo online + boost ativo + sequência diária
local function mmss(sec)
	sec = math.max(0, math.ceil(sec))
	return ("%d:%02d"):format(sec // 60, sec % 60)
end
task.spawn(function()
	local pulse = false
	while true do
		local now = workspace:GetServerTimeNow()
		local n = (player:GetAttribute("Gifts") or 0) + 1
		local need = C.GIFT_TIMES[n]
		if not need then
			giftB.Text = "🎁 All gifts opened"
			giftB.BackgroundColor3 = Color3.fromRGB(110, 90, 110)
		else
			local left = (player:GetAttribute("JoinedAt") or now) + need - now
			if left <= 0 then
				pulse = not pulse
				giftB.Text = ("🎁 OPEN GIFT %d/%d!"):format(n, #C.GIFT_TIMES)
				giftB.BackgroundColor3 = pulse and Color3.fromRGB(60, 200, 90) or Color3.fromRGB(40, 160, 70)
			else
				giftB.Text = ("🎁 Gift %d/%d in %s"):format(n, #C.GIFT_TIMES, mmss(left))
				giftB.BackgroundColor3 = Color3.fromRGB(230, 90, 160)
			end
		end
		local bu = player:GetAttribute("BoostUntil") or 0
		local streak = player:GetAttribute("Streak") or 1
		local parts = {}
		if bu > now then
			table.insert(parts, ("⚡ %dx %s"):format(player:GetAttribute("BoostMult") or 1, mmss(bu - now)))
		end
		table.insert(parts, ("🔥 Day %d"):format(streak))
		boostL.Text = table.concat(parts, "  ")
		task.wait(0.5)
	end
end)

-- Esteira automática: ao subir na lona da própria base, o personagem corre sozinho.
-- Pular (ou o botão) sai da esteira.
local autoRun = false
local reenterAt = 0

local exitB = Instance.new("TextButton")
exitB.Size = UDim2.new(0, 260, 0, 50)
exitB.Position = UDim2.new(0.5, -130, 1, -200)
exitB.BackgroundColor3 = Color3.fromRGB(200, 70, 40)
exitB.Font = Enum.Font.GothamBold
exitB.TextScaled = true
exitB.TextColor3 = Color3.new(1, 1, 1)
exitB.Text = "⬆️ Leave treadmill (jump)"
exitB.Visible = false
exitB.Parent = gui
corner(exitB, 12)

local function myBelt()
	local map = workspace:FindFirstChild("Map")
	return map and map:FindFirstChild("Belt" .. tostring(player:GetAttribute("Plot") or 0))
end

local function onBelt(root, belt)
	local rel = belt.CFrame:PointToObjectSpace(root.Position)
	return math.abs(rel.X) <= belt.Size.X / 2 + 0.5 and math.abs(rel.Z) <= belt.Size.Z / 2 + 0.5 and rel.Y > 0 and rel.Y < 7
end

local function stopRun(jumpOff)
	if not autoRun then
		return
	end
	autoRun = false
	exitB.Visible = false
	reenterAt = os.clock() + 1.5
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local belt = myBelt()
	if jumpOff and root and belt then
		local p = belt.Position + Vector3.new(0, 3.5, -5)
		root.CFrame = CFrame.lookAt(p, p + Vector3.new(1, 0, 0))
		root.AssemblyLinearVelocity = Vector3.new(0, 25, 0)
	end
end

-- Roda logo depois do controle padrão, assim o movimento automático prevalece
RunService:BindToRenderStep("EggTreadRun", Enum.RenderPriority.Input.Value + 1, function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local belt = myBelt()
	if not (root and hum and belt and hum.Health > 0) then
		stopRun(false)
		return
	end
	local on = onBelt(root, belt)
	if not autoRun then
		if on and os.clock() > reenterAt then
			autoRun = true
			exitB.Visible = true
			local p = Vector3.new(belt.Position.X - 1, root.Position.Y, belt.Position.Z)
			root.CFrame = CFrame.lookAt(p, p + Vector3.new(1, 0, 0))
			showToast("🏃 Running on the treadmill! Jump to leave.")
		end
	elseif not on then
		stopRun(false)
	else
		-- mantém o jogador perto do meio da lona (não encosta no painel)
		local ahead = root.Position.X - (belt.Position.X - 1)
		hum:Move(Vector3.new(math.clamp(1 - ahead * 0.4, 0.4, 1), 0, 0), false)
	end
end)

UserInputService.JumpRequest:Connect(function()
	stopRun(true)
end)
exitB.MouseButton1Click:Connect(function()
	stopRun(true)
end)
player.CharacterAdded:Connect(function()
	autoRun = false
	exitB.Visible = false
end)

-- Cada passo na esteira dá velocidade (o servidor confere se está na lona)
task.spawn(function()
	while true do
		task.wait(C.TREAD_STEP_INTERVAL)
		if autoRun then
			TreadStep:FireServer()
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
		banner.Text = ("🥚 All eggs reset in %d:%02d"):format(t // 60, t % 60)
		banner.BackgroundColor3 = t <= 10 and Color3.fromRGB(200, 60, 40) or Color3.fromRGB(60, 40, 110)
	end
end)
