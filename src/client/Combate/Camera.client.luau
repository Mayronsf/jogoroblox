--!strict
-- Câmera do combate:
--   * com personagem escolhido (treino/partida): terceira pessoa por padrão, com zoom livre
--     (scroll do mouse permite ir para primeira pessoa quando o jogador quiser);
--   * no lobby (sem personagem): terceira pessoa normal do Roblox;
--   * Z (ou o botão TRAVAR no celular, R3 no controle): trava a mira no inimigo mais perto
--     do centro da tela. A câmera passa a seguir o alvo e os golpes vão nele. Z de novo solta.
--   * Alt: solta/prende o cursor quando estiver em primeira pessoa. Com a tela de seleção aberta
--     o cursor fica solto sozinho.

local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Balanceamento = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Balanceamento"))
local HudTemas = require(script.Parent:WaitForChild("HudTemas"))
local Mira = require(script.Parent:WaitForChild("Mira"))

local jogador = Players.LocalPlayer
local camera = workspace.CurrentCamera
local novo = HudTemas.novo

local ALCANCE_TRAVA = 160
local VERMELHO = Color3.fromRGB(255, 70, 60)
local BRANCO = Color3.new(1, 1, 1)

-- Mira no centro ---------------------------------------------------------------------

local tela = novo("ScreenGui", {
	Name = "MiraCentro",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 2,
	Enabled = false,
	Parent = jogador:WaitForChild("PlayerGui"),
})
local centro = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(28, 28),
	BackgroundTransparency = 1,
	Parent = tela,
})
local ponto = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(4, 4),
	BackgroundColor3 = BRANCO,
	BorderSizePixel = 0,
	Parent = centro,
}, { HudTemas.canto(UDim.new(1, 0)), novo("UIStroke", { Thickness = 1, Transparency = 0.4 }) })
local tracos: { Frame } = {}
for i, d in ipairs({ { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } }) do
	local vertical = d[1] == 0
	tracos[i] = novo("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, d[1] * 10, 0.5, d[2] * 10),
		Size = if vertical then UDim2.fromOffset(2, 7) else UDim2.fromOffset(7, 2),
		BackgroundColor3 = BRANCO,
		BorderSizePixel = 0,
		Parent = centro,
	}, { novo("UIStroke", { Thickness = 1, Transparency = 0.5 }) })
end

local function corMira(c: Color3)
	ponto.BackgroundColor3 = c
	for _, t in ipairs(tracos) do
		t.BackgroundColor3 = c
	end
end

-- Combo e guarda --------------------------------------------------------------------------

local LARANJA = Color3.fromRGB(255, 190, 70)
local comboTexto = HudTemas.texto({
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0.5, 60, 0.5, -40),
	Size = UDim2.fromOffset(200, 40),
	Font = Enum.Font.Oswald,
	TextSize = 34,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = LARANJA,
	TextStrokeTransparency = 0.3,
	Visible = false,
	Parent = tela,
})
local comboBonus = HudTemas.texto({
	AnchorPoint = Vector2.new(0, 0),
	Position = UDim2.new(0, 2, 1, -2),
	Size = UDim2.fromOffset(240, 16),
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextColor3 = Color3.new(1, 1, 1),
	TextStrokeTransparency = 0.4,
	Parent = comboTexto,
})
local ultimoCombo = 0

local AZUL_GUARDA = Color3.fromRGB(120, 200, 255)
local guardaFundo = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.5, 34),
	Size = UDim2.fromOffset(120, 6),
	BackgroundColor3 = Color3.fromRGB(20, 30, 45),
	BorderSizePixel = 0,
	Visible = false,
	Parent = tela,
}, { HudTemas.canto(UDim.new(1, 0)) })
local guardaBarra = novo("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = AZUL_GUARDA,
	BorderSizePixel = 0,
	Parent = guardaFundo,
}, { HudTemas.canto(UDim.new(1, 0)) })
HudTemas.texto({
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 1, 2),
	Size = UDim2.fromOffset(120, 14),
	Font = Enum.Font.GothamBold,
	TextSize = 11,
	TextColor3 = AZUL_GUARDA,
	TextStrokeTransparency = 0.4,
	Text = "GUARDA",
	Parent = guardaFundo,
})

