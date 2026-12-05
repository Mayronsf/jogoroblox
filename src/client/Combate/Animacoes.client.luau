--!strict
-- Animações dos golpes feitas no código (sem arquivo de animação para subir).
--
-- Cada tela anima TODOS os personagens: o servidor avisa (Remotos.Animar) quem usou qual
-- tecla, e aqui as juntas R15 (ombros, cotovelos, cintura, pescoço) ganham uma pose por
-- cima da animação normal de andar. A pose entra rápido, segura e sai suave.
--
-- Poses que duram enquanto um atributo está ligado: Bloqueando, Carregando, Canalizando,
-- Voando. Poses de um golpe só: soco (alterna os braços, o 3º é gancho), pesado,
-- lançar (mão estendida), invocar (braços para cima), investida e apanhar.
--
-- Em primeira pessoa os braços do próprio jogador continuam visíveis, para ver os socos.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local jogador = Players.LocalPlayer
local remAnimar = ReplicatedStorage:WaitForChild("CombateRemotos"):WaitForChild("Animar") :: RemoteEvent

local rad = math.rad
local function ang(x: number, y: number, z: number): CFrame
	return CFrame.Angles(rad(x), rad(y), rad(z))
end

-- Juntas usadas (nome do Motor6D -> parte onde ele fica no R15)
local JUNTAS = {
	OmbroD = { "RightUpperArm", "RightShoulder" },
	CotoveloD = { "RightLowerArm", "RightElbow" },
	OmbroE = { "LeftUpperArm", "LeftShoulder" },
	CotoveloE = { "LeftLowerArm", "LeftElbow" },
	Cintura = { "UpperTorso", "Waist" },
	Pescoco = { "Head", "Neck" },
}

type Pose = { [string]: CFrame }

-- Poses (rotação de cada junta). Ombro +X = braço para a frente.
local POSES: { [string]: Pose } = {
	socoD = { OmbroD = ang(90, 0, 0), Cintura = ang(0, -25, 0), OmbroE = ang(20, 0, 0) },
	socoE = { OmbroE = ang(90, 0, 0), Cintura = ang(0, 25, 0), OmbroD = ang(20, 0, 0) },
	gancho = { OmbroD = ang(150, 0, 0), CotoveloD = ang(30, 0, 0), Cintura = ang(-12, -20, 0) },
	preparo = { OmbroD = ang(-45, 0, 25), CotoveloD = ang(60, 0, 0), Cintura = ang(0, 40, 0) },
	pesado = { OmbroD = ang(105, 0, -10), Cintura = ang(-15, -45, 0), OmbroE = ang(-20, 0, 0) },
	lancar = { OmbroD = ang(90, 0, 0), Cintura = ang(0, -15, 0) },
	canalizar = { OmbroD = ang(90, 0, 0), OmbroE = ang(75, 0, 20), Cintura = ang(0, -10, 0) },
	invocar = { OmbroD = ang(160, 0, -15), OmbroE = ang(160, 0, 15), Cintura = ang(10, 0, 0), Pescoco = ang(15, 0, 0) },
	investida = { Cintura = ang(-25, 0, 0), OmbroD = ang(-35, 0, 0), OmbroE = ang(-35, 0, 0) },
	-- guarda na frente do rosto: braços para a frente e antebraços em pé
	bloqueio = {
		OmbroD = ang(100, 0, -40),
		CotoveloD = ang(95, 0, 0),
		OmbroE = ang(100, 0, 40),
		CotoveloE = ang(95, 0, 0),
		Cintura = ang(6, 0, 0),
	},
	voo = { Cintura = ang(-18, 0, 0), OmbroD = ang(-25, 0, 10), OmbroE = ang(-25, 0, -10) },
	apanhar = { Cintura = ang(14, 0, 0), Pescoco = ang(18, 0, 0), OmbroD = ang(25, 0, 20), OmbroE = ang(25, 0, -20) },
}

-- Duração (s) das poses de um golpe só
local DURACAO: { [string]: number } = {
	socoD = 0.22,
	socoE = 0.22,
	gancho = 0.3,
	pesado = 0.35,
	lancar = 0.35,
	invocar = 0.6,
	investida = 0.4,
	apanhar = 0.2,
}

