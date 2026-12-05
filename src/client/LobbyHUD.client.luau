--!strict
-- HUD Principal do Lobby "Dia do Juízo":
-- - Topbar expansível (+ -> Configurações, Como Jogar, Novidades, Jogadores)
-- - Contador PRÓXIMA RODADA segmentado + Badge da Era Atual (Soberano de Ferro <-> Titã Eterno) com Objetivos da Lore
-- - Controles Art Déco no canto inferior esquerdo ([M] Armário + Ingresso Perfurado [T] LOJA | SEUS BILHETES)
-- - Auto-abertura do Tutorial ao logar no centro do selo verde
-- - Convite para Treinar com Amigo + ocultação automática no Campo de Treino

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local uiFolder = script.Parent:WaitForChild("UI")
local Tema = require(uiFolder:WaitForChild("TemaJuizo"))
local Dados = require(uiFolder:WaitForChild("ElencoDados"))
local PaineisSistema = require(uiFolder:WaitForChild("PaineisSistema"))
local PaineisColecaoLoja = require(uiFolder:WaitForChild("PaineisColecaoLoja"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("LobbyHUD")
if oldGui then
	oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "LobbyHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- Container de escala responsiva para os modais
local modalLayer = Instance.new("Frame")
modalLayer.Name = "CamadaModais"
modalLayer.Size = UDim2.fromScale(1, 1)
modalLayer.BackgroundTransparency = 1
modalLayer.ZIndex = 20
modalLayer.Parent = gui

local modalScale = Instance.new("UIScale")
modalScale.Scale = 1
modalScale.Parent = modalLayer

local function atualizarEscala()
	local cam = workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local sx = vp.X / 1180
	local sy = vp.Y / 680
	modalScale.Scale = math.clamp(math.min(sx, sy), 0.62, 1.12)
end
if workspace.CurrentCamera then
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(atualizarEscala)
end
atualizarEscala()

-- =====================================================================
-- GERENCIADOR DE MODAIS
-- =====================================================================
local modais: { [string]: Frame } = {}
local modalAtivo: string? = nil

local function fecharTodos()
	for _, frame in pairs(modais) do
		frame.Visible = false
	end
	modalAtivo = nil
end

local abrirModal: (id: string) -> ()

local modalConfig = PaineisSistema.criarConfiguracoes(modalLayer, fecharTodos)
local modalNovidades = PaineisSistema.criarNovidades(modalLayer, fecharTodos)
local modalJogadores, atualizarJogadores = PaineisSistema.criarJogadores(modalLayer, fecharTodos)
local modalTutorial, resetarTutorial = PaineisSistema.criarTutorial(modalLayer, fecharTodos)
local modalLoja, atualizarLoja = PaineisColecaoLoja.criarLoja(modalLayer, fecharTodos)
local modalArmario = PaineisColecaoLoja.criarArmario(modalLayer, fecharTodos, function()
	abrirModal("Loja")
end)

-- Modal leve de Objetivos da Era Atual (Soberano <-> Titã)
local modalEra, _, eraContent = Tema.criarMolduraModal(modalLayer, {
	Titulo = "OBJETIVO DA RODADA",
	Largura = 680,
	Altura = 370,
	AoFechar = fecharTodos,
})
local eraHeadline = Instance.new("TextLabel")
eraHeadline.Size = UDim2.new(1, 0, 0, 36)
eraHeadline.BackgroundTransparency = 1
eraHeadline.Font = Tema.Fontes.Display
eraHeadline.TextSize = 30
eraHeadline.TextColor3 = Tema.Cores.EsmeraldaBrilho
eraHeadline.Parent = eraContent

local eraArenas = Instance.new("TextLabel")
eraArenas.Size = UDim2.new(1, 0, 0, 22)
eraArenas.Position = UDim2.fromOffset(0, 38)
eraArenas.BackgroundTransparency = 1
eraArenas.Font = Tema.Fontes.Titulo
eraArenas.TextSize = 12
eraArenas.TextColor3 = Tema.Cores.OuroClaro
eraArenas.Parent = eraContent

local function criarBlocoObjetivo(yPos: number, titulo: string, corBorda: Color3): TextLabel
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 96)
	f.Position = UDim2.fromOffset(0, yPos)
	f.BackgroundColor3 = Tema.Cores.FundoProfundo
	f.BorderSizePixel = 0
	f.Parent = eraContent
	local st = Instance.new("UIStroke")
	st.Color = corBorda
	st.Thickness = 1.5
	st.Parent = f

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -24, 0, 24)
	t.Position = UDim2.fromOffset(12, 8)
	t.BackgroundTransparency = 1
	t.Text = titulo
	t.Font = Tema.Fontes.Display
	t.TextSize = 20
	t.TextColor3 = corBorda
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Parent = f

	local body = Instance.new("TextLabel")
	body.Size = UDim2.new(1, -24, 0, 56)
	body.Position = UDim2.fromOffset(12, 34)
	body.BackgroundTransparency = 1
	body.TextWrapped = true
	body.Font = Tema.Fontes.Corpo
	body.TextSize = 14
	body.TextColor3 = Tema.Cores.TextoPrincipal
	body.TextXAlignment = Enum.TextXAlignment.Left
	body.TextYAlignment = Enum.TextYAlignment.Top
	body.Parent = f
	return body
