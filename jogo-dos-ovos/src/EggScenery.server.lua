-- EggScenery (Script) -> ServerScriptService
-- Cenário decorativo leve para celular: iluminação, montanhas no horizonte e
-- enfeites temáticos em cada fase. Todos os enfeites são ancorados, sem colisão,
-- sem toque e sem consulta, para não atrapalhar quem corre e não pesar na física.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local C = require(ReplicatedStorage:WaitForChild("EggConfig"))
local map = workspace:WaitForChild("Map")
map:WaitForChild("Biome" .. #C.Biomes)

local BL = C.BIOME_LENGTH
local W = C.TRACK_WIDTH
local NB = #C.Biomes
local FLOOR = 1 -- altura do topo do chão
local rng = Random.new(2026)

---------------------------------------------------------------- Iluminação
Lighting.ClockTime = 14.5
Lighting.Brightness = 2.6
Lighting.Ambient = Color3.fromRGB(70, 70, 80)
Lighting.OutdoorAmbient = Color3.fromRGB(140, 140, 150)
Lighting.EnvironmentDiffuseScale = 0.6
Lighting.EnvironmentSpecularScale = 0.6
Lighting.GlobalShadows = true
Lighting.ShadowSoftness = 0.25

local function effect(class, name, props)
	local e = Lighting:FindFirstChild(name) or Instance.new(class)
	e.Name = name
	for k, v in pairs(props) do
		e[k] = v
	end
	e.Parent = Lighting
end
effect("Atmosphere", "EggAtmosphere", {
	Density = 0.28,
	Offset = 0.15,
	Color = Color3.fromRGB(200, 215, 235),
	Decay = Color3.fromRGB(110, 120, 150),
	Glare = 0.2,
	Haze = 1.2,
})
effect("ColorCorrectionEffect", "EggColor", { Saturation = 0.18, Contrast = 0.08, Brightness = 0.02 })
effect("BloomEffect", "EggBloom", { Intensity = 0.3, Size = 14, Threshold = 2.2 })
effect("SunRaysEffect", "EggSunRays", { Intensity = 0.04, Spread = 0.6 })

-- Paredes invisíveis (continuam bloqueando); o horizonte vira montanha
for _, w in ipairs(map:GetChildren()) do
	if w.Name == "SideWall" or w.Name == "EndWall" then
		w.Transparency = 1
	end
end

---------------------------------------------------------------- Peças
local scenery = workspace:FindFirstChild("Scenery")
if scenery then
	scenery:Destroy()
end
scenery = Instance.new("Folder")
scenery.Name = "Scenery"
scenery.Parent = workspace

local function P(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	if props.Shape then
		p.Shape = props.Shape
		props.Shape = nil
	end
	for k, v in pairs(props) do
		p[k] = v
	end
	p.Parent = scenery
	return p
end

local UP = CFrame.Angles(0, 0, math.rad(90)) -- cilindro em pé
local function yaw()
	return CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
end
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local function cyl(pos, h, d, color, mat, shadow)
	return P({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(h, d, d), CFrame = CFrame.new(pos + Vector3.new(0, h / 2, 0)) * UP,
		Color = color, Material = mat or Enum.Material.SmoothPlastic, CastShadow = shadow or false })
end
local function ball(pos, size, color, mat, shadow)
	return P({ Shape = Enum.PartType.Ball, Size = size, CFrame = CFrame.new(pos), Color = color,
		Material = mat or Enum.Material.SmoothPlastic, CastShadow = shadow or false })
end
local function block(cf, size, color, mat, shadow)
	return P({ Size = size, CFrame = cf, Color = color, Material = mat or Enum.Material.SmoothPlastic, CastShadow = shadow or false })
end

---------------------------------------------------------------- Enfeites
local function tree(pos, h, leaf, trunk, leafMat)
	cyl(pos, h, math.max(1, h * 0.12), trunk or rgb(110, 75, 45), Enum.Material.Wood, true)
	local r = h * 0.55
	ball(pos + Vector3.new(0, h, 0), Vector3.new(r * 2, r * 1.6, r * 2), leaf, leafMat or Enum.Material.Grass, true)
	ball(pos + Vector3.new(r * 0.5, h - r * 0.3, r * 0.3), Vector3.new(r * 1.3, r, r * 1.3), leaf, leafMat or Enum.Material.Grass)
end

local function pine(pos, h, leaf)
	cyl(pos, h * 0.35, math.max(0.8, h * 0.08), rgb(95, 65, 40), Enum.Material.Wood, true)
	for i = 0, 2 do
		local d = h * (0.7 - i * 0.2)
		local y = h * (0.3 + i * 0.25)
		P({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(h * 0.22, d, d), CFrame = CFrame.new(pos + Vector3.new(0, y, 0)) * UP,
			Color = leaf, Material = Enum.Material.Grass, CastShadow = i == 0 })
	end
	ball(pos + Vector3.new(0, h * 0.95, 0), Vector3.new(h * 0.18, h * 0.18, h * 0.18), rgb(245, 250, 255), Enum.Material.Snow)
end

local function bush(pos, s, color)
	ball(pos + Vector3.new(0, s * 0.35, 0), Vector3.new(s * 1.4, s, s * 1.2), color, Enum.Material.Grass)
end

local function flower(pos, color)
	cyl(pos, 1.4, 0.25, rgb(60, 150, 60))
	ball(pos + Vector3.new(0, 1.6, 0), Vector3.new(0.9, 0.5, 0.9), color, Enum.Material.Neon)
end

local function rock(pos, s, color, mat)
	block(CFrame.new(pos + Vector3.new(0, s * 0.3, 0)) * yaw() * CFrame.Angles(rng:NextNumber(-0.3, 0.3), 0, rng:NextNumber(-0.3, 0.3)),
		Vector3.new(s * rng:NextNumber(1, 1.6), s, s * rng:NextNumber(1, 1.4)), color, mat or Enum.Material.Slate, s > 4)
end

local function cactus(pos, h)
	local green = rgb(70, 140, 70)
	cyl(pos, h, 1.6, green, Enum.Material.Grass, true)
	for _, side in ipairs({ -1, 1 }) do
		if rng:NextNumber() < 0.75 then
			local y = h * rng:NextNumber(0.35, 0.6)
			block(CFrame.new(pos + Vector3.new(side * 1.4, y, 0)), Vector3.new(1.6, 1.1, 1.1), green, Enum.Material.Grass)
			cyl(pos + Vector3.new(side * 2.1, y, 0), h * 0.35, 1.1, green, Enum.Material.Grass)
		end
	end
end

local function puddle(pos, r, color)
	P({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, r * 2, r * 2), CFrame = CFrame.new(pos + Vector3.new(0, 0.12, 0)) * UP,
		Color = color, Material = Enum.Material.Glass, Transparency = 0.25, Reflectance = 0.15 })
end

local function deadTree(pos, h)
	local brown = rgb(80, 65, 45)
	cyl(pos, h, 1, brown, Enum.Material.Wood, true)
	for i = 1, 2 do
		local y = h * (0.5 + i * 0.15)
		block(CFrame.new(pos + Vector3.new(0, y, 0)) * yaw() * CFrame.Angles(0, 0, math.rad(50)) * CFrame.new(0, 1.5, 0),
			Vector3.new(0.6, 3.5, 0.6), brown, Enum.Material.Wood)
	end
end

local function mushroom(pos, s, cap)
	cyl(pos, s, s * 0.35, rgb(235, 225, 200))
	ball(pos + Vector3.new(0, s, 0), Vector3.new(s * 1.4, s * 0.6, s * 1.4), cap, Enum.Material.SmoothPlastic)
end

local function crystal(pos, h, color, glow)
	for i = 1, 3 do
		local hh = h * (i == 1 and 1 or rng:NextNumber(0.4, 0.7))
		block(CFrame.new(pos + Vector3.new(rng:NextNumber(-1.2, 1.2), hh / 2 - 0.3, rng:NextNumber(-1.2, 1.2)))
			* yaw() * CFrame.Angles(rng:NextNumber(-0.35, 0.35), 0, rng:NextNumber(-0.35, 0.35)),
			Vector3.new(hh * 0.28, hh, hh * 0.28), color, glow and Enum.Material.Neon or Enum.Material.Glass, i == 1)
	end
end

local function lavaPool(pos, r)
	P({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, r * 2, r * 2), CFrame = CFrame.new(pos + Vector3.new(0, 0.1, 0)) * UP,
		Color = rgb(255, 110, 20), Material = Enum.Material.Neon })
	P({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.6, r * 2 + 2, r * 2 + 2), CFrame = CFrame.new(pos) * UP,
		Color = rgb(40, 30, 30), Material = Enum.Material.Basalt })