-- R6 (avatar de bloco): só ombros e pescoço; o eixo do ombro é outro
local JUNTAS_R6 = {
	OmbroD = { "Torso", "Right Shoulder" },
	OmbroE = { "Torso", "Left Shoulder" },
	Pescoco = { "Torso", "Neck" },
}

-- Converte a pose do R15 para o R6: o "braço para a frente" do R6 gira no eixo Z.
local function paraR6(nome: string, cf: CFrame): CFrame
	local x, y, z = cf:ToEulerAnglesXYZ()
	if nome == "OmbroD" then
		return CFrame.Angles(-z, y, x)
	elseif nome == "OmbroE" then
		return CFrame.Angles(z, y, -x)
	elseif nome == "Pescoco" then
		return CFrame.Angles(-x, z, y)
	end
	return cf
end

-- Junta: Motor6D (rig antigo, gira pelo C0) ou AnimationConstraint (rig novo do Roblox,
-- gira pelo CFrame do Attachment0). Nos dois o "original" é o encaixe parado.
type Junta = { aplicar: (CFrame) -> (), vivo: () -> boolean, original: CFrame, atual: CFrame }

local function criarJunta(j: Instance): Junta?
	if j:IsA("Motor6D") then
		local original = j.C0
		return {
			aplicar = function(cf: CFrame)
				j.C0 = original * cf
			end,
			vivo = function()
				return j.Parent ~= nil
			end,
			original = original,
			atual = CFrame.identity,
		}
	elseif j:IsA("AnimationConstraint") and j.Attachment0 then
		local a0 = j.Attachment0 :: Attachment
		local original = a0.CFrame
		return {
			aplicar = function(cf: CFrame)
				a0.CFrame = original * cf
			end,
			vivo = function()
				return a0.Parent ~= nil
			end,
			original = original,
			atual = CFrame.identity,
		}
	end
	return nil
end
type Estado = {
	juntas: { [string]: Junta },
	r6: boolean,
	unica: string?, -- pose de um golpe só
	unicaAte: number,
	segurando: string?, -- pose enquanto segura uma tecla
	socos: number,
	vida: number,
	conexoes: { RBXScriptConnection },
}

local estados: { [Model]: Estado } = {}

local function soltar(m: Model)
	local e = estados[m]
	if not e then
		return
	end
	for _, j in pairs(e.juntas) do
		if j.vivo() then
			j.aplicar(CFrame.identity)
		end
	end
	for _, c in ipairs(e.conexoes) do
		c:Disconnect()
	end
	estados[m] = nil
end

local function preparar(m: Model): Estado?
	local atual = estados[m]
	if atual then
		return atual
	end
	local h = m:FindFirstChildOfClass("Humanoid")
	if not h then
		return nil
	end
	local juntas: { [string]: Junta } = {}
	local alguma = false
	local r6 = h.RigType == Enum.HumanoidRigType.R6
	for nome, info in pairs(if r6 then JUNTAS_R6 else JUNTAS) do
		local parte = m:FindFirstChild(info[1])
		local inst = parte and parte:FindFirstChild(info[2])
		local junta = inst and criarJunta(inst)
		if junta then
			juntas[nome] = junta
			alguma = true
		end
	end
	if not alguma then
		return nil -- robôs, servos: nada a animar
	end
	local e: Estado = {
		juntas = juntas,
		r6 = r6,
		unica = nil,
		unicaAte = 0,
		segurando = nil,
		socos = 0,
		vida = h.Health,
		conexoes = {},
	}
	estados[m] = e
	-- apanhou: recua um pouco
	table.insert(
		e.conexoes,
		h.HealthChanged:Connect(function(v)
			if v < e.vida - 3 and v > 0 and not e.unica then
				e.unica = "apanhar"
				e.unicaAte = os.clock() + DURACAO.apanhar
			end
			e.vida = v
		end)
	)
	table.insert(
		e.conexoes,
		m.AncestryChanged:Connect(function()
			if not m:IsDescendantOf(workspace) then
				soltar(m)
			end
		end)
	)
	return e
end

local function tocar(e: Estado, pose: string, duracao: number?)
	e.unica = pose
	e.unicaAte = os.clock() + (duracao or DURACAO[pose] or 0.3)
end

