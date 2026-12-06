--!strict
-- HUD de Partida (Obsidiana • Ouro Antigo • Esmeralda Catedral — Zero AI Slop):
--   1. Tela ESCOLHA SEU HERÓI (dividida por Frentes: Titã vs Vale de Kiraha / Cidadela de Varnak vs Nova York,
--      modelos 3D voxel rotacionando no pedestal dourado, cadeado BLOQUEADO / TOMADO POR, rodapé +IA)
--   2. Tela VOCÊ É O TIRANO (modelo 3D do Tirano, grade 3x2 de Poderes/Joias, SEU OBJETIVO em 3 etapas)
--   3. Barra superior de Objetivo e Vida do Tirano durante a Batalha
--   4. Tela ELENCO / CAST pós-partida (grade 4x2 com modelos 3D dos heróis/bots, dano, ★ MELHOR JOGADOR e PULAR >>)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Tema = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("TemaJuizo"))
local ElencoDados = require(script.Parent.Parent:WaitForChild("UI"):WaitForChild("ElencoDados"))
local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Elenco = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Elenco"))

local remotos = ReplicatedStorage:WaitForChild("PartidaRemotos")
local remEstado = remotos:WaitForChild("Estado") :: RemoteEvent
local remEscolher = remotos:WaitForChild("EscolherHeroi") :: RemoteEvent
local remPronto = remotos:WaitForChild("TiranoPronto") :: RemoteEvent
local remPular = remotos:WaitForChild("PularElenco") :: RemoteEvent
local remObjetivo = remotos:WaitForChild("Objetivo") :: RemoteEvent

local PRECOS_HEROI: { [string]: number } = {
	Tita = 2500,
	Fenix = 2000,
	Magnetico = 1800,
	DamaDoCaos = 1600,
	TochaHumano = 1500,
	Sifao = 1400,
}

local function nomeHeroi(id: string): string
	for _, h in ipairs(ElencoDados.Personagens) do
		if h.Id == id then
			return h.Nome
		end
	end
	return id
end

local function corFuncao(id: string): Color3
	return Elenco.CORES_FUNCAO[Balanceamento.personagem(id).funcao] or Tema.Cores.OuroClaro
end

local function possuiHeroi(id: string): boolean
	if not PRECOS_HEROI[id] then
		return true
	end
	return player:GetAttribute("Possui_heroi_" .. id) == true
end

-- Encaixa modelo 3D voxel da Vitrine em qualquer ViewportFrame
local function encaixarModelo3D(vp: ViewportFrame, id: string, rosto: boolean): (Camera?, Vector3, number)
	vp:ClearAllChildren()
	local vit = ReplicatedStorage:FindFirstChild("Vitrine")
	local mod = vit and vit:FindFirstChild(id)
	if not mod or not mod:IsA("Model") then
		return nil, Vector3.zero, 0
	end
	local copia = mod:Clone()
	copia.Parent = vp
	local cam = Instance.new("Camera")
	cam.FieldOfView = 30
	cam.Parent = vp
	vp.CurrentCamera = cam

	local cf, tam = copia:GetBoundingBox()
	local centro = cf.Position
	local altura = tam.Y
	if rosto then
		local head = copia:FindFirstChild("Head") :: BasePart?
		if head then
			centro = head.Position - Vector3.new(0, head.Size.Y * 0.55, 0)
			altura = head.Size.Y * 3.1
		end
	end
	local dist = (altura / 2) / math.tan(math.rad(cam.FieldOfView / 2)) * 1.18
	cam.CFrame = CFrame.lookAt(centro + Vector3.new(0, 0, -dist), centro)
	return cam, centro, dist
end

-- =====================================================================
-- GUI RAIZ DE PARTIDA
-- =====================================================================
local gui = Instance.new("ScreenGui")
gui.Name = "PartidaHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 25
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

-- =====================================================================
-- 1. TELA DE SELEÇÃO (MODO HERÓI & MODO TIRANO — Fiel às referências 1 e 3)
-- =====================================================================
local telaSel = Instance.new("Frame")
telaSel.Name = "TelaSelecaoPartida"
telaSel.Size = UDim2.fromScale(1, 1)
telaSel.BackgroundColor3 = Color3.fromRGB(10, 14, 13)
telaSel.BorderSizePixel = 0
telaSel.Visible = false
telaSel.Parent = gui

local selGrad = Instance.new("UIGradient")
selGrad.Rotation = 38
selGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 36, 26)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(11, 16, 15)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 9, 10)),
})
selGrad.Parent = telaSel

for i = 1, 7 do
	local beam = Instance.new("Frame")
	beam.AnchorPoint = Vector2.new(0.5, 0.5)
	beam.Position = UDim2.fromScale(0.32, 0.55)
	beam.Size = UDim2.new(0, 4, 2, 0)
	beam.Rotation = -65 + i * 19
	beam.BackgroundColor3 = Tema.Cores.OuroMedio
	beam.BackgroundTransparency = 0.93
	beam.BorderSizePixel = 0
	beam.Parent = telaSel
end

-- Barra Superior da Seleção (3 blocos: Tirano da Rodada | Timer central | Heróis Prontos)
local topoEsq = Instance.new("Frame")
topoEsq.Size = UDim2.fromOffset(320, 62)
topoEsq.Position = UDim2.fromOffset(22, 18)
topoEsq.BackgroundColor3 = Tema.Cores.FundoProfundo
topoEsq.BorderSizePixel = 0
topoEsq.Parent = telaSel
local stTE = Instance.new("UIStroke")
stTE.Color = Tema.Cores.EpicoRoxo
stTE.Thickness = 2
stTE.Parent = topoEsq

local lblTopoEsqSub = Instance.new("TextLabel")
lblTopoEsqSub.Size = UDim2.new(1, -16, 0, 16)
lblTopoEsqSub.Position = UDim2.fromOffset(12, 8)
lblTopoEsqSub.BackgroundTransparency = 1
lblTopoEsqSub.Text = "TIRANO DESTA RODADA"
lblTopoEsqSub.Font = Tema.Fontes.Titulo
lblTopoEsqSub.TextSize = 11
lblTopoEsqSub.TextColor3 = Tema.Cores.OuroClaro
lblTopoEsqSub.TextXAlignment = Enum.TextXAlignment.Left
lblTopoEsqSub.Parent = topoEsq

local lblTopoEsqNome = Instance.new("TextLabel")
lblTopoEsqNome.Size = UDim2.new(1, -16, 0, 28)
lblTopoEsqNome.Position = UDim2.fromOffset(12, 26)
lblTopoEsqNome.BackgroundTransparency = 1
lblTopoEsqNome.Text = "SOBERANO DE FERRO"
lblTopoEsqNome.Font = Tema.Fontes.Display
lblTopoEsqNome.TextSize = 24
lblTopoEsqNome.TextColor3 = Tema.Cores.TextoPrincipal
lblTopoEsqNome.TextXAlignment = Enum.TextXAlignment.Left
lblTopoEsqNome.Parent = topoEsq