end
local lblObjTirano = criarBlocoObjetivo(74, "OBJETIVO DO TIRANO", Tema.Cores.OuroClaro)
local lblObjHerois = criarBlocoObjetivo(182, "OBJETIVO DOS HERÓIS (ESQUADRÃO + IA)", Tema.Cores.EsmeraldaBrilho)

-- Modal Convidar Amigo para a Arena de Treino
local modalConvidar, _, convContent = Tema.criarMolduraModal(modalLayer, {
	Titulo = "TREINAR COM UM AMIGO",
	Largura = 540,
	Altura = 390,
	AoFechar = fecharTodos,
})
local convInfo = Instance.new("TextLabel")
convInfo.Size = UDim2.new(1, 0, 0, 32)
convInfo.BackgroundTransparency = 1
convInfo.Text = "Escolha um jogador da sala para enviar um convite de duelo amistoso no Campo de Treino."
convInfo.TextWrapped = true
convInfo.Font = Tema.Fontes.Corpo
convInfo.TextSize = 13
convInfo.TextColor3 = Tema.Cores.TextoSecundario
convInfo.Parent = convContent

local convScroll = Instance.new("ScrollingFrame")
convScroll.Size = UDim2.new(1, 0, 1, -46)
convScroll.Position = UDim2.fromOffset(0, 42)
convScroll.BackgroundColor3 = Tema.Cores.FundoProfundo
convScroll.BorderSizePixel = 0
convScroll.ScrollBarThickness = 4
convScroll.ScrollBarImageColor3 = Tema.Cores.OuroMedio
convScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
convScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
convScroll.Parent = convContent
local convStroke = Instance.new("UIStroke")
convStroke.Color = Tema.Cores.OuroLinha
convStroke.Thickness = 1
convStroke.Parent = convScroll
Instance.new("UIListLayout", convScroll).Padding = UDim.new(0, 8)
local cPad = Instance.new("UIPadding")
cPad.PaddingTop = UDim.new(0, 10)
cPad.PaddingLeft = UDim.new(0, 10)
cPad.PaddingRight = UDim.new(0, 10)
cPad.Parent = convScroll

local function preencherListaAmigos()
	for _, c in ipairs(convScroll:GetChildren()) do
		if c:IsA("Frame") or c:IsA("TextLabel") then c:Destroy() end
	end
	local encontrou = false
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			encontrou = true
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 48)
			row.BackgroundColor3 = Tema.Cores.FundoCard
			row.BorderSizePixel = 0
			row.Parent = convScroll
			local rs = Instance.new("UIStroke")
			rs.Color = Tema.Cores.OuroLinha
			rs.Thickness = 1
			rs.Parent = row

			local nm = Instance.new("TextLabel")
			nm.Size = UDim2.new(1, -140, 1, 0)
			nm.Position = UDim2.fromOffset(14, 0)
			nm.BackgroundTransparency = 1
			nm.Text = plr.DisplayName
			nm.Font = Tema.Fontes.Subtitulo
			nm.TextSize = 15
			nm.TextColor3 = Tema.Cores.TextoPrincipal
			nm.TextXAlignment = Enum.TextXAlignment.Left
			nm.Parent = row

			local btn = Instance.new("TextButton")
			btn.Size = UDim2.fromOffset(116, 32)
			btn.Position = UDim2.new(1, -10, 0.5, 0)
			btn.AnchorPoint = Vector2.new(1, 0.5)
			btn.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
			btn.BorderSizePixel = 0
			btn.Text = "CONVIDAR"
			btn.Font = Tema.Fontes.Display
			btn.TextSize = 18
			btn.TextColor3 = Tema.Cores.TextoPrincipal
			btn.Parent = row
			local bs = Instance.new("UIStroke")
			bs.Color = Tema.Cores.OuroClaro
			bs.Thickness = 1
			bs.Parent = btn

			btn.Activated:Connect(function()
				local estado = ReplicatedStorage:FindFirstChild("LobbyEstado")
				local ev = estado and estado:FindFirstChild("ConviteTreino")
				if ev and ev:IsA("RemoteEvent") then
					ev:FireServer("enviar", plr.UserId)
					btn.Text = "ENVIADO"
					btn.BackgroundColor3 = Tema.Cores.FundoProfundo
				end
			end)
		end
	end
	if not encontrou then
		local vazio = Instance.new("TextLabel")
		vazio.Size = UDim2.new(1, 0, 0, 80)
		vazio.BackgroundTransparency = 1
		vazio.TextWrapped = true
		vazio.Text = "Nenhum outro jogador no salão agora.\nVocê pode usar [E] Treinar Solo no portal atrás do selo verde!"
		vazio.Font = Tema.Fontes.Corpo
		vazio.TextSize = 14
		vazio.TextColor3 = Tema.Cores.TextoSecundario
		vazio.Parent = convScroll
	end
end

modais["Configuracoes"] = modalConfig
modais["Novidades"] = modalNovidades
modais["Jogadores"] = modalJogadores
modais["Tutorial"] = modalTutorial
modais["Armario"] = modalArmario
modais["Loja"] = modalLoja
modais["Era"] = modalEra
modais["Convidar"] = modalConvidar

