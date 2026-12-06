--!strict
-- Painel do combate:
--   canto de baixo à esquerda: retrato, nome, vida, escudo, especial e propulsores;
--   canto de baixo à direita: mostrador das teclas com o tema do personagem (HudTemas);
--   topo: contagem "VILÃO CHEGA EM"; meio: avisos; no mundo: números de dano.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Sons = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Sons"))
local HudTemas = require(script.Parent:WaitForChild("HudTemas"))

local remotos = ReplicatedStorage:WaitForChild("CombateRemotos")
local remNumero = remotos:WaitForChild("NumeroDano") :: UnreliableRemoteEvent
local remAviso = remotos:WaitForChild("Aviso") :: RemoteEvent

local jogador = Players.LocalPlayer
local novo = HudTemas.novo
local texto = HudTemas.texto
local canto = HudTemas.canto
local borda = HudTemas.borda

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
end)

local COR_PADRAO = Color3.fromRGB(120, 200, 255)
local COR_VIDA_BAIXA = Color3.fromRGB(255, 70, 50)
local COR_ESCUDO = Color3.fromRGB(140, 210, 255)
local COR_ESPECIAL = Color3.fromRGB(190, 120, 255)
local COR_PROP = Color3.fromRGB(255, 170, 60)
local FUNDO = Color3.fromRGB(14, 10, 12)

local tela = novo("ScreenGui", {
	Name = "CombateHud",
	ResetOnSpawn = false,
	IgnoreGuiInset = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = jogador:WaitForChild("PlayerGui"),
})

-- Painel de vida ---------------------------------------------------------------------

local SEGMENTOS_VIDA = 20
local SEGMENTOS_PROP = 16

local painel = novo("Frame", {
	Name = "Painel",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 16, 1, -16),
	Size = UDim2.fromOffset(350, 104),
	BackgroundColor3 = FUNDO,
	BackgroundTransparency = 0.2,
	Parent = tela,
}, { canto(UDim.new(0, 4)) })
local bordaPainel = borda(COR_PADRAO, 2, 0.1)
bordaPainel.Parent = painel

local moldura = novo("Frame", {
	Position = UDim2.fromOffset(10, 10),
	Size = UDim2.fromOffset(72, 72),
	BackgroundColor3 = Color3.fromRGB(30, 24, 30),
	Parent = painel,
}, { canto(UDim.new(0, 4)) })
local bordaRetrato = borda(COR_PADRAO, 1.5)
bordaRetrato.Parent = moldura
local retrato = novo("ViewportFrame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Ambient = Color3.fromRGB(200, 200, 200),
	LightColor = Color3.fromRGB(255, 240, 220),
	LightDirection = Vector3.new(-1, -1, -1),
	Parent = moldura,
}, { canto(UDim.new(0, 4)) })

local nome = texto({
	Position = UDim2.fromOffset(94, 8),
	Size = UDim2.fromOffset(170, 22),
	Font = Enum.Font.Oswald,
	TextSize = 20,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Parent = painel,
})
local numeros = texto({
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -10, 0, 10),
	Size = UDim2.fromOffset(110, 20),
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextXAlignment = Enum.TextXAlignment.Right,
	RichText = true,
	Parent = painel,
})

local function barraSegmentada(pai: Instance, pos: UDim2, largura: number, altura: number, n: number): { Frame }
	local caixa = novo("Frame", {
		Position = pos,
		Size = UDim2.fromOffset(largura, altura),
		BackgroundTransparency = 1,
		Parent = pai,
	}, {
		novo("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 2),
		}),
	})
	local lista: { Frame } = {}
	local cada = (largura - 2 * (n - 1)) / n
	for i = 1, n do
		lista[i] = novo("Frame", {
			Size = UDim2.fromOffset(cada, altura),
			BackgroundColor3 = COR_PADRAO,
			BorderSizePixel = 0,
			LayoutOrder = i,
			Parent = caixa,
		})
	end
	return lista
end

local segVida = barraSegmentada(painel, UDim2.fromOffset(94, 36), 246, 12, SEGMENTOS_VIDA)