-- Timer Central com fita sobreposta (fiel à referência!)
local topoCentro = Instance.new("Frame")
topoCentro.AnchorPoint = Vector2.new(0.5, 0)
topoCentro.Position = UDim2.new(0.5, 0, 0, 20)
topoCentro.Size = UDim2.fromOffset(310, 60)
topoCentro.BackgroundColor3 = Tema.Cores.FundoProfundo
topoCentro.BorderSizePixel = 0
topoCentro.Parent = telaSel
local stTC = Instance.new("UIStroke")
stTC.Color = Tema.Cores.OuroMedio
stTC.Thickness = 1.5
stTC.Parent = topoCentro

local fitaSel = Instance.new("Frame")
fitaSel.AnchorPoint = Vector2.new(0.5, 0.5)
fitaSel.Position = UDim2.new(0.5, 0, 0, 0)
fitaSel.Size = UDim2.fromOffset(196, 22)
fitaSel.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
fitaSel.BorderSizePixel = 0
fitaSel.Parent = topoCentro
local stFS = Instance.new("UIStroke")
stFS.Color = Tema.Cores.OuroClaro
stFS.Thickness = 1.5
stFS.Parent = fitaSel

local lblFitaSel = Instance.new("TextLabel")
lblFitaSel.Size = UDim2.fromScale(1, 1)
lblFitaSel.BackgroundTransparency = 1
lblFitaSel.Text = "ESCOLHA SEU HERÓI"
lblFitaSel.Font = Tema.Fontes.Display
lblFitaSel.TextSize = 16
lblFitaSel.TextColor3 = Tema.Cores.TextoPrincipal
lblFitaSel.Parent = fitaSel

local lblTimerSel = Instance.new("TextLabel")
lblTimerSel.Size = UDim2.new(1, 0, 0, 32)
lblTimerSel.Position = UDim2.fromOffset(0, 12)
lblTimerSel.BackgroundTransparency = 1
lblTimerSel.Text = "22 s"
lblTimerSel.Font = Tema.Fontes.Display
lblTimerSel.TextSize = 30
lblTimerSel.TextColor3 = Tema.Cores.OuroClaro
lblTimerSel.Parent = topoCentro

local pipsSel: { Frame } = {}
local pipsSelRow = Instance.new("Frame")
pipsSelRow.AnchorPoint = Vector2.new(0.5, 1)
pipsSelRow.Position = UDim2.new(0.5, 0, 1, -7)
pipsSelRow.Size = UDim2.fromOffset(22 * 10 - 2, 5)
pipsSelRow.BackgroundTransparency = 1
pipsSelRow.Parent = topoCentro
for i = 1, 22 do
	local p = Instance.new("Frame")
	p.Size = UDim2.fromOffset(7, 5)
	p.Position = UDim2.fromOffset((i - 1) * 10, 0)
	p.BackgroundColor3 = Tema.Cores.OuroClaro
	p.BorderSizePixel = 0
	p.Parent = pipsSelRow
	pipsSel[i] = p
end

-- Topo Direito: Heróis prontos
local topoDir = Instance.new("Frame")
topoDir.AnchorPoint = Vector2.new(1, 0)
topoDir.Position = UDim2.new(1, -22, 0, 18)
topoDir.Size = UDim2.fromOffset(300, 62)
topoDir.BackgroundColor3 = Tema.Cores.FundoProfundo
topoDir.BorderSizePixel = 0
topoDir.Parent = telaSel
local stTD = Instance.new("UIStroke")
stTD.Color = Tema.Cores.OuroMedio
stTD.Thickness = 1.5
stTD.Parent = topoDir

local lblProntosNum = Instance.new("TextLabel")
lblProntosNum.Size = UDim2.fromOffset(64, 46)
lblProntosNum.Position = UDim2.fromOffset(10, 8)
lblProntosNum.BackgroundColor3 = Tema.Cores.FundoCard
lblProntosNum.Text = "0/1"
lblProntosNum.Font = Tema.Fontes.Display
lblProntosNum.TextSize = 26
lblProntosNum.TextColor3 = Tema.Cores.OuroClaro
lblProntosNum.Parent = topoDir
local stPN = Instance.new("UIStroke")
stPN.Color = Tema.Cores.OuroLinha
stPN.Thickness = 1
stPN.Parent = lblProntosNum

local lblProntosSub = Instance.new("TextLabel")
lblProntosSub.Size = UDim2.new(1, -90, 0, 16)
lblProntosSub.Position = UDim2.fromOffset(84, 10)
lblProntosSub.BackgroundTransparency = 1
lblProntosSub.Text = "HERÓIS PRONTOS"
lblProntosSub.Font = Tema.Fontes.Titulo
lblProntosSub.TextSize = 10
lblProntosSub.TextColor3 = Tema.Cores.TextoApagado
lblProntosSub.TextXAlignment = Enum.TextXAlignment.Left
lblProntosSub.Parent = topoDir

local lblProntosTxt = Instance.new("TextLabel")
lblProntosTxt.Size = UDim2.new(1, -90, 0, 26)
lblProntosTxt.Position = UDim2.fromOffset(84, 26)
lblProntosTxt.BackgroundTransparency = 1
lblProntosTxt.Text = "1 RESTANTE PARA ESCOLHER"
lblProntosTxt.Font = Tema.Fontes.Display
lblProntosTxt.TextSize = 19
lblProntosTxt.TextColor3 = Tema.Cores.TextoPrincipal
lblProntosTxt.TextXAlignment = Enum.TextXAlignment.Left
lblProntosTxt.Parent = topoDir

-- Coluna Esquerda: Info do Personagem Selecionado / Tirano
local colEsq = Instance.new("Frame")
colEsq.Position = UDim2.fromScale(0.025, 0.14)
colEsq.Size = UDim2.fromScale(0.25, 0.66)
colEsq.BackgroundTransparency = 1
colEsq.Parent = telaSel

local chipFunc = Instance.new("TextLabel")
chipFunc.AutomaticSize = Enum.AutomaticSize.X
chipFunc.Size = UDim2.fromOffset(0, 24)
chipFunc.BackgroundColor3 = Tema.Cores.FundoCard
chipFunc.Text = "  DANO  "
chipFunc.Font = Tema.Fontes.Display
chipFunc.TextSize = 16
chipFunc.TextColor3 = Tema.Cores.OuroClaro
chipFunc.Parent = colEsq
local stCF = Instance.new("UIStroke")
stCF.Color = Tema.Cores.OuroClaro
stCF.Thickness = 1.5
stCF.Parent = chipFunc

local chipFrente = Instance.new("TextLabel")
chipFrente.AutomaticSize = Enum.AutomaticSize.X
chipFrente.Size = UDim2.fromOffset(0, 24)
chipFrente.Position = UDim2.fromOffset(102, 0)
chipFrente.BackgroundColor3 = Tema.Cores.FundoCard
chipFrente.Text = "  LUTAS EM TITÃ  "
chipFrente.Font = Tema.Fontes.Subtitulo
chipFrente.TextSize = 12
chipFrente.TextColor3 = Tema.Cores.TextoPrincipal
chipFrente.Parent = colEsq
local stCFr = Instance.new("UIStroke")
stCFr.Color = Tema.Cores.OuroLinha
stCFr.Thickness = 1
stCFr.Parent = chipFrente