abrirModal = function(id: string)
	if modalAtivo == id then
		fecharTodos()
		return
	end
	fecharTodos()
	local alvo = modais[id]
	if alvo then
		if id == "Jogadores" then
			atualizarJogadores()
		elseif id == "Tutorial" then
			resetarTutorial()
		elseif id == "Loja" then
			atualizarLoja()
		elseif id == "Convidar" then
			preencherListaAmigos()
		end
		alvo.Visible = true
		modalAtivo = id
	end
end

-- =====================================================================
-- 1. TOPBAR EXPANSÍVEL NO TOPO ESQUERDO
-- =====================================================================
local topbarHost = Instance.new("Frame")
topbarHost.Name = "TopbarUtilidades"
topbarHost.Size = UDim2.fromOffset(320, 44)
topbarHost.Position = UDim2.fromOffset(166, 12)
topbarHost.BackgroundTransparency = 1
topbarHost.ZIndex = 10
topbarHost.Parent = gui

local function criarBotaoCircular(parent: Instance, posX: number, icone: string, dica: string, aoClicar: () -> ()): TextButton
	local btn = Instance.new("TextButton")
	btn.Name = "TopBtn_" .. icone
	btn.Size = UDim2.fromOffset(40, 40)
	btn.Position = UDim2.fromOffset(posX, 0)
	btn.BackgroundColor3 = Color3.fromRGB(16, 19, 18)
	btn.BackgroundTransparency = 0.14
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.ZIndex = 10
	btn.Parent = parent

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = btn

	local st = Instance.new("UIStroke")
	st.Color = Tema.Cores.OuroLinha
	st.Thickness = 1.4
	st.Transparency = 0.25
	st.Parent = btn

	Tema.criarIconeVetorial(btn, icone, Tema.Cores.TextoPrincipal, 18)

	local tip = Instance.new("TextLabel")
	tip.AutomaticSize = Enum.AutomaticSize.X
	tip.Size = UDim2.fromOffset(0, 22)
	tip.Position = UDim2.new(0.5, 0, 1, 6)
	tip.AnchorPoint = Vector2.new(0.5, 0)
	tip.BackgroundColor3 = Tema.Cores.FundoProfundo
	tip.Text = "  " .. dica .. "  "
	tip.Font = Tema.Fontes.Subtitulo
	tip.TextSize = 11
	tip.TextColor3 = Tema.Cores.OuroClaro
	tip.Visible = false
	tip.ZIndex = 15
	tip.Parent = btn
	local ts = Instance.new("UIStroke")
	ts.Color = Tema.Cores.OuroMedio
	ts.Thickness = 1
	ts.Parent = tip

	btn.MouseEnter:Connect(function()
		tip.Visible = true
		TweenService:Create(st, TweenInfo.new(0.14), { Color = Tema.Cores.OuroClaro, Transparency = 0 }):Play()
		TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(24, 34, 28) }):Play()
	end)
	btn.MouseLeave:Connect(function()
		tip.Visible = false
		TweenService:Create(st, TweenInfo.new(0.14), { Color = Tema.Cores.OuroLinha, Transparency = 0.25 }):Play()
		TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(16, 19, 18) }):Play()
	end)
	btn.Activated:Connect(aoClicar)
	return btn
end

local expandido = true
local toggleBtn: TextButton
local utilButtons: { TextButton } = {}

local function atualizarTopbar()
	for _, oldIcon in ipairs(toggleBtn:GetChildren()) do
		if oldIcon.Name:find("Icone_") then oldIcon:Destroy() end
	end
	Tema.criarIconeVetorial(toggleBtn, if expandido then "Fechar" else "Mais", Tema.Cores.TextoPrincipal, 16)
	for i, b in ipairs(utilButtons) do
		b.Visible = expandido
		if expandido then
			b.Position = UDim2.fromOffset(i * 48 - 10, 0)
			TweenService:Create(b, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = UDim2.fromOffset(i * 48, 0),
			}):Play()
		end
	end
end

toggleBtn = criarBotaoCircular(topbarHost, 0, "Fechar", "Menu", function()
	expandido = not expandido
	atualizarTopbar()
end)

table.insert(utilButtons, criarBotaoCircular(topbarHost, 48, "Engrenagem", "Configurações", function() abrirModal("Configuracoes") end))
table.insert(utilButtons, criarBotaoCircular(topbarHost, 96, "Ajuda", "Como Jogar", function() abrirModal("Tutorial") end))
table.insert(utilButtons, criarBotaoCircular(topbarHost, 144, "Jornal", "O Que Há de Novo", function() abrirModal("Novidades") end))
table.insert(utilButtons, criarBotaoCircular(topbarHost, 192, "Jogadores", "Jogadores [P]", function() abrirModal("Jogadores") end))

-- =====================================================================
-- 2. TOPO CENTRAL: PRÓXIMA RODADA + BADGE DE ERA (SOBERANO <-> TITÃ)
-- =====================================================================
local timerHost = Instance.new("Frame")
timerHost.Name = "ProximaRodada"
timerHost.Size = UDim2.fromOffset(290, 92)
timerHost.Position = UDim2.new(0.5, 0, 0, 12)
timerHost.AnchorPoint = Vector2.new(0.5, 0)
timerHost.BackgroundTransparency = 1
timerHost.ZIndex = 10
timerHost.Parent = gui

for _, side in ipairs({ -1, 1 }) do
	local line = Instance.new("Frame")
	line.Size = UDim2.fromOffset(38, 1)
	line.Position = UDim2.new(0.5 + side * 0.28, 0, 0, 10)
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.BackgroundColor3 = Tema.Cores.OuroMedio
	line.BackgroundTransparency = 0.25
	line.BorderSizePixel = 0
	line.Parent = timerHost