-- O que cada tecla anima
local function aoAnimar(m: Instance?, tecla: string, fase: string)
	if not m or not m:IsA("Model") then
		return
	end
	local e = preparar(m)
	if not e then
		return
	end
	if fase == "fim" then
		if e.segurando == "preparo" then
			-- soltou o clique carregado / pesado: golpe
			tocar(e, "pesado")
		end
		e.segurando = nil
		return
	end
	local segurar = fase == "inicio"
	if tecla == "Clique" then
		if segurar then
			e.segurando = "preparo"
		else
			e.socos = e.socos % 3 + 1
			tocar(e, if e.socos == 3 then "gancho" elseif e.socos == 2 then "socoE" else "socoD")
		end
	elseif tecla == "Pesado" then
		-- preparo de 0,3 s e depois o golpe
		tocar(e, "preparo", 0.3)
		task.delay(0.3, function()
			if estados[m] == e then
				tocar(e, "pesado")
			end
		end)
	elseif tecla == "Shift" then
		tocar(e, "investida")
	elseif tecla == "R" or tecla == "G" then
		if segurar then
			e.segurando = "invocar"
		else
			tocar(e, "invocar")
		end
	else
		if segurar then
			e.segurando = "canalizar"
		else
			tocar(e, "lancar")
		end
	end
end

remAnimar.OnClientEvent:Connect(aoAnimar)

-- aviso no Output: mostra se o próprio personagem está sendo animado
local avisado = false
remAnimar.OnClientEvent:Connect(function(m)
	if avisado or m ~= jogador.Character then
		return
	end
	avisado = true
	local e = estados[m :: Model]
	if not e then
		warn("[Animacoes] seu personagem não tem juntas R15/R6 conhecidas; nada a animar")
	else
		print("[Animacoes] animando seu personagem (" .. (if e.r6 then "R6" else "R15") .. ")")
	end
end)

-- Pose de agora para um personagem
local function poseAtual(m: Model, e: Estado): Pose?
	local t = os.clock()
	if e.unica and t < e.unicaAte then
		return POSES[e.unica]
	end
	e.unica = nil
	if e.segurando then
		return POSES[e.segurando]
	end
	if m:GetAttribute("Bloqueando") == true then
		return POSES.bloqueio
	end
	if m:GetAttribute("Carregando") == true then
		return POSES.preparo
	end
	if m:GetAttribute("Canalizando") == true then
		return POSES.canalizar
	end
	if m:GetAttribute("Voando") == true then
		return POSES.voo
	end
	return nil
end

local BRACOS = {
	"RightUpperArm",
	"RightLowerArm",
	"RightHand",
	"LeftUpperArm",
	"LeftLowerArm",
	"LeftHand",
	"Right Arm", -- R6
	"Left Arm",
}

RunService.RenderStepped:Connect(function(dt)
	-- personagens com pose parada (bloqueio, voo...) também entram, mesmo sem golpe
	for _, p in ipairs(Players:GetPlayers()) do
		local c = p.Character
		if c and c:GetAttribute("PersonagemId") ~= nil and not estados[c] then
			preparar(c)
		end
	end

	local rapidez = 1 - math.exp(-dt * 22) -- entra rápido
	local volta = 1 - math.exp(-dt * 10) -- sai mais devagar
	for m, e in pairs(estados) do
		local pose = poseAtual(m, e)
		for nome, j in pairs(e.juntas) do
			local alvo = if pose then pose[nome] or CFrame.identity else CFrame.identity
			if e.r6 then
				alvo = paraR6(nome, alvo)
			end
			local a = if pose and pose[nome] then rapidez else volta
			j.atual = j.atual:Lerp(alvo, a)
			if j.vivo() then
				j.aplicar(j.atual)
			end
		end
	end

end)

-- Primeira pessoa: a câmera do Roblox esconde o corpo todo quadro; isto roda DEPOIS dela
-- e deixa os braços do próprio jogador aparecerem.
RunService:BindToRenderStep("BracosVisiveis", Enum.RenderPriority.Camera.Value + 10, function()
	local eu = jogador.Character
	if not eu or jogador.CameraMode ~= Enum.CameraMode.LockFirstPerson then
		return
	end
	for _, nome in ipairs(BRACOS) do
		local parte = eu:FindFirstChild(nome)
		if parte and parte:IsA("BasePart") then
			parte.LocalTransparencyModifier = 0
		end
	end
end)