local lblHeroiNome = Instance.new("TextLabel")
lblHeroiNome.Position = UDim2.fromOffset(0, 34)
lblHeroiNome.Size = UDim2.new(1, 0, 0, 56)
lblHeroiNome.BackgroundTransparency = 1
lblHeroiNome.Text = "Forja Solar"
lblHeroiNome.Font = Tema.Fontes.Display
lblHeroiNome.TextScaled = true
lblHeroiNome.TextColor3 = Tema.Cores.TextoPrincipal
lblHeroiNome.TextXAlignment = Enum.TextXAlignment.Left
lblHeroiNome.Parent = colEsq

local lblHeroiDesc = Instance.new("TextLabel")
lblHeroiDesc.Position = UDim2.fromOffset(0, 96)
lblHeroiDesc.Size = UDim2.new(1, 0, 0, 54)
lblHeroiDesc.BackgroundTransparency = 1
lblHeroiDesc.TextWrapped = true
lblHeroiDesc.Text = '"Armadura nanotecnológica articulada."'
lblHeroiDesc.Font = Tema.Fontes.Corpo
lblHeroiDesc.TextSize = 13
lblHeroiDesc.TextColor3 = Tema.Cores.TextoSecundario
lblHeroiDesc.TextXAlignment = Enum.TextXAlignment.Left
lblHeroiDesc.TextYAlignment = Enum.TextYAlignment.Top
lblHeroiDesc.Parent = colEsq

local function criarCaixaStat(titulo: string, idx: number): (TextLabel, { Frame })
	local box = Instance.new("Frame")
	box.Size = UDim2.new(0.31, 0, 0, 68)
	box.Position = UDim2.new((idx - 1) * 0.34, 0, 0, 162)
	box.BackgroundColor3 = Tema.Cores.FundoCard
	box.BorderSizePixel = 0
	box.Parent = colEsq
	local bs = Instance.new("UIStroke")
	bs.Color = Tema.Cores.OuroLinha
	bs.Thickness = 1.2
	bs.Parent = box

	local val = Instance.new("TextLabel")
	val.Size = UDim2.new(1, 0, 0, 30)
	val.Position = UDim2.fromOffset(0, 6)
	val.BackgroundTransparency = 1
	val.Text = "360"
	val.Font = Tema.Fontes.Display
	val.TextSize = 26
	val.TextColor3 = Tema.Cores.TextoPrincipal
	val.Parent = box

	local rot = Instance.new("TextLabel")
	rot.Size = UDim2.new(1, 0, 0, 12)
	rot.Position = UDim2.fromOffset(0, 36)
	rot.BackgroundTransparency = 1
	rot.Text = titulo
	rot.Font = Tema.Fontes.Titulo
	rot.TextSize = 9
	rot.TextColor3 = Tema.Cores.TextoApagado
	rot.Parent = box

	local segs: { Frame } = {}
	for i = 1, 6 do
		local s = Instance.new("Frame")
		s.Size = UDim2.new(0.13, 0, 0, 5)
		s.Position = UDim2.new(0.06 + (i - 1) * 0.15, 0, 1, -12)
		s.BackgroundColor3 = Tema.Cores.OuroClaro
		s.BorderSizePixel = 0
		s.Parent = box
		segs[i] = s
	end
	return val, segs
end

local stVidaVal, stVidaSegs = criarCaixaStat("VIDA", 1)
local stVelVal, stVelSegs = criarCaixaStat("VELOCIDADE", 2)
local stMovVal, stMovSegs = criarCaixaStat("MOVIMENTO", 3)

-- Palco 3D Central com Pedestal Dourado Art Déco
local palco3D = Instance.new("Frame")
palco3D.Position = UDim2.fromScale(0.28, 0.12)
palco3D.Size = UDim2.fromScale(0.24, 0.72)
palco3D.BackgroundTransparency = 1
palco3D.Parent = telaSel

local pedBase = Instance.new("Frame")
pedBase.AnchorPoint = Vector2.new(0.5, 0.5)
pedBase.Position = UDim2.fromScale(0.5, 0.89)
pedBase.Size = UDim2.new(0.84, 0, 0, 28)
pedBase.BackgroundColor3 = Tema.Cores.OuroEscuro
pedBase.BackgroundTransparency = 0.25
pedBase.BorderSizePixel = 0
pedBase.Parent = palco3D
local stPB = Instance.new("UIStroke")
stPB.Color = Tema.Cores.OuroClaro
stPB.Thickness = 2
stPB.Parent = pedBase

local vpGrande = Instance.new("ViewportFrame")
vpGrande.Size = UDim2.fromScale(1, 0.92)
vpGrande.BackgroundTransparency = 1
vpGrande.Ambient = Color3.fromRGB(205, 200, 195)
vpGrande.LightColor = Color3.fromRGB(255, 240, 215)
vpGrande.LightDirection = Vector3.new(-0.5, -1, 0.5)
vpGrande.Parent = palco3D

-- Painel Direito A: Grade de Heróis dividida por 2 Frentes (para Heróis)
local dirHerois = Instance.new("ScrollingFrame")
dirHerois.Name = "GradeFrentes"
dirHerois.Position = UDim2.fromScale(0.535, 0.13)
dirHerois.Size = UDim2.fromScale(0.44, 0.71)
dirHerois.BackgroundTransparency = 1
dirHerois.BorderSizePixel = 0
dirHerois.ScrollBarThickness = 4
dirHerois.ScrollBarImageColor3 = Tema.Cores.OuroMedio
dirHerois.AutomaticCanvasSize = Enum.AutomaticSize.Y
dirHerois.CanvasSize = UDim2.new()
dirHerois.Parent = telaSel
local dhList = Instance.new("UIListLayout")
dhList.Padding = UDim.new(0, 14)
dhList.SortOrder = Enum.SortOrder.LayoutOrder
dhList.Parent = dirHerois

-- Painel Direito B: 6 Poderes / Joias + SEU OBJETIVO (para o Tirano — fiel à referência 3!)
local dirTirano = Instance.new("Frame")
dirTirano.Name = "PainelTirano"
dirTirano.Position = UDim2.fromScale(0.535, 0.14)
dirTirano.Size = UDim2.fromScale(0.44, 0.69)
dirTirano.BackgroundColor3 = Tema.Cores.FundoPainel
dirTirano.BorderSizePixel = 0
dirTirano.Visible = false
dirTirano.Parent = telaSel
local stDT = Instance.new("UIStroke")
stDT.Color = Tema.Cores.EpicoRoxo
stDT.Thickness = 2
stDT.Parent = dirTirano