end

local function cloud(pos, s, color)
	for i = 1, 3 do
		ball(pos + Vector3.new((i - 2) * s * 0.8, (i == 2) and s * 0.3 or 0, rng:NextNumber(-s * 0.3, s * 0.3)),
			Vector3.new(s * 1.6, s, s * 1.4), color or rgb(250, 250, 255), Enum.Material.SmoothPlastic)
	end
end

local function rod(pos, h)
	cyl(pos, h, 0.8, rgb(90, 95, 110), Enum.Material.Metal, true)
	ball(pos + Vector3.new(0, h + 0.6, 0), Vector3.new(1.6, 1.6, 1.6), rgb(120, 200, 255), Enum.Material.Neon)
end

local function column(pos, h, broken)
	local hh = broken and h * rng:NextNumber(0.4, 0.7) or h
	block(CFrame.new(pos + Vector3.new(0, 0.5, 0)), Vector3.new(4.4, 1, 4.4), rgb(240, 235, 225), Enum.Material.Marble)
	cyl(pos + Vector3.new(0, 1, 0), hh, 3.2, rgb(245, 240, 230), Enum.Material.Marble, true)
	if not broken then
		block(CFrame.new(pos + Vector3.new(0, hh + 1.5, 0)), Vector3.new(4.4, 1, 4.4), rgb(255, 205, 80), Enum.Material.Metal)
	end