-- especial (heróis)
local especialAvisado = true -- não toca ao entrar já cheio
local rotuloEspecial = texto({
	Position = UDim2.fromOffset(94, 54),
	Size = UDim2.fromOffset(120, 12),
	TextSize = 10,
	Font = Enum.Font.GothamBold,
	TextColor3 = COR_ESPECIAL,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "ESPECIAL",
	Parent = painel,
})
local fundoEspecial = novo("Frame", {
	Position = UDim2.fromOffset(94, 68),
	Size = UDim2.fromOffset(246, 6),
	BackgroundColor3 = Color3.fromRGB(45, 35, 55),
	BorderSizePixel = 0,
	Parent = painel,
})
local barraEspecial = novo("Frame", {
	Size = UDim2.fromScale(0, 1),
	BackgroundColor3 = COR_ESPECIAL,
	BorderSizePixel = 0,
	Parent = fundoEspecial,
})

-- status (atordoado, preso...)
local linhaStatus = novo("Frame", {
	Position = UDim2.fromOffset(94, 80),
	Size = UDim2.fromOffset(246, 16),
	BackgroundTransparency = 1,
	Parent = painel,
}, {
	novo("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 4),
	}),
})

-- propulsores (quem voa)
local blocoProp = novo("Frame", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 0, 0, -6),
	Size = UDim2.fromOffset(350, 26),
	BackgroundColor3 = FUNDO,
	BackgroundTransparency = 0.2,
	Visible = false,
	Parent = painel,
}, { canto(UDim.new(0, 4)), borda(COR_PROP, 1.5, 0.2) })
texto({
	Position = UDim2.fromOffset(10, 0),
	Size = UDim2.fromOffset(90, 26),
	TextSize = 11,
	Font = Enum.Font.GothamBold,
	TextColor3 = COR_PROP,
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "PROPULSORES",
	Parent = blocoProp,
})
local segProp = barraSegmentada(blocoProp, UDim2.fromOffset(100, 9), 160, 8, SEGMENTOS_PROP)
local estadoVoo = texto({
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -8, 0, 0),
	Size = UDim2.fromOffset(80, 26),
	TextSize = 10,
	Font = Enum.Font.GothamBold,
	TextColor3 = COR_PROP,
	TextXAlignment = Enum.TextXAlignment.Right,
	Parent = blocoProp,
})

-- Mostrador de teclas --------------------------------------------------------------------

local areaMostrador = novo("Frame", {
	Name = "Mostrador",
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(1, -16, 1, -16),
	Size = UDim2.fromOffset(600, 300),
	BackgroundTransparency = 1,
	Parent = tela,
})

-- Contagem e avisos --------------------------------------------------------------------

local contagem = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 10),
	Size = UDim2.fromOffset(240, 54),
	BackgroundTransparency = 1,
	Visible = false,
	Parent = tela,
})
texto({
	Size = UDim2.new(1, 0, 0, 16),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = Color3.fromRGB(230, 220, 200),
	Text = "VILÃO CHEGA EM",
	Parent = contagem,
})
local contagemTempo = texto({
	Position = UDim2.fromOffset(0, 16),
	Size = UDim2.new(1, 0, 0, 34),
	Font = Enum.Font.Oswald,
	TextSize = 32,
	TextColor3 = Color3.fromRGB(255, 90, 70),
	Parent = contagem,
})

