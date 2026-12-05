--!strict
-- Telas principais integradas ao elenco real do Ryan (29 personagens + Vitrine 3D + Emotes + Poses + Desbloqueio):
-- 1. Armário / Minha Coleção [M] (grade rolável 4 colunas, vitrine 3D, abas VISUAIS / EMOTES / POSES)
-- 2. Loja & Bilheteira [T] (ingresso perfurado, abas COSMÉTICOS / HERÓIS / EMOTES & POSES, Bilhetes + Robux)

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

-- Encaixa o modelo 3D real da pasta ReplicatedStorage.Vitrine (do Ryan) num ViewportFrame se existir!
local function tentarModelo3D(parent: Instance, personagemId: string, rosto: boolean): boolean
	local vitrine = ReplicatedStorage:FindFirstChild("Vitrine")
	local modelo = vitrine and vitrine:FindFirstChild(personagemId)
	if not modelo or not modelo:IsA("Model") then
		return false
	end
	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.fromScale(1, 1)
	vp.BackgroundTransparency = 1
	vp.Ambient = Color3.fromRGB(205, 200, 195)
	vp.LightColor = Color3.fromRGB(255, 240, 215)
	vp.LightDirection = Vector3.new(-0.5, -1, 0.5)
	vp.ZIndex = 4
	vp.Parent = parent

	local copia = modelo:Clone()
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
	return true
end

-- Retrato híbrido: usa o modelo 3D real do Ryan quando disponível, ou silhueta Art Déco estilizada como fallback!
local function criarRetratoPersonagem(parent: Instance, corFundo: Color3, corAcento: Color3, sigla: string, grande: boolean?, personagemId: string?)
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

	local tem3D = if personagemId then tentarModelo3D(bg, personagemId, not grande) else false

	if not tem3D then
		local scale = if grande then 0.82 else 0.72
		local hero = Instance.new("Frame")
		hero.Size = UDim2.fromScale(0.62 * scale, 0.72 * scale)
		hero.Position = UDim2.fromScale(0.5, if grande then 0.43 else 0.52)
		hero.AnchorPoint = Vector2.new(0.5, 0.5)
		hero.BackgroundTransparency = 1
		hero.Parent = bg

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

		local visor = Instance.new("Frame")
		visor.Size = UDim2.fromScale(0.68, 0.22)
		visor.Position = UDim2.fromScale(0.5, 0.48)
		visor.AnchorPoint = Vector2.new(0.5, 0.5)
		visor.BackgroundColor3 = corAcento
		visor.BorderSizePixel = 0
		visor.Parent = head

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

		local core = Instance.new("Frame")
		core.Size = UDim2.fromOffset(if grande then 24 else 12, if grande then 24 else 12)
		core.Position = UDim2.fromScale(0.5, 0.36)
		core.AnchorPoint = Vector2.new(0.5, 0.5)
		core.Rotation = 45
		core.BackgroundColor3 = corAcento
		core.BorderSizePixel = 0
		core.Parent = torso
	end

	-- Se a pasta Vitrine 3D chegar depois de construir o Armário, atualiza o retrato automaticamente!
	if personagemId and not tem3D then
		task.spawn(function()
			local vit = ReplicatedStorage:WaitForChild("Vitrine", 20)
			if not vit then return end
			local function atualizarSeChegou()
				if not bg.Parent then return end
				if vit:FindFirstChild(personagemId) and not bg:FindFirstChildOfClass("ViewportFrame") then
					for _, ch in ipairs(bg:GetChildren()) do
						if ch:IsA("Frame") and ch.BackgroundTransparency == 1 and ch.AnchorPoint == Vector2.new(0.5, 0.5) and ch.Rotation == 0 then
							ch:Destroy()
						end
					end
					tentarModelo3D(bg, personagemId, not grande)
				end
			end
			atualizarSeChegou()
			vit.ChildAdded:Connect(function(c)
				if c.Name == personagemId then
					atualizarSeChegou()
				end
			end)
		end)
	end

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