end

local roundTitle = Instance.new("TextLabel")
roundTitle.Size = UDim2.new(1, 0, 0, 18)
roundTitle.Position = UDim2.fromOffset(0, 1)
roundTitle.BackgroundTransparency = 1
roundTitle.Text = "PRÓXIMA RODADA"
roundTitle.Font = Tema.Fontes.Titulo
roundTitle.TextSize = 11
roundTitle.TextColor3 = Tema.Cores.OuroClaro
roundTitle.TextStrokeColor3 = Color3.new(0, 0, 0)
roundTitle.TextStrokeTransparency = 0.45
roundTitle.Parent = timerHost

local timerShadow = Instance.new("TextLabel")
timerShadow.Size = UDim2.new(1, 0, 0, 34)
timerShadow.Position = UDim2.fromOffset(2, 18)
timerShadow.BackgroundTransparency = 1
timerShadow.Text = "0:35"
timerShadow.Font = Tema.Fontes.Display
timerShadow.TextSize = 34
timerShadow.TextColor3 = Color3.new(0, 0, 0)
timerShadow.TextTransparency = 0.35
timerShadow.Parent = timerHost

local timerLabel = Instance.new("TextLabel")
timerLabel.Name = "TimerLabel"
timerLabel.Size = UDim2.new(1, 0, 0, 34)
timerLabel.Position = UDim2.fromOffset(0, 16)
timerLabel.BackgroundTransparency = 1
timerLabel.Text = "0:35"
timerLabel.Font = Tema.Fontes.Display
timerLabel.TextSize = 34
timerLabel.TextColor3 = Tema.Cores.TextoPrincipal
timerLabel.Parent = timerHost

local TOTAL_PIPS = 14
local timerPips: { Frame } = {}
local pipsRow = Instance.new("Frame")
pipsRow.Size = UDim2.fromOffset(TOTAL_PIPS * 11 - 3, 5)
pipsRow.Position = UDim2.new(0.5, 0, 0, 54)
pipsRow.AnchorPoint = Vector2.new(0.5, 0)
pipsRow.BackgroundTransparency = 1
pipsRow.Parent = timerHost
for i = 1, TOTAL_PIPS do
	local pip = Instance.new("Frame")
	pip.Size = UDim2.fromOffset(8, 5)
	pip.Position = UDim2.fromOffset((i - 1) * 11, 0)
	pip.BackgroundColor3 = Tema.Cores.OuroClaro
	pip.BorderSizePixel = 0
	pip.Parent = pipsRow
	timerPips[i] = pip
end

-- Botão discreto da Era Atual (Soberano de Ferro <-> Titã Eterno) clicável para ver os objetivos!
local eraPill = Instance.new("TextButton")
eraPill.Name = "BotaoEraAtual"
eraPill.AutomaticSize = Enum.AutomaticSize.X
eraPill.Size = UDim2.fromOffset(0, 26)
eraPill.Position = UDim2.new(0.5, 0, 0, 66)
eraPill.AnchorPoint = Vector2.new(0.5, 0)
eraPill.BackgroundColor3 = Tema.Cores.FundoProfundo
eraPill.BackgroundTransparency = 0.08
eraPill.BorderSizePixel = 0
eraPill.Text = "ERA: DIA DO JUÍZO • SOBERANO DE FERRO"
eraPill.Font = Tema.Fontes.Titulo
eraPill.TextSize = 14
eraPill.TextColor3 = Tema.Cores.OuroClaro -- texto claro; a cor da Era fica na borda (legível em tela pequena)
eraPill.Parent = timerHost
local eraPad = Instance.new("UIPadding")
eraPad.PaddingLeft = UDim.new(0, 14)
eraPad.PaddingRight = UDim.new(0, 14)
eraPad.Parent = eraPill
local eraPillSt = Instance.new("UIStroke")
eraPillSt.Color = Tema.Cores.EsmeraldaVivo
eraPillSt.Thickness = 1.5
eraPillSt.Parent = eraPill
eraPill.Activated:Connect(function()
	abrirModal("Era")
end)

-- =====================================================================
-- 3. CANTO INFERIOR ESQUERDO: [M] ARMÁRIO + [T] INGRESSO LOJA | SEUS BILHETES
-- =====================================================================
local bottomLeft = Instance.new("Frame")
bottomLeft.Name = "ControlesInferiores"
bottomLeft.Size = UDim2.fromOffset(316, 206)
bottomLeft.Position = UDim2.new(0, 18, 1, -18)
bottomLeft.AnchorPoint = Vector2.new(0, 1)
bottomLeft.BackgroundTransparency = 1
bottomLeft.ZIndex = 10
bottomLeft.Parent = gui

local btnArmario = Instance.new("TextButton")
btnArmario.Name = "BotaoArmario"
btnArmario.Size = UDim2.fromOffset(96, 110)
btnArmario.Position = UDim2.fromOffset(6, 6)
btnArmario.BackgroundColor3 = Tema.Cores.FundoProfundo
btnArmario.BorderSizePixel = 0
btnArmario.AutoButtonColor = false
btnArmario.Text = ""
btnArmario.ZIndex = 10
btnArmario.Parent = bottomLeft