local function atualizarComboEGuarda()
	local c = jogador.Character
	if not c then
		return
	end
	-- combo
	local combo = c:GetAttribute("Combo")
	local ate = c:GetAttribute("ComboAte")
	local ativo = typeof(combo) == "number"
		and combo >= 2
		and typeof(ate) == "number"
		and ate > workspace:GetServerTimeNow()
	comboTexto.Visible = ativo
	if ativo then
		local n = combo :: number
		if n ~= ultimoCombo then
			comboTexto.TextSize = 44 -- "pula" a cada acerto
		end
		comboTexto.TextSize += (34 - comboTexto.TextSize) * 0.25
		comboTexto.Text = "COMBO x" .. n
		local C = Balanceamento.COMBO
		local bonus = math.min(C.bonusMax, (n - 1) * C.bonusPorAcerto)
		local total = c:GetAttribute("ComboDano")
		local totalTxt = if typeof(total) == "number" then string.format(" · %d de dano", math.floor(total + 0.5)) else ""
		comboBonus.Text = string.format("+%d%%", math.floor(bonus * 100 + 0.5)) .. totalTxt
		ultimoCombo = n
	else
		ultimoCombo = 0
	end
	-- guarda: aparece bloqueando ou enquanto volta
	local B = Balanceamento.BLOQUEIO
	local g = c:GetAttribute("Guarda")
	local guarda = if typeof(g) == "number" then g else B.guarda
	local bloq = c:GetAttribute("Bloqueando") == true
	guardaFundo.Visible = bloq or guarda < B.guarda
	guardaBarra.Size = UDim2.fromScale(math.clamp(guarda / B.guarda, 0, 1), 1)
	guardaBarra.BackgroundColor3 = if guarda < B.guarda * 0.3 then VERMELHO else AZUL_GUARDA
end

-- Nome do combo de sequência (ex.: "QUEIMA-ROUPA") ---------------------------------------

local TweenService = game:GetService("TweenService")
local Sons = require(game:GetService("ReplicatedStorage"):WaitForChild("Combate"):WaitForChild("Sons"))

local faixa = HudTemas.texto({
	AnchorPoint = Vector2.new(0.5, 0.5),
	-- abaixo da mira: o topo da tela é do relógio da rodada e da faixa da Era
	Position = UDim2.fromScale(0.5, 0.64),
	Size = UDim2.fromOffset(600, 50),
	Font = Enum.Font.Oswald,
	TextSize = 42,
	TextColor3 = LARANJA,
	TextStrokeTransparency = 0.2,
	TextTransparency = 1,
	TextStrokeColor3 = Color3.new(0, 0, 0),
	Parent = jogador:WaitForChild("PlayerGui"):WaitForChild("MiraCentro"),
})
local escalaFaixa = novo("UIScale", { Scale = 1, Parent = faixa })
local sequenciaFaixa = 0

game:GetService("ReplicatedStorage"):WaitForChild("CombateRemotos"):WaitForChild("ComboNome").OnClientEvent:Connect(function(nome: string)
	if typeof(nome) ~= "string" then
		return
	end
	sequenciaFaixa += 1
	local minha = sequenciaFaixa
	faixa.Text = "COMBO · " .. nome
	faixa.TextTransparency = 0
	faixa.TextStrokeTransparency = 0.2
	escalaFaixa.Scale = 1.6
	TweenService:Create(escalaFaixa, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	Sons.tocar("ui_confirmar", nil, 0.8)
	task.delay(1.4, function()
		if minha ~= sequenciaFaixa then
			return
		end
		local info = TweenInfo.new(0.4)
		TweenService:Create(faixa, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end)
end)

-- Marca em cima do alvo travado ---------------------------------------------------------

local marca = novo("BillboardGui", {
	Name = "MarcaTrava",
	Size = UDim2.fromOffset(70, 70),
	AlwaysOnTop = true,
	Enabled = false,
	Parent = jogador:WaitForChild("PlayerGui"),
})
local losango = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(34, 34),
	Rotation = 45,
	BackgroundTransparency = 1,
	Parent = marca,
}, { novo("UIStroke", { Color = VERMELHO, Thickness = 2.5 }) })
local nomeAlvo = HudTemas.texto({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.fromScale(0.5, 0),
	Size = UDim2.fromOffset(160, 16),
	Font = Enum.Font.GothamBold,
	TextSize = 12,
	TextColor3 = VERMELHO,
	TextStrokeTransparency = 0.3,
	Parent = marca,
})
local barraFundo = novo("Frame", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 1, 2),
	Size = UDim2.fromOffset(60, 4),
	BackgroundColor3 = Color3.fromRGB(40, 20, 20),
	BorderSizePixel = 0,
	Parent = marca,
})
local barraVida = novo("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = VERMELHO,
	BorderSizePixel = 0,
	Parent = barraFundo,
})

