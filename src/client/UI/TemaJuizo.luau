--!strict
-- Design System "Dia do Juízo": estética Art Déco / Cinema-Marquee em Obsidiana, Ouro Antigo e Esmeralda.
-- Zero AI Slop: cantos retos (0-2px), molduras duplas, pinos de canto, ícones vetoriais e tipografia disciplinada.

local TweenService = game:GetService("TweenService")

local Tema = {}

Tema.Cores = {
	-- 60% Obsidiana / Carvão profundo
	FundoProfundo = Color3.fromRGB(9, 12, 11),
	FundoPainel = Color3.fromRGB(15, 20, 18),
	FundoCard = Color3.fromRGB(20, 26, 24),
	FundoCardHover = Color3.fromRGB(28, 36, 33),
	FundoInput = Color3.fromRGB(12, 16, 15),

	-- 30% Ouro Antigo / Latão Escovado
	OuroClaro = Color3.fromRGB(246, 224, 154),
	OuroMedio = Color3.fromRGB(202, 164, 86),
	OuroEscuro = Color3.fromRGB(124, 96, 44),
	OuroLinha = Color3.fromRGB(88, 70, 36),
	OuroTextoSuave = Color3.fromRGB(172, 148, 96),

	-- 10% Esmeralda Catedral (identidade Dia do Juízo)
	EsmeraldaBrilho = Color3.fromRGB(88, 248, 162),
	EsmeraldaVivo = Color3.fromRGB(42, 208, 118),
	EsmeraldaFundo = Color3.fromRGB(19, 86, 52),
	EsmeraldaEscuro = Color3.fromRGB(12, 46, 29),

	-- Semânticas / Raridade / Fechar
	TextoPrincipal = Color3.fromRGB(244, 248, 244),
	TextoSecundario = Color3.fromRGB(182, 194, 186),
	TextoApagado = Color3.fromRGB(112, 124, 118),
	VermelhoFechar = Color3.fromRGB(168, 28, 36),
	RaroAzul = Color3.fromRGB(58, 146, 224),
	EpicoRoxo = Color3.fromRGB(142, 86, 232),
	ComumVerde = Color3.fromRGB(52, 186, 114),
}

Tema.Fontes = {
	Display = Enum.Font.Oswald,
	Titulo = Enum.Font.GothamBlack,
	Subtitulo = Enum.Font.GothamBold,
	Corpo = Enum.Font.GothamMedium,
	Mono = Enum.Font.Code,
}

function Tema.formatarNumero(n: number): string
	local s = tostring(math.floor(n))
	return (s:reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", ""))
end

function Tema.aplicarGradienteOuro(parent: Instance, rotacao: number?)
	local g = Instance.new("UIGradient")
	g.Rotation = rotacao or 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(252, 232, 166)),
		ColorSequenceKeypoint.new(0.48, Color3.fromRGB(208, 168, 86)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(146, 112, 48)),
	})
	g.Parent = parent
	return g
end

function Tema.aplicarGradienteEsmeralda(parent: Instance, rotacao: number?)
	local g = Instance.new("UIGradient")
	g.Rotation = rotacao or 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 134, 82)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(19, 86, 52)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(11, 48, 30)),
	})
	g.Parent = parent
	return g
end

function Tema.aplicarGradienteObsidiana(parent: Instance)
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 30, 27)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 13, 12)),
	})
	g.Parent = parent
	return g
end

-- Pinos quadrados Art Déco nos 4 cantos da moldura (detalhe característico das referências!)
function Tema.adicionarPinosCanto(parent: Frame, cor: Color3?, tamanho: number?)
	local sz = tamanho or 6
	local col = cor or Tema.Cores.EsmeraldaVivo
	local posicoes = {
		{ UDim2.new(0, -1, 0, -1), Vector2.new(0, 0) },
		{ UDim2.new(1, 1, 0, -1), Vector2.new(1, 0) },
		{ UDim2.new(0, -1, 1, 1), Vector2.new(0, 1) },
		{ UDim2.new(1, 1, 1, 1), Vector2.new(1, 1) },
	}
	for _, p in ipairs(posicoes) do
		local pin = Instance.new("Frame")
		pin.Name = "PinoCanto"
		pin.Size = UDim2.fromOffset(sz, sz)
		pin.Position = p[1]
		pin.AnchorPoint = p[2]
		pin.BackgroundColor3 = col
		pin.BorderSizePixel = 0
		pin.ZIndex = parent.ZIndex + 3
		pin.Parent = parent
	end
