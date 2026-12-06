--!strict
-- Tela de seleção de personagem + botões do Campo de Treino.
--
-- No lobby: botão "CAMPO DE TREINO" abre a seleção; CONFIRMAR leva para a arena.
-- No treino: painel com trocar personagem, encher especial, curar, zerar recargas e sair.
-- Tab abre/fecha a lista de golpes do personagem selecionado.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local pastaCombate = ReplicatedStorage:WaitForChild("Combate")
local Balanceamento = require(pastaCombate:WaitForChild("Balanceamento"))
local Elenco = require(pastaCombate:WaitForChild("Elenco"))
local Sons = require(pastaCombate:WaitForChild("Sons"))
local HudTemas = require(script.Parent:WaitForChild("HudTemas"))

local remotos = ReplicatedStorage:WaitForChild("TreinoRemotos")
local remCatalogo = remotos:WaitForChild("Catalogo") :: RemoteFunction
local remTreino = remotos:WaitForChild("Treino") :: RemoteEvent

local jogador = Players.LocalPlayer
local novo = HudTemas.novo
local texto = HudTemas.texto
local canto = HudTemas.canto
local borda = HudTemas.borda

local DOURADO = Color3.fromRGB(218, 178, 96)
local VERMELHO = Color3.fromRGB(16, 72, 42)
local FUNDO_CARTAO = Color3.fromRGB(14, 18, 20)
local TITULO = Enum.Font.Oswald

type Info = { nome: string, titulo: string?, descricao: string?, escala: number?, temModelo: boolean? }
local catalogo: { [string]: Info } = {}
local selecionado = "ForjaSolar"

local function info(id: string): Info
	return catalogo[id] or { nome = id }
end

local function carregarCatalogo()
	local ok, dados = pcall(function()
		return remCatalogo:InvokeServer()
	end)
	if ok and typeof(dados) == "table" then
		catalogo = dados :: any
	end
end

local function corFuncao(id: string): Color3
	return Elenco.CORES_FUNCAO[Balanceamento.personagem(id).funcao] or DOURADO
end

local function iniciais(nome: string): string
	local partes = string.split(nome, " ")
	local s = ""
	for _, p in ipairs(partes) do
		local primeira = string.sub(p, 1, 1)
		if primeira ~= "" and string.upper(primeira) == primeira then
			s ..= primeira
		end
	end
	return string.sub(if s ~= "" then s else nome, 1, 2)
end

-- Modelo em miniatura ------------------------------------------------------------------

-- Coloca o modelo da vitrine dentro de um ViewportFrame. Devolve a câmera e o centro.
local function encaixar(vp: ViewportFrame, id: string, rosto: boolean): (Camera?, Vector3, number)
	vp:ClearAllChildren()
	local vitrine = ReplicatedStorage:FindFirstChild("Vitrine")
	local modelo = vitrine and vitrine:FindFirstChild(id)
	if not modelo or not modelo:IsA("Model") then
		return nil, Vector3.zero, 0
	end
	local copia = modelo:Clone()
	copia.Parent = vp
	local cam = Instance.new("Camera")
	cam.FieldOfView = 30
	cam.Parent = vp
	vp.CurrentCamera = cam
	local cf, tamanho = copia:GetBoundingBox()
	local centro = cf.Position
	local altura = tamanho.Y
	if rosto then
		local cabeca = copia:FindFirstChild("Head") :: BasePart?
		if cabeca then
			centro = cabeca.Position - Vector3.new(0, cabeca.Size.Y * 0.6, 0)
			altura = cabeca.Size.Y * 3.2
		end
	end
	local dist = (altura / 2) / math.tan(math.rad(cam.FieldOfView / 2)) * 1.15
	cam.CFrame = CFrame.lookAt(centro + Vector3.new(0, 0, -dist), centro)
	return cam, centro, dist
end

-- Tela ---------------------------------------------------------------------------------

