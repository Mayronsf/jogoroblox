--!strict
-- Servos de Ferro do Soberano: robôs pequenos que correm atrás do herói mais perto e
-- batem nele. A servo-bomba corre mais rápido e explode quando chega.

local CollectionService = game:GetService("CollectionService")
local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Alvos = require(script.Parent.Alvos)
local Dano = require(script.Parent.Dano)
local Efeitos = require(script.Parent.Efeitos)
local Sons = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Sons"))

local Servos = {}

local VERDE = Color3.fromRGB(90, 230, 120)
local VERMELHO = Color3.fromRGB(255, 70, 50)
local METAL = Color3.fromRGB(70, 78, 70)
local ESCURO = Color3.fromRGB(35, 40, 36)

-- servo -> Soberano que chamou (para o roubo de poder contar abates dos servos)
local donos: { [Model]: Model } = {}

function Servos.donoDe(m: Model): Model?
	return donos[m]
end

-- Corpo do robô. Frente para -Z, raiz a 3 studs do chão.
local function montar(nome: string, cor: Color3, vida: number, velocidade: number): (Model, Humanoid, BasePart)
	local m = Instance.new("Model")
	m.Name = nome

	local raiz = Instance.new("Part")
	raiz.Name = "HumanoidRootPart"
	raiz.Size = Vector3.new(2, 2, 1)
	raiz.Transparency = 1
	raiz.CanCollide = false
	raiz.Parent = m
	m.PrimaryPart = raiz

	local function bloco(n: string, tamanho: Vector3, offset: Vector3, c: Color3, neon: boolean?): Part
		local p = Instance.new("Part")
		p.Name = n
		p.Size = tamanho
		p.Color = c
		p.Material = if neon then Enum.Material.Neon else Enum.Material.Metal
		p.CanCollide = false
		p.Massless = true
		p.CFrame = raiz.CFrame * CFrame.new(offset)
		local w = Instance.new("WeldConstraint")
		w.Part0 = raiz
		w.Part1 = p
		w.Parent = p
		p.Parent = m
		return p
	end
	bloco("Torso", Vector3.new(1.8, 1.8, 1.1), Vector3.new(0, 0.2, 0), METAL)
	bloco("Nucleo", Vector3.new(0.5, 0.5, 0.12), Vector3.new(0, 0.35, -0.6), cor, true)
	bloco("Head", Vector3.new(1.1, 0.9, 1), Vector3.new(0, 1.6, 0), METAL)
	bloco("Visor", Vector3.new(0.85, 0.16, 0.1), Vector3.new(0, 1.65, -0.52), cor, true)
	for _, x in ipairs({ -1.2, 1.2 }) do
		bloco("Braco", Vector3.new(0.55, 1.6, 0.6), Vector3.new(x, 0, 0), ESCURO)
	end
	for _, x in ipairs({ -0.45, 0.45 }) do
		bloco("Perna", Vector3.new(0.6, 1.9, 0.7), Vector3.new(x, -1.9, 0), ESCURO)
	end

	local h = Instance.new("Humanoid")
	h.HipHeight = 2.9
	h.MaxHealth = vida
	h.Health = vida
	h.WalkSpeed = velocidade
	h.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	h.RequiresNeck = false
	h.BreakJointsOnDeath = false
	h.Parent = m

	m:SetAttribute("Lado", "Vilao")
	m:SetAttribute("Altura", 5)
	m:SetAttribute("Servo", true)
	return m, h, raiz
end

local function colocar(m: Model, raiz: BasePart, pos: Vector3, olhar: Vector3)
	-- procura o chão para não nascer dentro de nada
	local params = Alvos.parametros({ m })
	local chao = workspace:Raycast(pos + Vector3.new(0, 6, 0), Vector3.new(0, -20, 0), params)
	local base = if chao then chao.Position else pos
	local p = base + Vector3.new(0, 3.1, 0)
	local dir = (olhar - p) * Vector3.new(1, 0, 1)
	m:PivotTo(if dir.Magnitude > 0.1 then CFrame.lookAt(p, p + dir) else CFrame.new(p))
	m.Parent = workspace
	pcall(function()
		raiz:SetNetworkOwner(nil) -- o servidor move os servos
	end)
	CollectionService:AddTag(m, "Personagem")
end