-- Trava --------------------------------------------------------------------------------

local function escolherAlvo(): Model?
	local melhor: Model? = nil
	local melhorNota = math.huge
	local origem = camera.CFrame.Position
	local v = camera.ViewportSize
	local meio = Vector2.new(v.X / 2, v.Y / 2)
	for _, m in ipairs(Mira.candidatos()) do
		local p = Mira.ponto(m)
		if p and (p - origem).Magnitude <= ALCANCE_TRAVA then
			local tela2d, naTela = camera:WorldToViewportPoint(p)
			if naTela and tela2d.Z > 0 then
				local nota = (Vector2.new(tela2d.X, tela2d.Y) - meio).Magnitude + (p - origem).Magnitude * 0.5
				if nota < melhorNota then
					melhorNota = nota
					melhor = m
				end
			end
		end
	end
	return melhor
end

local function soltar()
	Mira.alvo = nil
	marca.Enabled = false
	marca.Adornee = nil
end

local function travar()
	if Mira.alvo then
		soltar()
		return
	end
	local alvo = escolherAlvo()
	if not alvo then
		return
	end
	Mira.alvo = alvo
	marca.Adornee = alvo:FindFirstChild("HumanoidRootPart") :: BasePart?
	marca.Enabled = true
	local nome = alvo:GetAttribute("PersonagemNome")
	nomeAlvo.Text = string.upper(if typeof(nome) == "string" then nome else alvo.Name)
end

-- Cursor livre ----------------------------------------------------------------------------

local cursorLivre = false

local dica = HudTemas.texto({
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.fromOffset(620, 18),
	Font = Enum.Font.GothamMedium,
	TextSize = 13,
	TextColor3 = Color3.fromRGB(220, 220, 230),
	TextStrokeTransparency = 0.4,
	Text = "SCROLL: 3ª / 1ª pessoa   ·   Z: travar a mira   ·   M2: pesado   ·   F: bloquear",
	Parent = tela,
})

local function menuAberto(): boolean
	return jogador:GetAttribute("MenuAberto") == true
end

local function alternarCursor()
	cursorLivre = not cursorLivre
	dica.Text = if cursorLivre
		then "CURSOR SOLTO · ALT para voltar a mirar"
		else "SCROLL: 3ª / 1ª pessoa   ·   Z: travar a mira   ·   M2: pesado   ·   F: bloquear"
end

UserInputService.InputBegan:Connect(function(input, processado)
	if processado and input.KeyCode ~= Enum.KeyCode.LeftAlt then
		return
	end
	local k = input.KeyCode
	if k == Enum.KeyCode.LeftAlt or k == Enum.KeyCode.RightAlt then
		alternarCursor()
	end
end)

-- Primeira pessoa x terceira pessoa ------------------------------------------------------

local function temPersonagem(): boolean
	local c = jogador.Character
	return c ~= nil and c:GetAttribute("PersonagemId") ~= nil
end

local emCombate = false
local function aplicarModo()
	local combate = temPersonagem()
	if combate == emCombate then
		return
	end
	emCombate = combate
	jogador.CameraMode = Enum.CameraMode.Classic
	jogador.CameraMaxZoomDistance = 28
	if combate then
		-- começa em 3ª pessoa (~12 studs), mas libera o scroll até 0.5 para quem quiser 1ª pessoa
		jogador.CameraMinZoomDistance = 12
		task.delay(0.1, function()
			jogador.CameraMinZoomDistance = 0.5
		end)
		ContextActionService:BindActionAtPriority("TravarMira", function(_, estado)
			if estado == Enum.UserInputState.Begin then
				travar()
			end
			return Enum.ContextActionResult.Sink
		end, true, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Z, Enum.KeyCode.ButtonR3)
		ContextActionService:SetTitle("TravarMira", "TRAVAR")
	else
		soltar()
		cursorLivre = false
		ContextActionService:UnbindAction("TravarMira")
		jogador.CameraMinZoomDistance = 12
		task.delay(0.1, function()
			jogador.CameraMinZoomDistance = 0.5
		end)
	end
	tela.Enabled = combate