end

local function floatRock(pos, s, color, glowColor)
	rock(pos, s, color, Enum.Material.Basalt)
	if glowColor then
		block(CFrame.new(pos + Vector3.new(0, s * 0.3, 0)) * yaw(), Vector3.new(s * 1.1, 0.3, 0.4), glowColor, Enum.Material.Neon)
	end
end

local function planet(pos, r, color)
	ball(pos, Vector3.new(r * 2, r * 2, r * 2), color, Enum.Material.Neon)
	if rng:NextNumber() < 0.5 then
		P({ Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, r * 3.4, r * 3.4),
			CFrame = CFrame.new(pos) * CFrame.Angles(rng:NextNumber(-0.5, 0.5), 0, math.rad(90) + rng:NextNumber(-0.5, 0.5)),
			Color = rgb(230, 220, 255), Material = Enum.Material.SmoothPlastic, Transparency = 0.5 })
	end
end

---------------------------------------------------------------- Posições
-- Mantém o centro (ninho, guardião e caminho de corrida) mais livre
local function spot(x0, centerFree)
	for _ = 1, 20 do
		local x = x0 + rng:NextNumber(5, BL - 5)
		local side = rng:NextNumber() < 0.5 and -1 or 1
		local z = side * rng:NextNumber(centerFree or 30, W / 2 - 4)
		local p = Vector3.new(x, FLOOR, z)
		local nest = Vector3.new(x0 + BL / 2, FLOOR, 0)
		local home = Vector3.new(x0 + BL / 2 + 22, FLOOR, 22)
		if (p - nest).Magnitude > 22 and (p - home).Magnitude > 14 then
			return p
		end
	end
	return Vector3.new(x0 + BL / 2, FLOOR, W / 2 - 6)
end

local function scatter(x0, n, fn, centerFree)
	for _ = 1, n do
		fn(spot(x0, centerFree))
	end
end

local function sky(x0, minY, maxY)
	return Vector3.new(x0 + rng:NextNumber(0, BL), rng:NextNumber(minY, maxY), rng:NextNumber(-W / 2, W / 2))
end

-- Montanhas fora das paredes, dando horizonte no lugar do vazio
local function mountains(x0, color, mat, snowCap)
	for _, side in ipairs({ -1, 1 }) do
		for i = 0, 2 do
			local s = rng:NextNumber(40, 55)
			local h = s * rng:NextNumber(0.3, 0.45)
			local pos = Vector3.new(x0 + 20 + i * 40, FLOOR - h * 0.2, side * (W / 2 + s * 0.4))
			ball(pos, Vector3.new(s, h, s), color, mat)
			if snowCap then
				ball(pos + Vector3.new(0, h * 0.25, 0), Vector3.new(s * 0.4, h * 0.35, s * 0.4), rgb(250, 252, 255), Enum.Material.Snow)
			end
		end
	end
end

---------------------------------------------------------------- Temas por fase
local themes = {}