local tela = novo("ScreenGui", {
	Name = "Selecao",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 20,
	Enabled = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	Parent = jogador:WaitForChild("PlayerGui"),
})
local fundo = novo("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.new(1, 1, 1),
	Parent = tela,
}, {
	novo("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 34, 24)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(10, 18, 16)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 9, 11)),
		}),
		Rotation = 35,
	}),
})
-- faixas diagonais de fundo
for i = 1, 7 do
	novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.22, 0.55),
		Size = UDim2.new(0, 4, 2, 0),
		Rotation = -70 + i * 20,
		BackgroundColor3 = Color3.fromRGB(46, 224, 118),
		BackgroundTransparency = 0.93,
		BorderSizePixel = 0,
		Parent = fundo,
	})
end

-- topo
local faixa = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 18),
	Size = UDim2.fromOffset(380, 34),
	BackgroundColor3 = VERMELHO,
	Parent = fundo,
}, { canto(UDim.new(0, 3)) })
texto({
	Size = UDim2.fromScale(1, 1),
	Font = TITULO,
	TextSize = 24,
	Text = "ESCOLHA SEU PERSONAGEM",
	Parent = faixa,
})
local subtitulo = texto({
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 56),
	Size = UDim2.fromOffset(500, 18),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = DOURADO,
	Text = "CAMPO DE TREINO · SEM TEMPO, SEM PARTIDA",
	Parent = fundo,
})
local fechar = novo("TextButton", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -20, 0, 18),
	Size = UDim2.fromOffset(110, 34),
	BackgroundColor3 = FUNDO_CARTAO,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = Color3.new(1, 1, 1),
	Text = "VOLTAR",
	AutoButtonColor = true,
	Parent = fundo,
}, { canto(UDim.new(0, 4)), borda(DOURADO, 1.5, 0.3) })

-- lado esquerdo: o personagem selecionado
local esquerda = novo("Frame", {
	Position = UDim2.fromScale(0.03, 0.15),
	Size = UDim2.fromScale(0.27, 0.7),
	BackgroundTransparency = 1,
	Parent = fundo,
})
local chips = novo("Frame", {
	Size = UDim2.new(1, 0, 0, 26),
	BackgroundTransparency = 1,
	Parent = esquerda,
}, {
	novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8) }),
})
local function chip(): TextLabel
	return texto({
		Size = UDim2.fromOffset(0, 26),
		AutomaticSize = Enum.AutomaticSize.X,
		Font = TITULO,
		TextSize = 15,
		BackgroundTransparency = 0.2,
		BackgroundColor3 = FUNDO_CARTAO,
		Parent = chips,
	})