local tagPoderes = Instance.new("TextLabel")
tagPoderes.Position = UDim2.fromOffset(14, -12)
tagPoderes.Size = UDim2.fromOffset(174, 24)
tagPoderes.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
tagPoderes.Text = "SEUS PODERES"
tagPoderes.Font = Tema.Fontes.Display
tagPoderes.TextSize = 15
tagPoderes.TextColor3 = Tema.Cores.TextoPrincipal
tagPoderes.Parent = dirTirano
local stTP = Instance.new("UIStroke")
stTP.Color = Tema.Cores.OuroClaro
stTP.Thickness = 1.5
stTP.Parent = tagPoderes

local gridPoderes = Instance.new("Frame")
gridPoderes.Position = UDim2.fromOffset(14, 22)
gridPoderes.Size = UDim2.new(1, -28, 0, 210)
gridPoderes.BackgroundTransparency = 1
gridPoderes.Parent = dirTirano
local gpLayout = Instance.new("UIGridLayout")
gpLayout.CellSize = UDim2.new(0.32, 0, 0, 96)
gpLayout.CellPadding = UDim2.new(0.02, 0, 0, 10)
gpLayout.Parent = gridPoderes

local objHost = Instance.new("Frame")
objHost.Position = UDim2.fromOffset(14, 244)
objHost.Size = UDim2.new(1, -28, 1, -256)
objHost.BackgroundTransparency = 1
objHost.Parent = dirTirano

-- Rodapé da Seleção: Frentes (+IA) à esquerda + Botão CONFIRMAR / PRONTO! à direita
local rodapeSel = Instance.new("Frame")
rodapeSel.AnchorPoint = Vector2.new(0, 1)
rodapeSel.Position = UDim2.new(0.025, 0, 1, -18)
rodapeSel.Size = UDim2.new(0.49, 0, 0, 74)
rodapeSel.BackgroundTransparency = 1
rodapeSel.Parent = telaSel
local rodLayout = Instance.new("UIListLayout")
rodLayout.FillDirection = Enum.FillDirection.Horizontal
rodLayout.Padding = UDim.new(0, 10)
rodLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
rodLayout.Parent = rodapeSel

local btnConfirmar = Instance.new("TextButton")
btnConfirmar.AnchorPoint = Vector2.new(1, 1)
btnConfirmar.Position = UDim2.new(0.975, 0, 1, -18)
btnConfirmar.Size = UDim2.new(0.44, 0, 0, 62)
btnConfirmar.BackgroundColor3 = Tema.Cores.OuroMedio
btnConfirmar.BorderSizePixel = 0
btnConfirmar.Text = "   CONFIRMAR"
btnConfirmar.Font = Tema.Fontes.Display
btnConfirmar.TextSize = 30
btnConfirmar.TextColor3 = Tema.Cores.FundoProfundo
btnConfirmar.TextXAlignment = Enum.TextXAlignment.Left
btnConfirmar.Parent = telaSel
local stBtnC = Instance.new("UIStroke")
stBtnC.Color = Tema.Cores.OuroClaro
stBtnC.Thickness = 2
stBtnC.Parent = btnConfirmar

-- =====================================================================
-- 2. BARRA SUPERIOR DE OBJETIVO DURANTE A BATALHA
-- =====================================================================
local barraObj = Instance.new("Frame")
barraObj.Name = "ObjetivoBatalha"
barraObj.AnchorPoint = Vector2.new(0.5, 0)
barraObj.Position = UDim2.new(0.5, 0, 0, 10)
barraObj.Size = UDim2.fromOffset(660, 64)
barraObj.BackgroundColor3 = Tema.Cores.FundoProfundo
barraObj.BackgroundTransparency = 0.14
barraObj.BorderSizePixel = 0
barraObj.Visible = false
barraObj.Parent = gui
local stBO = Instance.new("UIStroke")
stBO.Color = Tema.Cores.OuroMedio
stBO.Thickness = 1.5
stBO.Parent = barraObj

local lblObjTexto = Instance.new("TextLabel")
lblObjTexto.Size = UDim2.new(1, -96, 0, 22)
lblObjTexto.Position = UDim2.fromOffset(12, 6)
lblObjTexto.BackgroundTransparency = 1
lblObjTexto.Text = "DETENHAM O TIRANO!"
lblObjTexto.Font = Tema.Fontes.Titulo
lblObjTexto.TextSize = 12
lblObjTexto.TextTruncate = Enum.TextTruncate.AtEnd
lblObjTexto.TextColor3 = Tema.Cores.OuroClaro
lblObjTexto.TextXAlignment = Enum.TextXAlignment.Left
lblObjTexto.Parent = barraObj

local lblObjTempo = Instance.new("TextLabel")
lblObjTempo.Size = UDim2.fromOffset(70, 22)
lblObjTempo.Position = UDim2.new(1, -80, 0, 6)
lblObjTempo.BackgroundTransparency = 1
lblObjTempo.Text = "2:30"
lblObjTempo.Font = Tema.Fontes.Display
lblObjTempo.TextSize = 20
lblObjTempo.TextColor3 = Tema.Cores.TextoPrincipal
lblObjTempo.TextXAlignment = Enum.TextXAlignment.Right
lblObjTempo.Parent = barraObj

local bossHpBg = Instance.new("Frame")
bossHpBg.Size = UDim2.new(1, -24, 0, 18)
bossHpBg.Position = UDim2.fromOffset(12, 34)
bossHpBg.BackgroundColor3 = Color3.fromRGB(28, 20, 24)
bossHpBg.BorderSizePixel = 0
bossHpBg.Parent = barraObj
local stBH = Instance.new("UIStroke")
stBH.Color = Tema.Cores.OuroLinha
stBH.Thickness = 1
stBH.Parent = bossHpBg

local bossHpFill = Instance.new("Frame")
bossHpFill.Size = UDim2.fromScale(1, 1)
bossHpFill.BackgroundColor3 = Tema.Cores.EsmeraldaVivo
bossHpFill.BorderSizePixel = 0
bossHpFill.Parent = bossHpBg

local lblBossHp = Instance.new("TextLabel")
lblBossHp.Size = UDim2.fromScale(1, 1)
lblBossHp.BackgroundTransparency = 1
lblBossHp.Text = "SOBERANO DE FERRO  •  1900 / 1900"
lblBossHp.Font = Tema.Fontes.Titulo
lblBossHp.TextSize = 11
lblBossHp.TextColor3 = Tema.Cores.TextoPrincipal
lblBossHp.Parent = bossHpBg

-- =====================================================================
-- 3. TELA ELENCO / CAST PÓS-PARTIDA (Fiel à referência 2!)
-- =====================================================================
local telaElenco = Instance.new("Frame")
telaElenco.Name = "TelaElencoPosPartida"
telaElenco.Size = UDim2.fromScale(1, 1)
telaElenco.BackgroundColor3 = Color3.fromRGB(8, 10, 12)
telaElenco.BorderSizePixel = 0
telaElenco.Visible = false
telaElenco.Parent = gui