local function personagemDesbloqueado(player: Player, char: Dados.PersonagemInfo): boolean
	if not char.BloqueadoPadrao then
		return true
	end
	return player:GetAttribute("Possui_heroi_" .. char.Id) == true
end

-- =====================================================================
-- 1. MINHA COLEÇÃO / ARMÁRIO [M] (29 personagens reais + Visuais / Emotes / Poses!)
-- =====================================================================
function PaineisColecaoLoja.criarArmario(parent: Instance, aoFechar: () -> (), abrirLoja: () -> ()): Frame
	local backdrop, panel, content = Tema.criarMolduraModal(parent, {
		Titulo = "MINHA COLEÇÃO",
		Subtitulo = "ARMÁRIO • 07",
		Largura = 920,
		Altura = 540,
		AoFechar = aoFechar,
	})

	local player = Players.LocalPlayer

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
	prLbl.Text = "ELENCO LIBERADO"
	prLbl.Font = Tema.Fontes.Titulo
	prLbl.TextSize = 9
	prLbl.TextColor3 = Tema.Cores.OuroTextoSuave
	prLbl.TextXAlignment = Enum.TextXAlignment.Left
	prLbl.ZIndex = 27
	prLbl.Parent = progBox

	local prTrack = Instance.new("Frame")
	prTrack.Size = UDim2.fromOffset(120, 7)
	prTrack.Position = UDim2.fromOffset(7, 22)
	prTrack.BackgroundColor3 = Color3.fromRGB(30, 38, 34)
	prTrack.BorderSizePixel = 0
	prTrack.ZIndex = 27
	prTrack.Parent = progBox
	local prFill = Instance.new("Frame")
	prFill.Size = UDim2.fromScale(0.79, 1)
	prFill.BackgroundColor3 = Tema.Cores.EsmeraldaVivo
	prFill.BorderSizePixel = 0
	prFill.ZIndex = 28
	prFill.Parent = prTrack

	local prCount = Instance.new("TextLabel")
	prCount.Size = UDim2.fromOffset(58, 18)
	prCount.Position = UDim2.new(1, -6, 0, 15)
	prCount.AnchorPoint = Vector2.new(1, 0)
	prCount.BackgroundTransparency = 1
	prCount.Text = "23/29"
	prCount.Font = Tema.Fontes.Titulo
	prCount.TextSize = 13
	prCount.TextColor3 = Tema.Cores.TextoPrincipal
	prCount.TextXAlignment = Enum.TextXAlignment.Right
	prCount.ZIndex = 27
	prCount.Parent = progBox

	local leftCol = Instance.new("Frame")
	leftCol.Size = UDim2.new(0.495, 0, 1, -8)
	leftCol.Position = UDim2.fromOffset(0, 8)
	leftCol.BackgroundTransparency = 1
	leftCol.Parent = content

	local leftTitle = Instance.new("TextLabel")
	leftTitle.Size = UDim2.new(1, 0, 0, 20)
	leftTitle.BackgroundTransparency = 1
	leftTitle.Text = string.format("PERSONAGENS (%d NO ELENCO)", #Dados.Personagens)
	leftTitle.Font = Tema.Fontes.Display
	leftTitle.TextSize = 17
	leftTitle.TextColor3 = Tema.Cores.OuroTextoSuave
	leftTitle.Parent = leftCol

	-- Grade rolável 4 colunas para comportar todos os 29 personagens do Ryan sem cortes!
	local gridHost = Instance.new("ScrollingFrame")
	gridHost.Size = UDim2.new(1, 0, 0, 348)
	gridHost.Position = UDim2.fromOffset(0, 24)
	gridHost.BackgroundTransparency = 1
	gridHost.BorderSizePixel = 0
	gridHost.ScrollBarThickness = 4
	gridHost.ScrollBarImageColor3 = Tema.Cores.OuroMedio
	gridHost.AutomaticCanvasSize = Enum.AutomaticSize.Y
	gridHost.CanvasSize = UDim2.new(0, 0, 0, 0)
	gridHost.Parent = leftCol

	local gPad = Instance.new("UIPadding")
	gPad.PaddingTop = UDim.new(0, 3)
	gPad.PaddingBottom = UDim.new(0, 8)
	gPad.PaddingLeft = UDim.new(0, 2)
	gPad.PaddingRight = UDim.new(0, 8)
	gPad.Parent = gridHost

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(96, 152)
	grid.CellPadding = UDim2.fromOffset(8, 10)
	grid.FillDirectionMaxCells = 4
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = gridHost

	-- Abas inferiores interativas: EMOTES | POSES | VISUAIS
	local catBar = Instance.new("Frame")
	catBar.Size = UDim2.new(1, 0, 0, 56)
	catBar.Position = UDim2.new(0, 0, 1, -56)
	catBar.BackgroundTransparency = 1
	catBar.Parent = leftCol

	local vDiv = Instance.new("Frame")
	vDiv.Size = UDim2.new(0, 1, 1, -24)
	vDiv.Position = UDim2.new(0.508, 0, 0, 16)
	vDiv.BackgroundColor3 = Tema.Cores.OuroLinha
	vDiv.BorderSizePixel = 0
	vDiv.Parent = content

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
	stageName.Text = "SOBERANO DE FERRO"
	stageName.Font = Tema.Fontes.Display
	stageName.TextSize = 32
	stageName.TextColor3 = Tema.Cores.TextoPrincipal
	stageName.ZIndex = 6
	stageName.Parent = stage

	local stageSub = Instance.new("TextLabel")
	stageSub.Size = UDim2.new(1, -20, 0, 18)
	stageSub.Position = UDim2.new(0, 10, 1, -24)
	stageSub.BackgroundTransparency = 1
	stageSub.Text = "Visual equipado • Clássico"
	stageSub.Font = Tema.Fontes.Subtitulo
	stageSub.TextSize = 12
	stageSub.TextColor3 = Tema.Cores.EsmeraldaBrilho
	stageSub.ZIndex = 6
	stageSub.Parent = stage

	local stripHeader = Instance.new("TextLabel")
	stripHeader.Size = UDim2.new(1, 0, 0, 20)
	stripHeader.Position = UDim2.fromOffset(0, 298)
	stripHeader.BackgroundTransparency = 1
	stripHeader.Text = "VISUAIS DISPONÍVEIS"
	stripHeader.Font = Tema.Fontes.Display
	stripHeader.TextSize = 16
	stripHeader.TextColor3 = Tema.Cores.OuroTextoSuave
	stripHeader.Parent = rightCol

	local stripBox = Instance.new("ScrollingFrame")
	stripBox.Size = UDim2.new(1, 0, 0, 118)
	stripBox.Position = UDim2.fromOffset(0, 322)
	stripBox.BackgroundColor3 = Tema.Cores.FundoProfundo
	stripBox.BorderSizePixel = 0
	stripBox.ScrollBarThickness = 4
	stripBox.ScrollBarImageColor3 = Tema.Cores.OuroMedio
	stripBox.ScrollingDirection = Enum.ScrollingDirection.X
	stripBox.AutomaticCanvasSize = Enum.AutomaticSize.X
	stripBox.CanvasSize = UDim2.new(0, 0, 0, 0)
	stripBox.Parent = rightCol
	local skBSt = Instance.new("UIStroke")
	skBSt.Color = Tema.Cores.OuroLinha
	skBSt.Thickness = 1
	skBSt.Parent = stripBox

	local abaDireita: "Visuais" | "Emotes" | "Poses" = "Visuais"
	local charAtual: Dados.PersonagemInfo = Dados.Personagens[1]
	local equipadaPorChar: { [string]: string } = {}
	local emoteEquipado = Dados.Emotes[1].Id
	local poseEquipada = Dados.Poses[1].Id
	local charCards: { [string]: { st: UIStroke, lockOverlay: Frame } } = {}
	local catRefs: { [string]: { btn: TextButton, st: UIStroke, lbl: TextLabel, sub: TextLabel } } = {}

	local function atualizarProgresso()
		local liberados = 0
		for _, ch in ipairs(Dados.Personagens) do
			local ok = personagemDesbloqueado(player, ch)
			if ok then liberados += 1 end
			local ref = charCards[ch.Id]
			if ref then
				ref.lockOverlay.Visible = not ok
			end
		end
		prCount.Text = string.format("%d/%d", liberados, #Dados.Personagens)
		prFill.Size = UDim2.fromScale(liberados / math.max(1, #Dados.Personagens), 1)
	end

	local function renderFaixaInferior()
		for _, c in ipairs(stripBox:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end

		for id, ref in pairs(catRefs) do
			local on = (id == abaDireita)
			ref.btn.BackgroundColor3 = if on then Color3.fromRGB(24, 38, 28) else Tema.Cores.FundoProfundo
			ref.st.Color = if on then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
			ref.st.Thickness = if on then 1.8 else 1
			ref.lbl.TextColor3 = if on then Tema.Cores.OuroClaro else Tema.Cores.TextoSecundario
		end

		local cardW = 128
		if abaDireita == "Visuais" then
			stripHeader.Text = "VISUAIS • " .. charAtual.Nome
			local eqId = equipadaPorChar[charAtual.Id] or charAtual.Skins[1].Id
			for sIdx, sk in ipairs(charAtual.Skins) do
				local liberada = sk.Desbloqueada or player:GetAttribute("Possui_" .. sk.Id) == true
				local isEq = (sk.Id == eqId)
				local btn = Instance.new("TextButton")
				btn.Size = UDim2.fromOffset(cardW, 96)
				btn.Position = UDim2.fromOffset(10 + (sIdx - 1) * (cardW + 10), 11)
				btn.BackgroundColor3 = if isEq then Color3.fromRGB(16, 40, 28) else Tema.Cores.FundoCard
				btn.BorderSizePixel = 0
				btn.Text = ""
				btn.Parent = stripBox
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

				if not liberada then
					local lh = Instance.new("Frame")
					lh.Size = UDim2.fromOffset(20, 20)
					lh.Position = UDim2.new(1, -26, 0, 6)
					lh.BackgroundTransparency = 1
					lh.Parent = btn
					Tema.criarIconeVetorial(lh, "Cadeado", Tema.Cores.OuroTextoSuave, 16)
				end

				local nm = Instance.new("TextLabel")
				nm.Size = UDim2.new(1, -10, 0, 24)
				nm.Position = UDim2.fromOffset(5, 44)
				nm.BackgroundTransparency = 1
				nm.Text = sk.Nome
				nm.Font = Tema.Fontes.Display
				nm.TextSize = 15
				nm.TextTruncate = Enum.TextTruncate.AtEnd
				nm.TextColor3 = Tema.Cores.TextoPrincipal
				nm.Parent = btn

				local stLbl = Instance.new("TextLabel")
				stLbl.Size = UDim2.new(1, -10, 0, 16)
				stLbl.Position = UDim2.fromOffset(5, 72)
				stLbl.BackgroundTransparency = 1
				stLbl.Text = if isEq then "EQUIPADO" elseif liberada then "EQUIPAR" else "VER NA LOJA"
				stLbl.Font = Tema.Fontes.Titulo
				stLbl.TextSize = 10
				stLbl.TextColor3 = if isEq then Tema.Cores.EsmeraldaBrilho else Tema.Cores.OuroMedio
				stLbl.Parent = btn

				btn.Activated:Connect(function()
					if liberada then
						equipadaPorChar[charAtual.Id] = sk.Id
						stageSub.Text = "Visual equipado • " .. sk.Nome
						local est = ReplicatedStorage:FindFirstChild("LobbyEstado")
						local evEq = est and est:FindFirstChild("EquiparCosmetico")
						if evEq and evEq:IsA("RemoteEvent") then
							evEq:FireServer("skin", charAtual.Id, sk.Id)
						end
						renderFaixaInferior()
					else
						abrirLoja()
					end
				end)
			end
		else
			local lista = if abaDireita == "Emotes" then Dados.Emotes else Dados.Poses
			stripHeader.Text = if abaDireita == "Emotes" then "EMOTES DE LOBBY" else "POSES DE VITÓRIA"
			local eqAtual = if abaDireita == "Emotes" then emoteEquipado else poseEquipada
			for i, item in ipairs(lista) do
				local liberado = item.Desbloqueado or player:GetAttribute("Possui_" .. item.Id) == true
				local isEq = (item.Id == eqAtual)
				local btn = Instance.new("TextButton")
				btn.Size = UDim2.fromOffset(142, 96)
				btn.Position = UDim2.fromOffset(10 + (i - 1) * 152, 11)
				btn.BackgroundColor3 = if isEq then Color3.fromRGB(16, 40, 28) else Tema.Cores.FundoCard
				btn.BorderSizePixel = 0
				btn.Text = ""
				btn.Parent = stripBox
				local st = Instance.new("UIStroke")
				st.Color = if isEq then Tema.Cores.EsmeraldaBrilho else Tema.Cores.OuroLinha
				st.Thickness = if isEq then 2 else 1
				st.Parent = btn

				local rar = Instance.new("TextLabel")
				rar.Size = UDim2.fromOffset(64, 18)
				rar.Position = UDim2.fromOffset(6, 6)
				rar.BackgroundColor3 = corRaridade(item.Raridade)
				rar.Text = item.Raridade
				rar.Font = Tema.Fontes.Titulo
				rar.TextSize = 10
				rar.TextColor3 = Tema.Cores.TextoPrincipal
				rar.Parent = btn

				local nm = Instance.new("TextLabel")
				nm.Size = UDim2.new(1, -10, 0, 32)
				nm.Position = UDim2.fromOffset(5, 34)
				nm.BackgroundTransparency = 1
				nm.TextWrapped = true
				nm.Text = item.Nome
				nm.Font = Tema.Fontes.Display
				nm.TextSize = 15
				nm.TextColor3 = Tema.Cores.TextoPrincipal
				nm.Parent = btn

				local precoTxt = if isEq then "EQUIPADO"
					elseif liberado then "CLIQUE P/ EQUIPAR"
					elseif item.SoRobux > 0 then "EXCLUSIVO R$ " .. tostring(item.SoRobux)
					else Tema.formatarNumero(item.PrecoBilhetes) .. " BILHETES"

				local stLbl = Instance.new("TextLabel")
				stLbl.Size = UDim2.new(1, -10, 0, 16)
				stLbl.Position = UDim2.fromOffset(5, 74)
				stLbl.BackgroundTransparency = 1
				stLbl.Text = precoTxt
				stLbl.Font = Tema.Fontes.Titulo
				stLbl.TextSize = 9
				stLbl.TextColor3 = if isEq then Tema.Cores.EsmeraldaBrilho elseif item.SoRobux > 0 then Tema.Cores.OuroClaro else Tema.Cores.OuroMedio
				stLbl.Parent = btn

				btn.Activated:Connect(function()
					if liberado then
						local est = ReplicatedStorage:FindFirstChild("LobbyEstado")
						if abaDireita == "Emotes" then
							emoteEquipado = item.Id
							local evEm = est and est:FindFirstChild("UsarEmote")
							if evEm and evEm:IsA("RemoteEvent") then
								evEm:FireServer(item.Id)
							end
						else
							poseEquipada = item.Id
							local evEq = est and est:FindFirstChild("EquiparCosmetico")
							if evEq and evEq:IsA("RemoteEvent") then
								evEq:FireServer("pose", "", item.Id)
							end
						end
						player:SetAttribute("Equipado_" .. abaDireita, item.Id)
						renderFaixaInferior()
					else
						abrirLoja()
					end
				end)
			end
		end
	end

	for i, c in ipairs({
		{ Id = "Emotes", Nome = "EMOTES", Sub = "GESTOS & AURAS" },
		{ Id = "Poses", Nome = "POSES", Sub = "VITÓRIA & ELENCO" },
		{ Id = "Visuais", Nome = "VISUAIS", Sub = "SKINS & CORES" },
	}) do
		local cb = Instance.new("TextButton")
		cb.Size = UDim2.fromOffset(136, 52)
		cb.Position = UDim2.fromOffset((i - 1) * 145, 0)
		cb.BackgroundColor3 = Tema.Cores.FundoProfundo
		cb.BorderSizePixel = 0
		cb.Text = ""
		cb.Parent = catBar
		local cs = Instance.new("UIStroke")
		cs.Color = Tema.Cores.OuroLinha
		cs.Thickness = 1
		cs.Parent = cb

		local ct = Instance.new("TextLabel")
		ct.Size = UDim2.new(1, 0, 0, 24)
		ct.Position = UDim2.fromOffset(0, 8)
		ct.BackgroundTransparency = 1
		ct.Text = c.Nome
		ct.Font = Tema.Fontes.Display
		ct.TextSize = 20
		ct.TextColor3 = Tema.Cores.TextoSecundario
		ct.Parent = cb

		local csub = Instance.new("TextLabel")
		csub.Size = UDim2.new(1, 0, 0, 14)
		csub.Position = UDim2.fromOffset(0, 32)
		csub.BackgroundTransparency = 1
		csub.Text = c.Sub
		csub.Font = Tema.Fontes.Titulo
		csub.TextSize = 9
		csub.TextColor3 = Tema.Cores.OuroTextoSuave
		csub.Parent = cb

		catRefs[c.Id] = { btn = cb, st = cs, lbl = ct, sub = csub }
		cb.Activated:Connect(function()
			abaDireita = c.Id :: any
			renderFaixaInferior()
		end)
	end

	local function selecionarPersonagem(char: Dados.PersonagemInfo)
		charAtual = char
		for id, ref in pairs(charCards) do
			local on = (id == char.Id)
			ref.st.Color = if on then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
			ref.st.Thickness = if on then 2.5 else 1.2
		end

		for _, c in ipairs(stageArt:GetChildren()) do c:Destroy() end
		criarRetratoPersonagem(stageArt, char.CorFundo, char.CorAcento, char.Funcao .. "  •  HP " .. tostring(char.Vida), true, char.Id)
		stageName.Text = char.Nome

		if not personagemDesbloqueado(player, char) then
			stageSub.Text = "BLOQUEADO • Libere por " .. Tema.formatarNumero(char.PrecoBilhetes) .. " Bilhetes na Loja [T]"
			stageSub.TextColor3 = Tema.Cores.OuroClaro
		else
			local eqId = equipadaPorChar[char.Id] or char.Skins[1].Id
			local nomeEq = char.Skins[1].Nome
			for _, sk in ipairs(char.Skins) do
				if sk.Id == eqId then nomeEq = sk.Nome end
			end
			stageSub.Text = "Visual equipado • " .. nomeEq
			stageSub.TextColor3 = Tema.Cores.EsmeraldaBrilho
		end

		renderFaixaInferior()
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
		artBox.Size = UDim2.new(1, -8, 0, 96)
		artBox.Position = UDim2.fromOffset(4, 4)
		artBox.BorderSizePixel = 0
		artBox.Parent = card
		criarRetratoPersonagem(artBox, char.CorFundo, char.CorAcento, char.Funcao, false, char.Id)

		if char.EhTirano then
			local youTag = Instance.new("TextLabel")
			youTag.Size = UDim2.fromOffset(46, 15)
			youTag.Position = UDim2.new(1, -3, 0, 3)
			youTag.AnchorPoint = Vector2.new(1, 0)
			youTag.BackgroundColor3 = Tema.Cores.OuroMedio
			youTag.Text = "TIRANO"
			youTag.Font = Tema.Fontes.Titulo
			youTag.TextSize = 8
			youTag.TextColor3 = Tema.Cores.FundoProfundo
			youTag.ZIndex = 6
			youTag.Parent = artBox
		end

		-- Sobreposição de cadeado para personagens ainda bloqueados
		local lockOverlay = Instance.new("Frame")
		lockOverlay.Size = UDim2.fromScale(1, 1)
		lockOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
		lockOverlay.BackgroundTransparency = 0.45
		lockOverlay.BorderSizePixel = 0
		lockOverlay.Visible = not personagemDesbloqueado(player, char)
		lockOverlay.ZIndex = 7
		lockOverlay.Parent = artBox
		Tema.criarIconeVetorial(lockOverlay, "Cadeado", Tema.Cores.OuroClaro, 22)

		local nm = Instance.new("TextLabel")
		nm.Size = UDim2.new(1, -8, 0, 24)
		nm.Position = UDim2.fromOffset(4, 104)
		nm.BackgroundTransparency = 1
		nm.Text = char.Nome
		nm.Font = Tema.Fontes.Display
		nm.TextSize = 13
		nm.TextTruncate = Enum.TextTruncate.AtEnd
		nm.TextColor3 = Tema.Cores.TextoPrincipal
		nm.Parent = card

		local skLbl = Instance.new("TextLabel")
		skLbl.Size = UDim2.new(1, -8, 0, 14)
		skLbl.Position = UDim2.fromOffset(4, 130)
		skLbl.BackgroundTransparency = 1
		skLbl.Text = char.Funcao
		skLbl.Font = Tema.Fontes.Titulo
		skLbl.TextSize = 9
		skLbl.TextColor3 = char.CorAcento
		skLbl.Parent = card

		charCards[char.Id] = { st = st, lockOverlay = lockOverlay }
		card.Activated:Connect(function() selecionarPersonagem(char) end)
	end

	atualizarProgresso()
	selecionarPersonagem(Dados.Personagens[1])
	return backdrop
end

-- =====================================================================
-- 2. LOJA & BILHETEIRA [T] (3 Abas: COSMÉTICOS | HERÓIS | EMOTES & POSES)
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
	rTop.Text = "ROTAÇÃO DO BASTIÃO"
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

	-- 3 Abas centrais: COSMÉTICOS | HERÓIS | EMOTES & POSES
	local abasCfg = {
		{ Id = "Cosmeticos", Nome = "COSMÉTICOS", X = -224, W = 136 },
		{ Id = "Herois", Nome = "HERÓIS", X = -78, W = 128 },
		{ Id = "EmotesPoses", Nome = "EMOTES & POSES", X = 60, W = 160 },
	}
	local abaBtns: { [string]: { btn: TextButton, st: UIStroke } } = {}
	local itemsHost = Instance.new("Frame")
	itemsHost.Size = UDim2.new(0, 672, 1, -68)
	itemsHost.Position = UDim2.fromOffset(0, 64)
	itemsHost.BackgroundTransparency = 1
	itemsHost.Parent = content

	local comprados: { [string]: boolean } = {}

	local function renderCatalogo(aba: string)
		for _, c in ipairs(itemsHost:GetChildren()) do c:Destroy() end
		for id, ref in pairs(abaBtns) do
			local on = (id == aba)
			ref.btn.BackgroundColor3 = if on then Tema.Cores.EsmeraldaFundo else Tema.Cores.FundoCard
			ref.st.Color = if on then Tema.Cores.OuroClaro else Tema.Cores.OuroLinha
			ref.btn.TextColor3 = if on then Tema.Cores.TextoPrincipal else Tema.Cores.TextoSecundario
		end

		local lista = if aba == "Cosmeticos" then Dados.ItensLoja.Cosmeticos
			elseif aba == "Herois" then Dados.ItensLoja.Herois
			else Dados.ItensLoja.EmotesPoses

		for i, item in ipairs(lista) do
			local card = Instance.new("Frame")
			card.Size = UDim2.fromOffset(214, 386)
			card.Position = UDim2.fromOffset((i - 1) * 224, 0)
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
			criarRetratoPersonagem(art, item.CorFundo, item.CorAcento, "", true, (item :: any).PersonagemId)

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
			nome.TextSize = 23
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

			local jaTem = comprados[item.Id] == true or player:GetAttribute("Possui_" .. item.Id) == true
			local soRobux = (item.SoRobux or 0) > 0
			local buyBtn = Instance.new("TextButton")
			buyBtn.Size = UDim2.new(1, -16, 0, 72)
			buyBtn.Position = UDim2.new(0, 8, 1, -80)
			buyBtn.BackgroundColor3 = if jaTem then Tema.Cores.EsmeraldaEscuro elseif soRobux then Color3.fromRGB(36, 28, 14) else Tema.Cores.FundoCard
			buyBtn.BorderSizePixel = 0
			buyBtn.Text = ""
			buyBtn.Parent = card
			local bs = Instance.new("UIStroke")
			bs.Color = if jaTem then Tema.Cores.EsmeraldaBrilho elseif soRobux then Tema.Cores.OuroClaro else Tema.Cores.OuroMedio
			bs.Thickness = 1.5
			bs.Parent = buyBtn

			local priceLbl = Instance.new("TextLabel")
			priceLbl.Size = UDim2.new(1, 0, 0, 34)
			priceLbl.Position = UDim2.fromOffset(0, 10)
			priceLbl.BackgroundTransparency = 1
			priceLbl.Text = if jaTem then "ADQUIRIDO" elseif soRobux then "R$ " .. tostring(item.SoRobux) else Tema.formatarNumero(item.Preco)
			priceLbl.Font = Tema.Fontes.Display
			priceLbl.TextSize = 28
			priceLbl.TextColor3 = if jaTem then Tema.Cores.EsmeraldaBrilho else Tema.Cores.OuroClaro
			priceLbl.Parent = buyBtn

			local hintLbl = Instance.new("TextLabel")
			hintLbl.Size = UDim2.new(1, 0, 0, 16)
			hintLbl.Position = UDim2.fromOffset(0, 48)
			hintLbl.BackgroundTransparency = 1
			hintLbl.Text = if jaTem then "LIBERADO NO ARMÁRIO" elseif soRobux then "EXCLUSIVO ROBUX (DEV PRODUCT)" else "CLIQUE PARA RESGATAR"
			hintLbl.Font = Tema.Fontes.Titulo
			hintLbl.TextSize = 9
			hintLbl.TextColor3 = Tema.Cores.OuroTextoSuave
			hintLbl.Parent = buyBtn

			buyBtn.Activated:Connect(function()
				if jaTem then return end
				if soRobux then
					hintLbl.Text = "PRODUTO ROBUX EM CONFIGURAÇÃO"
					hintLbl.TextColor3 = Tema.Cores.OuroClaro
					return
				end
				local saldo = (player:GetAttribute("Bilhetes") :: number?) or 0
				if saldo >= item.Preco then
					comprados[item.Id] = true
					local estado = ReplicatedStorage:FindFirstChild("LobbyEstado")
					local ev = estado and estado:FindFirstChild("ComprarItem")
					if ev and ev:IsA("RemoteEvent") then
						ev:FireServer(item.Id)
					else
						player:SetAttribute("Bilhetes", saldo - item.Preco)
						player:SetAttribute("Possui_" .. item.Id, true)
					end
					renderCatalogo(aba)
				else
					hintLbl.Text = "BILHETES INSUFICIENTES"
					hintLbl.TextColor3 = Tema.Cores.VermelhoFechar
				end
			end)
		end
	end

	for _, ac in ipairs(abasCfg) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.fromOffset(ac.W, 34)
		b.Position = UDim2.new(0.5, ac.X, 0, 16)
		b.BackgroundColor3 = Tema.Cores.FundoCard
		b.BorderSizePixel = 0
		b.Text = ac.Nome
		b.Font = Tema.Fontes.Display
		b.TextSize = 19
		b.TextColor3 = Tema.Cores.TextoSecundario
		b.Parent = content
		local st = Instance.new("UIStroke")
		st.Color = Tema.Cores.OuroLinha
		st.Thickness = 1
		st.Parent = b
		abaBtns[ac.Id] = { btn = b, st = st }
		b.Activated:Connect(function() renderCatalogo(ac.Id) end)
	end

	-- Bilheteira (adiantar com Robux!)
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
	boSub.Text = "ADIANTE COM BILHETES"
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

	renderCatalogo("Cosmeticos")
	return backdrop, atualizarSaldo
end

return PaineisColecaoLoja