end
local chipFuncao = chip()
local bordaFuncao = borda(DOURADO, 1.5)
bordaFuncao.Parent = chipFuncao
novo("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = chipFuncao })
local chipGrupo = chip()
borda(DOURADO, 1.5, 0.3).Parent = chipGrupo
novo("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = chipGrupo })

local nomeGrande = texto({
	Position = UDim2.fromOffset(0, 34),
	Size = UDim2.new(1, 0, 0, 64),
	Font = TITULO,
	TextScaled = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextStrokeTransparency = 0.6,
	Parent = esquerda,
})
local tituloGrande = texto({
	Position = UDim2.fromOffset(0, 98),
	Size = UDim2.new(1, 0, 0, 20),
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = DOURADO,
	TextXAlignment = Enum.TextXAlignment.Left,
	Parent = esquerda,
})
local descricao = texto({
	Position = UDim2.fromOffset(0, 122),
	Size = UDim2.new(1, 0, 0, 54),
	Font = Enum.Font.GothamMedium,
	TextSize = 13,
	TextColor3 = Color3.fromRGB(220, 205, 200),
	TextWrapped = true,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Top,
	Parent = esquerda,
})

-- caixas de números
local linhaNumeros = novo("Frame", {
	Position = UDim2.fromOffset(0, 184),
	Size = UDim2.new(1, 0, 0, 72),
	BackgroundTransparency = 1,
	Parent = esquerda,
}, {
	novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0.02, 0) }),
})
type Caixa = { valor: TextLabel, segs: { Frame } }
local function caixaNumero(rotulo: string): Caixa
	local f = novo("Frame", {
		Size = UDim2.new(0.31, 0, 0, 72),
		BackgroundColor3 = FUNDO_CARTAO,
		BackgroundTransparency = 0.15,
		Parent = linhaNumeros,
	}, { canto(UDim.new(0, 3)), borda(Color3.fromRGB(90, 70, 60), 1.5) })
	local valor = texto({
		Position = UDim2.fromOffset(0, 6),
		Size = UDim2.new(1, 0, 0, 30),
		Font = TITULO,
		TextSize = 28,
		Parent = f,
	})
	texto({
		Position = UDim2.fromOffset(0, 36),
		Size = UDim2.new(1, 0, 0, 12),
		Font = Enum.Font.GothamBold,
		TextSize = 9,
		TextColor3 = Color3.fromRGB(190, 175, 165),
		Text = rotulo,
		Parent = f,
	})
	local barra = novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 54),
		Size = UDim2.fromOffset(90, 6),
		BackgroundTransparency = 1,
		Parent = f,
	}, { novo("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 3) }) })
	local segs: { Frame } = {}
	for i = 1, 6 do
		segs[i] = novo("Frame", {
			Size = UDim2.fromOffset(12.5, 6),
			BackgroundColor3 = DOURADO,
			BorderSizePixel = 0,
			Parent = barra,
		})
	end
	return { valor = valor, segs = segs }
end
local cxVida = caixaNumero("VIDA")
local cxVel = caixaNumero("VELOCIDADE")
local cxVoo = caixaNumero("MOVIMENTO")

local function encher(c: Caixa, n: number, cor: Color3)
	for i, s in ipairs(c.segs) do
		s.BackgroundColor3 = cor
		s.BackgroundTransparency = if i <= n then 0 else 0.8
	end
end

-- vitrine grande do personagem
local palco = novo("Frame", {
	Position = UDim2.fromScale(0.31, 0.11),
	Size = UDim2.fromScale(0.25, 0.76),
	BackgroundTransparency = 1,
	Parent = fundo,
})
local pedestal = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.93),
	Size = UDim2.new(0.8, 0, 0, 34),
	BackgroundColor3 = DOURADO,
	BackgroundTransparency = 0.6,
	Parent = palco,
}, { canto(UDim.new(1, 0)) })
-- anel aceso em volta do pedestal
local anelPedestal = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.new(1, 18, 1, 8),
	BackgroundTransparency = 1,
	Parent = pedestal,
}, { canto(UDim.new(1, 0)) })
local bordaPedestal = borda(DOURADO, 2, 0.3)
bordaPedestal.Parent = anelPedestal
local vistaGrande = novo("ViewportFrame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	Ambient = Color3.fromRGB(190, 170, 170),
	LightColor = Color3.fromRGB(255, 235, 210),
	LightDirection = Vector3.new(-0.6, -1, 0.6),
	Parent = palco,
})
local semModelo = texto({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0.9),
	Size = UDim2.fromOffset(200, 200),
	Font = TITULO,
	TextSize = 80,
	BackgroundTransparency = 0.3,
	BackgroundColor3 = FUNDO_CARTAO,
	Visible = false,
	Parent = palco,
})
canto(UDim.new(1, 0)).Parent = semModelo
local bordaSem = borda(DOURADO, 3)
bordaSem.Parent = semModelo

-- lado direito: grade do elenco
local direita = novo("ScrollingFrame", {
	Position = UDim2.fromScale(0.58, 0.12),
	Size = UDim2.fromScale(0.4, 0.73),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = DOURADO,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	Parent = fundo,
}, {
	novo("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }),
	novo("UIPadding", { PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 4) }),
})

