--!strict
-- Teclas de combate. Toque rápido = golpe normal; segurar mais de 0,3 s = versão segurando.
--   Clique: combo (segurar: carregado)   Q E R C V G X F: golpes do personagem
--   Shift: esquiva (no vilão, investida)
-- No celular, os botões aparecem sozinhos na tela (ContextActionService).

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Sons = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Sons"))
local Movimento = require(script.Parent:WaitForChild("Movimento"))
local Mira = require(script.Parent:WaitForChild("Mira"))

local remotos = ReplicatedStorage:WaitForChild("CombateRemotos")
local remGolpe = remotos:WaitForChild("Golpe") :: RemoteEvent
local remMira = remotos:WaitForChild("Mira") :: UnreliableRemoteEvent
local remImpulso = remotos:WaitForChild("Impulso") :: RemoteEvent

local jogador = Players.LocalPlayer
local camera = workspace.CurrentCamera

local TECLAS: { [string]: { Enum.KeyCode | Enum.UserInputType } } = {
	Clique = { Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2 },
	Shift = { Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonB },
	Q = { Enum.KeyCode.Q, Enum.KeyCode.ButtonX },
	E = { Enum.KeyCode.E, Enum.KeyCode.ButtonY },
	R = { Enum.KeyCode.R, Enum.KeyCode.ButtonR1 },
	C = { Enum.KeyCode.C, Enum.KeyCode.ButtonL1 },
	V = { Enum.KeyCode.V, Enum.KeyCode.DPadUp },
	G = { Enum.KeyCode.G, Enum.KeyCode.DPadRight },
	X = { Enum.KeyCode.X, Enum.KeyCode.DPadDown },
	Pesado = { Enum.UserInputType.MouseButton2, Enum.KeyCode.ButtonL2 },
}

local COMUM: { [string]: { [string]: any } } = {
	Clique = { nome = "Golpe", segurar = "Carregado" },
	Shift = { nome = "Esquiva" },
	Pesado = { nome = "Pesado" },
}

-- Bloqueio (F / L3): segura para defender. Fica fora do sistema de golpes porque é
-- instantâneo e não tem recarga; o servidor cuida da guarda.
local remBloqueio = ReplicatedStorage:WaitForChild("CombateRemotos"):WaitForChild("Bloqueio") :: RemoteEvent
local bloqueando = false
local function bloquear(ligar: boolean)
	if ligar == bloqueando then
		return
	end
	bloqueando = ligar
	remBloqueio:FireServer(ligar)
end

-- Mira ----------------------------------------------------------------------------------

local function paramsMira(): RaycastParams
	local p = RaycastParams.new()
	p.FilterType = Enum.RaycastFilterType.Exclude
	local ignorar: { Instance } = {}
	if jogador.Character then
		table.insert(ignorar, jogador.Character)
	end
	local efeitos = workspace:FindFirstChild("Efeitos")
	if efeitos then
		table.insert(ignorar, efeitos)
	end
	p.FilterDescendantsInstances = ignorar
	return p
end

-- Ponto do mundo para onde o jogador mira: o mouse no PC, o centro da tela no celular/controle.
local function mira(): Vector3
	-- mira travada: vai direto no alvo
	local travada = Mira.posicaoTravada()
	if travada then
		return travada
	end
	local tipo = UserInputService:GetLastInputType()
	local usarCentro = tipo == Enum.UserInputType.Touch
		or tipo == Enum.UserInputType.Gamepad1
		or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
	local raio: Ray
	if usarCentro then
		local v = camera.ViewportSize
		raio = camera:ViewportPointToRay(v.X / 2, v.Y / 2)
	else
		local m = UserInputService:GetMouseLocation()
		raio = camera:ViewportPointToRay(m.X, m.Y)
	end
	local bate = workspace:Raycast(raio.Origin, raio.Direction * 500, paramsMira())
	return if bate then bate.Position else raio.Origin + raio.Direction * 500
end

-- Estado --------------------------------------------------------------------------------

local function personagemId(): string?
	local c = jogador.Character
	local id = c and c:GetAttribute("PersonagemId")
	return if typeof(id) == "string" then id else nil
end

local function defDe(tecla: string): { [string]: any }?
	local kit = Balanceamento.kit(personagemId())
	return kit[tecla] or COMUM[tecla]
end

local function travado(): boolean
	local c = jogador.Character
	if not c then
		return true
	end
	local h = c:FindFirstChildOfClass("Humanoid")
	return not h or h.Health <= 0 or c:GetAttribute("Atordoado") == true
end

-- Esquiva (heróis) ---------------------------------------------------------------------

local esquivaLocalAte = 0

local function esquivar()
	local c = jogador.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local raiz = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not h or not raiz or c:GetAttribute("Preso") == true then
		return
	end
	local agora = os.clock()
	local prontoEm = jogador:GetAttribute("ProntoEm_Shift")
	if agora < esquivaLocalAte or (typeof(prontoEm) == "number" and prontoEm > workspace:GetServerTimeNow()) then
		return
	end
	esquivaLocalAte = agora + Balanceamento.ESQUIVA.recarga
	Sons.tocar("esquiva")
	local dir = h.MoveDirection
	if dir.Magnitude < 0.1 then
		dir = raiz.CFrame.LookVector
	end
	dir = (dir * Vector3.new(1, 0, 1)).Unit
	Movimento.impulso(dir * Balanceamento.ESQUIVA.velocidade, Balanceamento.ESQUIVA.duracao)
	remGolpe:FireServer("Shift", "toque", mira())