local lblElencoTitulo = Instance.new("TextLabel")
lblElencoTitulo.AnchorPoint = Vector2.new(0.5, 0)
lblElencoTitulo.Position = UDim2.new(0.5, 0, 0, 18)
lblElencoTitulo.Size = UDim2.fromOffset(480, 32)
lblElencoTitulo.BackgroundTransparency = 1
lblElencoTitulo.Text = "E L E N C O"
lblElencoTitulo.Font = Tema.Fontes.Display
lblElencoTitulo.TextSize = 26
lblElencoTitulo.TextColor3 = Tema.Cores.OuroClaro
lblElencoTitulo.Parent = telaElenco

local lblElencoResultado = Instance.new("TextLabel")
lblElencoResultado.AnchorPoint = Vector2.new(0.5, 0)
lblElencoResultado.Position = UDim2.new(0.5, 0, 0, 50)
lblElencoResultado.Size = UDim2.fromOffset(640, 22)
lblElencoResultado.BackgroundTransparency = 1
lblElencoResultado.Text = "VITÓRIA DOS HERÓIS  •  +350 BILHETES"
lblElencoResultado.Font = Tema.Fontes.Titulo
lblElencoResultado.TextSize = 13
lblElencoResultado.TextColor3 = Tema.Cores.EsmeraldaBrilho
lblElencoResultado.Parent = telaElenco

local gridElenco = Instance.new("Frame")
gridElenco.AnchorPoint = Vector2.new(0.5, 0.5)
gridElenco.Position = UDim2.fromScale(0.5, 0.51)
gridElenco.Size = UDim2.fromScale(0.92, 0.72)
gridElenco.BackgroundTransparency = 1
gridElenco.Parent = telaElenco
local geLayout = Instance.new("UIGridLayout")
geLayout.CellSize = UDim2.new(0.24, 0, 0.48, 0)
geLayout.CellPadding = UDim2.new(0.012, 0, 0.03, 0)
geLayout.Parent = gridElenco

local btnPular = Instance.new("TextButton")
btnPular.AnchorPoint = Vector2.new(1, 1)
btnPular.Position = UDim2.new(0.96, 0, 1, -20)
btnPular.Size = UDim2.fromOffset(146, 40)
btnPular.BackgroundColor3 = Tema.Cores.FundoPainel
btnPular.BorderSizePixel = 0
btnPular.Text = "PULAR  >>"
btnPular.Font = Tema.Fontes.Display
btnPular.TextSize = 20
btnPular.TextColor3 = Tema.Cores.OuroClaro
btnPular.Parent = telaElenco
local stPular = Instance.new("UIStroke")
stPular.Color = Tema.Cores.OuroMedio
stPular.Thickness = 2
stPular.Parent = btnPular

btnPular.Activated:Connect(function()
	remPular:FireServer()
	btnPular.Text = "AGUARDANDO..."
end)

-- =====================================================================
-- LÓGICA DE RENDERIZAÇÃO E ROTAÇÃO 3D
-- =====================================================================
local estadoAtual: any = nil
local selecionadoId = "ForjaSolar"
local camGrande: Camera? = nil
local centroGrande = Vector3.zero
local distGrande = 0
local anguloCam = 0

RunService.RenderStepped:Connect(function(dt)
	if not telaSel.Visible or not camGrande then
		return
	end
	anguloCam += dt * 0.55
	local pos = centroGrande + Vector3.new(math.sin(anguloCam) * distGrande, distGrande * 0.08, -math.cos(anguloCam) * distGrande)
	camGrande.CFrame = CFrame.lookAt(pos, centroGrande)
end)

local function atualizarDestaqueEsquerda(id: string, nomeFrente: string)
	local p = Balanceamento.personagem(id)
	local cor = corFuncao(id)
	chipFunc.Text = "  " .. (Elenco.NOMES_FUNCAO[p.funcao] or string.upper(p.funcao)) .. "  "
	chipFunc.TextColor3 = cor
	stCF.Color = cor
	chipFrente.Text = "  " .. nomeFrente .. "  "

	lblHeroiNome.Text = nomeHeroi(id)
	local desc = ""
	for _, h in ipairs(ElencoDados.Personagens) do
		if h.Id == id then
			desc = h.Descricao
			break
		end
	end
	lblHeroiDesc.Text = '"' .. desc .. '"'

	local vida = Balanceamento.vida(id, 7)
	stVidaVal.Text = tostring(vida)
	local nv = math.clamp(math.floor(vida / 110), 1, 6)
	for i, s in ipairs(stVidaSegs) do
		s.BackgroundColor3 = cor
		s.BackgroundTransparency = if i <= nv then 0 else 0.8
	end

	local vel = Balanceamento.velocidade(id)
	stVelVal.Text = tostring(vel)
	local nvel = math.clamp(vel - 13, 1, 6)
	for i, s in ipairs(stVelSegs) do
		s.BackgroundColor3 = Tema.Cores.OuroClaro
		s.BackgroundTransparency = if i <= nvel then 0 else 0.8
	end

	stMovVal.Text = if p.voa then "VOAR" else "SALTO"
	local nmov = if p.voa then 5 else 3
	for i, s in ipairs(stMovSegs) do
		s.BackgroundColor3 = Tema.Cores.EsmeraldaBrilho
		s.BackgroundTransparency = if i <= nmov then 0 else 0.8
	end

	camGrande, centroGrande, distGrande = encaixarModelo3D(vpGrande, id, false)
end

local function atualizarBotaoConfirmar()
	if not estadoAtual then return end
	if estadoAtual.voceEhTirano then
		btnConfirmar.Text = if estadoAtual.tiranoPronto then "   PRONTO! AGUARDANDO HERÓIS..." else "   PRONTO!"
		btnConfirmar.BackgroundColor3 = if estadoAtual.tiranoPronto then Tema.Cores.EsmeraldaFundo else Tema.Cores.OuroMedio
		btnConfirmar.TextColor3 = if estadoAtual.tiranoPronto then Tema.Cores.TextoPrincipal else Tema.Cores.FundoProfundo
		return
	end
	local dono = estadoAtual.tomados[selecionadoId]
	if not possuiHeroi(selecionadoId) then
		btnConfirmar.Text = "   BLOQUEADO (" .. tostring(PRECOS_HEROI[selecionadoId]) .. " BILHETES)"
		btnConfirmar.BackgroundColor3 = Tema.Cores.FundoCard
		btnConfirmar.TextColor3 = Tema.Cores.TextoApagado
	elseif dono and dono ~= player.DisplayName then
		btnConfirmar.Text = "   JÁ FOI PEGO POR " .. string.upper(dono)
		btnConfirmar.BackgroundColor3 = Tema.Cores.FundoCard
		btnConfirmar.TextColor3 = Tema.Cores.TextoApagado
	elseif estadoAtual.suaEscolha == selecionadoId then
		btnConfirmar.Text = "   CONFIRMADO!"
		btnConfirmar.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
		btnConfirmar.TextColor3 = Tema.Cores.TextoPrincipal
	else
		btnConfirmar.Text = "   CONFIRMAR"
		btnConfirmar.BackgroundColor3 = Tema.Cores.OuroMedio
		btnConfirmar.TextColor3 = Tema.Cores.FundoProfundo
	end
end