type Cartao = { botao: TextButton, borda: UIStroke, vista: ViewportFrame, letras: TextLabel }
local cartoes: { [string]: Cartao } = {}

local function atualizarSelecaoGrade()
	for id, c in pairs(cartoes) do
		local sel = id == selecionado
		c.borda.Color = if sel then DOURADO else corFuncao(id)
		c.borda.Thickness = if sel then 3 else 1.5
		c.borda.Transparency = if sel then 0 else 0.45
		c.botao.BackgroundTransparency = if sel then 0 else 0.15
	end
end

local atualizarEsquerda: () -> ()

local function montarGrade()
	for _, f in ipairs(direita:GetChildren()) do
		if f:IsA("Frame") then
			f:Destroy()
		end
	end
	table.clear(cartoes)
	for g, grupo in ipairs(Elenco.GRUPOS) do
		local secao = novo("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = g,
			Parent = direita,
		}, { novo("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
		-- cabeçalho com fio dos dois lados
		local cab = novo("Frame", {
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			LayoutOrder = 0,
			Parent = secao,
		})
		novo("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = grupo.cor,
			BackgroundTransparency = 0.4,
			BorderSizePixel = 0,
			Parent = cab,
		})
		texto({
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(0, 18),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 0,
			BackgroundColor3 = Color3.fromRGB(30, 12, 16),
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = grupo.cor,
			Text = "   " .. grupo.nome .. "   ",
			Parent = cab,
		})
		local grade = novo("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = 1,
			Parent = secao,
		}, {
			novo("UIGridLayout", {
				CellSize = UDim2.fromOffset(104, 124),
				CellPadding = UDim2.fromOffset(8, 8),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
		})
		for i, id in ipairs(grupo.ids) do
			local dados = info(id)
			local cor = corFuncao(id)
			local botao = novo("TextButton", {
				Text = "",
				BackgroundColor3 = FUNDO_CARTAO,
				AutoButtonColor = false,
				LayoutOrder = i,
				ClipsDescendants = true,
				Parent = grade,
			}, { canto(UDim.new(0, 4)) })
			local b = borda(cor, 1.5, 0.45)
			b.Parent = botao
			local vista = novo("ViewportFrame", {
				Size = UDim2.new(1, 0, 1, -34),
				BackgroundColor3 = cor:Lerp(Color3.new(0, 0, 0), 0.7),
				Ambient = Color3.fromRGB(200, 185, 185),
				LightDirection = Vector3.new(-0.5, -1, 0.5),
				Parent = botao,
			})
			local letras = texto({
				Size = UDim2.new(1, 0, 1, -34),
				Font = TITULO,
				TextSize = 40,
				TextColor3 = cor,
				Text = iniciais(dados.nome),
				Parent = botao,
			})
			letras.Visible = encaixar(vista, id, true) == nil
			texto({
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 4, 1, -14),
				Size = UDim2.new(1, -8, 0, 18),
				Font = TITULO,
				TextSize = 15,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Text = dados.nome,
				Parent = botao,
			})
			texto({
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 4, 1, -2),
				Size = UDim2.new(1, -8, 0, 12),
				Font = Enum.Font.GothamBold,
				TextSize = 9,
				TextColor3 = cor,
				Text = Elenco.NOMES_FUNCAO[Balanceamento.personagem(id).funcao] or "",
				Parent = botao,
			})
			-- marca de "golpes prontos"
			if next(Balanceamento.kit(id)) ~= nil then
				texto({
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -4, 0, 4),
					Size = UDim2.fromOffset(0, 14),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 0,
					BackgroundColor3 = DOURADO,
					TextColor3 = Color3.fromRGB(30, 15, 5),
					Font = Enum.Font.GothamBold,
					TextSize = 9,
					Text = " GOLPES ",
					Parent = botao,
				})
			end
			botao.MouseEnter:Connect(function()
				if id ~= selecionado then
					b.Transparency = 0.1
				end
			end)
			botao.MouseLeave:Connect(function()
				atualizarSelecaoGrade()
			end)
			botao.Activated:Connect(function()
				Sons.tocar("ui_clique")
				selecionado = id
				atualizarSelecaoGrade()
				atualizarEsquerda()
			end)
			cartoes[id] = { botao = botao, borda = b, vista = vista, letras = letras }
		end
	end
	atualizarSelecaoGrade()