end

-- Etiqueta de atalho de teclado nítida [M], [T], [P]
function Tema.criarBadgeTecla(parent: Instance, tecla: string, pos: UDim2?, tamanho: number?): Frame
	local sz = tamanho or 22
	local box = Instance.new("Frame")
	box.Name = "Tecla_" .. tecla
	box.Size = UDim2.fromOffset(sz, sz)
	box.Position = pos or UDim2.new(0, -5, 0, -5)
	box.BackgroundColor3 = Tema.Cores.FundoProfundo
	box.BorderSizePixel = 0
	box.ZIndex = 12
	box.Parent = parent

	local st = Instance.new("UIStroke")
	st.Color = Tema.Cores.OuroMedio
	st.Thickness = 1.5
	st.Parent = box

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Text = tecla
	lbl.Font = Tema.Fontes.Titulo
	lbl.TextSize = math.floor(sz * 0.56)
	lbl.TextColor3 = Tema.Cores.OuroClaro
	lbl.ZIndex = 13
	lbl.Parent = box

	return box
end

-- Separador estilizado:  ────────  ◆  TÍTULO  ◆  ────────
function Tema.criarSeparadorLosango(parent: Instance, texto: string, posY: number): Frame
	local row = Instance.new("Frame")
	row.Name = "Sep_" .. texto
	row.Size = UDim2.new(1, 0, 0, 24)
	row.Position = UDim2.new(0, 0, 0, posY)
	row.BackgroundTransparency = 1
	row.Parent = parent

	local lbl = Instance.new("TextLabel")
	lbl.AutomaticSize = Enum.AutomaticSize.X
	lbl.Size = UDim2.new(0, 0, 1, 0)
	lbl.Position = UDim2.fromScale(0.5, 0.5)
	lbl.AnchorPoint = Vector2.new(0.5, 0.5)
	lbl.BackgroundTransparency = 1
	lbl.Text = "   " .. texto .. "   "
	lbl.Font = Tema.Fontes.Display
	lbl.TextSize = 20
	lbl.TextColor3 = Tema.Cores.TextoPrincipal
	lbl.Parent = row

	for _, side in ipairs({ -1, 1 }) do
		local line = Instance.new("Frame")
		line.Size = UDim2.new(0.28, 0, 0, 1)
		line.Position = UDim2.new(0.5 + side * 0.29, 0, 0.5, 0)
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.BackgroundColor3 = Tema.Cores.OuroEscuro
		line.BorderSizePixel = 0
		line.Parent = row

		local dia = Instance.new("Frame")
		dia.Size = UDim2.fromOffset(7, 7)
		dia.Position = UDim2.new(0.5 + side * 0.145, 0, 0.5, 0)
		dia.AnchorPoint = Vector2.new(0.5, 0.5)
		dia.Rotation = 45
		dia.BackgroundColor3 = Tema.Cores.OuroMedio
		dia.BorderSizePixel = 0
		dia.Parent = row
	end

	return row
end

-- Pips segmentados nítidos (usados em Qualidade Gráfica, timer, stats)
function Tema.criarPips(parent: Instance, total: number, ativos: number, corAtiva: Color3?, larguraPip: number?, alturaPip: number?): Frame
	local w = larguraPip or 20
	local h = alturaPip or 7
	local gap = 4
	local holder = Instance.new("Frame")
	holder.Name = "Pips"
	holder.Size = UDim2.fromOffset(total * w + (total - 1) * gap, h)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local corOn = corAtiva or Tema.Cores.OuroClaro
	for i = 1, total do
		local pip = Instance.new("Frame")
		pip.Name = "Pip_" .. i
		pip.Size = UDim2.fromOffset(w, h)
		pip.Position = UDim2.fromOffset((i - 1) * (w + gap), 0)
		pip.BackgroundColor3 = if i <= ativos then corOn else Color3.fromRGB(36, 44, 40)
		pip.BorderSizePixel = 0
		pip.Parent = holder
	end
	return holder
end

