--!strict
-- Painéis de sistema do Lobby: Configurações, O Que Há de Novo, Jogadores [P] e Como Jogar [?].

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")

local Tema = require(script.Parent.TemaJuizo)
local Dados = require(script.Parent.ElencoDados)

local PaineisSistema = {}

-- =====================================================================
-- 1. CONFIGURAÇÕES (5 abas com gemas, Qualidade Gráfica real + Tremor de Câmera)
-- =====================================================================
function PaineisSistema.criarConfiguracoes(parent: Instance, aoFechar: () -> ()): Frame
	local backdrop, _, content = Tema.criarMolduraModal(parent, {
		Titulo = "CONFIGURAÇÕES",
		Largura = 760,
		Altura = 490,
		AoFechar = aoFechar,
	})

	local player = Players.LocalPlayer
	local abasInfo = {
		{ Id = "Graficos", Nome = "GRÁFICOS", Cor = Color3.fromRGB(52, 232, 134) },
		{ Id = "Som", Nome = "SOM", Cor = Color3.fromRGB(238, 194, 78) },
		{ Id = "Controles", Nome = "CONTROLES", Cor = Color3.fromRGB(152, 102, 242) },
		{ Id = "Idioma", Nome = "IDIOMA", Cor = Color3.fromRGB(68, 214, 182) },
		{ Id = "Erros", Nome = "ERROS", Cor = Color3.fromRGB(72, 154, 236) },
	}

	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, 0, 0, 52)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = content

	local pagesHost = Instance.new("Frame")
	pagesHost.Size = UDim2.new(1, 0, 1, -66)
	pagesHost.Position = UDim2.fromOffset(0, 64)
	pagesHost.BackgroundColor3 = Tema.Cores.FundoProfundo
	pagesHost.BorderSizePixel = 0
	pagesHost.Parent = content
	local pStroke = Instance.new("UIStroke")
	pStroke.Color = Tema.Cores.OuroLinha
	pStroke.Thickness = 1
	pStroke.Parent = pagesHost

	local tabButtons: { [string]: { btn: TextButton, stroke: UIStroke, bar: Frame, lbl: TextLabel } } = {}
	local pages: { [string]: Frame } = {}

	local function selecionarAba(id: string)
		for k, info in pairs(tabButtons) do
			local ativo = (k == id)
			info.btn.BackgroundColor3 = if ativo then Color3.fromRGB(24, 34, 28) else Tema.Cores.FundoCard
			info.stroke.Color = if ativo then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
			info.stroke.Thickness = if ativo then 1.5 else 1
			info.bar.Visible = ativo
			info.lbl.TextColor3 = if ativo then Tema.Cores.OuroClaro else Tema.Cores.TextoSecundario
		end
		for k, pg in pairs(pages) do
			pg.Visible = (k == id)
		end
	end

	local tabW = 136
	local tabGap = 11
	for idx, aba in ipairs(abasInfo) do
		local btn = Instance.new("TextButton")
		btn.Name = "Aba_" .. aba.Id
		btn.Size = UDim2.fromOffset(tabW, 48)
		btn.Position = UDim2.fromOffset((idx - 1) * (tabW + tabGap), 0)
		btn.BackgroundColor3 = Tema.Cores.FundoCard
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.Parent = tabBar

		local st = Instance.new("UIStroke")
		st.Color = Tema.Cores.OuroLinha
		st.Thickness = 1
		st.Parent = btn

		-- Gema facetada vetorial (substitui ícones genéricos!)
		local gemHolder = Instance.new("Frame")
		gemHolder.Size = UDim2.fromOffset(22, 22)
		gemHolder.Position = UDim2.new(0, 12, 0.5, 0)
		gemHolder.AnchorPoint = Vector2.new(0, 0.5)
		gemHolder.BackgroundTransparency = 1
		gemHolder.Parent = btn
		local gem = Instance.new("Frame")
		gem.Size = UDim2.fromOffset(14, 14)
		gem.Position = UDim2.fromScale(0.5, 0.5)
		gem.AnchorPoint = Vector2.new(0.5, 0.5)
		gem.Rotation = 45
		gem.BackgroundColor3 = aba.Cor
		gem.BorderSizePixel = 0
		gem.Parent = gemHolder
		local gStroke = Instance.new("UIStroke")
		gStroke.Color = Color3.new(1, 1, 1)
		gStroke.Transparency = 0.45
		gStroke.Thickness = 1.5
		gStroke.Parent = gem

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -44, 1, 0)
		lbl.Position = UDim2.fromOffset(40, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = aba.Nome
		lbl.Font = Tema.Fontes.Display
		lbl.TextSize = 18
		lbl.TextColor3 = Tema.Cores.TextoSecundario
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = btn

		local bar = Instance.new("Frame")
		bar.Size = UDim2.new(1, 0, 0, 3)
		bar.Position = UDim2.new(0, 0, 1, -3)
		bar.BackgroundColor3 = Tema.Cores.OuroClaro
		bar.BorderSizePixel = 0
		bar.Visible = false
		bar.Parent = btn

		local pg = Instance.new("Frame")
		pg.Name = "Pagina_" .. aba.Id
		pg.Size = UDim2.new(1, -36, 1, -28)
		pg.Position = UDim2.fromOffset(18, 14)
		pg.BackgroundTransparency = 1
		pg.Visible = false
		pg.Parent = pagesHost

		tabButtons[aba.Id] = { btn = btn, stroke = st, bar = bar, lbl = lbl }
		pages[aba.Id] = pg
		btn.Activated:Connect(function()
			selecionarAba(aba.Id)
		end)
	end

	-- === ABA GRÁFICOS (fiel à referência!) ===
	local pgGraf = pages["Graficos"]
	Tema.criarSeparadorLosango(pgGraf, "QUALIDADE GRÁFICA", 6)

	local qualOpts = {
		{ Id = "Auto", Titulo = "AUTOMÁTICO", Sub = "AGORA: ALTO", Pips = 3 },
		{ Id = "Alto", Titulo = "ALTO", Sub = "", Pips = 3 },
		{ Id = "Medio", Titulo = "MÉDIO", Sub = "", Pips = 2 },
		{ Id = "Baixo", Titulo = "BAIXO", Sub = "", Pips = 1 },
	}
	local qualCards: { [string]: { btn: TextButton, st: UIStroke, lbl: TextLabel } } = {}

	local function aplicarQualidade(id: string)
		player:SetAttribute("QualidadeGrafica", id)
		local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
		local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
		if id == "Baixo" then
			Lighting.GlobalShadows = false
			if bloom then bloom.Enabled = false end
			if atmo then atmo.Density = 0.16 end
		elseif id == "Medio" then
			Lighting.GlobalShadows = true
			if bloom then bloom.Enabled = true; bloom.Intensity = 0.45 end
			if atmo then atmo.Density = 0.26 end
		else
			Lighting.GlobalShadows = true
			if bloom then bloom.Enabled = true; bloom.Intensity = 0.78 end
			if atmo then atmo.Density = 0.34 end
		end
		for k, c in pairs(qualCards) do
			local on = (k == id)
			c.btn.BackgroundColor3 = if on then Color3.fromRGB(28, 38, 28) else Tema.Cores.FundoCard
			c.st.Color = if on then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
			c.st.Thickness = if on then 2 else 1
			c.lbl.TextColor3 = if on then Tema.Cores.TextoPrincipal else Tema.Cores.TextoSecundario
		end
	end

	for i, opt in ipairs(qualOpts) do
		local w = 160
		local gap = 14
		local card = Instance.new("TextButton")
		card.Size = UDim2.fromOffset(w, 114)
		card.Position = UDim2.fromOffset((i - 1) * (w + gap), 42)
		card.BackgroundColor3 = Tema.Cores.FundoCard
		card.BorderSizePixel = 0
		card.Text = ""
		card.Parent = pgGraf
		local st = Instance.new("UIStroke")
		st.Color = Tema.Cores.OuroLinha
		st.Thickness = 1
		st.Parent = card

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.new(1, -12, 0, 32)
		tLbl.Position = UDim2.fromOffset(6, 22)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = opt.Titulo
		tLbl.Font = Tema.Fontes.Display
		tLbl.TextSize = 24
		tLbl.TextColor3 = Tema.Cores.TextoSecundario
		tLbl.Parent = card

		if opt.Sub ~= "" then
			local sLbl = Instance.new("TextLabel")
			sLbl.Size = UDim2.new(1, -12, 0, 16)
			sLbl.Position = UDim2.fromOffset(6, 54)
			sLbl.BackgroundTransparency = 1
			sLbl.Text = opt.Sub
			sLbl.Font = Tema.Fontes.Subtitulo
			sLbl.TextSize = 11
			sLbl.TextColor3 = Tema.Cores.OuroMedio
			sLbl.Parent = card
		end

		local pips = Tema.criarPips(card, 3, opt.Pips, Tema.Cores.OuroClaro, 24, 9)
		pips.Position = UDim2.new(0.5, 0, 1, -22)
		pips.AnchorPoint = Vector2.new(0.5, 0.5)

		qualCards[opt.Id] = { btn = card, st = st, lbl = tLbl }
		card.Activated:Connect(function()
			aplicarQualidade(opt.Id)
		end)
	end

	Tema.criarSeparadorLosango(pgGraf, "TREMOR DA CÂMERA", 182)
	local shakeOpts = {
		{ Id = "Normal", Titulo = "NORMAL" },
		{ Id = "Baixo", Titulo = "BAIXO" },
		{ Id = "Desligado", Titulo = "SEM AGITAÇÃO" },
	}
	local shakeCards: { [string]: { btn: TextButton, st: UIStroke, lbl: TextLabel } } = {}

	local function aplicarShake(id: string)
		player:SetAttribute("TremorCamera", id)
		for k, c in pairs(shakeCards) do
			local on = (k == id)
			c.btn.BackgroundColor3 = if on then Color3.fromRGB(28, 38, 28) else Tema.Cores.FundoCard
			c.st.Color = if on then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
			c.st.Thickness = if on then 2 else 1
			c.lbl.TextColor3 = if on then Tema.Cores.TextoPrincipal else Tema.Cores.TextoSecundario
		end
	end

	for i, opt in ipairs(shakeOpts) do
		local w = 218
		local gap = 14
		local card = Instance.new("TextButton")
		card.Size = UDim2.fromOffset(w, 60)
		card.Position = UDim2.fromOffset((i - 1) * (w + gap), 220)
		card.BackgroundColor3 = Tema.Cores.FundoCard
		card.BorderSizePixel = 0
		card.Text = ""
		card.Parent = pgGraf
		local st = Instance.new("UIStroke")
		st.Color = Tema.Cores.OuroLinha
		st.Thickness = 1
		st.Parent = card

		local tLbl = Instance.new("TextLabel")
		tLbl.Size = UDim2.fromScale(1, 1)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = opt.Titulo
		tLbl.Font = Tema.Fontes.Display
		tLbl.TextSize = 22
		tLbl.TextColor3 = Tema.Cores.TextoSecundario
		tLbl.Parent = card

		shakeCards[opt.Id] = { btn = card, st = st, lbl = tLbl }
		card.Activated:Connect(function()
			aplicarShake(opt.Id)
		end)
	end

	aplicarQualidade("Auto")
	aplicarShake("Normal")

	-- === ABA SOM ===
	local pgSom = pages["Som"]
	Tema.criarSeparadorLosango(pgSom, "VOLUME DO SALÃO E ARENA", 8)
	local canais = {
		{ Nome = "MÚSICA AMBIENTE", Nivel = 4 },
		{ Nome = "EFEITOS E RUNAS", Nivel = 5 },
		{ Nome = "INTERFACE", Nivel = 4 },
	}
	for rowIdx, canal in ipairs(canais) do
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 56)
		row.Position = UDim2.fromOffset(0, 48 + (rowIdx - 1) * 68)
		row.BackgroundColor3 = Tema.Cores.FundoCard
		row.BorderSizePixel = 0
		row.Parent = pgSom
		local rs = Instance.new("UIStroke")
		rs.Color = Tema.Cores.OuroLinha
		rs.Thickness = 1
		rs.Parent = row

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.new(0.45, 0, 1, 0)
		nm.Position = UDim2.fromOffset(18, 0)
		nm.BackgroundTransparency = 1
		nm.Text = canal.Nome
		nm.Font = Tema.Fontes.Display
		nm.TextSize = 22
		nm.TextColor3 = Tema.Cores.TextoPrincipal
		nm.TextXAlignment = Enum.TextXAlignment.Left
		nm.Parent = row

		local nivelAtual = canal.Nivel
		local btns: { TextButton } = {}
		local function pintar()
			for n = 1, 5 do
				btns[n].BackgroundColor3 = if n <= nivelAtual then Tema.Cores.EsmeraldaVivo else Color3.fromRGB(32, 40, 36)
			end
		end
		for n = 1, 5 do
			local b = Instance.new("TextButton")
			b.Size = UDim2.fromOffset(48, 18)
			b.Position = UDim2.new(1, -280 + (n - 1) * 54, 0.5, 0)
			b.AnchorPoint = Vector2.new(0, 0.5)
			b.BorderSizePixel = 0
			b.Text = ""
			b.Parent = row
			btns[n] = b
			b.Activated:Connect(function()
				nivelAtual = n
				player:SetAttribute("Volume_" .. canal.Nome, n * 20)
				pintar()
			end)
		end
		pintar()
	end

	-- === ABA CONTROLES ===
	local pgCtrl = pages["Controles"]
	Tema.criarSeparadorLosango(pgCtrl, "ATALHOS DO LOBBY E COMBATE", 8)
	local binds = {
		{ Tecla = "M", Acao = "Abrir Armário / Minha Coleção" },
		{ Tecla = "T", Acao = "Abrir Loja e Bilheteira" },
		{ Tecla = "P", Acao = "Lista de Jogadores da Sala" },
		{ Tecla = "E", Acao = "Interagir / Aumentar Chance do Trono" },
		{ Tecla = "Q / R", Acao = "Habilidades Principais na Arena" },
		{ Tecla = "ESPAÇO", Acao = "Salto / Impulso Aéreo" },
	}
	for i, b in ipairs(binds) do
		local col = (i - 1) % 2
		local row = math.floor((i - 1) / 2)
		local item = Instance.new("Frame")
		item.Size = UDim2.fromOffset(332, 54)
		item.Position = UDim2.fromOffset(col * 348, 48 + row * 66)
		item.BackgroundColor3 = Tema.Cores.FundoCard
		item.BorderSizePixel = 0
		item.Parent = pgCtrl
		local st = Instance.new("UIStroke")
		st.Color = Tema.Cores.OuroLinha
		st.Thickness = 1
		st.Parent = item

		local keyTag = Instance.new("TextLabel")
		keyTag.Size = UDim2.fromOffset(74, 30)
		keyTag.Position = UDim2.new(0, 12, 0.5, 0)
		keyTag.AnchorPoint = Vector2.new(0, 0.5)
		keyTag.BackgroundColor3 = Tema.Cores.FundoProfundo
		keyTag.Text = b.Tecla
		keyTag.Font = Tema.Fontes.Titulo
		keyTag.TextSize = 13
		keyTag.TextColor3 = Tema.Cores.OuroClaro
		keyTag.Parent = item
		local ks = Instance.new("UIStroke")
		ks.Color = Tema.Cores.OuroMedio
		ks.Thickness = 1.5
		ks.Parent = keyTag

		local desc = Instance.new("TextLabel")
		desc.Size = UDim2.new(1, -102, 1, 0)
		desc.Position = UDim2.fromOffset(96, 0)
		desc.BackgroundTransparency = 1
		desc.Text = b.Acao
		desc.Font = Tema.Fontes.Corpo
		desc.TextSize = 14
		desc.TextColor3 = Tema.Cores.TextoPrincipal
		desc.TextXAlignment = Enum.TextXAlignment.Left
		desc.Parent = item
	end

	-- === ABA IDIOMA ===
	local pgIdi = pages["Idioma"]
	Tema.criarSeparadorLosango(pgIdi, "IDIOMA DA INTERFACE", 8)
	local langs = { "PORTUGUÊS (BR)", "ENGLISH (US)", "ESPAÑOL" }
	for i, l in ipairs(langs) do
		local card = Instance.new("TextButton")
		card.Size = UDim2.fromOffset(218, 64)
		card.Position = UDim2.fromOffset((i - 1) * 232, 54)
		card.BackgroundColor3 = if i == 1 then Color3.fromRGB(24, 38, 28) else Tema.Cores.FundoCard
		card.BorderSizePixel = 0
		card.Text = l
		card.Font = Tema.Fontes.Display
		card.TextSize = 21
		card.TextColor3 = if i == 1 then Tema.Cores.OuroClaro else Tema.Cores.TextoSecundario
		card.Parent = pgIdi
		local st = Instance.new("UIStroke")
		st.Color = if i == 1 then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
		st.Thickness = if i == 1 then 2 else 1
		st.Parent = card
	end

	-- === ABA ERROS ===
	local pgErr = pages["Erros"]
	Tema.criarSeparadorLosango(pgErr, "DIAGNÓSTICO E RELATO DE BUGS", 8)
	local errTxt = Instance.new("TextLabel")
	errTxt.Size = UDim2.new(1, -24, 0, 120)
	errTxt.Position = UDim2.fromOffset(12, 52)
	errTxt.BackgroundColor3 = Tema.Cores.FundoCard
	errTxt.TextWrapped = true
	errTxt.Text = "Versão do Salão: 1.0.0 — Dia do Juízo\nCaso encontre qualquer falha visual, travamento de animação ou problema nos monólitos, pressione F9 para conferir o log e envie um print para a equipe."
	errTxt.Font = Tema.Fontes.Corpo
	errTxt.TextSize = 15
	errTxt.TextColor3 = Tema.Cores.TextoSecundario
	errTxt.Parent = pgErr
	local es = Instance.new("UIStroke")
	es.Color = Tema.Cores.OuroLinha
	es.Thickness = 1
	es.Parent = errTxt

	selecionarAba("Graficos")
	return backdrop
