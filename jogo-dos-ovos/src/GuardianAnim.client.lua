-- GuardianAnim: toca as animações dos guardiões no cliente.
-- O servidor (EggMain) marca o modelo com a tag "AnimGuardian" e os atributos:
--   GuardName (chave em EggConfig.GuardAnims), GAnim (idle/walk/run/defeat), GAttack (contador de golpes).
-- As animações são pré-carregadas e as contínuas ficam sempre tocando (peso ~0),
-- assim a troca é suave e não aparece a pose em T.
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local C = require(ReplicatedStorage:WaitForChild("EggConfig"))
local LOOPS = { "idle", "walk", "run" }
local FADE = 0.25

local function setup(m)
	local ids = C.GuardAnims and C.GuardAnims[m:GetAttribute("GuardName")]
	if not ids then
		return
	end
	local ctrl = m:FindFirstChildWhichIsA("AnimationController", true)
	if not ctrl then
		return
	end
	local animator = ctrl:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = ctrl
	end

	local anims, list = {}, {}
	for key, id in pairs(ids) do
		local a = Instance.new("Animation")
		a.AnimationId = "rbxassetid://" .. id
		anims[key] = a
		table.insert(list, a)
	end
	pcall(function()
		ContentProvider:PreloadAsync(list)
	end)
	if not m.Parent then
		return
	end

	local tracks = {}
	for key, a in pairs(anims) do
		local ok, tr = pcall(function()
			return animator:LoadAnimation(a)
		end)
		if ok and tr then
			local loop = (key == "idle" or key == "walk" or key == "run")
			tr.Looped = loop
			tr.Priority = loop and Enum.AnimationPriority.Movement or Enum.AnimationPriority.Action
			tracks[key] = tr
		end
	end
	for _, k in ipairs(LOOPS) do
		if tracks[k] then
			tracks[k]:Play(0, 0.001)
		end
	end

	local cur
	local function apply()
		local key = m:GetAttribute("GAnim") or "idle"
		if key == cur then
			return
		end
		cur = key
		local d = tracks.defeat
		if key == "defeat" and d then
			for _, k in ipairs(LOOPS) do
				if tracks[k] then
					tracks[k]:AdjustWeight(0.001, FADE)
				end
			end
			d:Play(0.15, 1, 1)
			task.spawn(function()
				-- fica caído no último quadro até reviver
				while cur == "defeat" and d.IsPlaying do
					if d.Length > 0 and d.TimePosition >= d.Length - 0.12 then
						d:AdjustSpeed(0)
						break
					end
					task.wait()
				end
			end)
			return
		end
		if d and d.IsPlaying then
			d:Stop(FADE)
		end
		-- sem animação de andar: usa a corrida mais devagar
		local speed = 1
		if key == "walk" and not tracks.walk and tracks.run then
			key, speed = "run", 0.55
		end
		if not tracks[key] then
			key = "idle"
		end
		for _, k in ipairs(LOOPS) do
			local tr = tracks[k]
			if tr then
				tr:AdjustWeight(k == key and 1 or 0.001, FADE)
				if k == key then
					tr:AdjustSpeed(speed)
				end
			end
		end
	end
	apply()
	m:GetAttributeChangedSignal("GAnim"):Connect(apply)
	m:GetAttributeChangedSignal("GAttack"):Connect(function()
		local a = tracks.attack
		if a and cur ~= "defeat" then
			a:Play(0.05, 1, 1.6)
		end
	end)
end

CollectionService:GetInstanceAddedSignal("AnimGuardian"):Connect(function(m)
	task.spawn(setup, m)
end)
for _, m in ipairs(CollectionService:GetTagged("AnimGuardian")) do
	task.spawn(setup, m)
end