local function maisPerto(m: Model, alcance: number): Model?
	local r = Alvos.raiz(m)
	if not r then
		return nil
	end
	local melhor, melhorDist = nil, alcance
	for _, outro in ipairs(Alvos.todos()) do
		if Alvos.inimigos(m, outro) and not outro:GetAttribute("Servo") then
			local ro = Alvos.raiz(outro)
			if ro then
				local d = (ro.Position - r.Position).Magnitude
				if d < melhorDist then
					melhor, melhorDist = outro, d
				end
			end
		end
	end
	return melhor
end

local function sumir(m: Model, cor: Color3)
	local r = Alvos.raiz(m)
	if r then
		Efeitos.explosao(r.Position, 3, cor, 0.3)
	end
	donos[m] = nil
	Debris:AddItem(m, 0.05)
end

-- Servo comum: persegue e bate.
function Servos.criar(dono: Model, pos: Vector3, def: { [string]: any })
	local m, h, raiz = montar("Servo de Ferro", VERDE, def.vidaServo, 20)
	m:SetAttribute("PersonagemNome", "Servo de Ferro")
	donos[m] = dono
	colocar(m, raiz, pos, pos + (pos - (Alvos.raiz(dono) :: BasePart).Position))
	Efeitos.explosao(raiz.Position, 3, VERDE, 0.35)

	h.Died:Once(function()
		Sons.tocar("metal_acerto", raiz.Position)
		sumir(m, VERDE)
	end)

	task.spawn(function()
		local fim = os.clock() + def.duracaoServo
		local proximoGolpe = 0
		while m.Parent and h.Health > 0 and os.clock() < fim and Alvos.vivo(dono) do
			local alvo = maisPerto(m, 140)
			local ra = alvo and Alvos.raiz(alvo)
			if alvo and ra then
				local dist = (ra.Position - raiz.Position).Magnitude
				if dist > 4.5 then
					h:MoveTo(ra.Position)
				else
					h:MoveTo(raiz.Position)
					local t = os.clock()
					if t >= proximoGolpe then
						proximoGolpe = t + 1
						Dano.aplicar(m, alvo, def.danoServo, { semCombo = true })
						Sons.tocar("soco", ra.Position, 0.7)
						Efeitos.explosao(ra.Position, 1.5, VERDE, 0.15)
					end
				end
			end
			task.wait(0.25)
		end
		if m.Parent and h.Health > 0 then
			sumir(m, VERDE)
		end
	end)
	return m
end

-- Servo-bomba: corre até o alvo (ou o herói mais perto) e explode.
function Servos.bomba(dono: Model, pos: Vector3, alvoInicial: Model?, def: { [string]: any })
	local m, h, raiz = montar("Servo-bomba", VERMELHO, 40, 30)
	m:SetAttribute("PersonagemNome", "Servo-bomba")
	donos[m] = dono
	colocar(m, raiz, pos, pos + (pos - (Alvos.raiz(dono) :: BasePart).Position))

	local explodiu = false
	local function explodir()
		if explodiu then
			return
		end
		explodiu = true
		local centro = raiz.Position
		Efeitos.explosao(centro, def.raioBomba, VERMELHO, 0.45)
		Sons.tocar("explosao", centro)
		if Alvos.vivo(dono) then
			for _, a in ipairs(Alvos.naEsfera(centro, def.raioBomba, dono)) do
				Dano.aplicar(dono, a, def.danoBomba)
				local r = Alvos.raiz(a)
				if r then
					local fora = (r.Position - centro) * Vector3.new(1, 0, 1)
					local dir = if fora.Magnitude > 0.1 then fora.Unit else Vector3.zero
					Efeitos.impulso(a, dir * 50 + Vector3.new(0, 30, 0), 0.2)
				end
			end
		end
		sumir(m, VERMELHO)
	end
	h.Died:Once(explodir)

	task.spawn(function()
		local fim = os.clock() + 6
		local alvo = alvoInicial
		local piscar = false
		while m.Parent and not explodiu and os.clock() < fim do
			if not alvo or not Alvos.vivo(alvo) then
				alvo = maisPerto(m, 160)
			end
			local ra = alvo and Alvos.raiz(alvo)
			if ra then
				if (ra.Position - raiz.Position).Magnitude < 5 then
					break
				end
				h:MoveTo(ra.Position)
			end
			piscar = not piscar
			local visor = m:FindFirstChild("Nucleo") :: BasePart?
			if visor then
				visor.Color = if piscar then Color3.new(1, 1, 1) else VERMELHO
			end
			task.wait(0.15)
		end
		explodir()
	end)
	return m
end

return Servos