end

-- Lista de golpes (Tab) -------------------------------------------------------------------

local painelGolpes = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(560, 430),
	BackgroundColor3 = Color3.fromRGB(18, 10, 14),
	BackgroundTransparency = 0.05,
	Visible = false,
	ZIndex = 20,
	Parent = fundo,
}, { canto(UDim.new(0, 6)), borda(DOURADO, 2) })
local tituloGolpes = texto({
	Position = UDim2.fromOffset(18, 12),
	Size = UDim2.new(1, -36, 0, 30),
	Font = TITULO,
	TextSize = 26,
	TextColor3 = DOURADO,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 21,
	Parent = painelGolpes,
})
local listaGolpes = novo("Frame", {
	Position = UDim2.fromOffset(18, 50),
	Size = UDim2.new(1, -36, 1, -64),
	BackgroundTransparency = 1,
	ZIndex = 21,
	Parent = painelGolpes,
}, { novo("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })

local ORDEM_TECLAS = { "Clique", "Shift", "Q", "E", "R", "C", "V", "G", "X", "T" }

local function linhaGolpe(ordem: number, tecla: string, nome: string, detalhe: string, emBreve: boolean)
	local l = novo("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = FUNDO_CARTAO,
		BackgroundTransparency = 0.1,
		LayoutOrder = ordem,
		ZIndex = 21,
		Parent = listaGolpes,
	}, { canto(UDim.new(0, 3)) })
	texto({
		Position = UDim2.fromOffset(6, 4),
		Size = UDim2.fromOffset(44, 22),
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromRGB(50, 34, 30),
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = DOURADO,
		Text = if tecla == "Clique" then "M1" else string.upper(tecla),
		ZIndex = 22,
		Parent = l,
	})
	texto({
		Position = UDim2.fromOffset(58, 0),
		Size = UDim2.new(0.62, -58, 1, 0),
		Font = Enum.Font.GothamBold,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Text = nome,
		ZIndex = 22,
		Parent = l,
	})
	texto({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -8, 0, 0),
		Size = UDim2.new(0.38, 0, 1, 0),
		Font = Enum.Font.GothamMedium,
		TextSize = 11,
		TextColor3 = if emBreve then Color3.fromRGB(160, 140, 130) else Color3.fromRGB(230, 215, 200),
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = detalhe,
		ZIndex = 22,
		Parent = l,
	})
end

local function preencherGolpes()
	for _, f in ipairs(listaGolpes:GetChildren()) do
		if f:IsA("Frame") then
			f:Destroy()
		end
	end
	local dados = info(selecionado)
	tituloGolpes.Text = "GOLPES · " .. string.upper(dados.nome)
	local kit = Balanceamento.kit(selecionado)
	local planejado = Elenco.PLANEJADO[selecionado] or {}
	local temKit = next(kit) ~= nil
	local combo = Balanceamento.combo(selecionado)
	for i, tecla in ipairs(ORDEM_TECLAS) do
		local def = kit[tecla]
		if tecla == "Clique" then
			linhaGolpe(i, tecla, "Combo / Carregado", string.format("%s de dano", table.concat(combo, " · ")), false)
		elseif tecla == "Shift" and not def then
			linhaGolpe(i, tecla, "Esquiva", string.format("recarga %d s", Balanceamento.ESQUIVA.recarga), false)
		elseif def then
			local nome = if def.segurar then def.nome .. " / " .. def.segurar else def.nome
			local partes: { string } = {}
			if def.dano then
				table.insert(partes, def.dano .. " de dano")
			elseif def.danoTotal then
				table.insert(partes, def.danoTotal .. " de dano")
			elseif def.escudo then
				table.insert(partes, "escudo " .. def.escudo)
			end
			if def.especial then
				table.insert(partes, "especial")
			elseif def.recarga and def.recarga > 0 then
				table.insert(partes, "recarga " .. def.recarga .. " s")
			end
			if def.cargas and def.cargas > 1 then
				table.insert(partes, def.cargas .. " cargas")
			end
			if def.estilhacos then
				table.insert(partes, def.estilhacos .. " estilhaço(s)")
			end
			linhaGolpe(i, tecla, nome, table.concat(partes, " · "), false)
		elseif not temKit and planejado[tecla] then
			linhaGolpe(i, tecla, planejado[tecla], "EM BREVE", true)
		end
	end
	linhaGolpe(90, "M2", "Golpe pesado", "lança para cima e quebra a guarda · recarga " .. Balanceamento.PESADO.recarga .. " s", false)
	linhaGolpe(91, "F", "Bloquear (segurar)", "corta 75% do dano de frente", false)
	if Balanceamento.personagem(selecionado).voa then
		linhaGolpe(99, "Espaço 2×", "Voar (Espaço sobe, Ctrl desce)", "8 s de propulsores", false)
	end
	for j, seq in ipairs(Balanceamento.SEQUENCIAS[selecionado] or {}) do
		linhaGolpe(100 + j, "COMBO", seq.nome .. " · " .. seq.teclas, seq.efeito, false)
	end
end

-- Atualiza o lado esquerdo --------------------------------------------------------------

local camGrande: Camera? = nil
local centroGrande = Vector3.zero
local distGrande = 0

atualizarEsquerda = function()
	local id = selecionado
	local dados = info(id)
	local p = Balanceamento.personagem(id)
	local cor = corFuncao(id)
	chipFuncao.Text = Elenco.NOMES_FUNCAO[p.funcao] or p.funcao
	chipFuncao.TextColor3 = cor
	bordaFuncao.Color = cor
	local grupoNome = ""
	for _, g in ipairs(Elenco.GRUPOS) do
		if table.find(g.ids, id) then
			grupoNome = g.nome
		end
	end
	chipGrupo.Text = grupoNome
	nomeGrande.Text = dados.nome
	tituloGrande.Text = string.upper(dados.titulo or "")
	descricao.Text = if dados.descricao then '"' .. dados.descricao .. '"' else ""

	local vida = Balanceamento.vida(id, 7)
	cxVida.valor.Text = tostring(vida)
	encher(cxVida, math.clamp(math.floor(vida / 110), 1, 6), cor)
	local vel = Balanceamento.velocidade(id)
	cxVel.valor.Text = tostring(vel)
	encher(cxVel, math.clamp(vel - 13, 1, 6), cor)
	if p.voa then
		cxVoo.valor.Text = "VOAR"
		encher(cxVoo, math.clamp(math.floor((p.vooVelocidade or 50) / 12), 1, 6), cor)
	else
		cxVoo.valor.Text = "PULO"
		encher(cxVoo, if p.funcao == "Vilao" then 5 else 3, cor)
	end

	camGrande, centroGrande, distGrande = encaixar(vistaGrande, id, false)
	semModelo.Visible = camGrande == nil
	semModelo.Text = iniciais(dados.nome)
	semModelo.TextColor3 = cor
	bordaSem.Color = cor
	pedestal.BackgroundColor3 = cor
	bordaPedestal.Color = cor
	if painelGolpes.Visible then
		preencherGolpes()
	end
end

-- Botões de baixo -------------------------------------------------------------------------

local verGolpes = novo("TextButton", {
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0.03, 0, 1, -20),
	Size = UDim2.fromOffset(300, 46),
	BackgroundColor3 = FUNDO_CARTAO,
	Font = TITULO,
	TextSize = 20,
	TextColor3 = Color3.new(1, 1, 1),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "     VER GOLPES",
	Parent = fundo,
}, { canto(UDim.new(0, 3)), borda(DOURADO, 1.5) })
texto({
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -8, 0.5, 0),
	Size = UDim2.fromOffset(40, 26),
	BackgroundTransparency = 0,
	BackgroundColor3 = Color3.fromRGB(50, 34, 30),
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = DOURADO,
	Text = "Tab",
	Parent = verGolpes,
})