end

-- =====================================================================
-- 2. O QUE HÁ DE NOVO (Placa dourada de versão + changelog em losangos esmeralda!)
-- =====================================================================
function PaineisSistema.criarNovidades(parent: Instance, aoFechar: () -> ()): Frame
	local backdrop, _, content = Tema.criarMolduraModal(parent, {
		Titulo = "O QUE HÁ DE NOVO",
		Largura = 740,
		Altura = 500,
		AoFechar = aoFechar,
	})

	-- Placa metálica dourada da versão atual (igual referência!)
	local verShadow = Instance.new("Frame")
	verShadow.Size = UDim2.fromOffset(196, 52)
	verShadow.Position = UDim2.fromOffset(4, 10)
	verShadow.BackgroundColor3 = Color3.new(0, 0, 0)
	verShadow.BorderSizePixel = 0
	verShadow.Parent = content

	local verBadge = Instance.new("Frame")
	verBadge.Size = UDim2.fromOffset(196, 52)
	verBadge.Position = UDim2.fromOffset(0, 6)
	verBadge.BackgroundColor3 = Tema.Cores.OuroMedio
	verBadge.BorderSizePixel = 0
	verBadge.Parent = content
	Tema.aplicarGradienteOuro(verBadge)
	local vStroke = Instance.new("UIStroke")
	vStroke.Color = Tema.Cores.OuroClaro
	vStroke.Thickness = 1.5
	vStroke.Parent = verBadge

	local verLbl = Instance.new("TextLabel")
	verLbl.Size = UDim2.fromScale(1, 1)
	verLbl.BackgroundTransparency = 1
	verLbl.Text = Dados.Changelog.VersaoAtual
	verLbl.Font = Tema.Fontes.Display
	verLbl.TextSize = 28
	verLbl.TextColor3 = Tema.Cores.FundoProfundo
	verLbl.Parent = verBadge

	local dateLbl = Instance.new("TextLabel")
	dateLbl.Size = UDim2.new(1, -220, 0, 20)
	dateLbl.Position = UDim2.fromOffset(216, 8)
	dateLbl.BackgroundTransparency = 1
	dateLbl.Text = Dados.Changelog.Data
	dateLbl.Font = Tema.Fontes.Titulo
	dateLbl.TextSize = 13
	dateLbl.TextColor3 = Tema.Cores.OuroMedio
	dateLbl.TextXAlignment = Enum.TextXAlignment.Left
	dateLbl.Parent = content

	local sumLbl = Instance.new("TextLabel")
	sumLbl.Size = UDim2.new(1, -220, 0, 32)
	sumLbl.Position = UDim2.fromOffset(216, 28)
	sumLbl.BackgroundTransparency = 1
	sumLbl.TextWrapped = true
	sumLbl.Text = Dados.Changelog.Resumo
	sumLbl.Font = Tema.Fontes.Subtitulo
	sumLbl.TextSize = 14
	sumLbl.TextColor3 = Tema.Cores.TextoPrincipal
	sumLbl.TextXAlignment = Enum.TextXAlignment.Left
	sumLbl.Parent = content

	-- Lista rolável de notas de atualização
	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, -78)
	scroll.Position = UDim2.fromOffset(0, 74)
	scroll.BackgroundColor3 = Tema.Cores.FundoProfundo
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 5
	scroll.ScrollBarImageColor3 = Tema.Cores.OuroEscuro
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.Parent = content
	local scStroke = Instance.new("UIStroke")
	scStroke.Color = Tema.Cores.OuroLinha
	scStroke.Thickness = 1
	scStroke.Parent = scroll

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 16)
	pad.PaddingBottom = UDim.new(0, 16)
	pad.PaddingLeft = UDim.new(0, 20)
	pad.PaddingRight = UDim.new(0, 20)
	pad.Parent = scroll

	local list = Instance.new("UIListLayout")
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 8)
	list.Parent = scroll

	local order = 0
	for _, nota in ipairs(Dados.Changelog.Notas) do
		order += 1
		local hdr = Instance.new("Frame")
		hdr.Size = UDim2.new(1, 0, 0, 28)
		hdr.BackgroundTransparency = 1
		hdr.LayoutOrder = order
		hdr.Parent = scroll

		local dia = Instance.new("Frame")
		dia.Size = UDim2.fromOffset(10, 10)
		dia.Position = UDim2.new(0, 4, 0.5, 0)
		dia.AnchorPoint = Vector2.new(0, 0.5)
		dia.Rotation = 45
		dia.BackgroundColor3 = Tema.Cores.EsmeraldaBrilho
		dia.BorderSizePixel = 0
		dia.Parent = hdr

		local hTxt = Instance.new("TextLabel")
		hTxt.AutomaticSize = Enum.AutomaticSize.X
		hTxt.Size = UDim2.new(0, 0, 1, 0)
		hTxt.Position = UDim2.fromOffset(24, 0)
		hTxt.BackgroundTransparency = 1
		hTxt.Text = nota.Titulo
		hTxt.Font = Tema.Fontes.Display
		hTxt.TextSize = 23
		hTxt.TextColor3 = Tema.Cores.EsmeraldaBrilho
		hTxt.TextXAlignment = Enum.TextXAlignment.Left
		hTxt.Parent = hdr

		local line = Instance.new("Frame")
		line.Size = UDim2.new(0.45, 0, 0, 1)
		line.Position = UDim2.new(0.55, 0, 0.5, 0)
		line.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
		line.BorderSizePixel = 0
		line.Parent = hdr

		order += 1
		local sec = Instance.new("TextLabel")
		sec.Size = UDim2.new(1, 0, 0, 20)
		sec.BackgroundTransparency = 1
		sec.Text = "   —  " .. nota.Secao
		sec.Font = Tema.Fontes.Titulo
		sec.TextSize = 13
		sec.TextColor3 = Tema.Cores.EsmeraldaVivo
		sec.TextXAlignment = Enum.TextXAlignment.Left
		sec.LayoutOrder = order
		sec.Parent = scroll

		for _, itemTxt in ipairs(nota.Itens) do
			order += 1
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 24)
			row.AutomaticSize = Enum.AutomaticSize.Y
			row.BackgroundTransparency = 1
			row.LayoutOrder = order
			row.Parent = scroll

			local sq = Instance.new("Frame")
			sq.Size = UDim2.fromOffset(6, 6)
			sq.Position = UDim2.fromOffset(24, 8)
			sq.BackgroundColor3 = Tema.Cores.EsmeraldaBrilho
			sq.BorderSizePixel = 0
			sq.Parent = row

			local t = Instance.new("TextLabel")
			t.Size = UDim2.new(1, -44, 0, 0)
			t.AutomaticSize = Enum.AutomaticSize.Y
			t.Position = UDim2.fromOffset(40, 1)
			t.BackgroundTransparency = 1
			t.TextWrapped = true
			t.Text = itemTxt
			t.Font = Tema.Fontes.Corpo
			t.TextSize = 14
			t.TextColor3 = Tema.Cores.TextoPrincipal
			t.TextXAlignment = Enum.TextXAlignment.Left
			t.Parent = row
		end
	end

	return backdrop