-- Ícones vetoriais geométricos feitos à mão (zero emojis!)
function Tema.criarIconeVetorial(parent: Instance, tipo: string, cor: Color3, tamanho: number?): Frame
	local sz = tamanho or 20
	local root = Instance.new("Frame")
	root.Name = "Icone_" .. tipo
	root.Size = UDim2.fromOffset(sz, sz)
	root.Position = UDim2.fromScale(0.5, 0.5)
	root.AnchorPoint = Vector2.new(0.5, 0.5)
	root.BackgroundTransparency = 1
	root.ZIndex = (parent:IsA("GuiObject") and parent.ZIndex or 1) + 1
	root.Parent = parent

	local function box(x: number, y: number, w: number, h: number, rot: number?, corner: number?)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(x, y)
		f.Size = UDim2.fromScale(w, h)
		f.Rotation = rot or 0
		f.BackgroundColor3 = cor
		f.BorderSizePixel = 0
		f.ZIndex = root.ZIndex + 1
		f.Parent = root
		if corner then
			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(corner, 0)
			c.Parent = f
		end
		return f
	end

	if tipo == "Mais" then
		box(0.5, 0.5, 0.68, 0.16)
		box(0.5, 0.5, 0.16, 0.68)
	elseif tipo == "Fechar" then
		box(0.5, 0.5, 0.72, 0.16, 45)
		box(0.5, 0.5, 0.72, 0.16, -45)
	elseif tipo == "Engrenagem" then
		-- Dentes da engrenagem + anel interno vazado
		box(0.5, 0.5, 0.86, 0.22, 0)
		box(0.5, 0.5, 0.86, 0.22, 45)
		box(0.5, 0.5, 0.86, 0.22, 90)
		box(0.5, 0.5, 0.86, 0.22, 135)
		box(0.5, 0.5, 0.62, 0.62, 0, 1)
		local hole = box(0.5, 0.5, 0.30, 0.30, 0, 1)
		hole.BackgroundColor3 = Tema.Cores.FundoProfundo
	elseif tipo == "Ajuda" then
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.Text = "?"
		lbl.Font = Tema.Fontes.Titulo
		lbl.TextSize = math.floor(sz * 0.95)
		lbl.TextColor3 = cor
		lbl.ZIndex = root.ZIndex + 1
		lbl.Parent = root
	elseif tipo == "Jornal" then
		local page = box(0.5, 0.5, 0.78, 0.76)
		page.BackgroundTransparency = 1
		local st = Instance.new("UIStroke")
		st.Color = cor
		st.Thickness = 2
		st.Parent = page
		box(0.38, 0.35, 0.26, 0.22)
		box(0.68, 0.30, 0.22, 0.08)
		box(0.68, 0.42, 0.22, 0.08)
		box(0.50, 0.60, 0.58, 0.08)
		box(0.50, 0.74, 0.58, 0.08)
	elseif tipo == "Jogadores" then
		-- 2 silhuetas estilizadas
		box(0.36, 0.30, 0.26, 0.26, 0, 1)
		box(0.36, 0.68, 0.44, 0.34, 0, 0.2)
		box(0.68, 0.34, 0.22, 0.22, 0, 1)
		box(0.68, 0.68, 0.34, 0.28, 0, 0.2)
	elseif tipo == "Armario" then
		-- Porta de armário Art Déco com 3 frestas e puxador vertical
		local body = box(0.5, 0.5, 0.68, 0.84)
		body.BackgroundTransparency = 1
		local st = Instance.new("UIStroke")
		st.Color = cor
		st.Thickness = 2
		st.Parent = body
		box(0.5, 0.26, 0.42, 0.07)
		box(0.5, 0.38, 0.42, 0.07)
		box(0.5, 0.50, 0.42, 0.07)
		box(0.70, 0.66, 0.09, 0.24)
	elseif tipo == "Bilhete" then
		local t = box(0.5, 0.5, 0.86, 0.56)
		local nL = box(0.08, 0.5, 0.16, 0.24, 0, 1)
		nL.BackgroundColor3 = Tema.Cores.FundoProfundo
		local nR = box(0.92, 0.5, 0.16, 0.24, 0, 1)
		nR.BackgroundColor3 = Tema.Cores.FundoProfundo
		local star = box(0.5, 0.5, 0.22, 0.22, 45)
		star.BackgroundColor3 = Tema.Cores.FundoProfundo
		t.ZIndex = root.ZIndex + 1
		nL.ZIndex = root.ZIndex + 2
		nR.ZIndex = root.ZIndex + 2
		star.ZIndex = root.ZIndex + 2
	elseif tipo == "Cadeado" then
		local arch = box(0.5, 0.34, 0.46, 0.44, 0, 0.5)
		arch.BackgroundTransparency = 1
		local st = Instance.new("UIStroke")
		st.Color = cor
		st.Thickness = 2.5
		st.Parent = arch
		box(0.5, 0.66, 0.64, 0.46)
	elseif tipo == "Losango" then
		box(0.5, 0.5, 0.58, 0.58, 45)
	end

	return root