local confirmar = novo("TextButton", {
	AnchorPoint = Vector2.new(1, 1),
	Position = UDim2.new(0.98, 0, 1, -20),
	Size = UDim2.new(0.4, 0, 0, 60),
	BackgroundColor3 = DOURADO,
	Font = TITULO,
	TextSize = 30,
	TextColor3 = Color3.fromRGB(35, 20, 8),
	TextXAlignment = Enum.TextXAlignment.Left,
	Text = "     IR PARA O TREINO",
	AutoButtonColor = true,
	Parent = fundo,
}, {
	canto(UDim.new(0, 3)),
	novo("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(255, 225, 140), Color3.fromRGB(225, 160, 50)),
		Rotation = 90,
	}),
})

local function alternarGolpes()
	painelGolpes.Visible = not painelGolpes.Visible
	if painelGolpes.Visible then
		preencherGolpes()
	end
end
verGolpes.Activated:Connect(alternarGolpes)

-- Abrir e fechar ---------------------------------------------------------------------------

local aberto = false
local montada = false

local function fecharTela()
	aberto = false
	tela.Enabled = false
	painelGolpes.Visible = false
	jogador:SetAttribute("MenuAberto", nil)
	ContextActionService:UnbindAction("SelecaoTab")
end

local function abrir()
	if aberto then
		return
	end
	aberto = true
	jogador:SetAttribute("MenuAberto", true)
	if not montada then
		carregarCatalogo()
		montarGrade()
		montada = true
	end
	local atual = jogador:GetAttribute("Personagem")
	if typeof(atual) == "string" and cartoes[atual] then
		selecionado = atual
		atualizarSelecaoGrade()
	end
	atualizarEsquerda()
	tela.Enabled = true
	fundo.BackgroundTransparency = 1
	TweenService:Create(fundo, TweenInfo.new(0.25), { BackgroundTransparency = 0 }):Play()
	ContextActionService:BindActionAtPriority("SelecaoTab", function(_, estado)
		if estado == Enum.UserInputState.Begin then
			alternarGolpes()
		end
		return Enum.ContextActionResult.Sink
	end, false, Enum.ContextActionPriority.High.Value + 10, Enum.KeyCode.Tab, Enum.KeyCode.ButtonSelect)
