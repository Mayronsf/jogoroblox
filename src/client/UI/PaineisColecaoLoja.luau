--!strict
-- Telas principais de Coleção e Loja:
-- 1. Armário / Minha Coleção [M] (grade 2x4, vitrine direita, abas Emotes/Poses/Visuais, cards de skins)
-- 2. Loja [T] (estética ingresso dourado com picote lateral, abas Cosméticos/Heróis, resgate com Bilhetes e Bilheteira)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tema = require(script.Parent.TemaJuizo)
local Dados = require(script.Parent.ElencoDados)

local PaineisColecaoLoja = {}

local function corRaridade(r: string): Color3
	if r == "ÉPICO" then
		return Tema.Cores.EpicoRoxo
	elseif r == "RARO" then
		return Tema.Cores.RaroAzul
	end
	return Tema.Cores.ComumVerde
end

-- Emblema estilizado Art Déco representando um personagem (sem imagens quebradas ou emojis!)
local function criarRetratoPersonagem(parent: Instance, corFundo: Color3, corAcento: Color3, sigla: string, grande: boolean?)
	local bg = Instance.new("Frame")
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = corFundo
	bg.BorderSizePixel = 0
	bg.ClipsDescendants = true
	bg.Parent = parent

	local grad = Instance.new("UIGradient")
	grad.Rotation = 90
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, corFundo:Lerp(corAcento, 0.28)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 12, 11)),
	})
	grad.Parent = bg

	-- Raios geométricos sutis no fundo do retrato
	for r = 1, 3 do
		local ray = Instance.new("Frame")
		ray.Size = UDim2.new(0.14, 0, 1.5, 0)
		ray.Position = UDim2.fromScale(0.5, 0.5)
		ray.AnchorPoint = Vector2.new(0.5, 0.5)
		ray.Rotation = (r - 2) * 32
		ray.BackgroundColor3 = corAcento
		ray.BackgroundTransparency = 0.88
		ray.BorderSizePixel = 0
		ray.Parent = bg
	end

	-- Silhueta heróica geométrica (ombros + elmo + núcleo brilhante)
	local scale = if grande then 0.82 else 0.72
	local hero = Instance.new("Frame")
	hero.Size = UDim2.fromScale(0.62 * scale, 0.72 * scale)
	hero.Position = UDim2.fromScale(0.5, if grande then 0.43 else 0.52)
	hero.AnchorPoint = Vector2.new(0.5, 0.5)
	hero.BackgroundTransparency = 1
	hero.Parent = bg

	-- Cabeça/Elmo
	local head = Instance.new("Frame")
	head.Size = UDim2.fromScale(0.42, 0.34)
	head.Position = UDim2.fromScale(0.5, 0.24)
	head.AnchorPoint = Vector2.new(0.5, 0.5)
	head.BackgroundColor3 = corFundo:Lerp(corAcento, 0.45)
	head.BorderSizePixel = 0
	head.Parent = hero
	local hs = Instance.new("UIStroke")
	hs.Color = corAcento
	hs.Thickness = if grande then 2 else 1.2
	hs.Parent = head

	-- Visor luminoso
	local visor = Instance.new("Frame")
	visor.Size = UDim2.fromScale(0.68, 0.22)
	visor.Position = UDim2.fromScale(0.5, 0.48)
	visor.AnchorPoint = Vector2.new(0.5, 0.5)
	visor.BackgroundColor3 = corAcento
	visor.BorderSizePixel = 0
	visor.Parent = head

	-- Torso blindado
	local torso = Instance.new("Frame")
	torso.Size = UDim2.fromScale(0.76, 0.52)
	torso.Position = UDim2.fromScale(0.5, 0.68)
	torso.AnchorPoint = Vector2.new(0.5, 0.5)
	torso.BackgroundColor3 = corFundo:Lerp(Color3.fromRGB(24, 30, 28), 0.35)
	torso.BorderSizePixel = 0
	torso.Parent = hero
	local ts = Instance.new("UIStroke")
	ts.Color = Tema.Cores.OuroMedio
	ts.Thickness = if grande then 2 else 1.2
	ts.Parent = torso

	-- Núcleo peitoral em losango
	local core = Instance.new("Frame")
	core.Size = UDim2.fromOffset(if grande then 26 else 12, if grande then 26 else 12)
	core.Position = UDim2.fromScale(0.5, 0.36)
	core.AnchorPoint = Vector2.new(0.5, 0.5)
	core.Rotation = 45
	core.BackgroundColor3 = corAcento
	core.BorderSizePixel = 0
	core.Parent = torso

	if grande and sigla ~= "" then
		local mark = Instance.new("TextLabel")
		mark.AutomaticSize = Enum.AutomaticSize.X
		mark.Size = UDim2.fromOffset(0, 22)
		mark.Position = UDim2.fromOffset(10, 10)
		mark.BackgroundColor3 = Tema.Cores.FundoProfundo
		mark.BackgroundTransparency = 0.25
		mark.Text = "  " .. sigla .. "  "
		mark.Font = Tema.Fontes.Titulo
		mark.TextSize = 11
		mark.TextColor3 = Tema.Cores.OuroClaro
		mark.ZIndex = 6
		mark.Parent = bg
		local ms = Instance.new("UIStroke")
		ms.Color = Tema.Cores.OuroLinha
		ms.Thickness = 1
		ms.Parent = mark
	end
end