end

-- Toque x segurar -------------------------------------------------------------------------

type Aperto = { id: number, segurando: boolean }
local apertos: { [string]: Aperto } = {}
local contador = 0

local function enviarMiraEnquantoSegura(tecla: string, id: number)
	task.spawn(function()
		while true do
			local a = apertos[tecla]
			if not a or a.id ~= id then
				break
			end
			remMira:FireServer(mira())
			task.wait(0.1)
		end
	end)
end

local function aoApertar(tecla: string)
	if travado() or jogador:GetAttribute("MenuAberto") then
		return
	end
	-- Shift: esquiva local nos heróis; o vilão tem golpe próprio no servidor
	if tecla == "Shift" then
		local kit = Balanceamento.kit(personagemId())
		if not kit.Shift then
			esquivar()
			return
		end
	end
	local def = defDe(tecla)
	if not def then
		return
	end
	if not def.segurar then
		remGolpe:FireServer(tecla, "toque", mira())
		return
	end
	contador += 1
	local id = contador
	apertos[tecla] = { id = id, segurando = false }
	task.delay(Balanceamento.TEMPO_SEGURAR, function()
		local a = apertos[tecla]
		if a and a.id == id then
			a.segurando = true
			remGolpe:FireServer(tecla, "inicio", mira())
			enviarMiraEnquantoSegura(tecla, id)
		end
	end)
end

local function aoSoltar(tecla: string)
	local a = apertos[tecla]
	if not a then
		return
	end
	apertos[tecla] = nil
	if a.segurando then
		remGolpe:FireServer(tecla, "fim", mira())
	else
		remGolpe:FireServer(tecla, "toque", mira())
	end
end

-- Ligação das teclas ------------------------------------------------------------------

local ligadas: { string } = {}

local function acao(nome: string, estado: Enum.UserInputState, _input: InputObject): Enum.ContextActionResult
	local tecla = string.sub(nome, 7) -- "Golpe_Q" -> "Q"
	if estado == Enum.UserInputState.Begin then
		aoApertar(tecla)
	elseif estado == Enum.UserInputState.End or estado == Enum.UserInputState.Cancel then
		aoSoltar(tecla)
	end
	-- o clique segue para a interface e para a câmera; as outras teclas ficam só aqui
	return if tecla == "Clique" then Enum.ContextActionResult.Pass else Enum.ContextActionResult.Sink
end

local function religar()
	for _, nome in ipairs(ligadas) do
		ContextActionService:UnbindAction(nome)
	end
	table.clear(ligadas)
	table.clear(apertos)
	bloquear(false)
	ContextActionService:UnbindAction("Bloqueio")
	-- sem personagem escolhido (lobby) não liga nenhuma tecla de combate
	if not personagemId() then
		return
	end
	local kit = Balanceamento.kit(personagemId())
	for tecla, entradas in pairs(TECLAS) do
		local def = kit[tecla] or COMUM[tecla]
		if def then
			local nome = "Golpe_" .. tecla
			ContextActionService:BindActionAtPriority(
				nome,
				acao,
				tecla ~= "Clique" or UserInputService.TouchEnabled,
				Enum.ContextActionPriority.High.Value,
				table.unpack(entradas)
			)
			ContextActionService:SetTitle(nome, if tecla == "Clique" then "Golpe" else tecla)
			table.insert(ligadas, nome)
		end
	end
	ContextActionService:BindActionAtPriority("Bloqueio", function(_, estado)
		if estado == Enum.UserInputState.Begin then
			if not travado() and not jogador:GetAttribute("MenuAberto") then
				bloquear(true)
			end
		elseif estado == Enum.UserInputState.End or estado == Enum.UserInputState.Cancel then
			bloquear(false)
		end
		return Enum.ContextActionResult.Sink
	end, true, Enum.ContextActionPriority.High.Value, Enum.KeyCode.F, Enum.KeyCode.ButtonL3)
	ContextActionService:SetTitle("Bloqueio", "BLOQ")
end

-- Empurrões vindos do servidor -------------------------------------------------------

remImpulso.OnClientEvent:Connect(function(velocidade: Vector3, duracao: number)
	Movimento.impulso(velocidade, duracao)
end)

-- Personagem -------------------------------------------------------------------------

local conexaoId: RBXScriptConnection? = nil
local function aoNascer(c: Model?)
	if conexaoId then
		conexaoId:Disconnect()
		conexaoId = nil
	end
	if not c then
		return
	end
	religar()
	conexaoId = c:GetAttributeChangedSignal("PersonagemId"):Connect(religar)
end

jogador:GetPropertyChangedSignal("Character"):Connect(function()
	aoNascer(jogador.Character)
end)
aoNascer(jogador.Character)