local armOuter = Instance.new("UIStroke")
armOuter.Color = Tema.Cores.OuroMedio
armOuter.Thickness = 2
armOuter.Parent = btnArmario

local armInner = Instance.new("Frame")
armInner.Size = UDim2.new(1, -8, 1, -8)
armInner.Position = UDim2.fromOffset(4, 4)
armInner.BackgroundColor3 = Tema.Cores.FundoPainel
armInner.BorderSizePixel = 0
armInner.ZIndex = 10
armInner.Parent = btnArmario
local armInnerSt = Instance.new("UIStroke")
armInnerSt.Color = Tema.Cores.OuroLinha
armInnerSt.Thickness = 1
armInnerSt.Parent = armInner

Tema.criarBadgeTecla(btnArmario, "M", UDim2.fromOffset(-7, -7), 22)

local armNum = Instance.new("TextLabel")
armNum.Size = UDim2.new(1, -12, 0, 20)
armNum.Position = UDim2.fromOffset(6, 5)
armNum.BackgroundColor3 = Tema.Cores.FundoProfundo
armNum.Text = "07"
armNum.Font = Tema.Fontes.Display
armNum.TextSize = 15
armNum.TextColor3 = Tema.Cores.OuroClaro
armNum.ZIndex = 11
armNum.Parent = armInner
local armNumSt = Instance.new("UIStroke")
armNumSt.Color = Tema.Cores.OuroLinha
armNumSt.Thickness = 1
armNumSt.Parent = armNum

local armIconHost = Instance.new("Frame")
armIconHost.Size = UDim2.fromOffset(38, 42)
armIconHost.Position = UDim2.new(0.5, 0, 0, 29)
armIconHost.AnchorPoint = Vector2.new(0.5, 0)
armIconHost.BackgroundTransparency = 1
armIconHost.ZIndex = 11
armIconHost.Parent = armInner
Tema.criarIconeVetorial(armIconHost, "Armario", Tema.Cores.OuroMedio, 34)

local armFoot = Instance.new("Frame")
armFoot.Size = UDim2.new(1, -8, 0, 22)
armFoot.Position = UDim2.new(0, 4, 1, -26)
armFoot.BackgroundColor3 = Tema.Cores.OuroMedio
armFoot.BorderSizePixel = 0
armFoot.ZIndex = 11
armFoot.Parent = armInner
Tema.aplicarGradienteOuro(armFoot)

local armFootLbl = Instance.new("TextLabel")
armFootLbl.Size = UDim2.fromScale(1, 1)
armFootLbl.BackgroundTransparency = 1
armFootLbl.Text = "ARMÁRIO"
armFootLbl.Font = Tema.Fontes.Display
armFootLbl.TextSize = 16
armFootLbl.TextColor3 = Tema.Cores.FundoProfundo
armFootLbl.ZIndex = 12
armFootLbl.Parent = armFoot

Tema.adicionarHover(btnArmario, Tema.Cores.FundoProfundo, Color3.fromRGB(22, 34, 28))
btnArmario.Activated:Connect(function() abrirModal("Armario") end)

-- Botão discreto [B] EMOTES ao lado do Armário + faixa rápida de Emotes 3D!
local btnEmotes = Instance.new("TextButton")
btnEmotes.Name = "BotaoEmotes"
btnEmotes.Size = UDim2.fromOffset(92, 46)
btnEmotes.Position = UDim2.fromOffset(112, 70)
btnEmotes.BackgroundColor3 = Tema.Cores.FundoProfundo
btnEmotes.BorderSizePixel = 0
btnEmotes.AutoButtonColor = false
btnEmotes.Text = "EMOTES"
btnEmotes.Font = Tema.Fontes.Display
btnEmotes.TextSize = 18
btnEmotes.TextColor3 = Tema.Cores.OuroClaro
btnEmotes.ZIndex = 10
btnEmotes.Parent = bottomLeft
local emSt = Instance.new("UIStroke")
emSt.Color = Tema.Cores.OuroMedio
emSt.Thickness = 1.5
emSt.Parent = btnEmotes
Tema.criarBadgeTecla(btnEmotes, "B", UDim2.fromOffset(-7, -7), 22)
Tema.adicionarHover(btnEmotes, Tema.Cores.FundoProfundo, Color3.fromRGB(22, 34, 28))

local barraEmotes = Instance.new("Frame")
barraEmotes.Name = "BarraEmotesRapida"
barraEmotes.AnchorPoint = Vector2.new(0.5, 1)
barraEmotes.Position = UDim2.new(0.5, 0, 1, -22)
barraEmotes.Size = UDim2.fromOffset(580, 74)
barraEmotes.BackgroundColor3 = Tema.Cores.FundoProfundo
barraEmotes.BorderSizePixel = 0
barraEmotes.Visible = false
barraEmotes.ZIndex = 16
barraEmotes.Parent = gui
local beSt = Instance.new("UIStroke")
beSt.Color = Tema.Cores.OuroMedio
beSt.Thickness = 2
beSt.Parent = barraEmotes