end

local conexao: RBXScriptConnection? = nil
local function aoNascer(c: Model?)
	if conexao then
		conexao:Disconnect()
		conexao = nil
	end
	soltar()
	if c then
		conexao = c:GetAttributeChangedSignal("PersonagemId"):Connect(aplicarModo)
	end
	aplicarModo()
end
jogador:GetPropertyChangedSignal("Character"):Connect(function()
	aoNascer(jogador.Character)
end)
aoNascer(jogador.Character)

-- Todo quadro: segue o alvo travado e pinta a mira de vermelho sobre inimigos ------------

local paramsMira = RaycastParams.new()
paramsMira.FilterType = Enum.RaycastFilterType.Exclude

RunService:BindToRenderStep("TravaMira", Enum.RenderPriority.Camera.Value + 1, function()
	if not emCombate then
		return
	end
	-- detecta se o jogador deu scroll até 1ª pessoa: só então esconde cabeça/acessórios localmente
	local euCabeca = jogador.Character
	local headPart = euCabeca and euCabeca:FindFirstChild("Head") :: BasePart?
	local pertoPrimeira = headPart ~= nil and (camera.CFrame.Position - headPart.Position).Magnitude < 2.2
	if euCabeca then
		local modTrans = if pertoPrimeira then 1 else 0
		for _, p in ipairs(euCabeca:GetDescendants()) do
			if p:IsA("BasePart") then
				local n = p.Name
				if n == "Head" or string.sub(n, 1, 5) == "Capuz" or string.sub(n, 1, 4) == "Olho" or string.sub(n, 1, 4) == "Elmo" or string.sub(n, 1, 6) == "Cabelo" or n == "Visor" or string.find(n, "Neon_Head", 1, true) then
					p.LocalTransparencyModifier = modTrans
				end
			end
		end
	end
	-- cursor solto: desfaz a trava do mouse quando estiver em 1ª pessoa
	local livre = cursorLivre or menuAberto()
	if livre and pertoPrimeira then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		UserInputService.MouseIconEnabled = true
	end
	local miraCentral = not livre and (pertoPrimeira or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter)
	centro.Visible = miraCentral
	atualizarComboEGuarda()
	local alvo = Mira.alvo
	if alvo then
		local p = Mira.ponto(alvo)
		local eu = jogador.Character
		local r = eu and eu:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not Mira.vivo(alvo) or not p or not r or (p - r.Position).Magnitude > ALCANCE_TRAVA * 1.2 then
			soltar()
		else
			local pos = camera.CFrame.Position
			-- a câmera do Roblox continua a partir desta direção, então não pula ao soltar
			camera.CFrame = camera.CFrame:Lerp(CFrame.lookAt(pos, p), 0.3)
			local h = alvo:FindFirstChildOfClass("Humanoid")
			if h and h.MaxHealth > 0 then
				barraVida.Size = UDim2.fromScale(math.clamp(h.Health / h.MaxHealth, 0, 1), 1)
			end
			losango.Rotation = 45 + math.sin(os.clock() * 4) * 8
			corMira(VERMELHO)
			return
		end
	end
	-- sem trava: mira vermelha quando o centro da tela está em cima de um inimigo
	local eu = jogador.Character
	paramsMira.FilterDescendantsInstances = if eu then { eu } else {}
	local raio = camera:ViewportPointToRay(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
	local bate = workspace:Raycast(raio.Origin, raio.Direction * 300, paramsMira)
	local emInimigo = false
	if bate then
		local atual: Instance? = bate.Instance
		while atual and atual ~= workspace do
			if atual:IsA("Model") and atual:FindFirstChildOfClass("Humanoid") then
				emInimigo = Mira.inimigo(atual)
				break
			end
			atual = atual.Parent
		end
	end
	corMira(if emInimigo then VERMELHO else BRANCO)
end)