end

-- =====================================================================
-- 3. JOGADORES [P] (Grade 2 colunas + Avatares Reais + HERÓI | TIRANO | SÉRIE)
-- =====================================================================
function PaineisSistema.criarJogadores(parent: Instance, aoFechar: () -> ()): (Frame, () -> ())
	local backdrop, _, content = Tema.criarMolduraModal(parent, {
		Titulo = "JOGADORES",
		Largura = 820,
		Altura = 440,
		TeclaAtalho = "P",
		AoFechar = aoFechar,
	})

	local statusTag = Instance.new("Frame")
	statusTag.Size = UDim2.fromOffset(152, 28)
	statusTag.Position = UDim2.fromOffset(8, 0)
	statusTag.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
	statusTag.BorderSizePixel = 0
	statusTag.ZIndex = 26
	statusTag.Parent = content
	local sStroke = Instance.new("UIStroke")
	sStroke.Color = Tema.Cores.OuroClaro
	sStroke.Thickness = 1.5
	sStroke.Parent = statusTag

	local statusLbl = Instance.new("TextLabel")
	statusLbl.Size = UDim2.fromScale(1, 1)
	statusLbl.BackgroundTransparency = 1
	statusLbl.Text = "NO SALÃO • 1/8"
	statusLbl.Font = Tema.Fontes.Display
	statusLbl.TextSize = 17
	statusLbl.TextColor3 = Tema.Cores.TextoPrincipal
	statusLbl.Parent = statusTag

	local gridFrame = Instance.new("ScrollingFrame")
	gridFrame.Size = UDim2.new(1, 0, 1, -24)
	gridFrame.Position = UDim2.fromOffset(0, 18)
	gridFrame.BackgroundColor3 = Tema.Cores.FundoProfundo
	gridFrame.BorderSizePixel = 0
	gridFrame.ScrollBarThickness = 5
	gridFrame.ScrollBarImageColor3 = Tema.Cores.OuroEscuro
	gridFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	gridFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	gridFrame.Parent = content
	local gfStroke = Instance.new("UIStroke")
	gfStroke.Color = Tema.Cores.OuroLinha
	gfStroke.Thickness = 1
	gfStroke.Parent = gridFrame

	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0, 20)
	pad.PaddingBottom = UDim.new(0, 14)
	pad.PaddingLeft = UDim.new(0, 14)
	pad.PaddingRight = UDim.new(0, 14)
	pad.Parent = gridFrame

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.new(0.49, 0, 0, 74)
	grid.CellPadding = UDim2.fromOffset(12, 10)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = gridFrame

	local function atualizarLista()
		for _, c in ipairs(gridFrame:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() end
		end
		local lista = Players:GetPlayers()
		statusLbl.Text = string.format("NO SALÃO • %d/8", #lista)

		for idx, plr in ipairs(lista) do
			local ehLocal = (plr == Players.LocalPlayer)
			local row = Instance.new("Frame")
			row.Name = "Player_" .. plr.Name
			row.BackgroundColor3 = if ehLocal then Color3.fromRGB(20, 29, 24) else Tema.Cores.FundoCard
			row.BorderSizePixel = 0
			row.LayoutOrder = if ehLocal then 0 else idx
			row.Parent = gridFrame

			local rStroke = Instance.new("UIStroke")
			rStroke.Color = if ehLocal then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
			rStroke.Thickness = if ehLocal then 1.5 else 1
			rStroke.Parent = row

			-- Avatar real do jogador
			local av = Instance.new("ImageLabel")
			av.Size = UDim2.fromOffset(52, 52)
			av.Position = UDim2.new(0, 10, 0.5, 0)
			av.AnchorPoint = Vector2.new(0, 0.5)
			av.BackgroundColor3 = Tema.Cores.FundoProfundo
			av.BorderSizePixel = 0
			av.Parent = row
			local avSt = Instance.new("UIStroke")
			avSt.Color = if ehLocal then Tema.Cores.EsmeraldaVivo else Tema.Cores.OuroLinha
			avSt.Thickness = 1
			avSt.Parent = av

			task.spawn(function()
				local ok, img = pcall(function()
					return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
				end)
				if ok and img then
					av.Image = img
				end
			end)

			local nm = Instance.new("TextLabel")
			nm.Size = UDim2.new(1, -214, 1, 0)
			nm.Position = UDim2.fromOffset(72, 0)
			nm.BackgroundTransparency = 1
			nm.Text = plr.DisplayName
			nm.Font = Tema.Fontes.Subtitulo
			nm.TextSize = 15
			nm.TextTruncate = Enum.TextTruncate.AtEnd
			nm.TextColor3 = if ehLocal then Tema.Cores.OuroClaro else Tema.Cores.TextoPrincipal
			nm.TextXAlignment = Enum.TextXAlignment.Left
			nm.Parent = row

			-- 3 caixas de estatísticas: HERÓI | TIRANO | SÉRIE
			local stats = {
				{ Rotulo = "HERÓI", Valor = tostring((plr:GetAttribute("VitoriasHeroi") :: number?) or 0) },
				{ Rotulo = "TIRANO", Valor = tostring((plr:GetAttribute("VitoriasTirano") :: number?) or 0) },
				{ Rotulo = "SÉRIE", Valor = tostring((plr:GetAttribute("SerieVitorias") :: number?) or 0) },
			}
			for sIdx, stInfo in ipairs(stats) do
				local sb = Instance.new("Frame")
				sb.Size = UDim2.fromOffset(44, 52)
				sb.Position = UDim2.new(1, -142 + (sIdx - 1) * 46, 0.5, 0)
				sb.AnchorPoint = Vector2.new(0, 0.5)
				sb.BackgroundColor3 = Tema.Cores.FundoProfundo
				sb.BorderSizePixel = 0
				sb.Parent = row
				local sbs = Instance.new("UIStroke")
				sbs.Color = Tema.Cores.OuroLinha
				sbs.Thickness = 1
				sbs.Parent = sb

				local topT = Instance.new("TextLabel")
				topT.Size = UDim2.new(1, 0, 0, 16)
				topT.Position = UDim2.fromOffset(0, 4)
				topT.BackgroundTransparency = 1
				topT.Text = stInfo.Rotulo
				topT.Font = Tema.Fontes.Titulo
				topT.TextSize = 9
				topT.TextColor3 = Tema.Cores.OuroTextoSuave
				topT.Parent = sb

				local valT = Instance.new("TextLabel")
				valT.Size = UDim2.new(1, 0, 0, 26)
				valT.Position = UDim2.fromOffset(0, 21)
				valT.BackgroundTransparency = 1
				valT.Text = stInfo.Valor
				valT.Font = Tema.Fontes.Display
				valT.TextSize = 22
				valT.TextColor3 = Tema.Cores.TextoPrincipal
				valT.Parent = sb
			end
		end
	end

	Players.PlayerAdded:Connect(atualizarLista)
	Players.PlayerRemoving:Connect(function()
		task.defer(atualizarLista)
	end)
	atualizarLista()

	return backdrop, atualizarLista
end

-- =====================================================================
-- 4. COMO JOGAR [?] (Tutorial cinematográfico de 6 etapas, fiel à ref. 14!)
-- =====================================================================
function PaineisSistema.criarTutorial(parent: Instance, aoFechar: () -> ()): (Frame, () -> ())
	local backdrop = Instance.new("Frame")
	backdrop.Name = "Modal_Tutorial"
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(5, 8, 7)
	backdrop.BackgroundTransparency = 0.12
	backdrop.BorderSizePixel = 0
	backdrop.Visible = false
	backdrop.ZIndex = 20
	backdrop.Parent = parent

	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromOffset(860, 480)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.BackgroundColor3 = Tema.Cores.FundoProfundo
	panel.BorderSizePixel = 0
	panel.ClipsDescendants = true
	panel.ZIndex = 22
	panel.Parent = backdrop

	local pStroke = Instance.new("UIStroke")
	pStroke.Color = Tema.Cores.OuroMedio
	pStroke.Thickness = 2
	pStroke.Parent = panel
	Tema.adicionarPinosCanto(panel, Tema.Cores.EsmeraldaVivo, 7)

	-- Fundo dramático radial esmeralda à direita (evoca a Fenda do Dia do Juízo!)
	local glowBg = Instance.new("Frame")
	glowBg.Size = UDim2.fromOffset(480, 480)
	glowBg.Position = UDim2.new(0.76, 0, 0.52, 0)
	glowBg.AnchorPoint = Vector2.new(0.5, 0.5)
	glowBg.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
	glowBg.BackgroundTransparency = 0.55
	glowBg.BorderSizePixel = 0
	glowBg.ZIndex = 23
	glowBg.Parent = panel
	local gc = Instance.new("UICorner")
	gc.CornerRadius = UDim.new(1, 0)
	gc.Parent = glowBg

	-- Emblema geométrico Art Déco do Bastião à direita (anel + losangos + coroa estilizada)
	local emblem = Instance.new("Frame")
	emblem.Size = UDim2.fromOffset(230, 230)
	emblem.Position = UDim2.new(0.76, 0, 0.50, 0)
	emblem.AnchorPoint = Vector2.new(0.5, 0.5)
	emblem.BackgroundTransparency = 1
	emblem.ZIndex = 24
	emblem.Parent = panel

	local eRing = Instance.new("Frame")
	eRing.Size = UDim2.fromScale(1, 1)
	eRing.BackgroundTransparency = 1
	eRing.ZIndex = 24
	eRing.Parent = emblem
	local eRC = Instance.new("UICorner")
	eRC.CornerRadius = UDim.new(1, 0)
	eRC.Parent = eRing
	local eRS = Instance.new("UIStroke")
	eRS.Color = Tema.Cores.OuroMedio
	eRS.Thickness = 2.5
	eRS.Parent = eRing

	local eDia1 = Instance.new("Frame")
	eDia1.Size = UDim2.fromOffset(145, 145)
	eDia1.Position = UDim2.fromScale(0.5, 0.5)
	eDia1.AnchorPoint = Vector2.new(0.5, 0.5)
	eDia1.Rotation = 45
	eDia1.BackgroundColor3 = Color3.fromRGB(16, 42, 28)
	eDia1.BackgroundTransparency = 0.25
	eDia1.BorderSizePixel = 0
	eDia1.ZIndex = 25
	eDia1.Parent = emblem
	local ed1s = Instance.new("UIStroke")
	ed1s.Color = Tema.Cores.EsmeraldaBrilho
	ed1s.Thickness = 2.5
	ed1s.Parent = eDia1

	local eNum = Instance.new("TextLabel")
	eNum.Size = UDim2.fromScale(1, 1)
	eNum.BackgroundTransparency = 1
	eNum.Text = "I"
	eNum.Font = Tema.Fontes.Display
	eNum.TextSize = 86
	eNum.TextColor3 = Tema.Cores.OuroClaro
	eNum.ZIndex = 26
	eNum.Parent = emblem

	-- Topo direito: contador "1 / 6" + botão "Pular"
	local stepCountLbl = Instance.new("TextLabel")
	stepCountLbl.Size = UDim2.fromOffset(64, 34)
	stepCountLbl.Position = UDim2.new(1, -124, 0, 22)
	stepCountLbl.BackgroundTransparency = 1
	stepCountLbl.Text = "1 / 6"
	stepCountLbl.Font = Tema.Fontes.Subtitulo
	stepCountLbl.TextSize = 14
	stepCountLbl.TextColor3 = Tema.Cores.TextoSecundario
	stepCountLbl.ZIndex = 26
	stepCountLbl.Parent = panel

	local skipBtn = Instance.new("TextButton")
	skipBtn.Size = UDim2.fromOffset(92, 34)
	skipBtn.Position = UDim2.new(1, -24, 0, 22)
	skipBtn.AnchorPoint = Vector2.new(1, 0)
	skipBtn.BackgroundColor3 = Tema.Cores.FundoCard
	skipBtn.BorderSizePixel = 0
	skipBtn.Text = "Pular"
	skipBtn.Font = Tema.Fontes.Subtitulo
	skipBtn.TextSize = 14
	skipBtn.TextColor3 = Tema.Cores.OuroClaro
	skipBtn.ZIndex = 26
	skipBtn.Parent = panel
	local skSt = Instance.new("UIStroke")
	skSt.Color = Tema.Cores.OuroEscuro
	skSt.Thickness = 1.5
	skSt.Parent = skipBtn
	skipBtn.Activated:Connect(aoFechar)

	-- Bloco editorial à esquerda
	local tagBar = Instance.new("Frame")
	tagBar.Size = UDim2.fromOffset(24, 4)
	tagBar.Position = UDim2.fromOffset(52, 74)
	tagBar.BackgroundColor3 = Tema.Cores.EsmeraldaBrilho
	tagBar.BorderSizePixel = 0
	tagBar.ZIndex = 26
	tagBar.Parent = panel

	local tagLbl = Instance.new("TextLabel")
	tagLbl.Size = UDim2.fromOffset(220, 20)
	tagLbl.Position = UDim2.fromOffset(86, 65)
	tagLbl.BackgroundTransparency = 1
	tagLbl.Text = "COMO JOGAR"
	tagLbl.Font = Tema.Fontes.Titulo
	tagLbl.TextSize = 13
	tagLbl.TextColor3 = Tema.Cores.EsmeraldaBrilho
	tagLbl.TextXAlignment = Enum.TextXAlignment.Left
	tagLbl.ZIndex = 26
	tagLbl.Parent = panel

	local titleLine1 = Instance.new("TextLabel")
	titleLine1.Size = UDim2.fromOffset(420, 48)
	titleLine1.Position = UDim2.fromOffset(52, 98)
	titleLine1.BackgroundTransparency = 1
	titleLine1.Text = "Um é"
	titleLine1.Font = Tema.Fontes.Display
	titleLine1.TextSize = 48
	titleLine1.TextColor3 = Tema.Cores.TextoPrincipal
	titleLine1.TextXAlignment = Enum.TextXAlignment.Left
	titleLine1.ZIndex = 26
	titleLine1.Parent = panel

	local titleLine2 = Instance.new("TextLabel")
	titleLine2.Size = UDim2.fromOffset(420, 52)
	titleLine2.Position = UDim2.fromOffset(52, 146)
	titleLine2.BackgroundTransparency = 1
	titleLine2.Text = "o Tirano"
	titleLine2.Font = Tema.Fontes.Display
	titleLine2.TextSize = 52
	titleLine2.TextColor3 = Tema.Cores.EsmeraldaBrilho
	titleLine2.TextXAlignment = Enum.TextXAlignment.Left
	titleLine2.ZIndex = 26
	titleLine2.Parent = panel

	local descLbl = Instance.new("TextLabel")
	descLbl.Size = UDim2.fromOffset(420, 74)
	descLbl.Position = UDim2.fromOffset(52, 212)
	descLbl.BackgroundTransparency = 1
	descLbl.TextWrapped = true
	descLbl.Font = Tema.Fontes.Corpo
	descLbl.TextSize = 15
	descLbl.TextColor3 = Tema.Cores.TextoSecundario
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextYAlignment = Enum.TextYAlignment.Top
	descLbl.ZIndex = 26
	descLbl.Parent = panel

	local function makeInfoPill(x: number, w: number): TextLabel
		local f = Instance.new("Frame")
		f.Size = UDim2.fromOffset(w, 40)
		f.Position = UDim2.fromOffset(x, 298)
		f.BackgroundColor3 = Tema.Cores.FundoCard
		f.BorderSizePixel = 0
		f.ZIndex = 26
		f.Parent = panel
		local st = Instance.new("UIStroke")
		st.Color = Tema.Cores.OuroLinha
		st.Thickness = 1
		st.Parent = f
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, -20, 1, 0)
		l.Position = UDim2.fromOffset(10, 0)
		l.BackgroundTransparency = 1
		l.Font = Tema.Fontes.Subtitulo
		l.TextSize = 13
		l.TextColor3 = Tema.Cores.TextoPrincipal
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.ZIndex = 27
		l.Parent = f
		return l
	end
	local pill1 = makeInfoPill(52, 186)
	local pill2 = makeInfoPill(248, 224)

	-- 6 quadradinhos de progresso no rodapé esquerdo (igual referência!)
	local pips: { Frame } = {}
	for i = 1, #Dados.SlidesTutorial do
		local p = Instance.new("Frame")
		p.Size = UDim2.fromOffset(18, 18)
		p.Position = UDim2.new(0, 52 + (i - 1) * 24, 1, -46)
		p.BackgroundColor3 = Tema.Cores.FundoCard
		p.BorderSizePixel = 0
		p.ZIndex = 26
		p.Parent = panel
		local ps = Instance.new("UIStroke")
		ps.Color = Tema.Cores.OuroLinha
		ps.Thickness = 1
		ps.Parent = p
		pips[i] = p
	end

	-- Botão Próximo (rodapé direito, destaque esmeralda/ouro)
	local nextBtn = Instance.new("TextButton")
	nextBtn.Size = UDim2.fromOffset(186, 48)
	nextBtn.Position = UDim2.new(1, -28, 1, -26)
	nextBtn.AnchorPoint = Vector2.new(1, 1)
	nextBtn.BackgroundColor3 = Tema.Cores.EsmeraldaFundo
	nextBtn.BorderSizePixel = 0
	nextBtn.Text = "PRÓXIMO  >"
	nextBtn.Font = Tema.Fontes.Display
	nextBtn.TextSize = 24
	nextBtn.TextColor3 = Tema.Cores.TextoPrincipal
	nextBtn.ZIndex = 26
	nextBtn.Parent = panel
	Tema.aplicarGradienteEsmeralda(nextBtn)
	local nSt = Instance.new("UIStroke")
	nSt.Color = Tema.Cores.OuroClaro
	nSt.Thickness = 2
	nSt.Parent = nextBtn

	local romanos = { "I", "II", "III", "IV", "V", "VI" }
	local indiceAtual = 1

	local function renderSlide(idx: number)
		indiceAtual = idx
		local s = Dados.SlidesTutorial[idx]
		stepCountLbl.Text = string.format("%d / %d", idx, #Dados.SlidesTutorial)
		tagLbl.Text = s.Etapa
		titleLine1.Text = s.Titulo
		titleLine2.Text = s.Destaque
		descLbl.Text = s.Descricao
		pill1.Text = s.Tag1
		pill2.Text = s.Tag2
		eNum.Text = romanos[idx] or tostring(idx)
		nextBtn.Text = if idx < #Dados.SlidesTutorial then "PRÓXIMO  >" else "CONCLUIR"
		for i, pip in ipairs(pips) do
			pip.BackgroundColor3 = if i == idx then Tema.Cores.EsmeraldaBrilho elseif i < idx then Tema.Cores.EsmeraldaFundo else Tema.Cores.FundoCard
		end
	end

	nextBtn.Activated:Connect(function()
		if indiceAtual < #Dados.SlidesTutorial then
			renderSlide(indiceAtual + 1)
		else
			aoFechar()
		end
	end)

	renderSlide(1)
	return backdrop, function()
		renderSlide(1)
	end
end

return PaineisSistema
