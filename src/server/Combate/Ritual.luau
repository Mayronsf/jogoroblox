--!strict
-- Vitória do Soberano de Ferro: Ritual Arcano + Coroação.
--   1. Depois de roubar o Cronomante (atributo FeiticeiroSupremo), 3 altares surgem em volta.
--   2. Ritual: ficar perto de cada altar por 8 s. Levar 80 de dano nesse tempo zera o altar.
--   3. Coroação: um trono surge no meio dos altares. 10 s sentado nele; cada herói perto
--      pausa a contagem. Concluiu: ReplicatedStorage.CoroacaoConcluida = true (a Partida
--      encerra com vitória do Tirano).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Alvos = require(script.Parent.Alvos)
local Efeitos = require(script.Parent.Efeitos)
local Balanceamento = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Balanceamento"))
local Sons = require(ReplicatedStorage:WaitForChild("Combate"):WaitForChild("Sons"))

local Ritual = {}

local VERDE = Color3.fromRGB(58, 238, 142)
local FERRO = Color3.fromRGB(45, 50, 48)

type Altar = { parte: BasePart, texto: TextLabel, progresso: number, feito: boolean }
type Estado = {
	etapa: string, -- "ritual" | "coroacao" | "feito"
	altares: { Altar },
	centro: Vector3,
	trono: Model?,
	textoTrono: TextLabel?,
	coroacao: number,
	danoNoAltar: number,
	altarAtual: Altar?,
	conexao: RBXScriptConnection,
}

local estados: { [Model]: Estado } = {}
local iniciado = false

local function avisar(texto: string, so: Player?)
	local remotos = ReplicatedStorage:FindFirstChild("CombateRemotos")
	local aviso = remotos and remotos:FindFirstChild("Aviso") :: RemoteEvent?
	if not aviso then
		return
	end
	if so then
		aviso:FireClient(so, texto)
	else
		aviso:FireAllClients(texto)
	end
end

-- acha o chão embaixo de um ponto (ou devolve o próprio ponto)
local function chao(pos: Vector3, ignorar: { Instance }): Vector3
	local hit = workspace:Raycast(pos + Vector3.new(0, 40, 0), Vector3.new(0, -120, 0), Alvos.parametros(ignorar))
	return if hit then hit.Position else pos
end

