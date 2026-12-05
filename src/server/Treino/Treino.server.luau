--!strict
-- Campo de Provas (treino): arena longe do lobby onde qualquer jogador escolhe um personagem
-- e treina os golpes em bonecos, sem partida.
--
-- Fluxo: botão "CAMPO DE TREINO" no lobby -> tela de seleção -> CONFIRMAR -> aparece aqui.
-- Lá dentro: trocar personagem, encher especial, curar, zerar recargas e voltar ao lobby.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local pastaCombate = ServerScriptService:WaitForChild("Combate")
local Bonecos = require(pastaCombate:WaitForChild("Bonecos"))
local Escolha = require(pastaCombate:WaitForChild("Escolha"))
local Dano = require(pastaCombate:WaitForChild("Dano"))

local Dados: any = nil
do
	local ok, d = pcall(require, ServerScriptService:WaitForChild("Personagens"):WaitForChild("Dados"))
	if ok then
		Dados = d
	end
end

-- Arena ------------------------------------------------------------------------------

local ORIGEM = CFrame.new(0, 400, 6000) -- longe do lobby para não aparecer no céu dele
local TAMANHO = 240
local LARANJA = Color3.fromRGB(212, 172, 88) -- Ouro antigo harmônico com o Lobby
local ESMERALDA = Color3.fromRGB(46, 224, 118)
local PISO = Color3.fromRGB(20, 23, 26)

local arena = Instance.new("Folder")
arena.Name = "CampoDeTreino"

local function parte(nome: string, tamanho: Vector3, cf: CFrame, cor: Color3, material: Enum.Material?): Part
	local p = Instance.new("Part")
	p.Name = nome
	p.Size = tamanho
	p.CFrame = ORIGEM * cf
	p.Color = cor
	p.Material = material or Enum.Material.Slate
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = arena
	return p
end

local function neon(nome: string, tamanho: Vector3, cf: CFrame, cor: Color3, transp: number?): Part
	local p = parte(nome, tamanho, cf, cor, Enum.Material.Neon)
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	p.Transparency = transp or 0
	return p
end

local function placa(texto: string, tamanho: Vector2, cf: CFrame, corTexto: Color3?)
	local p = parte("Placa", Vector3.new(tamanho.X, tamanho.Y, 0.6), cf, Color3.fromRGB(22, 18, 24), Enum.Material.Metal)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Size = UDim2.fromScale(1, 1)
	t.Font = Enum.Font.Oswald
	t.TextScaled = true
	t.TextColor3 = corTexto or LARANJA
	t.Text = texto
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.12, 0)
	pad.PaddingBottom = UDim.new(0.12, 0)
	pad.PaddingLeft = UDim.new(0.04, 0)
	pad.PaddingRight = UDim.new(0.04, 0)
	pad.Parent = t
	t.Parent = gui
	gui.Parent = p
	neon("Friso", Vector3.new(tamanho.X, 0.25, 0.7), cf * CFrame.new(0, -tamanho.Y / 2, 0), LARANJA)
end

local meio = TAMANHO / 2

-- piso e grade
parte("Piso", Vector3.new(TAMANHO, 4, TAMANHO), CFrame.new(0, -2, 0), PISO)
for i = -meio + 24, meio - 24, 24 do
	neon("Grade", Vector3.new(0.3, 0.05, TAMANHO), CFrame.new(i, 0.03, 0), LARANJA, 0.75)
	neon("Grade", Vector3.new(TAMANHO, 0.05, 0.3), CFrame.new(0, 0.03, i), LARANJA, 0.75)
end
-- muretas com friso aceso
for _, lado in ipairs({ -1, 1 }) do
	parte("Mureta", Vector3.new(TAMANHO, 6, 3), CFrame.new(0, 3, lado * (meio + 1.5)), Color3.fromRGB(55, 50, 60))
	parte("Mureta", Vector3.new(3, 6, TAMANHO + 6), CFrame.new(lado * (meio + 1.5), 3, 0), Color3.fromRGB(55, 50, 60))
	neon("Friso", Vector3.new(TAMANHO, 0.4, 3.2), CFrame.new(0, 6.2, lado * (meio + 1.5)), LARANJA)
	neon("Friso", Vector3.new(3.2, 0.4, TAMANHO + 6), CFrame.new(lado * (meio + 1.5), 6.2, 0), LARANJA)
end