themes["Meadow"] = function(x0)
	mountains(x0, rgb(90, 160, 80), Enum.Material.Grass)
	scatter(x0, 8, function(p) tree(p, rng:NextNumber(10, 15), rgb(80, 170, 70)) end, 35)
	scatter(x0, 6, function(p) bush(p, rng:NextNumber(3, 5), rgb(70, 150, 60)) end)
	local colors = { rgb(255, 90, 120), rgb(255, 220, 60), rgb(150, 120, 255), rgb(255, 255, 255) }
	scatter(x0, 14, function(p) flower(p, colors[rng:NextInteger(1, #colors)]) end, 14)
end

themes["Desert"] = function(x0)
	mountains(x0, rgb(215, 175, 110), Enum.Material.Sand)
	scatter(x0, 9, function(p) cactus(p, rng:NextNumber(6, 11)) end, 20)
	scatter(x0, 7, function(p) rock(p, rng:NextNumber(3, 7), rgb(200, 150, 100), Enum.Material.Sandstone) end)
	scatter(x0, 4, function(p)
		ball(p, Vector3.new(rng:NextNumber(18, 28), rng:NextNumber(4, 7), rng:NextNumber(14, 22)), rgb(232, 200, 135), Enum.Material.Sand)
	end, 45)
end

themes["Jungle"] = function(x0)
	mountains(x0, rgb(35, 100, 45), Enum.Material.Grass)
	scatter(x0, 10, function(p) tree(p, rng:NextNumber(16, 24), rgb(30, 120, 40), rgb(85, 60, 40)) end, 32)
	scatter(x0, 10, function(p) bush(p, rng:NextNumber(3, 6), rgb(40, 140, 50)) end, 18)
	scatter(x0, 6, function(p) flower(p, rgb(255, 120, 40)) end, 14)
end

themes["Swamp"] = function(x0)
	mountains(x0, rgb(70, 80, 50), Enum.Material.Mud)
	scatter(x0, 7, function(p) deadTree(p, rng:NextNumber(9, 14)) end, 28)
	scatter(x0, 7, function(p) puddle(p, rng:NextNumber(4, 8), rgb(70, 110, 80)) end, 16)
	scatter(x0, 8, function(p) mushroom(p, rng:NextNumber(1.5, 3), rgb(200, 60, 60)) end, 14)
	scatter(x0, 5, function(p) bush(p, rng:NextNumber(2, 4), rgb(85, 110, 50)) end)
end

themes["Ice"] = function(x0)
	mountains(x0, rgb(200, 220, 240), Enum.Material.Glacier, true)
	scatter(x0, 10, function(p) pine(p, rng:NextNumber(10, 16), rgb(40, 95, 70)) end, 30)
	scatter(x0, 6, function(p) crystal(p, rng:NextNumber(4, 7), rgb(170, 220, 255), false) end, 18)
	scatter(x0, 5, function(p) rock(p, rng:NextNumber(3, 5), rgb(230, 240, 250), Enum.Material.Snow) end)
end

themes["Crystal"] = function(x0)
	mountains(x0, rgb(110, 80, 150), Enum.Material.Slate)
	local colors = { rgb(190, 110, 255), rgb(110, 200, 255), rgb(255, 120, 220) }
	scatter(x0, 12, function(p) crystal(p, rng:NextNumber(6, 13), colors[rng:NextInteger(1, #colors)], rng:NextNumber() < 0.5) end, 22)
	scatter(x0, 6, function(p) rock(p, rng:NextNumber(3, 6), rgb(90, 70, 120), Enum.Material.Slate) end)
end

themes["Volcano"] = function(x0)
	mountains(x0, rgb(55, 40, 40), Enum.Material.Basalt)
	scatter(x0, 6, function(p) lavaPool(p, rng:NextNumber(4, 7)) end, 22)
	scatter(x0, 10, function(p) rock(p, rng:NextNumber(3, 8), rgb(45, 35, 35), Enum.Material.Basalt) end)
	scatter(x0, 4, function(p) deadTree(p, rng:NextNumber(7, 11)) end, 30)
end

themes["Storm"] = function(x0)
	mountains(x0, rgb(70, 75, 95), Enum.Material.Slate)
	scatter(x0, 7, function(p) rod(p, rng:NextNumber(10, 18)) end, 26)
	scatter(x0, 8, function(p) rock(p, rng:NextNumber(3, 7), rgb(80, 85, 100), Enum.Material.Slate) end)
	for _ = 1, 6 do
		cloud(sky(x0, 38, 55), rng:NextNumber(7, 11), rgb(110, 115, 130))
	end
end

themes["Abyss"] = function(x0)
	mountains(x0, rgb(25, 20, 35), Enum.Material.Basalt)
	scatter(x0, 8, function(p)
		local h = rng:NextNumber(12, 22)
		block(CFrame.new(p + Vector3.new(0, h / 2, 0)) * yaw(), Vector3.new(3, h, 3), rgb(35, 30, 50), Enum.Material.Basalt, true)
		block(CFrame.new(p + Vector3.new(0, h * 0.6, 0)) * yaw(), Vector3.new(3.2, 0.4, 3.2), rgb(160, 70, 255), Enum.Material.Neon)
	end, 26)
	for _ = 1, 8 do
		floatRock(sky(x0, 18, 40), rng:NextNumber(4, 8), rgb(35, 30, 50), rgb(160, 70, 255))
	end
	scatter(x0, 6, function(p) crystal(p, rng:NextNumber(3, 6), rgb(140, 60, 255), true) end, 16)
end

themes["Celestial"] = function(x0)
	mountains(x0, rgb(245, 240, 225), Enum.Material.Marble)
	scatter(x0, 10, function(p) column(p, rng:NextNumber(12, 18), rng:NextNumber() < 0.3) end, 26)
	for _ = 1, 8 do
		cloud(sky(x0, 30, 50), rng:NextNumber(6, 10))
	end
	scatter(x0, 8, function(p) flower(p, rgb(255, 215, 90)) end, 14)
end

themes["Cosmic"] = function(x0)
	mountains(x0, rgb(45, 30, 90), Enum.Material.Slate)
	local colors = { rgb(255, 120, 200), rgb(120, 200, 255), rgb(255, 200, 90), rgb(160, 110, 255) }
	for _ = 1, 6 do
		planet(sky(x0, 30, 60), rng:NextNumber(3, 8), colors[rng:NextInteger(1, #colors)])
	end
	for _ = 1, 25 do
		ball(sky(x0, 25, 70), Vector3.new(0.8, 0.8, 0.8), rgb(255, 255, 255), Enum.Material.Neon)
	end
	scatter(x0, 8, function(p) crystal(p, rng:NextNumber(4, 9), colors[rng:NextInteger(1, #colors)], true) end, 22)
end

for b, biome in ipairs(C.Biomes) do
	local fn = themes[biome.name]
	if fn then
		fn((b - 1) * BL)
	end
end

---------------------------------------------------------------- Área das bases
-- Montanhas atrás das bases e no fim do mapa
for _, side in ipairs({ -1, 1 }) do
	for i = 0, 1 do
		local s = rng:NextNumber(45, 60)
		ball(Vector3.new(-80 + i * 50, FLOOR - 3, side * (W / 2 + s * 0.4)), Vector3.new(s, s * 0.35, s), rgb(120, 170, 100), Enum.Material.Grass)
	end
end
for i = -2, 2 do
	local s = rng:NextNumber(45, 60)
	ball(Vector3.new(-100 - s * 0.4, FLOOR - 3, i * 40), Vector3.new(s, s * 0.35, s), rgb(110, 160, 95), Enum.Material.Grass)
	ball(Vector3.new(NB * BL + s * 0.4, FLOOR - 3, i * 40), Vector3.new(s, s * 0.35, s), rgb(45, 30, 90), Enum.Material.Slate)
end
-- Cordilheira contínua em volta de todo o mapa (duas camadas, sem buracos)
local ridgeStyle = {
	Meadow = { rgb(90, 160, 80), Enum.Material.Grass },
	Desert = { rgb(215, 175, 110), Enum.Material.Sand },
	Jungle = { rgb(35, 100, 45), Enum.Material.Grass },
	Swamp = { rgb(70, 80, 50), Enum.Material.Mud },
	Ice = { rgb(200, 220, 240), Enum.Material.Glacier, true },
	Crystal = { rgb(110, 80, 150), Enum.Material.Slate },
	Volcano = { rgb(55, 40, 40), Enum.Material.Basalt },
	Storm = { rgb(70, 75, 95), Enum.Material.Slate },
	Abyss = { rgb(25, 20, 35), Enum.Material.Basalt },
	Celestial = { rgb(245, 240, 225), Enum.Material.Marble },
	Cosmic = { rgb(45, 30, 90), Enum.Material.Slate },
}
local BASE_STYLE = { rgb(110, 160, 95), Enum.Material.Grass, true }
local function styleAt(x)
	if x < 0 then
		return BASE_STYLE
	end
	local b = math.clamp(math.floor(x / BL) + 1, 1, NB)
	return ridgeStyle[C.Biomes[b].name] or BASE_STYLE
end
-- size = largura, h = altura; o topo fica ~0.3*h acima do chão
local function peak(pos, size, h, style, snow)
	ball(Vector3.new(pos.X, FLOOR - h * 0.2, pos.Z), Vector3.new(size, h, size), style[1], style[2])
	if snow and style[3] then
		ball(Vector3.new(pos.X, FLOOR + h * 0.17, pos.Z), Vector3.new(size * 0.35, h * 0.3, size * 0.35), rgb(250, 252, 255), Enum.Material.Snow)
	end
end
local X0, X1 = -100, NB * BL
local Z1 = W / 2
-- Laterais: morros baixos colados à borda + montanhas distantes no horizonte
for x = X0 - 20, X1 + 20, 30 do
	for _, side in ipairs({ -1, 1 }) do
		local st = styleAt(x)
		local s = rng:NextNumber(40, 55)
		peak(Vector3.new(x + rng:NextNumber(-6, 6), 0, side * (Z1 + s * 0.4)), s, s * rng:NextNumber(0.3, 0.45), st)
		if rng:NextNumber() < 0.6 then
			local m = rng:NextNumber(90, 140)
			peak(Vector3.new(x + rng:NextNumber(-15, 15), 0, side * (Z1 + 170 + rng:NextNumber(0, 60))), m, m * rng:NextNumber(0.45, 0.7), st, true)
		end
	end
end
-- Atrás das bases e no fim do mapa
local endStyle = styleAt(X1 - 1)
for z = -Z1 - 40, Z1 + 40, 30 do
	local s = rng:NextNumber(40, 55)
	peak(Vector3.new(X0 - s * 0.4, 0, z + rng:NextNumber(-6, 6)), s, s * rng:NextNumber(0.3, 0.45), BASE_STYLE)
	peak(Vector3.new(X1 + s * 0.4, 0, z + rng:NextNumber(-6, 6)), s, s * rng:NextNumber(0.3, 0.45), endStyle)
	if rng:NextNumber() < 0.6 then
		local m = rng:NextNumber(90, 140)
		peak(Vector3.new(X0 - 170 - rng:NextNumber(0, 60), 0, z), m, m * rng:NextNumber(0.45, 0.7), BASE_STYLE, true)
		peak(Vector3.new(X1 + 170 + rng:NextNumber(0, 60), 0, z), m, m * rng:NextNumber(0.45, 0.7), endStyle, true)
	end
end

-- Paredes gigantes nas laterais (corredor fechado, como na referência docs/referencias/paredes-fechadas.png)
local WALL_H = 90
local GREEN = rgb(60, 200, 90)
local function wallSeg(x0, len, color, mat)
	local panels = math.max(1, math.floor(len / 20))
	local pl = len / panels
	for _, side in ipairs({ -1, 1 }) do
		for i = 0, panels - 1 do
			local c = (i % 2 == 0) and color or color:Lerp(Color3.new(0, 0, 0), 0.12)
			P({
				Name = "GiantWall",
				Size = Vector3.new(pl, WALL_H, 4),
				Position = Vector3.new(x0 + (i + 0.5) * pl, FLOOR + WALL_H / 2, side * (W / 2 + 2)),
				Color = c,
				Material = mat,
			})
		end
		-- borda verde no topo e faixa verde no pé da parede
		P({ Size = Vector3.new(len, 1.5, 6), Position = Vector3.new(x0 + len / 2, FLOOR + WALL_H + 0.75, side * (W / 2 + 2)), Color = GREEN, Material = Enum.Material.Grass })
		P({ Size = Vector3.new(len, 0.6, 3), Position = Vector3.new(x0 + len / 2, FLOOR + 0.3, side * (W / 2 - 1.5)), Color = GREEN, Material = Enum.Material.Grass })
	end
end
wallSeg(-100, 100, rgb(170, 170, 165), Enum.Material.Concrete) -- Free Zone
for b, biome in ipairs(C.Biomes) do
	wallSeg((b - 1) * BL, BL, biome.color:Lerp(Color3.new(0, 0, 0), 0.08), biome.floor)
end

-- Postes de luz entre as bases
for i = 0, C.PLOT_COUNT do
	local z = -90 + i * 30
	local pos = Vector3.new(-15, FLOOR, z)
	cyl(pos, 9, 0.6, rgb(50, 50, 55), Enum.Material.Metal)
	ball(pos + Vector3.new(0, 9.5, 0), Vector3.new(1.6, 1.6, 1.6), rgb(255, 230, 160), Enum.Material.Neon)
end

print("Scenery ready:", #scenery:GetChildren(), "parts")