local beTit = Instance.new("TextLabel")
beTit.AnchorPoint = Vector2.new(0.5, 0.5)
beTit.Position = UDim2.new(0.5, 0, 0, 0)
beTit.Size = UDim2.fromOffset(160, 20)
beTit.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
beTit.Text = "EMOTES DO SALÃO [B]"
beTit.Font = Tema.Fontes.Titulo
beTit.TextSize = 10
beTit.TextColor3 = Tema.Cores.TextoPrincipal
beTit.ZIndex = 17
beTit.Parent = barraEmotes
local beTitSt = Instance.new("UIStroke")
beTitSt.Color = Tema.Cores.OuroClaro
beTitSt.Thickness = 1
beTitSt.Parent = beTit

for idx, em in ipairs(Dados.Emotes) do
	local eb = Instance.new("TextButton")
	eb.Size = UDim2.fromOffset(132, 44)
	eb.Position = UDim2.fromOffset(14 + (idx - 1) * 140, 20)
	eb.BackgroundColor3 = Tema.Cores.FundoCard
	eb.BorderSizePixel = 0
	eb.TextWrapped = true
	eb.Text = em.Nome
	eb.Font = Tema.Fontes.Display
	eb.TextSize = 14
	eb.TextColor3 = Tema.Cores.TextoPrincipal
	eb.ZIndex = 17
	eb.Parent = barraEmotes
	local ebs = Instance.new("UIStroke")
	ebs.Color = Tema.Cores.OuroLinha
	ebs.Thickness = 1.2
	ebs.Parent = eb
	Tema.adicionarHover(eb, Tema.Cores.FundoCard, Color3.fromRGB(22, 44, 32))
	eb.Activated:Connect(function()
		local est = ReplicatedStorage:FindFirstChild("LobbyEstado")
		local evEm = est and est:FindFirstChild("UsarEmote")
		if evEm and evEm:IsA("RemoteEvent") then
			evEm:FireServer(em.Id)
		end
		barraEmotes.Visible = false
	end)
end

local function alternarBarraEmotes()
	barraEmotes.Visible = not barraEmotes.Visible
end
btnEmotes.Activated:Connect(alternarBarraEmotes)

local ticketHost = Instance.new("Frame")
ticketHost.Name = "IngressoLoja"
ticketHost.Size = UDim2.fromOffset(298, 76)
ticketHost.Position = UDim2.new(0, 6, 1, -78)
ticketHost.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
ticketHost.BorderSizePixel = 0
ticketHost.ZIndex = 10
ticketHost.Parent = bottomLeft
Tema.aplicarGradienteEsmeralda(ticketHost)

local tkStroke = Instance.new("UIStroke")
tkStroke.Color = Tema.Cores.OuroClaro
tkStroke.Thickness = 2
tkStroke.Parent = ticketHost

local tkInner = Instance.new("Frame")
tkInner.Size = UDim2.new(1, -8, 1, -8)
tkInner.Position = UDim2.fromOffset(4, 4)
tkInner.BackgroundTransparency = 1
tkInner.ZIndex = 11
tkInner.Parent = ticketHost
local tkInnerSt = Instance.new("UIStroke")
tkInnerSt.Color = Tema.Cores.OuroMedio
tkInnerSt.Thickness = 1
tkInnerSt.Transparency = 0.3
tkInnerSt.Parent = tkInner

for _, sx in ipairs({ 0, 1 }) do
	local notch = Instance.new("Frame")
	notch.Size = UDim2.fromOffset(12, 12)
	notch.Position = UDim2.new(sx, 0, 0.5, 0)
	notch.AnchorPoint = Vector2.new(0.5, 0.5)
	notch.BackgroundColor3 = Color3.fromRGB(9, 12, 11)
	notch.BorderSizePixel = 0
	notch.ZIndex = 14
	notch.Parent = ticketHost
	local nc = Instance.new("UICorner")
	nc.CornerRadius = UDim.new(1, 0)
	nc.Parent = notch
end

Tema.criarBadgeTecla(ticketHost, "T", UDim2.fromOffset(-7, -7), 22)

local btnLoja = Instance.new("TextButton")
btnLoja.Name = "BotaoLoja"
btnLoja.Size = UDim2.new(0.62, 0, 1, 0)
btnLoja.BackgroundTransparency = 1
btnLoja.Text = ""
btnLoja.ZIndex = 12
btnLoja.Parent = ticketHost

local lojaAdmit = Instance.new("TextLabel")
lojaAdmit.Size = UDim2.new(1, 0, 0, 14)
lojaAdmit.Position = UDim2.fromOffset(0, 7)
lojaAdmit.BackgroundTransparency = 1
lojaAdmit.Text = "Dia do Juízo • Admitir 1"
lojaAdmit.Font = Tema.Fontes.Subtitulo
lojaAdmit.TextSize = 10
lojaAdmit.TextColor3 = Tema.Cores.OuroClaro
lojaAdmit.ZIndex = 12
lojaAdmit.Parent = btnLoja

local lojaTitle = Instance.new("TextLabel")
lojaTitle.Size = UDim2.new(1, 0, 0, 36)
lojaTitle.Position = UDim2.fromOffset(0, 20)
lojaTitle.BackgroundTransparency = 1
lojaTitle.Text = "LOJA"
lojaTitle.Font = Tema.Fontes.Display
lojaTitle.TextSize = 36
lojaTitle.TextColor3 = Tema.Cores.OuroClaro
lojaTitle.ZIndex = 12
lojaTitle.Parent = btnLoja