-- área de chegada + portal de retorno ao Lobby
local SPAWN = CFrame.new(0, 0, 100)
local disco = neon("Chegada", Vector3.new(0.16, 18, 18), SPAWN * CFrame.new(0, 0.08, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(28, 165, 92), 0.72)
disco.Shape = Enum.PartType.Cylinder
placa("CAMPO DE PROVAS", Vector2.new(60, 12), CFrame.new(0, 16, -meio + 2) * CFrame.Angles(0, math.pi, 0), Color3.fromRGB(246, 238, 214))

-- Iluminação dedicada da Arena de Treino (para enxergar bem os bonecos e zonas sem alterar a luz escura da Catedral)
for _, lx in ipairs({ -65, 0, 65 }) do
	for _, lz in ipairs({ -55, 25, 92 }) do
		local lamp = Instance.new("Part")
		lamp.Name = "HolofoteArena"
		lamp.Size = Vector3.new(3, 0.8, 3)
		lamp.CFrame = ORIGEM * CFrame.new(lx, 56, lz)
		lamp.Anchored = true
		lamp.CanCollide = false
		lamp.CanQuery = false
		lamp.CastShadow = false
		lamp.Material = Enum.Material.Neon
		lamp.Color = Color3.fromRGB(242, 234, 206)
		lamp.Transparency = 0.25
		lamp.Parent = arena
		local pl = Instance.new("PointLight")
		pl.Color = Color3.fromRGB(244, 238, 224)
		pl.Brightness = 3.2
		pl.Range = 95
		pl.Shadows = false
		pl.Parent = lamp
	end
end

-- Portal físico de retorno ao Lobby logo atrás do spawn de treino
local retornoZ = 114
parte("RetornoPilarE", Vector3.new(2.2, 14, 2.2), CFrame.new(-6, 7, retornoZ), Color3.fromRGB(18, 21, 24), Enum.Material.Concrete)
parte("RetornoPilarD", Vector3.new(2.2, 14, 2.2), CFrame.new(6, 7, retornoZ), Color3.fromRGB(18, 21, 24), Enum.Material.Concrete)
parte("RetornoTopo", Vector3.new(15, 2.2, 2.6), CFrame.new(0, 14.5, retornoZ), Color3.fromRGB(18, 21, 24), Enum.Material.Concrete)
neon("RetornoFriso", Vector3.new(15.2, 0.3, 2.8), CFrame.new(0, 13.3, retornoZ), LARANJA)
placa("VOLTAR AO LOBBY", Vector2.new(13, 2.0), CFrame.new(0, 14.5, retornoZ - 1.4), ESMERALDA)
local portalRetorno = parte("PortalVoltarLobby", Vector3.new(9.6, 12.8, 0.5), CFrame.new(0, 6.6, retornoZ), Color3.fromRGB(14, 62, 36), Enum.Material.ForceField)
portalRetorno.CanCollide = false
local clickRetorno = Instance.new("ClickDetector")
clickRetorno.MaxActivationDistance = 36
clickRetorno.Parent = portalRetorno
local promptRetorno = Instance.new("ProximityPrompt")
promptRetorno.ActionText = "Voltar ao Lobby"
promptRetorno.ObjectText = "Salão do Juízo"
promptRetorno.KeyboardKeyCode = Enum.KeyCode.E
promptRetorno.HoldDuration = 0
promptRetorno.MaxActivationDistance = 12
promptRetorno.Parent = portalRetorno

-- torres para treinar altura
for _, x in ipairs({ -90, 90 }) do
	parte("Torre", Vector3.new(10, 40, 10), CFrame.new(x, 20, -90), Color3.fromRGB(60, 55, 66))
	parte("Topo", Vector3.new(18, 1.5, 18), CFrame.new(x, 40.75, -90), Color3.fromRGB(70, 64, 76))
	neon("Friso", Vector3.new(18.2, 0.3, 18.2), CFrame.new(x, 41.6, -90), LARANJA)
end

-- anéis de voo em volta da arena
type Anel = { centro: Vector3, pecas: { Part }, aceso: number }
local aneis: { Anel } = {}
do
	local n = 8
	for i = 1, n do
		local a = (i / n) * math.pi * 2
		local pos = Vector3.new(math.cos(a) * 80, 35 + (i % 2) * 25, math.sin(a) * 80)
		local tangente = Vector3.new(-math.sin(a), 0, math.cos(a))
		local base = CFrame.lookAt(pos, pos + tangente)
		local pecas: { Part } = {}
		local raio = 7
		for k = 1, 16 do
			local b = (k / 16) * math.pi * 2
			-- cada peça fica de pé na tangente do círculo
			local p = neon(
				"Anel",
				Vector3.new(0.8, 2.8, 0.8),
				base * CFrame.new(math.cos(b) * raio, math.sin(b) * raio, 0) * CFrame.Angles(0, 0, b),
				LARANJA
			)
			table.insert(pecas, p)
		end
		table.insert(aneis, { centro = (ORIGEM * CFrame.new(pos)).Position, pecas = pecas, aceso = 0 })
	end
end

-- placas das áreas
placa("LINHA DE TIRO", Vector2.new(24, 5), CFrame.new(-60, 4, 104) * CFrame.Angles(0, math.pi, 0))
placa("ÁREA: GRUPO", Vector2.new(20, 5), CFrame.new(50, 4, 40) * CFrame.Angles(0, math.pi, 0))
placa("ALVO EM MOVIMENTO", Vector2.new(28, 5), CFrame.new(0, 4, -36) * CFrame.Angles(0, math.pi, 0))
placa("CHEFÃO DE TREINO", Vector2.new(24, 5), CFrame.new(70, 4, -40) * CFrame.Angles(0, math.pi, 0))
neon("MarcaTiro", Vector3.new(14, 0.08, 0.6), CFrame.new(-60, 0.06, 90), Color3.new(1, 1, 1))

arena.Parent = workspace

-- Bonecos ---------------------------------------------------------------------------------

local pastaBonecos = Instance.new("Folder")
pastaBonecos.Name = "Bonecos"
pastaBonecos.Parent = arena

local VIRADO = CFrame.Angles(0, math.pi, 0) -- robôs olham para o sul (para quem chega)
local VERMELHO = Color3.fromRGB(255, 60, 60)

for _, d in ipairs({ 20, 40, 60, 90 }) do
	Bonecos.criar(
		"Robô Alvo",
		"Boneco",
		VERMELHO,
		ORIGEM * CFrame.new(-60, 0, 90 - d) * VIRADO,
		{ pai = pastaBonecos, rotulo = d .. " m" }
	)
end
for i = 0, 4 do
	local a = (i / 5) * math.pi * 2
	local off = if i == 0 then Vector3.zero else Vector3.new(math.cos(a) * 6, 0, math.sin(a) * 6)
	Bonecos.criar("Robô do Grupo", "Boneco", Color3.fromRGB(255, 130, 40), ORIGEM * CFrame.new(Vector3.new(50, 0, 20) + off) * VIRADO, {
		pai = pastaBonecos,
	})
end
local movel = Bonecos.criar("Robô Móvel", "Boneco", Color3.fromRGB(255, 70, 160), ORIGEM * CFrame.new(-30, 0, -50) * VIRADO, {
	pai = pastaBonecos,
})
Bonecos.andarEntre(movel, ORIGEM * CFrame.new(-35, 0, -50) * VIRADO, ORIGEM * CFrame.new(35, 0, -50) * VIRADO, 14)
Bonecos.criar("Robô Chefão", "Vilao", Color3.fromRGB(170, 90, 255), ORIGEM * CFrame.new(70, 0, -60) * VIRADO, {
	pai = pastaBonecos,
	escala = 1.5,
	rotulo = "regras de chefão",
})
Bonecos.criar("Robô Aliado", "Heroi", Color3.fromRGB(70, 170, 255), ORIGEM * CFrame.new(18, 0, 92) * VIRADO, {
	pai = pastaBonecos,
	rotulo = "escudos e curas",
})

-- Robô que fica bloqueando: teste o F de frente e o M2 (quebra a guarda)
local roboGuarda = Bonecos.criar("Robô Guarda", "Boneco", Color3.fromRGB(80, 220, 255), ORIGEM * CFrame.new(-50, 0, 20) * VIRADO, {
	pai = pastaBonecos,
	rotulo = "bloqueia de frente · use M2",
})
task.spawn(function()
	while roboGuarda.Parent do
		if roboGuarda:GetAttribute("Bloqueando") ~= true then
			task.wait(3) -- tempo para aproveitar a guarda quebrada
			roboGuarda:SetAttribute("Guarda", 100)
			roboGuarda:SetAttribute("Bloqueando", true)
		end
		task.wait(0.5)
	end
end)

-- Vitrine (modelos para a tela de seleção) -------------------------------------------------

local vitrine = Instance.new("Folder")
vitrine.Name = "Vitrine"
vitrine.Parent = ReplicatedStorage

task.spawn(function()
	local Montador = Escolha.Montador
	local pasta = Escolha.pastaModelos()
	if not Montador or not pasta or not Dados then
		return
	end
	for id in pairs(Dados) do
		local origem = pasta:FindFirstChild(id)
		if origem then
			local ok, modelo = pcall(Montador.montar, id, origem)
			if ok and modelo then
				for _, d in ipairs(modelo:GetDescendants()) do
					if d:IsA("BasePart") then
						d.Anchored = true
					end
				end
				modelo.Parent = vitrine
			end
			task.wait()
		end
	end
end)

-- Remotos ---------------------------------------------------------------------------------

local remotos = Instance.new("Folder")
remotos.Name = "TreinoRemotos"
local remCatalogo = Instance.new("RemoteFunction")
remCatalogo.Name = "Catalogo"
remCatalogo.Parent = remotos
local remTreino = Instance.new("RemoteEvent")
remTreino.Name = "Treino"
remTreino.Parent = remotos
local bindDupla = Instance.new("BindableEvent")
bindDupla.Name = "EntrarDupla"
bindDupla.Parent = remotos
local bindSolo = Instance.new("BindableEvent")
bindSolo.Name = "EntrarSolo"
bindSolo.Parent = remotos
remotos.Parent = ReplicatedStorage

local function voltarAoLobby(jogador: Player)
	if jogador:GetAttribute("Modo") ~= "Treino" then
		return
	end
	jogador:SetAttribute("Modo", nil)
	jogador:SetAttribute("Personagem", nil)
	jogador:SetAttribute("LadoForcado", nil)
	jogador:LoadCharacter()
end

clickRetorno.MouseClick:Connect(voltarAoLobby)
promptRetorno.Triggered:Connect(voltarAoLobby)

-- Teleporte imediato ao clicar ou atravessar o Portal da Arena de Treino no Lobby!
bindSolo.Event:Connect(function(jogador: Player, personagemId: string?)
	if not jogador or jogador.Parent ~= Players then
		return
	end
	local id = if typeof(personagemId) == "string" and Balanceamento.PERSONAGENS[personagemId]
		then personagemId
		else ((jogador:GetAttribute("Personagem") :: string?) or "ForjaSolar")
	if not Balanceamento.PERSONAGENS[id] or id == "Tocha" then
		id = "ForjaSolar"
	end
	jogador:SetAttribute("Modo", "Treino")
	jogador:SetAttribute("LadoForcado", nil)
	Escolha.aplicar(jogador, id, ORIGEM * SPAWN * CFrame.new(math.random(-5, 5), 0, math.random(-3, 3)))
end)

-- Permite que dois amigos entrem juntos no Campo de Treino em lados opostos para duelo amistoso!
bindDupla.Event:Connect(function(jogador1: Player, jogador2: Player)
	if jogador1 and jogador1.Parent == Players then
		jogador1:SetAttribute("Modo", "Treino")
		jogador1:SetAttribute("LadoForcado", "Heroi")
		local id1 = (jogador1:GetAttribute("Personagem") :: string?) or "ForjaSolar"
		Escolha.aplicar(jogador1, id1, ORIGEM * SPAWN * CFrame.new(-8, 0, 0))
	end
	if jogador2 and jogador2.Parent == Players then
		jogador2:SetAttribute("Modo", "Treino")
		jogador2:SetAttribute("LadoForcado", "Vilao")
		local id2 = (jogador2:GetAttribute("Personagem") :: string?) or "Cronomante"
		Escolha.aplicar(jogador2, id2, ORIGEM * SPAWN * CFrame.new(8, 0, 0))
	end
end)

-- Nome, título e descrição de cada personagem (o cliente não enxerga Dados.luau).
local catalogo: { [string]: { [string]: any } } = {}
if Dados then
	for id, d in pairs(Dados) do
		catalogo[id] = { nome = d.nome, titulo = d.titulo, descricao = d.descricao, escala = d.escala }
	end
end
remCatalogo.OnServerInvoke = function(_jogador: Player)
	for id, c in pairs(catalogo) do
		c.temModelo = Escolha.temModelo(id)
	end
	return catalogo
end

local function chaoDeChegada(): CFrame
	-- espalha um pouco para dois jogadores não nascerem um dentro do outro
	local off = Vector3.new(math.random(-6, 6), 0, math.random(-4, 4))
	return ORIGEM * SPAWN * CFrame.new(off) -- olhando para o norte (-Z), para os bonecos
end

local function emTreino(j: Player): boolean
	return j:GetAttribute("Modo") == "Treino"
end

local ultimaAcao: { [Player]: number } = {}

remTreino.OnServerEvent:Connect(function(jogador: Player, acao: any, arg: any)
	local t = os.clock()
	if ultimaAcao[jogador] and t - ultimaAcao[jogador] < 0.4 then
		return
	end
	ultimaAcao[jogador] = t
	if typeof(acao) ~= "string" then
		return
	end

	if acao == "entrar" then
		if typeof(arg) ~= "string" or not Balanceamento.PERSONAGENS[arg] or arg == "Tocha" then
			return
		end
		jogador:SetAttribute("Modo", "Treino")
		jogador:SetAttribute("LadoForcado", nil)
		Escolha.aplicar(jogador, arg, chaoDeChegada())
	elseif not emTreino(jogador) then
		return
	elseif acao == "sair" then
		jogador:SetAttribute("Modo", nil)
		jogador:SetAttribute("Personagem", nil)
		jogador:SetAttribute("LadoForcado", nil)
		jogador:LoadCharacter()
	elseif acao == "especial" then
		jogador:SetAttribute("Especial", 100)
	elseif acao == "curar" then
		local c = jogador.Character
		local h = c and c:FindFirstChildOfClass("Humanoid")
		if c and h then
			Dano.curarAos(c, h.MaxHealth)
			c:SetAttribute("Propulsores", Balanceamento.VOO.propulsores)
			c:SetAttribute("Esgotado", nil)
		end
	elseif acao == "recargas" then
		local zerar = pastaCombate:FindFirstChild("ZerarRecargas") :: BindableEvent?
		if zerar then
			zerar:Fire(jogador)
		end
	end
end)

-- Renasce no treino com o mesmo personagem.
local function aoNascer(jogador: Player, c: Model)
	if not emTreino(jogador) or c:GetAttribute("PersonagemId") ~= nil then
		return
	end
	local id = jogador:GetAttribute("Personagem")
	if typeof(id) ~= "string" then
		return
	end
	task.defer(function()
		if jogador.Character == c then
			Escolha.aplicar(jogador, id, chaoDeChegada())
		end
	end)
end

local function aoEntrar(jogador: Player)
	jogador.CharacterAdded:Connect(function(c)
		aoNascer(jogador, c)
	end)
end
Players.PlayerAdded:Connect(aoEntrar)
for _, p in ipairs(Players:GetPlayers()) do
	aoEntrar(p)
end
Players.PlayerRemoving:Connect(function(p)
	ultimaAcao[p] = nil
end)

-- Quem cai da arena volta para a chegada; anéis acendem verde quando alguém passa.
local VERDE = Color3.fromRGB(90, 255, 140)
local acumulado = 0
RunService.Heartbeat:Connect(function(dt)
	acumulado += dt
	if acumulado < 0.1 then
		return
	end
	acumulado = 0
	local t = os.clock()
	for _, jogador in ipairs(Players:GetPlayers()) do
		local c = jogador.Character
		local r = c and c:FindFirstChild("HumanoidRootPart") :: BasePart?
		if c and r and emTreino(jogador) then
			if r.Position.Y < ORIGEM.Position.Y - 60 then
				c:PivotTo(chaoDeChegada() * CFrame.new(0, 5, 0))
				r.AssemblyLinearVelocity = Vector3.zero
			end
			for _, anel in ipairs(aneis) do
				if (r.Position - anel.centro).Magnitude < 7 and t - anel.aceso > 1 then
					anel.aceso = t
					for _, p in ipairs(anel.pecas) do
						p.Color = VERDE
					end
					task.delay(2.5, function()
						if os.clock() - anel.aceso >= 2.4 then
							for _, p in ipairs(anel.pecas) do
								p.Color = LARANJA
							end
						end
					end)
				end
			end
		end
	end
end)