btnConfirmar.Activated:Connect(function()
	if not estadoAtual then return end
	if estadoAtual.voceEhTirano then
		remPronto:FireServer()
	else
		if possuiHeroi(selecionadoId) then
			remEscolher:FireServer(selecionadoId)
		end
	end
end)

local function reconstruirFrentes(dados: any)
	for _, ch in ipairs(dirHerois:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end

	local function montarSecaoFrente(ordem: number, fData: any)
		local sec = Instance.new("Frame")
		sec.Size = UDim2.new(1, -8, 0, 0)
		sec.AutomaticSize = Enum.AutomaticSize.Y
		sec.BackgroundTransparency = 1
		sec.LayoutOrder = ordem
		sec.Parent = dirHerois
		local sl = Instance.new("UIListLayout")
		sl.Padding = UDim.new(0, 8)
		sl.SortOrder = Enum.SortOrder.LayoutOrder
		sl.Parent = sec

		local cab = Instance.new("Frame")
		cab.Size = UDim2.new(1, 0, 0, 20)
		cab.BackgroundTransparency = 1
		cab.LayoutOrder = 0
		cab.Parent = sec
		local linha = Instance.new("Frame")
		linha.AnchorPoint = Vector2.new(0, 0.5)
		linha.Position = UDim2.fromScale(0, 0.5)
		linha.Size = UDim2.new(1, 0, 0, 1)
		linha.BackgroundColor3 = Tema.Cores.OuroMedio
		linha.BackgroundTransparency = 0.4
		linha.BorderSizePixel = 0
		linha.Parent = cab
		local tit = Instance.new("TextLabel")
		tit.AnchorPoint = Vector2.new(0.5, 0.5)
		tit.Position = UDim2.fromScale(0.5, 0.5)
		tit.AutomaticSize = Enum.AutomaticSize.X
		tit.Size = UDim2.fromOffset(0, 20)
		tit.BackgroundColor3 = Color3.fromRGB(12, 18, 16)
		tit.Text = "   FRENTE: " .. fData.nome .. " (" .. tostring(fData.vagas) .. " VAGAS)   "
		tit.Font = Tema.Fontes.Titulo
		tit.TextSize = 11
		tit.TextColor3 = Tema.Cores.OuroClaro
		tit.Parent = cab

		local grade = Instance.new("Frame")
		grade.Size = UDim2.new(1, 0, 0, 0)
		grade.AutomaticSize = Enum.AutomaticSize.Y
		grade.BackgroundTransparency = 1
		grade.LayoutOrder = 1
		grade.Parent = sec
		local gl = Instance.new("UIGridLayout")
		gl.CellSize = UDim2.fromOffset(112, 134)
		gl.CellPadding = UDim2.fromOffset(8, 8)
		gl.SortOrder = Enum.SortOrder.LayoutOrder
		gl.Parent = grade

		for idx, hId in ipairs(fData.herois) do
			local cor = corFuncao(hId)
			local dono = dados.tomados[hId]
			local bloqueado = not possuiHeroi(hId)
			local sel = (hId == selecionadoId)

			local card = Instance.new("TextButton")
			card.Text = ""
			card.AutoButtonColor = false
			card.BackgroundColor3 = Tema.Cores.FundoCard
			card.BorderSizePixel = 0
			card.ClipsDescendants = true
			card.LayoutOrder = idx
			card.Parent = grade
			local st = Instance.new("UIStroke")
			st.Color = if sel then Tema.Cores.OuroClaro else cor
			st.Thickness = if sel then 2.5 else 1.2
			st.Transparency = if sel then 0 else 0.45
			st.Parent = card

			local vp = Instance.new("ViewportFrame")
			vp.Size = UDim2.new(1, 0, 1, -36)
			vp.BackgroundColor3 = cor:Lerp(Color3.fromRGB(10, 12, 14), 0.72)
			vp.Ambient = Color3.fromRGB(205, 200, 195)
			vp.LightDirection = Vector3.new(-0.5, -1, 0.5)
			vp.Parent = card
			encaixarModelo3D(vp, hId, true)

			if bloqueado or (dono and dono ~= player.DisplayName) then
				local ov = Instance.new("Frame")
				ov.Size = UDim2.new(1, 0, 1, -36)
				ov.BackgroundColor3 = Color3.new(0, 0, 0)
				ov.BackgroundTransparency = 0.35
				ov.BorderSizePixel = 0
				ov.Parent = card

				local tagOv = Instance.new("TextLabel")
				tagOv.AnchorPoint = Vector2.new(0.5, 0.5)
				tagOv.Position = UDim2.fromScale(0.5, 0.5)
				tagOv.Size = UDim2.new(0.9, 0, 0, 34)
				tagOv.BackgroundColor3 = Tema.Cores.FundoProfundo
				tagOv.TextWrapped = true
				tagOv.Text = if bloqueado then ("BLOQUEADO\n" .. tostring(PRECOS_HEROI[hId]) .. " BILHETES") else ("TOMADO POR\n" .. string.upper(dono))
				tagOv.Font = Tema.Fontes.Titulo
				tagOv.TextSize = 9
				tagOv.TextColor3 = Tema.Cores.OuroClaro
				tagOv.Parent = ov
				local stOv = Instance.new("UIStroke")
				stOv.Color = Tema.Cores.OuroMedio
				stOv.Thickness = 1
				stOv.Parent = tagOv
			end

			local nm = Instance.new("TextLabel")
			nm.Size = UDim2.new(1, -6, 0, 18)
			nm.Position = UDim2.new(0, 3, 1, -32)
			nm.BackgroundTransparency = 1
			nm.Text = nomeHeroi(hId)
			nm.Font = Tema.Fontes.Display
			nm.TextSize = 14
			nm.TextColor3 = Tema.Cores.TextoPrincipal
			nm.TextTruncate = Enum.TextTruncate.AtEnd
			nm.Parent = card

			local fn = Instance.new("TextLabel")
			fn.Size = UDim2.new(1, -6, 0, 12)
			fn.Position = UDim2.new(0, 3, 1, -14)
			fn.BackgroundTransparency = 1
			fn.Text = Elenco.NOMES_FUNCAO[Balanceamento.personagem(hId).funcao] or ""
			fn.Font = Tema.Fontes.Titulo
			fn.TextSize = 9
			fn.TextColor3 = cor
			fn.Parent = card

			card.Activated:Connect(function()
				selecionadoId = hId
				atualizarDestaqueEsquerda(hId, "LUTAS EM " .. fData.nome)
				atualizarBotaoConfirmar()
				reconstruirFrentes(estadoAtual)
			end)
		end
	end

	montarSecaoFrente(1, dados.frente1)
	montarSecaoFrente(2, dados.frente2)
end

local function reconstruirPainelTirano(dados: any)
	for _, c in ipairs(gridPoderes:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	for _, c in ipairs(objHost:GetChildren()) do
		c:Destroy()
	end

	for _, pod in ipairs(dados.poderesTirano) do
		local card = Instance.new("Frame")
		card.BackgroundColor3 = Tema.Cores.FundoCard
		card.BorderSizePixel = 0
		card.Parent = gridPoderes
		local cs = Instance.new("UIStroke")
		cs.Color = if pod.possui then pod.cor else Tema.Cores.OuroLinha
		cs.Thickness = if pod.possui then 1.5 else 1
		cs.Parent = card

		local key = Instance.new("TextLabel")
		key.AnchorPoint = Vector2.new(1, 0)
		key.Position = UDim2.new(1, -6, 0, 6)
		key.Size = UDim2.fromOffset(22, 20)
		key.BackgroundColor3 = Tema.Cores.FundoProfundo
		key.Text = pod.tecla
		key.Font = Tema.Fontes.Titulo
		key.TextSize = 11
		key.TextColor3 = Tema.Cores.OuroClaro
		key.Parent = card

		local gema = Instance.new("Frame")
		gema.AnchorPoint = Vector2.new(0.5, 0)
		gema.Position = UDim2.new(0.5, 0, 0, 14)
		gema.Size = UDim2.fromOffset(22, 22)
		gema.Rotation = 45
		gema.BackgroundColor3 = pod.cor
		gema.BackgroundTransparency = if pod.possui then 0.05 else 0.72
		gema.BorderSizePixel = 0
		gema.Parent = card

		local tit = Instance.new("TextLabel")
		tit.Size = UDim2.new(1, -8, 0, 16)
		tit.Position = UDim2.new(0, 4, 1, -34)
		tit.BackgroundTransparency = 1
		tit.Text = pod.nome
		tit.Font = Tema.Fontes.Titulo
		tit.TextSize = 10
		tit.TextColor3 = pod.cor
		tit.Parent = card

		local st = Instance.new("TextLabel")
		st.Size = UDim2.new(1, -8, 0, 14)
		st.Position = UDim2.new(0, 4, 1, -18)
		st.BackgroundTransparency = 1
		st.Text = pod.status
		st.Font = Tema.Fontes.Corpo
		st.TextSize = 10
		st.TextColor3 = if pod.possui then Tema.Cores.TextoPrincipal else Tema.Cores.TextoApagado
		st.Parent = card
	end

	local objTit = Instance.new("TextLabel")
	objTit.Size = UDim2.new(1, 0, 0, 18)
	objTit.BackgroundTransparency = 1
	objTit.Text = "SEU OBJETIVO"
	objTit.Font = Tema.Fontes.Titulo
	objTit.TextSize = 11
	objTit.TextColor3 = Tema.Cores.OuroClaro
	objTit.TextXAlignment = Enum.TextXAlignment.Left
	objTit.Parent = objHost

	for i, ob in ipairs(dados.objetivosTirano) do
		local y = 24 + (i - 1) * 44
		local numBox = Instance.new("Frame")
		numBox.Position = UDim2.fromOffset(4, y + 4)
		numBox.Size = UDim2.fromOffset(20, 20)
		numBox.Rotation = 45
		numBox.BackgroundColor3 = Tema.Cores.OuroMedio
		numBox.BorderSizePixel = 0
		numBox.Parent = objHost
		local nl = Instance.new("TextLabel")
		nl.Size = UDim2.fromScale(1, 1)
		nl.Rotation = -45
		nl.BackgroundTransparency = 1
		nl.Text = tostring(i)
		nl.Font = Tema.Fontes.Titulo
		nl.TextSize = 11
		nl.TextColor3 = Tema.Cores.FundoProfundo
		nl.Parent = numBox

		local t1 = Instance.new("TextLabel")
		t1.Position = UDim2.fromOffset(36, y)
		t1.Size = UDim2.new(1, -40, 0, 16)
		t1.BackgroundTransparency = 1
		t1.Text = ob.titulo
		t1.Font = Tema.Fontes.Titulo
		t1.TextSize = 11
		t1.TextColor3 = Tema.Cores.OuroClaro
		t1.TextXAlignment = Enum.TextXAlignment.Left
		t1.Parent = objHost

		local t2 = Instance.new("TextLabel")
		t2.Position = UDim2.fromOffset(36, y + 16)
		t2.Size = UDim2.new(1, -40, 0, 18)
		t2.BackgroundTransparency = 1
		t2.Text = ob.texto
		t2.Font = Tema.Fontes.Corpo
		t2.TextSize = 12
		t2.TextColor3 = Tema.Cores.TextoSecundario
		t2.TextXAlignment = Enum.TextXAlignment.Left
		t2.Parent = objHost
	end
end

local function reconstruirRodape(dados: any)
	for _, ch in ipairs(rodapeSel:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end
	local function blocoFrente(nome: string, faltamIA: number, cor: Color3)
		local b = Instance.new("Frame")
		b.Size = UDim2.fromOffset(108, 60)
		b.BackgroundColor3 = Tema.Cores.FundoCard
		b.BorderSizePixel = 0
		b.Parent = rodapeSel
		local st = Instance.new("UIStroke")
		st.Color = cor
		st.Thickness = 1.2
		st.Parent = b

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, 0, 0, 16)
		t.Position = UDim2.fromOffset(0, 4)
		t.BackgroundTransparency = 1
		t.Text = nome
		t.Font = Tema.Fontes.Titulo
		t.TextSize = 10
		t.TextColor3 = cor
		t.Parent = b

		local ia = Instance.new("TextLabel")
		ia.Size = UDim2.new(1, 0, 0, 34)
		ia.Position = UDim2.fromOffset(0, 20)
		ia.BackgroundTransparency = 1
		ia.Text = "+" .. tostring(faltamIA) .. " IA"
		ia.Font = Tema.Fontes.Display
		ia.TextSize = 24
		ia.TextColor3 = Tema.Cores.TextoPrincipal
		ia.Parent = b
	end
	blocoFrente(dados.frente1.nome, dados.frente1.faltamIA, Tema.Cores.EsmeraldaBrilho)
	blocoFrente(dados.frente2.nome, dados.frente2.faltamIA, Tema.Cores.OuroClaro)
end

local function mostrarElenco(dados: any)
	for _, ch in ipairs(gridElenco:GetChildren()) do
		if ch:IsA("Frame") then ch:Destroy() end
	end
	btnPular.Text = "PULAR  >>"
	lblElencoResultado.Text = (if dados.vencedor == "Tirano" then "VITÓRIA DO TIRANO" else "VITÓRIA DOS HERÓIS")
		.. "  •  +" .. tostring(dados.premio) .. " BILHETES"

	for idx, item in ipairs(dados.elenco) do
		local cor = if item.ehTirano then Tema.Cores.EpicoRoxo else corFuncao(item.id)
		local card = Instance.new("Frame")
		card.BackgroundColor3 = Tema.Cores.FundoPainel
		card.BorderSizePixel = 0
		card.LayoutOrder = idx
		card.Parent = gridElenco
		local st = Instance.new("UIStroke")
		st.Color = if item.mvp then Tema.Cores.OuroClaro else cor
		st.Thickness = if item.mvp then 2.5 else 1.5
		st.Parent = card

		local vp = Instance.new("ViewportFrame")
		vp.Size = UDim2.new(0.46, 0, 0.92, 0)
		vp.Position = UDim2.fromScale(0.02, 0.04)
		vp.BackgroundTransparency = 1
		vp.Ambient = Color3.fromRGB(205, 200, 195)
		vp.LightDirection = Vector3.new(-0.5, -1, 0.5)
		vp.Parent = card
		encaixarModelo3D(vp, item.id, false)

		local colInfo = Instance.new("Frame")
		colInfo.Position = UDim2.fromScale(0.5, 0.14)
		colInfo.Size = UDim2.fromScale(0.48, 0.74)
		colInfo.BackgroundTransparency = 1
		colInfo.Parent = card

		local lHero = Instance.new("TextLabel")
		lHero.Size = UDim2.new(1, 0, 0, 18)
		lHero.BackgroundTransparency = 1
		lHero.Text = string.upper(nomeHeroi(item.id))
		lHero.Font = Tema.Fontes.Titulo
		lHero.TextSize = 11
		lHero.TextColor3 = cor
		lHero.Parent = colInfo

		local lPlr = Instance.new("TextLabel")
		lPlr.Position = UDim2.fromOffset(0, 20)
		lPlr.Size = UDim2.new(1, 0, 0, 28)
		lPlr.BackgroundTransparency = 1
		lPlr.Text = item.nomeJogador
		lPlr.Font = Tema.Fontes.Display
		lPlr.TextSize = 24
		lPlr.TextColor3 = Tema.Cores.TextoPrincipal
		lPlr.Parent = colInfo

		local lStat = Instance.new("TextLabel")
		lStat.Position = UDim2.fromOffset(0, 52)
		lStat.Size = UDim2.new(1, 0, 0, 42)
		lStat.BackgroundTransparency = 1
		lStat.TextWrapped = true
		lStat.Text = if item.ehTirano
			then (Tema.formatarNumero(item.danoHerois) .. " dano aos heróis")
			else (Tema.formatarNumero(item.danoTirano) .. " no Tirano  ·  " .. Tema.formatarNumero(item.danoTropas) .. " nas tropas")
		lStat.Font = Tema.Fontes.Corpo
		lStat.TextSize = 12
		lStat.TextColor3 = Tema.Cores.TextoSecundario
		lStat.Parent = colInfo

		if item.mvp then
			local mvp = Instance.new("TextLabel")
			mvp.Position = UDim2.fromOffset(0, 96)
			mvp.Size = UDim2.new(1, 0, 0, 20)
			mvp.BackgroundTransparency = 1
			mvp.Text = "★  MELHOR JOGADOR"
			mvp.Font = Tema.Fontes.Titulo
			mvp.TextSize = 12
			mvp.TextColor3 = Tema.Cores.OuroClaro
			mvp.Parent = colInfo
		end
	end
end

-- =====================================================================
-- ESCUTA DOS REMOTOS DO SERVIDOR
-- =====================================================================
local assinaturaSel = ""
local function calcularAssinaturaSel(dados: any): string
	local partes = { tostring(dados.eraId), tostring(dados.voceEhTirano), tostring(dados.suaEscolha), tostring(dados.tiranoPronto) }
	for k, v in pairs(dados.tomados) do
		table.insert(partes, k .. "=" .. tostring(v))
	end
	table.sort(partes)
	return table.concat(partes, "|")
end

remEstado.OnClientEvent:Connect(function(dados: any)
	if typeof(dados) ~= "table" then return end
	estadoAtual = dados

	if dados.fase == "Selecao" then
		player:SetAttribute("MenuAberto", true)
		local abriuAgora = not telaSel.Visible
		telaSel.Visible = true
		barraObj.Visible = false
		telaElenco.Visible = false

		lblTopoEsqSub.Text = if dados.voceEhTirano then "ESTA RODADA" else "TIRANO DESTA RODADA"
		lblTopoEsqNome.Text = if dados.voceEhTirano then ("VOCÊ É " .. string.upper(dados.tiranoNome)) else string.upper(dados.tiranoJogadorNome)
		lblFitaSel.Text = if dados.voceEhTirano then "OS HERÓIS ESTÃO ESCOLHENDO" else "ESCOLHA SEU HERÓI"
		lblTimerSel.Text = tostring(dados.tempo) .. " s"
		for i, p in ipairs(pipsSel) do
			p.BackgroundColor3 = if i <= dados.tempo then Tema.Cores.OuroClaro else Color3.fromRGB(36, 44, 40)
		end

		local faltam = math.max(0, dados.totalHerois - dados.prontos)
		lblProntosNum.Text = string.format("%d/%d", dados.prontos, dados.totalHerois)
		lblProntosTxt.Text = if faltam == 0 then "TODOS PRONTOS!" else (tostring(faltam) .. " RESTANTE(S) PARA ESCOLHER")

		dirHerois.Visible = not dados.voceEhTirano
		dirTirano.Visible = dados.voceEhTirano

		local novaAss = calcularAssinaturaSel(dados)
		if abriuAgora or novaAss ~= assinaturaSel then
			assinaturaSel = novaAss
			if dados.voceEhTirano then
				atualizarDestaqueEsquerda(dados.tiranoId, dados.nomeEra)
				reconstruirPainelTirano(dados)
			else
				local pertence = table.find(dados.frente1.herois, selecionadoId) or table.find(dados.frente2.herois, selecionadoId)
				if not pertence then
					selecionadoId = dados.frente1.herois[1]
				end
				local nomeF = if table.find(dados.frente1.herois, selecionadoId) then dados.frente1.nome else dados.frente2.nome
				atualizarDestaqueEsquerda(selecionadoId, "LUTAS EM " .. nomeF)
				reconstruirFrentes(dados)
			end
			reconstruirRodape(dados)
			atualizarBotaoConfirmar()
		end

	elseif dados.fase == "Batalha" then
		player:SetAttribute("MenuAberto", nil)
		telaSel.Visible = false
		telaElenco.Visible = false
		barraObj.Visible = true

	elseif dados.fase == "Elenco" then
		player:SetAttribute("MenuAberto", true)
		telaSel.Visible = false
		barraObj.Visible = false
		telaElenco.Visible = true
		mostrarElenco(dados)

	else -- Lobby
		player:SetAttribute("MenuAberto", nil)
		telaSel.Visible = false
		barraObj.Visible = false
		telaElenco.Visible = false
	end
end)

remObjetivo.OnClientEvent:Connect(function(info: any)
	if typeof(info) ~= "table" then return end
	lblObjTexto.Text = info.texto
	lblObjTempo.Text = string.format("%d:%02d", math.floor(info.tempo / 60), info.tempo % 60)
	local frac = if info.tiranoVidaMax > 0 then math.clamp(info.tiranoVida / info.tiranoVidaMax, 0, 1) else 0
	bossHpFill.Size = UDim2.fromScale(frac, 1)
	lblBossHp.Text = string.upper(info.tiranoNome) .. "  •  " .. tostring(info.tiranoVida) .. " / " .. tostring(info.tiranoVidaMax)
end)