-- =====================================================================
-- 1. MINHA COLEÇÃO / ARMÁRIO [M] (Fiel à ref. 12: 2x4 cards + vitrine direita + skins!)
-- =====================================================================
function PaineisColecaoLoja.criarArmario(parent: Instance, aoFechar: () -> (), abrirLoja: () -> ()): Frame
	local backdrop, panel, content = Tema.criarMolduraModal(parent, {
		Titulo = "MINHA COLEÇÃO",
		Subtitulo = "ARMÁRIO • 07",
		Largura = 920,
		Altura = 540,
		AoFechar = aoFechar,
	})

	-- Cartucho superior esquerdo ("Armário | 07") e superior direito ("SUA COLEÇÃO 8/17")
	local lockerPill = Instance.new("Frame")
	lockerPill.Size = UDim2.fromOffset(142, 32)
	lockerPill.Position = UDim2.fromOffset(22, 16)
	lockerPill.BackgroundColor3 = Tema.Cores.FundoProfundo
	lockerPill.BorderSizePixel = 0
	lockerPill.ZIndex = 26
	lockerPill.Parent = panel
	local lpSt = Instance.new("UIStroke")
	lpSt.Color = Tema.Cores.OuroMedio
	lpSt.Thickness = 1.5
	lpSt.Parent = lockerPill
	local lpLbl = Instance.new("TextLabel")
	lpLbl.Size = UDim2.fromScale(1, 1)
	lpLbl.BackgroundTransparency = 1
	lpLbl.Text = "ARMÁRIO   |   07"
	lpLbl.Font = Tema.Fontes.Subtitulo
	lpLbl.TextSize = 12
	lpLbl.TextColor3 = Tema.Cores.OuroClaro
	lpLbl.ZIndex = 27
	lpLbl.Parent = lockerPill

	local progBox = Instance.new("Frame")
	progBox.Size = UDim2.fromOffset(196, 36)
	progBox.Position = UDim2.new(1, -64, 0, 14)
	progBox.AnchorPoint = Vector2.new(1, 0)
	progBox.BackgroundColor3 = Tema.Cores.FundoProfundo
	progBox.BorderSizePixel = 0
	progBox.ZIndex = 26
	progBox.Parent = panel
	local prSt = Instance.new("UIStroke")
	prSt.Color = Tema.Cores.OuroMedio
	prSt.Thickness = 1.5
	prSt.Parent = progBox

	local prLbl = Instance.new("TextLabel")
	prLbl.Size = UDim2.new(1, -14, 0, 15)
	prLbl.Position = UDim2.fromOffset(7, 2)
	prLbl.BackgroundTransparency = 1
	prLbl.Text = "SUA COLEÇÃO"
	prLbl.Font = Tema.Fontes.Titulo
	prLbl.TextSize = 9
	prLbl.TextColor3 = Tema.Cores.OuroTextoSuave
	prLbl.TextXAlignment = Enum.TextXAlignment.Left
	prLbl.ZIndex = 27
	prLbl.Parent = progBox

	local prTrack = Instance.new("Frame")
	prTrack.Size = UDim2.fromOffset(124, 7)
	prTrack.Position = UDim2.fromOffset(7, 22)
	prTrack.BackgroundColor3 = Color3.fromRGB(30, 38, 34)
	prTrack.BorderSizePixel = 0
	prTrack.ZIndex = 27
	prTrack.Parent = progBox
	local prFill = Instance.new("Frame")
	prFill.Size = UDim2.fromScale(0.47, 1)
	prFill.BackgroundColor3 = Tema.Cores.OuroClaro
	prFill.BorderSizePixel = 0
	prFill.ZIndex = 28
	prFill.Parent = prTrack

	local prCount = Instance.new("TextLabel")
	prCount.Size = UDim2.fromOffset(54, 18)
	prCount.Position = UDim2.new(1, -6, 0, 15)
	prCount.AnchorPoint = Vector2.new(1, 0)
	prCount.BackgroundTransparency = 1
	prCount.Text = "8/17"
	prCount.Font = Tema.Fontes.Titulo
	prCount.TextSize = 13
	prCount.TextColor3 = Tema.Cores.TextoPrincipal
	prCount.TextXAlignment = Enum.TextXAlignment.Right
	prCount.ZIndex = 27
	prCount.Parent = progBox

	-- === COLUNA ESQUERDA: GRADE 2x4 DE PERSONAGENS + ABAS INFERIORES ===
	local leftCol = Instance.new("Frame")
	leftCol.Size = UDim2.new(0.49, 0, 1, -8)
	leftCol.Position = UDim2.fromOffset(0, 8)
	leftCol.BackgroundTransparency = 1
	leftCol.Parent = content

	local leftTitle = Instance.new("TextLabel")
	leftTitle.Size = UDim2.new(1, 0, 0, 20)
	leftTitle.BackgroundTransparency = 1
	leftTitle.Text = "PERSONAGENS"
	leftTitle.Font = Tema.Fontes.Display
	leftTitle.TextSize = 17
	leftTitle.TextColor3 = Tema.Cores.OuroTextoSuave
	leftTitle.Parent = leftCol

	local gridHost = Instance.new("Frame")
	gridHost.Size = UDim2.new(1, 0, 0, 354)
	gridHost.Position = UDim2.fromOffset(0, 24)
	gridHost.BackgroundTransparency = 1
	gridHost.Parent = leftCol

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(96, 162)
	grid.CellPadding = UDim2.fromOffset(9, 10)
	grid.FillDirectionMaxCells = 4
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = gridHost

	-- Abas inferiores da coluna esquerda: EMOTES | POSES | VISUAIS
	local catBar = Instance.new("Frame")
	catBar.Size = UDim2.new(1, 0, 0, 56)
	catBar.Position = UDim2.new(0, 0, 1, -56)
	catBar.BackgroundTransparency = 1
	catBar.Parent = leftCol

	local cats = {
		{ Nome = "EMOTES", Sub = "EM BREVE", Ativo = false },
		{ Nome = "POSES", Sub = "EM BREVE", Ativo = false },
		{ Nome = "VISUAIS", Sub = "SKINS & CORES", Ativo = true },
	}
	for i, c in ipairs(cats) do
		local cb = Instance.new("Frame")
		cb.Size = UDim2.fromOffset(136, 52)
		cb.Position = UDim2.fromOffset((i - 1) * 145, 0)
		cb.BackgroundColor3 = if c.Ativo then Color3.fromRGB(28, 36, 26) else Tema.Cores.FundoProfundo
		cb.BorderSizePixel = 0
		cb.Parent = catBar
		local cs = Instance.new("UIStroke")
		cs.Color = if c.Ativo then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
		cs.Thickness = if c.Ativo then 1.8 else 1
		cs.Parent = cb

		local ct = Instance.new("TextLabel")
		ct.Size = UDim2.new(1, 0, 0, 24)
		ct.Position = UDim2.fromOffset(0, 8)
		ct.BackgroundTransparency = 1
		ct.Text = c.Nome
		ct.Font = Tema.Fontes.Display
		ct.TextSize = 20
		ct.TextColor3 = if c.Ativo then Tema.Cores.OuroClaro else Tema.Cores.TextoApagado
		ct.Parent = cb

		local csub = Instance.new("TextLabel")
		csub.Size = UDim2.new(1, 0, 0, 14)
		csub.Position = UDim2.fromOffset(0, 32)
		csub.BackgroundTransparency = 1
		csub.Text = c.Sub
		csub.Font = Tema.Fontes.Titulo
		csub.TextSize = 9
		csub.TextColor3 = if c.Ativo then Tema.Cores.OuroTextoSuave else Tema.Cores.TextoApagado
		csub.Parent = cb
	end

	-- Linha divisória vertical dourada
	local vDiv = Instance.new("Frame")
	vDiv.Size = UDim2.new(0, 1, 1, -24)
	vDiv.Position = UDim2.new(0.505, 0, 0, 16)
	vDiv.BackgroundColor3 = Tema.Cores.OuroLinha
	vDiv.BorderSizePixel = 0
	vDiv.Parent = content

	-- === COLUNA DIREITA: VITRINE DO PERSONAGEM + CARDS DE SKINS ===
	local rightCol = Instance.new("Frame")
	rightCol.Size = UDim2.new(0.47, 0, 1, -8)
	rightCol.Position = UDim2.new(0.525, 0, 0, 8)
	rightCol.BackgroundTransparency = 1
	rightCol.Parent = content

	local rightTitle = Instance.new("TextLabel")
	rightTitle.Size = UDim2.new(1, 0, 0, 20)
	rightTitle.BackgroundTransparency = 1
	rightTitle.Text = "EM DESTAQUE NO ARMÁRIO"
	rightTitle.Font = Tema.Fontes.Display
	rightTitle.TextSize = 17
	rightTitle.TextColor3 = Tema.Cores.OuroTextoSuave
	rightTitle.Parent = rightCol

	local stage = Instance.new("Frame")
	stage.Size = UDim2.new(1, 0, 0, 266)
	stage.Position = UDim2.fromOffset(0, 24)
	stage.BackgroundColor3 = Tema.Cores.FundoProfundo
	stage.BorderSizePixel = 0
	stage.ClipsDescendants = true
	stage.Parent = rightCol
	local stStroke = Instance.new("UIStroke")
	stStroke.Color = Tema.Cores.OuroMedio
	stStroke.Thickness = 2
	stStroke.Parent = stage

	local stageArt = Instance.new("Frame")
	stageArt.Size = UDim2.fromScale(1, 1)
	stageArt.BackgroundTransparency = 1
	stageArt.Parent = stage

	local stageName = Instance.new("TextLabel")
	stageName.Size = UDim2.new(1, -20, 0, 34)
	stageName.Position = UDim2.new(0, 10, 1, -56)
	stageName.BackgroundTransparency = 1
	stageName.Text = "SOBERANO DO JUÍZO"
	stageName.Font = Tema.Fontes.Display
	stageName.TextSize = 32
	stageName.TextColor3 = Tema.Cores.TextoPrincipal
	stageName.ZIndex = 5
	stageName.Parent = stage

	local stageSub = Instance.new("TextLabel")
	stageSub.Size = UDim2.new(1, -20, 0, 18)
	stageSub.Position = UDim2.new(0, 10, 1, -24)
	stageSub.BackgroundTransparency = 1
	stageSub.Text = "Visual equipado • Clássico"
	stageSub.Font = Tema.Fontes.Subtitulo
	stageSub.TextSize = 12
	stageSub.TextColor3 = Tema.Cores.EsmeraldaBrilho
	stageSub.ZIndex = 5
	stageSub.Parent = stage

	local skinsHeader = Instance.new("TextLabel")
	skinsHeader.Size = UDim2.new(1, 0, 0, 20)
	skinsHeader.Position = UDim2.fromOffset(0, 298)
	skinsHeader.BackgroundTransparency = 1
	skinsHeader.Text = "VISUAIS DISPONÍVEIS"
	skinsHeader.Font = Tema.Fontes.Display
	skinsHeader.TextSize = 16
	skinsHeader.TextColor3 = Tema.Cores.OuroTextoSuave
	skinsHeader.Parent = rightCol

	local skinsBox = Instance.new("Frame")
	skinsBox.Size = UDim2.new(1, 0, 0, 118)
	skinsBox.Position = UDim2.fromOffset(0, 322)
	skinsBox.BackgroundColor3 = Tema.Cores.FundoProfundo
	skinsBox.BorderSizePixel = 0
	skinsBox.Parent = rightCol
	local skBSt = Instance.new("UIStroke")
	skBSt.Color = Tema.Cores.OuroLinha
	skBSt.Thickness = 1
	skBSt.Parent = skinsBox

	local equipadaPorChar: { [string]: string } = {}
	local charCards: { [string]: { st: UIStroke } } = {}

	local function selecionarPersonagem(char: Dados.PersonagemInfo)
		for id, ref in pairs(charCards) do
			local on = (id == char.Id)
			ref.st.Color = if on then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
			ref.st.Thickness = if on then 2.5 else 1.2
		end

		for _, c in ipairs(stageArt:GetChildren()) do c:Destroy() end
		criarRetratoPersonagem(stageArt, char.CorFundo, char.CorAcento, char.Funcao .. "  •  HP " .. tostring(char.Vida), true)
		stageName.Text = char.Nome

		local eqId = equipadaPorChar[char.Id] or char.Skins[1].Id
		local nomeEq = char.Skins[1].Nome
		for _, sk in ipairs(char.Skins) do
			if sk.Id == eqId then nomeEq = sk.Nome end
		end
		stageSub.Text = "Visual equipado • " .. nomeEq

		for _, c in ipairs(skinsBox:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end

		local cardW = 126
		for sIdx, sk in ipairs(char.Skins) do
			local isEq = (sk.Id == eqId)
			local btn = Instance.new("TextButton")
			btn.Size = UDim2.fromOffset(cardW, 96)
			btn.Position = UDim2.fromOffset(10 + (sIdx - 1) * (cardW + 10), 11)
			btn.BackgroundColor3 = if isEq then Color3.fromRGB(16, 40, 28) else Tema.Cores.FundoCard
			btn.BorderSizePixel = 0
			btn.Text = ""
			btn.Parent = skinsBox

			local st = Instance.new("UIStroke")
			st.Color = if isEq then Tema.Cores.EsmeraldaBrilho else Tema.Cores.OuroLinha
			st.Thickness = if isEq then 2 else 1
			st.Parent = btn

			local rar = Instance.new("TextLabel")
			rar.Size = UDim2.fromOffset(64, 18)
			rar.Position = UDim2.fromOffset(6, 6)
			rar.BackgroundColor3 = corRaridade(sk.Raridade)
			rar.Text = sk.Raridade
			rar.Font = Tema.Fontes.Titulo
			rar.TextSize = 10
			rar.TextColor3 = Tema.Cores.TextoPrincipal
			rar.Parent = btn

			if not sk.Desbloqueada then
				local lockHost = Instance.new("Frame")
				lockHost.Size = UDim2.fromOffset(22, 22)
				lockHost.Position = UDim2.new(1, -28, 0, 6)
				lockHost.BackgroundTransparency = 1
				lockHost.Parent = btn
				Tema.criarIconeVetorial(lockHost, "Cadeado", Tema.Cores.OuroTextoSuave, 18)
			end

			local sName = Instance.new("TextLabel")
			sName.Size = UDim2.new(1, -10, 0, 24)
			sName.Position = UDim2.fromOffset(5, 44)
			sName.BackgroundTransparency = 1
			sName.Text = sk.Nome
			sName.Font = Tema.Fontes.Display
			sName.TextSize = 16
			sName.TextTruncate = Enum.TextTruncate.AtEnd
			sName.TextColor3 = Tema.Cores.TextoPrincipal
			sName.Parent = btn

			local sStatus = Instance.new("TextLabel")
			sStatus.Size = UDim2.new(1, -10, 0, 16)
			sStatus.Position = UDim2.fromOffset(5, 72)
			sStatus.BackgroundTransparency = 1
			sStatus.Text = if isEq then "EQUIPADO" elseif sk.Desbloqueada then "CLIQUE P/ EQUIPAR" else "VER NA LOJA"
			sStatus.Font = Tema.Fontes.Titulo
			sStatus.TextSize = 10
			sStatus.TextColor3 = if isEq then Tema.Cores.EsmeraldaBrilho else Tema.Cores.OuroMedio
			sStatus.Parent = btn

			btn.Activated:Connect(function()
				if sk.Desbloqueada then
					equipadaPorChar[char.Id] = sk.Id
					selecionarPersonagem(char)
				elseif sk.NaLoja then
					abrirLoja()
				end
			end)
		end
	end

	for idx, char in ipairs(Dados.Personagens) do
		local card = Instance.new("TextButton")
		card.Name = "Char_" .. char.Id
		card.BackgroundColor3 = Tema.Cores.FundoProfundo
		card.BorderSizePixel = 0
		card.Text = ""
		card.LayoutOrder = idx
		card.Parent = gridHost

		local st = Instance.new("UIStroke")
		st.Color = Tema.Cores.OuroLinha
		st.Thickness = 1.2
		st.Parent = card

		local artBox = Instance.new("Frame")
		artBox.Size = UDim2.new(1, -8, 0, 110)
		artBox.Position = UDim2.fromOffset(4, 4)
		artBox.BorderSizePixel = 0
		artBox.Parent = card
		criarRetratoPersonagem(artBox, char.CorFundo, char.CorAcento, char.Funcao, false)

		if char.EhTirano then
			local youTag = Instance.new("TextLabel")
			youTag.Size = UDim2.fromOffset(48, 16)
			youTag.Position = UDim2.new(1, -4, 0, 4)
			youTag.AnchorPoint = Vector2.new(1, 0)
			youTag.BackgroundColor3 = Tema.Cores.OuroMedio
			youTag.Text = "TIRANO"
			youTag.Font = Tema.Fontes.Titulo
			youTag.TextSize = 9
			youTag.TextColor3 = Tema.Cores.FundoProfundo
			youTag.ZIndex = 5
			youTag.Parent = artBox
		end

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.new(1, -8, 0, 26)
		nm.Position = UDim2.fromOffset(4, 118)
		nm.BackgroundTransparency = 1
		nm.Text = char.Nome
		nm.Font = Tema.Fontes.Display
		nm.TextSize = 14
		nm.TextTruncate = Enum.TextTruncate.AtEnd
		nm.TextColor3 = Tema.Cores.TextoPrincipal
		nm.Parent = card

		-- Contagem de skins (losango + 1/3)
		local skLbl = Instance.new("TextLabel")
		skLbl.Size = UDim2.new(1, -8, 0, 16)
		skLbl.Position = UDim2.fromOffset(4, 146)
		skLbl.BackgroundTransparency = 1
		skLbl.Text = string.format("◆  1/%d", #char.Skins)
		skLbl.Font = Tema.Fontes.Titulo
		skLbl.TextSize = 11
		skLbl.TextColor3 = char.CorAcento
		skLbl.Parent = card

		charCards[char.Id] = { st = st }
		card.Activated:Connect(function()
			selecionarPersonagem(char)
		end)
	end

	selecionarPersonagem(Dados.Personagens[1])
	return backdrop
end

-- =====================================================================
-- 2. LOJA & BILHETEIRA [T] (Estética ingresso dourado com picote lateral, fiel à ref. 13!)
-- =====================================================================
function PaineisColecaoLoja.criarLoja(parent: Instance, aoFechar: () -> ()): (Frame, () -> ())
	local backdrop, panel, content = Tema.criarMolduraModal(parent, {
		Titulo = "LOJA DO BASTIÃO",
		Subtitulo = "LOJA • ABERTA",
		Largura = 930,
		Altura = 540,
		AoFechar = aoFechar,
	})

	local player = Players.LocalPlayer

	-- Picote perfurado na borda esquerda da janela (assinatura do ingresso de cinema!)
	for i = 1, 17 do
		local notch = Instance.new("Frame")
		notch.Size = UDim2.fromOffset(10, 10)
		notch.Position = UDim2.fromOffset(-5, 24 + (i - 1) * 30)
		notch.BackgroundColor3 = Color3.fromRGB(4, 6, 5)
		notch.BorderSizePixel = 0
		notch.ZIndex = 33
		notch.Parent = panel
		local nc = Instance.new("UICorner")
		nc.CornerRadius = UDim.new(1, 0)
		nc.Parent = notch
	end

	-- === TOPO: "AGORA NO BASTIÃO" (esq) | ABAS COSMÉTICOS / HERÓIS (centro) | "SEUS BILHETES" (dir) ===
	local rotBox = Instance.new("Frame")
	rotBox.Size = UDim2.fromOffset(172, 46)
	rotBox.Position = UDim2.fromOffset(0, 6)
	rotBox.BackgroundColor3 = Tema.Cores.FundoProfundo
	rotBox.BorderSizePixel = 0
	rotBox.Parent = content
	local rSt = Instance.new("UIStroke")
	rSt.Color = Tema.Cores.OuroMedio
	rSt.Thickness = 1.5
	rSt.Parent = rotBox

	local rTop = Instance.new("TextLabel")
	rTop.Size = UDim2.new(1, 0, 0, 18)
	rTop.Position = UDim2.fromOffset(0, 4)
	rTop.BackgroundTransparency = 1
	rTop.Text = "AGORA NO BASTIÃO"
	rTop.Font = Tema.Fontes.Titulo
	rTop.TextSize = 10
	rTop.TextColor3 = Tema.Cores.OuroClaro
	rTop.Parent = rotBox

	local rTime = Instance.new("TextLabel")
	rTime.Size = UDim2.new(1, 0, 0, 20)
	rTime.Position = UDim2.fromOffset(0, 22)
	rTime.BackgroundTransparency = 1
	rTime.Text = "ATUALIZA EM  03:17:29"
	rTime.Font = Tema.Fontes.Titulo
	rTime.TextSize = 11
	rTime.TextColor3 = Tema.Cores.EsmeraldaBrilho
	rTime.Parent = rotBox

	-- Saldo de Bilhetes no topo direito
	local bilBox = Instance.new("Frame")
	bilBox.Size = UDim2.fromOffset(186, 46)
	bilBox.Position = UDim2.new(1, 0, 0, 6)
	bilBox.AnchorPoint = Vector2.new(1, 0)
	bilBox.BackgroundColor3 = Tema.Cores.FundoProfundo
	bilBox.BorderSizePixel = 0
	bilBox.Parent = content
	local bSt = Instance.new("UIStroke")
	bSt.Color = Tema.Cores.OuroMedio
	bSt.Thickness = 1.5
	bSt.Parent = bilBox

	local bTop = Instance.new("TextLabel")
	bTop.Size = UDim2.new(1, 0, 0, 16)
	bTop.Position = UDim2.fromOffset(0, 3)
	bTop.BackgroundTransparency = 1
	bTop.Text = "SEUS BILHETES"
	bTop.Font = Tema.Fontes.Titulo
	bTop.TextSize = 10
	bTop.TextColor3 = Tema.Cores.OuroTextoSuave
	bTop.Parent = bilBox

	local bilIconHost = Instance.new("Frame")
	bilIconHost.Size = UDim2.fromOffset(24, 18)
	bilIconHost.Position = UDim2.fromOffset(30, 21)
	bilIconHost.BackgroundTransparency = 1
	bilIconHost.Parent = bilBox
	Tema.criarIconeVetorial(bilIconHost, "Bilhete", Tema.Cores.EsmeraldaVivo, 22)

	local bilSaldoLbl = Instance.new("TextLabel")
	bilSaldoLbl.Size = UDim2.new(1, -66, 0, 24)
	bilSaldoLbl.Position = UDim2.fromOffset(60, 18)
	bilSaldoLbl.BackgroundTransparency = 1
	bilSaldoLbl.Text = "1.750"
	bilSaldoLbl.Font = Tema.Fontes.Display
	bilSaldoLbl.TextSize = 26
	bilSaldoLbl.TextColor3 = Tema.Cores.EsmeraldaBrilho
	bilSaldoLbl.TextXAlignment = Enum.TextXAlignment.Left
	bilSaldoLbl.Parent = bilBox

	local function atualizarSaldo()
		local b = (player:GetAttribute("Bilhetes") :: number?) or 1750
		bilSaldoLbl.Text = Tema.formatarNumero(b)
	end
	player:GetAttributeChangedSignal("Bilhetes"):Connect(atualizarSaldo)
	atualizarSaldo()

	-- Abas centrais: COSMÉTICOS | HERÓIS
	local abaCos = Instance.new("TextButton")
	abaCos.Size = UDim2.fromOffset(132, 34)
	abaCos.Position = UDim2.new(0.5, -138, 0, 16)
	abaCos.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
	abaCos.BorderSizePixel = 0
	abaCos.Text = "COSMÉTICOS"
	abaCos.Font = Tema.Fontes.Display
	abaCos.TextSize = 20
	abaCos.TextColor3 = Tema.Cores.TextoPrincipal
	abaCos.Parent = content
	local acSt = Instance.new("UIStroke")
	acSt.Color = Tema.Cores.OuroClaro
	acSt.Thickness = 1.5
	acSt.Parent = abaCos

	local abaHer = Instance.new("TextButton")
	abaHer.Size = UDim2.fromOffset(132, 34)
	abaHer.Position = UDim2.new(0.5, 6, 0, 16)
	abaHer.BackgroundColor3 = Tema.Cores.FundoCard
	abaHer.BorderSizePixel = 0
	abaHer.Text = "HERÓIS"
	abaHer.Font = Tema.Fontes.Display
	abaHer.TextSize = 20
	abaHer.TextColor3 = Tema.Cores.TextoSecundario
	abaHer.Parent = content
	local ahSt = Instance.new("UIStroke")
	ahSt.Color = Tema.Cores.OuroLinha
	ahSt.Thickness = 1
	ahSt.Parent = abaHer

	-- Área principal de itens à esquerda + Bilheteira fixa à direita
	local itemsHost = Instance.new("Frame")
	itemsHost.Size = UDim2.new(0, 672, 1, -68)
	itemsHost.Position = UDim2.fromOffset(0, 64)
	itemsHost.BackgroundTransparency = 1
	itemsHost.Parent = content

	local comprados: { [string]: boolean } = {}
	local eventoCompra = ReplicatedStorage:FindFirstChild("LobbyEstado") and ReplicatedStorage.LobbyEstado:FindFirstChild("ComprarItem")

	local function renderCatalogo(aba: "Cosmeticos" | "Herois")
		for _, c in ipairs(itemsHost:GetChildren()) do c:Destroy() end

		local ehCos = (aba == "Cosmeticos")
		abaCos.BackgroundColor3 = if ehCos then Tema.Cores.EsmeraldaFundo else Tema.Cores.FundoCard
		acSt.Color = if ehCos then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
		abaCos.TextColor3 = if ehCos then Tema.Cores.TextoPrincipal else Tema.Cores.TextoSecundario

		abaHer.BackgroundColor3 = if not ehCos then Tema.Cores.EsmeraldaFundo else Tema.Cores.FundoCard
		ahSt.Color = if not ehCos then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
		abaHer.TextColor3 = if not ehCos then Tema.Cores.TextoPrincipal else Tema.Cores.TextoSecundario

		local lista = if ehCos then Dados.ItensLoja.Cosmeticos else Dados.ItensLoja.Herois

		-- 2 cards grandes em destaque à esquerda (exato layout da ref. 13!)
		for i, item in ipairs(lista) do
			local card = Instance.new("Frame")
			card.Size = UDim2.fromOffset(196, 386)
			card.Position = UDim2.fromOffset((i - 1) * 208, 0)
			card.BackgroundColor3 = Tema.Cores.FundoProfundo
			card.BorderSizePixel = 0
			card.Parent = itemsHost
			local cs = Instance.new("UIStroke")
			cs.Color = Tema.Cores.OuroMedio
			cs.Thickness = 2
			cs.Parent = card

			local dono = Instance.new("TextLabel")
			dono.Size = UDim2.new(1, 0, 0, 22)
			dono.Position = UDim2.fromOffset(0, 6)
			dono.BackgroundTransparency = 1
			dono.Text = item.Dono
			dono.Font = Tema.Fontes.Titulo
			dono.TextSize = 11
			dono.TextColor3 = Tema.Cores.OuroClaro
			dono.Parent = card

			local art = Instance.new("Frame")
			art.Size = UDim2.new(1, -14, 0, 210)
			art.Position = UDim2.fromOffset(7, 30)
			art.BorderSizePixel = 0
			art.Parent = card
			criarRetratoPersonagem(art, item.CorFundo, item.CorAcento, "", true)

			local rar = Instance.new("TextLabel")
			rar.Size = UDim2.fromOffset(58, 20)
			rar.Position = UDim2.new(1, -6, 0, 6)
			rar.AnchorPoint = Vector2.new(1, 0)
			rar.BackgroundColor3 = corRaridade(item.Raridade)
			rar.Text = item.Raridade
			rar.Font = Tema.Fontes.Titulo
			rar.TextSize = 10
			rar.TextColor3 = Tema.Cores.TextoPrincipal
			rar.ZIndex = 6
			rar.Parent = art

			local nome = Instance.new("TextLabel")
			nome.Size = UDim2.new(1, -12, 0, 28)
			nome.Position = UDim2.fromOffset(6, 248)
			nome.BackgroundTransparency = 1
			nome.Text = item.Nome
			nome.Font = Tema.Fontes.Display
			nome.TextSize = 24
			nome.TextColor3 = Tema.Cores.TextoPrincipal
			nome.Parent = card

			local tipo = Instance.new("TextLabel")
			tipo.Size = UDim2.new(1, -12, 0, 16)
			tipo.Position = UDim2.fromOffset(6, 276)
			tipo.BackgroundTransparency = 1
			tipo.Text = item.Tipo
			tipo.Font = Tema.Fontes.Titulo
			tipo.TextSize = 10
			tipo.TextColor3 = Tema.Cores.OuroTextoSuave
			tipo.Parent = card

			local jaTem = comprados[item.Id] == true
			local buyBtn = Instance.new("TextButton")
			buyBtn.Size = UDim2.new(1, -16, 0, 72)
			buyBtn.Position = UDim2.new(0, 8, 1, -80)
			buyBtn.BackgroundColor3 = if jaTem then Tema.Cores.EsmeraldaEscuro else Tema.Cores.FundoCard
			buyBtn.BorderSizePixel = 0
			buyBtn.Text = ""
			buyBtn.Parent = card
			local bs = Instance.new("UIStroke")
			bs.Color = if jaTem then Tema.Cores.EsmeraldaBrilho else Tema.Cores.OuroMedio
			bs.Thickness = 1.5
			bs.Parent = buyBtn

			local priceLbl = Instance.new("TextLabel")
			priceLbl.Size = UDim2.new(1, 0, 0, 34)
			priceLbl.Position = UDim2.fromOffset(0, 10)
			priceLbl.BackgroundTransparency = 1
			priceLbl.Text = if jaTem then "ADQUIRIDO" else Tema.formatarNumero(item.Preco)
			priceLbl.Font = Tema.Fontes.Display
			priceLbl.TextSize = 28
			priceLbl.TextColor3 = if jaTem then Tema.Cores.EsmeraldaBrilho else Tema.Cores.OuroClaro
			priceLbl.Parent = buyBtn

			local hintLbl = Instance.new("TextLabel")
			hintLbl.Size = UDim2.new(1, 0, 0, 16)
			hintLbl.Position = UDim2.fromOffset(0, 48)
			hintLbl.BackgroundTransparency = 1
			hintLbl.Text = if jaTem then "EQUIPÁVEL NO ARMÁRIO" else "CLIQUE PARA RESGATAR"
			hintLbl.Font = Tema.Fontes.Titulo
			hintLbl.TextSize = 10
			hintLbl.TextColor3 = Tema.Cores.OuroTextoSuave
			hintLbl.Parent = buyBtn

			buyBtn.Activated:Connect(function()
				if comprados[item.Id] then return end
				local saldo = (player:GetAttribute("Bilhetes") :: number?) or 0
				if saldo >= item.Preco then
					comprados[item.Id] = true
					if eventoCompra and eventoCompra:IsA("RemoteEvent") then
						eventoCompra:FireServer(item.Id, item.Preco)
					else
						player:SetAttribute("Bilhetes", saldo - item.Preco)
					end
					renderCatalogo(aba)
				else
					hintLbl.Text = "BILHETES INSUFICIENTES"
					hintLbl.TextColor3 = Tema.Cores.VermelhoFechar
				end
			end)
		end

		-- 4 cards "EM BREVE" em grade 2x2 no centro-direito (igual ref. 13!)
		local soonItems = {
			{ Titulo = "EMOTE", Cor = Color3.fromRGB(36, 22, 54) },
			{ Titulo = "POSTURA DE VITÓRIA", Cor = Color3.fromRGB(48, 38, 18) },
			{ Titulo = "AURA ESMERALDA", Cor = Color3.fromRGB(16, 46, 30) },
			{ Titulo = "CAPA DO TRONO", Cor = Color3.fromRGB(46, 20, 26) },
		}
		for sIdx, s in ipairs(soonItems) do
			local col = (sIdx - 1) % 2
			local row = math.floor((sIdx - 1) / 2)
			local sc = Instance.new("Frame")
			sc.Size = UDim2.fromOffset(122, 187)
			sc.Position = UDim2.fromOffset(420 + col * 130, row * 199)
			sc.BackgroundColor3 = s.Cor
			sc.BorderSizePixel = 0
			sc.Parent = itemsHost
			local scs = Instance.new("UIStroke")
			scs.Color = Tema.Cores.OuroLinha
			scs.Thickness = 1.5
			scs.Parent = sc

			local q = Instance.new("TextLabel")
			q.Size = UDim2.new(1, 0, 0, 96)
			q.Position = UDim2.fromOffset(0, 20)
			q.BackgroundTransparency = 1
			q.Text = "?"
			q.Font = Tema.Fontes.Display
			q.TextSize = 72
			q.TextColor3 = Tema.Cores.OuroClaro
			q.TextTransparency = 0.25
			q.Parent = sc

			local stt = Instance.new("TextLabel")
			stt.Size = UDim2.new(1, -8, 0, 24)
			stt.Position = UDim2.new(0, 4, 1, -48)
			stt.BackgroundTransparency = 1
			stt.Text = s.Titulo
			stt.Font = Tema.Fontes.Display
			stt.TextSize = 15
			stt.TextColor3 = Tema.Cores.TextoPrincipal
			stt.Parent = sc

			local emb = Instance.new("TextLabel")
			emb.Size = UDim2.new(1, -8, 0, 16)
			emb.Position = UDim2.new(0, 4, 1, -24)
			emb.BackgroundTransparency = 1
			emb.Text = "◆  EM BREVE  ◆"
			emb.Font = Tema.Fontes.Titulo
			emb.TextSize = 9
			emb.TextColor3 = Tema.Cores.OuroMedio
			emb.Parent = sc
		end
	end

	-- === PAINEL LATERAL DIREITO: BILHETEIRA (4 pacotes de Bilhetes, igual ref. 13!) ===
	local boxOffice = Instance.new("Frame")
	boxOffice.Size = UDim2.new(0, 186, 1, -68)
	boxOffice.Position = UDim2.new(1, 0, 0, 64)
	boxOffice.AnchorPoint = Vector2.new(1, 0)
	boxOffice.BackgroundColor3 = Tema.Cores.FundoProfundo
	boxOffice.BorderSizePixel = 0
	boxOffice.Parent = content
	local boSt = Instance.new("UIStroke")
	boSt.Color = Tema.Cores.OuroMedio
	boSt.Thickness = 1.5
	boSt.Parent = boxOffice

	local boTitle = Instance.new("TextLabel")
	boTitle.Size = UDim2.new(1, 0, 0, 26)
	boTitle.Position = UDim2.fromOffset(0, 8)
	boTitle.BackgroundTransparency = 1
	boTitle.Text = "BILHETEIRA"
	boTitle.Font = Tema.Fontes.Display
	boTitle.TextSize = 24
	boTitle.TextColor3 = Tema.Cores.OuroClaro
	boTitle.Parent = boxOffice

	local boSub = Instance.new("TextLabel")
	boSub.Size = UDim2.new(1, 0, 0, 14)
	boSub.Position = UDim2.fromOffset(0, 34)
	boSub.BackgroundTransparency = 1
	boSub.Text = "OBTENHA MAIS BILHETES"
	boSub.Font = Tema.Fontes.Titulo
	boSub.TextSize = 9
	boSub.TextColor3 = Tema.Cores.OuroTextoSuave
	boSub.Parent = boxOffice

	for pIdx, pack in ipairs(Dados.ItensLoja.PacotesBilhetes) do
		local pf = Instance.new("TextButton")
		pf.Size = UDim2.new(1, -18, 0, 70)
		pf.Position = UDim2.fromOffset(9, 56 + (pIdx - 1) * 78)
		pf.BackgroundColor3 = Tema.Cores.FundoCard
		pf.BorderSizePixel = 0
		pf.Text = ""
		pf.Parent = boxOffice
		local pfs = Instance.new("UIStroke")
		pfs.Color = Tema.Cores.OuroLinha
		pfs.Thickness = 1.2
		pfs.Parent = pf
		Tema.adicionarHover(pf, Tema.Cores.FundoCard, Tema.Cores.FundoCardHover)

		local icHost = Instance.new("Frame")
		icHost.Size = UDim2.fromOffset(22, 16)
		icHost.Position = UDim2.fromOffset(18, 12)
		icHost.BackgroundTransparency = 1
		icHost.Parent = pf
		Tema.criarIconeVetorial(icHost, "Bilhete", Tema.Cores.EsmeraldaVivo, 20)

		local amt = Instance.new("TextLabel")
		amt.Size = UDim2.new(1, -50, 0, 24)
		amt.Position = UDim2.fromOffset(48, 8)
		amt.BackgroundTransparency = 1
		amt.Text = Tema.formatarNumero(pack.Bilhetes)
		amt.Font = Tema.Fontes.Display
		amt.TextSize = 24
		amt.TextColor3 = Tema.Cores.TextoPrincipal
		amt.TextXAlignment = Enum.TextXAlignment.Left
		amt.Parent = pf

		local sub = Instance.new("TextLabel")
		sub.Size = UDim2.new(1, 0, 0, 12)
		sub.Position = UDim2.fromOffset(0, 32)
		sub.BackgroundTransparency = 1
		sub.Text = "BILHETES"
		sub.Font = Tema.Fontes.Titulo
		sub.TextSize = 9
		sub.TextColor3 = Tema.Cores.OuroTextoSuave
		sub.Parent = pf

		local rbx = Instance.new("TextLabel")
		rbx.Size = UDim2.new(1, -12, 0, 20)
		rbx.Position = UDim2.new(0, 6, 1, -24)
		rbx.BackgroundColor3 = Color3.fromRGB(24, 34, 26)
		rbx.Text = "R$ " .. tostring(pack.Robux)
		rbx.Font = Tema.Fontes.Titulo
		rbx.TextSize = 12
		rbx.TextColor3 = Tema.Cores.OuroClaro
		rbx.Parent = pf
	end

	abaCos.Activated:Connect(function() renderCatalogo("Cosmeticos") end)
	abaHer.Activated:Connect(function() renderCatalogo("Herois") end)
	renderCatalogo("Cosmeticos")

	return backdrop, atualizarSaldo
end

return PaineisColecaoLoja