local aviso = texto({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -150),
	Size = UDim2.fromOffset(600, 26),
	Font = Enum.Font.GothamBold,
	TextSize = 16,
	TextStrokeTransparency = 0.4,
	TextTransparency = 1,
	TextStrokeColor3 = Color3.new(0, 0, 0),
	Parent = tela,
})
local avisoId = 0
remAviso.OnClientEvent:Connect(function(msg: string)
	avisoId += 1
	local meu = avisoId
	aviso.Text = msg
	aviso.TextTransparency = 0
	aviso.TextStrokeTransparency = 0.4
	task.delay(2.2, function()
		if avisoId == meu then
			TweenService:Create(aviso, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		end
	end)
end)

-- Números de dano --------------------------------------------------------------------

remNumero.OnClientEvent:Connect(function(pos: Vector3, valor: number | string, cor: Color3)
	local ehTexto = typeof(valor) == "string"
	local ancora = Instance.new("Attachment")
	ancora.WorldPosition = pos
	ancora.Parent = workspace.Terrain
	local placa = novo("BillboardGui", {
		Adornee = ancora,
		Size = if ehTexto then UDim2.fromOffset(220, 30) else UDim2.fromOffset(90, 34),
		AlwaysOnTop = true,
		LightInfluence = 0,
		MaxDistance = 200,
		Parent = jogador:FindFirstChild("PlayerGui"),
	})
	local t = texto({
		Size = UDim2.fromScale(1, 1),
		Font = Enum.Font.Oswald,
		TextSize = if ehTexto then 20 elseif (valor :: number) >= 60 then 30 else 22,
		TextColor3 = cor,
		TextStrokeTransparency = 0.2,
		TextStrokeColor3 = Color3.new(0, 0, 0),
		Text = tostring(valor),
		Parent = placa,
	})
	local info = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(placa, info, { StudsOffset = Vector3.new(0, 2.5, 0) }):Play()
	TweenService:Create(t, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	task.delay(0.85, function()
		placa:Destroy()
		ancora:Destroy()
	end)
end)

-- Estado do personagem -------------------------------------------------------------------

local personagem: Model? = nil
local mostrador: HudTemas.Mostrador? = nil
local corAtual = COR_PADRAO

local function idAtual(): string?
	local id = personagem and personagem:GetAttribute("PersonagemId")
	return if typeof(id) == "string" then id else nil
end

local function joiasDe(c: Model): { [string]: boolean }
	local mapa: { [string]: boolean } = {}
	local lista = c:GetAttribute("Joias")
	if typeof(lista) == "string" then
		for _, j in ipairs(string.split(lista, ",")) do
			mapa[j] = true
		end
	end
	return mapa
end

local COMUM: { [string]: { [string]: any } } = {
	Clique = { nome = "Golpe", segurar = "Carregado", recarga = 0 },
	Shift = { nome = "Esquiva", recarga = Balanceamento.ESQUIVA.recarga },
}

local function montarSlots(): { [string]: HudTemas.Slot }
	local slots: { [string]: HudTemas.Slot } = {}
	local id = idAtual()
	local kit = Balanceamento.kit(id)
	local agora = workspace:GetServerTimeNow()
	local especial = jogador:GetAttribute("Especial")
	local espPct = if typeof(especial) == "number" then especial else 0
	local joias = if personagem then joiasDe(personagem) else {}
	local corJoia: { [string]: Color3 } = {}
	local portador: { [string]: string } = {}
	for _, j in ipairs(Balanceamento.JOIAS) do
		corJoia[j.id] = j.cor
		if j.portador then
			portador[j.id] = j.portador
		end
	end

	local function slot(tecla: string, def: { [string]: any })
		local max = jogador:GetAttribute("CargasMax_" .. tecla)
		local cargas = jogador:GetAttribute("Cargas_" .. tecla)
		local pronto = jogador:GetAttribute("ProntoEm_" .. tecla)
		local s: HudTemas.Slot = {
			tecla = tecla,
			nome = def.nome,
			segurar = def.segurar,
			especial = def.especial == true,
			bloqueado = false,
			motivo = nil,
			cargas = if typeof(cargas) == "number" then cargas else 1,
			max = if typeof(max) == "number" then max else (def.cargas or 1),
			restante = if typeof(pronto) == "number" and pronto > 0 then math.max(pronto - agora, 0) else 0,
			recarga = def.recarga or 0,
			especialPct = espPct,
			cor = if def.joia then corJoia[def.joia] else nil,
		}
		if def.joia and not joias[def.joia] then
			s.bloqueado = true
			local dono = portador[def.joia]
			s.motivo = if dono then "Portador: " .. dono else "Sem a joia"
		end
		-- teclas que precisam de algo antes (ex.: V e G do Soberano)
		if def.requer and personagem and personagem:GetAttribute(def.requer) == nil then
			s.bloqueado = true
			s.motivo = if def.requer == "PoderRoubado" then "Roube um herói (F)" else "Roube o Cronomante"
		end
		-- V do Soberano mostra o nome do poder roubado
		local roubado = personagem and personagem:GetAttribute("PoderRoubadoNome")
		if def.requer == "PoderRoubado" and typeof(roubado) == "string" then
			s.nome = roubado
		end
		slots[tecla] = s
	end

	for tecla, def in pairs(COMUM) do
		slot(tecla, kit[tecla] or def)
	end
	for tecla, def in pairs(kit) do
		slot(tecla, def)
	end
	return slots
end

local function atualizarRetrato(c: Model)
	retrato:ClearAllChildren()
	canto(UDim.new(0, 4)).Parent = retrato
	task.delay(1, function()
		if personagem ~= c or not c.Parent then
			return
		end
		local arquivavel = c.Archivable
		c.Archivable = true
		local copia = c:Clone()
		c.Archivable = arquivavel
		if not copia then
			return
		end
		for _, d in ipairs(copia:GetDescendants()) do
			if d:IsA("LuaSourceContainer") or d:IsA("BillboardGui") or d.Name == "BolhaEscudo" then
				d:Destroy()
			end
		end
		copia.Parent = retrato
		local cabeca = copia:FindFirstChild("Head") :: BasePart?
		if cabeca then
			local cam = Instance.new("Camera")
			cam.FieldOfView = 30
			local frente = cabeca.CFrame.LookVector
			local tam = math.max(cabeca.Size.X, cabeca.Size.Y)
			cam.CFrame = CFrame.lookAt(cabeca.Position + frente * tam * 4.2 + Vector3.new(0, tam * 0.3, 0), cabeca.Position)
			cam.Parent = retrato
			retrato.CurrentCamera = cam
		end
	end)
end

local function montarMostrador()
	if mostrador then
		mostrador.destruir()
		mostrador = nil
	end
	local id = idAtual()
	local p = Balanceamento.personagem(id)
	corAtual = p.cor or COR_PADRAO
	local tema = HudTemas.temas[p.tema or "Padrao"] or HudTemas.temas.Padrao
	local info: HudTemas.Info = { vida = 1, voando = false, cor = corAtual, joias = 0 }
	mostrador = tema(areaMostrador, montarSlots(), info)
	bordaPainel.Color = corAtual
	bordaRetrato.Color = corAtual
	for _, s in ipairs(segVida) do
		s.BackgroundColor3 = corAtual
	end
	local heroi = p.funcao ~= "Vilao"
	rotuloEspecial.Visible = heroi
	fundoEspecial.Visible = heroi
end

local conexoes: { RBXScriptConnection } = {}
local function aoNascer(c: Model?)
	for _, cx in ipairs(conexoes) do
		cx:Disconnect()
	end
	table.clear(conexoes)
	personagem = c
	if not c then
		return
	end
	montarMostrador()
	atualizarRetrato(c)
	table.insert(
		conexoes,
		c:GetAttributeChangedSignal("PersonagemId"):Connect(function()
			montarMostrador()
			atualizarRetrato(c)
		end)
	)
end

jogador:GetPropertyChangedSignal("Character"):Connect(function()
	aoNascer(jogador.Character)
end)
aoNascer(jogador.Character)

-- Chips de status ------------------------------------------------------------------------

local CHIPS: { { attr: string, texto: string, cor: Color3 } } = {
	{ attr = "Atordoado", texto = "ATORDOADO", cor = Color3.fromRGB(255, 220, 80) },
	{ attr = "Preso", texto = "PRESO", cor = Color3.fromRGB(200, 200, 200) },
	{ attr = "Lento", texto = "LENTO", cor = Color3.fromRGB(235, 70, 80) },
	{ attr = "MultDanoRecebido", texto = "MARCADO", cor = Color3.fromRGB(255, 150, 40) },
	{ attr = "Invertido", texto = "CONFUSO", cor = Color3.fromRGB(255, 230, 90) },
}
local chips: { [string]: TextLabel } = {}
for i, ch in ipairs(CHIPS) do
	chips[ch.attr] = texto({
		Size = UDim2.fromOffset(0, 16),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 0.2,
		BackgroundColor3 = Color3.fromRGB(30, 25, 20),
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = ch.cor,
		Text = " " .. ch.texto .. " ",
		LayoutOrder = i,
		Visible = false,
		Parent = linhaStatus,
	})
end

-- Efeitos no personagem (acima do painel de vida) ---------------------------------------
-- O servidor (Status.luau) publica "StatusLista" = "tipo:fim,..." com o fim no relógio do servidor.

local NOMES_STATUS: { [string]: { nome: string, cor: Color3 } } = {
	preso = { nome = "PRESO", cor = Color3.fromRGB(120, 200, 255) },
	atordoado = { nome = "ATORDOADO", cor = Color3.fromRGB(255, 220, 80) },
	suspenso = { nome = "NO AR", cor = Color3.fromRGB(200, 160, 255) },
	lento = { nome = "LENTO", cor = Color3.fromRGB(110, 170, 255) },
	marcado = { nome = "MARCADO", cor = Color3.fromRGB(255, 90, 70) },
	invertido = { nome = "INVERTIDO", cor = Color3.fromRGB(200, 90, 255) },
}
local ORDEM_STATUS = { "atordoado", "suspenso", "preso", "invertido", "marcado", "lento" }

local faixaStatus = novo("Frame", {
	Name = "Status",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, 16, 1, -128),
	Size = UDim2.fromOffset(350, 30),
	BackgroundTransparency = 1,
	Parent = tela,
}, {
	novo("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	}),
})

type Chip = { quadro: Frame, barra: Frame, rotulo: TextLabel, total: number, fim: number }
local chips: { [string]: Chip } = {}

local function chipDe(tipo: string): Chip
	local existente = chips[tipo]
	if existente then
		return existente
	end
	local info = NOMES_STATUS[tipo]
	local quadro = novo("Frame", {
		Size = UDim2.fromOffset(104, 28),
		BackgroundColor3 = FUNDO,
		BackgroundTransparency = 0.15,
		LayoutOrder = table.find(ORDEM_STATUS, tipo) or 99,
		Parent = faixaStatus,
	}, { canto(UDim.new(0, 4)), borda(info.cor, 1.5, 0.1) })
	local barra = novo("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.fromScale(0, 1),
		Size = UDim2.new(1, 0, 0, 3),
		BackgroundColor3 = info.cor,
		BorderSizePixel = 0,
		Parent = quadro,
	})
	local rotulo = texto({
		Size = UDim2.new(1, 0, 1, -3),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = info.cor,
		Text = info.nome,
		Parent = quadro,
	})
	local chip = { quadro = quadro, barra = barra, rotulo = rotulo, total = 1, fim = 0 }
	chips[tipo] = chip
	return chip
end

local function lerStatus(): { [string]: number }
	local c = jogador.Character
	local v = c and c:GetAttribute("StatusLista")
	local saida: { [string]: number } = {}
	if typeof(v) ~= "string" then
		return saida
	end
	for _, parte in ipairs(string.split(v, ",")) do
		local tipo, fim = string.match(parte, "^(%a+):([%d%.]+)$")
		if tipo and fim and NOMES_STATUS[tipo] then
			saida[tipo] = tonumber(fim) :: number
		end
	end
	return saida
end

RunService.RenderStepped:Connect(function()
	local agoraServ = workspace:GetServerTimeNow()
	local ativos = lerStatus()
	for tipo, fim in pairs(ativos) do
		if fim > agoraServ then
			local chip = chipDe(tipo)
			if math.abs(chip.fim - fim) > 0.05 then
				-- efeito novo ou renovado: a barra começa cheia
				chip.fim = fim
				chip.total = math.max(0.1, fim - agoraServ)
			end
			local resta = fim - agoraServ
			chip.barra.Size = UDim2.new(math.clamp(resta / chip.total, 0, 1), 0, 0, 3)
			chip.rotulo.Text = string.format("%s %.1fs", NOMES_STATUS[tipo].nome, resta)
		end
	end
	for tipo, chip in pairs(chips) do
		local fim = ativos[tipo]
		if not fim or fim <= agoraServ then
			chip.quadro:Destroy()
			chips[tipo] = nil
		end
	end
end)

-- Atualização ----------------------------------------------------------------------------

local acumulado = 0
RunService.RenderStepped:Connect(function(dt)
	acumulado += dt
	local c = personagem
	local h = c and c:FindFirstChildOfClass("Humanoid")

	-- contagem do vilão
	local chega = ReplicatedStorage:GetAttribute("VilaoChegaEm")
	local falta = if typeof(chega) == "number" then chega - workspace:GetServerTimeNow() else -1
	contagem.Visible = falta > 0
	if falta > 0 then
		contagemTempo.Text = string.format("%d:%02d", math.floor(falta / 60), math.floor(falta % 60))
	end

	local comPersonagem = c ~= nil and h ~= nil and idAtual() ~= nil
	painel.Visible = comPersonagem
	areaMostrador.Visible = comPersonagem
	if not c or not h or not comPersonagem then
		return
	end

	local fracao = if h.MaxHealth > 0 then math.clamp(h.Health / h.MaxHealth, 0, 1) else 0
	local slots = montarSlots()
	local voando = c:GetAttribute("Voando") == true
	local joias = 0
	for _ in pairs(joiasDe(c)) do
		joias += 1
	end
	if mostrador then
		mostrador.atualizar(slots, { vida = fracao, voando = voando, cor = corAtual, joias = joias }, dt)
	end

	if acumulado < 0.05 then
		return
	end
	acumulado = 0

	-- vida
	local id = idAtual()
	local pNome = c:GetAttribute("PersonagemNome")
	nome.Text = if typeof(pNome) == "string" then pNome elseif id then id else jogador.DisplayName
	local escudo = c:GetAttribute("Escudo")
	local textoEscudo = if typeof(escudo) == "number" and escudo > 0
		then string.format(' <font color="#8cd2ff">+%d</font>', math.floor(escudo))
		else ""
	numeros.Text = string.format("%d / %d%s", math.ceil(h.Health), math.floor(h.MaxHealth), textoEscudo)
	local cheios = math.ceil(fracao * SEGMENTOS_VIDA)
	local corVida = if fracao <= 0.25 then COR_VIDA_BAIXA else corAtual
	for i, s in ipairs(segVida) do
		s.BackgroundColor3 = if typeof(escudo) == "number" and escudo > 0 and i == cheios then COR_ESCUDO else corVida
		s.BackgroundTransparency = if i <= cheios then 0 else 0.8
	end

	-- especial
	local esp = jogador:GetAttribute("Especial")
	local espPct = if typeof(esp) == "number" then esp else 0
	barraEspecial.Size = UDim2.fromScale(espPct / 100, 1)
	if espPct >= 100 and not especialAvisado then
		especialAvisado = true
		Sons.tocar("especial_pronto", nil, 0.6)
	elseif espPct < 100 then
		especialAvisado = false
	end
	rotuloEspecial.Text = if espPct >= 100 then "ESPECIAL PRONTO · R" else string.format("ESPECIAL %d%%", espPct)

	-- propulsores
	local voa = c:GetAttribute("Voa") == true
	blocoProp.Visible = voa
	if voa then
		local prop = c:GetAttribute("Propulsores")
		local pp = if typeof(prop) == "number" then prop else 0
		local acesos = math.ceil(pp / 100 * SEGMENTOS_PROP)
		local esgotado = c:GetAttribute("Esgotado") == true
		for i, s in ipairs(segProp) do
			s.BackgroundColor3 = if esgotado then COR_VIDA_BAIXA else COR_PROP
			s.BackgroundTransparency = if i <= acesos then 0 else 0.8
		end
		estadoVoo.Text = if esgotado then "RECARREGANDO" elseif voando then "VOANDO" else "NO CHÃO"
	end

	-- status
	for attr, chip in pairs(chips) do
		local v = c:GetAttribute(attr)
		chip.Visible = v ~= nil and v ~= false
	end
end)