end

fechar.Activated:Connect(fecharTela)
confirmar.Activated:Connect(function()
	Sons.tocar("ui_confirmar")
	remTreino:FireServer("entrar", selecionado)
	fecharTela()
end)

-- gira a câmera em volta do personagem selecionado
local angulo = 0
RunService.RenderStepped:Connect(function(dt)
	if not aberto or not camGrande then
		return
	end
	angulo += dt * 0.5
	local pos = centroGrande + Vector3.new(math.sin(angulo) * distGrande, distGrande * 0.08, -math.cos(angulo) * distGrande)
	camGrande.CFrame = CFrame.lookAt(pos, centroGrande)
end)

-- a vitrine chega aos poucos do servidor: refaz as miniaturas quando aparecer modelo novo
task.spawn(function()
	local vitrine = ReplicatedStorage:WaitForChild("Vitrine")
	vitrine.ChildAdded:Connect(function(m)
		local c = cartoes[m.Name]
		if c then
			c.letras.Visible = encaixar(c.vista, m.Name, true) == nil
		end
		if aberto and m.Name == selecionado then
			atualizarEsquerda()
		end
	end)
end)

-- Botão do lobby e painel do treino ---------------------------------------------------------

local menu = novo("ScreenGui", {
	Name = "MenuTreino",
	ResetOnSpawn = false,
	DisplayOrder = 5,
	Parent = jogador:WaitForChild("PlayerGui"),
})