local function placa(pai: BasePart, texto: string, altura: number): TextLabel
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(220, 46)
	gui.StudsOffset = Vector3.new(0, altura, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 400
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = 18
	t.TextColor3 = VERDE
	t.TextStrokeTransparency = 0.3
	t.Text = texto
	t.Parent = gui
	gui.Parent = pai
	return t
end

local function criarAltar(pos: Vector3, n: number): Altar
	local base = Efeitos.peca("AltarRitual" .. n, Vector3.new(1, 9, 9), FERRO)
	base.Shape = Enum.PartType.Cylinder
	base.Material = Enum.Material.Slate
	base.Transparency = 0
	base.CFrame = CFrame.new(pos + Vector3.new(0, 0.5, 0)) * CFrame.Angles(0, 0, math.rad(90))
	base.Parent = Alvos.pastaEfeitos
	local runa = Efeitos.peca("Runa", Vector3.new(1.2, 5, 1.2), VERDE)
	runa.Material = Enum.Material.Neon
	runa.Transparency = 0.2
	runa.CFrame = CFrame.new(pos + Vector3.new(0, 3.5, 0)) * CFrame.Angles(0, 0, math.rad(45))
	runa.Parent = base
	local luz = Instance.new("PointLight")
	luz.Color = VERDE
	luz.Range = 16
	luz.Parent = runa
	local texto = placa(runa, "ALTAR " .. n .. "/3", 4)
	return { parte = base, texto = texto, progresso = 0, feito = false }
end

local function criarTrono(pos: Vector3): (Model, TextLabel)
	local m = Instance.new("Model")
	m.Name = "TronoCoroacao"
	local degrau = Efeitos.peca("Degrau", Vector3.new(12, 1.5, 12), FERRO)
	degrau.Material = Enum.Material.Slate
	degrau.Transparency = 0
	degrau.CFrame = CFrame.new(pos + Vector3.new(0, 0.75, 0))
	degrau.Parent = m
	local assento = Efeitos.peca("Assento", Vector3.new(5, 2, 5), FERRO)
	assento.Material = Enum.Material.Metal
	assento.Transparency = 0
	assento.CFrame = CFrame.new(pos + Vector3.new(0, 2.5, 0))
	assento.Parent = m
	local encosto = Efeitos.peca("Encosto", Vector3.new(5, 8, 1), FERRO)
	encosto.Material = Enum.Material.Metal
	encosto.Transparency = 0
	encosto.CFrame = CFrame.new(pos + Vector3.new(0, 6, 2.5))
	encosto.Parent = m
	local coroa = Efeitos.peca("Coroa", Vector3.new(3, 1, 1.2), VERDE)
	coroa.Material = Enum.Material.Neon
	coroa.Transparency = 0.1
	coroa.CFrame = CFrame.new(pos + Vector3.new(0, 10.5, 2.5))
	coroa.Parent = m
	local luz = Instance.new("PointLight")
	luz.Color = VERDE
	luz.Range = 24
	luz.Brightness = 2
	luz.Parent = coroa
	m.PrimaryPart = degrau
	m.Parent = Alvos.pastaEfeitos
	return m, placa(coroa, "TRONO VAZIO", 3)
end

local function limpar(c: Model)
	local st = estados[c]
	if not st then
		return
	end
	estados[c] = nil
	st.conexao:Disconnect()
	for _, a in ipairs(st.altares) do
		if a.parte.Parent then
			a.parte:Destroy()
		end
	end
	if st.trono then
		st.trono:Destroy()
	end
end

local function comecar(c: Model)
	local r = Alvos.raiz(c)
	local h = Alvos.humanoid(c)
	if not r or not h then
		return
	end
	local R = Balanceamento.RITUAL
	local origem = r.Position
	local altares: { Altar } = {}
	local soma = Vector3.zero
	for i = 1, 3 do
		local ang = math.rad(i * 120 + math.random(-20, 20))
		local alvo = origem + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R.distanciaAltares
		local seguro = Efeitos.destinoSeguro(c, origem, alvo, R.distanciaAltares)
		local pos = chao(seguro, { c })
		soma += pos
		table.insert(altares, criarAltar(pos, i))
	end
	local st: Estado
	local ultimaVida = h.Health
	local conexao = h.HealthChanged:Connect(function(v)
		if v < ultimaVida and st then
			st.danoNoAltar += ultimaVida - v
		end
		ultimaVida = v
	end)
	st = {
		etapa = "ritual",
		altares = altares,
		centro = soma / 3,
		trono = nil,
		textoTrono = nil,
		coroacao = 0,
		danoNoAltar = 0,
		altarAtual = nil,
		conexao = conexao,
	}
	estados[c] = st
	-- a batalha da Partida ganha tempo para o Ritual caber
	local extra = ReplicatedStorage:GetAttribute("TempoExtraBatalha")
	ReplicatedStorage:SetAttribute("TempoExtraBatalha", (if typeof(extra) == "number" then extra else 0) + R.tempoExtra)
	Sons.tocar("portal", r)
	avisar("RITUAL ARCANO! O Soberano vai ativar 3 altares verdes. Interrompam! (+" .. R.tempoExtra .. " s de batalha)")
	avisar("Fique " .. R.tempoAltar .. " s em cada altar. Levar " .. R.danoInterrompe .. " de dano zera o altar.", Players:GetPlayerFromCharacter(c))
end

local function passo(c: Model, st: Estado, dt: number)
	local R = Balanceamento.RITUAL
	local r = Alvos.raiz(c)
	if not r then
		return
	end
	local jogador = Players:GetPlayerFromCharacter(c)

	if st.etapa == "ritual" then
		-- em qual altar ele está?
		local atual: Altar? = nil
		for _, a in ipairs(st.altares) do
			local d = (r.Position - a.parte.Position) * Vector3.new(1, 0, 1)
			if not a.feito and d.Magnitude <= R.raioAltar then
				atual = a
				break
			end
		end
		if atual ~= st.altarAtual then
			st.altarAtual = atual
			st.danoNoAltar = 0
		end
		if not atual then
			return
		end
		if st.danoNoAltar >= R.danoInterrompe then
			st.danoNoAltar = 0
			atual.progresso = 0
			Efeitos.explosao(atual.parte.Position, 4, Color3.fromRGB(230, 60, 60), 0.3)
			if jogador then
				avisar("Ritual interrompido! O altar voltou a zero.", jogador)
			end
		end
		atual.progresso += dt
		local pct = math.clamp(atual.progresso / R.tempoAltar, 0, 1)
		atual.texto.Text = string.format("ALTAR · %d%%", math.floor(pct * 100))
		if pct >= 1 then
			atual.feito = true
			atual.texto.Text = "ALTAR ATIVADO"
			Efeitos.explosao(atual.parte.Position + Vector3.new(0, 3, 0), 8, VERDE, 0.5)
			Efeitos.feixe(atual.parte.Position, atual.parte.Position + Vector3.new(0, 80, 0), VERDE, 1.5, 1.2)
			Sons.tocar("explosao", atual.parte.Position, 0.6)
			local feitos = 0
			for _, a in ipairs(st.altares) do
				feitos += if a.feito then 1 else 0
			end
			if feitos >= #st.altares then
				st.etapa = "coroacao"
				local pos = chao(st.centro, { c })
				local trono, texto = criarTrono(pos)
				st.trono, st.textoTrono = trono, texto
				avisar("CORONAÇÃO! O Soberano vai sentar no trono. Fiquem perto do trono para impedir!")
			else
				avisar(string.format("Altar ativado: %d de 3.", feitos))
			end
		end
	elseif st.etapa == "coroacao" then
		local trono = st.trono :: Model
		local pos = (trono.PrimaryPart :: BasePart).Position
		local texto = st.textoTrono :: TextLabel
		local naCadeira = ((r.Position - pos) * Vector3.new(1, 0, 1)).Magnitude <= R.raioTrono
		if not naCadeira then
			texto.Text = string.format("TRONO VAZIO · %d%%", math.floor(st.coroacao / R.tempoCoroacao * 100))
			return
		end
		-- heróis perto do trono pausam a contagem
		local herois = #Alvos.naEsfera(pos, R.raioContestar, c)
		if herois > 0 then
			texto.Text = string.format("CONTESTADO (%d) · %d%%", herois, math.floor(st.coroacao / R.tempoCoroacao * 100))
			return
		end
		st.coroacao += dt
		local pct = math.clamp(st.coroacao / R.tempoCoroacao, 0, 1)
		texto.Text = string.format("COROAÇÃO · %d%%", math.floor(pct * 100))
		if pct >= 1 then
			st.etapa = "feito"
			texto.Text = "SOBERANO COROADO"
			Efeitos.explosao(pos, 30, VERDE, 1.2)
			Sons.tocar("explosao", pos)
			avisar("O SOBERANO DE FERRO FOI COROADO! Os vilões venceram.")
			ReplicatedStorage:SetAttribute("CoroacaoConcluida", true)
		end
	end
end

function Ritual.iniciar()
	if iniciado then
		return
	end
	iniciado = true
	local acumulado = 0
	RunService.Heartbeat:Connect(function(dt)
		acumulado += dt
		if acumulado < 0.1 then
			return
		end
		local passoDt = acumulado
		acumulado = 0
		-- Soberanos que acabaram de virar Feiticeiro Supremo
		local vivos: { [Model]: boolean } = {}
		for _, m in ipairs(Alvos.todos()) do
			if m:GetAttribute("PersonagemId") == "Soberano" then
				vivos[m] = true
				if m:GetAttribute("FeiticeiroSupremo") == true and not estados[m] then
					comecar(m)
				end
			end
		end
		for c, st in pairs(estados) do
			if not vivos[c] or not c.Parent then
				limpar(c)
			elseif st.etapa ~= "feito" then
				passo(c, st, passoDt)
			end
		end
	end)
end

-- só para testes: começa o ritual sem precisar roubar o Cronomante
function Ritual.forcar(c: Model)
	c:SetAttribute("FeiticeiroSupremo", true)
end

return Ritual