end

-- Moldura Modal Art Déco Completa (dupla borda dourada, pinos nos cantos, faixa de título sobreposta com sombra seca e botão X)
export type ConfigMoldura = {
	Titulo: string,
	Subtitulo: string?,
	Largura: number,
	Altura: number,
	CorFaixa: Color3?,
	TeclaAtalho: string?,
	AoFechar: () -> (),
}

function Tema.criarMolduraModal(parent: Instance, cfg: ConfigMoldura): (Frame, Frame, Frame)
	-- Fundo escurecido teatral (bloqueia cliques atrás)
	local backdrop = Instance.new("Frame")
	backdrop.Name = "Modal_" .. cfg.Titulo
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(4, 6, 5)
	backdrop.BackgroundTransparency = 0.28
	backdrop.BorderSizePixel = 0
	backdrop.Visible = false
	backdrop.ZIndex = 20
	backdrop.Parent = parent

	-- Botão invisível de fundo para fechar ao clicar fora
	local outsideBtn = Instance.new("TextButton")
	outsideBtn.Size = UDim2.fromScale(1, 1)
	outsideBtn.BackgroundTransparency = 1
	outsideBtn.Text = ""
	outsideBtn.ZIndex = 20
	outsideBtn.Parent = backdrop
	outsideBtn.Activated:Connect(cfg.AoFechar)

	-- Painel externo com borda dourada dupla
	local panel = Instance.new("Frame")
	panel.Name = "PainelPrincipal"
	panel.Size = UDim2.fromOffset(cfg.Largura, cfg.Altura)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.BackgroundColor3 = Tema.Cores.FundoProfundo
	panel.BorderSizePixel = 0
	panel.ZIndex = 22
	panel.Parent = backdrop

	local outerStroke = Instance.new("UIStroke")
	outerStroke.Color = Tema.Cores.OuroMedio
	outerStroke.Thickness = 2
	outerStroke.Parent = panel

	-- Borda interna fina separada por 5px (assinatura Art Déco!)
	local innerFrame = Instance.new("Frame")
	innerFrame.Name = "MolduraInterna"
	innerFrame.Size = UDim2.new(1, -12, 1, -12)
	innerFrame.Position = UDim2.fromOffset(6, 6)
	innerFrame.BackgroundColor3 = Tema.Cores.FundoPainel
	innerFrame.BorderSizePixel = 0
	innerFrame.ZIndex = 23
	innerFrame.Parent = panel
	Tema.aplicarGradienteObsidiana(innerFrame)

	local innerStroke = Instance.new("UIStroke")
	innerStroke.Color = Tema.Cores.OuroLinha
	innerStroke.Thickness = 1
	innerStroke.Parent = innerFrame

	-- Pinos quadrados esmeralda nos 4 cantos
	Tema.adicionarPinosCanto(panel, Tema.Cores.EsmeraldaVivo, 7)

	-- Faixa de título sobreposta na borda superior com sombra seca
	local bannerW = math.clamp(#cfg.Titulo * 19 + 72, 220, 420)
	local bannerShadow = Instance.new("Frame")
	bannerShadow.Size = UDim2.fromOffset(bannerW, 48)
	bannerShadow.Position = UDim2.new(0.5, 4, 0, -18)
	bannerShadow.AnchorPoint = Vector2.new(0.5, 0)
	bannerShadow.BackgroundColor3 = Color3.new(0, 0, 0)
	bannerShadow.BorderSizePixel = 0
	bannerShadow.ZIndex = 28
	bannerShadow.Parent = panel

	local banner = Instance.new("Frame")
	banner.Name = "FaixaTitulo"
	banner.Size = UDim2.fromOffset(bannerW, 48)
	banner.Position = UDim2.new(0.5, 0, 0, -22)
	banner.AnchorPoint = Vector2.new(0.5, 0)
	banner.BackgroundColor3 = cfg.CorFaixa or Tema.Cores.EsmeraldaFundo
	banner.BorderSizePixel = 0
	banner.ZIndex = 29
	banner.Parent = panel
	if not cfg.CorFaixa then
		Tema.aplicarGradienteEsmeralda(banner)
	end

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = Tema.Cores.OuroClaro
	bStroke.Thickness = 2
	bStroke.Parent = banner

	local bTitle = Instance.new("TextLabel")
	bTitle.Size = UDim2.fromScale(1, 1)
	bTitle.BackgroundTransparency = 1
	bTitle.Text = cfg.Titulo
	bTitle.Font = Tema.Fontes.Display
	bTitle.TextSize = 32
	bTitle.TextColor3 = Tema.Cores.TextoPrincipal
	bTitle.ZIndex = 30
	bTitle.Parent = banner

	-- Subtítulo opcional (ex: "ARMÁRIO • 07" ou "LOJA • ABERTA") abaixo da faixa
	if cfg.Subtitulo then
		local subTag = Instance.new("Frame")
		subTag.Size = UDim2.fromOffset(154, 22)
		subTag.Position = UDim2.new(0.5, 0, 0, 25)
		subTag.AnchorPoint = Vector2.new(0.5, 0)
		subTag.BackgroundColor3 = Tema.Cores.FundoProfundo
		subTag.BorderSizePixel = 0
		subTag.ZIndex = 31
		subTag.Parent = panel
		local st = Instance.new("UIStroke")
		st.Color = Tema.Cores.EsmeraldaVivo
		st.Thickness = 1.5
		st.Parent = subTag
		local sl = Instance.new("TextLabel")
		sl.Size = UDim2.fromScale(1, 1)
		sl.BackgroundTransparency = 1
		sl.Text = cfg.Subtitulo
		sl.Font = Tema.Fontes.Titulo
		sl.TextSize = 11
		sl.TextColor3 = Tema.Cores.EsmeraldaBrilho
		sl.ZIndex = 32
		sl.Parent = subTag
	end

	-- Botão X de fechar (canto superior direito, nítido com sombra)
	local closeBtn = Instance.new("TextButton")
	closeBtn.Name = "BotaoFechar"
	closeBtn.Size = UDim2.fromOffset(36, 36)
	closeBtn.Position = UDim2.new(1, -14, 0, 14)
	closeBtn.AnchorPoint = Vector2.new(1, 0)
	closeBtn.BackgroundColor3 = Tema.Cores.VermelhoFechar
	closeBtn.BorderSizePixel = 0
	closeBtn.Text = ""
	closeBtn.ZIndex = 32
	closeBtn.Parent = panel

	local cStroke = Instance.new("UIStroke")
	cStroke.Color = Tema.Cores.OuroClaro
	cStroke.Thickness = 1.5
	cStroke.Parent = closeBtn

	Tema.criarIconeVetorial(closeBtn, "Fechar", Tema.Cores.TextoPrincipal, 16)
	closeBtn.Activated:Connect(cfg.AoFechar)

	if cfg.TeclaAtalho then
		local kb = Tema.criarBadgeTecla(panel, cfg.TeclaAtalho, UDim2.new(1, -60, 0, 14), 36)
		kb.AnchorPoint = Vector2.new(1, 0)
		kb.ZIndex = 32
	end

	-- Área limpa de conteúdo interno
	local content = Instance.new("Frame")
	content.Name = "Conteudo"
	content.Size = UDim2.new(1, -36, 1, -68)
	content.Position = UDim2.fromOffset(18, 50)
	content.BackgroundTransparency = 1
	content.ZIndex = 24
	content.Parent = innerFrame

	return backdrop, panel, content
end

function Tema.adicionarHover(btn: GuiButton, corNormal: Color3, corHover: Color3)
	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = corHover,
		}):Play()
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			BackgroundColor3 = corNormal,
		}):Play()
	end)
end

return Tema