local function botaoMenu(pai: Instance, rotulo: string, ordem: number, destaque: boolean?): TextButton
	return novo("TextButton", {
		Size = UDim2.fromOffset(190, 34),
		BackgroundColor3 = if destaque then DOURADO else FUNDO_CARTAO,
		BackgroundTransparency = if destaque then 0 else 0.15,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = if destaque then Color3.fromRGB(35, 20, 8) else Color3.new(1, 1, 1),
		Text = rotulo,
		LayoutOrder = ordem,
		Parent = pai,
	}, { canto(UDim.new(0, 4)), borda(DOURADO, 1.2, if destaque then 1 else 0.4) })
end

local botaoLobby = botaoMenu(menu, "ARENA DE TREINO", 0, false)
botaoLobby.AnchorPoint = Vector2.new(1, 0)
botaoLobby.Position = UDim2.new(1, -16, 0, 16)
botaoLobby.Size = UDim2.fromOffset(186, 36)
botaoLobby.TextSize = 12
botaoLobby.Activated:Connect(abrir)

local painelTreino = novo("Frame", {
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -16, 0, 16),
	Size = UDim2.fromOffset(190, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	BackgroundTransparency = 1,
	Visible = false,
	Parent = menu,
}, { novo("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
texto({
	Size = UDim2.fromOffset(190, 18),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = DOURADO,
	TextXAlignment = Enum.TextXAlignment.Right,
	Text = "CAMPO DE TREINO",
	LayoutOrder = 0,
	Parent = painelTreino,
})
botaoMenu(painelTreino, "TROCAR PERSONAGEM", 1, true).Activated:Connect(abrir)
botaoMenu(painelTreino, "ENCHER ESPECIAL", 2).Activated:Connect(function()
	remTreino:FireServer("especial")
end)
botaoMenu(painelTreino, "CURAR E RECARREGAR VOO", 3).Activated:Connect(function()
	remTreino:FireServer("curar")
end)
botaoMenu(painelTreino, "ZERAR RECARGAS", 4).Activated:Connect(function()
	remTreino:FireServer("recargas")
end)
botaoMenu(painelTreino, "VOLTAR AO LOBBY", 5).Activated:Connect(function()
	remTreino:FireServer("sair")
end)

local function atualizarMenu()
	local modo = jogador:GetAttribute("Modo")
	local treino = modo == "Treino"
	botaoLobby.Visible = (modo ~= "Treino" and modo ~= "Partida")
	painelTreino.Visible = treino
	subtitulo.Text = if treino then "TROCAR PERSONAGEM · CAMPO DE TREINO" else "CAMPO DE TREINO · SEM TEMPO, SEM PARTIDA"
end
jogador:GetAttributeChangedSignal("Modo"):Connect(atualizarMenu)
atualizarMenu()

-- Abre a seleção automaticamente quando o jogador interage com o Portal da Arena de Treino no Lobby!
task.spawn(function()
	local lobbyEstado = ReplicatedStorage:WaitForChild("LobbyEstado", 15)
	if not lobbyEstado then return end
	local ev = lobbyEstado:WaitForChild("AbrirSelecaoTreino", 10)
	if ev and ev:IsA("RemoteEvent") then
		ev.OnClientEvent:Connect(abrir)
	end
end)