local diaRow = Instance.new("Frame")
diaRow.Size = UDim2.fromOffset(66, 8)
diaRow.Position = UDim2.new(0.5, 0, 1, -13)
diaRow.AnchorPoint = Vector2.new(0.5, 0)
diaRow.BackgroundTransparency = 1
diaRow.ZIndex = 12
diaRow.Parent = btnLoja
for i = 1, 5 do
	local d = Instance.new("Frame")
	d.Size = UDim2.fromOffset(6, 6)
	d.Position = UDim2.fromOffset((i - 1) * 15, 1)
	d.Rotation = 45
	d.BackgroundColor3 = Tema.Cores.EsmeraldaBrilho
	d.BorderSizePixel = 0
	d.ZIndex = 12
	d.Parent = diaRow
end

btnLoja.Activated:Connect(function() abrirModal("Loja") end)

for i = 1, 9 do
	local dot = Instance.new("Frame")
	dot.Size = UDim2.fromOffset(2, 4)
	dot.Position = UDim2.new(0.62, 0, 0, 6 + (i - 1) * 7.5)
	dot.BackgroundColor3 = Tema.Cores.OuroClaro
	dot.BorderSizePixel = 0
	dot.ZIndex = 13
	dot.Parent = ticketHost
end

local stub = Instance.new("TextButton")
stub.Name = "CanhotoBilhetes"
stub.Size = UDim2.new(0.38, -2, 1, 0)
stub.Position = UDim2.new(0.62, 2, 0, 0)
stub.BackgroundColor3 = Tema.Cores.FundoProfundo
stub.BackgroundTransparency = 0.16
stub.BorderSizePixel = 0
stub.Text = ""
stub.ZIndex = 12
stub.Parent = ticketHost
stub.Activated:Connect(function() abrirModal("Loja") end)

local stubTitle = Instance.new("TextLabel")
stubTitle.Size = UDim2.new(1, 0, 0, 15)
stubTitle.Position = UDim2.fromOffset(0, 7)
stubTitle.BackgroundTransparency = 1
stubTitle.Text = "SEUS BILHETES"
stubTitle.Font = Tema.Fontes.Titulo
stubTitle.TextSize = 9
stubTitle.TextColor3 = Tema.Cores.OuroTextoSuave
stubTitle.ZIndex = 13
stubTitle.Parent = stub

local stubIcon = Instance.new("Frame")
stubIcon.Size = UDim2.fromOffset(24, 18)
stubIcon.Position = UDim2.new(0.5, 0, 0, 24)
stubIcon.AnchorPoint = Vector2.new(0.5, 0)
stubIcon.BackgroundTransparency = 1
stubIcon.ZIndex = 13
stubIcon.Parent = stub
Tema.criarIconeVetorial(stubIcon, "Bilhete", Tema.Cores.EsmeraldaVivo, 22)

local bilVal = Instance.new("TextLabel")
bilVal.Name = "ValorBilhetes"
bilVal.Size = UDim2.new(1, 0, 0, 28)
bilVal.Position = UDim2.fromOffset(0, 44)
bilVal.BackgroundTransparency = 1
bilVal.Text = "1.750"
bilVal.Font = Tema.Fontes.Display
bilVal.TextSize = 26
bilVal.TextColor3 = Tema.Cores.TextoPrincipal
bilVal.ZIndex = 13
bilVal.Parent = stub

-- =====================================================================
-- 4. TOAST DE CONVITE DE AMIGO PARA TREINO (canto superior direito)
-- =====================================================================
local toast = Instance.new("Frame")
toast.Name = "ConviteRecebido"
toast.Size = UDim2.fromOffset(310, 96)
toast.Position = UDim2.new(1, -18, 0, 74)
toast.AnchorPoint = Vector2.new(1, 0)
toast.BackgroundColor3 = Tema.Cores.FundoProfundo
toast.BorderSizePixel = 0
toast.Visible = false
toast.ZIndex = 18
toast.Parent = gui
local toastSt = Instance.new("UIStroke")
toastSt.Color = Tema.Cores.EsmeraldaBrilho
toastSt.Thickness = 2
toastSt.Parent = toast

local toastLbl = Instance.new("TextLabel")
toastLbl.Size = UDim2.new(1, -20, 0, 40)
toastLbl.Position = UDim2.fromOffset(10, 8)
toastLbl.BackgroundTransparency = 1
toastLbl.TextWrapped = true
toastLbl.Text = "Um amigo convidou você para o Campo de Treino!"
toastLbl.Font = Tema.Fontes.Subtitulo
toastLbl.TextSize = 13
toastLbl.TextColor3 = Tema.Cores.TextoPrincipal
toastLbl.TextXAlignment = Enum.TextXAlignment.Left
toastLbl.Parent = toast

local btnAceitar = Instance.new("TextButton")
btnAceitar.Size = UDim2.fromOffset(136, 30)
btnAceitar.Position = UDim2.new(0, 10, 1, -38)
btnAceitar.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
btnAceitar.BorderSizePixel = 0
btnAceitar.Text = "ACEITAR"
btnAceitar.Font = Tema.Fontes.Display
btnAceitar.TextSize = 18
btnAceitar.TextColor3 = Tema.Cores.TextoPrincipal
btnAceitar.Parent = toast

local btnRecusar = Instance.new("TextButton")
btnRecusar.Size = UDim2.fromOffset(136, 30)
btnRecusar.Position = UDim2.new(1, -146, 1, -38)
btnRecusar.BackgroundColor3 = Tema.Cores.FundoCard
btnRecusar.BorderSizePixel = 0
btnRecusar.Text = "RECUSAR"
btnRecusar.Font = Tema.Fontes.Display
btnRecusar.TextSize = 18
btnRecusar.TextColor3 = Tema.Cores.TextoSecundario
btnRecusar.Parent = toast

-- =====================================================================
-- 5. ATALHOS, OCULTAÇÃO NO TREINO, SINCRONIZAÇÃO E TUTORIAL AO LOGAR
-- =====================================================================
local function atualizarVisibilidadeModo()
	local modo = player:GetAttribute("Modo")
	local foraDoLobby = (modo == "Treino" or modo == "Partida")
	gui.Enabled = not foraDoLobby
	if foraDoLobby then
		fecharTodos()
	end
end
player:GetAttributeChangedSignal("Modo"):Connect(atualizarVisibilidadeModo)
atualizarVisibilidadeModo()

UserInputService.InputBegan:Connect(function(input, gp)
	if gp or not gui.Enabled then return end
	if input.KeyCode == Enum.KeyCode.M then
		abrirModal("Armario")
	elseif input.KeyCode == Enum.KeyCode.T then
		abrirModal("Loja")
	elseif input.KeyCode == Enum.KeyCode.P then
		abrirModal("Jogadores")
	elseif input.KeyCode == Enum.KeyCode.B then
		alternarBarraEmotes()
	elseif input.KeyCode == Enum.KeyCode.Escape then
		if modalAtivo then fecharTodos() end
		barraEmotes.Visible = false
	end
end)

local function atualizarBilhetesHUD()
	local b = (player:GetAttribute("Bilhetes") :: number?) or 1750
	bilVal.Text = Tema.formatarNumero(b)
	atualizarLoja()
end
player:GetAttributeChangedSignal("Bilhetes"):Connect(atualizarBilhetesHUD)
atualizarBilhetesHUD()

task.spawn(function()
	local estado = ReplicatedStorage:WaitForChild("LobbyEstado", 15)
	if not estado then return end

	-- Sincronizar timer
	local tempo = estado:WaitForChild("TempoRestante", 10) :: IntValue?
	local totalObj = estado:FindFirstChild("TempoTotal") :: IntValue?
	if tempo then
		local function atualizarTempo()
			local seg = math.max(0, tempo.Value)
			local total = if totalObj and totalObj.Value > 0 then totalObj.Value else 35
			local texto = string.format("%d:%02d", math.floor(seg / 60), seg % 60)
			timerLabel.Text = texto
			timerShadow.Text = texto
			local ativos = math.ceil((seg / total) * TOTAL_PIPS)
			local urgente = seg <= 5
			timerLabel.TextColor3 = if urgente then Color3.fromRGB(255, 118, 92) else Tema.Cores.TextoPrincipal
			for i, pip in ipairs(timerPips) do
				if i <= ativos then
					pip.BackgroundColor3 = if urgente then Color3.fromRGB(245, 92, 76) else Tema.Cores.OuroClaro
				else
					pip.BackgroundColor3 = Color3.fromRGB(36, 44, 40)
				end
			end
		end
		tempo.Changed:Connect(atualizarTempo)
		atualizarTempo()
	end

	-- Sincronizar Era Atual (Soberano <-> Titã)
	local eraObj = estado:FindFirstChild("EraAtual") :: StringValue?
	local function atualizarEra()
		local id = if eraObj and Dados.Eras[eraObj.Value] then eraObj.Value else "Soberano"
		local info = Dados.Eras[id]
		eraPill.Text = string.format("ERA: %s • %s", info.NomeEra, info.TiranoNome)
		eraPillSt.Color = info.Cor
		eraHeadline.Text = info.NomeEra .. " — " .. info.TiranoNome
		eraHeadline.TextColor3 = info.Cor
		eraArenas.Text = "ARENAS DA ERA:  " .. info.Arenas
		lblObjTirano.Text = info.ObjetivoTirano
		lblObjHerois.Text = info.ObjetivoHerois
	end
	if eraObj then
		eraObj.Changed:Connect(atualizarEra)
	end
	atualizarEra()

	-- Convite de Treino com Amigo
	local evConv = estado:FindFirstChild("ConviteTreino")
	if evConv and evConv:IsA("RemoteEvent") then
		evConv.OnClientEvent:Connect(function(acao: string, _uid: number?, nomeAmigo: string?)
			if acao == "abrir_lista" then
				abrirModal("Convidar")
			elseif acao == "recebido" and nomeAmigo then
				toastLbl.Text = nomeAmigo .. " convidou você para duelar no Campo de Treino!"
				toast.Visible = true
			end
		end)
		btnAceitar.Activated:Connect(function()
			toast.Visible = false
			evConv:FireServer("aceitar")
		end)
		btnRecusar.Activated:Connect(function()
			toast.Visible = false
			evConv:FireServer("recusar")
		end)
	end
end)

-- Abre a tela de Como Jogar / Tutorial automaticamente assim que o jogador loga!
-- Ao fechar/pular, o jogador já está no centro do círculo verde brilhante olhando para o Trono.
if player:GetAttribute("TutorialVisto") ~= true then
	player:SetAttribute("TutorialVisto", true)
	task.delay(0.55, function()
		if player:GetAttribute("Modo") ~= "Treino" and modalAtivo == nil then
			abrirModal("Tutorial")
		end
	end)
end
